import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/data/course.dart';
import 'package:hanzi_steps/data/hsk3_moves.dart';
import 'package:hanzi_steps/data/hsk_levels.dart';
import 'package:hanzi_steps/logic/progress.dart';
import 'package:hanzi_steps/logic/strokes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';

// The course follows the 2025 HSK 3.0 syllabus, and earlier progress is kept.
void main() {
  Lesson lesson(String id) => allLessons.firstWhere((l) => l.id == id);

  test('the official lists have the size of the syllabus, and no word is on two', () {
    // A few words are listed twice in the syllabus (two readings), so slightly under 300/200/500/1000.
    expect([for (final l in [1, 2, 3, 4, 5, 6]) hskSyllabus[l]!.length], [300, 197, 491, 990, 1579, 1777]);
    final all = [for (final l in hskSyllabus.values) ...l];
    expect(all.toSet().length, all.length);
    expect(hskLevelOf('你好'), 1);
    expect(hskLevelOf('不是一个词'), isNull);
  });

  test('every word of HSK 1, 2 and 3 is taught by the end of its level', () {
    for (final level in [1, 2, 3]) {
      final taught = {for (var l = 1; l <= level; l++) for (final x in lessonsOf(l)) ...x.words.map((w) => w.hanzi)};
      expect(hskSyllabus[level]!.where((w) => !taught.contains(w)), isEmpty, reason: 'HSK $level');
    }
  });

  test('no lesson has two sentences with the same English (two right answers)', () {
    for (final l in allLessons) {
      final en = l.sentences.map((s) => s.meaning.toLowerCase()).toList();
      expect(en.toSet().length, en.length, reason: l.id);
    }
  });

  test('every character of HSK 1 to 3 can be written by hand', () {
    StrokeLibrary.instance.loadFromString(File('assets/strokes/strokes.json').readAsStringSync());
    final chars = {
      for (final level in [1, 2, 3])
        for (final l in lessonsOf(level))
          for (final w in l.words) ...w.hanzi.split(''),
    };
    expect(chars.where((c) => !StrokeLibrary.instance.has(c)), isEmpty);
  });

  group('progress from before HSK 3.0', () {
    test('a new learner starts with nothing done', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await Progress.load();
      expect(p.completed, isEmpty);
    });

    test('new lessons made only of known words are done; the others are not', () async {
      final known = lesson('n1-talk-1').words.map((w) => w.hanzi).toList();
      SharedPreferences.setMockInitialValues({
        'completed': ['greet-1'],
        'review': jsonEncode({for (final w in known) w: [4, 99999]}),
      });
      final p = await Progress.load();
      expect(p.isDone(lesson('n1-talk-1')), isTrue);
      expect(p.isDone(lesson('n1-talk-2')), isFalse);
      expect(p.isDone(lesson('greet-1')), isTrue);
      // Box 4 waited a week, so these words still count as well remembered.
      expect(p.strongWords, known.length);
    });

    test('words a finished lesson used to teach stay in review', () async {
      SharedPreferences.setMockInitialValues({'completed': ['h2-fun-2']});
      final p = await Progress.load();
      expect(movedInHsk3['h2-fun-2'], ['玩']);
      expect(p.dueWords.map((w) => w.hanzi), contains('玩'));
    });

    test('someone who finished all of classic HSK 1 to 3 has every moved word kept', () async {
      final old = {for (final l in allLessons) if (!l.id.startsWith('n') || l.id.startsWith('num')) l.id, ...movedInHsk3.keys};
      SharedPreferences.setMockInitialValues({'completed': old.toList()});
      final p = await Progress.load();
      final due = p.dueWords.map((w) => w.hanzi).toSet();
      for (final words in movedInHsk3.values) {
        expect(due, containsAll(words));
      }
    });

    test('it runs only once', () async {
      SharedPreferences.setMockInitialValues({'completed': ['h2-fun-2'], 'hsk3Moved': true});
      final p = await Progress.load();
      expect(p.dueWords.map((w) => w.hanzi), isNot(contains('玩')));
    });
  });
}
