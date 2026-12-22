// Opens every screen of the app on a small phone with large text, and looks for what goes wrong there:
// things that don't fit, buttons under the phone's own bar, and a text field hidden by the keyboard.

import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/data/course.dart';
import 'package:hanzi_steps/data/dialogues.dart';
import 'package:hanzi_steps/data/geography/modules.dart';
import 'package:hanzi_steps/data/geography/types.dart';
import 'package:hanzi_steps/data/idioms.dart';
import 'package:hanzi_steps/data/integrated_chinese.dart';
import 'package:hanzi_steps/data/listening.dart';
import 'package:hanzi_steps/data/radicals.dart';
import 'package:hanzi_steps/data/stories.dart';
import 'package:hanzi_steps/data/survival.dart';
import 'package:hanzi_steps/data/textbook.dart';
import 'package:hanzi_steps/data/topics.dart';
import 'package:hanzi_steps/db/database.dart' show ImportedText;
import 'package:hanzi_steps/logic/dictionary.dart';
import 'package:hanzi_steps/logic/exam.dart';
import 'package:hanzi_steps/logic/progress.dart';
import 'package:hanzi_steps/logic/settings.dart';
import 'package:hanzi_steps/logic/speech.dart';
import 'package:hanzi_steps/logic/strokes.dart';
import 'package:hanzi_steps/screens/culture_screen.dart';
import 'package:hanzi_steps/screens/daily_review_screen.dart';
import 'package:hanzi_steps/screens/dialogue_screen.dart';
import 'package:hanzi_steps/screens/dictation_screen.dart';
import 'package:hanzi_steps/screens/exam_screen.dart';
import 'package:hanzi_steps/screens/games_screen.dart';
import 'package:hanzi_steps/screens/geography_quiz_screens.dart';
import 'package:hanzi_steps/screens/geography_screen.dart';
import 'package:hanzi_steps/screens/grammar_screen.dart';
import 'package:hanzi_steps/screens/home_screen.dart';
import 'package:hanzi_steps/screens/hsk_path_screen.dart';
import 'package:hanzi_steps/screens/idioms_screen.dart';
import 'package:hanzi_steps/screens/integrated_chinese_screen.dart';
import 'package:hanzi_steps/screens/lesson_screen.dart';
import 'package:hanzi_steps/screens/listening_screen.dart';
import 'package:hanzi_steps/screens/look_alikes_screen.dart';
import 'package:hanzi_steps/screens/measure_words_screen.dart';
import 'package:hanzi_steps/screens/memory_writing_screen.dart';
import 'package:hanzi_steps/screens/my_texts_screen.dart';
import 'package:hanzi_steps/screens/my_words_screen.dart';
import 'package:hanzi_steps/screens/numbers_screen.dart';
import 'package:hanzi_steps/screens/pinyin_chart_screen.dart';
import 'package:hanzi_steps/screens/placement_screen.dart';
import 'package:hanzi_steps/screens/radicals_screen.dart';
import 'package:hanzi_steps/screens/reading_screen.dart';
import 'package:hanzi_steps/screens/settings_screen.dart';
import 'package:hanzi_steps/screens/shadowing_screen.dart';
import 'package:hanzi_steps/screens/speaking_screen.dart';
import 'package:hanzi_steps/screens/stats_screen.dart';
import 'package:hanzi_steps/screens/stories_screen.dart';
import 'package:hanzi_steps/screens/survival_screen.dart';
import 'package:hanzi_steps/screens/synonyms_screen.dart';
import 'package:hanzi_steps/screens/text_reader_screen.dart';
import 'package:hanzi_steps/screens/textbook_screen.dart';
import 'package:hanzi_steps/screens/tone_pairs_screen.dart';
import 'package:hanzi_steps/screens/topics_screen.dart';
import 'package:hanzi_steps/screens/typing_screen.dart';
import 'package:hanzi_steps/screens/weekly_report_screen.dart';
import 'package:hanzi_steps/screens/word_search_screen.dart';
import 'package:hanzi_steps/screens/writing_screen.dart';
import 'package:hanzi_steps/widgets/character_writer.dart';
import 'package:hanzi_steps/widgets/word_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every screen, opened on a small phone.
final _screens = <String, Widget Function(Progress)>{
  'home': (p) => HomeScreen(progress: p),
  'hsk path': (p) => HskPathScreen(progress: p),
  'lesson': (p) => LessonScreen(lesson: allLessons.firstWhere((l) => l.words.isNotEmpty), progress: p),
  'daily review': (p) => DailyReviewScreen(progress: p),
  'ic': (p) => IntegratedChineseScreen(progress: p),
  'ic lesson': (p) => IcLessonScreen(progress: p, lesson: icLessons[1]),
  'textbook': (p) => TextbookScreen(progress: p),
  'textbook lesson': (p) => TbLessonScreen(progress: p, lesson: tbLessons.first),
  'geography': (p) => GeographyScreen(progress: p),
  'geo explore': (p) => GeoExploreScreen(layers: GeoLayer.values.toSet()),
  'geo identify': (p) => GeoIdentifyScreen(progress: p, layers: {GeoLayer.values.first}),
  'geo label': (p) => GeoLabelScreen(progress: p, layers: {GeoLayer.values.first}),
  'geo cards': (p) => GeoCardsScreen(progress: p, module: geoModules.first),
  'my texts': (p) => MyTextsScreen(progress: p),
  'add text': (p) => AddTextScreen(progress: p),
  'reader': (p) => TextReaderScreen(progress: p, text: _text),
  'memory': (p) => MemoryWritingScreen(progress: p),
  'writing': (p) => WritingScreen(progress: p),
  'speaking': (p) => SpeakingScreen(progress: p),
  'shadowing': (p) => ShadowingScreen(progress: p),
  'topics': (p) => TopicsScreen(progress: p),
  'topic': (p) => TopicScreen(progress: p, topic: speakTopics.first),
  'tone pairs': (p) => TonePairsScreen(progress: p),
  'pinyin chart': (p) => PinyinChartScreen(progress: p),
  'typing': (p) => TypingScreen(progress: p),
  'dictation': (p) => DictationScreen(progress: p),
  'numbers': (p) => NumbersScreen(progress: p),
  'number round': (p) => NumberRoundScreen(progress: p),
  'measures': (p) => MeasureWordsScreen(progress: p),
  'look alikes': (p) => LookAlikesScreen(progress: p),
  'synonyms': (p) => SynonymsScreen(progress: p),
  'games': (p) => GamesScreen(progress: p),
  'dialogues': (p) => DialoguesScreen(progress: p),
  'dialogue': (p) => DialogueScreen(dialogue: dialogues.first, progress: p),
  'stories': (p) => StoriesScreen(progress: p),
  'story': (p) => StoryReaderScreen(story: stories.first, progress: p),
  'story quiz': (p) => StoryQuizScreen(story: stories.first, progress: p),
  'idioms': (p) => IdiomsScreen(progress: p),
  'idiom': (p) => IdiomStoryScreen(progress: p, idiom: idioms.first),
  'reading': (p) => ReadingScreen(progress: p),
  'listening': (p) => ListeningScreen(progress: p),
  'listen clip': (p) => ListenClipScreen(progress: p, clip: listenClips.first),
  'survival': (p) => SurvivalScreen(progress: p),
  'phrases': (p) => PhrasePackScreen(progress: p, pack: phrasePacks.first),
  'radicals': (p) => RadicalsScreen(progress: p),
  'radical': (p) => RadicalDetailScreen(progress: p, radical: radicals.first),
  'grammar': (p) => GrammarScreen(progress: p),
  'culture': (p) => CultureScreen(progress: p),
  'my words': (p) => MyWordsScreen(progress: p),
  'word search': (p) => WordSearchScreen(progress: p, initialQuery: '你'),
  'exam intro': (p) => ExamIntroScreen(progress: p),
  'exam': (p) => ExamScreen(progress: p, questions: buildExam(random: Random(1))),
  'placement': (p) => PlacementScreen(progress: p),
  'stats': (p) => StatsScreen(progress: p),
  'report': (p) => WeeklyReportScreen(progress: p),
  'settings': (p) => SettingsScreen(progress: p),
};

