// The Integrated Chinese track: the textbook series used at university.
//
// Each book has lessons; each lesson has its texts (dialogues or readings), its vocabulary and its
// grammar points. The content is added from the textbook later. To add a lesson, append an
// IcLesson to the book's `lessons` list:
//
//   IcLesson(
//     id: 'ic1-01',                       // unique and never changed: progress is saved by it
//     number: 1,
//     title: 'Greetings',
//     titleZh: '问好',
//     texts: [
//       IcText('Dialogue 1', [
//         IcLine('A', '你 好 ！', 'nǐ hǎo', 'Hello!'),
//       ]),
//     ],
//     vocab: [IcWord('你', 'nǐ', 'pr', 'you')],
//     grammar: [IcGrammar('The verb 姓', 'Used to say your family name.', ['我 姓 王 。'])],
//   ),
//
// Text is written with spaces between words, like the school textbook (lib/data/textbook.dart);
// pinyin has one syllable per character, separated by spaces, without punctuation. The tests
// check that they line up.

import 'textbook.dart' show TbLine;

/// One line of a text, said by [speaker] (empty for a reading).
class IcLine {
  final String speaker;
  final String zh; // words separated by spaces
  final String py; // one syllable per character, separated by spaces
  final String en;
  const IcLine(this.speaker, this.zh, this.py, this.en);

  /// The same line in the school textbook's format, to show it with pinyin above the characters.
  TbLine get asTbLine => TbLine(zh, py, en);
}

/// A dialogue or reading of a lesson.
class IcText {
  final String title;
  final List<IcLine> lines;
  const IcText(this.title, this.lines);
}

/// A vocabulary item: characters, pinyin with tone marks, part of speech, meaning.
class IcWord {
  final String hanzi;
  final String pinyin;
  final String partOfSpeech;
  final String english;
  const IcWord(this.hanzi, this.pinyin, this.partOfSpeech, this.english);
}

/// A grammar point with a short explanation and example sentences.
class IcGrammar {
  final String title;
  final String explain;
  final List<String> examples;
  const IcGrammar(this.title, this.explain, [this.examples = const []]);
}

class IcLesson {
  final String id;
  final int number;
  final String title;
  final String titleZh;
  final List<IcText> texts;
  final List<IcWord> vocab;
  final List<IcGrammar> grammar;
  const IcLesson({
    required this.id,
    required this.number,
    required this.title,
    required this.titleZh,
    this.texts = const [],
    this.vocab = const [],
    this.grammar = const [],
  });
}

class IcBook {
  final int number;
  final String title;
  final List<IcLesson> lessons;
  const IcBook(this.number, this.title, this.lessons);
}

/// The books of the track. Book 1 comes first; its lessons are added from the textbook.
const integratedChineseBooks = <IcBook>[
  IcBook(1, 'Book 1', []),
];

/// Every lesson of the track, book by book.
List<IcLesson> get icLessons => [for (final b in integratedChineseBooks) ...b.lessons];
