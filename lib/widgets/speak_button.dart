import 'package:flutter/material.dart';

import '../logic/device.dart';
import '../logic/speech.dart';

/// A speaker button that reads Chinese aloud. Hidden when there's no voice.
class SpeakButton extends StatelessWidget {
  final String text;
  final double size;
  final bool filled;
  const SpeakButton(this.text, {super.key, this.size = 40, this.filled = false});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: Speech.instance.available,
        builder: (context, ok, _) {
          if (!ok) {
            return filled
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('(No Chinese voice on this $deviceName)'),
                  )
                : const SizedBox.shrink();
          }
          final scheme = Theme.of(context).colorScheme;
          final icon = Icon(Icons.volume_up_rounded, size: size * 0.6);
          void play() => Speech.instance.say(text);
          return filled
              ? SizedBox(
                  width: size,
                  height: size,
                  child: IconButton.filled(
                    onPressed: play,
                    icon: icon,
                    tooltip: 'Play again (R)',
                    style: IconButton.styleFrom(backgroundColor: const Color(0xFF2E86AB), foregroundColor: Colors.white),
                  ),
                )
              : IconButton(onPressed: play, icon: icon, color: scheme.primary, tooltip: 'Listen (R)');
        },
      );
}
