import 'package:flutter/material.dart';

import '../data/integrated_chinese.dart';
import '../data/textbook.dart' show TbLine;
import '../logic/integrated_chinese.dart';
import '../logic/progress.dart';
import '../logic/settings.dart';
import '../logic/speech.dart';
import '../logic/textbook.dart';
import '../widgets/hanzi_text.dart';
import '../widgets/page_padding.dart';
import '../widgets/quiz_parts.dart';
import '../widgets/speak_button.dart';
import 'textbook_screen.dart' show RubyLine, TbQuizScreen, showTbWord;

/// The Integrated Chinese track: its books and their lessons.
class IntegratedChineseScreen extends StatelessWidget {
  final Progress progress;
  const IntegratedChineseScreen({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: progress,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Integrated Chinese 中文听说读写')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(padding: pagePadding(context, const EdgeInsets.all(16)), children: [
              for (final book in integratedChineseBooks) ...[
                Text(book.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                if (book.lessons.isNotEmpty)
                  Text(
                    'The words and grammar follow the textbook, lesson by lesson. The dialogues, explanations and '
                    'exercises are written for this app, so you can use them next to the book.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                const SizedBox(height: 12),
                for (final l in book.lessons) _LessonCard(progress: progress, lesson: l),
                if (book.coming.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Coming next', style: TextStyle(fontWeight: FontWeight.bold, color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  for (final c in book.coming)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [
                        Icon(Icons.hourglass_empty, size: 16, color: scheme.outline),
                        const SizedBox(width: 10),
                        Expanded(child: Text(c, style: TextStyle(color: scheme.onSurfaceVariant))),
                      ]),
                    ),
                ],
                const SizedBox(height: 16),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

/// The exercises of a lesson in order: (key, title, what you do, number of questions).
List<(String, String, String, int)> _exercises(IcLesson l) => [
      for (final (i, p) in l.parts.indexed)
        (
          icWordsKey(l, i),
          'Words of dialogue ${i + 1}',
          'Meaning, characters and sound',
          p.vocab.where((w) => !w.isPerson).length,
        ),
      for (final e in IcExercise.values) (e.key(l), '${e.title} ${e.zh}', e.about, e.count(l)),
    ];

class _LessonCard extends StatelessWidget {
  final Progress progress;
  final IcLesson lesson;
  const _LessonCard({required this.progress, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = lesson;
    final finished = progress.trackDone('ic').contains(l.id);
    final all = _exercises(l), tried = all.where((e) => progress.trackBest(e.$1) != null).length;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => IcLessonScreen(progress: progress, lesson: l))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: finished ? quizGreen : scheme.primaryContainer,
              child: finished
                  ? const Icon(Icons.check, color: Colors.white)
                  : Text('${l.number}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Lesson ${l.number} · ${l.title}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                Text(
                  '${l.titleZh} · ${l.vocab.length} words · '
                  '${l.parts.expand((p) => p.grammar).length} grammar points',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                if (tried > 0) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: tried / all.length,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                    semanticsLabel: '$tried of ${all.length} exercises done',
                  ),
                ],
              ]),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ]),
        ),
      ),
    );
  }
}

/// One Integrated Chinese lesson: a tab for each dialogue (with its words and grammar), the reading,
/// and the exercises.
class IcLessonScreen extends StatefulWidget {
  final Progress progress;
  final IcLesson lesson;
  const IcLessonScreen({super.key, required this.progress, required this.lesson});

  @override
  State<IcLessonScreen> createState() => _IcLessonScreenState();
}

class _IcLessonScreenState extends State<IcLessonScreen> {
  static const _finishXp = 10;
  bool _pinyin = Settings.instance.showPinyin;
  bool _readingPinyin = false; // the reading starts without, to try it first
  bool _english = false;
  (List<IcLine>, int)? _playing; // the text being read out, and the line it is at
  int _round = 0; // goes up when playing starts or stops, so an earlier round knows it is over

  IcLesson get _l => widget.lesson;
  Progress get _p => widget.progress;

  @override
  void dispose() {
    _round++;
    super.dispose();
  }

  // ---- Listening ----

  Future<void> _play(List<IcLine> lines) async {
    final round = ++_round;
    for (var i = 0; i < lines.length; i++) {
      setState(() => _playing = (lines, i));
      final text = lines[i].asTbLine.text;
      await Speech.instance.sayAndWait(text, Duration(milliseconds: 700 + 230 * text.length));
      if (!mounted || round != _round) return;
    }
    setState(() => _playing = null);
  }

  void _stop() {
    _round++;
    Speech.instance.stop();
    setState(() => _playing = null);
  }

