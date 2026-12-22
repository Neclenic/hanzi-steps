import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/data/course.dart';
import 'package:hanzi_steps/db/database.dart';
import 'package:hanzi_steps/db/progress_store.dart';
import 'package:hanzi_steps/logic/progress.dart';
import 'package:hanzi_steps/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Progress lives in a database, and progress from versions up to 1.10 is brought over.

int get _today {
  final n = DateTime.now();
  return DateTime.utc(n.year, n.month, n.day).millisecondsSinceEpoch ~/ 86400000;
}

String get _dayKey => Progress.todayKey;

/// What version 1.10 saved, with something under every key.
Map<String, Object> _oldProgress() => {
      'completed': ['greet-1', 'greet-2'],
      'xp': 320,
      'streak': 5,
      'bestStreak': 9,
      'lastDay': DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day).toIso8601String(),
      'review': jsonEncode({'你': [3, _today], '好': [6, _today + 20]}),
      'geoReview': jsonEncode({'p:yunnan': [2, _today - 1]}),
      'trouble': jsonEncode({'好': 4}),
      'xpDays': jsonEncode({_dayKey: 25}),
      'timeDays': jsonEncode({_dayKey: 600}),
      'wordDays': jsonEncode({_dayKey: 7}),
      'dailyGoal': 30,
      'goalDays': 12,
      'examBest': 150, 'examBest2': 140, 'examBest3': 200, 'examBest4': 190, //
      'examsTaken': 6,
      'examsPassed': ['1', '2'],
      'examFullMarks': true,
      'counters': jsonEncode({'lessonRuns': 11, 'speakRight': 4}),
      'challenge': jsonEncode({'day': _dayKey, 'id': 'xp', 'base': {'lessonRuns': 10}, 'claimed': true}),
      'reportSeen': '2026-12-20',
      'updateChecked': '2026-12-21',
      'measureStats': jsonEncode({'本': [3, 4]}),
      'toneStats': jsonEncode({'3': [5, 8]}),
      'pairStats': jsonEncode({'3-4': [1, 2]}),
      'geoStats': jsonEncode({'p:yunnan': [2, 3]}),
      'lookStats': jsonEncode({'mai': [6, 7]}),
      'synStats': jsonEncode({'yiwei-renwei': [1, 1]}),
      'idiomsRead': ['i1'],
      'trackDone_ic1': ['ic1-1'],
      'dialoguesDone': ['d1'],
      'listenDone': ['l1'],
      'listenBest': jsonEncode({'l1': 2}),
      'readDone': ['r1'],
      'readBest': jsonEncode({'r1': 3}),
      'gameBest_match': 77,
      'myWords': ['好', '你'],
      'placementSeen': true,
      'pandaName': 'Mochi',
      'badgesSeen': ['b1'],
      'storiesRead': ['s1'],
      'tbDone': ['t1'],
      'hsk3Moved': true,
      // Settings: these stay in shared_preferences.
      'level': 2,
      'themeChoice': 2,
    };

void _expectOldProgress(Progress p) {
  expect(p.completed, {'greet-1', 'greet-2'});
  expect((p.xp, p.streak, p.bestStreak, p.daysAway), (320, 5, 9, 0));
  expect(p.strongWords, 1, reason: '好 was in box 6');
  expect(p.dueWords.map((w) => w.hanzi), contains('你'));
  expect(p.dueWords.map((w) => w.hanzi), isNot(contains('好')));
  expect((p.geoSeen('p:yunnan'), p.geoLearned('p:yunnan'), p.geoDue('p:yunnan')), (true, false, true));
  expect(p.troubleWords.map((e) => (e.$1.hanzi, e.$2)), [('好', 4)]);
  expect((p.xpToday, p.weekSeconds(), p.weekNewWords()), (25, 600, 7));
  expect((p.dailyGoal, p.goalDays), (30, 12));
  expect([for (final l in [1, 2, 3, 4]) p.bestExamFor(l)], [150, 140, 200, 190]);
  expect((p.examsTaken, p.examFullMarks), (6, true));
  expect(p.examsPassed, {1, 2});
  expect(p.counters, {'lessonRuns': 11, 'speakRight': 4});
  expect(p.challengeState['base'], {'lessonRuns': 10});
  expect((p.reportSeen, p.updateChecked), ('2026-12-20', '2026-12-21'));
  expect(p.measureStats, {'本': (3, 4)});
  expect(p.toneStats, {3: (5, 8)});
  expect(p.pairStats, {'3-4': (1, 2)});
  expect(p.geoStats, {'p:yunnan': (2, 3)});
  expect(p.lookAlikeStats, {'mai': (6, 7)});
  expect(p.synonymStats, {'yiwei-renwei': (1, 1)});
  expect(p.idiomsRead, {'i1'});
  expect(p.trackDone('ic1'), {'ic1-1'});
  expect(p.dialoguesDone, {'d1'});
  expect((p.listenDone.single, p.listenBest('l1')), ('l1', 2));
  expect((p.readingDone.single, p.readingBest('r1')), ('r1', 3));
  expect(p.gameBest('match'), 77);
  expect(p.myWords, ['好', '你'], reason: 'the order is kept');
  expect((p.placementSeen, p.pandaName), (true, 'Mochi'));
  expect((p.badgesSeen.single, p.storiesRead.single, p.textbookDone.single), ('b1', 's1', 't1'));
}

