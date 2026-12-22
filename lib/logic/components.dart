import 'package:flutter/services.dart';

import '../data/course.dart';
import '../data/hsk_levels.dart';
import '../data/radicals.dart';
import 'dictionary.dart';
import 'pinyin_input.dart';

/// Two parts that fonts often lack, and the characters that look like them: ⺼ is 肉 flesh, written
/// like a narrow 月; ⺮ is 竹 bamboo on top.
const partLooks = {'⺼': '月', '⺮': '竹'};

/// How a character came to be.
enum CharKind {
  /// A sound part and a meaning part: 妈 = 女 woman + 马 mǎ. Most characters are like this.
  sound,

  /// An idea put together from its parts: 国 = 玉 treasure inside 囗 borders.
  idea,

  /// A drawing of a thing: 马, a horse.
  picture,
}

/// What a part does in its character.
enum PartRole { meaning, sound, none }

/// What the data says about one character.
class CharBuild {
  final String char;
  final String layout; // ⿰女马: 女 on the left, 马 on the right
  final CharKind? kind;
  final String? meaningPart;
  final String? soundPart;
  final String? hint; // for sound characters what the meaning part means, else a memory aid
  final String? meaning; // for parts that are not words themselves
  const CharBuild(this.char, this.layout, this.kind, this.meaningPart, this.soundPart, this.hint, this.meaning);
}

/// A character with the parts it is built from, and their parts in turn.
class PartNode {
  final String char;
  final PartRole role;
  final List<PartNode> parts;
  const PartNode(this.char, this.role, this.parts);

  /// How many levels there are below it.
  int get depth => parts.isEmpty ? 0 : 1 + parts.map((p) => p.depth).reduce((a, b) => a > b ? a : b);
}

/// What characters are built from (assets/dict/components.txt, made by tool/make_components.py from
/// Make Me a Hanzi, LGPL 3; see assets/licences).
class Components {
  Components();
  static final Components instance = Components();

  Map<String, String> _lines = const {};
  Map<String, List<String>>? _families;
  Future<void>? _loading;

  bool get isLoaded => _lines.isNotEmpty;
  Future<void> load() => _loading ??= rootBundle.loadString('assets/dict/components.txt', cache: false).then(useText);

  /// Uses the text of the data file (also for tests).
  void useText(String text) {
    _lines = {
      for (final l in text.split('\n'))
        if (l.isNotEmpty) l.substring(0, l.indexOf('\t')): l,
    };
    _families = null;
  }

  CharBuild? of(String char) {
    final line = _lines[char];
    if (line == null) return null;
    final f = line.split('\t');
    String? at(int i) => i < f.length && f[i].isNotEmpty ? f[i] : null;
    return CharBuild(
      char,
      f[1],
      switch (at(2)) { 's' => CharKind.sound, 'i' => CharKind.idea, 'p' => CharKind.picture, _ => null },
      at(3),
      at(4),
      at(5),
      at(6),
    );
  }

  /// Single strokes say nothing about a character, and ？ is a part that has no character of its own.
  /// Of the shapes that exist only for radicals (⺍, ⺈…) many fonts have none, so they are left out.
  static final _noPart = RegExp(r'[⿰-⿿？一丨丶丿乙乚乛亅㇀-㇣⺀-⺭⺯-⺻⺽-⻳]');

  /// The parts of a character, from left to right and top to bottom, without how they are arranged.
  List<String> partsOf(String char) {
    final b = of(char);
    if (b == null) return const [];
    return [for (final c in b.layout.split('')) if (!_noPart.hasMatch(c) && c != char) c];
  }

