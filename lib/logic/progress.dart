import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/course.dart';
import '../data/hsk3_moves.dart';
import '../db/database.dart';
import '../db/progress_store.dart';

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
  // Each learned word sits in a "box" from 1 to 6. Remembering a word moves it up a box,
  // and higher boxes wait longer before the word comes back:
  //   box 1: 1 day, 2: 2 days, 3: 4 days, 4: 7 days, 5: 15 days, 6: 30 days.
  // Forgetting a word sends it back to box 1, due again today.
  static const _waitDays = [0, 1, 2, 4, 7, 15, 30];

  Map<String, CardState> get _review => _store.cards('word');

  static int _dayNumber(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;
  static int get _todayNumber => _dayNumber(DateTime.now());

  /// Where a card goes after an answer: up a box when right, back to box 1 when wrong.
  static CardState _answered(CardState? card, bool right, int today) {
    final next = right ? ((card?.box ?? 0) + 1).clamp(1, 6) : 1;
    return (box: next, due: today + (right ? _waitDays[next] : 0));
  }

  /// Updates review boxes after a lesson or review. [results]: word → answered right every time.
  Future<void> _applyReview(Map<String, bool> results) async {
    final r = _review;
    final today = _todayNumber;
    final fresh = results.keys.where((w) => !r.containsKey(w)).length;
    if (fresh > 0) await _addToDay('wordDays', fresh);
    await _store.putCards('word', {
      for (final e in results.entries) e.key: _answered(r[e.key], e.value, today),
    });
  }

  /// Learned words that are due for review today, the least-known first.
  List<Word> get dueWords {
    final r = _review;
    final today = _todayNumber;
    // Words from finished lessons, plus words added from stories.
    final pool = {...learnedWords, ...allWords.where((w) => r.containsKey(w.hanzi))};
    final due = pool.where((w) => (r[w.hanzi]?.due ?? today) <= today).toList()
      ..sort((a, b) => (r[a.hanzi]?.box ?? 0).compareTo(r[b.hanzi]?.box ?? 0));
    return due;
  }

  /// How many words are in each box (index 0 = not learned yet).
  List<int> get boxCounts {
    final r = _review;
    final counts = List.filled(7, 0);
    for (final w in allWords) {
      counts[r[w.hanzi]?.box ?? 0]++;
    }
    return counts;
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
      await _store.putCards('word', {for (final w in missing) w: (box: 1, due: _todayNumber)});
      await _store.setValue('hsk3Moved', true);
    });
  }

  // ---- Course tracks (Integrated Chinese and other textbooks) ----

  /// The lessons finished in a course track, by lesson id.
  Set<String> trackDone(String track) => _store.list('trackDone_$track').toSet();

  /// Marks a lesson of a course track as finished and adds the XP earned.
  Future<void> finishTrackLesson(String track, String lessonId, int earnedXp) async {
    await _store.addToList('trackDone_$track', [lessonId]);
    await _addXp(earnedXp);
    notifyListeners();
  }

  // ---- Geography of China ----
  // Items are places on the map ("p:yunnan") and question cards ("c:m02-puer"). They move through
  // the same six boxes as words, but in a review list of their own, so geography never crowds
  // the daily word review.

  Map<String, CardState> get _geoBoxes => _store.cards('geo');

  /// Right and total answers for each geography item, as {"p:yunnan": (right, total)}.
  Map<String, (int, int)> get geoStats => {..._store.scores('geoStats')};

  /// The box (1–6) of a geography item, or 0 if it has never been answered.
  int geoBox(String item) => _geoBoxes[item]?.box ?? 0;

  /// Whether a geography item has been answered before and is due again today.
  bool geoDue(String item) {
    final b = _geoBoxes[item];
    return b != null && b.due <= _todayNumber;
  }

  /// Remembers a geography answer: right moves the item up a box, wrong sends it back to box 1.
  Future<void> recordGeo(String item, bool right) async {
    await _store.putCards('geo', {item: _answered(_geoBoxes[item], right, _todayNumber)});
    await _store.addAnswer('geoStats', item, right);
    if (right) await _count('geoRight');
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
        if (wordFor(e.key) case final w?) (w, e.value),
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
  Future<bool> toggleMyWord(String hanzi) async {
    final list = [...myWords];
    final added = !list.remove(hanzi);
    if (added) list.insert(0, hanzi);
    await _store.setList('myWords', list);
    notifyListeners();
    return added;
  }

  // ---- Placement test ----

  /// Has the learner taken (or dismissed) the placement test?
  bool get placementSeen => _store.value<bool>('placementSeen') ?? false;
  Future<void> setPlacementSeen() async {
    await _store.setValue('placementSeen', true);
    notifyListeners();
  }

  /// Marks lessons as done after a placement test. Their words go on the review list,
  /// spread over the next two weeks so they don't all come back on the same day.
  Future<void> skipLessons(List<Lesson> lessons) async {
    await _store.addToList('completed', lessons.map((l) => l.id));
    final fresh = {for (final l in lessons) for (final w in l.words) w.hanzi}.where((w) => !_review.containsKey(w));
    await _store.putCards('word', {
      for (final (i, w) in fresh.toList().indexed) w: (box: 2, due: _todayNumber + 1 + (i % 14)),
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

  /// Puts a word on the review list (from a story), due today. Returns false if it was already there.
  Future<bool> addToReview(Word w) async {
    if (isInReview(w)) return false;
    await _store.putCards('word', {w.hanzi: (box: 1, due: _todayNumber)});
    notifyListeners();
    return true;
  }

  bool isInReview(Word w) => _review.containsKey(w.hanzi);

  // ---- Stories ----
  Set<String> get storiesRead => _store.list('storiesRead').toSet();

  Future<void> finishStory(String id, int earnedXp) async {
    await _store.addToList('storiesRead', [id]);
    await _count('storyRuns');
    await _addXp(earnedXp);
    notifyListeners();
  }

  // ---- Textbook ----
  Set<String> get textbookDone => _store.list('tbDone').toSet();

  Future<void> finishTextbook(String id, int earnedXp) async {
    await _store.addToList('tbDone', [id]);
    await _count('textbookRuns');
    await _addXp(earnedXp);
    notifyListeners();
  }

  /// Forgets everything learned, but keeps the daily goal. The copy that versions up to 1.10
  /// left in shared_preferences goes too.
  Future<void> reset() async {
    await _store.clear(keep: {'importedFromPrefs', 'hsk3Moved', 'dailyGoal', 'updateChecked'});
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
