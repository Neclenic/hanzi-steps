import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../logic/dictionary.dart';
import '../logic/speech.dart';
import 'word_sheet.dart';

/// Text in which every Chinese word can be tapped to open the word popup. It may contain English and
/// pinyin too. Which word was tapped is worked out at that moment, so it costs nothing until then.
class HanziText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  /// The words of [text], if they are known. Otherwise the dictionary splits it.
  final List<String>? words;

  /// Called for a tap that isn't on a Chinese word.
  final VoidCallback? onOther;

  /// Called with the tapped word instead of opening the popup (used inside the popup).
  final ValueChanged<String>? onWord;
  const HanziText(this.text, {super.key, this.style, this.textAlign, this.words, this.onOther, this.onWord});

  void _tap(BuildContext context, TapUpDetails d) {
    final progress = ProgressScope.of(context);
    final at = progress == null && onWord == null ? null : _charAt(context, d.localPosition);
    final word = at == null ? null : Dictionary.instance.wordAt(text, at, words: words);
    if (word == null) {
      onOther?.call();
      return;
    }
    if (onWord case final open?) return open(word);
    Speech.instance.say(word);
    showWordSheet(context, progress!, word, sentence: _sentenceAt(text, at!));
  }

  /// The character under the finger, or null if there is none.
  static int? _charAt(BuildContext context, Offset p) {
    RenderParagraph? find(RenderObject? o) {
      if (o is RenderParagraph) return o;
      RenderParagraph? found;
      o?.visitChildren((c) => found ??= find(c));
      return found;
    }

    final paragraph = find(context.findRenderObject());
    if (paragraph == null) return null;
    final near = paragraph.getPositionForOffset(p).offset;
    // The nearest gap between characters: the finger is on the one before or after it.
    for (final i in [near, near - 1]) {
      if (i < 0) continue;
      final boxes = paragraph.getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1));
      if (boxes.any((b) => b.toRect().inflate(2).contains(p))) return i;
    }
    return null;
  }

  /// The Chinese sentence around a character, or null if it is only a word or two.
  static String? _sentenceAt(String text, int at) {
    bool inside(String c) => isChinese(c) || '，、：“”《》·'.contains(c);
    var start = at, end = at + 1;
    while (start > 0 && inside(text[start - 1])) {
      start--;
    }
    while (end < text.length && inside(text[end])) {
      end++;
    }
    if (end < text.length && '。？！'.contains(text[end])) end++;
    return end - start >= 5 ? text.substring(start, end) : null;
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => _tap(context, d),
          child: Text(text, style: style, textAlign: textAlign),
        ),
      );
}