  /// The 214 traditional radicals and their simplified forms, without single strokes.
  static const _whole = '二亠人儿入八冂冖冫几凵刀力勹匕匚匸十卜卩厂厶又口囗土士夂夊夕大女子宀寸小尢尸屮山巛工己巾干幺广廴廾弋弓彐彡彳'
      '心戈戶户手支攴文斗斤方无日曰月木欠止歹殳毋比毛氏气水火爪父爻爿片牙牛犬玄玉王瓜瓦甘生用田疋疒癶白皮皿目矛矢石示禸禾穴立竹米糸缶网'
      '羊羽老而耒耳聿肉臣自至臼舌舛舟艮色艸虍虫血行衣襾見见角言谷豆豕豸貝贝赤走足身車车辛辰辵邑酉釆里金長长門门阜隶隹雨靑青非面革韋韦韭音頁页'
      '風风飛飞食首香馬马骨高髟鬥鬯鬲鬼魚鱼鳥鸟鹵卤鹿麥麦麻黃黄黍黑黹黽黾鼎鼓鼠鼻齊齐齒齿龍龙龜龟龠';

  /// Whether it is worth taking a part to pieces: not when it is a radical, a building block that is
  /// learned whole (日 is not 口 and 一).
  bool _splits(String char) => !_whole.contains(char) && partsOf(char).length > 1;

  /// The character with its parts, up to [depth] levels. Null if there is nothing to take apart.
  PartNode? tree(String char, {int depth = 3}) {
    if (partsOf(char).length < 2) return null;
    PartNode node(String c, PartRole role, int left) {
      final b = of(c);
      return PartNode(c, role, [
        if (left > 0 && (c == char || _splits(c)))
          for (final p in partsOf(c))
            node(
              p,
              p == b?.meaningPart ? PartRole.meaning : (p == b?.soundPart ? PartRole.sound : PartRole.none),
              left - 1,
            ),
      ]);
    }

    return node(char, PartRole.none, depth);
  }

  /// The characters of the HSK lists that have [part] as their sound part, the easiest first.
  List<String> soundFamily(String part) => (_families ??= _makeFamilies())[part] ?? const [];

  Map<String, List<String>> _makeFamilies() {
    final out = <String, List<String>>{};
    for (final c in _levels.keys) {
      if (of(c)?.soundPart case final s?) (out[s] ??= []).add(c);
    }
    for (final l in out.values) {
      l.sort((a, b) => _levels[a]!.compareTo(_levels[b]!));
    }
    return out;
  }
}

/// The lowest HSK level of a word with each character.
final Map<String, int> _levels = () {
  final out = <String, int>{};
  for (final (word, level) in hskWordLevels) {
    for (final c in word.split('')) {
      if (isChinese(c) && level < (out[c] ?? 99)) out[c] = level;
    }
  }
  return out;
}();

final Map<String, Radical> _radicals = {for (final r in radicals) r.form: r};

/// The radical with this form, if it is one of those the app teaches.
Radical? radicalFor(String part) => _radicals[part];

/// How close two readings are: 0 the same, 1 another tone, 2 they rhyme, 3 not alike.
int _distance(String a, String b) {
  if (a.toLowerCase() == b.toLowerCase()) return 0;
  final x = pinyinLetters(a), y = pinyinLetters(b);
  if (x == y) return 1;
  String end(String s) => s.replaceFirst(RegExp(r'^(zh|ch|sh|[bpmfdtnlgkhjqxrzcsyw])'), '');
  return end(x) == end(y) ? 2 : 3;
}

/// How close a character still is to its sound part, in words. The two often drifted apart over the
/// centuries. [own] and [part] are pinyin.
String soundMatch(String own, String part) => switch (_distance(own, part)) {
      0 => 'sounds the same',
      1 => 'same sound, another tone',
      2 => 'rhymes with it',
      _ => 'only a hint today: the sounds have drifted apart',
    };

/// The reading of a part. Of several, the one closest to [own], the character it gives its sound to.
String? partPinyin(String part, {String? own}) {
  final taught = wordFor(part)?.pinyin;
  final all = [?taught, for (final e in Dictionary.instance.lookup(part)) if (!e.isName) e.pinyin];
  if (all.isEmpty) return Dictionary.instance.lookup(part).firstOrNull?.pinyin;
  if (own == null) return all.first;
  return all.reduce((a, b) => _distance(own, b) < _distance(own, a) ? b : a);
}
