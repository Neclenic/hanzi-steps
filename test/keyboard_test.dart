import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/data/course.dart';
import 'package:hanzi_steps/data/textbook.dart';
import 'package:hanzi_steps/logic/daily_review.dart';
import 'package:hanzi_steps/logic/progress.dart';
import 'package:hanzi_steps/logic/settings.dart';
import 'package:hanzi_steps/logic/speech.dart';
import 'package:hanzi_steps/logic/srs.dart';
import 'package:hanzi_steps/logic/textbook.dart';
import 'package:hanzi_steps/screens/daily_review_screen.dart';
import 'package:hanzi_steps/screens/home_screen.dart';
import 'package:hanzi_steps/screens/settings_screen.dart';
import 'package:hanzi_steps/screens/textbook_screen.dart' show TbQuizScreen;
import 'package:hanzi_steps/widgets/flip_card.dart';
import 'package:hanzi_steps/widgets/quiz_parts.dart';
import 'package:hanzi_steps/widgets/shortcuts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reviewing and moving around with the keyboard alone, on a computer.
void main() {
  final today = dayNumber(DateTime.now());

  Future<Progress> learner({int words = 4, bool flip = true}) async {
    SharedPreferences.setMockInitialValues({
      'hsk3Moved': true,
      'placementSeen': true,
      'reviewFlip': flip,
      'review': jsonEncode({for (final w in allWords.take(words)) w.hanzi: [3, today]}),
    });
    Speech.instance.available.value = false;
    await Settings.instance.load();
    return Progress.load();
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
  }

  /// A test on a computer: [onPhone] is false.
  void onComputer(String name, Future<void> Function(WidgetTester t) body) =>
      testWidgets(name, body, variant: const TargetPlatformVariant({TargetPlatform.windows, TargetPlatform.macOS}));

  Future<void> open(WidgetTester t, Widget screen, {Size size = const Size(1100, 800)}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: screen));
    await settle(t);
  }

  Future<void> press(WidgetTester t, LogicalKeyboardKey key) async {
    await t.sendKeyEvent(key);
    await settle(t);
  }

  test('the better you knew a card, the longer it waits', () {
    var card = rateCard(null, ReviewRating.good, 1000, fuzz: false);
    card = rateCard(card, ReviewRating.good, card.due, fuzz: false);
    final due = card.due;
    int wait(ReviewRating r) => rateCard(card, r, due, fuzz: false).due - due;
    expect(wait(ReviewRating.again), 0, reason: 'it stays due today');
    expect(wait(ReviewRating.hard), greaterThan(0));
    expect(wait(ReviewRating.good), greaterThan(wait(ReviewRating.hard)));
    expect(wait(ReviewRating.easy), greaterThan(wait(ReviewRating.good)));
    expect(answerCard(card, true, due, fuzz: false).due, rateCard(card, ReviewRating.good, due, fuzz: false).due);
  });

  onComputer('flip cards: Space turns, 1 to 4 rate, a missed card comes back', (t) async {
    final p = await learner();
    await open(t, DailyReviewScreen(progress: p));
    final s = t.state<DailyReviewScreenState>(find.byType(DailyReviewScreen));
    expect(find.text('SHOW ANSWER'), findsOneWidget);

    // Rating does nothing before the card is turned.
    final first = s.current as WordReview;
    expect(find.text(first.word.meaning), findsNothing);
    await press(t, LogicalKeyboardKey.digit4);
    expect(s.current, first);

    await press(t, LogicalKeyboardKey.space);
    expect(find.text(first.word.pinyin), findsOneWidget);
    expect(find.text(first.word.meaning), findsOneWidget);
    expect(find.text('1  Again'), findsOneWidget);
    final days = p.daysAfter('word', first.item);
    expect(find.text(RatingBar.wait(days[ReviewRating.easy]!)), findsWidgets);
    await press(t, LogicalKeyboardKey.digit4);
    expect(s.current, isNot(first));
    expect(p.wordCards[first.item]!.due, greaterThan(today));

    final missed = s.current;
    await press(t, LogicalKeyboardKey.space);
    await press(t, LogicalKeyboardKey.digit1);
    expect(p.wordCards[missed.item]!.due, today);

    // Space, Space: turn, and Good. Enter does the same.
    await press(t, LogicalKeyboardKey.space);
    await press(t, LogicalKeyboardKey.space);
    await press(t, LogicalKeyboardKey.enter);
    await press(t, LogicalKeyboardKey.enter);
    expect(find.text('Daily review · the ones you missed'), findsOneWidget);
    expect(s.current, missed);
    await press(t, LogicalKeyboardKey.space);
    await press(t, LogicalKeyboardKey.digit2);
    expect(find.text('All done for today! 太棒了!'), findsOneWidget);
    expect(dueCount(p), 0);
    expect(p.xp, 5 + 3);
  });

  onComputer('F changes between flip cards and questions, and it is remembered', (t) async {
    final p = await learner(flip: false);
    await open(t, DailyReviewScreen(progress: p));
    final s = t.state<DailyReviewScreenState>(find.byType(DailyReviewScreen));
    expect(find.byType(FlipCard), findsNothing);
    await press(t, LogicalKeyboardKey.keyF);
    expect(find.byType(FlipCard), findsOneWidget);
    expect(Settings.instance.reviewFlip, isTrue);
    await press(t, LogicalKeyboardKey.keyF);
    expect(find.byType(FlipCard), findsNothing);

    // Questions: a number picks, Enter checks, Enter goes on.
    final step = (s.current as WordReview).step;
    await press(t, [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3, LogicalKeyboardKey.digit4][step.correct]);
    await press(t, LogicalKeyboardKey.enter);
    expect(find.text('Nice!'), findsOneWidget);
    await press(t, LogicalKeyboardKey.enter);
    expect(find.text('Daily review · 2 of 4'), findsOneWidget);
  });

  onComputer('nothing is cut off in a small window', (t) async {
    final p = await learner();
    for (final size in const [Size(700, 480), Size(1600, 900)]) {
      await open(t, DailyReviewScreen(key: ValueKey(size), progress: p), size: size);
      expect(find.byType(KeyCap), findsWidgets);
      await press(t, LogicalKeyboardKey.space);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('R plays the sound again, S plays it slowly', (t) async {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final rates = <double>[];
    messenger.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global/events'), (_) async => null);
    messenger.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (_) async => null);
    messenger.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (call) async {
      final args = call.arguments as Map;
      final events = 'xyz.luan/audioplayers/events/${args['playerId']}';
      if (call.method == 'create') messenger.setMockMethodCallHandler(MethodChannel(events), (_) async => null);
      if (call.method == 'setSourceUrl') {
        messenger.handlePlatformMessage(events,
            const StandardMethodCodec().encodeSuccessEnvelope({'event': 'audio.onPrepared', 'value': true}), (_) {});
      }
      if (call.method == 'setPlaybackRate') rates.add(args['playbackRate'] as double);
      return null;
    });
    final p = await learner(words: 1);
    Settings.instance.speechSpeed = 1;
    Speech.instance.useFolder('/voice', {clipName(allWords.first.hanzi)});
    addTearDown(() => Speech.instance.useFolder('', {}));
    await open(t, DailyReviewScreen(progress: p));
    expect(rates, isEmpty, reason: 'a flip card is silent until it is turned');
    await t.runAsync(() async {
      await t.sendKeyEvent(LogicalKeyboardKey.keyR);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    expect(rates.toSet(), {1.0});
    rates.clear();
    await t.runAsync(() async {
      await t.sendKeyEvent(LogicalKeyboardKey.keyS);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    expect(rates.toSet(), {0.7});
    await t.runAsync(Speech.instance.stop);
  });

  onComputer('exercises: word order with number keys, and Enter leaves at the end', (t) async {
    await learner();
    const order = TbOrder('我 喜欢 你 。', 'I like you.');
    late TbBuild q;
    await open(
      t,
      Builder(
        builder: (context) => TextButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => TbQuizScreen(
              title: 'Test',
              build: () => [q = buildWordOrder(order.zh, order.en, _Plain())],
              onFinish: (right, total) async => right,
            ),
          )),
          child: const Text('open'),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await settle(t);
    const digits = [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3];
    for (final w in q.answer) {
      await press(t, digits[q.bank.indexOf(w)]);
    }
    await press(t, LogicalKeyboardKey.enter);
    expect(find.text('Nice!'), findsOneWidget);
    await press(t, LogicalKeyboardKey.enter);
    expect(find.byType(RoundResults), findsOneWidget);
    await press(t, LogicalKeyboardKey.enter);
    expect(find.text('open'), findsOneWidget);
  });

  onComputer('home: Ctrl or Command with a number changes the tab, F1 lists the keys', (t) async {
    final p = await learner();
    await open(t, HomeScreen(progress: p), size: const Size(1200, 900));
    final mod = defaultTargetPlatform == TargetPlatform.macOS ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.controlLeft;
    Future<void> chord(LogicalKeyboardKey key) async {
      await t.sendKeyDownEvent(mod);
      await t.sendKeyEvent(key);
      await t.sendKeyUpEvent(mod);
      await settle(t);
    }

    int tab() => t.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex!;
    expect(tab(), 0);
    await chord(LogicalKeyboardKey.digit3);
    expect(tab(), 2);
    await chord(LogicalKeyboardKey.digit1);
    expect(tab(), 0);
    await press(t, LogicalKeyboardKey.f1);
    expect(find.text('Keyboard shortcuts'), findsOneWidget);
    await press(t, LogicalKeyboardKey.escape);
    expect(find.text('Keyboard shortcuts'), findsNothing);
    await chord(LogicalKeyboardKey.comma);
    expect(find.byType(SettingsScreen), findsOneWidget);
    t.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(t);
    await chord(LogicalKeyboardKey.keyD);
    expect(find.byType(DailyReviewScreen), findsOneWidget);
  });
}

/// Shuffles the same way every time.
class _Plain implements Random {
  int _n = 0;
  @override
  int nextInt(int max) => _n++ % max;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}
