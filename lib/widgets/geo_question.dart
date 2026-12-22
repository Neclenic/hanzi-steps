import 'package:flutter/material.dart';

import '../logic/geography.dart';
import '../logic/settings.dart';
import '../logic/speech.dart';
import 'anim.dart';
import 'hanzi_answer.dart';
import 'hanzi_text.dart';
import 'quiz_parts.dart';

/// The question, the answer box, and after answering: right or wrong, the answer and a note.
class GeoQuestionPanel extends StatefulWidget {
  final GeoQuestion q;
  final int index;
  final int total;
  final ValueChanged<bool> onAnswered;
  final VoidCallback onNext;

  /// Shown under the feedback, e.g. a small map for question cards.
  final Widget? afterAnswer;

  /// The bar at the top; off when the screen around it already shows one.
  final bool showProgress;
  const GeoQuestionPanel({
    super.key,
    required this.q,
    required this.index,
    required this.total,
    required this.onAnswered,
    required this.onNext,
    this.afterAnswer,
    this.showProgress = true,
  });

  @override
  State<GeoQuestionPanel> createState() => _GeoQuestionPanelState();
}

class _GeoQuestionPanelState extends State<GeoQuestionPanel> {
  HanziAnswerResult? _result;

  void _answered(HanziAnswerResult r) {
    setState(() => _result = r);
    widget.onAnswered(r.right);
    Speech.instance.say(widget.q.answer.hanzi);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final q = widget.q;
    final r = _result;
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.showProgress) ...[
            LinearProgressIndicator(value: (widget.index + (r == null ? 0 : 1)) / widget.total),
            const SizedBox(height: 12),
          ],
          Text(q.prompt, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          if (q.sub != null) ...[
            const SizedBox(height: 4),
            Text(q.sub!, style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
          if (Settings.instance.geoPinyinHint && r == null) ...[
            const SizedBox(height: 4),
            Text(
              'Hint: ${q.answer.pinyin}',
              style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 16),
          if (r == null)
            HanziAnswerBox(key: ValueKey(q.item), answer: q.answer, onAnswered: _answered)
          else
            FadeSlideIn(
              from: const Offset(0, 0.3),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: (r.right ? quizGreen : quizRed).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(r.right ? Icons.check_circle : Icons.cancel, color: r.right ? quizGreen : quizRed),
                        const SizedBox(width: 8),
                        Text(
                          r.right ? 'Right!' : 'Not quite',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: r.right ? quizGreen : quizRed,
                          ),
                        ),
                      ],
                    ),
                    if (r.message != null) ...[const SizedBox(height: 4), Text(r.message!)],
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Flexible(
                          child: HanziText(
                            q.answer.hanzi,
                            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.volume_up),
                          tooltip: 'Listen',
                          onPressed: () => Speech.instance.say(q.answer.hanzi),
                        ),
                      ],
                    ),
                    Text(
                      q.answer.pinyin,
                      style: TextStyle(fontSize: 18, color: scheme.primary, fontWeight: FontWeight.w600),
                    ),
                    Text(q.answer.english),
                    const SizedBox(height: 8),
                    HanziText(q.explain),
                  ],
                ),
              ),
            ),
          if (r != null && widget.afterAnswer != null) ...[const SizedBox(height: 12), widget.afterAnswer!],
          if (r != null) ...[
            const SizedBox(height: 16),
            FilledButton(
              autofocus: true,
              style: FilledButton.styleFrom(
                backgroundColor: r.right ? quizGreen : quizRed,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: widget.onNext,
              child: Text(widget.index + 1 < widget.total ? 'CONTINUE' : 'FINISH'),
            ),
          ],
        ],
      ),
    );
  }
}