late ImportedText _text;

const _size = Size(360, 640), _bar = 48.0, _keyboard = 300.0;

/// What is wrong on the screen now. [atEnd]: the page is scrolled to its end, so nothing may be left
/// under the bar.
Set<String> _problems({required bool atEnd}) {
  final found = <String>{};
  Rect rect(Element e) {
    final box = e.renderObject! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  // Text squeezed into a thin column by something beside it.
  for (final e in find.byType(RichText).hitTestable().evaluate()) {
    final text = (e.widget as RichText).text.toPlainText(), r = rect(e);
    if (text.length > 12 && r.height > r.width * 3) found.add('squeezed: "$text"');
  }
  if (!atEnd) return found;
  bool pressable(Widget w) =>
      w is ButtonStyleButton && w.onPressed != null || w is InkResponse && w.onTap != null || w is IconButton && w.onPressed != null;
  for (final e in find.byWidgetPredicate(pressable).hitTestable().evaluate()) {
    final r = rect(e);
    if (r.bottom <= _size.height - _bar + 1) continue;
    final label = find.descendant(of: find.byWidget(e.widget), matching: find.byType(Text)).evaluate();
    found.add('under the bar: ${e.widget.runtimeType} ${label.map((t) => (t.widget as Text).data ?? '').join(' ')}');
  }
  return found;
}

void main() {
  setUpAll(() async {
    Dictionary.instance.useBytes(File('assets/dict/cedict.txt').readAsBytesSync());
    // Tests draw text with a font whose letters are all squares. This one has real widths.
    final fonts = '${File(Platform.resolvedExecutable).parent.parent.parent.path}/material_fonts';
    final roboto = FontLoader('Roboto');
    for (final w in ['Regular', 'Medium', 'Bold']) {
      roboto.addFont(Future.value(ByteData.sublistView(File('$fonts/Roboto-$w.ttf').readAsBytesSync())));
    }
    await roboto.load();
  });

  Future<Progress> phone(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    Speech.instance.available.value = true;
    await Settings.instance.load();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = _size;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: _bar);
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: _bar);
    tester.platformDispatcher.textScaleFactorTestValue = 1.15;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final p = await Progress.load();
    _text = await p.addText('我的一天', '我家有四口人：爸爸、妈妈、妹妹和我。昨天我们去图书馆，那里很安静。');
    return p;
  }

  testWidgets('a finger draws a downward stroke instead of scrolling the page', (tester) async {
    await phone(tester);
    int? mistakes;
    final scroll = ScrollController();
    await tester.runAsync(StrokeLibrary.instance.load);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ListView(controller: scroll, children: [
          CharacterWriter(char: '一', size: 280, watchFirst: false, onComplete: (m) => mistakes = m),
          const SizedBox(height: 900),
        ]),
      ),
    ));
    await tester.pumpAndSettle();
    final paper = tester.getRect(find.descendant(of: find.byType(CharacterWriter), matching: find.byType(CustomPaint)).first);
    // Straight down is wrong for 一: it has to count as a stroke, and the page must not move.
    // In small steps, like a real finger: that is how the page would win.
    final finger = await tester.startGesture(paper.topCenter + const Offset(0, 40));
    for (var i = 0; i < 36; i++) {
      await finger.moveBy(const Offset(0, 5));
    }
    await finger.up();
    await tester.pump();
    expect(scroll.offset, 0);
    expect(find.textContaining('Try stroke 1 again'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.dragFrom(paper.centerLeft + const Offset(20, 0), Offset(paper.width - 40, 0));
    await tester.pumpAndSettle();
    expect(mistakes, 1);
    // Beside the paper, the page still scrolls.
    await tester.dragFrom(Offset(180, paper.bottom + 150), const Offset(0, -200));
    expect(scroll.offset, greaterThan(0));
  });

  for (final MapEntry(key: name, value: build) in _screens.entries) {
    testWidgets('$name fits on a small phone', (tester) async {
      final p = await phone(tester);
      await tester.pumpWidget(MaterialApp(home: ProgressScope(progress: p, child: build(p))));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      final found = _problems(atEnd: false);
      final lists = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable();
      if (lists.evaluate().isNotEmpty) {
        for (var i = 0; i < 25; i++) {
          // At the edge: a finger on the writing paper draws, and doesn't scroll.
          if (lists.evaluate().isEmpty) break;
          await tester.dragFrom(tester.getRect(lists.first).centerLeft + const Offset(6, 0), const Offset(0, -500));
          await tester.pump(const Duration(milliseconds: 60));
        }
        await tester.pump(const Duration(seconds: 1));
      }
      found.addAll(_problems(atEnd: true));
      final fields = find.byType(EditableText);
      if (fields.evaluate().isNotEmpty) {
        tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
        tester.view.padding = const FakeViewPadding(top: 24);
        await tester.showKeyboard(fields.last);
        await tester.pump(const Duration(milliseconds: 500));
        final box = tester.renderObject<RenderBox>(fields.last);
        final r = box.localToGlobal(Offset.zero) & box.size;
        if (r.bottom > _size.height - _keyboard || r.height < 24) found.add('the keyboard hides the text field: $r');
      }
      expect(found, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5)); // let timers run out
    });
  }
}
