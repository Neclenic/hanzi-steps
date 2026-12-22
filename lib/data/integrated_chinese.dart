// The Integrated Chinese track: lessons that follow the university textbook (Volume 1, 4th edition)
// chapter by chapter. The vocabulary and the order of the grammar points are those of the book; the
// explanations, examples, dialogues, readings and exercises are written for this app.
//
// Each lesson is a file in lib/data/ic/. Like the book, it has two dialogues, each with its own words
// and grammar, then a reading and exercises. Text is written with spaces between words, like the
// school textbook (lib/data/textbook.dart); pinyin has one syllable per character, separated by
// spaces, without punctuation. The tests check that they line up, that the pinyin agrees with the
// dictionary, and that only words from this lesson and earlier ones are used.

import 'ic/lesson01.dart';
import 'ic/lesson02.dart';
import 'ic/lesson03.dart';
import 'ic/lesson04.dart';
import 'ic/lesson05.dart';
import 'ic/lesson06.dart';
import 'ic/lesson07.dart';
import 'ic/lesson08.dart';
import 'ic/lesson09.dart';
import 'ic/lesson10.dart';
import 'textbook.dart' show TbAsk, TbFill, TbLine, TbOrder;

/// One line of a dialogue, said by [speaker] (empty for a reading or an example).
class IcLine {
  final String speaker;
  final String zh; // words separated by spaces
  final String py; // one syllable per character, separated by spaces
  final String en;
  const IcLine(this.speaker, this.zh, this.py, this.en);

  /// The same line in the school textbook's format, to show it with pinyin above the characters.
  TbLine get asTbLine => TbLine(zh, py, en);
}

/// A vocabulary item: characters, pinyin with tone marks, part of speech, meaning.
class IcWord {
  final String hanzi;
  final String pinyin;
  final String partOfSpeech; // as in the book: n, v, adj, pr…
  final String english;

  /// The name of one of the people in the book: shown, but not put on the review list.
  final bool isPerson;
  const IcWord(this.hanzi, this.pinyin, this.partOfSpeech, this.english, {this.isPerson = false});
}

/// A grammar point, numbered as in the book.
class IcGrammar {
  final int number;
  final String title;
  final String pattern; // the shape of the sentence
  final String explain;
  final List<IcLine> examples;

  /// A common mistake and how to say it: (wrong, right).
  final (String, String)? mistake;
  const IcGrammar(this.number, this.title, this.pattern, this.explain, this.examples, {this.mistake});
}

/// Half a lesson: a dialogue with its words, its grammar and a few notes.
class IcPart {
  final String title;
  final String scene; // where it happens
  final List<IcLine> lines;
  final List<IcWord> vocab;
  final List<IcGrammar> grammar;
  final List<(String, String)> notes; // what it is about, and the note
  const IcPart({
    required this.title,
    required this.scene,
    required this.lines,
    required this.vocab,
    required this.grammar,
    this.notes = const [],
  });
}

/// Hear a sentence, pick what it means.
class IcListen {
  final String zh; // words separated by spaces
  final List<String> options; // the first one is right
  const IcListen(this.zh, this.options);
}

/// Translate into Chinese by typing characters or pinyin.
class IcTranslate {
  final String en;
  final List<(String, String)> answers; // every good answer with its pinyin; the first is shown
  const IcTranslate(this.en, this.answers);
}

class IcLesson {
  final String id; // unique and never changed: progress is saved by it
  final int number;
  final String title;
  final String titleZh;
  final String titlePy;
  final List<String> goals; // what you can do after it
  final List<IcPart> parts;
  final String readingTitle;
  final List<IcLine> reading;
  final List<IcListen> listens;
  final List<TbFill> fills;
  final List<TbOrder> orders;
  final List<IcTranslate> translations;
  final List<TbAsk> asks; // questions about the reading
  const IcLesson({
    required this.id,
    required this.number,
    required this.title,
    required this.titleZh,
    required this.titlePy,
    required this.goals,
    required this.parts,
    required this.readingTitle,
    required this.reading,
    required this.listens,
    required this.fills,
    required this.orders,
    required this.translations,
    required this.asks,
  });

  Iterable<IcWord> get vocab => parts.expand((p) => p.vocab);
}

class IcBook {
  final int number;
  final String title;
  final List<IcLesson> lessons;

  /// Lessons of the book that are not in the app yet, shown as coming.
  final List<String> coming;
  const IcBook(this.number, this.title, this.lessons, {this.coming = const []});
}

const integratedChineseBooks = <IcBook>[
  IcBook(1, 'Volume 1', [
    icLesson01, icLesson02, icLesson03, icLesson04, icLesson05, //
    icLesson06, icLesson07, icLesson08, icLesson09, icLesson10,
  ]),
  IcBook(2, 'Volume 2', [], coming: ['Lessons 11–20']),
];

/// Every lesson of the track, book by book.
List<IcLesson> get icLessons => [for (final b in integratedChineseBooks) ...b.lessons];

/// The people in the app's own dialogues, as they are written there.
const icPeople = <String, (String, String)>{
  '林月': ('Lín Yuè', 'Lin Yue, a student from Beijing'),
  '陈明': ('Chén Míng', 'Chen Ming, a student'),
  '安娜': ('Ānnà', 'Anna, a student from New York'),
  '陈老师': ('Chén lǎoshī', 'Teacher Chen'),
  '售货员': ('shòuhuòyuán', 'a shop assistant'),
  '林': ('Lín', 'a family name'),
  '陈': ('Chén', 'a family name'),
};
