import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/data/course.dart';
import 'package:hanzi_steps/data/geography/modules.dart';
import 'package:hanzi_steps/data/textbook.dart';
import 'package:hanzi_steps/db/database.dart';
import 'package:hanzi_steps/db/progress_store.dart';
import 'package:hanzi_steps/logic/daily_review.dart';
import 'package:hanzi_steps/logic/exercises.dart';
import 'package:hanzi_steps/logic/progress.dart';
import 'package:hanzi_steps/logic/settings.dart';
import 'package:hanzi_steps/logic/speech.dart';
import 'package:hanzi_steps/logic/srs.dart';
import 'package:hanzi_steps/logic/strokes.dart';
import 'package:hanzi_steps/logic/textbook.dart';
import 'package:hanzi_steps/screens/daily_review_screen.dart';
import 'package:hanzi_steps/widgets/china_map.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

// The review schedule (FSRS) and the daily review that mixes everything that is due.
void main() {
  final today = dayNumber(DateTime.now());

  setUpAll(() {
    StrokeLibrary.instance.loadFromString(File('assets/strokes/strokes.json').readAsStringSync());
    GeoMapData.preload(GeoMapData.fromJson(File('assets/geo/china.json').readAsStringSync()));
  });

  Future<Progress> learner(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues({'hsk3Moved': true, ...saved});
    Speech.instance.available.value = false;
    await Settings.instance.load();
    return Progress.load();
  }

  group('schedule', () {
    test('each right answer makes a card wait longer', () {
      CardState? card;
      var day = 1000, wait = 0;
      for (var i = 0; i < 6; i++) {
        card = answerCard(card, true, day, fuzz: false);
        expect(card.due - day, greaterThan(wait), reason: 'answer ${i + 1}');
        wait = card.due - day;
        day = card.due;
      }
      expect(card!.reps, 6);
      expect(card.lapses, 0);
      expect(card.stability, greaterThan(strongStability));
    });

    test('a forgotten card is due again today, then comes back sooner than before', () {
      var card = answerCard(null, true, 1000, fuzz: false);
      card = answerCard(card, true, card.due, fuzz: false);
      final before = card.due - card.last!, day = card.due;
      final missed = answerCard(card, false, day);
      expect((missed.due, missed.lapses), (day, 1));
      expect(missed.difficulty, greaterThan(card.difficulty!));
      final again = answerCard(missed, true, day, fuzz: false);
      expect(again.due, greaterThan(day), reason: 'right on the second try: done for today');
      expect(again.due - day, lessThan(before));
    });

    test('a late answer that is still right counts for more', () {
      const card = CardState(stability: 5, difficulty: 5, last: 1000, due: 1005, reps: 2);
      final onTime = answerCard(card, true, 1005, fuzz: false), late = answerCard(card, true, 1015, fuzz: false);
      expect(late.stability, greaterThan(onTime.stability!));
      expect(recallChance(card, 1005), closeTo(targetRecall, 0.001));
      expect(recallChance(card, 1015), lessThan(targetRecall));
    });

    test('an old review box keeps its due day and about the same waits', () {
      for (final (box, days) in [(1, 1), (2, 2), (3, 4), (4, 7), (5, 15), (6, 30)]) {
        final c = cardFromBox(box, 1000, 1000);
        expect((c.due, c.last, c.stability), (1000, 1000 - days, days.toDouble()));
        final next = answerCard(c, true, 1000, fuzz: false);
        expect(next.due - 1000, greaterThan(days), reason: 'box $box waits longer after a right answer');
      }
      expect(cardFromBox(1, 1000, 1000, trouble: 6).difficulty, 8);
      expect(cardFromBox(2, 1020, 1000).last, 1000, reason: 'never in the future');
    });
  });

  test('a database with review boxes becomes one with FSRS, and keeps every due day', () async {
    final dir = Directory.systemTemp.createTempSync('hanzi_v1');
    final file = File('${dir.path}/v1.sqlite');
    final v1 = sql.sqlite3.open(file.path);
    for (final t in const [
      'review_cards (deck TEXT NOT NULL, item TEXT NOT NULL, box INTEGER NOT NULL, due INTEGER NOT NULL, PRIMARY KEY (deck, item))',
      'scores (kind TEXT NOT NULL, item TEXT NOT NULL, right_answers INTEGER NOT NULL, total INTEGER NOT NULL, PRIMARY KEY (kind, item))',
      'tallies (kind TEXT NOT NULL, item TEXT NOT NULL, amount INTEGER NOT NULL, PRIMARY KEY (kind, item))',
      'day_totals (kind TEXT NOT NULL, day TEXT NOT NULL, amount INTEGER NOT NULL, PRIMARY KEY (kind, day))',
      'list_items (list TEXT NOT NULL, item TEXT NOT NULL, position INTEGER NOT NULL, PRIMARY KEY (list, item))',
      'saved_values (name TEXT NOT NULL, json TEXT NOT NULL, PRIMARY KEY (name))',
    ]) {
      v1.execute('CREATE TABLE $t');
    }
    v1.execute("INSERT INTO review_cards VALUES ('word', '你', 3, $today), ('word', '好', 6, ${today + 9}), ('geo', 'p:yunnan', 2, ${today - 1})");
    v1.execute("INSERT INTO tallies VALUES ('trouble', '你', 4)");
    v1.execute("INSERT INTO saved_values VALUES ('importedFromPrefs', 'true'), ('xp', '120')");
    v1.execute('PRAGMA user_version = 1');
    v1.close();

    for (var i = 0; i < 2; i++) {
      final db = AppDatabase(NativeDatabase(file));
      final store = await ProgressStore.open(db);
      final ni = store.cards('word')['你']!, hao = store.cards('word')['好']!;
      expect((ni.due, ni.stability, ni.difficulty), (today, 4, 7));
      expect((hao.due, hao.stability), (today + 9, 30));
      expect(store.cards('geo')['p:yunnan']!.due, today - 1);
      expect(store.value<int>('xp'), 120);
      await db.close();
    }
    dir.deleteSync(recursive: true);
  });

  test('words with an English meaning in common are never offered as each other\'s wrong answer', () {
    Word w(String h) => wordFor(h)!;
    expect(sameMeaning(w('这儿'), w('这里')), isTrue);
    expect(sameMeaning(w('他们'), w('她们')), isTrue);
    expect(sameMeaning(w('你'), w('好')), isFalse);
    final here = w('这儿');
    for (var seed = 0; seed < 30; seed++) {
      final step = reviewStep(here, [here, w('这里'), w('那儿'), w('哪儿'), w('你'), w('好')], Random(seed));
      final labels = step.options.map((o) => o.label);
      expect(labels, isNot(containsAll([here.hanzi, '这里'])));
      expect(labels.toSet(), hasLength(4));
    }
    // Every course word still gets four different answers.
    for (final x in allWords) {
      final step = reviewStep(x, const [], Random(1));
      expect(step.options.map((o) => o.label).toSet(), hasLength(4), reason: x.hanzi);
    }
  });

  group('textbook characters', () {
    test('finishing a lesson puts them on the review list, sharing the card of a course word', () async {
      final p = await learner({});
      final lesson = tbLessons.first;
      await p.finishTextbook(lesson.id, 10, answers: {for (final c in lesson.chars) c.char: false});
      final words = {for (final c in lesson.chars) if (tbDeck(c) == 'word') c.char};
      final others = {for (final c in lesson.chars) if (tbDeck(c) == 'tb') c.char};
      expect(p.dueWords.map((w) => w.hanzi).toSet(), words);
      expect(p.dueTextbookChars.toSet(), others);
      expect(words, isNotEmpty);
    });

    test('lessons finished before are added once, spread over two weeks', () async {
      final p = await learner({'tbDone': [for (final l in tbLessons) l.id]});
      expect(dueCount(p), 0, reason: 'nothing piles up on the first day');
      for (final c in [for (final l in tbLessons) ...l.chars]) {
        if (tbDeck(c) == 'word') expect(p.isInReview(wordFor(c.char)!), isTrue, reason: c.char);
      }
    });

    test('every character has a question with one right answer', () {
      for (final c in [for (final l in tbLessons) ...l.chars]) {
        for (var seed = 0; seed < 4; seed++) {
          final s = tbReviewStep(tbCharFor(c.char)!, Random(seed));
          expect(s.options.map((o) => o.label).toSet(), hasLength(s.options.length), reason: c.char);
          expect(s.correct, inInclusiveRange(0, s.options.length - 1));
        }
      }
    });
  });

  group('daily review', () {
    /// A learner with cards due in every deck.
    Future<Progress> withDue({int words = 3, int places = 2, int chars = 2}) async {
      final p = await learner({
        'review': jsonEncode({for (final w in allWords.take(words)) w.hanzi: [2, today]}),
        'geoReview': jsonEncode({for (final x in geoPlaces.take(places)) 'p:${x.id}': [2, today]}),
      });
      final own = {for (final l in tbLessons) for (final c in l.chars) if (tbDeck(c) == 'tb') c.char};
      for (final c in own.take(chars)) {
        await p.recordReview('tb', c, false);
      }
      return p;
    }

    test('mixes everything that is due, and gives each deck its share when there is too much', () async {
      var p = await withDue();
      var round = dailyReview(p, random: Random(1));
      expect(dueCount(p), 7);
      expect(round, hasLength(7));
      expect(round.whereType<WordReview>(), hasLength(3));
      expect(round.whereType<GeoReview>(), hasLength(2));
      expect(round.whereType<TextbookReview>(), hasLength(2));

      p = await withDue(words: 90, places: 10, chars: 1);
      round = dailyReview(p, random: Random(1));
      expect(round, hasLength(reviewRoundSize));
      expect(round.whereType<GeoReview>(), hasLength(2));
      expect(round.whereType<TextbookReview>(), hasLength(1));
      expect(round.map((r) => r.item).toSet(), hasLength(reviewRoundSize));
    });

    /// The lit-up place on the map never stops pulsing, so pumpAndSettle can't be used.
    Future<void> settle(WidgetTester t) async {
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 150));
      }
    }

    /// Answers the card on the screen.
    Future<void> answer(WidgetTester t, bool right) async {
      final s = t.state<DailyReviewScreenState>(find.byType(DailyReviewScreen));
      switch (s.current) {
        case WordReview(:final step) || TextbookReview(:final step):
          final i = right ? step.correct : (step.correct + 1) % step.options.length;
          await t.tap(find.text('${i + 1}').last);
          await settle(t);
          await t.tap(find.text('CHECK'));
        case GeoReview(:final question):
          await t.enterText(find.byType(TextField), right ? question.answer.hanzi : 'wrong');
          await t.pump();
          await t.tap(find.text('CHECK'));
      }
      await settle(t);
      final go = find.text('FINISH').evaluate().isEmpty ? find.text('CONTINUE') : find.text('FINISH');
      await t.ensureVisible(go);
      await t.tap(go);
      await settle(t);
    }

    testWidgets('missed cards come back until they are right, then nothing is due', (t) async {
      final p = await withDue();
      final xp = p.xp;
      await t.binding.setSurfaceSize(const Size(1200, 1400));
      await t.pumpWidget(MaterialApp(home: DailyReviewScreen(progress: p)));
      await settle(t);
      expect(find.text('Daily review · 1 of 7'), findsOneWidget);
      for (var i = 0; i < 7; i++) {
        await answer(t, i.isEven); // miss three of the seven
      }
      expect(find.text('Daily review · the ones you missed'), findsOneWidget);
      expect(dueCount(p), 3);
      for (var i = 0; i < 3; i++) {
        await answer(t, true);
      }
      expect(find.text('All done for today! 太棒了!'), findsOneWidget);
      expect(dueCount(p), 0);
      expect(p.xp, xp + 5 + 4);
      expect(p.count('practiceRuns'), 1);
      expect(p.geoStats.values.fold(0, (n, s) => n + s.$2), 2, reason: 'second tries are not counted in the totals');
    });

    testWidgets('leaving early keeps the answers given so far', (t) async {
      final p = await withDue(places: 0, chars: 0);
      await t.binding.setSurfaceSize(const Size(900, 1400));
      await t.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => DailyReviewScreen(progress: p))),
            child: const Text('go'),
          ),
        ),
      ));
      await t.tap(find.text('go'));
      await settle(t);
      await answer(t, true);
      await t.pageBack();
      await settle(t);
      expect(find.text('go'), findsOneWidget);
      expect((dueCount(p), p.xp, p.count('practiceRuns')), (2, 1, 0));
    });
  });
}
