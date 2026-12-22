import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../logic/device.dart';
import '../logic/speech.dart';

/// R plays [text] again and S plays it slowly, on every screen that asks you something. Null: there
/// is nothing to hear yet.
KeyEventResult soundKeys(KeyEvent e, String? text) {
  if (e is! KeyDownEvent || _withModifier) return KeyEventResult.ignored;
  final slow = e.logicalKey == LogicalKeyboardKey.keyS;
  if (!slow && e.logicalKey != LogicalKeyboardKey.keyR) return KeyEventResult.ignored;
  if (text != null && text.isNotEmpty) Speech.instance.say(text, slow: slow);
  return KeyEventResult.handled;
}

bool get _withModifier {
  final keys = HardwareKeyboard.instance;
  return keys.isControlPressed || keys.isMetaPressed || keys.isAltPressed;
}

/// A key together with Ctrl, or with ⌘ on a Mac.
SingleActivator ctrl(LogicalKeyboardKey key) => SingleActivator(key, control: !onApple, meta: onApple);

final _ctrl = onApple ? '⌘' : 'Ctrl';

/// Every shortcut, by where it works: (keys, what they do).
List<(String, List<(String, String)>)> get shortcutList => [
      (
        'Everywhere in an exercise',
        [
          ('1 – 9', 'Pick an answer or a word'),
          ('Enter', 'Check, then go on'),
          ('R', 'Listen again'),
          ('S', 'Listen slowly'),
          ('Backspace', 'Take back the last word'),
          ('Esc', 'Leave a lesson or the daily review'),
        ],
      ),
      (
        'Daily review with flip cards',
        [
          ('Space', 'Turn the card. Once turned: Good'),
          ('1  2  3  4', 'Again, Hard, Good, Easy'),
          ('F', 'Change between flip cards and questions'),
        ],
      ),
      (
        'On the home screen',
        [
          ('$_ctrl 1 – 4', 'Learn, Practice, Read, Me'),
          ('$_ctrl D', 'Start the daily review'),
          ('$_ctrl ,', 'Settings'),
          ('F1', 'This list'),
        ],
      ),
    ];

/// Shows every keyboard shortcut.
Future<void> showShortcuts(BuildContext context) => showDialog<void>(
      context: context,
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          title: const Text('Keyboard shortcuts'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final (where, keys) in shortcutList) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 6),
                    child: Text(where, style: TextStyle(fontWeight: FontWeight.bold, color: scheme.primary)),
                  ),
                  for (final (key, what) in keys)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(children: [
                        SizedBox(width: 120, child: Align(alignment: Alignment.centerLeft, child: KeyCap(key))),
                        Expanded(child: Text(what)),
                      ]),
                    ),
                ],
              ]),
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
        );
      },
    );

/// A key as it is drawn in help texts.
class KeyCap extends StatelessWidget {
  final String label;
  const KeyCap(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}

/// A line of keys under an exercise, on computers only.
class KeyHints extends StatelessWidget {
  final List<(String, String)> keys;
  const KeyHints(this.keys, {super.key});

  @override
  Widget build(BuildContext context) => onPhone
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final (key, what) in keys)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  KeyCap(key),
                  const SizedBox(width: 6),
                  Text(what, style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ]),
            ],
          ),
        );
}
