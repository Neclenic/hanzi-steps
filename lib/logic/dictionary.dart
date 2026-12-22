import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import '../data/course.dart';
import 'pinyin_input.dart';
import 'pitch.dart';

/// One reading of a word in the dictionary.
class DictEntry {
  final String hanzi; // simplified
  final String? traditional; // only when it is written differently
  final String pinyin;
  final List<String> meanings;
  const DictEntry(this.hanzi, this.traditional, this.pinyin, this.meanings);

  /// A short meaning for a review card: the first two real ones, without labels like "(bound form)".
  String get shortMeaning {
    final good = [
      for (final m in meanings)
        if (!_reference.hasMatch(m)) m.replaceFirst(RegExp(r'^(\([^)]*\) ?)+(?=\S)'), ''),
    ];
    final use = good.isEmpty ? [meanings.first] : good;
    final two = use.take(2).join(' / ');
    return two.length <= 70 ? two : use.first;
  }

  /// A name of a person, place or organisation: its pinyin has a capital letter.
  bool get isName => pinyin[0] != pinyin[0].toLowerCase();

  /// How unlikely it is that this is the reading someone wants: names, rare variants and
  /// characters that are only part of other words come last.
  int get _rank =>
      (isName ? 4 : 0) +
      (meanings.every(_reference.hasMatch) ? 8 : 0) +
      (RegExp(r'^\((old|archaic|literary|dialect|Tw|loanword|slang)').hasMatch(meanings.first) ? 2 : 0);

  static final _reference = RegExp(r'^(CL:|variant of|old variant|used in|see |also pr\.|Taiwan pr\.|also written|surname )');
}

final _chinese = RegExp(r'[㐀-䶿一-鿿〇]');
bool isChinese(String char) => _chinese.hasMatch(char);

/// CC-CEDICT, a free Chinese-English dictionary with over 125,000 entries, kept on the device.
///
/// The file (assets/dict/cedict.txt, made by tool/make_dictionary.py) is sorted, so words are found
/// by halving; only the lines that are needed are ever turned into text.
class Dictionary {
  Dictionary();
  static final Dictionary instance = Dictionary();

  Uint8List _bytes = Uint8List(0);
  Uint32List _lines = Uint32List(0); // where each entry starts

  bool get isLoaded => _lines.isNotEmpty;

  Future<void>? _loading;

