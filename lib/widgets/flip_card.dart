import 'package:flutter/material.dart';

import '../logic/device.dart';
import '../logic/speech.dart';
import '../logic/srs.dart';
import 'anim.dart';
import 'page_padding.dart';

/// A review card with two sides: the characters, then what they mean. You say yourself how well you
/// knew it.
class FlipCard extends StatelessWidget {
  final String hanzi;
  final String pinyin;
  final String meaning;
  final String? extra; // e.g. the sentence you met the word in
  final bool shown; // the back is showing
  final VoidCallback onShow;
  const FlipCard({
    super.key,
    required this.hanzi,
    required this.pinyin,
    required this.meaning,
    required this.shown,
    required this.onShow,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: shown ? null : onShow,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 340, minWidth: double.infinity),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              FittedBox(child: Text(hanzi, style: const TextStyle(fontSize: 88, height: 1.2))),
              if (!shown) ...[
                const SizedBox(height: 28),
                Text('Do you know it? Say it out loud, then turn the card.',
                    textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
              ] else
                FadeSlideIn(
                  child: Column(children: [
                    const SizedBox(height: 8),
                    Text(pinyin, style: TextStyle(fontSize: 28, color: scheme.primary, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Text(meaning, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22)),
                    if (extra != null) ...[
                      const SizedBox(height: 16),
                      Text(extra!, textAlign: TextAlign.center, style: TextStyle(fontSize: 17, color: scheme.onSurfaceVariant)),
                    ],
                  ]),
                ),
              const SizedBox(height: 16),
              ValueListenableBuilder<bool>(
                valueListenable: Speech.instance.available,
                builder: (context, ok, _) => !ok
                    ? const SizedBox.shrink()
                    : Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
                        TextButton.icon(
                          onPressed: () => Speech.instance.say(hanzi),
                          icon: const Icon(Icons.volume_up_rounded),
                          label: const Text('Listen'),
                        ),
                        TextButton.icon(
                          onPressed: () => Speech.instance.say(hanzi, slow: true),
                          icon: const Icon(Icons.slow_motion_video),
                          label: const Text('Slowly'),
                        ),
                      ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// The bar under a [FlipCard]: the button to turn it, then the four ratings with the days until the
/// card would come back.
class RatingBar extends StatelessWidget {
  final bool shown;
  final VoidCallback onShow;
  final Map<ReviewRating, int> days;
  final ValueChanged<ReviewRating> onRate;
  const RatingBar({super.key, required this.shown, required this.onShow, required this.days, required this.onRate});

  static const _colors = {
    ReviewRating.again: Color(0xFFC62828),
    ReviewRating.hard: Color(0xFFB35900),
    ReviewRating.good: Color(0xFF2E7D32),
    ReviewRating.easy: Color(0xFF1565C0),
  };

  /// "today", "3 days", "2 months".
  static String wait(int days) => switch (days) {
        <= 0 => 'today',
        1 => '1 day',
        < 60 => '$days days',
        < 365 => '${(days / 30.4).round()} months',
        _ => '1 year',
      };

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    return Padding(
      padding: pagePadding(context, const EdgeInsets.fromLTRB(16, 12, 16, 20)),
      child: SizedBox(
        height: 60,
        child: !shown
            ? SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    shape: shape,
                  ),
                  onPressed: onShow,
                  child: const Text('SHOW ANSWER'),
                ),
              )
            : Row(children: [
                for (final (i, r) in ReviewRating.values.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _colors[r],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        minimumSize: const Size.fromHeight(60),
                        shape: shape,
                      ),
                      onPressed: () => onRate(r),
                      child: FittedBox(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(onPhone ? r.label : '${i + 1}  ${r.label}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(wait(days[r] ?? 0), style: const TextStyle(fontSize: 13)),
                        ]),
                      ),
                    ),
                  ),
                ],
              ]),
      ),
    );
  }
}
