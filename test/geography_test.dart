import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/data/geography/modules.dart';
import 'package:hanzi_steps/logic/geography.dart';
import 'package:hanzi_steps/logic/pinyin_input.dart';
import 'package:hanzi_steps/logic/progress.dart';
import 'package:hanzi_steps/logic/settings.dart';
import 'package:hanzi_steps/logic/speech.dart';
import 'package:hanzi_steps/logic/strokes.dart';
import 'package:hanzi_steps/screens/geography_quiz_screens.dart';
import 'package:hanzi_steps/screens/geography_screen.dart';
import 'package:hanzi_steps/widgets/china_map.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final map = GeoMapData.fromJson(File('assets/geo/china.json').readAsStringSync());
  setUpAll(() {
    StrokeLibrary.instance.loadFromString(File('assets/strokes/strokes.json').readAsStringSync());
    GeoMapData.preload(map);
  });

  Future<Progress> fresh() async {
    SharedPreferences.setMockInitialValues({});
    Speech.instance.available.value = false;
    await Settings.instance.load();
    return Progress.load();
  }

  group('data', () {
    test('ids are unique and every place splits into one syllable per character', () {
      final ids = <String>{};
      for (final p in geoPlaces) {
        expect(ids.add(p.id), isTrue, reason: 'duplicate id ${p.id}');
        final syl = splitSyllables(p.pinyin, p.hanzi.length);
        expect(syl, isNotNull, reason: '${p.hanzi} ${p.pinyin}');
        expect(syl!.join().replaceAll(RegExp(r"[ '\-]"), ''), p.pinyin.replaceAll(RegExp(r"[ '\-]"), ''));
      }
    });

    test('every place is on the map, and every map feature is a place', () {
      for (final p in geoPlaces) {
        expect(map.has(p.id), isTrue, reason: 'no shape or point for ${p.id}');
      }
      final onMap = {
        ...map.regions.keys,
        ...map.lakes.keys,
        ...map.areas.keys,
        ...map.seas.keys,
        ...map.rivers.keys,
        ...map.points.keys,
      };
      expect(onMap.difference(geoPlaceById.keys.toSet()), isEmpty);
      expect(geoPlaces.where((p) => p.kind.isDivision), hasLength(34));
      expect(geoPlaces.where((p) => p.kind == GeoKind.capital), hasLength(28));
    });

    test('every division has a visible shape, however small', () {
      for (final p in geoPlaces.where((p) => p.kind.isDivision)) {
        expect(map.regions[p.id]!.getBounds().isEmpty, isFalse, reason: p.id);
      }
    });

    test('each division points to its capital and back', () {
      for (final p in geoPlaces.where((p) => p.kind == GeoKind.capital)) {
        final d = geoPlaceById[p.capitalOf]!;
        expect(d.kind.isDivision, isTrue);
        expect(d.capitalOf, p.id);
      }
    });

    test('a tap inside a province finds it, and small things win over big ones', () {
      expect(map.hit(map.anchorOf('sichuan'), ['sichuan', 'chongqing', 'yunnan']), 'sichuan');
      expect(map.hit(map.points['chengdu']!, ['sichuan', 'chengdu']), 'chengdu');
      expect(map.hit(map.anchorOf('qinghaihu'), ['qinghai', 'qinghaihu']), 'qinghaihu');
      expect(map.hit(map.anchorOf('sichuanpendi'), ['sichuan', 'sichuanpendi']), 'sichuanpendi');
      expect(map.hit(const Offset(-100, -100), ['sichuan']), isNull);
    });

    test('tapping any place where its name is shown selects that place, in every layer', () {
      // 30 map units is about the tap tolerance on a phone-sized map; on PC it is smaller.
      for (final layer in GeoLayer.values) {
        final ids = placesIn({layer}).map((p) => p.id).toList();
        for (final id in ids) {
          expect(map.hit(map.anchorOf(id), ids, tolerance: 30), id, reason: '${layer.name}: $id');
        }
      }
    });

    test('every character in the section can be written by hand', () {
      final chars = {
        for (final p in geoPlaces) ...p.hanzi.split(''),
        for (final m in geoModules)
          for (final c in m.cards) ...GeoAnswer.card(c).hanzi.split(''),
      };
      expect(chars.where((c) => !StrokeLibrary.instance.has(c)), isEmpty);
    });

    test('cards are unique, answer a place or a term, and their answers split into syllables', () {
      final ids = <String>{};
      for (final m in geoModules) {
        for (final c in m.cards) {
          expect(ids.add(c.id), isTrue, reason: 'duplicate card ${c.id}');
          if (c.place != null) expect(geoPlaceById[c.place], isNotNull, reason: c.id);
          final a = GeoAnswer.card(c);
          expect(a.syllables, hasLength(a.hanzi.length), reason: '${c.id} ${a.pinyin}');
        }
      }
      expect(geoModules, hasLength(12));
      expect(geoModules[1].cards.length, greaterThanOrEqualTo(30));
    });

    test('every syllable has a tone mark except light tones', () {
      for (final p in geoPlaces) {
        expect(GeoAnswer.place(p).tones.where((t) => t == 0), isEmpty, reason: '${p.hanzi} ${p.pinyin}');
      }
    });
  });

  group('splitting pinyin', () {
    test('keeps tone marks and handles apostrophes and spaces', () {
      expect(splitSyllables('Hēilóngjiāng', 3), ['Hēi', 'lóng', 'jiāng']);
      expect(splitSyllables("Xī'ān", 2), ['Xī', 'ān']);
      expect(splitSyllables('Nèi Měnggǔ', 3), ['Nèi', 'Měng', 'gǔ']);
      expect(splitSyllables("Hā'ěrbīn", 3), ['Hā', 'ěr', 'bīn']);
      expect(splitSyllables('Zhūmùlǎngmǎ Fēng', 5), ['Zhū', 'mù', 'lǎng', 'mǎ', 'Fēng']);
    });
  });

  group('checking answers', () {
    final yunnan = GeoAnswer.place(geoPlaceById['yunnan']!);
    final xian = GeoAnswer.place(geoPlaceById['xian']!);

    test('characters, short or full name', () {
      expect(checkGeoAnswer('云南', yunnan).ok, isTrue);
      expect(checkGeoAnswer('云南省', yunnan).ok, isTrue);
      expect(checkGeoAnswer('贵州', yunnan).ok, isFalse);
    });

    test('pinyin with tone numbers or tone marks', () {
      expect(checkGeoAnswer('yun2nan2', yunnan).ok, isTrue);
      expect(checkGeoAnswer('Yúnnán', yunnan).ok, isTrue);
      expect(checkGeoAnswer('yun2 nan2', yunnan).ok, isTrue);
      final wrong = checkGeoAnswer('yun4nan4', yunnan);
      expect(wrong.lettersOk, isTrue);
      expect(wrong.ok, isFalse);
      expect(wrong.wrongTones, [0, 1]);
      expect(checkGeoAnswer('yun2nan4', yunnan).wrongTones, [1]);
    });

    test('letters only asks for the tones', () {
      final c = checkGeoAnswer('yunnan', yunnan);
      expect(c.lettersOk && c.needsTones, isTrue);
      expect(checkPickedTones([2, 2], yunnan).ok, isTrue);
      expect(checkPickedTones([2, 3], yunnan).wrongTones, [1]);
    });

    test('xian is split as Xi\'an because the answer has two characters', () {
      expect(checkGeoAnswer('xi1an1', xian).ok, isTrue);
      expect(checkGeoAnswer('xian', xian).needsTones, isTrue);
      expect(xian.syllables, ['Xī', 'ān']);
    });

    test('wrong letters', () {
      expect(checkGeoAnswer('yunnam', yunnan).lettersOk, isFalse);
      expect(checkGeoAnswer('lv4zhou1', GeoAnswer('绿洲', 'lǜzhōu', 'oasis', ['绿洲'])).ok, isTrue);
      expect(checkGeoAnswer('lü4zhou1', GeoAnswer('绿洲', 'lǜzhōu', 'oasis', ['绿洲'])).ok, isTrue);
    });
  });

  group('screens', () {
    testWidgets('the hub lists the map modes and the 12 topics', (tester) async {
      final progress = await fresh();
      await tester.binding.setSurfaceSize(const Size(900, 2400));
      await tester.pumpWidget(MaterialApp(home: GeographyScreen(progress: progress)));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Identify & write'), findsOneWidget);
      expect(find.text('Label the map'), findsOneWidget);
      expect(find.textContaining('Agriculture'), findsOneWidget);
      expect(find.textContaining('Coming soon'), findsNWidgets(10));
    });

    testWidgets('identify a province by typing pinyin, picking tones in the tone boxes', (tester) async {
      final progress = await fresh();
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      await tester.pumpWidget(
        MaterialApp(
          home: GeoIdentifyScreen(progress: progress, layers: const {GeoLayer.provinces}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final state = tester.state(find.byType(GeoIdentifyScreen)) as dynamic;
      for (var n = 0; n < 10; n++) {
        final GeoPlace place = geoPlaceById[(state.qs[state.i].place as String)]!;
        final a = GeoAnswer.place(place);
        final letters = pinyinLetters(place.pinyin);
        if (n == 0) {
          // Letters only: the tone boxes appear.
          await tester.enterText(find.byType(TextField), letters);
          await tester.pump();
          await tester.tap(find.text('CHECK'));
          await tester.pump();
          expect(find.text('CHECK TONES'), findsOneWidget);
          for (final (i, t) in a.tones.indexed) {
            await tester.tap(find.widgetWithText(ChoiceChip, '$t').at(i));
            await tester.pump();
          }
          await tester.tap(find.text('CHECK TONES'));
        } else if (n == 1) {
          await tester.enterText(find.byType(TextField), 'wrong');
          await tester.pump();
          await tester.tap(find.text('CHECK'));
        } else {
          await tester.enterText(find.byType(TextField), place.hanzi);
          await tester.pump();
          await tester.tap(find.text('CHECK'));
        }
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text(n == 1 ? 'Not quite' : 'Right!'), findsOneWidget);
        await tester.tap(find.text(n == 9 ? 'FINISH' : 'CONTINUE'));
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('9 / 10'), findsOneWidget);
      expect(progress.geoStats.length, 10);
    });

    testWidgets('a module round: answer a card in characters', (tester) async {
      final progress = await fresh();
      await tester.binding.setSurfaceSize(const Size(900, 1400));
      await tester.pumpWidget(
        MaterialApp(
          home: GeoCardsScreen(progress: progress, module: geoModules[1]),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final state = tester.state(find.byType(GeoCardsScreen)) as dynamic;
      final GeoAnswer a = state.qs[0].answer;
      await tester.enterText(find.byType(TextField), a.accepted.first);
      await tester.pump();
      await tester.tap(find.text('CHECK'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Right!'), findsOneWidget);
      expect(find.text(a.pinyin), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('label the map by tapping a name, then its place', (tester) async {
      final progress = await fresh();
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      await tester.pumpWidget(
        MaterialApp(
          home: GeoLabelScreen(progress: progress, layers: const {GeoLayer.provinces}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final state = tester.state(find.byType(GeoLabelScreen)) as dynamic;
      final List<GeoPlace> round = state.round;
      expect(round, hasLength(6));
      final mapState = tester.state<ChinaMapState>(find.byType(ChinaMap));
      Offset screenOf(String id) => mapState.globalOf(id)!;

      // The first name is dragged onto the map, the rest are tapped.
      final first = round.first;
      final gesture = await tester.startGesture(tester.getCenter(find.text(first.hanzi)));
      await tester.pump(const Duration(milliseconds: 50));
      for (var step = 1; step <= 10; step++) {
        final from = tester.getCenter(find.text(first.hanzi).first);
        await gesture.moveTo(Offset.lerp(from, screenOf(first.id), step / 10)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('1 of 6 placed'), findsOneWidget);

      for (final p in round.skip(1)) {
        await tester.tap(find.text(p.hanzi));
        await tester.pump();
        await tester.tapAt(screenOf(p.id));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Map labelled!'), findsOneWidget);
    });
  });
}
