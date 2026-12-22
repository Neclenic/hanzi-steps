import 'dart:convert';
import 'dart:math';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/geography/modules.dart';

/// The map of China from assets/geo/china.json (see tool/make_china_map.py), ready to draw.
/// Coordinates are map units: the whole file is [size] wide, y pointing down.
class GeoMapData {
  final Size size;
  final Rect crop; // the part shown: China with a margin
  final Map<String, Path> regions;
  final Map<String, Path> lakes;
  final Map<String, Path> areas;
  final Map<String, Path> seas;
  final Map<String, List<List<Offset>>> rivers;
  final Map<String, Offset> points;

  /// A label and tap point inside each shape, chosen by tool/make_china_map.py so that it is
  /// well inside the shape and away from other places' dots.
  final Map<String, Offset> anchors;
  final Path neighbours;
  final Path china;
  final Set<String> approx;

  GeoMapData._(
    this.size,
    this.crop,
    this.regions,
    this.lakes,
    this.areas,
    this.seas,
    this.rivers,
    this.points,
    this.anchors,
    this.neighbours,
    this.china,
    this.approx,
  );

  static GeoMapData? _cached;

  static Future<GeoMapData> load() async =>
      _cached ??= GeoMapData.fromJson(await rootBundle.loadString('assets/geo/china.json'));

  /// For tests: use this map instead of loading it from the app bundle.
  static void preload(GeoMapData data) => _cached = data;

  factory GeoMapData.fromJson(String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    Path polys(List list) {
      final p = Path()..fillType = PathFillType.evenOdd;
      for (final poly in list) {
        for (final ring in poly as List) {
          final r = (ring as List).cast<num>();
          if (r.length < 6) continue;
          p.moveTo(r[0].toDouble(), r[1].toDouble());
          for (var i = 2; i < r.length; i += 2) {
            p.lineTo(r[i].toDouble(), r[i + 1].toDouble());
          }
          p.close();
        }
      }
      return p;
    }

    Map<String, Path> group(String key) =>
        (j[key] as Map<String, dynamic>).map((id, v) => MapEntry(id, polys(v as List)));
    final rivers = (j['rivers'] as Map<String, dynamic>).map(
      (id, v) => MapEntry(id, [
        for (final line in v as List)
          [
            for (var i = 0; i + 1 < (line as List).length; i += 2)
              Offset((line[i] as num).toDouble(), (line[i + 1] as num).toDouble()),
          ],
      ]),
    );
    Map<String, Offset> offsets(String key) => ((j[key] as Map<String, dynamic>?) ?? const {}).map(
      (id, v) => MapEntry(id, Offset(((v as List)[0] as num).toDouble(), (v[1] as num).toDouble())),
    );
    final points = offsets('points');
    final size = Size(((j['size'] as List)[0] as num).toDouble(), ((j['size'] as List)[1] as num).toDouble());
    final china = polys(j['china'] as List);
    final b = china.getBounds();
    // A little room around China; a bit more on the right and bottom for the seas and Taiwan.
    final crop = Rect.fromLTRB(b.left - 12, b.top - 12, b.right + 30, b.bottom + 40);
    return GeoMapData._(
      size,
      crop,
      group('regions'),
      group('lakes'),
      group('areas'),
      group('seas'),
      rivers,
      points,
      offsets('anchors'),
      polys(j['neighbours'] as List),
      china,
      ((j['approx'] as List?) ?? const []).cast<String>().toSet(),
    );
  }

  /// Whether the map has something to draw for this place.
  bool has(String id) =>
      regions.containsKey(id) ||
      lakes.containsKey(id) ||
      areas.containsKey(id) ||
      seas.containsKey(id) ||
      rivers.containsKey(id) ||
      points.containsKey(id);

  /// Where a place's label or marker goes.
  Offset anchorOf(String id) {
    final kind = geoPlaceById[id]?.kind;
    final pt = points[id];
    // Divisions are labelled in their middle, not at the city dot (except the tiny ones).
    if (pt != null && (kind == null || !kind.isDivision || const {'xianggang', 'aomen'}.contains(id))) return pt;
    final line = rivers[id];
    if (line != null) {
      final longest = line.reduce((a, b) => a.length >= b.length ? a : b);
      return longest[longest.length ~/ 2];
    }
    final anchor = anchors[id];
    if (anchor != null) return anchor;
    final path = regions[id] ?? lakes[id] ?? areas[id] ?? seas[id];
    if (path != null) {
      final c = path.getBounds().center;
      if (path.contains(c)) return c;
      // An odd shape: use the middle of the largest piece's bounds, nudged inside.
      final r = path.getBounds();
      for (var f = 0.1; f < 0.5; f += 0.05) {
        for (final o in [
          Offset(r.width * f, 0),
          Offset(-r.width * f, 0),
          Offset(0, r.height * f),
          Offset(0, -r.height * f),
        ]) {
          if (path.contains(c + o)) return c + o;
        }
      }
      return c;
    }
    return pt ?? Offset.zero;
  }

