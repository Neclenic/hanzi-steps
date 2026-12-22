import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/data/course.dart';
import 'package:hanzi_steps/data/integrated_chinese.dart';
import 'package:hanzi_steps/data/textbook.dart';
import 'package:hanzi_steps/logic/dictionary.dart';
import 'package:hanzi_steps/logic/integrated_chinese.dart';
import 'package:hanzi_steps/logic/pinyin_input.dart';
import 'package:hanzi_steps/logic/progress.dart';
import 'package:hanzi_steps/logic/settings.dart';
import 'package:hanzi_steps/logic/speech.dart';
import 'package:hanzi_steps/logic/textbook.dart';
import 'package:hanzi_steps/screens/integrated_chinese_screen.dart';
import 'package:hanzi_steps/widgets/quiz_parts.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Progress> _fresh() async {
  SharedPreferences.setMockInitialValues({});
  Speech.instance.available.value = false;
  await Settings.instance.load();
  return Progress.load();
}

Iterable<String> _words(String zh) =>
    zh.split(' ').where((t) => t.isNotEmpty && t != '＿' && !tbPunctuation.contains(t));

/// Words that lessons use without listing them: the numbers (explained in a note of Lesson 2),
/// 没有 (没 and 有), words made of parts that are known, and words a grammar point explains.
const _alsoKnown = {
  1: <String>{},
  2: {'一', '二', '三', '四', '五', '六', '七', '八', '九', '十', '没有'},
  3: {'你们', '他们', '她们', '了', '星期天'},
  4: {'歌', '唱', '舞', '跳', '打', '球', '睡', '觉'},
  5: {'一点儿'},
  6: {'回', '回去', '进去', '年'},
  7: {'有点儿', '考'},
  8: {'洗', '澡', '以外'},
  9: {'的话', '长', '付', '零'},
  10: {'学会', '发', '开', '上', '快要', '久等'},
};

/// Numbers, months and days of the week, explained in Lesson 3.
final _madeOfNumbers = RegExp(r'^([一二三四五六七八九十]{2,}|[一二三四五六七八九十]{1,2}月|星期[一二三四五六])$');
bool _known(Set<String> known, int lesson, String w) => known.contains(w) || lesson >= 3 && _madeOfNumbers.hasMatch(w);

/// Every line with pinyin in a lesson.
Iterable<IcLine> _lines(IcLesson l) => [
      for (final p in l.parts) ...[...p.lines, for (final g in p.grammar) ...g.examples],
      ...l.reading,
    ];

/// The Chinese of the exercises, with gaps filled in.
Iterable<String> _exerciseTexts(IcLesson l) => [
      for (final x in l.listens) x.zh,
      for (final f in l.fills) f.zh.replaceFirst('＿', f.options.first),
      for (final o in l.orders) o.zh,
      for (final a in l.asks) ...[a.zh, ...a.options],
    ];

