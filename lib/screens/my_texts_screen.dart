import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/hsk_levels.dart';
import '../db/database.dart';
import '../logic/device.dart';
import '../logic/dictionary.dart';
import '../logic/progress.dart';
import '../logic/reader.dart';
import '../logic/settings.dart';
import '../widgets/page_padding.dart';
import '../widgets/quiz_parts.dart';
import 'text_reader_screen.dart';

/// The learner's own texts: paste anything in Chinese, see how hard it is, and read it with every
/// word marked as known, learning or new.
class MyTextsScreen extends StatelessWidget {
  final Progress progress;
  const MyTextsScreen({super.key, required this.progress});

  static void _open(BuildContext context, Progress progress, ImportedText text) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => TextReaderScreen(progress: progress, text: text)));

  Future<void> _add(BuildContext context) async {
    final text = await Navigator.of(context)
        .push(MaterialPageRoute<ImportedText>(builder: (_) => AddTextScreen(progress: progress)));
    if (text != null && context.mounted) _open(context, progress, text);
  }

  Future<void> _delete(BuildContext context, ImportedText t) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this text?'),
        content: Text('"${t.title}" will be gone. Words you added from it stay on your review list.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes == true) await progress.deleteText(t);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DictionaryReady(
      builder: (context) => ListenableBuilder(
        listenable: Listenable.merge([progress, Settings.instance]),
        builder: (context, _) {
          final texts = progress.texts;
          final knowledge = WordKnowledge(progress, level: Settings.instance.readerLevel);
          return Scaffold(
            appBar: AppBar(title: const Text('My texts 我的文章')),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add),
              label: const Text('ADD A TEXT'),
            ),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: texts.isEmpty
                    ? _empty(scheme)
                    : ListView.builder(
                        padding: pagePadding(context, const EdgeInsets.fromLTRB(16, 16, 16, 96)),
                        itemCount: texts.length,
                        itemBuilder: (context, i) => _card(context, texts[i], knowledge, scheme),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _empty(ColorScheme scheme) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('📋', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          const Text('Read anything in Chinese', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            'Paste a message, an article or your class notes. You see how hard it is, which words you know and '
            'which are new, and you can add new words to your daily review with one tap.',
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ]),
      );

  Widget _card(BuildContext context, ImportedText t, WordKnowledge knowledge, ColorScheme scheme) {
    final grade = TextGrade.of(parsedText(t), knowledge);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _open(context, progress, t),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(t.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
                  ),
                  if (t.finished) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.check_circle, size: 18, color: quizGreen, semanticLabel: 'Read'),
                  ],
                ]),
                const SizedBox(height: 2),
                Text(t.content.replaceAll(RegExp(r'\s+'), ' '),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: scheme.onSurfaceVariant)),
                const SizedBox(height: 10),
                GradeBar(grade),
                const SizedBox(height: 6),
                Text(
                  '${hskLabel(grade.level)} text · ${grade.words} words · '
                  'you know ${percent(grade.share(WordStatus.known))}',
                  style: const TextStyle(fontSize: 13),
                ),
              ]),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete',
              onPressed: () => _delete(context, t),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Waits for the dictionary before showing a screen that needs it (a moment, once).
class DictionaryReady extends StatelessWidget {
  final WidgetBuilder builder;
  const DictionaryReady({super.key, required this.builder});

  @override
  Widget build(BuildContext context) => Dictionary.instance.isLoaded
      ? builder(context)
      : FutureBuilder(
          future: Dictionary.instance.load(),
          builder: (context, s) => switch (s) {
            AsyncSnapshot(hasError: true) => Scaffold(
                appBar: AppBar(),
                body: const Center(child: Text("The dictionary couldn't be opened. Please restart the app.")),
              ),
            _ when Dictionary.instance.isLoaded => builder(context),
            _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
          },
        );
}

/// The page where a text is pasted or typed. Returns the saved text.
class AddTextScreen extends StatefulWidget {
  final Progress progress;
  const AddTextScreen({super.key, required this.progress});

  @override
  State<AddTextScreen> createState() => _AddTextScreenState();
}

class _AddTextScreenState extends State<AddTextScreen> {
  /// A long book chapter. More would make the reader slow to open.
  static const _limit = 30000;

  final _title = TextEditingController(), _content = TextEditingController();
  final _writing = FocusNode();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _content.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _writing.dispose();
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = data?.text ?? '';
    if (text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('There is no text to paste. Copy some first.')));
      return;
    }
    // At the cursor, like any paste.
    final at = _content.selection, old = _content.text;
    final start = at.isValid ? at.start : old.length, end = at.isValid ? at.end : old.length;
    _content.value = TextEditingValue(
      text: old.replaceRange(start, end, text),
      selection: TextSelection.collapsed(offset: start + text.length),
    );
  }

  /// The first line, cut to a title's length.
  static String _titleFrom(String content) {
    final line = content.trim().split('\n').first.trim();
    final first = line.split(RegExp(r'(?<=[。？！])')).first;
    return first.length <= 24 ? first : '${first.substring(0, 24)}…';
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final content = _content.text.trim();
    final title = _title.text.trim().isEmpty ? _titleFrom(content) : _title.text.trim();
    final saved = await widget.progress.addText(title, content);
    if (mounted) Navigator.pop(context, saved);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = _content.text;
    final chinese = text.split('').where(isChinese).length;
    final problem = text.trim().isEmpty
        ? null
        : chinese == 0
            ? 'There is no Chinese in this text.'
            : text.length > _limit
                ? 'Too long: ${text.length} of $_limit characters. Split it into parts.'
                : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Add a text')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: pagePadding(context, const EdgeInsets.all(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // The title makes room while you type the text with a phone's keyboard.
              if (!(_writing.hasFocus && MediaQuery.viewInsetsOf(context).bottom > 0)) ...[
                TextField(
                  key: const ValueKey('textTitle'),
                  controller: _title,
                  decoration: const InputDecoration(
                    labelText: 'Title (optional)',
                    hintText: 'The first line is used if you leave this empty',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: TextField(
                  key: const ValueKey('textContent'),
                  controller: _content,
                  focusNode: _writing,
                  autofocus: !onPhone, // on a phone, most people paste
                  expands: true,
                  maxLines: null,
                  textAlignVertical: TextAlignVertical.top,
                  style: const TextStyle(fontSize: 20, height: 1.5),
                  decoration: const InputDecoration(
                    hintText: 'Paste or type Chinese here, simplified or traditional',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                problem ?? (chinese == 0 ? 'The text stays on this device.' : '$chinese Chinese characters'),
                style: TextStyle(color: problem == null ? scheme.onSurfaceVariant : scheme.error),
              ),
              const SizedBox(height: 12),
              Row(children: [
                OutlinedButton.icon(
                  onPressed: _paste,
                  icon: const Icon(Icons.content_paste),
                  label: const Text('PASTE'),
                ),
                const Spacer(),
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(160, 48)),
                  onPressed: chinese == 0 || problem != null || _busy ? null : _save,
                  icon: const Icon(Icons.menu_book),
                  label: const Text('READ IT'),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
