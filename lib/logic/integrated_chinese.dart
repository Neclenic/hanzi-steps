import 'dart:math';

import '../data/course.dart';
import '../data/integrated_chinese.dart';
import 'dictionary.dart';
import 'pinyin_input.dart';
import 'textbook.dart';

/// The words of Integrated Chinese, each from the first lesson that teaches it.
final Map<String, IcWord> _words = () {
  final out = <String, IcWord>{};
  for (final l in icLessons) {
    for (final w in l.vocab) {
      out.putIfAbsent(w.hanzi, () => w);
    }
  }
  return out;
}();

extension IcWordCard on IcWord {
  Word get asWord => Word(hanzi, pinyin, english);
}

/// A word of Integrated Chinese, or the name of someone in its dialogues.
Word? icWordFor(String token) {
  if (_words[token] case final w?) return w.asWord;
  if (icPeople[token] case (final pinyin, final who)?) return Word(token, pinyin, who);
  return null;
}

/// A word with the reading it has in [line]: 得 is děi in 我得走, and de in 说得好. Numbers, dates
/// and other words the lessons use without teaching them come from the dictionary.
Word? icWordIn(IcLine line, String token) {
  final said = rubyWords(line.asTbLine).where((w) => w.$1 == token).firstOrNull?.$2.join();
  if (said == null || said.isEmpty) return null;
  final meant = [
    ?tbWord(token),
    for (final l in icLessons)
      for (final w in l.vocab)
        if (w.hanzi == token) w.asWord,
    for (final e in Dictionary.instance.lookup(token)) Word(token, e.pinyin, e.shortMeaning),
  ].where((w) => sameReading(token, w.pinyin, said)).firstOrNull;
  return meant ?? tbWord(token);
}

/// The lesson of Integrated Chinese that teaches a word first, or null.
IcLesson? icLessonOf(String hanzi) => icLessons.where((l) => l.vocab.any((w) => w.hanzi == hanzi)).firstOrNull;

/// The words of a lesson that go on the review list, each with the first sentence that uses it.
List<(Word, String?)> icReviewWords(IcLesson lesson) {
  final lines = [for (final p in lesson.parts) ...p.lines, ...lesson.reading];
  return [
    for (final w in lesson.vocab)
      if (!w.isPerson)
        (w.asWord, lines.where((l) => l.zh.split(' ').contains(w.hanzi)).map((l) => tbText(l.zh)).firstOrNull),
  ];
}

// ---------------- Exercises ----------------

/// The kinds of exercises of a lesson. The names are saved with the best scores: don't change them.
enum IcExercise {
  listen('听一听', 'Listening', 'Hear a sentence, pick what it means'),
  fill('填一填', 'Fill the gap', 'Pick the word that is missing'),
  order('排一排', 'Word order', 'Put the words in order'),
  translate('写一写', 'Translate', 'Type it in characters or pinyin'),
  read('读一读', 'Reading questions', 'Read the text again if you need to');

  final String zh;
  final String title;
  final String about;
  const IcExercise(this.zh, this.title, this.about);

  String key(IcLesson l) => '${l.id}/$name';

  int count(IcLesson l) => switch (this) {
        listen => l.listens.length,
        fill => l.fills.length,
        order => l.orders.length,
        translate => l.translations.length,
        read => l.asks.length,
      };
}

/// The key of the word practice of a dialogue ([part] counts from 0).
String icWordsKey(IcLesson l, int part) => '${l.id}/words${part + 1}';

List<TbQuestion> buildIcExercise(IcLesson l, IcExercise kind, {Random? random}) {
  final r = random ?? Random();
  final out = switch (kind) {
    IcExercise.listen => [for (final x in l.listens) _listenQuestion(x, r)],
    IcExercise.fill => [for (final f in l.fills) tbFillQuestion(f, r)],
    IcExercise.order => [for (final o in l.orders) buildWordOrder(o.zh, o.en, r)],
    IcExercise.translate => [for (final t in l.translations) TbTyped(t)],
    IcExercise.read => [for (final a in l.asks) tbAskQuestion(a, r)],
  };
  // The questions about the reading follow the text; the others come in any order.
  return kind == IcExercise.read ? out : (out..shuffle(r));
}

TbChoice _listenQuestion(IcListen x, Random r) {
  final options = [...x.options]..shuffle(r);
  return TbChoice(
    heading: '听一听 · What does it mean?',
    prompt: tbText(x.zh),
    options: options,
    correct: options.indexOf(x.options.first),
    speak: tbText(x.zh),
    listen: true,
  );
}

/// One question for each word of a dialogue: what it means, how it is written, or which one you hear.
List<TbChoice> buildIcWords(IcLesson lesson, IcPart part, {Random? random}) {
  final r = random ?? Random();
  final words = [for (final w in part.vocab) if (!w.isPerson) w];
  final start = r.nextInt(3);
  return [
    for (final (i, w) in words.indexed) _wordQuestion(w, words, (start + i) % 3, r),
  ]..shuffle(r);
}

TbChoice _wordQuestion(IcWord w, List<IcWord> pool, int kind, Random r) {
  // Words that sound the same (他, 她) can't be told apart by ear.
  final others = [
    for (final o in pool)
      if (o.hanzi != w.hanzi && o.english != w.english && pinyinLetters(o.pinyin) != pinyinLetters(w.pinyin)) o,
  ]..shuffle(r);
  final picked = [w, ...others.take(3)]..shuffle(r);
  final meaning = kind == 0;
  return TbChoice(
    heading: switch (kind) {
      0 => '什么意思？ · What does it mean?',
      1 => '哪个词？ · Which word is it?',
      _ => '听一听 · Which word do you hear?',
    },
    prompt: kind == 1 ? w.english : w.hanzi,
    options: [for (final o in picked) meaning ? o.english : o.hanzi],
    correct: picked.indexOf(w),
    explain: '${w.hanzi} ${w.pinyin}: ${w.english}',
    speak: w.hanzi,
    listen: kind == 2,
    tag: w.hanzi,
  );
}

// ---------------- Checking a translation ----------------

/// How a typed translation went. [note] says what is right or wrong about the tones.
typedef IcTypedCheck = ({bool ok, String? note});

final _hanzi = RegExp(r'[\u3400-\u9fff]');
final _notHanzi = RegExp(r'[^\u3400-\u9fff]');

/// Checks a translation typed in characters (simplified; [simplify] turns traditional ones into
/// them) or in pinyin. Punctuation and spaces don't matter. Tones may be left out of pinyin, but
/// if they are typed they have to be right.
IcTypedCheck checkIcTranslation(String typed, IcTranslate task, {String Function(String)? simplify}) {
  if (_hanzi.hasMatch(typed)) {
    final clean = typed.replaceAll(_notHanzi, '');
    final forms = {clean, if (simplify != null) simplify(clean)};
    return (ok: task.answers.any((a) => forms.contains(a.$1)), note: null);
  }
  final letters = pinyinLetters(typed);
  final same = [for (final a in task.answers) if (pinyinLetters(a.$2) == letters) a];
  if (letters.isEmpty || same.isEmpty) return (ok: false, note: null);
  final typedAnyTone = typedTones(typed).any((t) => t > 0);
  if (!typedAnyTone) return (ok: true, note: 'With tones: ${same.first.$2}');
  for (final (hanzi, pinyin) in same) {
    if (checkTyped(typed, Word(hanzi, pinyin, '')).ok) return (ok: true, note: null);
  }
  return (ok: false, note: 'The letters are right, but not every tone: ${same.first.$2}');
}
