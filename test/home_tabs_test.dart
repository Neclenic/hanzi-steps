import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/data/integrated_chinese.dart';
import 'package:hanzi_steps/data/textbook.dart';
import 'package:hanzi_steps/logic/progress.dart';
import 'package:hanzi_steps/logic/settings.dart';
import 'package:hanzi_steps/logic/speech.dart';
import 'package:hanzi_steps/logic/textbook.dart';
import 'package:hanzi_steps/screens/course_tracks.dart';
import 'package:hanzi_steps/screens/home_screen.dart';
import 'package:hanzi_steps/widgets/anim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Progress> _fresh([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  Speech.instance.available.value = false;
  await Settings.instance.load();
  return Progress.load();
}

Future<void> _openTab(WidgetTester tester, HomeTab tab) async {
  await tester.tap(find.byKey(ValueKey('tab-${tab.name}')));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => loopingAnimations = false);

  // Every place the old home screen led to, and the tab it is on now.
  const destinations = {
    HomeTab.learn: ['Mini exam', 'Placement test', 'Geography of China', 'School textbook', 'All lessons'],
    HomeTab.practice: [
      'Tone pairs', 'Pinyin chart', 'Type pinyin', 'Dictation', 'Listening', 'Speaking', 'Shadowing',
      'Speak on a topic', 'Survival phrases', 'Writing practice', 'From memory', 'Radicals', 'Look-alikes',
      'Similar words', 'Counting words', 'Numbers', 'Grammar', 'Games',
    ],
    HomeTab.read: ['My texts', 'Stories', 'Dialogues', 'Idiom stories', 'Reading practice', 'Culture'],
    HomeTab.me: ['Stats & badges', 'My words', 'Word search', 'Weekly report', 'Settings'],
  };

  testWidgets('every activity of the old home screen opens from one of the tabs', (tester) async {
    final progress = await _fresh({'placementSeen': true});
    await tester.binding.setSurfaceSize(const Size(1200, 2400));
    await tester.pumpWidget(MaterialApp(home: HomeScreen(progress: progress)));
    await tester.pumpAndSettle();
    var opened = 0;
    for (final MapEntry(key: tab, value: names) in destinations.entries) {
      await _openTab(tester, tab);
      for (final name in names) {
        await tester.tap(find.text(name).last);
        // A fixed time, not "until settled": some screens (writing practice) animate on open.
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(HomeScreen), findsNothing, reason: '$name should open its own screen');
        await tester.pageBack();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        opened++;
      }
    }
    expect(opened, 34);
  });

  testWidgets('Continue follows the active course, and the chips switch it', (tester) async {
    final progress = await _fresh({'placementSeen': true});
    await tester.binding.setSurfaceSize(const Size(1200, 2000));
    await tester.pumpWidget(MaterialApp(home: HomeScreen(progress: progress)));
    await tester.pumpAndSettle();
    expect(find.text('CONTINUE · HSK 3.0'), findsOneWidget);
    expect(find.text('HSK 1 · Meet the four tones'), findsOneWidget);
    expect(find.text('STUDYING'), findsOneWidget);
    // Integrated Chinese has no lessons yet: no chip for it, and its course card says so.
    expect(find.widgetWithText(ChoiceChip, 'Integrated Chinese'), findsNothing);
    expect(find.text('Coming soon'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'School textbook'));
    await tester.pumpAndSettle();
    expect(Settings.instance.activeTrack, 'school');
    expect(find.text('CONTINUE · SCHOOL TEXTBOOK'), findsOneWidget);
    expect(find.text('Lesson 1 · ${tbLessons.first.title}'), findsOneWidget);
    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Finishing the first textbook lesson moves Continue on to the second.
    await progress.finishTextbook(tbLessons.first.id, 10);
    await tester.pumpAndSettle();
    expect(find.text('Lesson 2 · ${tbLessons[1].title}'), findsOneWidget);
    Settings.instance.activeTrack = 'hsk';
  });

  testWidgets('Integrated Chinese opens its book, waiting for lessons', (tester) async {
    final progress = await _fresh({'placementSeen': true});
    await tester.binding.setSurfaceSize(const Size(1200, 2000));
    await tester.pumpWidget(MaterialApp(home: HomeScreen(progress: progress)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Integrated Chinese'));
    await tester.pumpAndSettle();
    expect(find.text('Book 1'), findsOneWidget);
    expect(find.text('Lessons are on their way'), findsOneWidget);
  });

  testWidgets('an active course without lessons falls back to HSK', (tester) async {
    await _fresh({'activeTrack': 'ic'});
    expect(activeTrack().id, icLessons.isEmpty ? 'hsk' : 'ic');
  });

  testWidgets('the back button goes to Learn before leaving the app', (tester) async {
    final progress = await _fresh({'placementSeen': true});
    await tester.binding.setSurfaceSize(const Size(1200, 2000));
    await tester.pumpWidget(MaterialApp(home: HomeScreen(progress: progress)));
    await tester.pumpAndSettle();
    await _openTab(tester, HomeTab.read);
    expect(find.text('Stories'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('CONTINUE · HSK 3.0'), findsOneWidget);
    expect(find.text('Stories'), findsNothing);
  });

  testWidgets('a rail on the left on wide screens, a bar at the bottom on phones', (tester) async {
    final progress = await _fresh({'placementSeen': true});
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(1280, 900);
    await tester.pumpWidget(MaterialApp(home: HomeScreen(progress: progress)));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    tester.view.physicalSize = const Size(400, 860);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    // Long names fit on a phone: two lines, nothing overflows.
    await _openTab(tester, HomeTab.practice);
    expect(tester.takeException(), isNull);
  });

  test('track lessons are saved, and reset clears them along with geography', () async {
    final progress = await _fresh();
    await progress.finishTrackLesson('ic', 'ic1-01', 10);
    await progress.recordGeo('p:yunnan', true);
    expect(progress.trackDone('ic'), {'ic1-01'});
    expect(progress.geoSeen('p:yunnan'), isTrue);
    await progress.reset();
    expect(progress.trackDone('ic'), isEmpty);
    expect(progress.geoSeen('p:yunnan'), isFalse);
    expect(progress.geoStats, isEmpty);
  });

  test('course tracks have unique ids; Integrated Chinese lessons line up when added', () {
    expect(courseTracks.map((t) => t.id).toSet().length, courseTracks.length);
    final ids = <String>{};
    for (final l in icLessons) {
      expect(ids.add(l.id), isTrue, reason: 'duplicate lesson id ${l.id}');
      for (final t in l.texts) {
        for (final line in t.lines) {
          expect(() => rubyWords(line.asTbLine), returnsNormally, reason: line.zh);
        }
      }
    }
  });
}
