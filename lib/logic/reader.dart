import 'dart:math';

import '../data/course.dart';
import '../data/hsk_levels.dart';
import 'dictionary.dart';
import 'progress.dart';
import 'srs.dart';

// The reader for texts the learner pastes in: splitting them into words, how well each word is
// known, and how hard the text is.

enum PieceKind { word, name, other }

/// One piece of a text: a Chinese word, someone's name, or whatever stands between words.
class TextPiece {
  final String text;
  final PieceKind kind;
  const TextPiece(this.text, this.kind);

  bool get isWord => kind == PieceKind.word;
  bool get isChinese => kind != PieceKind.other;
}

/// A paragraph, or part of a very long one.
class TextParagraph {
  final List<TextPiece> pieces;
  final bool continues; // the same paragraph goes on in the next part
  const TextParagraph(this.pieces, {this.continues = false});

  String get text => pieces.map((p) => p.text).join();

  /// The sentence that the piece at [index] is part of.
  String sentenceAt(int index) {
    bool ends(TextPiece p) => !p.isChinese && _sentenceEnd.hasMatch(p.text);
    var start = index, end = index;
    while (start > 0 && !ends(pieces[start - 1])) {
      start--;
    }
    while (end < pieces.length - 1 && !ends(pieces[end])) {
      end++;
    }
    return pieces.sublist(start, end + 1).map((p) => p.text).join().trim();
  }

  static final _sentenceEnd = RegExp(r'[。？！?!…]');
}

/// A text split into words.
class ReaderText {
  final List<TextParagraph> paragraphs;
  const ReaderText(this.paragraphs);

  /// Longer paragraphs are cut after a sentence, so only what is on the screen has to be drawn.
  static const _longParagraph = 240;

  factory ReaderText.parse(String content) {
    final out = <TextParagraph>[];
    for (final line in content.split(RegExp(r'\r?\n'))) {
      if (line.trim().isEmpty) continue;
      var part = <TextPiece>[], length = 0;
      for (final p in _pieces(line.trim())) {
        part.add(p);
        length += p.text.length;
        if (length >= _longParagraph && !p.isChinese && TextParagraph._sentenceEnd.hasMatch(p.text)) {
          out.add(TextParagraph(part, continues: true));
          part = [];
          length = 0;
        }
      }
      if (part.isNotEmpty) {
        out.add(TextParagraph(part));
      } else if (out.isNotEmpty) {
        out.add(TextParagraph(out.removeLast().pieces)); // it ended exactly at a cut
      }
    }
    return ReaderText(out);
  }

  static List<TextPiece> _pieces(String line) {
    final out = <TextPiece>[];
    var i = 0;
    while (i < line.length) {
      final chinese = isChinese(line[i]);
      var j = i + 1;
      while (j < line.length && isChinese(line[j]) == chinese) {
        j++;
      }
      final run = line.substring(i, j);
      if (chinese) {
        out.addAll(_withNames(splitForLearners(run)));
      } else {
        out.add(TextPiece(run, PieceKind.other));
      }
      i = j;
    }
    return out;
  }

  static const _surnames = '王李张刘陈杨黄赵吴周徐孙马朱胡郭何高林罗郑梁谢宋唐许韩冯邓曹彭曾萧田董袁潘于蒋蔡余杜叶程苏魏吕丁任沈'
      '姚卢姜崔钟谭陆汪范金石廖贾夏韦付方白邹孟熊秦邱江尹薛闫段雷侯龙史陶黎贺顾毛郝龚邵万钱严';
  static const _counting = '一二三四五六七八九十两几这那每半第';

  /// Puts names back together: the dictionary splits 王丽 into 王 and 丽, and 小明 into 小 and 明. A
  /// surname, 小 or 老 followed by a character that is no word of its own is taken as a name.
  static Iterable<TextPiece> _withNames(List<String> words) sync* {
    bool given(int i) => i < words.length && words[i].length == 1 && !_listed(words[i]);
    for (var i = 0; i < words.length; i++) {
      final w = words[i], after = i > 0 && _counting.contains(words[i - 1][words[i - 1].length - 1]);
      final surname = w.length == 1 && _surnames.contains(w) && !after;
      if ((surname || w == '小' || w == '老') && given(i + 1)) {
        final more = surname && given(i + 2);
        yield TextPiece(w + words[i + 1] + (more ? words[i + 2] : ''), PieceKind.name);
        i += more ? 2 : 1;
      } else if (surname && i + 2 < words.length && words[i + 1] == '小' && given(i + 2)) {
        yield TextPiece('$w小${words[i + 2]}', PieceKind.name);
        i += 2;
      } else {
        // 王 in 王老师.
        yield TextPiece(w, surname && !_listed(w) ? PieceKind.name : PieceKind.word);
      }
    }
  }

