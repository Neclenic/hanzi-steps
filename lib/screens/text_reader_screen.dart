import 'package:flutter/material.dart';

import '../data/course.dart';
import '../data/hsk_levels.dart';
import '../db/database.dart';
import '../logic/dictionary.dart';
import '../logic/progress.dart';
import '../logic/reader.dart';
import '../logic/settings.dart';
import '../logic/speech.dart';
import '../widgets/page_padding.dart';
import '../widgets/quiz_parts.dart';
import '../widgets/speak_button.dart';
import '../widgets/word_sheet.dart';

final _parsed = <(int, String), ReaderText>{};

/// A saved text split into words. Kept while the app is open, because splitting takes a moment.
ReaderText parsedText(ImportedText t) => _parsed[(t.id, t.content)] ??= ReaderText.parse(t.content);

String percent(double share) => '${(share * 100).round()}%';

/// How each kind of word looks. Besides its colour, each has a line of its own, so the difference
/// can be seen without colours too.
extension WordStatusLook on WordStatus {
  String get label => switch (this) {
        WordStatus.known => 'Known',
        WordStatus.learning => 'Due / learning',
        WordStatus.fresh => 'New',
        WordStatus.above => 'Above your level',
      };

  Color color(Brightness b) => switch (this) {
        WordStatus.known => quizGreen,
        WordStatus.learning => b == Brightness.light ? const Color(0xFF1565C0) : const Color(0xFF64B5F6),
        WordStatus.fresh => b == Brightness.light ? const Color(0xFFE65100) : const Color(0xFFFFB74D),
        WordStatus.above => b == Brightness.light ? const Color(0xFF7B1FA2) : const Color(0xFFCE93D8),
      };

  TextDecorationStyle get line => switch (this) {
        WordStatus.above => TextDecorationStyle.dotted,
        WordStatus.learning => TextDecorationStyle.dashed,
        _ => TextDecorationStyle.solid,
      };
}

/// The share of known, learning and new words as one bar.
class GradeBar extends StatelessWidget {
  final TextGrade grade;
  const GradeBar(this.grade, {super.key});

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Semantics(
      label: [for (final s in WordStatus.values) '${s.label} ${percent(grade.share(s))}'].join(', '),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 10,
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final s in WordStatus.values)
              if ((grade.byStatus[s] ?? 0) > 0) Expanded(flex: grade.byStatus[s]!, child: ColoredBox(color: s.color(b))),
          ]),
        ),
      ),
    );
  }
}

/// Reads one of the learner's own texts. Tap a word for the popup; hold it to mark it as known.
class TextReaderScreen extends StatefulWidget {
  final Progress progress;
  final ImportedText text;
  const TextReaderScreen({super.key, required this.progress, required this.text});

  @override
  State<TextReaderScreen> createState() => _TextReaderScreenState();
}

class _TextReaderScreenState extends State<TextReaderScreen> {
  static const _xp = 10;
  late final ReaderText _text = parsedText(widget.text);
  bool _marks = true;

  void _open(TextPiece piece, TextParagraph p, int at) {
    Speech.instance.say(piece.text);
    showWordSheet(
      context,
      widget.progress,
      piece.text,
      sentence: p.sentenceAt(at),
      canMark: piece.kind == PieceKind.word,
    );
  }