void main() {
  final dict = Dictionary.instance;
  setUpAll(() => dict.useBytes(File('assets/dict/cedict.txt').readAsBytesSync()));

  group('content', () {
    test('ids and numbers are in order, and never repeat', () {
      expect(icLessons.map((l) => l.id).toSet(), hasLength(icLessons.length));
      expect(icLessons.first.id, 'ic1-01', reason: 'progress is saved under this id');
      for (final l in icLessons) {
        expect(l.parts, hasLength(2), reason: l.title);
        final numbers = [for (final p in l.parts) for (final g in p.grammar) g.number];
        expect(numbers, [for (var i = 1; i <= numbers.length; i++) i], reason: l.title);
        final words = [for (final w in l.vocab) w.hanzi];
        expect(words.toSet(), hasLength(words.length), reason: l.title);
        for (final line in l.parts.expand((p) => p.lines)) {
          expect(icPeople.keys, contains(line.speaker), reason: line.zh);
        }
      }
    });

    test('the lessons have the words and grammar points of the book', () {
      expect([for (final l in icLessons) [for (final p in l.parts) p.vocab.length]], [
        [17, 11], [22, 18], [29, 14], [20, 12], [27, 7], [30, 12], [25, 15], [22, 14], [29, 19], [26, 18], //
      ]);
      expect([for (final l in icLessons) [for (final p in l.parts) p.grammar.length]], [
        [4, 4], [4, 3], [6, 2], [5, 2], [4, 2], [3, 3], [6, 3], [7, 3], [5, 2], [4, 2], //
      ]);
    });

    test('every character has its syllable, and the pinyin is right', () {
      for (final l in icLessons) {
        for (final line in _lines(l)) {
          for (final (token, py) in rubyWords(line.asTbLine)) {
            if (py.isEmpty) continue;
            final said = py.join();
            final readings = [
              ?icWordFor(token)?.pinyin,
              ?wordFor(token)?.pinyin,
              for (final e in dict.lookup(token)) e.pinyin,
              // 二十五 is not in the dictionary, its digits are.
              if (_madeOfNumbers.hasMatch(token)) [for (final c in token.split('')) dict.lookup(c).first.pinyin].join(),
            ];
            expect(readings.any((r) => sameReading(token, r, said)), isTrue, reason: '$token $said in ${line.zh}: $readings');
          }
        }
      }
    });

    test('不 and 一 are written the way they are said', () {
      for (final l in icLessons) {
        for (final line in _lines(l)) {
          final chars = line.asTbLine.text.split('').where((c) => !tbPunctuation.contains(c)).toList();
          final syl = line.asTbLine.syllables;
          for (final (i, c) in chars.indexed) {
            if (i + 1 >= chars.length) continue;
            final next = _fourth(syl[i + 1]);
            // Not across a comma or a full stop.
            final joined = line.asTbLine.text.contains('$c${chars[i + 1]}');
            // 对不起 is said with a light 不.
            if (c == '不' && joined && (i == 0 || chars[i - 1] != '对')) expect(syl[i], next ? 'bú' : 'bù', reason: line.zh);
            if (c == '一' && joined) {
              // In numbers, dates and "first" it keeps its own tone: 十一, 一月, 星期一, 第一.
              final before = i == 0 ? '' : chars[i - 1], after = chars[i + 1];
              final number = '一二三四五六七八九十'.contains(after) || after == '月' && syl[i] == 'yī';
              if (!number && !'十期第'.contains(before)) expect(syl[i], next ? 'yí' : 'yì', reason: line.zh);
            }
          }
        }
      }
    });

    test('words have the pinyin of the dictionary', () {
      for (final l in icLessons) {
        for (final w in l.vocab.where((w) => !w.isPerson)) {
          final readings = [for (final e in dict.lookup(w.hanzi)) e.pinyin, ?wordFor(w.hanzi)?.pinyin];
          if (readings.isEmpty) {
            expect(['大哥', '大姐', '二姐'], contains(w.hanzi), reason: '${w.hanzi} is not in the dictionary');
            continue;
          }
          expect(readings.any((r) => sameReading(w.hanzi, r, w.pinyin)), isTrue, reason: '${w.hanzi} ${w.pinyin}: $readings');
        }
      }
    });

    test('dialogues use only words learned by then', () {
      final known = <String>{...icPeople.keys};
      for (final l in icLessons) {
        known.addAll(_alsoKnown[l.number]!);
        for (final p in l.parts) {
          known.addAll(p.vocab.map((w) => w.hanzi));
          for (final line in [...p.lines, for (final g in p.grammar) ...g.examples]) {
            expect(_words(line.zh).where((w) => !_known(known, l.number, w)), isEmpty, reason: 'Lesson ${l.number}, ${line.zh}');
          }
        }
        for (final zh in [for (final x in l.reading) x.zh, ..._exerciseTexts(l), for (final f in l.fills) ...f.options]) {
          expect(_words(zh).where((w) => !_known(known, l.number, w)), isEmpty, reason: 'Lesson ${l.number}, $zh');
        }
      }
    });

    test('every word is used in a sentence of its lesson', () {
      for (final l in icLessons) {
        final used = {
          for (final line in _lines(l)) ..._words(line.zh),
          for (final zh in _exerciseTexts(l)) ..._words(zh),
          for (final t in l.translations) ...t.answers.first.$1.split(''),
        };
        // 没 is met inside 没有, 李 and 王 in the translations, 大学 inside 大学生, 公共 inside 公共汽车…
        const inside = {'没', '大学', '公共', '出租', '电子', '高速', '公路'};
        expect(l.vocab.where((w) => !w.isPerson && !used.contains(w.hanzi) && !inside.contains(w.hanzi)).map((w) => w.hanzi),
            isEmpty, reason: 'Lesson ${l.number}');
      }
    });
  });

  test('a word opens with the reading it has in the sentence', () {
    Word? tap(int lesson, String zh, String token) =>
        icWordIn(_lines(icLessons[lesson - 1]).firstWhere((l) => l.zh.contains(zh)), token);
    expect(tap(6, '我 现在 得 回家', '得')?.pinyin, 'děi');
    expect(tap(7, '写 得 真 漂亮', '得')?.pinyin, 'de');
    expect(tap(8, '还 得 练习', '得')?.pinyin, 'děi');
    expect(tap(3, '十月 十七 号', '十月')?.meaning, isNotEmpty, reason: 'dates come from the dictionary');
    // Every word of every text says something when it is tapped.
    for (final l in icLessons) {
      for (final line in _lines(l)) {
        for (final w in _words(line.zh)) {
          final word = icWordIn(line, w);
          if (word == null) expect(_madeOfNumbers.hasMatch(w), isTrue, reason: '$w in ${line.zh}');
        }
      }
    }
  });

  group('exercises', () {
    test('have one right answer among different ones', () {
      for (final l in icLessons) {
        for (final e in IcExercise.values) {
          for (var seed = 0; seed < 5; seed++) {
            final qs = buildIcExercise(l, e, random: Random(seed));
            expect(qs, hasLength(e.count(l)));
            for (final q in qs) {
              switch (q) {
                case TbChoice c:
                  expect(c.options, hasLength(3), reason: c.prompt);
                  expect(c.options.toSet(), hasLength(3), reason: c.prompt);
                case TbBuild b:
                  expect(b.isRight(b.answer), isTrue);
                  expect(b.bank.toSet().length, b.bank.length, reason: '${b.answer}: the same tile twice');
                case TbTyped t:
                  expect(t.task.answers, isNotEmpty);
              }
            }
          }
        }
        // The first option in the data is the right one.
        final fill = buildIcExercise(l, IcExercise.fill, random: Random(1)).first as TbChoice;
        expect(l.fills.map((f) => f.options.first), contains(fill.options[fill.correct]));
      }
    });

    test('word practice asks about every word, and answers can be told apart', () {
      for (final l in icLessons) {
        for (final p in l.parts) {
          for (var seed = 0; seed < 12; seed++) {
            final qs = buildIcWords(l, p, random: Random(seed));
            expect({for (final q in qs) q.tag}, {for (final w in p.vocab) if (!w.isPerson) w.hanzi});
            for (final q in qs) {
              expect(q.options, hasLength(4), reason: q.prompt);
              expect(q.options.toSet(), hasLength(4), reason: '${q.tag}: ${q.options}');
              if (q.listen) {
                final said = pinyinLetters(icWordFor(q.tag!)!.pinyin);
                expect(q.options.where((o) => pinyinLetters(icWordFor(o)!.pinyin) == said), hasLength(1), reason: q.tag);
              }
            }
          }
        }
      }
    });

    test('translations: characters, pinyin with or without tones, and traditional characters', () {
      String simplify(String s) => s.split('').map(dict.simplified).join();
      for (final l in icLessons) {
        for (final t in l.translations) {
          for (final (hanzi, pinyin) in t.answers) {
            // The pinyin spells the characters, one after another.
            final letters = pinyinLetters(pinyin);
            var ends = {0};
            for (final c in hanzi.split('')) {
              final readings = {for (final e in dict.lookup(c)) pinyinLetters(e.pinyin)};
              ends = {
                for (final at in ends)
                  for (final r in readings)
                    if (letters.startsWith(r, at)) at + r.length,
              };
            }
            expect(ends, contains(letters.length), reason: '$hanzi $pinyin');
            expect(checkIcTranslation('$hanzi。', t).ok, isTrue, reason: hanzi);
            expect(checkIcTranslation(' ${hanzi.split('').join(' ')} ？', t).ok, isTrue, reason: hanzi);
            expect(checkIcTranslation(pinyin, t).ok, isTrue, reason: pinyin);
            final plain = checkIcTranslation(pinyinLetters(pinyin), t);
            expect(plain.ok, isTrue, reason: pinyin);
            expect(plain.note, contains('With tones'));
          }
          expect(checkIcTranslation('你好', t).ok, isFalse);
          expect(checkIcTranslation('ni hao', t).ok, isFalse);
          expect(checkIcTranslation('？', t).ok, isFalse);
        }
      }
      final teacher = icLessons.first.translations.firstWhere((t) => t.answers.first.$1 == '我不是老师');
      expect(checkIcTranslation('wo3 bu4 shi4 lao3shi1', teacher).ok, isTrue, reason: '不 may keep its own tone');
      final wrongTone = checkIcTranslation('wo3 bu2 shi4 lao4shi1', teacher);
      expect(wrongTone.ok, isFalse);
      expect(wrongTone.note, contains('not every tone'));
      expect(checkIcTranslation('我不是老師', teacher).ok, isFalse);
      expect(checkIcTranslation('我不是老師', teacher, simplify: simplify).ok, isTrue);
      final photo = icLessons[1].translations.firstWhere((t) => t.answers.first.$1 == '那是谁的照片');
      expect(checkIcTranslation('那是誰的照片？', photo, simplify: simplify).ok, isTrue);
    });
  });

  group('review', () {
    test('a word has one card, shared with the HSK course', () async {
      final p = await _fresh();
      final one = icLessons.first;
      final hsk = allLessons.firstWhere((l) => l.words.any((w) => w.hanzi == '你'));
      await p.finishLesson(hsk, 10, results: {for (final w in hsk.words) w.hanzi: true});
      final before = p.wordCards['你']!;
      final cards = p.wordCards.length;

      await p.finishTrackLesson('ic', one.id, 10, words: icReviewWords(one));
      expect(p.wordCards['你'], before, reason: 'the card it had stays as it is');
      final words = {for (final w in one.vocab) if (!w.isPerson) w.hanzi};
      expect(p.wordCards.keys, containsAll(words));
      final shared = hsk.words.where((w) => words.contains(w.hanzi)).length;
      expect(p.wordCards, hasLength(cards + words.length - shared));
      expect(p.wordCards.keys, isNot(contains('李友')), reason: 'people are not vocabulary');
      expect(p.wordCards.keys.where((k) => k.contains('[')), isEmpty);
      expect(p.taughtWords, containsAll(words));

      // A word the HSK course doesn't teach keeps its meaning and its sentence.
      final two = icLessons[1];
      await p.finishTrackLesson('ic', two.id, 10, words: icReviewWords(two));
      final extra = icReviewWords(two).where((w) => wordFor(w.$1.hanzi) == null).toList();
      expect(extra, isNotEmpty);
      for (final (w, _) in extra) {
        expect(p.addedWord(w.hanzi)?.pinyin, w.pinyin);
      }
    });

    test('practising words answers their cards; the best score stays', () async {
      final p = await _fresh();
      final l = icLessons.first, key = icWordsKey(l, 0);
      expect(p.trackBest(key), isNull);
      await p.finishTrackExercise(key, 14, 16, words: icReviewWords(l), answers: {'你': true, '贵': false});
      expect(p.trackBest(key), 14);
      expect(p.xp, 16);
      expect(p.wordCards.keys, unorderedEquals(['你', '贵']));
      expect(p.wordCards['你']!.due, greaterThan(p.wordCards['贵']!.due));
      await p.finishTrackExercise(key, 9, 11);
      expect(p.trackBest(key), 14);
      await p.reset();
      expect(p.trackBest(key), isNull);
    });
  });

  group('screens', () {
    testWidgets('a lesson fits on a phone and on a wide window, with pinyin and English', (tester) async {
      final p = await _fresh();
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final size in const [Size(360, 760), Size(1200, 900)]) {
        await tester.binding.setSurfaceSize(size);
        for (final l in icLessons) {
          await tester.pumpWidget(MaterialApp(home: IcLessonScreen(key: ValueKey('$size${l.id}'), progress: p, lesson: l)));
          await tester.pumpAndSettle();
          for (final tab in ['Dialogue 1', 'Dialogue 2', 'Reading', 'Exercises']) {
            await tester.tap(find.text(tab));
            await tester.pumpAndSettle();
            if (find.widgetWithText(FilterChip, 'English').evaluate().isNotEmpty && tab == 'Dialogue 1') {
              await tester.tap(find.widgetWithText(FilterChip, 'English'));
              await tester.pumpAndSettle();
            }
            for (var i = 0; i < 12; i++) {
              await tester.drag(find.byType(ListView).first, const Offset(0, -600));
              await tester.pump();
            }
            expect(tester.takeException(), isNull, reason: '$size ${l.title} $tab');
          }
        }
      }
    });

    testWidgets('translate by typing: Enter checks, wrong answers can be overruled', (tester) async {
      final p = await _fresh();
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(900, 1200));
      final l = icLessons.first;
      await tester.pumpWidget(MaterialApp(home: IcLessonScreen(progress: p, lesson: l)));
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Translate'));
      await tester.pumpAndSettle();
      for (var i = 0; i < l.translations.length; i++) {
        final task = l.translations.firstWhere((t) => find.text(t.en).evaluate().isNotEmpty);
        // Typed on the keyboard, without tapping the field: it is ready for every question.
        expect(tester.testTextInput.hasAnyClients, isTrue, reason: 'question ${i + 1} takes no typing');
        tester.testTextInput.enterText(i == 0 ? '你好你好' : task.answers.first.$1);
        await tester.pump();
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        if (i == 0) {
          expect(find.text('Not quite'), findsOneWidget);
          expect(find.textContaining(task.answers.first.$1), findsWidgets);
          await tester.tap(find.text('My answer means the same'));
          await tester.pumpAndSettle();
        }
        expect(find.text('Nice!'), findsOneWidget, reason: task.en);
        await tester.tap(find.text('CONTINUE'));
        await tester.pumpAndSettle();
      }
      expect(p.trackBest(IcExercise.translate.key(l)), l.translations.length);
      await tester.tap(find.text('DONE'));
      await tester.pumpAndSettle();
      expect(find.text('${l.translations.length} / ${l.translations.length}'), findsOneWidget);
    });

    testWidgets('finishing a lesson puts its words into review and marks it done', (tester) async {
      final p = await _fresh();
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(900, 1200));
      await tester.pumpWidget(MaterialApp(home: IntegratedChineseScreen(progress: p)));
      expect(find.text('Lesson 3 · Time and Date'), findsOneWidget);
      await tester.tap(find.text('Lesson 1 · Greetings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Finish the lesson'));
      await tester.pumpAndSettle();
      expect(p.trackDone('ic'), {'ic1-01'});
      expect(p.count('textbookRuns'), 1, reason: 'it counts for the challenge "Finish a textbook lesson"');
      expect(find.byType(IcLessonScreen), findsNothing);
      expect(find.textContaining('26 more words are in your daily review'), findsOneWidget);
      expect(p.dueWords, hasLength(10), reason: 'ten a day');
    });

    testWidgets('a listening question is asked by ear, and written out after the answer', (tester) async {
      final p = await _fresh();
      Speech.instance.available.value = true;
      addTearDown(() => Speech.instance.available.value = false);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(900, 1200));
      final l = icLessons.first;
      await tester.pumpWidget(MaterialApp(home: IcLessonScreen(progress: p, lesson: l)));
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Listening'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Listen again'), findsOneWidget);
      final asked = l.listens.firstWhere((x) => x.options.every((o) => find.text(o).evaluate().isNotEmpty));
      expect(find.text(tbText(asked.zh)), findsNothing);
      await tester.tap(find.widgetWithText(AnswerTile, asked.options.first));
      await tester.pump();
      await tester.tap(find.text('CHECK'));
      await tester.pumpAndSettle();
      expect(find.text(tbText(asked.zh)), findsWidgets);
      expect(find.text('Nice!'), findsOneWidget);
    });
  });
}

/// Whether a syllable has the fourth tone.
bool _fourth(String syllable) => typedTones(syllable).contains(4);