  /// The place at [p] (map units) among [candidates], or null. Small things win over big ones:
  /// dots, then lakes, rivers, ranges and landforms, provinces, and seas last.
  String? hit(Offset p, Iterable<String> candidates, {double tolerance = 8}) {
    final ids = candidates.toList();
    String? best;
    var bestD = double.infinity;
    for (final id in ids) {
      final kind = geoPlaceById[id]?.kind;
      final pt = points[id];
      final usesDot = pt != null && (kind == null || !kind.isDivision || !regions.containsKey(id) || _small(id));
      if (usesDot) {
        final d = (pt - p).distance;
        if (d < tolerance && d < bestD) {
          best = id;
          bestD = d;
        }
      }
    }
    if (best != null) {
      // A dot wins, unless the tap is inside a shape and nearer that shape's label point
      // (Huashan sits on the Qinling: tapping the Qinling's label selects the Qinling).
      for (final id in ids) {
        final shape = lakes[id] ?? areas[id] ?? regions[id];
        final a = anchors[id];
        if (shape != null && a != null && shape.contains(p) && (a - p).distance < bestD) return id;
      }
      return best;
    }
    for (final id in ids) {
      if (lakes[id]?.contains(p) ?? false) return id;
    }
    for (final id in ids) {
      for (final line in rivers[id] ?? const <List<Offset>>[]) {
        for (var i = 0; i + 1 < line.length; i++) {
          final d = _segmentDistance(p, line[i], line[i + 1]);
          if (d < tolerance * 0.8 && d < bestD) {
            best = id;
            bestD = d;
          }
        }
      }
    }
    if (best != null) return best;
    // Smaller areas first, so the Sichuan Basin wins over the province around it.
    final areaHits = [
      for (final id in ids)
        if (areas[id]?.contains(p) ?? false) id,
    ]..sort((a, b) => _area(areas[a]!).compareTo(_area(areas[b]!)));
    if (areaHits.isNotEmpty) return areaHits.first;
    for (final id in ids) {
      if (regions[id]?.contains(p) ?? false) return id;
    }
    for (final id in ids) {
      if (seas[id]?.contains(p) ?? false) return id;
    }
    return null;
  }

  bool _small(String id) {
    final r = regions[id]!.getBounds();
    return r.width * r.height < 300;
  }

  static double _area(Path p) {
    final r = p.getBounds();
    return r.width * r.height;
  }

  static double _segmentDistance(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final len2 = ab.dx * ab.dx + ab.dy * ab.dy;
    if (len2 == 0) return (p - a).distance;
    final t = (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / len2).clamp(0.0, 1.0);
    return (p - (a + ab * t)).distance;
  }
}

/// How a place is marked on the map.
enum GeoMark { target, right, wrong, selected }

/// The map of China. Zoom with two fingers or the mouse wheel, drag to move.
///
/// [layers] decide what is drawn strongly; [marks] colour places (the question's target, right
/// and wrong answers); [labels] write text at places; [onTap] gets the place tapped among
/// [tappable] (null when the tap hit nothing).
class ChinaMap extends StatefulWidget {
  final GeoMapData data;
  final Set<GeoLayer> layers;
  final Map<String, GeoMark> marks;
  final Map<String, String> labels;
  final Iterable<String> tappable;
  final void Function(String? id)? onTap;
  const ChinaMap({
    super.key,
    required this.data,
    this.layers = const {GeoLayer.provinces},
    this.marks = const {},
    this.labels = const {},
    this.tappable = const [],
    this.onTap,
  });

  @override
  State<ChinaMap> createState() => ChinaMapState();
}

