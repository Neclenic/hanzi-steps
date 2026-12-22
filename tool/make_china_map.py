"""Builds assets/geo/china.json, the map used by the Geography section.

Run from the project folder:  python3 tool/make_china_map.py
Needs: pip install shapely  (and internet access to raw.githubusercontent.com)

The shapes come from Natural Earth (public domain, naturalearthdata.com), 1:10m scale. They are
cut to China and its neighbours, drawn in an Albers equal-area projection centred on China, and
simplified so the file stays small. The ids in this file must match lib/data/geography/places.dart
(test/geography_test.dart checks that every place has a shape or a point on the map).

A few features are not in Natural Earth and are placed by hand from their well-known positions:
the Hengduan Mountains, the Middle-Lower Yangtze Plain, the Inner Mongolian Plateau, Mount Tai,
Huangshan, and the course of the Grand Canal (through the cities it passes). They are marked
"approx" in the file. The map is for study, not for surveying.
"""
import json, math, os, sys, urllib.request

from shapely.geometry import LineString, MultiLineString, MultiPolygon, Point, Polygon, box, shape, mapping
from shapely.ops import unary_union

NE = 'https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/'
CACHE = os.path.join(os.path.dirname(__file__), '.natural_earth')
OUT = 'assets/geo/china.json'

# The area the map shows (longitude, latitude).
VIEW = box(72.5, 15.5, 136.5, 54.0)

# Provincial-level divisions: Natural Earth admin-1 code -> place id. Taiwan, Hong Kong and Macau
# come as their own districts, merged here into one region each.
PROVINCES = {
    'CN-BJ': 'beijing', 'CN-TJ': 'tianjin', 'CN-SH': 'shanghai', 'CN-CQ': 'chongqing',
    'CN-HE': 'hebei', 'CN-SX': 'shanxi', 'CN-LN': 'liaoning', 'CN-JL': 'jilin', 'CN-HL': 'heilongjiang',
    'CN-JS': 'jiangsu', 'CN-ZJ': 'zhejiang', 'CN-AH': 'anhui', 'CN-FJ': 'fujian', 'CN-JX': 'jiangxi',
    'CN-SD': 'shandong', 'CN-HA': 'henan', 'CN-HB': 'hubei', 'CN-HN': 'hunan', 'CN-GD': 'guangdong',
    'CN-HI': 'hainan', 'CN-SC': 'sichuan', 'CN-GZ': 'guizhou', 'CN-YN': 'yunnan', 'CN-SN': 'shaanxi',
    'CN-GS': 'gansu', 'CN-QH': 'qinghai', 'CN-NM': 'neimenggu', 'CN-GX': 'guangxi', 'CN-XZ': 'xizang',
    'CN-NX': 'ningxia', 'CN-XJ': 'xinjiang',
}
COUNTRY_AS_PROVINCE = {'TWN': 'taiwan', 'HKG': 'xianggang', 'MAC': 'aomen'}

# Rivers: place id -> Natural Earth river names (rivers come in named stretches). Only the part
# inside China (plus a little border, for rivers that form it) is kept.
RIVERS = {
    'changjiang': ['Tuotuo', 'Tongtian', 'Jinsha', 'Yangtze', 'Chang Jiang'],
    'huanghe': ['Huang'],
    'zhujiang': ['Xi', 'Xun', 'Hongshui', 'Nanpan'],
    'heilongjiang_river': ['Heilong Jiang', 'Amur'],
    'songhuajiang': ['Songhua', 'Di’er Songhua'],
    'huaihe': ['Huai'],
    'lancangjiang': ['Lancang', 'Za', 'Mekong'],
    'yarlungzangbo': ['Yarlung', 'Maquan'],
    'nujiang': ['Nu', 'Salween'],
    'talimuhe': ['Tarim'],
    'liaohe': ['Liao', 'Xiliao', 'Xar Moron'],
    'haihe': ['Hai'],
    'hanjiang': ['Han'],
}
# The Grand Canal, through the cities on its route from Beijing to Hangzhou (approximate).
GRAND_CANAL = [(116.40, 39.90), (117.20, 39.13), (116.84, 38.30), (116.36, 37.44), (115.98, 36.45),
               (116.59, 35.41), (117.18, 34.26), (119.02, 33.61), (119.42, 32.39), (119.45, 32.20),
               (119.97, 31.81), (120.31, 31.49), (120.62, 31.30), (120.75, 30.75), (120.16, 30.27)]

