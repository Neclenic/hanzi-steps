import 'dart:math';

import '../data/geography/modules.dart';
import '../data/pinyin_chart.dart';
import 'progress.dart';
import 'settings.dart';

/// Something to answer in Chinese: a place, or a term from a question card.
class GeoAnswer {
  final String hanzi;
  final String pinyin;
  final String english;

  /// Every Chinese answer that counts as right.
  final List<String> accepted;
  const GeoAnswer(this.hanzi, this.pinyin, this.english, this.accepted);

  factory GeoAnswer.place(GeoPlace p, [List<String> extra = const []]) =>
      GeoAnswer(p.hanzi, p.pinyin, p.english, [...p.answers, ...extra]);

  factory GeoAnswer.card(GeoCard c) {
    final p = c.place;
    if (p != null) return GeoAnswer.place(geoPlaceById[p]!, c.alsoRight);
    return GeoAnswer(c.hanzi!, c.pinyin!, c.english!, [c.hanzi!, ...c.alsoRight]);
  }

  /// The syllables of [pinyin], one per character of [hanzi], with their tone marks.
  List<String> get syllables => splitSyllables(pinyin, hanzi.length) ?? const [];

  /// The tone of each syllable (0 = light tone).
  List<int> get tones => [for (final s in syllables) _toneOf(s)];
}

// —— Pinyin syllables ——

const _marks = {
  'ā': ('a', 1),
  'á': ('a', 2),
  'ǎ': ('a', 3),
  'à': ('a', 4),
  'ē': ('e', 1),
  'é': ('e', 2),
  'ě': ('e', 3),
  'è': ('e', 4),
  'ī': ('i', 1),
  'í': ('i', 2),
  'ǐ': ('i', 3),
  'ì': ('i', 4),
  'ō': ('o', 1),
  'ó': ('o', 2),
  'ǒ': ('o', 3),
  'ò': ('o', 4),
  'ū': ('u', 1),
  'ú': ('u', 2),
  'ǔ': ('u', 3),
  'ù': ('u', 4),
  'ǖ': ('v', 1),
  'ǘ': ('v', 2),
  'ǚ': ('v', 3),
  'ǜ': ('v', 4),
  'ü': ('v', 0),
};

int _toneOf(String syllable) {
  for (final c in syllable.toLowerCase().split('')) {
    final m = _marks[c];
    if (m != null && m.$2 > 0) return m.$2;
  }
  return 0;
}

/// Every valid Mandarin syllable, as plain letters (v for ü).
final Set<String> _validSyllables = {...pinyinChart.keys, 'r'};

/// One letter of typed or stored pinyin: the plain letter, a tone written on it (by a mark),
/// and whether a word break (space, apostrophe, hyphen) comes right before it.
class _Letter {
  final String letter;
  final String original;
  final int markTone;
  final bool breakBefore;
  int digitAfter = -1; // a tone number typed right after this letter
  _Letter(this.letter, this.original, this.markTone, this.breakBefore);
}

List<_Letter> _letters(String pinyin) {
  final out = <_Letter>[];
  var pendingBreak = false;
  for (final ch in pinyin.split('')) {
    final lower = ch.toLowerCase();
    final m = _marks[lower];
    if (m != null) {
      out.add(_Letter(m.$1, ch, m.$2, pendingBreak));
      pendingBreak = false;
    } else if (RegExp(r'[a-z]').hasMatch(lower)) {
      out.add(_Letter(lower == 'ü' ? 'v' : lower, ch, 0, pendingBreak));
      pendingBreak = false;
    } else if (RegExp(r'[0-5]').hasMatch(ch)) {
      if (out.isNotEmpty) out.last.digitAfter = int.parse(ch) == 5 ? 0 : int.parse(ch);
      pendingBreak = true;
    } else {
      pendingBreak = true; // space, apostrophe, hyphen, anything else
    }
  }
  return out;
}