  Future<void> _toggleKnown(String word) async {
    final hanzi = Dictionary.instance.simplified(word), known = widget.progress.markedKnown.contains(hanzi);
    await widget.progress.setKnown(hanzi, !known);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(known ? '$hanzi is no longer marked as known.' : '$hanzi is marked as known.'),
        action: SnackBarAction(label: 'UNDO', onPressed: () => widget.progress.setKnown(hanzi, known)),
      ));
  }

  Future<void> _finish() async {
    await widget.progress.finishText(widget.text, _xp);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Well done! +$_xp XP')));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([widget.progress, Settings.instance]),
        builder: (context, _) {
          final settings = Settings.instance;
          final knowledge = WordKnowledge(widget.progress, level: settings.readerLevel);
          final grade = TextGrade.of(_text, knowledge);
          return Scaffold(
            appBar: AppBar(
              title: Text(widget.text.title),
              actions: [
                IconButton(
                  icon: Icon(_marks ? Icons.format_color_text : Icons.format_color_reset),
                  tooltip: _marks ? 'Hide the marks' : 'Show the marks',
                  onPressed: () => setState(() => _marks = !_marks),
                ),
                PopupMenuButton<int>(
                  icon: const Icon(Icons.translate),
                  tooltip: 'Pinyin',
                  initialValue: settings.readerPinyin,
                  onSelected: (v) => settings.readerPinyin = v,
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 0, child: Text('No pinyin')),
                    PopupMenuItem(value: 1, child: Text("Pinyin over words you don't know")),
                    PopupMenuItem(value: 2, child: Text('Pinyin over every word')),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                // Only the paragraphs on the screen are drawn.
                child: ListView.builder(
                  padding: pagePadding(context, const EdgeInsets.fromLTRB(20, 12, 20, 40)),
                  itemCount: _text.paragraphs.length + 2,
                  itemBuilder: (context, i) => i == 0
                      ? _summary(grade)
                      : i <= _text.paragraphs.length
                          ? _paragraph(_text.paragraphs[i - 1], knowledge)
                          : _end(),
                ),
              ),
            ),
          );
        },
      );

  Widget _summary(TextGrade grade) {
    final scheme = Theme.of(context).colorScheme, b = Theme.of(context).brightness;
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text('${hskLabel(grade.level)} text · ${grade.words} words',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            DropdownButton<int>(
              value: Settings.instance.readerLevel.clamp(1, 6),
              underline: const SizedBox.shrink(),
              items: [for (var l = 1; l <= 6; l++) DropdownMenuItem(value: l, child: Text('My level: HSK $l'))],
              onChanged: (v) => Settings.instance.readerLevel = v!,
            ),
          ]),
          const SizedBox(height: 6),
          GradeBar(grade),
          const SizedBox(height: 10),
          Wrap(spacing: 18, runSpacing: 6, children: [
            for (final s in WordStatus.values)
              Text.rich(TextSpan(children: [
                TextSpan(
                  text: s.label,
                  style: TextStyle(
                    color: s.color(b),
                    fontWeight: FontWeight.w600,
                    decoration: s == WordStatus.known ? null : TextDecoration.underline,
                    decorationStyle: s.line,
                    decorationColor: s.color(b),
                  ),
                ),
                TextSpan(text: '  ${percent(grade.share(s))}'),
              ])),
          ]),
          const SizedBox(height: 8),
          Text(grade.advice, style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          if (grade.newWords.isNotEmpty)
            FilledButton.tonalIcon(
              icon: const Icon(Icons.playlist_add),
              label: Text('New words (${grade.newWords.length})'),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => NewWordsScreen(progress: widget.progress, title: widget.text.title, words: grade.newWords),
              )),
            ),
          const SizedBox(height: 8),
          Text('Tap a word to open it. Hold it to mark it as known.',
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
        ]),
      ),
    );
  }

  Widget _paragraph(TextParagraph p, WordKnowledge knowledge) => Padding(
        padding: EdgeInsets.only(bottom: p.continues ? 6 : 22),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Wrap(
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                for (final g in _groups(p))
                  Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                    for (final (piece, at) in g) at < 0 ? _plain(piece.text) : _word(piece, p, at, knowledge),
                  ]),
              ],
            ),
          ),
          SpeakButton(p.text, size: 34),
        ]),
      );

  static final _opening = RegExp(r'[“‘（《〈「『【(\[]');

  /// Pieces that must stay on one line: a word with the punctuation that belongs to it. Words come
  /// with their place in the paragraph, anything else with -1.
  static List<List<(TextPiece, int)>> _groups(TextParagraph p) {
    final out = <List<(TextPiece, int)>>[];
    var opens = false; // the last group waits for the word it opens
    void add((TextPiece, int) piece, {required bool sticks}) {
      if (out.isNotEmpty && (sticks || opens)) {
        out.last.add(piece);
      } else {
        out.add([piece]);
      }
    }

    for (final (i, piece) in p.pieces.indexed) {
      if (piece.isChinese) {
        add((piece, i), sticks: false);
        opens = false;
        continue;
      }
      // English is divided at its spaces, punctuation character by character.
      for (final m in RegExp(r'[A-Za-z0-9.,:%/+\-]+ ?| +|.').allMatches(piece.text)) {
        final t = m[0]!, open = _opening.hasMatch(t), text = RegExp(r'[A-Za-z0-9 ]').hasMatch(t);
        add((TextPiece(t, PieceKind.other), -1), sticks: !open && !text);
        opens = open;
      }
    }
    return out;
  }

  static const _size = 26.0;

  Widget _plain(String t) => Text(t, style: const TextStyle(fontSize: _size, height: 1.35));

  Widget _word(TextPiece piece, TextParagraph p, int at, WordKnowledge knowledge) {
    final scheme = Theme.of(context).colorScheme;
    final status = piece.kind == PieceKind.name ? WordStatus.known : knowledge.of(piece.text);
    final marked = _marks && status != WordStatus.known;
    final color = status.color(Theme.of(context).brightness);
    final pinyin = switch (Settings.instance.readerPinyin) {
      0 => null,
      1 => status == WordStatus.known ? '' : _pinyinOf(piece.text),
      _ => _pinyinOf(piece.text),
    };
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => _open(piece, p, at),
      onLongPress: piece.isWord ? () => _toggleKnown(piece.text) : null,
      onSecondaryTap: piece.isWord ? () => _toggleKnown(piece.text) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1.5),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (pinyin != null) Text(pinyin, style: TextStyle(fontSize: 12, height: 1.2, color: scheme.onSurfaceVariant)),
          Text(
            piece.text,
            style: TextStyle(
              fontSize: _size,
              height: 1.35,
              backgroundColor: marked ? color.withValues(alpha: 0.12) : null,
              decoration: marked ? TextDecoration.underline : null,
              decorationStyle: status.line,
              decorationColor: color,
              decorationThickness: 2,
            ),
          ),
        ]),
      ),
    );
  }

  static String _pinyinOf(String word) {
    final w = Dictionary.instance.simplified(word);
    return wordFor(w)?.pinyin ?? Dictionary.instance.lookup(word).firstOrNull?.pinyin ?? '';
  }

  Widget _end() {
    final done = widget.progress.texts.any((t) => t.id == widget.text.id && t.finished);
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: done
            ? const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.check_circle, color: quizGreen),
                SizedBox(width: 8),
                Text('You have read this text.'),
              ])
            : FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: quizGreen, minimumSize: const Size(240, 52)),
                onPressed: _finish,
                icon: const Icon(Icons.check),
                label: const Text("I'VE READ IT", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
      ),
    );
  }
}

