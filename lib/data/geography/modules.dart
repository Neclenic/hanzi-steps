import 'cards_m01.dart';
import 'cards_m02.dart';
import 'types.dart';

export 'places.dart';
export 'types.dart';

/// The 12 topics of the Geography of China course.
///
/// To fill a module: make cards_mXX.dart with a `const cardsModuleXX = <GeoCard>[...]` list
/// (see cards_m02.dart for the pattern) and put it in place of the empty list below.
/// A card answers with a place from places.dart (`place: 'yunnan'`) or with a term
/// (`hanzi: '户口', pinyin: 'hùkǒu', english: 'household registration'`).
const geoModules = <GeoModule>[
  GeoModule(
    1,
    'Physical geography, climate & hydrology',
    '自然地理',
    'Provinces and capitals, mountains, rivers, lakes, seas, plateaus, basins, deserts; climate and water.',
    cardsModule1,
    layers: [
      GeoLayer.provinces,
      GeoLayer.capitals,
      GeoLayer.autonomous,
      GeoLayer.mountains,
      GeoLayer.water,
      GeoLayer.seas,
      GeoLayer.landforms,
    ],
  ),
  GeoModule(
    2,
    'Agriculture & the primary sector',
    '农业与第一产业',
    'What grows where: grain, cash crops, tea, fruit, irrigation and herding.',
    cardsModule2,
  ),
  GeoModule(3, 'Secondary sector', '第二产业', 'Industry, manufacturing hubs and energy.', []),
  GeoModule(4, 'Tertiary sector', '第三产业', 'Services, finance centres and tourism.', []),
  GeoModule(5, 'Quaternary sector', '第四产业', 'Tech hubs, research and innovation centres.', []),
  GeoModule(
    6,
    'Demography 1: theory & global perspective',
    '人口地理（一）',
    'Key terms, population distribution and the Hu Huanyong Line.',
    [],
  ),
  GeoModule(
    7,
    'Demography 2: local issues & ethnic groups',
    '人口地理（二）',
    'The 55 minorities, autonomous regions and where major groups live.',
    [],
  ),
  GeoModule(
    8,
    'Selected issues 1: ecology & environment',
    '生态与环境',
    'Pollution, desertification and major environmental projects.',
    [],
  ),
  GeoModule(
    9,
    'Selected issues 2: unequal development',
    '区域发展不平衡',
    'Coast versus interior, special economic zones.',
    [],
  ),
  GeoModule(
    10,
    'Selected issues 3: social stability & inequality',
    '社会稳定与社会不平等',
    'Hukou and the urban–rural divide.',
    [],
  ),
  GeoModule(11, 'Selected issues 4: transport', '交通运输', 'High-speed rail hubs, ports and Belt and Road nodes.', []),
  GeoModule(12, 'Selected issues 5: China in the world', '中国与世界', 'Trade corridors and international connections.', []),
];