  void _say(String text) {
    if (_playing != null) _stop();
    Speech.instance.say(text);
  }

  /// Opens the sheet for a word, with the reading it has in [line].
  void _word(String token, IcLine line) {
    if (_playing != null) _stop();
    showTbWord(context, _p, token, word: icWordIn(line, token), sentence: line.asTbLine.text);
  }

  void _vocab(IcWord w) {
    if (_playing != null) _stop();
    showTbWord(context, _p, w.hanzi, word: w.asWord);
  }

  // ---- Exercises ----

  void _quiz(String key, String title, List<TbQuestion> Function() build) {
    if (_playing != null) _stop();
    final answers = <String, bool>{};
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => TbQuizScreen(
        title: title,
        build: () {
          answers.clear();
          return build();
        },
        onAnswer: (q, right) {
          if (q is TbChoice && q.tag != null) answers[q.tag!] = (answers[q.tag!] ?? true) && right;
        },
        onFinish: (right, total) async {
          final xp = 2 + right;
          await _p.finishTrackExercise(key, right, xp, words: icReviewWords(_l), answers: {...answers});
          return xp;
        },
      ),
    ));
  }

  void _words(int part) => _quiz(
      icWordsKey(_l, part), 'Words of dialogue ${part + 1}', () => buildIcWords(_l, _l.parts[part]));

  void _exercise(IcExercise e) => _quiz(e.key(_l), e.title, () => buildIcExercise(_l, e));

  Future<void> _finish() async {
    final messenger = ScaffoldMessenger.of(context), navigator = Navigator.of(context);
    final words = icReviewWords(_l);
    final fresh = words.where((w) => !_p.isInReview(w.$1)).length;
    await _p.finishTrackLesson('ic', _l.id, _finishXp, words: words);
    messenger.showSnackBar(SnackBar(
      content: Text(fresh == 0
          ? 'Lesson ${_l.number} is done. Its words are in your daily review.'
          : 'Lesson ${_l.number} is done. $fresh more words are in your daily review.'),
    ));
    navigator.pop();
  }

  // ---- The page ----

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _p,
        builder: (context, _) => DefaultTabController(
          length: _l.parts.length + 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text('Lesson ${_l.number} · ${_l.title} ${_l.titleZh}'),
              bottom: TabBar(
                tabs: [
                  for (var i = 0; i < _l.parts.length; i++) Tab(text: 'Dialogue ${i + 1}'),
                  const Tab(text: 'Reading'),
                  const Tab(text: 'Exercises'),
                ],
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              ),
            ),
            body: TabBarView(children: [
              for (final (i, p) in _l.parts.indexed) _page('part$i', _part(i, p)),
              _page('reading', _reading()),
              _page('exercises', _exerciseList()),
            ]),
          ),
        ),
      );

  Widget _page(String key, List<Widget> children) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            key: PageStorageKey('${_l.id}-$key'),
            padding: pagePadding(context, const EdgeInsets.fromLTRB(16, 16, 16, 40)),
            children: children,
          ),
        ),
      );

  Widget _section(String title, [Widget? trailing]) => Padding(
        padding: const EdgeInsets.only(top: 28, bottom: 8),
        child: Row(children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
          ?trailing,
        ]),
      );

  /// Listen to a whole text, and show or hide its pinyin and English.
  Widget _controls(List<IcLine> lines, {required bool pinyin, required ValueChanged<bool> onPinyin}) {
    final playing = identical(_playing?.$1, lines);
    return Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
      ValueListenableBuilder<bool>(
        valueListenable: Speech.instance.available,
        builder: (context, ok, _) => !ok
            ? const SizedBox.shrink()
            : FilledButton.tonalIcon(
                onPressed: playing ? _stop : () => _play(lines),
                icon: Icon(playing ? Icons.stop : Icons.play_arrow),
                label: Text(playing ? 'Stop' : 'Listen to it all'),
              ),
      ),
      FilterChip(label: const Text('Pinyin'), selected: pinyin, onSelected: onPinyin),
      FilterChip(label: const Text('English'), selected: _english, onSelected: (v) => setState(() => _english = v)),
    ]);
  }

  List<Widget> _part(int i, IcPart p) {
    final scheme = Theme.of(context).colorScheme;
    final names = [for (final w in p.vocab) if (w.isPerson) w];
    return [
      if (i == 0) ...[
        Text('After this lesson you can:', style: TextStyle(color: scheme.onSurfaceVariant)),
        for (final g in _l.goals)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.only(top: 2, right: 6),
                child: Icon(Icons.check, size: 16, color: quizGreen),
              ),
              Expanded(child: Text(g)),
            ]),
          ),
        const SizedBox(height: 20),
      ],
      Text(p.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      Text(p.scene, style: TextStyle(color: scheme.onSurfaceVariant, fontStyle: FontStyle.italic)),
      const SizedBox(height: 10),
      _controls(p.lines, pinyin: _pinyin, onPinyin: (v) => setState(() => _pinyin = v)),
      const SizedBox(height: 10),
      for (final (n, line) in p.lines.indexed)
        _Bubble(
          line: line,
          left: line.speaker == p.lines.first.speaker,
          pinyin: _pinyin,
          english: _english,
          playing: identical(_playing?.$1, p.lines) && _playing!.$2 == n,
          onWord: (t) => _word(t, line),
          onSay: () => _say(line.asTbLine.text),
        ),
      Text('Tap a word to see what it means.', style: TextStyle(fontSize: 12, color: scheme.outline)),
      _section(
        'Words 生词',
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: quizGreen, foregroundColor: Colors.white),
          onPressed: () => _words(i),
          icon: const Icon(Icons.style),
          label: const Text('Practise'),
        ),
      ),
      LayoutBuilder(builder: (context, c) {
        final columns = c.maxWidth >= 620 ? 2 : 1;
        return Wrap(spacing: 12, children: [
          for (final w in p.vocab)
            if (!w.isPerson)
              SizedBox(
                width: (c.maxWidth - 12 * (columns - 1)) / columns,
                child: _WordRow(w, onTap: () => _vocab(w), onSay: () => _say(w.hanzi)),
              ),
        ]);
      }),
      if (names.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(
          'In the book you also meet ${[for (final w in names) '${w.hanzi} ${w.pinyin}'].join(' and ')}. '
          'Names of people are not part of the practice.',
          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
        ),
      ],
      _section('Grammar 语法'),
      for (final g in p.grammar) _grammar(g),
      if (p.notes.isNotEmpty) ...[
        _section('Good to know'),
        for (final (about, note) in p.notes)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(about, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              HanziText(note, style: const TextStyle(fontSize: 15, height: 1.4)),
            ]),
          ),
      ],
    ];
  }

  Widget _grammar(IcGrammar g) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${g.number}. ${g.title}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(8)),
            child: Text(g.pattern, style: TextStyle(fontSize: 16, color: scheme.onPrimaryContainer)),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: HanziText(g.explain, style: const TextStyle(fontSize: 15, height: 1.4)),
          ),
          const SizedBox(height: 6),
          for (final e in g.examples)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    RubyLine(e.asTbLine, pinyin: _pinyin, size: 21, onWord: (t) => _word(t, e)),
                    Text(e.en, style: TextStyle(color: scheme.onSurfaceVariant)),
                  ]),
                ),
                SpeakButton(e.asTbLine.text, size: 36),
              ]),
            ),
          if (g.mistake case (final wrong, final right)?) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 20, runSpacing: 4, children: [
              _verdict(Icons.close, quizRed, wrong, 'Wrong', struck: true),
              _verdict(Icons.check, quizGreen, right, 'Right'),
            ]),
          ],
        ]),
      ),
    );
  }

  Widget _verdict(IconData icon, Color color, String text, String label, {bool struck = false}) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color, semanticLabel: label),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 18,
                decoration: struck ? TextDecoration.lineThrough : null,
                decorationColor: color,
              ),
            ),
          ),
        ],
      );

  List<Widget> _reading() {
    final scheme = Theme.of(context).colorScheme;
    final playing = identical(_playing?.$1, _l.reading) ? _playing!.$2 : null;
    return [
      Text(_l.readingTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      Text('Try it without the pinyin first, then check.', style: TextStyle(color: scheme.onSurfaceVariant)),
      const SizedBox(height: 10),
      _controls(_l.reading, pinyin: _readingPinyin, onPinyin: (v) => setState(() => _readingPinyin = v)),
      const SizedBox(height: 12),
      // The page of a book: warm paper, like the school textbook.
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
        decoration: BoxDecoration(
          color: paperColor(scheme),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(children: [
          for (final (n, line) in _l.reading.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              decoration: BoxDecoration(
                color: playing == n ? scheme.primary.withValues(alpha: 0.12) : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    RubyLine(line.asTbLine, pinyin: _readingPinyin, size: 25, onWord: (t) => _word(t, line)),
                    if (_english) Text(line.en, style: TextStyle(color: scheme.onSurfaceVariant)),
                  ]),
                ),
                SpeakButton(line.asTbLine.text, size: 36),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: quizGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(50),
        ),
        onPressed: () => _exercise(IcExercise.read),
        icon: const Icon(Icons.quiz),
        label: Text('Answer ${_l.asks.length} questions'),
      ),
    ];
  }

  List<Widget> _exerciseList() {
    final scheme = Theme.of(context).colorScheme;
    final finished = _p.trackDone('ic').contains(_l.id);
    final parts = _l.parts.length;
    return [
      for (final (i, (key, title, about, count)) in _exercises(_l).indexed)
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Icon(
              i < parts
                  ? Icons.style
                  : switch (IcExercise.values[i - parts]) {
                      IcExercise.listen => Icons.hearing,
                      IcExercise.fill => Icons.space_bar,
                      IcExercise.order => Icons.swap_horiz,
                      IcExercise.translate => Icons.keyboard,
                      IcExercise.read => Icons.menu_book,
                    },
              color: scheme.primary,
            ),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('$about · $count questions'),
            trailing: switch (_p.trackBest(key)) {
              final best? => Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('$best / $count', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 6),
                  Icon(best == count ? Icons.check_circle : Icons.replay,
                      color: best == count ? quizGreen : scheme.outline, size: 22),
                ]),
              null => const Icon(Icons.chevron_right),
            },
            onTap: () => i < parts ? _words(i) : _exercise(IcExercise.values[i - parts]),
          ),
        ),
      const SizedBox(height: 16),
      FilledButton.icon(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        icon: Icon(finished ? Icons.check : Icons.flag),
        label: Text(finished ? 'Lesson finished' : 'Finish the lesson · +$_finishXp XP'),
        onPressed: finished ? null : _finish,
      ),
      const SizedBox(height: 8),
      Text(
        'Its words go into your daily review, ten a day. A word you already review from the HSK course '
        'keeps its card, so you never review it twice.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
      ),
    ];
  }
}