/// The new words of a text, to sort quickly: add to the daily review, or mark as known.
class NewWordsScreen extends StatelessWidget {
  final Progress progress;
  final String title;
  final List<NewWord> words;
  const NewWordsScreen({super.key, required this.progress, required this.title, required this.words});

  static const _perDay = 10;

  /// A word as it goes on the review list, or null if nothing is known about it.
  Word? _wordOf(String hanzi) {
    if (wordFor(hanzi) ?? progress.addedWord(hanzi) case final w?) return w;
    final e = Dictionary.instance.lookup(hanzi).firstOrNull;
    return e == null ? null : Word(hanzi, e.pinyin, e.shortMeaning);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: progress,
        builder: (context, _) {
          final scheme = Theme.of(context).colorScheme;
          final marked = progress.markedKnown;
          final known = [for (final n in words) if (_wordOf(n.hanzi) case final w?) (n, w)];
          final ready = [
            for (final (n, w) in known)
              if (n.status == WordStatus.fresh && !marked.contains(n.hanzi) && !progress.isInReview(w)) (w, n.sentence),
          ];
          return Scaffold(
            appBar: AppBar(title: const Text('New words 生词')),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView.builder(
                  padding: pagePadding(context, const EdgeInsets.fromLTRB(8, 8, 8, 32)),
                  itemCount: known.length + 1,
                  itemBuilder: (context, i) => i == 0
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(
                              'From "$title". Words at your level come first, then the ones used most.',
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                            if (ready.length > 1) ...[
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                icon: const Icon(Icons.playlist_add_check),
                                label: Text('Add the ${ready.length} at your level'),
                                onPressed: () => progress.addAllToReview(ready, perDay: _perDay),
                              ),
                              if (ready.length > _perDay)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text('$_perDay of them come up for review each day.',
                                      style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                                ),
                            ],
                          ]),
                        )
                      : _row(context, known[i - 1].$1, known[i - 1].$2, marked, scheme),
                ),
              ),
            ),
          );
        },
      );

  Widget _row(BuildContext context, NewWord n, Word w, Set<String> marked, ColorScheme scheme) {
    final isKnown = marked.contains(n.hanzi), added = progress.isInReview(w);
    final level = hskLevelOf(n.hanzi);
    return ListTile(
      onTap: () => showWordSheet(context, progress, n.hanzi, sentence: n.sentence, canMark: true),
      title: Text.rich(TextSpan(children: [
        TextSpan(text: n.hanzi, style: const TextStyle(fontSize: 24)),
        TextSpan(text: '  ${w.pinyin}', style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600)),
      ])),
      subtitle: Text(
        [w.meaning, if (level != null) hskLabel(level), if (n.count > 1) '${n.count} times'].join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (!added)
          IconButton(
            icon: Icon(isKnown ? Icons.check_circle : Icons.check, color: isKnown ? quizGreen : null),
            tooltip: isKnown ? 'Marked as known' : 'I know this',
            onPressed: () => progress.setKnown(n.hanzi, !isKnown),
          ),
        if (added)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('On your review list', style: TextStyle(fontSize: 12, color: quizGreen)),
          )
        else if (!isKnown)
          IconButton.filledTonal(
            icon: const Icon(Icons.add),
            tooltip: 'Add to daily review',
            onPressed: () => progress.addToReview(w, sentence: n.sentence),
          ),
      ]),
    );
  }
}
