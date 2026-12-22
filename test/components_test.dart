import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/data/hsk_levels.dart';
import 'package:hanzi_steps/logic/components.dart';
import 'package:hanzi_steps/logic/dictionary.dart';
import 'package:hanzi_steps/logic/progress.dart';
import 'package:hanzi_steps/logic/settings.dart';
import 'package:hanzi_steps/logic/speech.dart';
import 'package:hanzi_steps/main.dart';
import 'package:hanzi_steps/widgets/char_tree.dart';
import 'package:hanzi_steps/widgets/word_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What characters are built from.
void main() {
  final data = Components.instance;
  final hsk = {for (final (w, _) in hskWordLevels) ...w.split('').where(isChinese)};

  setUpAll(() {
    Dictionary.instance.useBytes(File('assets/dict/cedict.txt').readAsBytesSync());
    data.useText(File('assets/dict/components.txt').readAsStringSync());
  });

  List<String> parts(PartNode? n) => [for (final p in n?.parts ?? const <PartNode>[]) p.char];

  test('a character is taken apart, down to its radicals', () {
    final xiang = data.tree('想')!;
    expect(parts(xiang), ['相', '心']);
    expect(xiang.parts.map((p) => p.role), [PartRole.sound, PartRole.meaning]);
    expect(parts(xiang.parts.first), ['木', '目']);
    expect(xiang.parts.last.parts, isEmpty, reason: '心 is a picture');
    expect(parts(data.tree('谢')), ['讠', '射']);
    expect(parts(data.tree('谢')!.parts.last), ['身', '寸']);
    expect(parts(data.tree('明')), ['日', '月'], reason: 'not 日 as 口 and 一');
    expect(data.tree('人'), isNull);
    expect(data.tree('A'), isNull);
    expect(data.of('马')!.kind, CharKind.picture);
    expect(partPinyin('相', own: 'xiǎng'), 'xiàng', reason: 'not the family name Xiāng');
    expect(partPinyin('马'), 'mǎ');
  });

  test('every HSK character is known, and no tree goes round in circles', () {
    expect(hsk.length, greaterThan(3000));
    expect(hsk.where((c) => data.of(c) == null), isEmpty);
    var trees = 0;
    for (final c in hsk) {
      final t = data.tree(c);
      if (t == null) continue;
      trees++;
      expect(t.depth, inInclusiveRange(1, 3), reason: c);
      expect(parts(t), isNot(contains(c)), reason: c);
    }
    expect(trees, greaterThan(2500));
  });

  test('characters with the same sound part, the easiest first', () {
    final qing = data.soundFamily('青');
    expect(qing, containsAll(['请', '情', '清', '晴']));
    expect(qing.first, '请');
    expect(data.soundFamily('马'), containsAll(['妈', '吗', '码']));
    expect(data.soundFamily('A'), isEmpty);
  });

  test('how close a character is to its sound part', () {
    expect(soundMatch('mā', 'mǎ'), 'same sound, another tone');
    expect(soundMatch('qīng', 'qīng'), 'sounds the same');
    expect(soundMatch('fàn', 'bàn'), 'rhymes with it');
    expect(soundMatch('xiè', 'shè'), startsWith('only a hint'));
  });

  test('the licences of the data come with the app', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final all = await dataLicences().toList();
    expect(all.map((l) => l.packages.single), [startsWith('CC-CEDICT'), contains('parts'), contains('stroke')]);
    expect(all[1].paragraphs.any((p) => p.text.contains('LESSER GENERAL PUBLIC')), isTrue);
    expect(all[2].paragraphs.any((p) => p.text.toUpperCase().contains('ARPHIC')), isTrue);
  });

  testWidgets('the word popup shows the tree; a part opens in the same popup', (t) async {
    SharedPreferences.setMockInitialValues({});
    Speech.instance.available.value = false;
    await Settings.instance.load();
    final p = await Progress.load();
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (final size in const [Size(360, 640), Size(1200, 900)]) {
      t.view.physicalSize = size;
      // The widest and deepest ones, on a phone and on a computer.
      for (final c in ['想', '赢', '警', '繁', '懂', '疆', '骤', '一', '人', '的']) {
        await t.pumpWidget(MaterialApp(home: Scaffold(body: WordDetails(key: ValueKey('$c$size'), hanzi: c, progress: p))));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: '$c $size');
      }
    }
    await t.pumpWidget(MaterialApp(home: Scaffold(body: WordDetails(hanzi: '想', progress: p))));
    await t.pumpAndSettle();
    expect(find.text('How it is built'), findsOneWidget);
    expect(find.text('SOUND'), findsWidgets);
    final story = [
      for (final w in t.widgetList<RichText>(find.descendant(of: find.byType(CharTree), matching: find.byType(RichText))))
        w.text.toPlainText(),
    ].join('\n');
    expect(story, contains('心 gives the meaning: mind'));
    expect(story, contains('相 gives the sound: xiàng, same sound, another tone'));
    final part = find.descendant(of: find.byType(CharTree), matching: find.text('相')).first;
    await t.ensureVisible(part);
    await t.tap(part);
    await t.pumpAndSettle();
    expect(find.byTooltip('Back to 想'), findsOneWidget);
  });
}
