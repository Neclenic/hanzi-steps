import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/course.dart';
import '../data/hsk3_moves.dart';
import '../data/integrated_chinese.dart';
import '../data/textbook.dart';
import '../db/database.dart';
import '../db/progress_store.dart';
import 'dictionary.dart';
import 'srs.dart';
import 'textbook.dart';
import 'word_lookup.dart';

/// Remembers which lessons are done, total XP and the daily streak.
/// Saved in a database on the computer (lib/db), so it is still there next time the app opens.
class Progress extends ChangeNotifier {
  final ProgressStore _store;
  Progress._(this._store);

  /// Opens the database with the learner's progress. Tests replace this with one kept in memory.
  static AppDatabase Function() openDatabase = AppDatabase.onDevice;

  static Future<Progress> load() async {
    final p = Progress._(await ProgressStore.open(openDatabase()));
    await p.carryOverToHsk3();
    await p._reviewTextbook();
    return p;
  }

  Set<String> get completed => _store.list('completed').toSet();
  int get xp => _store.value<int>('xp') ?? 0;

  int get streak {
    final last = _store.value<String>('lastDay');
    if (last == null) return 0;
    final gap = _today().difference(DateTime.parse(last)).inDays;
    return gap <= 1 ? (_store.value<int>('streak') ?? 0) : 0;
  }

  bool isDone(Lesson l) => completed.contains(l.id);

  /// Lessons open one after another within each HSK course. The first lesson of
  /// HSK 2 and HSK 3 is always open, so you can start a later course straight away.
  bool isUnlocked(Lesson l) {
    final unit = course.firstWhere((u) => u.lessons.any((x) => x.id == l.id));
    final chain = lessonsOf(unit.level);
    final i = chain.indexWhere((x) => x.id == l.id);
    return i <= 0 || isDone(chain[i - 1]);
  }

  // ---- Spaced review ----
  // Every learned word is a card that comes back when you'd be about to forget it (FSRS, see
  // srs.dart). Geography and textbook characters have cards in decks of their own.

  Map<String, CardState> get _review => _store.cards('word');

  static int get _todayNumber => dayNumber(DateTime.now());

  /// Updates the word cards after a lesson or review. [results]: word → answered right every time.
  Future<void> _applyReview(Map<String, bool> results, {ReviewRating? rating}) async {
    final fresh = results.keys.where((w) => !_review.containsKey(w)).length;
    if (fresh > 0) await _addToDay('wordDays', fresh);
    await _store.answerCards('word', results, _todayNumber, rating: rating);
  }

  /// How likely you are to remember a card today; 0 if it has never been answered.
  double _recall(String deck, String item) => switch (_store.cards(deck)[item]) {
        final c? => recallChance(c, _todayNumber),
        null => 0,
      };

  /// Learned words that are due for review today, the least-known first.
  List<Word> get dueWords {
    final r = _review;
    final today = _todayNumber;
    // Words from finished lessons, plus words added from stories and the dictionary.
    final pool = {
      ...learnedWords,
      ...allWords.where((w) => r.containsKey(w.hanzi)),
      for (final e in _store.words.entries)
        if (r.containsKey(e.key)) e.value,
    };
    final due = pool.where((w) => (r[cardFor(w)]?.due ?? today) <= today).toList();
    final recall = {for (final w in due) w: _recall('word', cardFor(w))};
    return due..sort((a, b) => recall[a]!.compareTo(recall[b]!));
  }

  /// How many course words are well remembered: they can wait a week or more.
  int get strongWords => {
        for (final w in allWords)
          if ((_review[w.hanzi]?.stability ?? 0) >= strongStability) w.hanzi,
      }.length;

  /// Textbook characters that are due today, the least-known first.
  List<String> get dueTextbookChars => _dueIn('tb');

  /// Geography items that have been answered before and are due today, the least-known first.
  List<String> get dueGeo => _dueIn('geo');

