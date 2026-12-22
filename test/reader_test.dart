import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/data/course.dart';
import 'package:hanzi_steps/data/hsk_levels.dart';
import 'package:hanzi_steps/data/reading.dart';
import 'package:hanzi_steps/data/stories.dart';
import 'package:hanzi_steps/db/database.dart';
import 'package:hanzi_steps/logic/dictionary.dart';
import 'package:hanzi_steps/logic/progress.dart';
import 'package:hanzi_steps/logic/reader.dart';
import 'package:hanzi_steps/logic/settings.dart';
import 'package:hanzi_steps/logic/speech.dart';
import 'package:hanzi_steps/logic/srs.dart';
import 'package:hanzi_steps/screens/my_texts_screen.dart';
import 'package:hanzi_steps/screens/text_reader_screen.dart';
import 'package:hanzi_steps/widgets/word_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The reader for the learner's own texts.
void main() {
  setUpAll(() => Dictionary.instance.useBytes(File('assets/dict/cedict.txt').readAsBytesSync()));

  final today = dayNumber(DateTime.now());

  Future<Progress> learner([Map<String, Object> saved = const {}]) async {
    SharedPreferences.setMockInitialValues({'hsk3Moved': true, ...saved});
    Speech.instance.available.value = false;
    await Settings.instance.load();
    return Progress.load();
  }

  String lessonOf(String hanzi) => allLessons.firstWhere((l) => l.words.any((w) => w.hanzi == hanzi)).id;
  List<String> split(String s) => [for (final p in ReaderText.parse(s).paragraphs) ...p.pieces.map((x) => x.text)];

  group('splitting', () {
    test('finds the words a learner knows', () {
      expect(split('我从小学开始学习英语。'), ['我', '从', '小学', '开始', '学习', '英语', '。']);
      expect(split('她不是中国人'), ['她', '不', '是', '中国', '人']);
      expect(split('我看了一个电影'), ['我', '看', '了', '一', '个', '电影']);
      expect(split('这个不用买'), ['这个', '不用', '买'], reason: 'words on an HSK list stay whole');
      expect(split('太好了！'), ['太', '好', '了', '！']);
      expect(split('我們在學校學習漢語'), ['我們', '在', '學校', '學習', '漢語']);
      expect(split('他用iPhone 15打电话'), ['他', '用', 'iPhone 15', '打电话']);
    });

    test('puts names back together and does not count them', () {
      List<String> names(String s) => [
            for (final p in ReaderText.parse(s).paragraphs)
              for (final x in p.pieces)
                if (x.kind == PieceKind.name) x.text,
          ];
      expect(names('王朋和李友在学校。'), ['王朋', '李友']);
      expect(names('张小明和小丽是同学'), ['张小明', '小丽']);
      expect(names('王老师姓王'), ['王', '王']);
      expect(names('这张桌子很大，小狗在下面'), isEmpty);
    });

    test('keeps every character, and cuts long paragraphs after a sentence', () {
      final long = '我喜欢看书。你呢？' * 80;
      final text = ReaderText.parse('$long\r\n\n  第二段 has English, too.  ');
      expect(text.paragraphs.map((p) => p.text).join(), '$long第二段 has English, too.');
      expect(text.paragraphs.length, greaterThan(3));
      for (final p in text.paragraphs.where((p) => p.continues)) {
        expect(p.text, matches(r'[。？]$'));
      }
      expect(text.paragraphs[text.paragraphs.length - 2].continues, isFalse, reason: 'the last part of a paragraph');
    });

    test('knows the sentence of each word', () {
      final p = ReaderText.parse('你好！我在北京工作，很忙。你呢？').paragraphs.single;
      final at = p.pieces.indexWhere((x) => x.text == '工作');
      expect(p.sentenceAt(at), '我在北京工作，很忙。');
      expect(p.sentenceAt(0), '你好！');
    });
  });

  group('what counts as known', () {
    test('nothing yet: new at your level, or above it', () async {
      final k = WordKnowledge(await learner(), level: 2);
      expect(k.of('学习'), WordStatus.fresh);
      expect(k.of('外交'), WordStatus.above);
      expect(WordKnowledge(await learner(), level: 6).of('外交'), WordStatus.fresh);
      expect(k.of('食肉动物'), WordStatus.above);
    });

    test('words of a finished lesson are known, unless they were forgotten', () async {
      final p = await learner({'completed': [lessonOf('学习')]});
      expect(WordKnowledge(p, level: 1).of('学习'), WordStatus.known);
      await p.recordReview('word', '学习', true);
      expect(WordKnowledge(p, level: 1).of('学习'), WordStatus.known, reason: 'one right answer, short wait');
      await p.recordReview('word', '学习', false);
      expect(WordKnowledge(p, level: 1).of('学习'), WordStatus.learning, reason: 'forgotten, due today');
      await p.recordReview('word', '学习', true);
      expect(p.dueWords.where((w) => w.hanzi == '学习'), isEmpty);
      expect(WordKnowledge(p, level: 1).of('学习'), WordStatus.learning, reason: 'forgotten once: has to be relearned');
    });

    test('added words are learning until they last a week', () async {
      final p = await learner({
        'review': jsonEncode({'你': [3, today + 3], '好': [4, today + 5], '我': [6, today], '们': [1, today + 1]}),
      });
      final k = WordKnowledge(p, level: 1);
      expect(k.of('你'), WordStatus.learning, reason: 'four days');
      expect(k.of('好'), WordStatus.known, reason: 'seven days');
      expect(k.of('我'), WordStatus.learning, reason: 'well remembered, but due today');
      await p.addToReview(wordFor('学习')!);
      expect(WordKnowledge(p, level: 1).of('学习'), WordStatus.learning, reason: 'just added');
    });

    test('a word can be marked as known by hand, and unmarked', () async {
      final p = await learner();
      await p.setKnown('外交', true);
      expect(WordKnowledge(p, level: 1).of('外交'), WordStatus.known);
      await p.setKnown('外交', false);
      expect(WordKnowledge(p, level: 1).of('外交'), WordStatus.above);
    });

    test('traditional characters and words made of known words follow what you know', () async {
      final p = await learner();
      for (final w in ['学习', '生日', '快乐', '听', '不', '懂', '回', '家', '十', '二', '月', '玩']) {
        await p.setKnown(w, true);
      }
      final k = WordKnowledge(p, level: 3);
      for (final w in ['學習', '生日快乐', '听不懂', '回家', '十二月', '玩儿']) {
        expect(k.of(w), WordStatus.known, reason: w);
      }
      expect(k.of('喝酒'), WordStatus.fresh, reason: 'as well as the part known least');
      expect(transparentParts('上海'), isNull, reason: 'a name');
      expect(transparentParts('北京大学'), ['北京', '大学']);
      expect(transparentParts('第二次'), ['第', '二', '次']);
      expect(transparentParts('特朗普'), isNull);
      expect(transparentParts('东西'), isNull, reason: 'on an HSK list: more than its parts');
    });

    test('textbook characters count too', () async {
      final p = await learner({'tbDone': ['tb1']});
      expect(p.taughtWords, isNotNull);
      await p.recordReview('tb', '棉', true);
      expect(p.wordCards.containsKey('棉'), isTrue);
    });
  });

  group('grade', () {
    test('gives the stories and articles of the app about the level they were written for', () async {
      final k = WordKnowledge(await learner(), level: 3);
      int grade(Iterable<StoryParagraph> ps) => TextGrade.of(ReaderText.parse(ps.map((p) => p.text).join('\n')), k).level;
      for (final (id, level) in [('shopping', 1), ('birthday', 1), ('train-trip', 2), ('sick-day', 2), ('panda-zoo', 3)]) {
        expect(grade(stories.firstWhere((s) => s.id == id).paragraphs), level, reason: id);
      }
      for (final a in readingArticles) {
        expect(grade(a.paragraphs), inInclusiveRange(a.level - 1, a.level + 1), reason: a.id);
      }
    });

    test('counts every word and lists the new ones, at your level first', () async {
      final p = await learner({'completed': [for (final l in lessonsOf(1)) l.id]});
      final text = ReaderText.parse('我的朋友在外交部工作。外交部很大。他喜欢颜色。');
      final g = TextGrade.of(text, WordKnowledge(p, level: 2));
      expect(g.words, 12);
      expect(g.byStatus.values.reduce((a, b) => a + b), 12);
      expect(g.newWords.map((w) => (w.hanzi, w.count, w.status)),
          [('颜色', 1, WordStatus.fresh), ('外交部', 2, WordStatus.above)]);
      expect(g.newWords.last.sentence, '我的朋友在外交部工作。');
      expect(g.share(WordStatus.known), closeTo(9 / 12, 0.001));
    });

    test('labels levels 7 to 9 together', () {
      expect(hskLevelOf('外交部'), isNull);
      expect(hskLabel(hskAdvanced), 'HSK 7–9');
      expect(hskLabel(3), 'HSK 3');
    });
  });

  test('texts, marks and added words are still there after a restart; reset keeps the texts', () async {
    final dir = Directory.systemTemp.createTempSync('hanzi_texts');
    final inMemory = Progress.openDatabase;
    addTearDown(() {
      Progress.openDatabase = inMemory;
      dir.deleteSync(recursive: true);
    });
    late AppDatabase db;
    Progress.openDatabase = () => db = AppDatabase(NativeDatabase(File('${dir.path}/t.sqlite')));
    var p = await learner();
    final a = await p.addText('One', '你好');
    await p.addText('Two', '再见');
    await p.finishText(a, 10);
    await p.finishText(a, 10); // counts once
    await p.setKnown('外交', true);
    final words = [for (final w in allWords.take(25)) (w, null as String?)];
    await p.addAllToReview(words);
    expect(p.dueWords, hasLength(10), reason: 'ten a day');
    await db.close();

    p = await Progress.load();
    expect(p.texts.map((t) => (t.title, t.finished)), [('Two', false), ('One', true)]);
    expect(p.xp, 10);
    expect(p.markedKnown, {'外交'});
    await p.deleteText(p.texts.first);
    await p.reset();
    expect(p.markedKnown, isEmpty);
    await db.close();
    p = await Progress.load();
    expect(p.texts.single.title, 'One');
    await db.close();
  });

  group('screens', () {
    Future<void> pump(WidgetTester t, Widget home) async {
      await t.binding.setSurfaceSize(const Size(1000, 1600));
      await t.pumpWidget(MaterialApp(home: home));
      await t.pumpAndSettle();
    }

    testWidgets('paste a text, read it, add a word and mark another as known', (t) async {
      final p = await learner({'completed': [for (final l in lessonsOf(1)) l.id]});
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        return call.method == 'Clipboard.getData' ? {'text': '我的朋友在外交部工作。他喜欢颜色。'} : null;
      });
      await pump(t, MyTextsScreen(progress: p));
      expect(find.text('Read anything in Chinese'), findsOneWidget);
      await t.tap(find.text('ADD A TEXT'));
      await t.pumpAndSettle();
      expect(t.widget<FilledButton>(find.ancestor(of: find.text('READ IT'), matching: find.byWidgetPredicate((w) => w is FilledButton))).enabled, isFalse);
      await t.tap(find.text('PASTE'));
      await t.pumpAndSettle();
      expect(find.text('15 Chinese characters'), findsOneWidget);
      await t.tap(find.text('READ IT'));
      await t.pumpAndSettle();

      // The reader: known words are plain, the others are marked and have pinyin.
      expect(find.byType(TextReaderScreen), findsOneWidget);
      TextStyle style(String w) => t.widget<Text>(find.text(w)).style!;
      expect(style('朋友').decoration, isNull);
      expect(style('外交部').decorationStyle, TextDecorationStyle.dotted);
      expect(style('颜色').decorationStyle, TextDecorationStyle.dotted, reason: 'HSK 2, and the level is 1');
      expect(find.text('Wàijiāobù'), findsOneWidget);
      expect(find.text('péngyou'), findsNothing);

      // Tap: the popup, and the word goes on the review list with its sentence.
      await t.tap(find.text('外交部'));
      await t.pumpAndSettle();
      expect(find.text('I know this'), findsOneWidget);
      await t.tap(find.text('Add to daily review'));
      await t.pumpAndSettle();
      await t.tapAt(const Offset(10, 10));
      await t.pumpAndSettle();
      expect(find.byType(WordDetails), findsNothing);
      expect(style('外交部').decorationStyle, TextDecorationStyle.dashed, reason: 'learning now');
      expect(p.sentenceFor(p.addedWord('外交部')!), '我的朋友在外交部工作。');

      // Hold: known.
      await t.longPress(find.text('颜色'));
      await t.pumpAndSettle();
      expect(style('颜色').decoration, isNull);
      expect(p.markedKnown, {'颜色'});
      await t.tap(find.text('UNDO'));
      await t.pumpAndSettle();
      expect(p.markedKnown, isEmpty);

      await t.tap(find.byTooltip('Hide the marks'));
      await t.pumpAndSettle();
      expect(style('颜色').decoration, isNull);

      await t.tap(find.text("I'VE READ IT"));
      await t.pumpAndSettle();
      expect(find.text('You have read this text.'), findsOneWidget);
      expect(p.xp, 10);
    });

    testWidgets('sort the new words of a text', (t) async {
      final p = await learner();
      Settings.instance.readerLevel = 2;
      final text = await p.addText('Colours', '我喜欢红色和白色。外交部很大。');
      await pump(t, TextReaderScreen(progress: p, text: text));
      await t.tap(find.textContaining('New words ('));
      await t.pumpAndSettle();
      final before = find.byTooltip('Add to daily review').evaluate().length;
      expect(before, greaterThan(4));
      await t.tap(find.byTooltip('I know this').first);
      await t.pumpAndSettle();
      expect(p.markedKnown, hasLength(1));
      await t.tap(find.textContaining('at your level').last);
      await t.pumpAndSettle();
      expect(p.dueWords.map((w) => w.hanzi), containsAll(['红色', '白色']));
      expect(p.dueWords.map((w) => w.hanzi), isNot(contains('外交部')), reason: 'above the level');
      expect(find.text('On your review list'), findsNWidgets(before - 2));
    });

    testWidgets('a text without Chinese cannot be saved, and a text can be deleted', (t) async {
      final p = await learner();
      await pump(t, AddTextScreen(progress: p));
      await t.enterText(find.byKey(const ValueKey('textContent')), 'Hello there');
      await t.pump();
      expect(find.text('There is no Chinese in this text.'), findsOneWidget);
      await p.addText('Old', '你好，世界。');
      await pump(t, MyTextsScreen(key: const ValueKey('list'), progress: p));
      expect(find.text('Old'), findsOneWidget);
      await t.tap(find.byTooltip('Delete'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Delete'));
      await t.pumpAndSettle();
      expect(p.texts, isEmpty);
    });

    testWidgets('a very long text opens quickly and scrolls', (t) async {
      final p = await learner();
      final text = await p.addText('Long', '我从小学开始学习英语，现在每天都看书。' * 1500);
      final watch = Stopwatch()..start();
      await pump(t, TextReaderScreen(progress: p, text: text));
      expect(watch.elapsed, lessThan(const Duration(seconds: 8)));
      await t.drag(find.byType(ListView), const Offset(0, -3000));
      await t.pumpAndSettle();
      expect(find.text('小学'), findsWidgets);
    });
  });
}