class ChinaMapState extends State<ChinaMap> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  final _view = TransformationController();
  final _paintKey = GlobalKey();

  /// Where a place is on the screen (for tests).
  @visibleForTesting
  Offset? globalOf(String id) {
    final box = _paintKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final crop = widget.data.crop;
    return box.localToGlobal((widget.data.anchorOf(id) - crop.topLeft) * (box.size.width / crop.width));
  }

  /// The place under a point on the screen (e.g. where a name was dropped), among the tappable ones.
  String? placeAtGlobal(Offset global) {
    final box = _paintKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final crop = widget.data.crop;
    final scale = box.size.width / crop.width;
    final local = box.globalToLocal(global);
    if (!(Offset.zero & box.size).contains(local)) return null;
    return widget.data.hit(
      local / scale + crop.topLeft,
      widget.tappable,
      tolerance: 16 / (_view.value.getMaxScaleOnAxis() * scale),
    );
  }

  @override
  void initState() {
    super.initState();
    _updatePulse();
  }

  @override
  void didUpdateWidget(ChinaMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updatePulse();
  }

  /// The pulse only runs while something is marked as the target (a running animation wastes power).
  void _updatePulse() {
    final want = widget.marks.containsValue(GeoMark.target);
    if (want && !_pulse.isAnimating) _pulse.repeat(reverse: true);
    if (!want && _pulse.isAnimating) _pulse.stop();
  }

  @override
  void dispose() {
    _pulse.dispose();
    _view.dispose();
    super.dispose();
  }

  void _zoom(double factor) {
    final m = _view.value.clone();
    final s = (m.getMaxScaleOnAxis() * factor).clamp(1.0, 10.0) / m.getMaxScaleOnAxis();
    final size = context.size ?? Size.zero;
    final c = Offset(size.width / 2, size.height / 2);
    _view.value = Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..scaleByDouble(s, s, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1)
      ..multiply(m);
  }

  @override
  Widget build(BuildContext context) {
    final crop = widget.data.crop;
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(
              color: Color.lerp(scheme.surface, const Color(0xFF4FA3E0), 0.16)!,
              child: InteractiveViewer(
                transformationController: _view,
                minScale: 1,
                maxScale: 10,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: crop.width / crop.height,
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final scale = c.maxWidth / crop.width;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: widget.onTap == null
                              ? null
                              : (d) {
                                  final zoom = _view.value.getMaxScaleOnAxis();
                                  final p = d.localPosition / scale + crop.topLeft;
                                  // A finger is less exact than a mouse.
                                  final reach = d.kind == PointerDeviceKind.mouse ? 16 : 24;
                                  widget.onTap!(widget.data.hit(p, widget.tappable, tolerance: reach / (zoom * scale)));
                                },
                          child: AnimatedBuilder(
                            animation: Listenable.merge([_pulse, _view]),
                            builder: (context, _) => CustomPaint(
                              key: _paintKey,
                              size: Size(c.maxWidth, c.maxHeight),
                              painter: _MapPainter(
                                data: widget.data,
                                layers: widget.layers,
                                marks: widget.marks,
                                labels: widget.labels,
                                pulse: _pulse.value,
                                zoom: _view.value.getMaxScaleOnAxis(),
                                scheme: scheme,
                                // The app's font with its Chinese fallbacks (a painter doesn't get the theme).
                                textStyle: DefaultTextStyle.of(context).style,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Bottom left, where the map shows no place to learn.
          Positioned(
            left: 8,
            bottom: 8,
            child: Row(
              children: [
                _ZoomButton(icon: Icons.add, tooltip: 'Zoom in', onPressed: () => _zoom(1.6)),
                const SizedBox(width: 6),
                _ZoomButton(icon: Icons.remove, tooltip: 'Zoom out', onPressed: () => _zoom(1 / 1.6)),
                const SizedBox(width: 6),
                _ZoomButton(
                  icon: Icons.fit_screen,
                  tooltip: 'Whole map',
                  onPressed: () => _view.value = Matrix4.identity(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  const _ZoomButton({required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    visualDensity: VisualDensity.compact,
    tooltip: tooltip,
    icon: Icon(icon, size: 20),
    onPressed: onPressed,
  );
}

class _MapPainter extends CustomPainter {
  final GeoMapData data;
  final Set<GeoLayer> layers;
  final Map<String, GeoMark> marks;
  final Map<String, String> labels;
  final double pulse;
  final double zoom;
  final ColorScheme scheme;
  final TextStyle textStyle;
  _MapPainter({
    required this.data,
    required this.layers,
    required this.marks,
    required this.labels,
    required this.pulse,
    required this.zoom,
    required this.scheme,
    required this.textStyle,
  });

  static const _river = Color(0xFF2F7FD3);
  static const _lake = Color(0xFF6BAEE8);
  static const _target = Color(0xFFF59E0B);
  static const _right = Color(0xFF2E9E5B);
  static const _wrong = Color(0xFFD7263D);
  static const _selected = Color(0xFF7C3AED);

  Color _markColor(GeoMark m) => switch (m) {
    GeoMark.target => _target,
    GeoMark.right => _right,
    GeoMark.wrong => _wrong,
    GeoMark.selected => _selected,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final crop = data.crop;
    final k = size.width / crop.width; // screen pixels per map unit
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(k);
    canvas.translate(-crop.left, -crop.top);
    // Lines keep about the same width on screen however far you zoom in.
    final px = 1 / k / zoom;

    final dark = scheme.brightness == Brightness.dark;
    final land = dark ? const Color(0xFF2B2A27) : const Color(0xFFFFFBF2);
    final other = dark ? const Color(0xFF232323) : const Color(0xFFECEBE6);
    final border = dark ? const Color(0xFF6B655C) : const Color(0xFFA89C8C);

    canvas.drawPath(data.neighbours, Paint()..color = other);
    canvas.drawPath(data.neighbours, _stroke(border.withValues(alpha: 0.5), px * 0.8));

    // Seas: tinted only when the seas layer is on.
    if (layers.contains(GeoLayer.seas)) {
      for (final p in data.seas.values) {
        canvas.drawPath(p, Paint()..color = const Color(0xFF2F7FD3).withValues(alpha: 0.10));
      }
    }

    final autonomous = layers.contains(GeoLayer.autonomous);
    for (final e in data.regions.entries) {
      final kind = geoPlaceById[e.key]?.kind;
      var fill = land;
      if (autonomous && kind == GeoKind.autonomousRegion) fill = Color.lerp(land, const Color(0xFFB45309), 0.22)!;
      canvas.drawPath(e.value, Paint()..color = fill);
    }

    // Mountain ranges and landforms as soft tints.
    final mountains = layers.contains(GeoLayer.mountains);
    final landforms = layers.contains(GeoLayer.landforms);
    for (final e in data.areas.entries) {
      final kind = geoPlaceById[e.key]?.kind;
      final isRange = kind == GeoKind.mountain;
      if (isRange ? !mountains : !landforms) continue;
      final c = isRange ? const Color(0xFF8B5E34) : const Color(0xFFCA8A04);
      canvas.drawPath(e.value, Paint()..color = c.withValues(alpha: isRange ? 0.20 : 0.14));
      canvas.drawPath(e.value, _stroke(c.withValues(alpha: 0.45), px * 0.8));
    }

    for (final p in data.regions.values) {
      canvas.drawPath(p, _stroke(border, px * (layers.contains(GeoLayer.provinces) ? 1.0 : 0.6)));
    }
    canvas.drawPath(data.china, _stroke(border.withValues(alpha: 0.9), px * 1.6));

    // Water is always drawn (it helps to find your way), strongly when its layer is on.
    final water = layers.contains(GeoLayer.water);
    for (final e in data.rivers.entries) {
      final main = e.key == 'changjiang' || e.key == 'huanghe';
      final w = px * (water ? (main ? 2.2 : 1.5) : (main ? 1.2 : 0.7));
      final paint = _stroke(_river.withValues(alpha: water ? 0.95 : 0.55), w)..strokeCap = StrokeCap.round;
      if (e.key == 'grand_canal') paint.color = _river.withValues(alpha: water ? 0.8 : 0.0);
      _drawLines(canvas, e.value, paint, dashed: e.key == 'grand_canal', px: px);
    }
    for (final p in data.lakes.values) {
      canvas.drawPath(p, Paint()..color = _lake);
    }

    // Dots: capitals and peaks when their layer is on.
    final capitals = layers.contains(GeoLayer.capitals);
    for (final e in data.points.entries) {
      final kind = geoPlaceById[e.key]?.kind;
      if (kind == GeoKind.capital && capitals) {
        _dot(canvas, e.value, px * 3.2, dark ? Colors.white70 : const Color(0xFF374151));
      } else if (kind == GeoKind.peak && mountains) {
        _triangle(canvas, e.value, px * 5, const Color(0xFF8B5E34));
      } else if (kind == GeoKind.municipality && (capitals || layers.contains(GeoLayer.provinces))) {
        _dot(canvas, e.value, px * 2.6, dark ? Colors.white54 : const Color(0xFF6B7280));
      }
    }

    // Marks on top.
    for (final e in marks.entries) {
      final c = _markColor(e.value);
      final glow = e.value == GeoMark.target ? 0.35 + 0.45 * pulse : 0.55;
      _drawPlace(canvas, e.key, c, glow, px);
    }

    for (final e in labels.entries) {
      _label(canvas, data.anchorOf(e.key), e.value, px, marks[e.key]);
    }
    canvas.restore();
  }

  void _drawPlace(Canvas canvas, String id, Color c, double strength, double px) {
    final kind = geoPlaceById[id]?.kind;
    var region = data.regions[id] ?? data.lakes[id] ?? data.areas[id] ?? data.seas[id];
    if (region != null && region.getBounds().isEmpty) region = null; // too small to have kept a shape
    final usesDot = data.points.containsKey(id) && (region == null || kind == GeoKind.capital || kind == GeoKind.peak);
    if (region != null && !usesDot) {
      canvas.drawPath(region, Paint()..color = c.withValues(alpha: 0.25 + 0.35 * strength));
      canvas.drawPath(region, _stroke(c, px * 2.2));
      // Tiny regions get a ring so they can be seen without zooming.
      final b = region.getBounds();
      if (b.width * b.height < 300) {
        canvas.drawCircle(b.center, px * (12 + 6 * strength), _stroke(c, px * 2.4));
      }
    }
    final lines = data.rivers[id];
    if (lines != null) {
      _drawLines(
        canvas,
        lines,
        _stroke(c.withValues(alpha: 0.35), px * (7 + 5 * strength))..strokeCap = StrokeCap.round,
      );
      _drawLines(canvas, lines, _stroke(c, px * 3)..strokeCap = StrokeCap.round);
    }
    if (usesDot || (region == null && lines == null)) {
      final p = data.points[id];
      if (p != null) {
        canvas.drawCircle(p, px * (10 + 8 * strength), Paint()..color = c.withValues(alpha: 0.25));
        canvas.drawCircle(p, px * 5, Paint()..color = c);
        canvas.drawCircle(p, px * 5, _stroke(Colors.white, px * 1.5));
      }
    }
  }

  void _drawLines(Canvas canvas, List<List<Offset>> lines, Paint paint, {bool dashed = false, double px = 1}) {
    for (final line in lines) {
      if (!dashed) {
        final path = Path()..moveTo(line.first.dx, line.first.dy);
        for (final o in line.skip(1)) {
          path.lineTo(o.dx, o.dy);
        }
        canvas.drawPath(path, paint);
        continue;
      }
      // Dashes for the canal, so it doesn't look like a river.
      final dash = px * 6, gap = px * 4;
      for (var i = 0; i + 1 < line.length; i++) {
        final a = line[i], b = line[i + 1];
        final len = (b - a).distance;
        final dir = (b - a) / len;
        for (var t = 0.0; t < len; t += dash + gap) {
          canvas.drawLine(a + dir * t, a + dir * min(t + dash, len), paint);
        }
      }
    }
  }

  void _dot(Canvas canvas, Offset p, double r, Color c) {
    canvas.drawCircle(p, r, Paint()..color = c);
    canvas.drawCircle(p, r, _stroke(Colors.white, r * 0.45));
  }

  void _triangle(Canvas canvas, Offset p, double s, Color c) {
    final path = Path()
      ..moveTo(p.dx, p.dy - s)
      ..lineTo(p.dx + s * 0.9, p.dy + s * 0.6)
      ..lineTo(p.dx - s * 0.9, p.dy + s * 0.6)
      ..close();
    canvas.drawPath(path, Paint()..color = c);
  }

  void _label(Canvas canvas, Offset at, String text, double px, GeoMark? mark) {
    final color = mark == null
        ? (scheme.brightness == Brightness.dark ? Colors.white : Colors.black87)
        : _markColor(mark);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: textStyle.copyWith(fontSize: 13 * px, color: color, fontWeight: FontWeight.w700, height: 1.1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final r = Rect.fromCenter(center: at, width: tp.width + 8 * px, height: tp.height + 4 * px);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, Radius.circular(4 * px)),
      Paint()..color = scheme.surface.withValues(alpha: 0.85),
    );
    tp.paint(canvas, r.topLeft + Offset(4 * px, 2 * px));
  }

  Paint _stroke(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeJoin = StrokeJoin.round
    ..color = c;

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.pulse != pulse ||
      old.zoom != zoom ||
      old.marks != marks ||
      old.labels != labels ||
      old.layers != layers ||
      old.scheme != scheme;
}
