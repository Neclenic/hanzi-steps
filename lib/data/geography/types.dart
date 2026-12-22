/// The building blocks of the Geography of China section.
///
/// To add content: add places to places.dart (each needs a shape or point in assets/geo/china.json,
/// made by tool/make_china_map.py) and question cards to the module's cards file.
library;

/// What kind of place something is. Decides its map layer and how it is drawn.
enum GeoKind {
  municipality('Municipality', '直辖市'),
  province('Province', '省'),
  autonomousRegion('Autonomous region', '自治区'),
  sar('Special administrative region', '特别行政区'),
  capital('Provincial capital', '省会'),
  river('River', '河流'),
  lake('Lake', '湖泊'),
  mountain('Mountain range', '山脉'),
  peak('Mountain', '山峰'),
  sea('Sea', '海'),
  plateau('Plateau', '高原'),
  basin('Basin', '盆地'),
  plain('Plain', '平原'),
  desert('Desert', '沙漠'),
  corridor('Corridor', '走廊');

  final String english;
  final String hanzi;
  const GeoKind(this.english, this.hanzi);

  /// The four kinds of provincial-level division.
  bool get isDivision => this == municipality || this == province || this == autonomousRegion || this == sar;
}

/// The layers of the map, which can be switched on and off and studied one at a time.
enum GeoLayer {
  provinces('Provinces', '省级行政区'),
  capitals('Capitals', '省会'),
  autonomous('Autonomous regions', '自治区'),
  mountains('Mountains', '山脉'),
  water('Rivers & lakes', '河湖'),
  seas('Seas', '海洋'),
  landforms('Plateaus, basins, plains', '地形');

  final String english;
  final String hanzi;
  const GeoLayer(this.english, this.hanzi);

  bool contains(GeoKind k) => switch (this) {
    GeoLayer.provinces => k.isDivision,
    GeoLayer.capitals => k == GeoKind.capital,
    GeoLayer.autonomous => k == GeoKind.autonomousRegion,
    GeoLayer.mountains => k == GeoKind.mountain || k == GeoKind.peak,
    GeoLayer.water => k == GeoKind.river || k == GeoKind.lake,
    GeoLayer.seas => k == GeoKind.sea,
    GeoLayer.landforms =>
      k == GeoKind.plateau || k == GeoKind.basin || k == GeoKind.plain || k == GeoKind.desert || k == GeoKind.corridor,
  };
}

/// A place on the map of China.
class GeoPlace {
  /// Also the key of its shape or point in assets/geo/china.json.
  final String id;

  /// The name learners write: the common short form (云南, not 云南省).
  final String hanzi;

  /// Hanyu Pinyin with tone marks, one syllable per character. Syllables of one word are joined
  /// and words are separated by spaces, as on maps (Cháng Jiāng, Nèi Měnggǔ).
  final String pinyin;
  final String english;
  final GeoKind kind;

  /// The full official name, when it differs (云南省, 广西壮族自治区). Also accepted as an answer.
  final String? full;

  /// The one-character abbreviation (简称) of a provincial-level division, e.g. 滇 for Yunnan.
  final String? short;

  /// For divisions: the id of the capital. For capitals: the id of their division.
  final String? capitalOf;

  /// One study sentence, shown after answering.
  final String note;

  /// Other names that also count as right answers (珠峰 for 珠穆朗玛峰).
  final List<String> alsoRight;

  const GeoPlace(
    this.id,
    this.hanzi,
    this.pinyin,
    this.english,
    this.kind, {
    this.full,
    this.short,
    this.capitalOf,
    this.alsoRight = const [],
    required this.note,
  });

  /// Every Chinese answer that counts as right.
  List<String> get answers => [hanzi, ?full, ...alsoRight];
}

/// A question asked in English, answered in Chinese.
class GeoCard {
  final String id;
  final String question;

  /// The answer, when it is a place: the place's id. The map can then show where it is.
  final String? place;

  /// The answer, when it is a term rather than a place (户口, 梯田).
  final String? hanzi;
  final String? pinyin;
  final String? english;

  /// Other answers that also count as right (e.g. 青海 as well as 西藏 for highland barley).
  final List<String> alsoRight;

  /// Shown after answering: why this is the answer.
  final String explain;

  const GeoCard(
    this.id,
    this.question, {
    this.place,
    this.hanzi,
    this.pinyin,
    this.english,
    this.alsoRight = const [],
    required this.explain,
  }) : assert((place == null) != (hanzi == null), 'a card answers with a place or with a term');
}

/// One topic of the course, with its question cards.
class GeoModule {
  final int number;
  final String english;
  final String hanzi;
  final String about;
  final List<GeoCard> cards;

  /// The map layers this module drills (empty for modules without map work yet).
  final List<GeoLayer> layers;

  const GeoModule(this.number, this.english, this.hanzi, this.about, this.cards, {this.layers = const []});
}
