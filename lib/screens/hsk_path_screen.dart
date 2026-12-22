import 'package:flutter/material.dart';

import '../data/course.dart';
import '../data/exam.dart';
import '../data/hsk_levels.dart';
import '../logic/exam.dart';
import '../logic/progress.dart';
import '../logic/settings.dart';
import '../widgets/anim.dart';
import '../widgets/page_padding.dart';
import 'exam_screen.dart';
import 'lesson_screen.dart';

/// The levels of the HSK track. Levels with lessons can be picked; the others are planned.
const hskTrackLevels = [1, 2, 3, 4, 5, 6];

/// The HSK track: a path of lessons grouped into units, for the chosen HSK level.
class HskPathScreen extends StatelessWidget {
  final Progress progress;
  const HskPathScreen({super.key, required this.progress});

  Future<void> _open(BuildContext context, Lesson lesson) => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => LessonScreen(lesson: lesson, progress: progress),
      ));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final settings = Settings.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([progress, settings]),
      builder: (context, _) {
        final level = settings.level;
        // The next lesson to do in this level gets a pulsing ring and a "START" bubble.
        final current = lessonsOf(level).where((l) => progress.isUnlocked(l) && !progress.isDone(l)).firstOrNull;
        final units = unitsOf(level);
        return Scaffold(
          appBar: AppBar(title: const Text('HSK 汉语水平考试')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: pagePadding(context, const EdgeInsets.fromLTRB(16, 8, 16, 32)),
                children: [
                  Center(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SegmentedButton<int>(
                        segments: [
                          for (final l in hskTrackLevels)
                            ButtonSegment(
                              value: l,
                              label: Text('HSK $l'),
                              enabled: levels.contains(l),
                              tooltip: levels.contains(l) ? null : 'Coming soon',
                            ),
                        ],
                        selected: {level},
                        onSelectionChanged: (v) => settings.level = v.first,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    level <= 3
                        ? 'Every word of level $level in the new HSK 3.0 syllabus.'
                        : 'HSK $level is part-way: ${hskWordsOf(level).length} of its '
                            '${hskSyllabus[level]!.length} HSK 3.0 words so far.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  KeyedSubtree(
                    key: ValueKey(level),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      FadeSlideIn(child: _CourseCard(progress: progress, level: level)),
                      if (examSets.containsKey(level))
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            icon: const Icon(Icons.timer_outlined),
                            label: Text(progress.bestExamFor(level) == null
                                ? 'Mini HSK $level exam'
                                : 'Mini exam · best ${progress.bestExamFor(level)} / ${examMaxFor(level)}'),
                            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => ExamIntroScreen(progress: progress, level: level))),
                          ),
                        ),
                      if (level > 1 && !lessonsOf(level - 1).every(progress.isDone))
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Tip: HSK $level builds on HSK ${level - 1}. You can start here any time, '
                            'but finishing HSK ${level - 1} first makes it easier.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                        ),
                      for (final unit in units) ...[
                        FadeSlideIn(child: _UnitHeader(unit: unit)),
                        for (final (i, lesson) in unit.lessons.indexed)
                          FadeSlideIn(
                            delay: Duration(milliseconds: 60 * i),
                            child: _LessonNode(
                              lesson: lesson,
                              color: Color(unit.colorValue),
                              offset: i.isEven ? -60 : 60,
                              done: progress.isDone(lesson),
                              unlocked: progress.isUnlocked(lesson),
                              current: lesson == current,
                              onTap: () => _open(context, lesson),
                            ),
                          ),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        level < levels.last
                            ? 'Next: HSK ${level + 1}. Pick it at the top of the path.'
                            : 'You have reached the end of HSK ${levels.last}. 太棒了!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Shows how far along an HSK level you are and how well the words are sticking.
class _CourseCard extends StatelessWidget {
  final Progress progress;
  final int level;
  const _CourseCard({required this.progress, required this.level});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hsk = hskWordsOf(level).map((w) => w.hanzi).toSet();
    final learned = progress.learnedWords.where((w) => hsk.contains(w.hanzi)).map((w) => w.hanzi).toSet().length;
    // Out of the whole official list, so a level that is still being written can't look finished.
    final total = hskSyllabus[level]?.length ?? hsk.length;
    final strong = progress.strongWords;
    final due = progress.dueWords.length;
    return Card(
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('HSK $level', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Spacer(),
            Text('$learned / $total words learned', style: TextStyle(color: scheme.onSurfaceVariant)),
          ]),
          const SizedBox(height: 8),
          AnimatedBar(value: total == 0 ? 0 : learned / total),
          const SizedBox(height: 8),
          Text(
            learned == 0
                ? 'Finish lessons to add words to your review list.'
                : '$strong ${strong == 1 ? 'word' : 'words'} well remembered · '
                    '${due == 0 ? 'nothing to review today' : '$due due for review today'}',
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
        ]),
      ),
    );
  }
}

class _UnitHeader extends StatelessWidget {
  final Unit unit;
  const _UnitHeader({required this.unit});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 12, bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Color(unit.colorValue), borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (unit.tag.isNotEmpty)
            Text(unit.tag.toUpperCase(),
                style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
          Text(unit.title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(unit.description, style: const TextStyle(color: Colors.white70)),
        ]),
      );
}

class _LessonNode extends StatelessWidget {
  final Lesson lesson;
  final Color color;
  final double offset;
  final bool done;
  final bool unlocked;
  final bool current;
  final VoidCallback onTap;
  const _LessonNode({
    required this.lesson,
    required this.color,
    required this.offset,
    required this.done,
    required this.unlocked,
    required this.onTap,
    this.current = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = unlocked ? color : scheme.surfaceContainerHighest;
    final icon = done ? Icons.check : (unlocked ? Icons.star : Icons.lock);
    Widget button = Tooltip(
      message: unlocked ? 'Start "${lesson.title}"' : 'Finish the lesson before this one to unlock',
      child: PressBounce(
        enabled: unlocked,
        child: Material(
          color: fill,
          shape: CircleBorder(side: done ? BorderSide(color: Colors.amber.shade600, width: 4) : BorderSide.none),
          elevation: unlocked ? 4 : 0,
          shadowColor: color,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: unlocked ? onTap : null,
            child: SizedBox(
              width: 76,
              height: 76,
              child: Icon(icon, size: 36, color: unlocked ? Colors.white : scheme.outline),
            ),
          ),
        ),
      ),
    );
    if (current) button = PulseRing(color: color, size: 76, child: button);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: current ? 0 : 10),
      child: Transform.translate(
        offset: Offset(offset, 0),
        child: Column(children: [
          if (current)
            Bob(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  border: Border.all(color: color, width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('START', style: TextStyle(color: color, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            ),
          button,
          SizedBox(height: current ? 0 : 6),
          Text(lesson.title, style: TextStyle(fontWeight: FontWeight.w600, color: unlocked ? null : scheme.outline)),
          Text(lesson.subtitle, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
        ]),
      ),
    );
  }
}
