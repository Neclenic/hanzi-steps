import 'package:flutter/material.dart';

import '../logic/geography.dart';
import '../logic/pinyin_input.dart';
import '../logic/settings.dart';
import '../logic/strokes.dart';
import 'character_writer.dart';
import 'quiz_parts.dart';

/// How an answer went.
class HanziAnswerResult {
  final bool right;

  /// Shown under "Not quite", e.g. "Letters right, but the 2nd tone is wrong: nán, not nàn."
  final String? message;
  const HanziAnswerResult(this.right, [this.message]);
}

/// Answer in Chinese: type characters or pinyin, or write the characters by hand.
///
/// Pinyin can be typed with tone numbers (yun2nan2) or marks (yúnnán). Typed with letters only
/// (yunnan), the right letters bring up tone boxes, one per syllable, to pick the tones.
class HanziAnswerBox extends StatefulWidget {
  final GeoAnswer answer;
  final ValueChanged<HanziAnswerResult> onAnswered;
  const HanziAnswerBox({super.key, required this.answer, required this.onAnswered});

  @override
  State<HanziAnswerBox> createState() => _HanziAnswerBoxState();
}

class _HanziAnswerBoxState extends State<HanziAnswerBox> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  List<int>? _tonePicks; // shown when only letters were typed
  bool _strokesReady = false;
  int _written = 0; // characters finished in handwriting
  int _mistakes = 0;

  bool get _handwriting => Settings.instance.geoHandwriting;

  @override
  void initState() {
    super.initState();
    StrokeLibrary.instance.load().then((_) {
      if (mounted) setState(() => _strokesReady = true);
    });
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _canWrite => _strokesReady && widget.answer.hanzi.split('').every(StrokeLibrary.instance.has);

  void _check() {
    final typed = _text.text.trim();
    if (typed.isEmpty) return;
    final c = checkGeoAnswer(typed, widget.answer);
    if (c.typedHanzi) {
      widget.onAnswered(HanziAnswerResult(c.ok));
      return;
    }
    if (!c.lettersOk) {
      widget.onAnswered(const HanziAnswerResult(false, 'The letters are not right.'));
      return;
    }
    if (c.needsTones) {
      setState(() => _tonePicks = List.filled(widget.answer.syllables.length, -1));
      return;
    }
    _finishTones(c);
  }

  void _finishTones(GeoCheck c) {
    if (c.ok) {
      widget.onAnswered(const HanziAnswerResult(true));
      return;
    }
    final syl = widget.answer.syllables;
    final wrong = c.wrongTones;
    final parts = [
      for (final i in wrong)
        '${syl[i]}, not ${c.typedTones[i] <= 0 ? 'light' : markSyllable(_plain(syl[i]), c.typedTones[i])}',
    ];
    final which = wrong.length == 1 ? 'the ${ordinal(wrong.first + 1)} tone is' : '${wrong.length} tones are';
    widget.onAnswered(HanziAnswerResult(false, 'Letters right, but $which wrong: ${parts.join('; ')}.'));
  }

  void _checkTones() {
    final picks = _tonePicks!;
    if (picks.any((t) => t < 0)) return;
    _finishTones(checkPickedTones(picks, widget.answer));
  }

  void _setMode(bool handwriting) {
    Settings.instance.geoHandwriting = handwriting;
    setState(() {
      _tonePicks = null;
      _written = 0;
      _mistakes = 0;
    });
  }

  void _charDone(int mistakes) {
    _mistakes += mistakes;
    final n = widget.answer.hanzi.length;
    if (_written + 1 < n) {
      setState(() => _written++);
      return;
    }
    setState(() => _written = n);
    // One slip per character is fine: the hint only appears after two misses on a stroke.
    final right = _mistakes <= n;
    widget.onAnswered(
      HanziAnswerResult(right, right ? null : 'Written, but with $_mistakes stroke mistakes. Try it again next time.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: SegmentedButton<bool>(
            segments: [
              const ButtonSegment(value: false, icon: Icon(Icons.keyboard), label: Text('Type')),
              ButtonSegment(value: true, icon: const Icon(Icons.draw), label: const Text('Write'), enabled: _canWrite),
            ],
            selected: {_handwriting && _canWrite},
            onSelectionChanged: (s) => _setMode(s.first),
          ),
        ),
        const SizedBox(height: 12),
        if (_handwriting && _canWrite) _writing(scheme) else _typing(scheme),
      ],
    );
  }

  Widget _typing(ColorScheme scheme) {
    final typed = _text.text;
    final preview = RegExp(r'[0-5]').hasMatch(typed) ? numberedToMarked(typed) : null;
    final picks = _tonePicks;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _text,
          focusNode: _focus,
          autofocus: true,
          enabled: picks == null,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _check(),
          style: const TextStyle(fontSize: 22),
          decoration: InputDecoration(
            hintText: '汉字, or pinyin like yun2nan2',
            border: const OutlineInputBorder(),
            helperText: preview ?? 'Type characters, or pinyin with or without tone numbers',
            helperStyle: preview != null
                ? TextStyle(fontSize: 16, color: scheme.primary, fontWeight: FontWeight.w600)
                : null,
          ),
        ),
        const SizedBox(height: 12),
        if (picks == null)
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: quizGreen, minimumSize: const Size.fromHeight(48)),
            onPressed: typed.trim().isEmpty ? null : _check,
            child: const Text('CHECK'),
          )
        else ...[
          Text('Letters right! Now pick the tones:', style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [for (final (i, syl) in widget.answer.syllables.indexed) _toneBox(i, syl, picks[i], scheme)],
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: quizGreen, minimumSize: const Size.fromHeight(48)),
            onPressed: picks.any((t) => t < 0) ? null : _checkTones,
            child: const Text('CHECK TONES'),
          ),
        ],
      ],
    );
  }

  Widget _toneBox(int i, String syllable, int picked, ColorScheme scheme) {
    final plain = _plain(syllable);
    final hasLight = widget.answer.tones.contains(0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          picked > 0 ? markSyllable(plain, picked) : plain,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: picked >= 0 ? scheme.primary : null),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final t in [1, 2, 3, 4, if (hasLight) 0])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: ChoiceChip(
                  label: Text(t == 0 ? '·' : '$t'),
                  selected: picked == t,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _tonePicks![i] = t),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _writing(ColorScheme scheme) {
    final chars = widget.answer.hanzi.split('');
    final done = _written >= chars.length;
    return LayoutBuilder(
      builder: (context, c) {
        final size = c.maxWidth.clamp(160.0, 260.0);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The characters written so far, and blanks for the rest.
            Text(
              [for (var i = 0; i < chars.length; i++) i < _written ? chars[i] : '＿'].join(' '),
              style: TextStyle(fontSize: 26, letterSpacing: 2, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            if (!done)
              CharacterWriter(
                key: ValueKey('geo-${widget.answer.hanzi}-$_written'),
                char: chars[_written],
                showOutline: false,
                watchFirst: false,
                allowWatch: false,
                size: size,
                onComplete: _charDone,
              ),
            if (!done) ...[
              Text(
                'Character ${_written + 1} of ${chars.length}. After two misses, a hint shows where the stroke starts.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
              TextButton(
                onPressed: () =>
                    widget.onAnswered(const HanziAnswerResult(false, 'Have a look at the answer and try again later.')),
                child: const Text("I don't know"),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// A syllable without its tone mark: "Yún" → "yun".
String _plain(String syllable) {
  const plain = {
    'ā': 'a',
    'á': 'a',
    'ǎ': 'a',
    'à': 'a',
    'ē': 'e',
    'é': 'e',
    'ě': 'e',
    'è': 'e',
    'ī': 'i',
    'í': 'i',
    'ǐ': 'i',
    'ì': 'i',
    'ō': 'o',
    'ó': 'o',
    'ǒ': 'o',
    'ò': 'o',
    'ū': 'u',
    'ú': 'u',
    'ǔ': 'u',
    'ù': 'u',
    'ǖ': 'ü',
    'ǘ': 'ü',
    'ǚ': 'ü',
    'ǜ': 'ü',
  };
  return syllable.toLowerCase().split('').map((c) => plain[c] ?? c).join();
}