LAKES = {
    'qinghaihu': 'Qinghai Hu', 'poyanghu': 'Poyang Hu', 'dongtinghu': 'Dongting Hu', 'taihu': 'Tai Hu',
    'hongzehu': 'Hongze Hu', 'chaohu': 'Chao Hu', 'namucuo': 'Nam Co', 'bositenghu': 'Bosten Hu',
}

# Mountain ranges, plateaus, basins, plains and deserts: Natural Earth region names.
AREAS = {
    'ximalaya': 'HIMALAYAS', 'kunlunshan': 'KUNLUN MOUNTAINS', 'tianshan': 'TIAN SHAN',
    'qinling': 'Qinling Mountains', 'daxinganling': 'GREATER KHINGAN RANGE', 'taihangshan': 'Taihang Mts.',
    'qilianshan': 'QUILIAN MOUNTAINS', 'yinshan': 'Yin Mts.', 'nanling': 'Nan Ling Mts.',
    'wuyishan': 'Wuyi Mts.', 'aertaishan': 'ALTAY MOUNTAINS',
    'qingzanggaoyuan': 'PLATEAU OF TIBET', 'huangtugaoyuan': 'Loess Plateau', 'yunguigaoyuan': 'YUNGUI PLATEAU',
    'sichuanpendi': 'SICHUAN BASIN', 'talimupendi': 'TARIM BASIN', 'zhungeerpendi': 'Junggar Basin',
    'chaidamupendi': 'Qaidam Basin', 'dongbeipingyuan': 'MANCHURIAN PLAIN', 'huabeipingyuan': 'NORTH CHINA PLAIN',
    'takelamagan': 'TAKLIMAKAN DESERT', 'gebi': 'GOBI DESERT', 'hexizoulang': 'Hexi Corridor',
}

SEAS = {'bohai': 'Bo Hai', 'huanghai': 'Yellow Sea', 'donghai': 'East China Sea', 'nanhai': 'South China Sea',
        'taiwanhaixia': 'Taiwan Strait'}

# Points: provincial capitals and peaks (longitude, latitude), and places Natural Earth lacks.
POINTS = {
    'shijiazhuang': (114.51, 38.04), 'taiyuan': (112.55, 37.87), 'shenyang': (123.43, 41.80),
    'changchun': (125.32, 43.82), 'haerbin': (126.53, 45.80), 'nanjing': (118.80, 32.06),
    'hangzhou': (120.16, 30.27), 'hefei': (117.23, 31.82), 'fuzhou': (119.30, 26.08),
    'nanchang': (115.86, 28.68), 'jinan': (117.00, 36.65), 'zhengzhou': (113.63, 34.75),
    'wuhan': (114.31, 30.59), 'changsha': (112.94, 28.23), 'guangzhou': (113.26, 23.13),
    'haikou': (110.20, 20.04), 'chengdu': (104.07, 30.57), 'guiyang': (106.63, 26.65),
    'kunming': (102.83, 24.88), 'xian': (108.94, 34.34), 'lanzhou': (103.83, 36.06),
    'xining': (101.78, 36.62), 'taibei': (121.56, 25.04), 'huhehaote': (111.75, 40.84),
    'nanning': (108.37, 22.82), 'lasa': (91.11, 29.65), 'yinchuan': (106.23, 38.49),
    'wulumuqi': (87.62, 43.83),
    # The four municipalities and two SARs are their own capitals; a dot marks the city.
    'beijing': (116.40, 39.90), 'tianjin': (117.20, 39.13), 'shanghai': (121.47, 31.23),
    'chongqing': (106.55, 29.56), 'xianggang': (114.17, 22.32), 'aomen': (113.54, 22.19),
    # Peaks.
    'zhumulangma': (86.925, 27.988), 'taishan': (117.10, 36.25), 'huangshan': (118.17, 30.13),
    'huashan': (110.08, 34.48), 'changbaishan': (128.08, 42.00),
    # Not in Natural Earth as shapes: label points only (approximate).
    'hengduanshan': (99.5, 28.0), 'changjiangzhongxiayou': (116.5, 30.8), 'neimenggugaoyuan': (111.5, 43.0),
    'tulufanpendi': (89.3, 42.8),
}
APPROX = {'hengduanshan', 'changjiangzhongxiayou', 'neimenggugaoyuan', 'grand_canal', 'taishan', 'huangshan'}


def load(name):
    os.makedirs(CACHE, exist_ok=True)
    path = os.path.join(CACHE, name + '.geojson')
    if not os.path.exists(path):
        print('downloading', name, flush=True)
        urllib.request.urlretrieve(NE + name + '.geojson', path)
    with open(path, encoding='utf-8') as f:
        return json.load(f)['features']


