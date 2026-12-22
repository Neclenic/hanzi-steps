import 'package:flutter/material.dart';

import '../data/char_stories.dart';
import '../data/course.dart';
import '../data/hsk_levels.dart';
import '../logic/components.dart';
import '../logic/dictionary.dart';
import '../logic/integrated_chinese.dart';
import '../logic/geography.dart' show splitSyllables;
import '../logic/progress.dart';
import '../logic/settings.dart';
import '../logic/speech.dart';
import '../logic/word_lookup.dart';
import 'char_story_card.dart';
import 'char_tree.dart';
import 'hanzi_text.dart';
import 'quiz_parts.dart';
import 'speak_button.dart';

/// A star button that puts a word on "My words", or takes it off.
class MyWordButton extends StatelessWidget {
  final String hanzi;
  final Progress progress;
  final bool compact; // just the star icon
  final Word? word; // what it means, for a word the course doesn't teach
  const MyWordButton({super.key, required this.hanzi, required this.progress, this.compact = false, this.word});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: progress,
        builder: (context, _) {
          final saved = progress.isMyWord(hanzi);
          final icon = Icon(saved ? Icons.star : Icons.star_border, color: saved ? Colors.amber.shade700 : null);
          if (compact) {
            return IconButton(
              icon: icon,
              tooltip: saved ? 'Remove from My words' : 'Add to My words',
              onPressed: () => progress.toggleMyWord(hanzi, word: word),
            );
          }
          return OutlinedButton.icon(
            onPressed: () => progress.toggleMyWord(hanzi, word: word),
            icon: icon,
            label: Text(saved ? 'In My words' : 'Add to My words'),
          );
        },
      );
}

/// Gives every screen the learner's progress, so any Chinese text can open the word popup.
class ProgressScope extends InheritedWidget {
  final Progress progress;
  const ProgressScope({super.key, required this.progress, required super.child});

  static Progress? of(BuildContext context) => context.getInheritedWidgetOfExactType<ProgressScope>()?.progress;

  @override
  bool updateShouldNotify(ProgressScope old) => progress != old.progress;
}

/// Shows everything about one word in a sheet from the bottom. [reading]: the word as it is meant
/// here, when that is known (只 zhī in a story, not 只 zhǐ). [sentence]: where it was tapped; it is
/// kept with the word if the learner adds it to the review list. [canMark]: also offer "I know this",
/// which the reader for the learner's own texts uses.
Future<void> showWordSheet(
  BuildContext context,
  Progress progress,
  String hanzi, {
  Word? reading,
  String? sentence,
  bool canMark = false,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) =>
          WordDetails(hanzi: hanzi, reading: reading, progress: progress, sentence: sentence, canMark: canMark),
    );

/// The word popup: sound, pinyin and meaning, the dictionary, the characters it is made of, where it
/// is taught, example sentences, and a button to add it to the daily review. Tapping a character or
/// another word opens that one in the same popup, with an arrow back.
class WordDetails extends StatefulWidget {
  final String hanzi;
  final Word? reading;
  final String? sentence;
  final Progress progress;
  final bool canMark;
  const WordDetails({
    super.key,
    required this.hanzi,
    required this.progress,
    this.reading,
    this.sentence,
    this.canMark = false,
  });

  @override
  State<WordDetails> createState() => _WordDetailsState();
}