  /// Reads the file, once. Until it is there, only the words of the course are known.
  Future<void> load() => isLoaded ? Future.value() : _loading ??= rootBundle.load('assets/dict/cedict.txt').then(
        (d) => useBytes(d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes)),
      );

  void useBytes(Uint8List bytes) {
    final starts = <int>[];
    // The first line says where the file comes from.
    for (var i = bytes.indexOf(10) + 1; i > 0 && i < bytes.length; i = bytes.indexOf(10, i) + 1) {
      starts.add(i);
    }
    _bytes = bytes;
    _lines = Uint32List.fromList(starts);
  }

  /// Compares the first word of a line with [key]: negative if the line comes earlier. With [prefix],
  /// a line that starts with the key counts as equal.
  int _compare(int line, List<int> key, {bool prefix = false}) {
    var p = _lines[line];
    for (final k in key) {
      final b = _bytes[p++];
      if (b != k) return b == 9 ? -1 : b - k; // 9: the tab after the word
    }
    return prefix || _bytes[p] == 9 ? 0 : 1;
  }

  /// The first line that is not before [key].
  int _find(List<int> key) {
    var lo = 0, hi = _lines.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (_compare(mid, key) < 0) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  List<String> _fields(int line) =>
      utf8.decode(Uint8List.sublistView(_bytes, _lines[line], _bytes.indexOf(10, _lines[line]))).split('\t');

  static DictEntry _entry(List<String> f) => DictEntry(f[0], f[2].isEmpty ? null : f[2], f[3], f[4].split('/'));

  bool contains(String word) {
    if (wordFor(word) != null) return true;
    final key = utf8.encode(word), at = _find(key);
    return at < _lines.length && _compare(at, key) == 0;
  }

  /// Every reading of a word, the likeliest first. Traditional characters work too.
  List<DictEntry> lookup(String word) {
    final key = utf8.encode(word);
    final found = <DictEntry>[], simplified = <String>{};
    for (var i = _find(key); i < _lines.length && _compare(i, key) == 0; i++) {
      final f = _fields(i);
      if (f.length == 2) {
        simplified.add(f[1].substring(1)); // "漢字 → 汉字"
      } else {
        found.add(_entry(f));
      }
    }
    for (final s in simplified) {
      found.addAll(lookup(s).where((e) => e.traditional == word));
    }
    // The file order breaks ties, but the reading with more meanings is usually the common one.
    final order = {for (final (i, e) in found.indexed) e: (e._rank * 100 - min(e.meanings.length, 50)) * 1000 + i};
    return found..sort((a, b) => order[a]!.compareTo(order[b]!));
  }

  /// Words that start with [start], shortest first.
  List<DictEntry> startingWith(String start, {int limit = 30}) {
    final key = utf8.encode(start);
    if (key.isEmpty) return const [];
    final out = <DictEntry>[], seen = <String>{};
    for (var i = _find(key); i < _lines.length && _compare(i, key, prefix: true) == 0; i++) {
      final f = _fields(i);
      if (f.length > 2 && seen.add(f[0])) out.add(lookup(f[0]).first);
    }
    out.sort((a, b) => a.hanzi.length.compareTo(b.hanzi.length));
    return out.take(limit).toList();
  }

  /// A word in simplified characters; anything else comes back as it is.
  String simplified(String word) {
    if (wordFor(word) != null) return word;
    final key = utf8.encode(word), at = _find(key);
    if (at >= _lines.length || _compare(at, key) != 0) return word;
    // A character that is also a simplified word (里, 后) has its own entries first or last: keep it.
    for (var i = at; i < _lines.length && _compare(i, key) == 0; i++) {
      if (_bytes[_lines[i] + key.length + 1] != 62) return word; // 62: ">"
    }
    return _fields(at)[1].substring(1);
  }

  // ---- Splitting a text into words ----

  static const _longest = 8;

  /// All the words that the frequencies in the file were counted over.
  static final _allWords = log(60101964);

  /// How often the word on a line is used, in the word list the dictionary came with (0: not known).
  int _uses(int line, int keyLength) {
    var p = _lines[line] + keyLength + 1;
    if (_bytes[p] == 62) {
      // A traditional form: look at the simplified one.
      final key = Uint8List.sublistView(_bytes, p + 1, _bytes.indexOf(10, p)), at = _find(key);
      return at < _lines.length && _compare(at, key) == 0 ? _uses(at, key.length) : 0;
    }
    var n = 0;
    for (; _bytes[p] != 9; p++) {
      n = n * 10 + _bytes[p] - 48;
    }
    return n;
  }

  /// Splits a run of Chinese into words: of all the ways to do it, the one whose words are used most.
  List<String> split(String run) {
    final n = run.length;
    final bytes = utf8.encode(run);
    // Where each character starts in the bytes.
    final at = [
      for (var i = 0; i < bytes.length; i++)
        if (bytes[i] & 0xC0 != 0x80) i,
      bytes.length,
    ];
    if (at.length != n + 1) return run.split(''); // not plain Chinese
    // best[i]: the score of the best way to split everything from i on; end[i]: where its first word ends.
    final best = List<double>.filled(n + 1, 0), end = List<int>.filled(n + 1, n);
    for (var i = n - 1; i >= 0; i--) {
      // One character on its own is always possible.
      best[i] = double.negativeInfinity;
      for (var j = i + 1; j <= n && j - i <= _longest; j++) {
        int? uses;
        if (isLoaded) {
          final key = Uint8List.sublistView(bytes, at[i], at[j]), line = _find(key);
          final more = line < _lines.length && _compare(line, key, prefix: true) == 0;
          if (more && _compare(line, key) == 0) uses = _uses(line, key.length);
          if (!more && j > i + 1) break; // no word starts like this
        } else if (wordFor(run.substring(i, j)) != null) {
          uses = 0;
        }
        if (uses == null && j > i + 1) continue;
        final score = log(max(uses ?? 0, 1)) - _allWords + best[j];
        if (score > best[i]) {
          best[i] = score;
          end[i] = j;
        }
      }
    }
    return [for (var i = 0; i < n; i = end[i]) run.substring(i, end[i])];
  }

  /// The word at position [index] of [text], or null if there is no Chinese there. If the text is
  /// already divided into [words], the word is taken from those.
  String? wordAt(String text, int index, {List<String>? words}) {
    if (index < 0 || index >= text.length || !isChinese(text[index])) return null;
    var start = index, end = index + 1;
    while (start > 0 && isChinese(text[start - 1])) {
      start--;
    }
    while (end < text.length && isChinese(text[end])) {
      end++;
    }
    var at = 0;
    if (words != null) {
      if (words.join() == text) {
        for (final w in words) {
          if (index < at + w.length) return w;
          at += w.length;
        }
      }
    }
    at = start;
    for (final w in split(text.substring(start, end))) {
      if (index < at + w.length) return w;
      at += w.length;
    }
    return null;
  }
}

/// Is this the same reading of [hanzi]? Light tones and the tone changes of 不 and 一 don't count, so
/// zhèli and zhèlǐ match, but 只 zhī and zhǐ don't.
bool sameReading(String hanzi, String a, String b) {
  if (pinyinLetters(a) != pinyinLetters(b)) return false;
  final x = tonesOf(a), y = tonesOf(b);
  if (x.length != y.length) return true;
  for (var i = 0; i < x.length; i++) {
    final changes = x.length == hanzi.length && (hanzi[i] == '不' || hanzi[i] == '一');
    if (x[i] != y[i] && x[i] % 5 != 0 && y[i] % 5 != 0 && !changes) return false;
  }
  return true;
}
