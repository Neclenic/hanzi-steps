import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/course.dart';
import '../logic/srs.dart';
import 'database.dart';

/// Everything the learner has done, kept in memory for quick reading and saved to the database
/// with every change. Reads are instant; a write returns when it is on disk.
class ProgressStore {
  final AppDatabase db;
  ProgressStore._(this.db);

  final _cards = <String, Map<String, CardState>>{};
  final _scores = <String, Map<String, (int, int)>>{};
  final _tallies = <String, Map<String, int>>{};
  final _days = <String, Map<String, int>>{};
  final _lists = <String, List<String>>{};
  final _values = <String, Object>{};
  final _words = <String, Word>{};
  final _sentences = <String, String>{};
  final _texts = <ImportedText>[];

  /// Opens the saved progress. The first time, it brings over what earlier versions of the app
  /// (up to 1.10) saved in shared_preferences. The old copy is left where it is, as a backup.
  static Future<ProgressStore> open(AppDatabase db) async {
    final store = ProgressStore._(db);
    await store._read();
    if (store._values['importedFromPrefs'] != true) {
      await store._importFrom(await SharedPreferences.getInstance());
    }
    return store;
  }

  Future<void> _read() async {
    for (final r in await db.select(db.reviewCards).get()) {
      (_cards[r.deck] ??= {})[r.item] = CardState(
        stability: r.stability,
        difficulty: r.difficulty,
        last: r.last,
        due: r.due,
        reps: r.reps,
        lapses: r.lapses,
      );
    }
    for (final r in await db.select(db.scores).get()) {
      (_scores[r.kind] ??= {})[r.item] = (r.rightAnswers, r.total);
    }
    for (final r in await db.select(db.tallies).get()) {
      (_tallies[r.kind] ??= {})[r.item] = r.amount;
    }
    for (final r in await db.select(db.dayTotals).get()) {
      (_days[r.kind] ??= {})[r.day] = r.amount;
    }
    final items = db.select(db.listItems)..orderBy([(t) => OrderingTerm.asc(t.position)]);
    for (final r in await items.get()) {
      (_lists[r.list] ??= []).add(r.item);
    }
    for (final r in await db.select(db.savedWords).get()) {
      _words[r.item] = Word(r.hanzi, r.pinyin, r.meaning);
      if (r.sentence case final s?) _sentences[r.item] = s;
    }
    _texts.addAll(await db.select(db.importedTexts).get());
    for (final r in await db.select(db.savedValues).get()) {
      _values[r.name] = jsonDecode(r.json) as Object;
    }
  }

  // ---- Review cards ----

  Map<String, CardState> cards(String deck) => _cards[deck] ?? const {};

  Future<void> putCards(String deck, Map<String, CardState> changed) {
    (_cards[deck] ??= {}).addAll(changed);
    return db.batch((b) => b.insertAllOnConflictUpdate(db.reviewCards, [
          for (final e in changed.entries) AppDatabase.cardRow(deck, e.key, e.value),
        ]));
  }

  /// Saves answers (item → right) along with the cards they changed.
  /// [rating]: how well they were known, if the learner said so.
  Future<void> answerCards(String deck, Map<String, bool> answers, int day, {ReviewRating? rating}) {
    final now = {
      for (final e in answers.entries)
        e.key: rateCard(cards(deck)[e.key], rating ?? (e.value ? ReviewRating.good : ReviewRating.again), day),
    };
    return together(() async {
      await putCards(deck, now);
      await db.batch((b) => b.insertAll(db.reviewAnswers, [
            for (final e in answers.entries)
              ReviewAnswersCompanion.insert(deck: deck, item: e.key, day: day, wasRight: e.value),
          ]));
    });
  }

  // ---- Words the learner added ----

  Map<String, Word> get words => _words;
  String? sentenceFor(String item) => _sentences[item];

  Future<void> saveWord(String item, Word w, {String? sentence}) async {
    if (_words.containsKey(item)) return;
    _words[item] = w;
    if (sentence != null) _sentences[item] = sentence;
    await db.into(db.savedWords).insertOnConflictUpdate(SavedWordsCompanion.insert(
        item: item, hanzi: w.hanzi, pinyin: w.pinyin, meaning: w.meaning, sentence: Value(sentence)));
  }

  // ---- Texts the learner pasted ----

  /// Every saved text, the newest first.
  List<ImportedText> get texts => _texts.reversed.toList();