void main() {
  final inMemory = Progress.openDatabase;
  late Directory dir;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('hanzi_db');
  });
  tearDown(() {
    Progress.openDatabase = inMemory;
    dir.deleteSync(recursive: true);
  });

  /// Opens the app's progress from the same file, as if it had been closed and opened again.
  AppDatabase? open;
  Future<Progress> start() async {
    await open?.close();
    Progress.openDatabase = () => open = AppDatabase(NativeDatabase(File('${dir.path}/test.sqlite')));
    return Progress.load();
  }

  tearDown(() async {
    await open?.close();
    open = null;
  });

  test('everything version 1.10 saved is brought over, and is still there next time', () async {
    final old = _oldProgress();
    SharedPreferences.setMockInitialValues(old);
    _expectOldProgress(await start());
    // The old copy is left alone, as a backup.
    final prefs = await SharedPreferences.getInstance();
    for (final e in old.entries) {
      expect(prefs.get(e.key), e.value, reason: e.key);
    }
    // From now on only the database counts: changes to the old copy are not read again.
    SharedPreferences.setMockInitialValues({'xp': 1, 'completed': <String>[]});
    _expectOldProgress(await start());
  });

  test('every old key is either progress or a setting', () {
    const settings = {'level', 'themeChoice'};
    for (final k in _oldProgress().keys) {
      expect(ProgressStore.isOldProgress(k), !settings.contains(k), reason: k);
    }
  });

  test('damaged old entries are skipped, and the rest is kept', () async {
    SharedPreferences.setMockInitialValues({
      'xp': 50,
      'review': jsonEncode({'你': [3, _today], '好': 'x', '我': [1]}),
      'trouble': '{oops',
      'toneStats': jsonEncode([1, 2]),
      'counters': jsonEncode({'lessonRuns': null, 'speakRight': 2}),
    });
    final p = await start();
    expect(p.xp, 50);
    expect(p.isInReview(wordFor('你')!), isTrue);
    expect(p.isInReview(wordFor('好')!), isFalse);
    expect(p.counters, {'speakRight': 2});
    expect(p.toneStats, isEmpty);
  });

  test('what you do is saved right away', () async {
    SharedPreferences.setMockInitialValues({});
    var p = await start();
    final lesson = allLessons.firstWhere((l) => l.id == 'greet-1');
    final words = [for (final w in lesson.words) w.hanzi];
    await p.finishLesson(lesson, 15, results: {for (final w in words) w: w != words.last});
    await p.recordAnswer(words.first, false);
    await p.recordGeo('p:yunnan', true);
    await p.recordTone(3, true);
    await p.toggleMyWord('你');
    await p.toggleMyWord('好');
    await p.setPandaName('Mochi');
    await p.setChallengeState({'day': _dayKey, 'id': 'xp', 'base': p.counters});
    await p.bump('speakRight');
    expect(p.challengeState['base'], isNot(contains('speakRight')), reason: "the day's start is a snapshot");

    p = await start();
    expect(p.isDone(lesson), isTrue);
    expect((p.xp, p.xpToday, p.streak), (15, 15, 1));
    expect(p.dueWords.map((w) => w.hanzi), [words.last], reason: 'only the wrong one is due today');
    expect(p.weakWordCount, 1);
    expect((p.geoSeen('p:yunnan'), p.geoDue('p:yunnan')), (true, false));
    expect(p.toneStats, {3: (1, 1)});
    expect(p.myWords, ['好', '你']);
    expect(p.pandaName, 'Mochi');

    // Getting it right again takes it off the trouble list, and words can be taken off the list.
    await p.recordAnswer(words.first, true);
    await p.recordAnswer(words.first, true);
    await p.toggleMyWord('你');
    p = await start();
    expect(p.weakWordCount, 0);
    expect(p.myWords, ['好']);
  });

  test('reset forgets everything but the daily goal, and old progress does not come back', () async {
    SharedPreferences.setMockInitialValues(_oldProgress());
    var p = await start();
    await p.reset();
    for (var i = 0; i < 2; i++) {
      expect(p.completed, isEmpty);
      expect((p.xp, p.streak, p.wordsLearned, p.dailyGoal), (0, 0, 0, 30));
      expect(p.geoStats, isEmpty);
      expect(p.trackDone('ic1'), isEmpty);
      p = await start();
    }
    expect((await SharedPreferences.getInstance()).getKeys(), {'level', 'themeChoice'});
  });

  testWidgets('if progress cannot be opened, the app says so', (tester) async {
    await tester.pumpWidget(const ProgressProblem(error: 'database is locked'));
    expect(find.textContaining('Nothing has been deleted'), findsOneWidget);
    expect(find.text('database is locked'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
  });
}
