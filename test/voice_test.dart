import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/data/course.dart';
import 'package:hanzi_steps/data/dialogues.dart';
import 'package:hanzi_steps/data/idioms.dart';
import 'package:hanzi_steps/data/pinyin_chart.dart';
import 'package:hanzi_steps/data/survival.dart';
import 'package:hanzi_steps/logic/exercises.dart';
import 'package:hanzi_steps/logic/pinyin_quiz.dart';
import 'package:hanzi_steps/logic/speech.dart';
import 'package:hanzi_steps/logic/textbook.dart';

import 'spoken_texts.dart';

void main() {
  final index = File('assets/voice/index.txt').readAsLinesSync().where((l) => l.isNotEmpty).toSet();

  test('recordings are named the same way as tool/make_voice.py names them', () {
    expect(clipName('我是学生'), '6604dd6c9425');
    expect(clipName('我 是 学生'), clipName('我是学生'), reason: 'spaces between words do not matter');
  });

  test('every listed recording is in the app, and every file is listed', () {
    final files = Directory('assets/voice').listSync().map((f) => f.uri.pathSegments.last).where((n) => n.endsWith('.mp3'));
    expect(files.map((n) => n.replaceAll('.mp3', '')).toSet(), index);
    expect(index.length, greaterThan(3000));
  });

  test('words, dialogues, idioms, phrases and the pinyin chart all have natural recordings', () {
    final pending = voicePending();
    final missing = <String>[
      for (final level in levels)
        for (final w in hskWordsOf(level))
          if (!index.contains(clipName(w.hanzi)) && !pending.contains(w.hanzi)) w.hanzi,
      for (final d in dialogues)
        for (final l in d.lines)
          if (!index.contains(clipName(l.hanzi))) l.hanzi,
      for (final i in idioms)
        if (!index.contains(clipName(i.chars))) i.chars,
      for (final p in phrasePacks)
        for (final x in p.phrases)
          if (!index.contains(clipName(x.hanzi))) x.hanzi,
      for (final tones in pinyinChart.values)
        for (final t in tones)
          if (t != null && !index.contains(clipName(t.$1))) t.$1,
    ];
    expect(missing, isEmpty, reason: 'run python3 tool/make_voice.py to record new text');
  });

  test('tone audio names a tone recording and still shows the plain character', () {
    expect(toneClip('bei', 1), 'py-bei1');
    expect(toneAudio('背', 'bei', 1), '背|bei1');
    expect(shownText(toneAudio('背', 'bei', 1)), '背');
    expect(shownText('我是学生'), '我是学生');
    expect(toneSyllableAudio(const ToneSyllable('lǜ', 4, hanzi: '绿')), '绿|lv4');
  });

  test('no chart cell or tone drill is ever heard in the wrong tone', () {
    // Without its own tone recording, a cell is played with the ordinary recording of its character.
    // That is fine unless the character is usually read another way: those cells stay silent.
    final silent = <String>{}, missing = <String>[];
    for (final MapEntry(key: syl, value: tones) in pinyinChart.entries) {
      for (final (i, t) in tones.indexed) {
        if (t == null || index.contains(toneClip(syl, i + 1))) continue;
        if (chartTonesToRecord.contains('$syl${i + 1}')) {
          silent.add('$syl${i + 1}');
        } else if (!index.contains(clipName(t.$1))) {
          missing.add(t.$1);
        }
      }
    }
    expect(missing, isEmpty);
    expect(silent, hasLength(lessThanOrEqualTo(26)));
    expect(chartTonesToRecord.where((c) => pinyinChart[c.substring(0, c.length - 1)]?[int.parse(c[c.length - 1]) - 1] == null),
        isEmpty, reason: 'a cell on the list that is not in the chart');
    // The tone quiz never asks about them either: the character alone would suggest the other tone.
    for (var seed = 0; seed < 40; seed++) {
      for (final q in buildToneQuiz(random: Random(seed)).whereType<TbChoice>()) {
        final (char, tone) = (q.prompt, q.correct + 1);
        expect(chartTonesToRecord.any((c) => c.endsWith('$tone') && pinyinChart[c.substring(0, c.length - 1)]![tone - 1]!.$1 == char), isFalse);
      }
    }
  });
}