  Iterable<String> get words => paragraphs.expand((p) => p.pieces).where((p) => p.isWord).map((p) => p.text);
}

/// Little words that often stand before or after another word and that the dictionary counts as part
/// of it: 不是, 一个, 有人, 班上.
const _before = {'不', '没', '很', '有', '这', '那', '每', '两', '一', '几', '第', '太', '都', '也', '就', '还', '只'};
const _after = {'上', '里', '中', '下', '们', '时', '后', '前', '人', '着', '过', '了'};

bool _easy(String w) => (hskLevelOf(w) ?? 9) <= 3 || wordFor(w) != null;

/// Splits Chinese into the words a learner knows: the dictionary has 不是 and 班上 as entries of
/// their own, but someone who knows 不 and 是 knows 不是. A word on an HSK list is never taken apart
/// (不用, 有些, 路上 mean more than their parts).
List<String> splitForLearners(String run) => [
      for (final w in Dictionary.instance.split(run))
        ...(_apart(w) ?? [w]),
    ];

/// 不是 → 不, 是; 太好了 → 太, 好, 了. Null if the word should stay whole.
List<String>? _apart(String w) {
  if (w.length < 2 || w.length > 3 || _listed(w)) return null;
  if (_before.contains(w[0])) {
    final rest = w.substring(1), parts = _easy(rest) ? [rest] : _apart(rest);
    if (parts != null) return [w[0], ...parts];
  }
  final last = w.length - 1;
  if (_after.contains(w[last])) {
    final rest = w.substring(0, last), parts = _easy(rest) ? [rest] : _apart(rest);
    if (parts != null) return [...parts, w[last]];
  }
  return null;
}

bool _listed(String word) {
  final w = Dictionary.instance.simplified(word);
  return hskLevelOf(w) != null || wordFor(w) != null;
}

final _number = RegExp(r'^[〇零一二三四五六七八九十百千万亿两半几第年月日号点分]+$');

/// The parts of a word that says no more than its parts: 回家, 吃饭, 生日快乐, 听不懂, 十二月, 看看.
/// Null if it isn't one, or if it is on an HSK list itself.
///
/// The HSK lists leave such words out on purpose, so a pair of easy characters that is on none of
/// them (11,000 words) is nearly always this kind. A name isn't (上海 is not "on the sea"), unless
/// it is made of whole words: 北京大学.
List<String>? transparentParts(String word) {
  if (word.length < 2 || _listed(word)) return null;
  if (_number.hasMatch(word)) return word.split('');
  final entries = Dictionary.instance.lookup(word);
  final isName = entries.isNotEmpty && entries.every((e) => e.isName);
  if (word.length == 2) {
    if (isName) return null;
    if (word[0] == word[1]) return _listed(word[0]) ? [word[0]] : null;
    return _easy(word[0]) && _easy(word[1]) ? word.split('') : null;
  }
  // The best way to split it when the word itself is not allowed: try each place for the first cut.
  List<String>? best;
  for (var i = 1; i < word.length; i++) {
    final parts = [...Dictionary.instance.split(word.substring(0, i)), ...Dictionary.instance.split(word.substring(i))];
    if (parts.every(_listed) && (best == null || parts.length < best.length)) best = parts;
  }
  // 第二次: neither 第二 nor 二次 is on a list, but each character is.
  if (best == null && word.length == 3 && word.split('').every(_easy)) best = word.split('');
  if (best == null) return null;
  final clear = isName
      ? best.every((p) => p.length > 1) // 北京大学, but not 特朗普
      : best.any((p) => p.length > 1) || (word.length == 3 && best.every(_easy)); // 听不懂, 第二次
  return clear ? best : null;
}

/// The HSK level needed for a word: 1 to 6, [hskAdvanced], or [beyondHsk] if it is on no list. Null
/// for names, which don't make a text harder.
int? levelNeeded(String word) {
  final w = Dictionary.instance.simplified(word);
  if (hskLevelOf(w) case final l?) return l;
  if (transparentParts(w) case final parts?) return parts.map((p) => levelNeeded(p) ?? 1).reduce(max);
  if (wordFor(w) != null) return levelOfWord(w);
  final entries = Dictionary.instance.lookup(w);
  return entries.isNotEmpty && entries.every((e) => e.isName) ? null : beyondHsk;
}

/// The level of a word that is on none of the HSK lists.
const beyondHsk = 8;

enum WordStatus {
  /// Finished lessons, words remembered for a week or more, and words marked as known.
  known,

  /// On the review list, and due today or not remembered for long yet.
  learning,

  /// Not learned yet, at the learner's level or below: worth learning now.
  fresh,