/// Splits letters into exactly [count] valid syllables, preferring to break at word breaks.
/// Returns the start index of each syllable, or null if no split works.
List<int>? _split(List<_Letter> ls, int count) {
  final n = ls.length;
  // go(i, k): a split of letters i.. into k syllables, or null. Memoised.
  final memo = <int, List<int>?>{};
  List<int>? go(int i, int k) {
    if (i == n) return k == 0 ? <int>[] : null;
    if (k == 0) return null;
    final key = i * 64 + k;
    if (memo.containsKey(key)) return memo[key];
    List<int>? found;
    // Longest syllables first (zhuang before zhu + ang); never run across a word break.
    for (var j = min(n, i + 6); j > i; j--) {
      if (ls.sublist(i + 1, j).any((l) => l.breakBefore)) continue;
      // A tone number ends a syllable, so a syllable can't run past one.
      if (ls.sublist(i, j - 1).any((l) => l.digitAfter >= 0)) continue;
      final syl = ls.sublist(i, j).map((l) => l.letter).join();
      if (!_validSyllables.contains(syl)) continue;
      final rest = go(j, k - 1);
      if (rest != null) {
        found = [i, ...rest];
        break;
      }
    }
    return memo[key] = found;
  }

  return go(0, count);
}

/// Splits pinyin into [count] syllables, keeping tone marks: ("Hēilóngjiāng", 3) →
/// [Hēi, lóng, jiāng]. Returns null if it can't be split that way.
List<String>? splitSyllables(String pinyin, int count) {
  final ls = _letters(pinyin);
  final starts = _split(ls, count);
  if (starts == null) return null;
  return [
    for (var s = 0; s < starts.length; s++)
      ls.sublist(starts[s], s + 1 < starts.length ? starts[s + 1] : ls.length).map((l) => l.original).join(),
  ];
}

// —— Checking answers ——

/// The result of checking an answer typed in characters or in pinyin.
class GeoCheck {
  /// True when the answer was typed in Chinese characters.
  final bool typedHanzi;

  /// Characters: one of the accepted answers. Pinyin: the right letters.
  final bool lettersOk;

  /// True when no tone was typed at all (letters only): ask for the tones next.
  final bool needsTones;

  /// The tone typed for each syllable (-1 = none), when the answer was pinyin.
  final List<int> typedTones;
  final List<int> expectedTones;
  const GeoCheck(this.typedHanzi, this.lettersOk, this.needsTones, this.typedTones, this.expectedTones);

  bool get tonesOk {
    if (typedHanzi) return true;
    if (typedTones.length != expectedTones.length) return false;
    for (var i = 0; i < typedTones.length; i++) {
      final want = expectedTones[i], got = typedTones[i];
      // A light tone may be left out or typed as 5 or 0.
      if (want == 0 ? !(got <= 0) : got != want) return false;
    }
    return true;
  }

  bool get ok => lettersOk && !needsTones && tonesOk;

  /// Which syllables have the wrong tone (for feedback like "2nd tone wrong").
  List<int> get wrongTones => [
    for (var i = 0; i < typedTones.length && i < expectedTones.length; i++)
      if (expectedTones[i] == 0 ? typedTones[i] > 0 : typedTones[i] != expectedTones[i]) i,
  ];
}

final _hanziPattern = RegExp(r'[\u4e00-\u9fff]');

/// Checks an answer typed in characters (云南, 云南省) or pinyin (yun2nan2, yúnnán, yunnan).
GeoCheck checkGeoAnswer(String typed, GeoAnswer a) {
  final expected = a.tones;
  final t = typed.trim();
  if (_hanziPattern.hasMatch(t)) {
    final clean = t.replaceAll(RegExp(r'[\s·・]'), '');
    return GeoCheck(true, a.accepted.contains(clean), false, const [], expected);
  }
  final typedLetters = _letters(t);
  final wantLetters = _letters(a.pinyin);
  final lettersOk = typedLetters.map((l) => l.letter).join() == wantLetters.map((l) => l.letter).join();
  if (!lettersOk) return GeoCheck(false, false, false, const [], expected);
  // Same letters: split the typed answer where the right answer's syllables split.
  final starts = _split(wantLetters, expected.length) ?? const <int>[];
  final tones = <int>[];
  var anyTone = false;
  for (var s = 0; s < starts.length; s++) {
    final end = s + 1 < starts.length ? starts[s + 1] : typedLetters.length;
    final part = typedLetters.sublist(starts[s], end);
    var tone = -1;
    for (final l in part) {
      if (l.markTone > 0) tone = l.markTone;
    }
    if (part.last.digitAfter >= 0) tone = part.last.digitAfter;
    if (tone >= 0) anyTone = true;
    tones.add(tone);
  }
  return GeoCheck(false, true, !anyTone, tones, expected);
}