  List<String> _dueIn(String deck) {
    final due = [
      for (final e in _store.cards(deck).entries)
        if (e.value.due <= _todayNumber) (e.key, _recall(deck, e.key)),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return [for (final (item, _) in due) item];
  }

  // ---- Word review ----
  // For each word we keep a "trouble" score: +2 when answered wrong, -1 when right.
  // Practice picks the words with the highest scores.

  Map<String, int> get _trouble => _store.tallies('trouble');

  Future<void> recordAnswer(String wordKey, bool right) {
    final next = (_trouble[wordKey] ?? 0) + (right ? -1 : 2);
    return _store.setTally('trouble', wordKey, next <= 0 ? null : next);
  }

  /// Words from finished lessons, ready for review.
  List<Word> get learnedWords => [
        for (final l in allLessons)
          if (isDone(l)) ...l.words,
      ];

  /// How many learned words you've been getting wrong.
  int get weakWordCount => learnedWords.where((w) => (_trouble[w.hanzi] ?? 0) > 0).length;

  /// Up to [n] words to practise: words due for review first, then the trickiest,
  /// topped up with random learned words.
  List<Word> wordsToPractice({int n = 8}) {
    final t = _trouble;
    final picked = dueWords.take(n).toList();
    final rest = learnedWords.where((w) => !picked.contains(w)).toList()..shuffle();
    rest.sort((a, b) => (t[b.hanzi] ?? 0).compareTo(t[a.hanzi] ?? 0));
    return [...picked, ...rest.take(n - picked.length)];
  }

  Future<void> finishLesson(Lesson l, int earnedXp, {Map<String, bool> results = const {}}) async {
    await _applyReview(results);
    if (l.kind != LessonKind.practice) {
      await _store.addToList('completed', [l.id]);
    }
    await _count(l.kind == LessonKind.practice ? 'practiceRuns' : 'lessonRuns');
    await _addXp(earnedXp);
    notifyListeners();
  }

  // ---- Daily goal ----

  /// XP earned on each day, as {"2026-11-19": 35}.
  Map<String, int> get _days => _store.days('xpDays');

  static String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// XP earned today.
  int get xpToday => _days[_key(_today())] ?? 0;

  /// XP earned on each of the last 7 days, oldest first (today is last).
  List<int> get lastWeekXp => lastDaysXp(7);

  /// XP earned on each of the last [n] days, oldest first.
  List<int> lastDaysXp(int n) {
    final d = _days, t = _today();
    return [for (var i = n - 1; i >= 0; i--) d[_key(t.subtract(Duration(days: i)))] ?? 0];
  }

  /// How much XP a day the learner is aiming for.
  int get dailyGoal => _store.value<int>('dailyGoal') ?? 20;
  Future<void> setDailyGoal(int v) async {
    await _store.setValue('dailyGoal', v);
    notifyListeners();
  }

  bool get goalMetToday => xpToday >= dailyGoal;

  /// Called when the daily goal is reached (used to update the reminders).
  VoidCallback? onGoalChanged;

  /// Adds XP to the total and to today, and counts today for the streak.
  Future<void> _addXp(int n) async {
    final wasMet = goalMetToday;
    await _store.setValue('xp', xp + n);
    await _addToDay('xpDays', n);
    await _bumpStreak();
    if (!wasMet && goalMetToday) {
      await _store.setValue('goalDays', goalDays + 1);
      onGoalChanged?.call();
    }
  }

  /// XP from practice outside lessons (speaking practice, the exam).
  Future<void> addXp(int n) async {
    await _addXp(n);
    notifyListeners();
  }

  // ---- Mini exam ----

  static String _examKey(int level) => level == 1 ? 'examBest' : 'examBest$level';

  /// Best HSK 1 mini exam score out of 200, or null if never taken.
  int? get bestExam => bestExamFor(1);

  /// Best mini exam score for one HSK level, or null if never taken.
  int? bestExamFor(int level) => _store.value<int>(_examKey(level));
  int get examsTaken => _store.value<int>('examsTaken') ?? 0;

  /// Levels whose mini exam has been passed.
  Set<int> get examsPassed => _store.list('examsPassed').map(int.parse).toSet();

  /// Did any mini exam get full marks?
  bool get examFullMarks => _store.value<bool>('examFullMarks') ?? false;

  Future<void> finishExam(int score, int earnedXp, {int level = 1, bool passed = false, bool fullMarks = false}) async {
    if (score > (bestExamFor(level) ?? -1)) await _store.setValue(_examKey(level), score);
    await _store.setValue('examsTaken', examsTaken + 1);
    if (passed) await _store.addToList('examsPassed', ['$level']);
    if (fullMarks) await _store.setValue('examFullMarks', true);
    await _addXp(earnedXp);
    notifyListeners();
  }

  // ---- Counters and practice results (for stats and badges) ----

  /// How many times something has happened, e.g. 'speakRight' or 'typedRight'.
  int count(String name) => _store.tally('counters', name);

  Future<void> bump(String name, [int n = 1]) async {
    await _count(name, n);
    notifyListeners();
  }

  Future<void> _count(String name, [int n = 1]) => _store.setTally('counters', name, count(name) + n);

  /// Every counter at once (used to measure today's challenge).
  Map<String, int> get counters => {..._store.tallies('counters')};

  // ---- Time and words per day (for the weekly report) ----

  Map<String, int> _dayMap(String key) => _store.days(key);

  Future<void> _addToDay(String key, int n) => _store.addToDay(key, todayKey, n);

  /// Adds time spent in the app today.
  Future<void> addSeconds(int s) => _addToDay('timeDays', s);

  /// Sums a per-day map over [days] days, ending [endDaysAgo] days ago (0 = today).
  int _sumDays(Map<String, int> m, int days, int endDaysAgo) {
    final t = _today();
    var n = 0;
    for (var i = endDaysAgo; i < endDaysAgo + days; i++) {
      n += m[_key(t.subtract(Duration(days: i)))] ?? 0;
    }
    return n;
  }

  /// Seconds in the app over the 7 days ending [weeksAgo] weeks ago.
  int weekSeconds([int weeksAgo = 0]) => _sumDays(_dayMap('timeDays'), 7, weeksAgo * 7);

  /// New words learned over the 7 days ending [weeksAgo] weeks ago.
  int weekNewWords([int weeksAgo = 0]) => _sumDays(_dayMap('wordDays'), 7, weeksAgo * 7);

  /// XP over the 7 days ending [weeksAgo] weeks ago.
  int weekXp([int weeksAgo = 0]) => _sumDays(_days, 7, weeksAgo * 7);

  /// Days with some XP in the 7 days ending [weeksAgo] weeks ago.
  int weekActiveDays([int weeksAgo = 0]) {
    final d = _days, t = _today();
    var n = 0;
    for (var i = weeksAgo * 7; i < weeksAgo * 7 + 7; i++) {
      if ((d[_key(t.subtract(Duration(days: i)))] ?? 0) > 0) n++;
    }
    return n;
  }

  /// The day the weekly report was last opened, as "2026-11-20".
  String? get reportSeen => _store.value<String>('reportSeen');
  Future<void> setReportSeen() async {
    await _store.setValue('reportSeen', _key(_today()));
    notifyListeners();
  }

  // ---- Daily challenge ----

  /// Today's challenge as saved: {day, id, base, claimed}.
  Map<String, dynamic> get challengeState => _store.value<Map<String, dynamic>>('challenge') ?? const {};
  Future<void> setChallengeState(Map<String, dynamic> v) async {
    await _store.setValue('challenge', v);
    notifyListeners();
  }

  /// Today's date key, as "2026-11-20".
  static String get todayKey => _key(_today());

  // ---- Measure words, writing from memory, idioms ----

  Map<String, (int, int)> get measureStats => {..._store.scores('measureStats')};
  Future<void> recordMeasure(String measure, bool right) async {
    await _store.addAnswer('measureStats', measure, right);
    if (right) await _count('measureRight');
    notifyListeners();
  }

  Set<String> get idiomsRead => _store.list('idiomsRead').toSet();
  Future<void> finishIdiom(String id, int earnedXp) async {
    await _store.addToList('idiomsRead', [id]);
    await _count('idiomRuns');
    await _addXp(earnedXp);
    notifyListeners();
  }

  // ---- HSK 3.0 ----

  /// Once, after the course was rearranged for HSK 3.0: keeps what you had learned.
  ///
  /// Review boxes are saved per word, so they carry over by themselves. This marks the new lessons
  /// as finished when you already know every word in them, and puts words you had learned in a
  /// lesson that lost them into review if they weren't there yet.
  Future<void> carryOverToHsk3() async {
    if (_store.value<bool>('hsk3Moved') ?? false) return;
    final done = completed;
    final r = _review;
    final fromMoved = {for (final id in done) ...?movedInHsk3[id]};
    final known = {
      ...r.keys,
      ...fromMoved,
      for (final l in allLessons)
        if (done.contains(l.id))
          for (final w in l.words) w.hanzi,
    };
    final finished = [
      for (final l in allLessons)
        if (l.words.isNotEmpty && !done.contains(l.id) && l.words.every((w) => known.contains(w.hanzi))) l.id,
    ];
    final missing = fromMoved.where((w) => !r.containsKey(w)).toList();
    await _store.together(() async {
      await _store.addToList('completed', finished);
      await _store.putCards('word', {for (final w in missing) w: CardState.fresh(_todayNumber)});
      await _store.setValue('hsk3Moved', true);
    });
  }

  // ---- Course tracks (Integrated Chinese and other textbooks) ----

  /// The lessons finished in a course track, by lesson id.
  Set<String> trackDone(String track) => _store.list('trackDone_$track').toSet();

  /// Marks a lesson of a course track as finished and adds the XP earned. Its [words] (each with a
  /// sentence that uses it) go on the review list, if they aren't there yet.
  Future<void> finishTrackLesson(String track, String lessonId, int earnedXp,
      {List<(Word, String?)> words = const []}) async {
    await _store.addToList('trackDone_$track', [lessonId]);
    if (words.isNotEmpty) await addAllToReview(words);
    await _count('textbookRuns'); // for the daily challenge
    await _addXp(earnedXp);
    notifyListeners();
  }

  /// The most questions answered right in one go, for an exercise of a course track (null: not done yet).
  int? trackBest(String exercise) => _store.tallies('trackBest')[exercise];

  /// Finishes an exercise of a course track. [answers]: how it went with the words it asked about,
  /// by their characters; [words] says what they mean, each with a sentence that uses it.
  /// A word has one review card, whichever course asks about it.
  Future<void> finishTrackExercise(String exercise, int right, int earnedXp,
      {List<(Word, String?)> words = const [], Map<String, bool> answers = const {}}) async {
    final asked = [for (final w in words) if (answers.containsKey(w.$1.hanzi)) w];
    await _store.together(() async {
      for (final (w, sentence) in asked) {
        if (wordFor(cardFor(w)) == null) await _store.saveWord(cardFor(w), w, sentence: sentence);
      }
      await _applyReview({for (final (w, _) in asked) cardFor(w): answers[w.hanzi]!});
      if (right > (trackBest(exercise) ?? -1)) await _store.setTally('trackBest', exercise, right);
    });
    await _addXp(earnedXp);
    notifyListeners();
  }

  // ---- Geography of China ----
  // Items are places on the map ("p:yunnan") and question cards ("c:m02-puer"). They are reviewed
  // like words, in a deck of their own.

  Map<String, CardState> get _geo => _store.cards('geo');

  /// Right and total answers for each geography item, as {"p:yunnan": (right, total)}.
  Map<String, (int, int)> get geoStats => {..._store.scores('geoStats')};

  /// Whether a geography item has been answered at all.
  bool geoSeen(String item) => _geo.containsKey(item);

  /// Whether a geography item is remembered well enough to count as learned.
  bool geoLearned(String item) => (_geo[item]?.stability ?? 0) >= learnedStability;

  /// Whether a geography item has been answered before and is due again today.
  bool geoDue(String item) => switch (_geo[item]) { final c? => c.due <= _todayNumber, null => false };

  /// Remembers a geography answer. [again]: another try at a question missed in the same round,
  /// which counts for the review schedule but not for the right and total answers.
  Future<void> recordGeo(String item, bool right, {bool again = false}) async {
    await _store.answerCards('geo', {item: right}, _todayNumber);
    if (!again) {
      await _store.addAnswer('geoStats', item, right);
      if (right) await _count('geoRight');
    }
    notifyListeners();
  }

  // ---- Update check ----

  /// When the app last looked for a new version, as "2026-11-20".
  String? get updateChecked => _store.value<String>('updateChecked');
  Future<void> setUpdateChecked() => _store.setValue('updateChecked', _key(_today()));

  /// Right and total answers for each tone, as {1: (right, total)}.
  Map<int, (int, int)> get toneStats => _store.scores('toneStats').map((k, v) => MapEntry(int.parse(k), v));

  /// Remembers whether a tone (1–4) was heard or said right.
  Future<void> recordTone(int tone, bool right) async {
    if (tone < 1 || tone > 4) return;
    await _store.addAnswer('toneStats', '$tone', right);
    notifyListeners();
  }

  /// Right and total answers for each tone pair, as {"3-4": (right, total)}.
  Map<String, (int, int)> get pairStats => {..._store.scores('pairStats')};

  Future<void> recordPair(String pair, bool right) async {
    await _store.addAnswer('pairStats', pair, right);
    notifyListeners();
  }

  /// The words answered wrong most often, trickiest first.
  List<(Word, int)> get troubleWords {
    final t = _trouble;
    final out = <(Word, int)>[
      for (final e in t.entries)
        if (wordFor(e.key) ?? _store.words[e.key] case final w?) (w, e.value),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return out;
  }

  /// Every word learned so far (finished lessons and words added from stories), each once.
  int get wordsLearned => {...learnedWords.map((w) => w.hanzi), ..._review.keys}.length;

  // ---- Dialogues and games ----
  Set<String> get dialoguesDone => _store.list('dialoguesDone').toSet();

  Future<void> finishDialogue(String id, int earnedXp) async {
    await _store.addToList('dialoguesDone', [id]);
    await _count('dialogueRuns');
    await _addXp(earnedXp);
    notifyListeners();
  }

  // ---- Listening at real speed ----
  Set<String> get listenDone => _store.list('listenDone').toSet();

  /// Best score for each listening clip, e.g. 2 (of 3 questions).
  int listenBest(String id) => _store.tally('listenBest', id);

  Future<void> finishListening(String id, int right, int earnedXp) async {
    await _store.addToList('listenDone', [id]);
    if (right > _store.tally('listenBest', id)) await _store.setTally('listenBest', id, right);
    await _count('listenRuns');
    await _addXp(earnedXp);
    notifyListeners();
  }

  int gameBest(String game) => _store.value<int>('gameBest_$game') ?? 0;

  /// Saves a game score and returns true if it's a new best.
  Future<bool> finishGame(String game, int score, int earnedXp) async {
    final best = score > gameBest(game);
    if (best) await _store.setValue('gameBest_$game', score);
    await _count('gameRuns');
    await _addXp(earnedXp);
    notifyListeners();
    return best;
  }

  // ---- Look-alike characters ----

  /// Right and total answers for each look-alike group, as {"mai": (right, total)}.
  Map<String, (int, int)> get lookAlikeStats => {..._store.scores('lookStats')};

  Future<void> recordLookAlike(String groupId, bool right) async {
    await _store.addAnswer('lookStats', groupId, right);
    notifyListeners();
  }

  // ---- Reading practice ----
  Set<String> get readingDone => _store.list('readDone').toSet();

  /// Best score for each reading article, e.g. 2 (of 3 questions).
  int readingBest(String id) => _store.tally('readBest', id);

  Future<void> finishReading(String id, int right, int earnedXp) async {
    await _store.addToList('readDone', [id]);
    if (right > _store.tally('readBest', id)) await _store.setTally('readBest', id, right);
    await _count('readRuns');
    await _addXp(earnedXp);
    notifyListeners();
  }

  // ---- Words with similar meanings ----

  /// Right and total answers for each pair of similar words, as {"yiwei-renwei": (right, total)}.
  Map<String, (int, int)> get synonymStats => {..._store.scores('synStats')};

  Future<void> recordSynonym(String pairId, bool right) async {
    await _store.addAnswer('synStats', pairId, right);
    notifyListeners();
  }

  // ---- My word list ----

  /// Words the learner saved to their own list, newest first.
  List<String> get myWords => _store.list('myWords');

  bool isMyWord(String hanzi) => myWords.contains(hanzi);

  /// Adds the word to the list, or takes it off if it's already there. Returns true if it was added.
  /// [word]: what it means, for a word the course doesn't teach.
  Future<bool> toggleMyWord(String hanzi, {Word? word}) async {
    if (word != null && lookupWord(hanzi) == null) await _store.saveWord(hanzi, word);
    final list = [...myWords];
    final added = !list.remove(hanzi);
    if (added) list.insert(0, hanzi);
    await _store.setList('myWords', list);
    notifyListeners();
    return added;
  }

  // ---- The reader for your own texts ----

  /// Texts pasted into the reader, the newest first.
  List<ImportedText> get texts => _store.texts;

  Future<ImportedText> addText(String title, String content) async {
    final t = await _store.addText(title, content, _todayNumber);
    notifyListeners();
    return t;
  }

  Future<void> deleteText(ImportedText t) async {
    await _store.deleteText(t.id);
    notifyListeners();
  }

  /// Marks a text as read. The first time, it earns [earnedXp].
  Future<void> finishText(ImportedText t, int earnedXp) async {
    if (texts.any((x) => x.id == t.id && x.finished)) return;
    await _store.updateText(t.copyWith(finished: true));
    await _count('textsRead');
    await _addXp(earnedXp);
    notifyListeners();
  }

  /// Words the learner said they know, though the app never taught them.
  Set<String> get markedKnown => _store.list('knownWords').toSet();

  Future<void> setKnown(String hanzi, bool known) async {
    known
        ? await _store.addToList('knownWords', [hanzi])
        : await _store.setList('knownWords', _store.list('knownWords').where((w) => w != hanzi).toList());
    notifyListeners();
  }

  /// Everything taught in finished lessons: course words, school textbook characters and the words
  /// of Integrated Chinese.
  Set<String> get taughtWords {
    final done = textbookDone, ic = trackDone('ic');
    return {
      for (final w in learnedWords) w.hanzi,
      for (final l in tbLessons)
        if (done.contains(l.id))
          for (final c in l.chars) c.char,
      for (final l in icLessons)
        if (ic.contains(l.id))
          for (final w in l.vocab) w.hanzi,
    };
  }

  /// The review card for each word and textbook character, by its characters. When there are two
  /// readings, the better known one counts.
  Map<String, CardState> get wordCards {
    final out = <String, CardState>{};
    for (final deck in ['tb', 'word']) {
      for (final MapEntry(key: item, value: card) in _store.cards(deck).entries) {
        final hanzi = item.split('[').first, other = out[hanzi];
        if (other == null || (card.stability ?? 0) > (other.stability ?? 0)) out[hanzi] = card;
      }
    }
    return out;
  }

  /// Puts many words on the review list, [perDay] of them due each day from today on.
  Future<void> addAllToReview(List<(Word, String?)> words, {int perDay = 10}) async {
    final fresh = [for (final w in words) if (!isInReview(w.$1)) w];
    await _store.together(() async {
      for (final (w, sentence) in fresh) {
        if (wordFor(cardFor(w)) == null) await _store.saveWord(cardFor(w), w, sentence: sentence);
      }
      await _store.putCards('word', {
        for (final (i, (w, _)) in fresh.indexed) cardFor(w): CardState.fresh(_todayNumber + i ~/ perDay),
      });
    });
    notifyListeners();
  }

  // ---- Placement test ----

  /// Has the learner taken (or dismissed) the placement test?
  bool get placementSeen => _store.value<bool>('placementSeen') ?? false;
  Future<void> setPlacementSeen() async {
    await _store.setValue('placementSeen', true);
    notifyListeners();
  }

  /// A card for something learned outside the app's lessons, the [i]th of many: they come back
  /// spread over the next two weeks.
  static CardState _known(int i) =>
      CardState(stability: 2, difficulty: 5, last: _todayNumber, due: _todayNumber + 1 + (i % 14));

  /// Marks lessons as done after a placement test. Their words go on the review list,
  /// spread over the next two weeks so they don't all come back on the same day.
  Future<void> skipLessons(List<Lesson> lessons) async {
    await _store.addToList('completed', lessons.map((l) => l.id));
    final fresh = {for (final l in lessons) for (final w in l.words) w.hanzi}.where((w) => !_review.containsKey(w));
    await _store.putCards('word', {
      for (final (i, w) in fresh.toList().indexed) w: _known(i),
    });
    await _store.setValue('placementSeen', true);
    notifyListeners();
  }

  // ---- Pet panda ----

  String get pandaName => _store.value<String>('pandaName') ?? 'Bamboo';
  Future<void> setPandaName(String name) async {
    await _store.setValue('pandaName', name);
    notifyListeners();
  }

  /// Days since the last XP was earned (0 = today), or null if never.
  int? get daysAway {
    final last = _store.value<String>('lastDay');
    return last == null ? null : _today().difference(DateTime.parse(last)).inDays;
  }

  // ---- Badges ----
  Set<String> get badgesSeen => _store.list('badgesSeen').toSet();
  Future<void> setBadgesSeen(Set<String> ids) => _store.setList('badgesSeen', ids);

  /// The longest streak so far.
  int get bestStreak => max(_store.value<int>('bestStreak') ?? 0, streak);

  /// On how many days the daily goal was reached.
  int get goalDays => _store.value<int>('goalDays') ?? 0;

  /// Counts today towards the daily streak.
  Future<void> _bumpStreak() async {
    final today = _today();
    final last = _store.value<String>('lastDay');
    final gap = last == null ? null : today.difference(DateTime.parse(last)).inDays;
    if (gap != 0) {
      final next = gap == 1 ? streak + 1 : 1;
      await _store.setValue('streak', next);
      await _store.setValue('lastDay', today.toIso8601String());
      if (next > (_store.value<int>('bestStreak') ?? 0)) await _store.setValue('bestStreak', next);
    }
  }

  /// Puts a word on the review list, due today. Returns false if it was already there.
  /// [sentence]: the sentence it was met in.
  Future<bool> addToReview(Word w, {String? sentence}) async {
    if (isInReview(w)) return false;
    final item = cardFor(w);
    if (wordFor(item) == null) await _store.saveWord(item, w, sentence: sentence);
    await _store.putCards('word', {item: CardState.fresh(_todayNumber)});
    notifyListeners();
    return true;
  }

  bool isInReview(Word w) => _review.containsKey(cardFor(w));

  /// The name of a word's review card: its characters. If the course teaches another reading of them
  /// (只 zhǐ), a word like 只 zhī gets a card of its own, 只[zhī].
  String cardFor(Word w) {
    final c = wordFor(w.hanzi);
    return c == null || sameReading(w.hanzi, c.pinyin, w.pinyin) ? w.hanzi : '${w.hanzi}[${w.pinyin}]';
  }

  /// A word the learner added that the course doesn't teach, by its characters.
  Word? addedWord(String hanzi) => _store.words[hanzi];

  /// The sentence in which an added word was met.
  String? sentenceFor(Word w) => _store.sentenceFor(cardFor(w));

  // ---- Stories ----
  Set<String> get storiesRead => _store.list('storiesRead').toSet();

  Future<void> finishStory(String id, int earnedXp) async {
    await _store.addToList('storiesRead', [id]);
    await _count('storyRuns');
    await _addXp(earnedXp);
    notifyListeners();
  }

  // ---- Daily review ----

  /// Remembers an answer in the daily review. [again]: another try at a card missed in the same
  /// round, which counts for the schedule but not for the trouble list and totals. [rating]: how
  /// well it was known, if the learner said so (flip cards).
  Future<void> recordReview(String deck, String item, bool right, {bool again = false, ReviewRating? rating}) async {
    if (deck == 'geo') return recordGeo(item, right, again: again);
    if (deck == 'word') {
      await _applyReview({item: right}, rating: rating);
      if (!again) await recordAnswer(item, right);
    } else {
      await _store.answerCards(deck, {item: right}, _todayNumber, rating: rating);
    }
    notifyListeners();
  }

  /// In how many days a card would come back after each rating (0: today).
  Map<ReviewRating, int> daysAfter(String deck, String item) => {
        for (final r in ReviewRating.values)
          r: rateCard(_store.cards(deck)[item], r, _todayNumber, fuzz: false).due - _todayNumber,
      };

  /// Adds the XP of a daily review round. [whole]: false if it was left early.
  Future<void> finishReview(int earnedXp, {bool whole = true}) async {
    if (whole) await _count('practiceRuns');
    if (earnedXp > 0) await _addXp(earnedXp);
    notifyListeners();
  }

  /// Once, for textbook lessons finished before their characters were reviewed: puts those
  /// characters on the review list, spread over the next two weeks.
  Future<void> _reviewTextbook() async {
    if (_store.value<bool>('tbReviewed') ?? false) return;
    final done = textbookDone;
    final chars = {
      for (final l in tbLessons)
        if (done.contains(l.id))
          for (final c in l.chars) c.char,
    }.map((c) => tbCharFor(c)!);
    await _store.together(() async {
      for (final deck in ['word', 'tb']) {
        final fresh = chars.where((c) => tbDeck(c) == deck && !_store.cards(deck).containsKey(c.char)).toList();
        await _store.putCards(deck, {for (final (i, c) in fresh.indexed) c.char: _known(i)});
      }
      await _store.setValue('tbReviewed', true);
    });
  }

  // ---- Textbook ----
  Set<String> get textbookDone => _store.list('tbDone').toSet();

  /// [answers]: how it went with each new character of the lesson. They go on the review list.
  Future<void> finishTextbook(String id, int earnedXp, {Map<String, bool> answers = const {}}) async {
    final decks = <String, Map<String, bool>>{};
    for (final MapEntry(key: char, value: right) in answers.entries) {
      if (tbCharFor(char) case final c?) (decks[tbDeck(c)] ??= {})[char] = right;
    }
    if (decks['word'] case final words?) await _applyReview(words);
    if (decks['tb'] case final chars?) await _store.answerCards('tb', chars, _todayNumber);
    await _store.addToList('tbDone', [id]);
    await _count('textbookRuns');
    await _addXp(earnedXp);
    notifyListeners();
  }

  /// Forgets everything learned, but keeps the daily goal. The copy that versions up to 1.10
  /// left in shared_preferences goes too.
  Future<void> reset() async {
    await _store.clear(keep: {'importedFromPrefs', 'hsk3Moved', 'tbReviewed', 'dailyGoal', 'updateChecked'});
    final prefs = await SharedPreferences.getInstance();
    for (final k in prefs.getKeys().where(ProgressStore.isOldProgress).toList()) {
      await prefs.remove(k);
    }
    notifyListeners();
  }

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }
}