  /// Not learned yet, and above the learner's level or on no HSK list.
  above,
}

/// How well the learner knows each word right now.
class WordKnowledge {
  final int level;
  final Set<String> _marked, _taught;
  final Map<String, CardState> _cards;
  final int _today;
  final _seen = <String, WordStatus>{};

  WordKnowledge(Progress p, {required this.level, DateTime? now})
      : _marked = p.markedKnown,
        _taught = p.taughtWords,
        _cards = p.wordCards,
        _today = dayNumber(now ?? DateTime.now());

  WordStatus of(String word) => _seen[word] ??= _work(Dictionary.instance.simplified(word));

  WordStatus _work(String w) {
    if (_marked.contains(w)) return WordStatus.known;
    if (_cards[w] case final c?) {
      if (c.due <= _today) return WordStatus.learning;
      if ((c.stability ?? 0) >= strongStability) return WordStatus.known;
      // A word from a finished lesson is known unless it has been forgotten since.
      return _taught.contains(w) && c.lapses == 0 ? WordStatus.known : WordStatus.learning;
    }
    if (_taught.contains(w)) return WordStatus.known;
    // Someone who knows 生日 and 快乐 knows 生日快乐: as well as the part they know least.
    if (transparentParts(w) case final parts?) {
      return WordStatus.values[parts.map((p) => of(p).index).reduce(max)];
    }
    // 玩儿 and 玩 are the same word.
    final other = w.length > 1 && w.endsWith('儿') ? w.substring(0, w.length - 1) : '$w儿';
    if (_marked.contains(other) || _taught.contains(other) || _cards.containsKey(other)) return of(other);
    return (levelNeeded(w) ?? beyondHsk) <= level ? WordStatus.fresh : WordStatus.above;
  }
}

/// A word the learner doesn't know yet, with where it stands in the text.
class NewWord {
  final String hanzi; // simplified
  final String sentence; // the first one it is in
  final WordStatus status;
  int count = 0;
  NewWord(this.hanzi, this.sentence, this.status);
}

/// How hard a text is, and how much of it the learner knows.
class TextGrade {
  final int words; // every word, counting repeats
  final Map<WordStatus, int> byStatus;

  /// The lowest HSK level that covers nearly all of its words (see [cover]).
  final int level;

  /// The words that aren't known yet, each once: those at the learner's level first, then the most
  /// frequent.
  final List<NewWord> newWords;
  const TextGrade(this.words, this.byStatus, this.level, this.newWords);

  double share(WordStatus s) => words == 0 ? 0 : (byStatus[s] ?? 0) / words;

  /// What the share of known words means for reading. Someone who is learning a word can mostly
  /// follow it, so those count too.
  String get advice => switch (share(WordStatus.known) + share(WordStatus.learning)) {
        >= 0.95 => 'Comfortable: you can read this without stopping much.',
        >= 0.85 => 'Just right for learning: mostly familiar, with some new words.',
        >= 0.7 => 'A challenge: expect to look up a word in most sentences.',
        _ => 'Hard for now: add some of its words first, or save it for later.',
      };

  /// The share of words that a level has to cover. With this, the app's own stories and articles
  /// come out at about the level they were written for.
  static const cover = 0.92;

  static TextGrade of(ReaderText text, WordKnowledge knowledge) {
    final byStatus = <WordStatus, int>{}, byLevel = <int, int>{}, fresh = <String, NewWord>{};
    var words = 0, graded = 0;
    for (final p in text.paragraphs) {
      for (final (i, piece) in p.pieces.indexed) {
        if (!piece.isWord) continue;
        words++;
        final status = knowledge.of(piece.text);
        byStatus[status] = (byStatus[status] ?? 0) + 1;
        if (levelNeeded(piece.text) case final l?) {
          graded++;
          byLevel[l] = (byLevel[l] ?? 0) + 1;
        }
        if (status == WordStatus.fresh || status == WordStatus.above) {
          final hanzi = Dictionary.instance.simplified(piece.text);
          (fresh[hanzi] ??= NewWord(hanzi, p.sentenceAt(i), status)).count++;
        }
      }
    }
    var level = 1, covered = byLevel[1] ?? 0;
    while (level < hskAdvanced && covered < graded * cover) {
      covered += byLevel[++level] ?? 0;
    }
    final order = fresh.values.toList().indexed.toList()
      ..sort((a, b) {
        final s = a.$2.status.index.compareTo(b.$2.status.index);
        if (s != 0) return s;
        final n = b.$2.count.compareTo(a.$2.count);
        return n != 0 ? n : a.$1.compareTo(b.$1);
      });
    return TextGrade(words, byStatus, level, [for (final (_, w) in order) w]);
  }
}