/// One line of a dialogue: the first speaker on the left, the others on the right.
class _Bubble extends StatelessWidget {
  final IcLine line;
  final bool left;
  final bool pinyin;
  final bool english;
  final bool playing;
  final ValueChanged<String> onWord;
  final VoidCallback onSay;
  const _Bubble({
    required this.line,
    required this.left,
    required this.pinyin,
    required this.english,
    required this.playing,
    required this.onWord,
    required this.onSay,
  });

  /// Everyone keeps their colour through the lessons.
  static const _colors = [Color(0xFF1565C0), Color(0xFFB3471B), Color(0xFF6A3FA0), Color(0xFF00796B)];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _colors[icPeople.keys.toList().indexOf(line.speaker) % _colors.length];
    final avatar = Column(children: [
      CircleAvatar(
        radius: 18,
        backgroundColor: color,
        child: Text(line.speaker.substring(line.speaker.length - 1), style: const TextStyle(color: Colors.white, fontSize: 18)),
      ),
      Text(line.speaker, style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
    ]);
    final TbLine text = line.asTbLine;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: left ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (left) ...[avatar, const SizedBox(width: 8)] else const SizedBox(width: 24),
          Flexible(
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 8, 4, 10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: playing ? color : Colors.transparent, width: 2),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Flexible(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    RubyLine(text, pinyin: pinyin, size: 23, onWord: onWord),
                    if (english)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(line.en, style: TextStyle(color: scheme.onSurfaceVariant)),
                      ),
                  ]),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: Speech.instance.available,
                  builder: (context, ok, _) => ok
                      ? IconButton(
                          tooltip: 'Listen to this line',
                          visualDensity: VisualDensity.compact,
                          icon: Icon(Icons.volume_up_rounded, size: 22, color: scheme.primary),
                          onPressed: onSay,
                        )
                      : const SizedBox(width: 10),
                ),
              ]),
            ),
          ),
          if (!left) ...[const SizedBox(width: 8), avatar] else const SizedBox(width: 24),
        ],
      ),
    );
  }
}

class _WordRow extends StatelessWidget {
  final IcWord word;
  final VoidCallback onTap;
  final VoidCallback onSay;
  const _WordRow(this.word, {required this.onTap, required this.onSay});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: scheme.outlineVariant))),
        child: Row(children: [
          SizedBox(width: 84, child: Text(word.hanzi, style: const TextStyle(fontSize: 25))),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text.rich(TextSpan(children: [
                TextSpan(text: word.pinyin, style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600)),
                TextSpan(text: '  ${word.partOfSpeech}', style: TextStyle(fontSize: 12, color: scheme.outline)),
              ])),
              Text(word.english, style: const TextStyle(fontSize: 14)),
            ]),
          ),
          SpeakButton(word.hanzi, size: 36),
        ]),
      ),
    );
  }
}
