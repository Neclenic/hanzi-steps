// All the learning content for the app lives here.
// To add more words or lessons, add entries to the lists below.

import 'hsk1.dart';
import 'hsk2.dart';
import 'hsk3.dart';
import 'hsk4.dart';
import 'hsk4b.dart';
import 'hsk_levels.dart';

class Word {
  final String hanzi; // Chinese characters, e.g. 你好
  final String pinyin; // Pronunciation with tone marks, e.g. nǐ hǎo
  final String meaning; // English meaning
  final String? note; // Optional extra tip shown when the word is taught

  const Word(this.hanzi, this.pinyin, this.meaning, {this.note});
}

/// One tone of Mandarin, with a simple description and its pitch shape.
class ToneInfo {
  final int number;
  final String name;
  final String mark; // the accent mark, e.g. ¯
  final String howTo;
  final List<double> contour; // pitch from 1 (low) to 5 (high), left to right
  const ToneInfo(this.number, this.name, this.mark, this.howTo, this.contour);
}

const tones = <ToneInfo>[
  ToneInfo(1, 'First tone', 'ā', 'High and flat, like holding a note when singing.', [5, 5]),
  ToneInfo(2, 'Second tone', 'á', 'Rises up, like asking "Huh?"', [3, 5]),
  ToneInfo(3, 'Third tone', 'ǎ', 'Dips low then comes back up a little.', [2, 1, 4]),
  ToneInfo(4, 'Fourth tone', 'à', 'Falls sharply, like a firm "No!"', [5, 1]),
];

/// A syllable used in the tone drills: shown with its tone mark, and the answer is its tone.
class ToneSyllable {
  final String marked; // e.g. mǎ
  final int tone; // 1–4
  final String? hanzi;
  final String? meaning;
  const ToneSyllable(this.marked, this.tone, {this.hanzi, this.meaning});
}

/// A sentence the learner builds from word tiles.
class Sentence {
  final List<String> tiles; // the sentence split into words, in order
  final String pinyin; // the whole sentence as spoken
  final String meaning; // English translation
  const Sentence(this.tiles, this.pinyin, this.meaning);

  String get hanzi => tiles.join();
}

enum LessonKind { tones, vocab, practice }

class Lesson {
  final String id;
  final String title;
  final String subtitle;
  final LessonKind kind;
  final List<Word> words;
  final List<ToneSyllable> syllables;
  final List<Sentence> sentences;
  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.kind,
    this.words = const [],
    this.syllables = const [],
    this.sentences = const [],
  });
}

class Unit {
  final String title;
  final String description;
  final int colorValue;
  final List<Lesson> lessons;
  final String tag; // small label above the title, e.g. "HSK 1 · Unit 3"
  final int level; // which course this unit belongs to: HSK 1, 2 or 3
  const Unit(this.title, this.description, this.colorValue, this.lessons, {this.tag = '', this.level = 1});
}

// Short names to keep the course list below readable.
typedef W = Word;
typedef S = Sentence;

/// The course, one path per HSK level (hsk1.dart to hsk4b.dart). Levels follow the 2025 HSK 3.0
/// syllabus: by the end of level 1, 2 and 3 every word on the official list of that level has been
/// taught (hsk_levels.dart; a test checks). HSK 4 covers part of its list so far.
/// Every example sentence is original and only uses words taught before it.
const course = <Unit>[
  ...hsk1Units,
  ...hsk2Units,
  ...hsk3Units,
  ...hsk4Units,
  ...hsk4Part2Units,
];

/// The courses, one per HSK level.
const levels = [1, 2, 3, 4];

/// The words the course teaches from the official list of one HSK level, wherever they are taught.
/// Words that are on no list, like 北京, and words of other levels are left out.
List<Word> hskWordsOf(int level) => [
      for (final u in course)
        for (final l in u.lessons)
          for (final w in l.words)
            if (hskLevelOf(w.hanzi) == level) w,
    ];

/// The HSK 1 words only, for counting.
List<Word> get hskWords => hskWordsOf(1);

/// The units of one HSK level, in order.
List<Unit> unitsOf(int level) => [for (final u in course) if (u.level == level) u];

/// The lessons of one HSK level, in order.
List<Lesson> lessonsOf(int level) => [for (final u in unitsOf(level)) ...u.lessons];

final Map<String, int> _levelByHanzi = {
  for (final u in course)
    for (final l in u.lessons)
      for (final w in l.words) w.hanzi: u.level,
};

/// Which HSK course teaches this word (1 to 4), or null if no course does. This can differ from its
/// official level (hskLevelOf): a few words are taught early because a lesson needs them.
int? levelOfWord(String hanzi) => _levelByHanzi[hanzi];

/// Every lesson in order, used for unlocking the next lesson.
List<Lesson> get allLessons => [for (final u in course) ...u.lessons];

/// Every vocabulary word in the course, used to pick wrong answer options.
List<Word> get allWords => [for (final l in allLessons) ...l.words];

/// Finds a word by its characters (used to show pinyin on sentence tiles).
Word? wordFor(String hanzi) {
  for (final w in allWords) {
    if (w.hanzi == hanzi) return w;
  }
  return null;
}
