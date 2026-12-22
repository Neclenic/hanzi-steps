import 'package:flutter/material.dart';

import '../logic/exercises.dart';
import '../logic/settings.dart';
import '../logic/speech.dart' show shownText;
import 'anim.dart';
import 'quiz_parts.dart';
import 'speak_button.dart';
import 'tone_shape.dart';

/// A multiple-choice question from exercises.dart: the prompt and its answers.
class ChoiceView extends StatelessWidget {
  final ChoiceStep step;
  final int? selected;
  final bool checked;
  final ValueChanged<int> onSelect;
  const ChoiceView({super.key, required this.step, required this.selected, required this.checked, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(step.instruction, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      if (step.listening) ...[
        const SizedBox(height: 24),
        Center(child: SpeakButton(step.speak!, size: 96, filled: true)),
        if (checked && step.speak != null)
          Center(child: Text(shownText(step.speak!), style: const TextStyle(fontSize: 40))),
      ],
      if (step.prompt != null) ...[
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(step.prompt!, style: const TextStyle(fontSize: 72)),
          if (step.speak != null) ...[const SizedBox(width: 8), SpeakButton(step.speak!)],
        ]),
        if (step.promptSub != null && (!step.promptSubIsPinyin || Settings.instance.showPinyin))
          Center(child: Text(step.promptSub!, style: TextStyle(fontSize: 20, color: scheme.onSurfaceVariant))),
      ],
      const SizedBox(height: 28),
      LayoutBuilder(builder: (context, c) {
        final twoCols = c.maxWidth > 480;
        final w = twoCols ? (c.maxWidth - 12) / 2 : c.maxWidth;
        return Wrap(spacing: 12, runSpacing: 12, children: [
          for (final (i, o) in step.options.indexed)
            SizedBox(width: w, child: _optionTile(context, i, o)),
        ]);
      }),
    ]);
  }

  Widget _optionTile(BuildContext context, int i, ChoiceOption o) {
    final scheme = Theme.of(context).colorScheme;
    Color border = scheme.outlineVariant;
    Color? bg;
    if (checked && i == step.correct) {
      border = quizGreen;
      bg = quizGreen.withValues(alpha: 0.12);
    } else if (checked && i == selected) {
      border = quizRed;
      bg = quizRed.withValues(alpha: 0.12);
    } else if (i == selected) {
      border = scheme.primary;
      bg = scheme.primaryContainer.withValues(alpha: 0.5);
    }
    final wrongPick = checked && i == selected && i != step.correct;
    final rightAnswer = checked && i == step.correct;
    return Shake(
      trigger: wrongPick ? 'wrong' : null,
      child: AnimatedScale(
        scale: rightAnswer ? 1.04 : (i == selected && !checked ? 0.98 : 1),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: _optionMaterial(context, i, o, bg, border),
      ),
    );
  }

  Widget _optionMaterial(BuildContext context, int i, ChoiceOption o, Color? bg, Color border) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: bg ?? scheme.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: border, width: 2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: checked ? null : () => onSelect(i),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(border: Border.all(color: scheme.outlineVariant), borderRadius: BorderRadius.circular(8)),
              child: Text('${i + 1}', style: TextStyle(color: scheme.onSurfaceVariant)),
            ),
            const SizedBox(width: 14),
            if (o.tone != null) ...[
              ToneShape(tone: o.tone!, size: 28, color: scheme.primary),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(o.label, style: TextStyle(fontSize: o.big ? 30 : 18, fontWeight: FontWeight.w500)),
                if (o.sub != null && (!o.subIsPinyin || Settings.instance.showPinyin)) Text(o.sub!, style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