# Albers equal-area conic, the usual projection for maps of China.
LON0, LAT0, LAT1, LAT2 = math.radians(105), math.radians(0), math.radians(25), math.radians(47)
_n = (math.sin(LAT1) + math.sin(LAT2)) / 2
_c = math.cos(LAT1) ** 2 + 2 * _n * math.sin(LAT1)
_rho0 = math.sqrt(_c - 2 * _n * math.sin(LAT0)) / _n


def albers(lon, lat):
    rho = math.sqrt(_c - 2 * _n * math.sin(math.radians(lat))) / _n
    theta = _n * (math.radians(lon) - LON0)
    return rho * math.sin(theta), _rho0 - rho * math.cos(theta)


WIDTH = 1000.0
_corners = [albers(x, y) for x in (72.5, 104.5, 136.5) for y in (15.5, 54.0)]
_x0 = min(p[0] for p in _corners)
_x1 = max(p[0] for p in _corners)
_y0 = min(p[1] for p in _corners)
_y1 = max(p[1] for p in _corners)
SCALE = WIDTH / (_x1 - _x0)
HEIGHT = round((_y1 - _y0) * SCALE)


def project(lon, lat):
    x, y = albers(lon, lat)
    return round((x - _x0) * SCALE, 1), round((_y1 - y) * SCALE, 1)  # y down, like the screen


def densify(coords, step=0.5):
    """Adds points along long straight edges so they curve correctly after projecting."""
    out = []
    for (a, b), (c, d) in zip(coords, coords[1:]):
        n = max(1, int(max(abs(c - a), abs(d - b)) / step))
        out += [(a + (c - a) * i / n, b + (d - b) * i / n) for i in range(n)]
    out.append(coords[-1])
    return out


def proj_geom(g):
    if isinstance(g, Polygon):
        return Polygon([project(*p) for p in densify(list(g.exterior.coords))],
                       [[project(*p) for p in densify(list(r.coords))] for r in g.interiors])
    if isinstance(g, LineString):
        return LineString([project(*p) for p in densify(list(g.coords))])
    if hasattr(g, 'geoms'):
        return type(g)([proj_geom(x) for x in g.geoms])
    raise TypeError(type(g))


def polys(g, tolerance, min_area):
    """Projected, simplified polygon rings: [[ [x, y, x, y, ...] outer, holes... ], ...]."""
    g = proj_geom(g.intersection(VIEW)).simplify(tolerance, preserve_topology=True)
    parts = list(g.geoms) if hasattr(g, 'geoms') else [g]
    out = []
    for p in parts:
        if not isinstance(p, Polygon) or p.area < min_area:
            continue
        rings = [p.exterior] + [r for r in p.interiors if Polygon(r).area >= min_area]
        out.append([[v for xy in list(r.coords)[:-1] for v in xy] for r in rings])
    return out


def lines(g, tolerance):
    g = proj_geom(g.intersection(VIEW)).simplify(tolerance)
    parts = list(g.geoms) if hasattr(g, 'geoms') else [g]
    return [[v for xy in p.coords for v in xy] for p in parts if isinstance(p, LineString) and p.length > 2]


def _shape(rings_list):
    """Polygon rings as stored in the file -> a shapely geometry."""
    polys_ = []
    for rings in rings_list:
        pts = [list(zip(r[0::2], r[1::2])) for r in rings]
        polys_.append(Polygon(pts[0], pts[1:]))
    return unary_union(polys_).buffer(0)


def anchors(out):
    """A label and tap point inside every shape: as far as possible from its edges, from other
    places' dots (a capital, a peak) and from smaller areas inside it (the Taklamakan in the Tarim
    Basin), so tapping a place's label always selects that place."""
    dots = out['points']
    result = {}
    for group in ('regions', 'lakes', 'areas', 'seas'):
        shapes = {pid: _shape(v) for pid, v in out[group].items() if v}
        for pid, g in shapes.items():
            if pid in ('aomen', 'xianggang'):
                continue  # tiny: their city dot is the anchor
            free = g
            if group == 'areas':  # leave out smaller areas lying inside this one
                for other, h in shapes.items():
                    if other != pid and h.area < g.area and h.intersection(g).area > 0.5 * h.area:
                        free = free.difference(h)
            if free.is_empty:
                free = g
            others = [Point(xy) for d, xy in dots.items() if d != pid]
            minx, miny, maxx, maxy = free.bounds
            best, best_score = None, -1.0
            steps = 48
            for i in range(steps + 1):
                for j in range(steps + 1):
                    pt = Point(minx + (maxx - minx) * i / steps, miny + (maxy - miny) * j / steps)
                    if not free.contains(pt):
                        continue
                    edge = free.exterior.distance(pt) if isinstance(free, Polygon) else free.boundary.distance(pt)
                    near = min((pt.distance(o) for o in others), default=1e9)
                    score = min(edge, near / 1.5)
                    if score > best_score:
                        best, best_score = pt, score
            if best is None:
                best = free.representative_point()
            result[pid] = [round(best.x, 1), round(best.y, 1)]
    return result


