import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/data/course.dart';
import 'package:hanzi_steps/data/hsk_levels.dart';
import 'package:hanzi_steps/data/stories.dart';
import 'package:hanzi_steps/db/database.dart';
import 'package:hanzi_steps/logic/daily_review.dart';
import 'package:hanzi_steps/logic/dictionary.dart';
import 'package:hanzi_steps/logic/progress.dart';
import 'package:hanzi_steps/logic/settings.dart';
import 'package:hanzi_steps/logic/speech.dart';
import 'package:hanzi_steps/screens/my_words_screen.dart';
import 'package:hanzi_steps/screens/stories_screen.dart';
import 'package:hanzi_steps/widgets/hanzi_text.dart';
import 'package:hanzi_steps/widgets/word_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The offline dictionary (CC-CEDICT) and the word popup.
void main() {
  final dict = Dictionary.instance;
  setUpAll(() => dict.useBytes(File('assets/dict/cedict.txt').readAsBytesSync()));

  Future<Progress> fresh() async {
    SharedPreferences.setMockInitialValues({});
    Speech.instance.available.value = false;
    await Settings.instance.load();
    return Progress.load();
  }

  group('dictionary', () {
    test('finds words, with their tone marks and meanings', () {
      final teacher = dict.lookup('老师').single;
      expect((teacher.pinyin, teacher.traditional), ('lǎoshī', '老師'));
      expect(teacher.meanings.first, 'teacher');
      expect(dict.lookup('女儿').first.pinyin, "nǚ'ér");
      expect(dict.lookup('没有这个词典'), isEmpty);
      expect(dict.lookup(''), isEmpty);
    });

    test('the likeliest reading comes first', () {
      for (final (word, pinyin) in [('的', 'de'), ('行', 'xíng'), ('绿', 'lǜ'), ('个', 'gè'), ('打', 'dǎ'), ('王', 'wáng')]) {
        expect(dict.lookup(word).first.pinyin, pinyin, reason: word);
      }
      expect(dict.lookup('行').map((e) => e.pinyin), containsAll(['xíng', 'háng']));
    });

    test('traditional characters lead to the simplified word', () {
      expect(dict.lookup('漢字').map((e) => e.hanzi).toSet(), {'汉字'});
      expect(dict.lookup('隻').first.pinyin, 'zhī');
    });

    test('has every word of the HSK 1 to 6 lists', () {
      expect([for (final l in hskSyllabus.values) ...l.where((w) => dict.lookup(w).isEmpty)], isEmpty);
    });

    test('no numbered pinyin or old-style references are left in the entries people see most', () {
      for (final w in [for (final l in hskSyllabus.values) ...l]) {
        for (final e in dict.lookup(w)) {
          final all = '${e.pinyin} ${e.meanings.join(' ')}';
          expect(RegExp(r'\[[a-z]|(?<!\{)\b[a-z]+[1-5]\b|u:').hasMatch(all), isFalse, reason: '$w: $all');
          expect(e.shortMeaning.trim(), isNotEmpty, reason: w);
        }
      }
    });

    test('splits a sentence into words', () {
      expect(dict.split('我在图书馆学习汉语'), ['我', '在', '图书馆', '学习', '汉语']);
      expect(dict.split('他们明天去北京大学'), ['他们', '明天', '去', '北京大学']);
      expect(dict.split('研究生命起源'), ['研究', '生命', '起源'], reason: 'not 研究生 + 命');
      expect(dict.wordAt('你好，我是学生。', 5), '学生');
      expect(dict.wordAt('你好，我是学生。', 2), isNull, reason: 'a comma');
      expect(dict.wordAt('我是学生', 2, words: ['我是', '学', '生']), '学', reason: 'given words win');
    });

    test('light tones and tone changes are the same reading, other tones are not', () {
      expect(sameReading('这里', 'zhèli', 'zhèlǐ'), isTrue);
      expect(sameReading('不错', 'búcuò', 'bùcuò'), isTrue);
      expect(sameReading('一起', 'yìqǐ', 'yīqǐ'), isTrue);
      expect(sameReading('只', 'zhī', 'zhǐ'), isFalse);
      expect(sameReading('长', 'cháng', 'zhǎng'), isFalse);
    });
  });

  group('added words', () {
    test('a dictionary word can be reviewed and saved, and is still there after a restart', () async {
      final dir = Directory.systemTemp.createTempSync('hanzi_words');
      final inMemory = Progress.openDatabase;
      late AppDatabase db;
      Progress.openDatabase = () => db = AppDatabase(NativeDatabase(File('${dir.path}/w.sqlite')));
      var p = await fresh();
      final e = dict.lookup('外交').first;
      final w = Word(e.hanzi, e.pinyin, e.shortMeaning);
      expect(wordFor('外交'), isNull, reason: 'pick a word the course does not teach');
      expect(await p.addToReview(w, sentence: '他在外交部工作。'), isTrue);
      expect(await p.addToReview(w), isFalse);
      await p.toggleMyWord('外交', word: w);
      await db.close();

      p = await Progress.load();
      expect(p.isInReview(w), isTrue);
      expect(MyWordsScreen.wordsOf(p).single.meaning, w.meaning);
      final item = dailyReview(p).single as WordReview;
      expect((item.item, item.sentence), ('外交', '他在外交部工作。'));
      expect(item.step.options, hasLength(4));
      await p.recordReview('word', item.item, true);
      expect(dueCount(p), 0);
      expect(p.wordsLearned, 1);
      await p.reset();
      expect(p.addedWord('外交'), isNull);
      await db.close();
      Progress.openDatabase = inMemory;
      dir.deleteSync(recursive: true);
    });

    test('another reading of a course word gets a card of its own', () async {
      final p = await fresh();
      final animals = Word('只', storyExtras['只']!.$1, storyExtras['只']!.$2), only = wordFor('只')!;
      await p.addToReview(animals);
      expect((p.isInReview(animals), p.isInReview(only)), (true, false));
      await p.addToReview(only);
      expect(p.dueWords.map((w) => w.pinyin).toSet(), {'zhī', 'zhǐ'});
      await p.recordReview('word', p.cardFor(animals), true);
      expect(p.dueWords.single.pinyin, 'zhǐ');
    });
  });

  group('word popup', () {
    Future<Progress> show(WidgetTester t, Widget child) async {
      final p = await fresh();
      await t.binding.setSurfaceSize(const Size(900, 1600));
      await t.pumpWidget(MaterialApp(
        builder: (context, c) => ProgressScope(progress: p, child: c!),
        home: Scaffold(body: Center(child: child)),
      ));
      return p;
    }

    /// Taps the [index]th character of a text. The test font draws every character as a square.
    Future<void> tapChar(WidgetTester t, String text, int index, double size) async {
      final box = t.getTopLeft(find.text(text));
      await t.tapAt(box + Offset(size * (index + 0.5), size / 2));
      await t.pumpAndSettle();
    }

    testWidgets('tapping a word in any text opens it, and it can be added to the review', (t) async {
      const text = '他在外交部工作。';
      final p = await show(t, const HanziText(text, style: TextStyle(fontSize: 30)));
      await tapChar(t, text, 3, 30);
      expect(find.byType(WordDetails), findsOneWidget);
      expect(find.text('外交部'), findsOneWidget);
      await t.tap(find.text('Add to daily review'));
      await t.pumpAndSettle();
      expect(find.text('On your review list'), findsOneWidget);
      expect(p.sentenceFor(p.addedWord('外交部')!), text);
      // Its characters open in the same popup, with a way back.
      await t.tap(find.text('外').first);
      await t.pumpAndSettle();
      expect(find.text('HSK words with 外'), findsOneWidget);
      await t.tap(find.byTooltip('Back to 外交部'));
      await t.pumpAndSettle();
      expect(find.text('外交部'), findsOneWidget);
      expect(find.byType(WordDetails), findsOneWidget);
    });

    testWidgets('a tap beside the Chinese does something else', (t) async {
      var other = 0;
      await show(t, HanziText('A 比 B', style: const TextStyle(fontSize: 30), onOther: () => other++));
      await tapChar(t, 'A 比 B', 0, 30);
      expect(find.byType(WordDetails), findsNothing);
      expect(other, 1);
      await tapChar(t, 'A 比 B', 2, 30);
      expect(find.byType(WordDetails), findsOneWidget);
    });

    testWidgets('a course word shows its lesson, level, examples and dictionary entry', (t) async {
      final p = await show(t, const SizedBox());
      showWordSheet(t.element(find.byType(SizedBox).first), p, '老师').ignore();
      await t.pumpAndSettle();
      for (final s in ['lǎoshī', 'HSK 1', 'Traditional: 老師', 'Characters', 'Dictionary', 'Examples']) {
        expect(find.text(s), findsAtLeastNWidgets(1), reason: s);
      }
      expect(find.textContaining('CC-CEDICT'), findsOneWidget);
    });

    testWidgets('each character is read the way it is in the word', (t) async {
      final p = await show(t, const SizedBox());
      showWordSheet(t.element(find.byType(SizedBox).first), p, '银行').ignore();
      await t.pumpAndSettle();
      expect(find.text('háng'), findsOneWidget);
      expect(find.text('xíng'), findsNothing);
      expect(find.textContaining('Counted with 家 (jiā), 个 (gè)'), findsOneWidget);
      await t.tap(find.text('háng'));
      await t.pumpAndSettle();
      expect(p.dueWords, isEmpty);
      await t.tap(find.text('Add to daily review'));
      await t.pumpAndSettle();
      expect(p.dueWords.single.pinyin, 'háng', reason: 'not the xíng of the course');
    });

    testWidgets('in a story, the word is shown as it is used there', (t) async {
      final story = stories.firstWhere((s) => s.paragraphs.any((p) => p.tokens.contains('只')));
      final p = await show(t, const SizedBox());
      await t.binding.setSurfaceSize(const Size(900, 3000));
      await t.pumpWidget(MaterialApp(home: StoryReaderScreen(story: story, progress: p)));
      await t.pumpAndSettle();
      await t.tap(find.text('只').first);
      await t.pumpAndSettle();
      expect(find.descendant(of: find.byType(WordDetails), matching: find.text(storyExtras['只']!.$2)), findsOneWidget);
      await t.tap(find.text('Add to daily review'));
      await t.pumpAndSettle();
      expect(p.dueWords.single.pinyin, 'zhī');
      expect(p.sentenceFor(p.dueWords.single), contains('只'));
    });

    testWidgets('the mouse turns into a hand over tappable text', (t) async {
      await show(t, const HanziText('你好'));
      final g = await t.createGesture(kind: PointerDeviceKind.mouse);
      await g.addPointer(location: t.getCenter(find.text('你好')));
      await t.pump();
      expect(RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1), SystemMouseCursors.click);
    });
  });
}
