import 'package:flutter/material.dart';

import '../data/integrated_chinese.dart';
import '../logic/progress.dart';
import '../logic/settings.dart';
import '../logic/speech.dart';
import 'textbook_screen.dart' show RubyLine;

/// The Integrated Chinese track: its books and their lessons.
class IntegratedChineseScreen extends StatelessWidget {
  final Progress progress;
  const IntegratedChineseScreen({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: progress,
      builder: (context, _) {
        final done = progress.trackDone('ic');
        return Scaffold(
          appBar: AppBar(title: const Text('Integrated Chinese 中文听说读写')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                for (final book in integratedChineseBooks) ...[
                  Text(book.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (book.lessons.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(children: [
                          Icon(Icons.menu_book, size: 40, color: scheme.primary),
                          const SizedBox(height: 8),
                          const Text('Lessons are on their way', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                            'The dialogues, vocabulary and grammar of ${book.title} will appear here, '
                            'lesson by lesson, once they are added from the textbook.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                        ]),
                      ),
                    )
                  else
                    for (final l in book.lessons)
                      Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: done.contains(l.id) ? const Color(0xFF2E9E5B) : scheme.primaryContainer,
                            child: done.contains(l.id) ? const Icon(Icons.check, color: Colors.white) : Text('${l.number}'),
                          ),
                          title: Text('Lesson ${l.number} · ${l.title}'),
                          subtitle: Text('${l.titleZh} · ${l.vocab.length} words · ${l.grammar.length} grammar points'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => IcLessonScreen(progress: progress, lesson: l))),
                        ),
                      ),
                  const SizedBox(height: 16),
                ],
              ]),
            ),
          ),
        );
      },
    );
  }
}

/// One Integrated Chinese lesson: its texts with pinyin, its vocabulary and its grammar.
class IcLessonScreen extends StatefulWidget {
  final Progress progress;
  final IcLesson lesson;
  const IcLessonScreen({super.key, required this.progress, required this.lesson});

  @override
  State<IcLessonScreen> createState() => _IcLessonScreenState();
}

class _IcLessonScreenState extends State<IcLessonScreen> {
  static const _xp = 10;
  bool _pinyin = Settings.instance.showPinyin;
  bool _english = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = widget.lesson;
    final finished = widget.progress.trackDone('ic').contains(l.id);
    return Scaffold(
      appBar: AppBar(title: Text('Lesson ${l.number} · ${l.titleZh}'), actions: [
        IconButton(
          tooltip: _pinyin ? 'Hide pinyin' : 'Show pinyin',
          icon: Icon(_pinyin ? Icons.abc : Icons.abc_outlined),
          onPressed: () => setState(() => _pinyin = !_pinyin),
        ),
        IconButton(
          tooltip: _english ? 'Hide English' : 'Show English',
          icon: Icon(_english ? Icons.translate : Icons.g_translate_outlined),
          onPressed: () => setState(() => _english = !_english),
        ),
      ]),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text(l.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            for (final t in l.texts) ...[
              const SizedBox(height: 16),
              Text(t.title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: scheme.primary)),
              for (final line in t.lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (line.speaker.isNotEmpty)
                      SizedBox(width: 44, child: Text('${line.speaker}:', style: const TextStyle(fontWeight: FontWeight.bold))),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        RubyLine(line.asTbLine, pinyin: _pinyin, size: 24),
                        if (_english) Text(line.en, style: TextStyle(color: scheme.onSurfaceVariant)),
                      ]),
                    ),
                    IconButton(
                      icon: const Icon(Icons.volume_up),
                      tooltip: 'Listen',
                      onPressed: () => Speech.instance.say(line.asTbLine.text),
                    ),
                  ]),
                ),
            ],
            if (l.vocab.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Vocabulary 生词', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              for (final w in l.vocab)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(w.hanzi, style: const TextStyle(fontSize: 22)),
                  subtitle: Text('${w.pinyin} · ${w.partOfSpeech} · ${w.english}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.volume_up),
                    tooltip: 'Listen',
                    onPressed: () => Speech.instance.say(w.hanzi),
                  ),
                ),
            ],
            if (l.grammar.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Grammar 语法', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              for (final g in l.grammar)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(g.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(g.explain),
                      for (final e in g.examples) Text('• $e', style: const TextStyle(fontSize: 18)),
                    ]),
                  ),
                ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              icon: Icon(finished ? Icons.check : Icons.flag),
              label: Text(finished ? 'Finished' : 'Finish the lesson · +$_xp XP'),
              onPressed: finished
                  ? null
                  : () async {
                      await widget.progress.finishTrackLesson('ic', l.id, _xp);
                      if (context.mounted) Navigator.of(context).pop();
                    },
            ),
          ]),
        ),
      ),
    );
  }
}