class _WordDetailsState extends State<WordDetails> {
  late final List<(String, Word?)> _trail = [(widget.hanzi, widget.reading)];
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    if (!Dictionary.instance.isLoaded) {
      Dictionary.instance.load().then((_) {
        if (mounted) setState(() {});
      }, onError: (Object e) => debugPrint('No dictionary: $e'));
    }
    if (!Components.instance.isLoaded) {
      Components.instance.load().then((_) {
        if (mounted) setState(() {});
      }, onError: (Object e) => debugPrint('No character parts: $e'));
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _open(String hanzi, [Word? reading]) {
    setState(() => _trail.add((hanzi, reading)));
    if (_scroll.hasClients) _scroll.jumpTo(0);
    Speech.instance.say(hanzi);
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: ListenableBuilder(
          listenable: widget.progress,
          builder: (context, _) => SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _details(context, _trail.last.$1, _trail.last.$2),
            ),
          ),
        ),
      );

  List<Widget> _details(BuildContext context, String tapped, Word? reading) {
    final scheme = Theme.of(context).colorScheme;
    final quiet = TextStyle(color: scheme.onSurfaceVariant);
    final entries = Dictionary.instance.lookup(tapped);
    // A traditional word is shown as its simplified one.
    final hanzi = entries.isEmpty || wordFor(tapped) != null ? tapped : entries.first.hanzi;
    final known = reading ?? lookupWord(hanzi) ?? widget.progress.addedWord(hanzi);
    final w = known ??
        (entries.isEmpty ? null : Word(hanzi, entries.first.pinyin, entries.first.shortMeaning));
    if (w == null) {
      return [
        _title(hanzi, null),
        Text(
          Dictionary.instance.isLoaded
              ? 'Not in the dictionary. It may be a name; here are its characters.'
              : 'Opening the dictionary…',
          style: quiet,
        ),
        if (hanzi.length > 1) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in {...hanzi.split('').where(isChinese)}) _part(c, _reading(c, null)),
          ]),
        ],
      ];
    }
    // The reading that is meant here comes first.
    final readings = [
      ...entries.where((e) => sameReading(hanzi, e.pinyin, w.pinyin)),
      ...entries.where((e) => !sameReading(hanzi, e.pinyin, w.pinyin)),
    ];
    final traditional = {for (final e in readings) ?e.traditional};
    final course = wordFor(hanzi);
    final taught = course != null && sameReading(hanzi, course.pinyin, w.pinyin) ? whereTaught(hanzi) : null;
    final learned = taught != null && widget.progress.isDone(taught.$2);
    final icLesson = switch (icWordFor(hanzi)) {
      final x? when sameReading(hanzi, x.pinyin, w.pinyin) => icLessonOf(hanzi),
      _ => null,
    };
    final level = hskLevelOf(hanzi);
    final examples = _examples(hanzi);
    final others = hanzi.length > 1 ? const <String>[] : _wordsWith(hanzi);
    return [
      _title(hanzi, w),
      Text(w.pinyin, style: TextStyle(fontSize: 22, color: scheme.primary, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(w.meaning, style: const TextStyle(fontSize: 18)),
      if (w.note != null) ...[const SizedBox(height: 6), Text(w.note!, style: quiet)],
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
        if (level != null) _Tag(hskLabel(level), scheme.primaryContainer, scheme.onPrimaryContainer),
        if (traditional.isNotEmpty) Text('Traditional: ${traditional.join(', ')}', style: quiet),
      ]),
      const SizedBox(height: 14),
      Wrap(spacing: 10, runSpacing: 8, children: [
        _reviewButton(w, learned),
        if (widget.canMark && !learned) _knownButton(hanzi),
        MyWordButton(hanzi: hanzi, progress: widget.progress, word: w),
      ]),
      if (taught != null)
        _taughtIn(
          '${taught.$1.tag.isEmpty ? 'HSK ${taught.$1.level}' : taught.$1.tag} · ${taught.$1.title}\n'
          'Lesson "${taught.$2.title}"',
          done: learned,
          style: quiet,
        ),
      if (icLesson != null)
        _taughtIn(
          'Integrated Chinese · Lesson ${icLesson.number}, ${icLesson.title}',
          done: widget.progress.trackDone('ic').contains(icLesson.id),
          style: quiet,
        ),
      if (hanzi.length > 1) ...[
        const _Heading('Characters'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in _characters(w)) _part(c.$1, c.$2),
        ]),
      ],
      if (hanzi.length == 1 && CharTree.has(hanzi)) ...[
        const _Heading('How it is built'),
        CharTree(char: hanzi, pinyin: w.pinyin, onOpen: _open),
      ],
      if (readings.isNotEmpty) ...[
        const _Heading('Dictionary'),
        for (final e in readings) _entry(e, scheme, onlyOne: readings.length == 1),
      ],
      if (examples.isNotEmpty) ...[
        const _Heading('Examples'),
        for (final s in examples)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  HanziText(s.hanzi, words: s.tiles, onWord: _open, style: const TextStyle(fontSize: 20)),
                  if (Settings.instance.showPinyin) Text(s.pinyin, style: TextStyle(color: scheme.primary)),
                  Text(s.meaning, style: quiet),
                ]),
              ),
              SpeakButton(s.hanzi, size: 32),
            ]),
          ),
      ],
      if (others.isNotEmpty) ...[
        _Heading('HSK words with $hanzi'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final o in others) ActionChip(label: Text(o, style: const TextStyle(fontSize: 18)), onPressed: () => _open(o)),
        ]),
      ],
      for (final s in storiesFor(hanzi)) ...[
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: CharStoryCard(s)),
      ],
      for (final g in lookAlikesFor(hanzi)) ...[
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Don\'t mix up ${g.title}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(g.tip),
          ]),
        ),
      ],
      if (readings.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text('Dictionary: CC-CEDICT, CC BY-SA 4.0. Character parts: Make Me a Hanzi, LGPL 3.',
            style: TextStyle(fontSize: 11, color: scheme.outline)),
      ],
    ];
  }

  Widget _title(String hanzi, Word? w) => Row(children: [
        if (_trail.length > 1)
          IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Back to ${_trail[_trail.length - 2].$1}',
            onPressed: () => setState(_trail.removeLast),
          ),
        Flexible(child: Text(hanzi, style: const TextStyle(fontSize: 48))),
        const SizedBox(width: 8),
        SpeakButton(hanzi),
      ]);

  Widget _reviewButton(Word w, bool learned) {
    final p = widget.progress;
    if (learned || p.isInReview(w)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.check, color: quizGreen),
          const SizedBox(width: 6),
          Text(learned ? 'You learned this word in a lesson' : 'On your review list'),
        ]),
      );
    }
    return FilledButton.icon(
      onPressed: () => p.addToReview(w, sentence: _trail.length == 1 ? widget.sentence : null),
      icon: const Icon(Icons.add),
      label: const Text('Add to daily review'),
    );
  }

  /// For words the learner knows from elsewhere: the reader stops highlighting them.
  Widget _knownButton(String hanzi) {
    final known = widget.progress.markedKnown.contains(hanzi);
    return OutlinedButton.icon(
      onPressed: () => widget.progress.setKnown(hanzi, !known),
      icon: Icon(known ? Icons.check_circle : Icons.check, color: known ? quizGreen : null),
      label: Text(known ? 'Marked as known' : 'I know this'),
    );
  }

  /// The characters of a word, each read the way it is in that word: 行 is háng in 银行, not xíng.
  static List<(String, Word?)> _characters(Word word) {
    final chars = word.hanzi.split('');
    final syllables = splitSyllables(word.pinyin, chars.length);
    final seen = <String>{};
    return [
      for (final (i, c) in chars.indexed)
        if (isChinese(c) && seen.add(c)) (c, _reading(c, syllables?[i])),
    ];
  }

  static Word? _reading(String c, String? syllable) {
    bool fits(String pinyin) => syllable == null || sameReading(c, pinyin, syllable);
    final taught = wordFor(c);
    if (taught != null && fits(taught.pinyin)) return taught;
    final entries = Dictionary.instance.lookup(c);
    final e = entries.where((e) => fits(e.pinyin)).firstOrNull ?? entries.firstOrNull;
    return e == null ? taught : Word(c, e.pinyin, e.shortMeaning);
  }

  /// One character of a longer word: tap to open it.
  Widget _part(String c, Word? w) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _open(c, w),
        child: Container(
          width: 130,
          padding: const EdgeInsets.all(10),
          child: Column(children: [
            Text(c, style: const TextStyle(fontSize: 28)),
            if (w != null) ...[
              Text(w.pinyin, style: TextStyle(color: scheme.primary)),
              Text(w.meaning, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _entry(DictEntry e, ColorScheme scheme, {required bool onlyOne}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!onlyOne) Text(e.pinyin, style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600)),
          for (final (i, m) in e.meanings.map(_plain).indexed)
            HanziText(e.meanings.length == 1 ? m : '${i + 1}. $m', onWord: _open, style: const TextStyle(height: 1.4)),
        ]),
      );

  /// "CL:家 (jiā),个 (gè)" is the dictionary's way to list counting words.
  static String _plain(String m) =>
      m.startsWith('CL:') ? 'Counted with ${m.substring(3).replaceAll(',', ', ')}' : m;

  /// Up to two sentences from the lessons that use the word.
  static List<Sentence> _examples(String hanzi) => allLessons
      .expand((l) => l.sentences)
      .where((s) => s.tiles.contains(hanzi))
      .take(2)
      .toList();

  /// Where a lesson teaches the word, and whether that lesson is done.
  Widget _taughtIn(String text, {required bool done, required TextStyle style}) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(children: [
          Icon(done ? Icons.check_circle : Icons.school_outlined,
              size: 18, color: done ? quizGreen : Theme.of(context).colorScheme.outline),
          const SizedBox(width: 6),
          Expanded(child: Text(done ? '$text (done)' : text, style: style)),
        ]),
      );

  /// Up to twelve words of the HSK lists that contain a character, the easiest first.
  static List<String> _wordsWith(String c) => [
        for (final words in hskSyllabus.values)
          for (final w in words)
            if (w.length > 1 && w.contains(c)) w,
      ].take(12).toList();
}

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 6),
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      );
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color, onColor;
  const _Tag(this.text, this.color, this.onColor);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: onColor)),
      );
}