/// Checks tones picked in the tone boxes (one per syllable, 0 = light tone).
GeoCheck checkPickedTones(List<int> picked, GeoAnswer a) => GeoCheck(false, true, false, picked, a.tones);

// —— Choosing what to ask ——

/// Map key of a place's progress item.
String geoPlaceItem(String id) => 'p:$id';

/// Progress key of a question card.
String geoCardItem(String id) => 'c:$id';

/// Up to [n] items to practise from [pool]: due ones first, then ones never seen, then the
/// weakest, so a session always has something useful. [key] turns an item into its progress key.
List<T> pickGeoItems<T>(List<T> pool, String Function(T) key, Progress progress, {int n = 10, Random? random}) {
  final r = random ?? Random();
  final stats = progress.geoStats;
  final due = <T>[], fresh = <T>[], rest = <T>[];
  for (final x in [...pool]..shuffle(r)) {
    final k = key(x);
    if (progress.geoDue(k)) {
      due.add(x);
    } else if (!progress.geoSeen(k)) {
      fresh.add(x);
    } else {
      rest.add(x);
    }
  }
  double score(T x) {
    final s = stats[key(x)];
    return s == null || s.$2 == 0 ? 1 : s.$1 / s.$2;
  }

  rest.sort((a, b) => score(a).compareTo(score(b)));
  return [...due, ...fresh, ...rest].take(n).toList();
}

/// The places of the given layers, in the order they appear in the data.
List<GeoPlace> placesIn(Set<GeoLayer> layers) => [
  for (final p in geoPlaces)
    if (layers.any((l) => l.contains(p.kind))) p,
];

/// Ordinal for feedback: 1 → "1st".
String ordinal(int n) => switch (n) {
  1 => '1st',
  2 => '2nd',
  3 => '3rd',
  _ => '${n}th',
};

// —— Questions ——

/// One question to answer in Chinese.
class GeoQuestion {
  final String item; // progress key
  final String prompt;
  final String? sub;
  final GeoAnswer answer;
  final String? place; // shown on the map
  final String explain;
  const GeoQuestion(this.item, this.prompt, this.sub, this.answer, this.place, this.explain);

  /// "What is the province lit up on the map?"
  GeoQuestion.place(GeoPlace p)
      : this(
          geoPlaceItem(p.id),
          'What is the ${p.kind.english.toLowerCase()} lit up on the map?',
          '${p.kind.hanzi}${Settings.instance.geoEnglishHint ? ' · ${p.english}' : ''}',
          GeoAnswer.place(p),
          p.id,
          p.note,
        );

  GeoQuestion.card(GeoCard c) : this(geoCardItem(c.id), c.question, null, GeoAnswer.card(c), c.place, c.explain);

  /// The question for a review item ("p:yunnan", "c:m02-puer"), or null if it no longer exists.
  static GeoQuestion? of(String item) {
    if (item.startsWith('p:')) {
      final p = geoPlaceById[item.substring(2)];
      return p == null ? null : GeoQuestion.place(p);
    }
    for (final m in geoModules) {
      for (final c in m.cards) {
        if (geoCardItem(c.id) == item) return GeoQuestion.card(c);
      }
    }
    return null;
  }

  /// Is the question about a place on the map (rather than a question card)?
  bool get isPlace => item.startsWith('p:');
}

/// The map layers that show places of this kind.
Set<GeoLayer> layersFor(GeoKind k) => {
  for (final l in GeoLayer.values)
    if (l.contains(k)) l,
};