  Future<ImportedText> addText(String title, String content, int day) async {
    final t = await db
        .into(db.importedTexts)
        .insertReturning(ImportedTextsCompanion.insert(title: title, content: content, added: day));
    _texts.add(t);
    return t;
  }

  Future<void> updateText(ImportedText t) async {
    final i = _texts.indexWhere((x) => x.id == t.id);
    if (i < 0) return;
    _texts[i] = t;
    await db.update(db.importedTexts).replace(t);
  }

  Future<void> deleteText(int id) async {
    _texts.removeWhere((t) => t.id == id);
    await (db.delete(db.importedTexts)..where((t) => t.id.equals(id))).go();
  }

  // ---- Right and total answers ----

  Map<String, (int, int)> scores(String kind) => _scores[kind] ?? const {};

  Future<void> addAnswer(String kind, String item, bool right) {
    final m = _scores[kind] ??= {};
    final (r, t) = m[item] ?? (0, 0);
    final now = m[item] = (r + (right ? 1 : 0), t + 1);
    return db.into(db.scores).insertOnConflictUpdate(
        ScoresCompanion.insert(kind: kind, item: item, rightAnswers: now.$1, total: now.$2));
  }

  // ---- Tallies ----

  Map<String, int> tallies(String kind) => _tallies[kind] ?? const {};
  int tally(String kind, String item) => _tallies[kind]?[item] ?? 0;

  /// Saves a number for an item; null takes the item away.
  Future<void> setTally(String kind, String item, int? amount) async {
    final m = _tallies[kind] ??= {};
    if (amount == null) {
      if (m.remove(item) == null) return;
      await (db.delete(db.tallies)..where((t) => t.kind.equals(kind) & t.item.equals(item))).go();
      return;
    }
    m[item] = amount;
    await db.into(db.tallies).insertOnConflictUpdate(TalliesCompanion.insert(kind: kind, item: item, amount: amount));
  }

  // ---- Days ----

  Map<String, int> days(String kind) => _days[kind] ?? const {};

  Future<void> addToDay(String kind, String day, int amount) {
    final m = _days[kind] ??= {};
    final now = m[day] = (m[day] ?? 0) + amount;
    return db.into(db.dayTotals).insertOnConflictUpdate(DayTotalsCompanion.insert(kind: kind, day: day, amount: now));
  }

  // ---- Lists ----

  List<String> list(String name) => _lists[name] ?? const [];

  /// Adds items to the end of a list, leaving out those already on it.
  Future<void> addToList(String name, Iterable<String> items) {
    final l = _lists[name] ??= [];
    final have = l.toSet();
    final fresh = [for (final i in items) if (have.add(i)) i];
    final from = l.length;
    l.addAll(fresh);
    return db.batch((b) => b.insertAllOnConflictUpdate(db.listItems, [
          for (final (i, item) in fresh.indexed)
            ListItemsCompanion.insert(list: name, item: item, position: from + i),
        ]));
  }

  /// Replaces a whole list.
  Future<void> setList(String name, Iterable<String> items) {
    final l = _lists[name] = {...items}.toList();
    return db.transaction(() async {
      await (db.delete(db.listItems)..where((t) => t.list.equals(name))).go();
      await db.batch((b) => b.insertAll(db.listItems, [
            for (final (i, item) in l.indexed) ListItemsCompanion.insert(list: name, item: item, position: i),
          ]));
    });
  }

  // ---- Single values ----

  /// A saved value, or null if there is none (or it is of another type).
  T? value<T extends Object>(String name) => switch (_values[name]) { final T v => v, _ => null };

  Future<void> setValue(String name, Object value) {
    _values[name] = value;
    return db
        .into(db.savedValues)
        .insertOnConflictUpdate(SavedValuesCompanion.insert(name: name, json: jsonEncode(value)));
  }

  /// Runs several changes as one: either all of them are saved, or none.
  Future<T> together<T>(Future<T> Function() changes) => db.transaction(changes);

