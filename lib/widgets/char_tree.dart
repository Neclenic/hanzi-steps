import 'package:flutter/material.dart';

import '../data/course.dart';
import '../logic/components.dart';
import '../logic/dictionary.dart';
import 'hanzi_text.dart';

/// How a character is built: a tree of its parts, which part gives the sound and which the meaning,
/// and other characters with the same sound part. [onOpen] is called with a part that is tapped.
class CharTree extends StatelessWidget {
  final String char;
  final String pinyin; // how it is read here
  final void Function(String char) onOpen;
  const CharTree({super.key, required this.char, required this.pinyin, required this.onOpen});

  static const _meaning = Color(0xFF1565C0), _sound = Color(0xFFB35900);

  /// On a dark background the two colours are too deep to read.
  static Color _ink(ColorScheme scheme, Color c) =>
      scheme.brightness == Brightness.light ? c : Color.lerp(c, Colors.white, 0.55)!;

  /// Whether there is anything to say about a character.
  static bool has(String char) {
    final b = Components.instance.of(char);
    return b != null && (Components.instance.tree(char) != null || b.hint != null);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final data = Components.instance;
    final build = data.of(char)!;
    final tree = data.tree(char);
    final soundPart = build.soundPart;
    // The family of its sound part; for a character that is itself a sound part, its own.
    final own = data.soundFamily(char), siblings = soundPart == null ? const <String>[] : data.soundFamily(soundPart);
    final (part, family) = own.length >= siblings.length ? (char, own) : (soundPart!, siblings);
    final others = [for (final c in family) if (c != char) c].take(12).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (tree != null) ...[
        // A wide tree is drawn smaller, so that all of it can be seen on a phone.
        Center(child: FittedBox(fit: BoxFit.scaleDown, child: _node(context, tree, root: true))),
        const SizedBox(height: 12),
      ],
      ..._story(scheme, build),
      if (others.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text('More characters with $part for the sound', style: TextStyle(color: scheme.onSurfaceVariant)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in others)
            ActionChip(
              label: Text.rich(TextSpan(children: [
                TextSpan(text: c, style: const TextStyle(fontSize: 20)),
                TextSpan(text: '  ${partPinyin(c) ?? ''}', style: TextStyle(fontSize: 13, color: scheme.primary)),
              ])),
              onPressed: () => onOpen(c),
            ),
        ]),
      ],
    ]);
  }

  /// In words: what gives the sound, what the meaning, or a way to remember the character.
  List<Widget> _story(ColorScheme scheme, CharBuild b) {
    Widget line(IconData icon, Color color, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 18, color: _ink(scheme, color))),
            const SizedBox(width: 8),
            Expanded(child: HanziText(text, onWord: onOpen, style: const TextStyle(height: 1.4))),
          ]),
        );
    final sound = b.soundPart, soundPinyin = sound == null ? null : partPinyin(sound, own: pinyin);
    return [
      if (b.kind == CharKind.sound) ...[
        if (b.meaningPart case final m?)
          line(Icons.lightbulb_outline, _meaning, '${partLooks[m] ?? m} gives the meaning${b.hint == null ? '' : ': ${b.hint}'}'),
        if (sound != null)
          line(
            Icons.volume_up_outlined,
            _sound,
            '$sound gives the sound${soundPinyin == null ? '' : ': $soundPinyin, ${soundMatch(pinyin, soundPinyin)}'}',
          ),
      ] else if (b.hint case final hint?)
        line(
          b.kind == CharKind.picture ? Icons.brush_outlined : Icons.lightbulb_outline,
          _meaning,
          '${b.kind == CharKind.picture ? 'A picture' : 'To remember it'}: $hint',
        ),
    ];
  }


  /// What a part means, in a few words.
  static String? _meaningOf(String c) {
    if (radicalFor(c) case final r?) return r.meaning;
    if (c == '⺼') return 'flesh, the body';
    if (Components.instance.of(c)?.meaning case final m?) return m;
    if (wordFor(c) case final w?) return w.meaning;
    return Dictionary.instance.lookup(c).firstOrNull?.shortMeaning;
  }

  /// [above]: the reading of the character this is a part of.
  Widget _node(BuildContext context, PartNode n, {String? above, bool root = false}) => Column(mainAxisSize: MainAxisSize.min, children: [
        _tile(context, n, above: above, root: root),
        if (n.parts.isNotEmpty) ...[
          SizedBox(width: 2, height: 10, child: ColoredBox(color: Theme.of(context).colorScheme.outlineVariant)),
          Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final (i, p) in n.parts.indexed)
              IntrinsicWidth(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SizedBox(
                    height: 12,
                    child: CustomPaint(
                      painter: _Branch(Theme.of(context).colorScheme.outlineVariant,
                          left: i > 0, right: i < n.parts.length - 1),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Align(alignment: Alignment.topCenter, child: _node(context, p, above: root ? pinyin : partPinyin(n.char))),
                  ),
                ]),
              ),
          ]),
        ],
      ]);

  Widget _tile(BuildContext context, PartNode n, {required String? above, required bool root}) {
    final scheme = Theme.of(context).colorScheme;
    final c = partLooks[n.char] ?? n.char;
    final color = switch (n.role) { PartRole.meaning => _meaning, PartRole.sound => _sound, PartRole.none => null };
    final ink = color == null ? null : _ink(scheme, color);
    final py = root
        ? pinyin
        : partLooks.containsKey(n.char)
            ? null
            : partPinyin(n.char, own: n.role == PartRole.sound ? above : null);
    final meaning = root ? null : _meaningOf(n.char);
    return Material(
      color: root ? scheme.primaryContainer : scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: ink ?? scheme.outlineVariant, width: ink == null ? 1 : 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: root ? null : () => onOpen(c),
        child: Container(
          constraints: const BoxConstraints(minWidth: 64, maxWidth: 104),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(c, style: TextStyle(fontSize: root ? 34 : 26, height: 1.2)),
            if (py != null) Text(py, style: TextStyle(fontSize: 13, color: scheme.primary)),
            if (meaning != null)
              Text(meaning,
                  textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
            if (ink != null)
              Text(n.role == PartRole.sound ? 'SOUND' : 'MEANING',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5, color: ink)),
          ]),
        ),
      ),
    );
  }
}

/// The line from the bar above down to one part, and the bar to its neighbours.
class _Branch extends CustomPainter {
  final Color color;
  final bool left, right;
  const _Branch(this.color, {required this.left, required this.right});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    final middle = size.width / 2;
    canvas.drawLine(Offset(middle, 0), Offset(middle, size.height), paint);
    if (left) canvas.drawLine(const Offset(0, 1), Offset(middle, 1), paint);
    if (right) canvas.drawLine(Offset(middle, 1), Offset(size.width, 1), paint);
  }

  @override
  bool shouldRepaint(_Branch old) => old.color != color || old.left != left || old.right != right;
}