def main():
    admin1 = load('ne_10m_admin_1_states_provinces')
    countries = load('ne_10m_admin_0_countries')
    rivers = load('ne_10m_rivers_lake_centerlines')
    lakes = load('ne_10m_lakes')
    regions = load('ne_10m_geography_regions_polys')
    marine = load('ne_10m_geography_marine_polys')

    out = {'source': 'Natural Earth (public domain), simplified; see tool/make_china_map.py',
           'size': [WIDTH, HEIGHT], 'regions': {}, 'rivers': {}, 'lakes': {}, 'areas': {}, 'seas': {},
           'points': {}, 'approx': sorted(APPROX), 'neighbours': [], 'china': []}

    parts = {}
    for f in admin1:
        p = f['properties']
        pid = PROVINCES.get(p['iso_3166_2']) or COUNTRY_AS_PROVINCE.get(p['adm0_a3'])
        if pid:
            parts.setdefault(pid, []).append(shape(f['geometry']))
    missing = set(PROVINCES.values()) | set(COUNTRY_AS_PROVINCE.values())
    for pid, geoms in parts.items():
        # Tiny divisions (Macau, Hong Kong) keep their shape, simplified less.
        small = pid in ('aomen', 'xianggang')
        out['regions'][pid] = polys(unary_union(geoms).buffer(0), 0.15 if small else 0.5, 0.005 if small else 0.4)
        missing.discard(pid)
    if missing:
        sys.exit(f'provinces not found: {missing}')

    china = unary_union([g for gs in parts.values() for g in gs]).buffer(0)
    out['china'] = polys(china, 0.6, 2)
    near_china = china.buffer(0.6)  # rivers that form the border stay

    for f in countries:
        p = f['properties']
        if p['ADM0_A3'] not in ('CHN', 'TWN', 'HKG', 'MAC'):
            g = shape(f['geometry'])
            if g.intersects(VIEW):
                out['neighbours'] += polys(g, 1.2, 6)

    for rid, names in RIVERS.items():
        segs = [shape(f['geometry']) for f in rivers
                if f['properties'].get('name') in names and f['properties'].get('featurecla') == 'River']
        g = unary_union(segs).intersection(near_china)
        if rid == 'hanjiang':  # the Han River of Korea has the same name
            g = g.intersection(box(105, 29, 115, 35))
        out['rivers'][rid] = lines(g, 0.6)
        if not out['rivers'][rid]:
            sys.exit(f'river not found: {rid}')
    out['rivers']['grand_canal'] = [[v for xy in GRAND_CANAL for v in project(*xy)]]

    for lid, name in LAKES.items():
        gs = [shape(f['geometry']) for f in lakes if f['properties'].get('name') == name]
        if not gs:
            sys.exit(f'lake not found: {lid}')
        out['lakes'][lid] = polys(unary_union(gs), 0.3, 0.05)

    for aid, name in AREAS.items():
        gs = [shape(f['geometry']) for f in regions if f['properties'].get('NAME') == name]
        if not gs:
            sys.exit(f'area not found: {aid}')
        g = unary_union(gs)
        if aid in ('gebi', 'ximalaya', 'aertaishan', 'tianshan', 'dongbeipingyuan'):
            g = g.intersection(china.buffer(0.3))  # only the part in or along China
        out['areas'][aid] = polys(g, 1.0, 3)

    for sid, name in SEAS.items():
        gs = [shape(f['geometry']) for f in marine if f['properties'].get('name') == name]
        if not gs:
            sys.exit(f'sea not found: {sid}')
        out['seas'][sid] = polys(unary_union(gs), 1.5, 4)

    for pid, (lon, lat) in POINTS.items():
        out['points'][pid] = list(project(lon, lat))

    out['anchors'] = anchors(out)

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w', encoding='utf-8') as f:
        json.dump(out, f, ensure_ascii=False, separators=(',', ':'))
    print(f'{OUT}: {os.path.getsize(OUT) // 1024} KB, {len(out["regions"])} regions, {len(out["rivers"])} rivers, '
          f'{len(out["lakes"])} lakes, {len(out["areas"])} areas, {len(out["seas"])} seas, {len(out["points"])} points')


if __name__ == '__main__':
    main()
