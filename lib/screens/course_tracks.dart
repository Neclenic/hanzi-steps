import 'package:flutter/material.dart';

import '../data/course.dart';
import '../data/integrated_chinese.dart';
import '../data/textbook.dart';
import '../logic/progress.dart';
import '../logic/settings.dart';
import 'hsk_path_screen.dart';
import 'integrated_chinese_screen.dart';
import 'lesson_screen.dart';
import 'textbook_screen.dart';

/// The next thing to do in a course track.
class TrackStep {
  /// e.g. "HSK 1 · Meet the four tones" or "Lesson 3 · 小小的船".
  final String title;
  final String detail;
  final Widget Function() screen;
  const TrackStep(this.title, this.detail, this.screen);
}

/// A structured course followed lesson by lesson: the HSK path, a textbook series, …
/// One of them is the active track, which the Continue card on the Learn tab follows.
///
/// To add another textbook: make a class like [IntegratedChineseTrack] with its own data file,
/// and add it to [courseTracks]. Its id is saved, so never change an id once released.
abstract class CourseTrack {
  const CourseTrack();
  String get id;
  String get title;
  String get hanzi;

  /// A short label on the track's coloured badge, e.g. "HSK", "IC", "课本".
  String get badge;
  Color get color;
  String get about;

  /// False while the track has no lessons yet (it then shows as "coming soon").
  bool get hasLessons;
  int total(Progress p);
  int done(Progress p);

  /// The next lesson to do, or null when everything is done (or nothing is there yet).
  TrackStep? next(Progress p);

  /// The track's own page: its full list or path of lessons.
  Widget page(Progress p);
}

/// Track 1: the HSK path (lib/data/course.dart).
class HskTrack extends CourseTrack {
  const HskTrack();
  @override
  String get id => 'hsk';
  @override
  String get title => 'HSK';
  @override
  String get hanzi => '汉语水平考试';
  @override
  String get badge => 'HSK';
  @override
  Color get color => const Color(0xFFE4572E);
  @override
  String get about => 'The HSK exam levels, unit by unit. HSK ${levels.first}–${levels.last} now; 5–6 coming.';
  @override
  bool get hasLessons => true;

  List<Lesson> get _all => [for (final l in levels) ...lessonsOf(l)];
  @override
  int total(Progress p) => _all.length;
  @override
  int done(Progress p) => _all.where(p.isDone).length;

  @override
  TrackStep? next(Progress p) {
    // The chosen level first, then the levels after it, then any level.
    final chosen = Settings.instance.level;
    final order = [...levels.where((l) => l >= chosen), ...levels.where((l) => l < chosen)];
    for (final level in order) {
      final lesson = lessonsOf(level).where((l) => p.isUnlocked(l) && !p.isDone(l)).firstOrNull;
      if (lesson != null) {
        return TrackStep('HSK $level · ${lesson.title}', lesson.subtitle,
            () => LessonScreen(lesson: lesson, progress: p));
      }
    }
    return null;
  }

  @override
  Widget page(Progress p) => HskPathScreen(progress: p);
}

/// Track 2: Integrated Chinese, the university textbook (lib/data/integrated_chinese.dart).
class IntegratedChineseTrack extends CourseTrack {
  const IntegratedChineseTrack();
  @override
  String get id => 'ic';
  @override
  String get title => 'Integrated Chinese';
  @override
  String get hanzi => '中文听说读写';
  @override
  String get badge => 'IC';
  @override
  Color get color => const Color(0xFF1565C0);
  @override
  String get about => 'The university textbook: dialogues, vocabulary and grammar, lesson by lesson.';
  @override
  bool get hasLessons => icLessons.isNotEmpty;
  @override
  int total(Progress p) => icLessons.length;
  @override
  int done(Progress p) => icLessons.where((l) => p.trackDone(id).contains(l.id)).length;

  @override
  TrackStep? next(Progress p) {
    final done = p.trackDone(id);
    final lesson = icLessons.where((l) => !done.contains(l.id)).firstOrNull;
    if (lesson == null) return null;
    return TrackStep('Lesson ${lesson.number} · ${lesson.title}', lesson.titleZh,
        () => IcLessonScreen(progress: p, lesson: lesson));
  }

  @override
  Widget page(Progress p) => IntegratedChineseScreen(progress: p);
}

/// Track 3: the school-style textbook (lib/data/textbook.dart), laid out like a textbook from China.
class SchoolTextbookTrack extends CourseTrack {
  const SchoolTextbookTrack();
  @override
  String get id => 'school';
  @override
  String get title => 'School textbook';
  @override
  String get hanzi => '课本';
  @override
  String get badge => '课本';
  @override
  Color get color => const Color(0xFFD7263D);
  @override
  String get about => 'Rhymes, characters and short texts, laid out like a textbook from a Chinese school.';
  @override
  bool get hasLessons => tbLessons.isNotEmpty;
  @override
  int total(Progress p) => tbLessons.length;
  @override
  int done(Progress p) => tbLessons.where((l) => p.textbookDone.contains(l.id)).length;

  @override
  TrackStep? next(Progress p) {
    final lesson = tbLessons.where((l) => !p.textbookDone.contains(l.id)).firstOrNull;
    if (lesson == null) return null;
    return TrackStep('Lesson ${lesson.number} · ${lesson.title}', lesson.titleEn,
        () => TbLessonScreen(progress: p, lesson: lesson));
  }

  @override
  Widget page(Progress p) => TextbookScreen(progress: p);
}

/// Every course track, in the order shown under My courses.
const courseTracks = <CourseTrack>[HskTrack(), IntegratedChineseTrack(), SchoolTextbookTrack()];

/// The track the Continue card follows: the one chosen in Settings, if it has lessons.
CourseTrack activeTrack() {
  final id = Settings.instance.activeTrack;
  return courseTracks.where((t) => t.id == id && t.hasLessons).firstOrNull ?? courseTracks.first;
}