  /// Forgets everything except the values named in [keep] and the learner's own texts.
  Future<void> clear({Set<String> keep = const {}}) {
    for (final m in <Map<String, Object>>[_cards, _scores, _tallies, _days, _lists, _words, _sentences]) {
      m.clear();
    }
    _values.removeWhere((k, _) => !keep.contains(k));
    return db.transaction(() async {
      await db.delete(db.reviewCards).go();
      await db.delete(db.reviewAnswers).go();
      await db.delete(db.savedWords).go();
      await db.delete(db.scores).go();
      await db.delete(db.tallies).go();
      await db.delete(db.dayTotals).go();
      await db.delete(db.listItems).go();
      await (db.delete(db.savedValues)..where((t) => t.name.isNotIn(keep))).go();
    });
  }

  // ---- What versions up to 1.10 saved in shared_preferences ----

  static const _oldCards = {'review': 'word', 'geoReview': 'geo'};
  static const _oldScores = ['toneStats', 'pairStats', 'measureStats', 'lookStats', 'synStats', 'geoStats'];
  static const _oldTallies = ['counters', 'trouble', 'listenBest', 'readBest'];
  static const _oldDays = ['xpDays', 'timeDays', 'wordDays'];
  static const _oldLists = [
    'completed', 'examsPassed', 'storiesRead', 'dialoguesDone', 'badgesSeen', 'myWords', 'tbDone', //
    'idiomsRead', 'listenDone', 'readDone',
  ];
  static const _oldValues = [
    'xp', 'streak', 'lastDay', 'bestStreak', 'dailyGoal', 'goalDays', //
    'examBest', 'examBest2', 'examBest3', 'examBest4', 'examsTaken', 'examFullMarks',
    'placementSeen', 'pandaName', 'reportSeen', 'updateChecked', 'hsk3Moved',
  ];

  static bool _isOldList(String k) => _oldLists.contains(k) || k.startsWith('trackDone_');
  static bool _isOldValue(String k) => _oldValues.contains(k) || k.startsWith('gameBest_');

  /// Whether an old key holds progress (the rest are settings, which stay in shared_preferences).
  static bool isOldProgress(String k) =>
      _isOldList(k) ||
      _isOldValue(k) ||
      _oldCards.containsKey(k) ||
      _oldScores.contains(k) ||
      _oldTallies.contains(k) ||
      _oldDays.contains(k) ||
      k == 'challenge';

  Future<void> _importFrom(SharedPreferences prefs) => together(() async {
        /// One of the old JSON maps, or empty if there is none or it can't be read.
        Map<String, dynamic> map(String key) {
          try {
            return (jsonDecode(prefs.getString(key) ?? '{}') as Map).cast<String, dynamic>();
          } catch (_) {
            return {};
          }
        }

        /// The list of whole numbers in an old entry, or null if it isn't one of [length] numbers.
        List<int>? numbers(Object? v, int length) => v is List && v.length >= length && v.every((x) => x is num)
            ? [for (final x in v) (x as num).toInt()]
            : null;

        final today = dayNumber(DateTime.now()), trouble = map('trouble');
        for (final MapEntry(:key, value: deck) in _oldCards.entries) {
          await putCards(deck, {
            for (final e in map(key).entries)
              if (numbers(e.value, 2) case [final box, final due, ...])
                e.key: cardFromBox(box, due, today,
                    trouble: deck == 'word' ? switch (trouble[e.key]) { final num t => t.toInt(), _ => 0 } : 0),
          });
        }
        for (final kind in _oldScores) {
          final rows = {
            for (final e in map(kind).entries)
              if (numbers(e.value, 2) case final n?) e.key: (n[0], n[1]),
          };
          _scores[kind] = rows;
          await db.batch((b) => b.insertAllOnConflictUpdate(db.scores, [
                for (final e in rows.entries)
                  ScoresCompanion.insert(kind: kind, item: e.key, rightAnswers: e.value.$1, total: e.value.$2),
              ]));
        }
        for (final kind in _oldTallies) {
          for (final e in map(kind).entries) {
            if (e.value is num) await setTally(kind, e.key, (e.value as num).toInt());
          }
        }
        for (final kind in _oldDays) {
          for (final e in map(kind).entries) {
            if (e.value is num) await addToDay(kind, e.key, (e.value as num).toInt());
          }
        }
        for (final k in prefs.getKeys()) {
          final v = prefs.get(k);
          if (_isOldList(k) && v is List) await setList(k, v.cast<String>());
          if (_isOldValue(k) && v != null) await setValue(k, v);
        }
        final challenge = map('challenge');
        if (challenge.isNotEmpty) await setValue('challenge', challenge);
        await setValue('importedFromPrefs', true);
      });
}
