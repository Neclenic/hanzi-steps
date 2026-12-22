import 'package:flutter/material.dart';

import '../data/geography/modules.dart';
import '../logic/geography.dart';
import '../logic/progress.dart';
import '../logic/settings.dart';
import '../logic/speech.dart';
import '../widgets/anim.dart';
import '../widgets/china_map.dart';
import '../widgets/hanzi_text.dart';
import '../widgets/page_padding.dart';
import 'geography_quiz_screens.dart';

/// Geography of China: map practice (explore, identify & write, label the map) and the course's
/// 12 modules of English questions answered in Chinese.
class GeographyScreen extends StatefulWidget {
  final Progress progress;
  const GeographyScreen({super.key, required this.progress});

  @override
  State<GeographyScreen> createState() => _GeographyScreenState();
}

class _GeographyScreenState extends State<GeographyScreen> {
  Set<GeoLayer> _layers = {GeoLayer.provinces};

  void _push(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

  List<GeoPlace> get _places => placesIn(_layers);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: Listenable.merge([widget.progress, Settings.instance]),
      builder: (context, _) {
        final places = _places;
        final learned = places.where((p) => widget.progress.geoLearned(geoPlaceItem(p.id))).length;
        final due = places.where((p) => widget.progress.geoDue(geoPlaceItem(p.id))).length;
        return Scaffold(
          appBar: AppBar(title: const Text('Geography of China 中国地理')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: pagePadding(context, const EdgeInsets.all(16)),
                children: [
                  FadeSlideIn(
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.map, color: scheme.primary),
                                const SizedBox(width: 8),
                                const Text('The map', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                const Spacer(),
                                Text(
                                  '$learned of ${places.length} learned${due > 0 ? ' · $due due' : ''}',
                                  style: TextStyle(color: scheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('Pick what to study:', style: TextStyle(color: scheme.onSurfaceVariant)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final l in GeoLayer.values)
                                  FilterChip(
                                    label: Text('${l.english} ${l.hanzi}'),
                                    selected: _layers.contains(l),
                                    onSelected: (on) => setState(() {
                                      final next = {..._layers};
                                      on ? next.add(l) : next.remove(l);
                                      if (next.isNotEmpty) _layers = next;
                                    }),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: () => _push(GeoExploreScreen(layers: _layers)),
                                  icon: const Icon(Icons.travel_explore),
                                  label: const Text('Explore'),
                                ),
                                FilledButton.icon(
                                  onPressed: () => _push(GeoIdentifyScreen(progress: widget.progress, layers: _layers)),
                                  icon: const Icon(Icons.edit),
                                  label: const Text('Identify & write'),
                                ),
                                FilledButton.icon(
                                  onPressed: () => _push(GeoLabelScreen(progress: widget.progress, layers: _layers)),
                                  icon: const Icon(Icons.label),
                                  label: const Text('Label the map'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Explore: tap any place to learn its name. Identify & write: a place lights up, '
                              'you answer in Chinese. Label the map: put the names in the right places.',
                              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 40),
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: const Text('Pinyin hint'),
                            subtitle: const Text('Show the pinyin of the answer before you answer'),
                            value: Settings.instance.geoPinyinHint,
                            onChanged: (v) => Settings.instance.geoPinyinHint = v,
                          ),
                          SwitchListTile(
                            title: const Text('English hint'),
                            subtitle: const Text('Show the English name of the place on the map'),
                            value: Settings.instance.geoEnglishHint,
                            onChanged: (v) => Settings.instance.geoEnglishHint = v,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Course topics', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Questions in English, answered in Chinese.', style: TextStyle(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  for (final (i, m) in geoModules.indexed)
                    FadeSlideIn(
                      delay: Duration(milliseconds: 60 + 20 * i),
                      child: _ModuleTile(
                        module: m,
                        progress: widget.progress,
                        onOpen: () => _push(GeoCardsScreen(progress: widget.progress, module: m)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ModuleTile extends StatelessWidget {
  final GeoModule module;
  final Progress progress;
  final VoidCallback onOpen;
  const _ModuleTile({required this.module, required this.progress, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final n = module.cards.length;
    final learned = module.cards.where((c) => progress.geoLearned(geoCardItem(c.id))).length;
    final due = module.cards.where((c) => progress.geoDue(geoCardItem(c.id))).length;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        enabled: n > 0,
        leading: CircleAvatar(
          backgroundColor: n > 0 ? scheme.primaryContainer : scheme.surfaceContainerHighest,
          child: Text('${module.number}', style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        title: Text('${module.english}  ${module.hanzi}'),
        subtitle: Text(
          n == 0
              ? 'Coming soon · ${module.about}'
              : '$learned of $n learned${due > 0 ? ' · $due due' : ''} · ${module.about}',
        ),
        trailing: n > 0 ? const Icon(Icons.chevron_right) : null,
        onTap: n > 0 ? onOpen : null,
      ),
    );
  }
}

/// Tap any place on the map to see its name, pinyin and a study note.
class GeoExploreScreen extends StatefulWidget {
  final Set<GeoLayer> layers;
  const GeoExploreScreen({super.key, required this.layers});

  @override
  State<GeoExploreScreen> createState() => _GeoExploreScreenState();
}

class _GeoExploreScreenState extends State<GeoExploreScreen> {
  GeoMapData? _map;
  String? _selected;
  bool _names = false;

  @override
  void initState() {
    super.initState();
    GeoMapData.load().then((m) {
      if (mounted) setState(() => _map = m);
    });
  }

  @override
  Widget build(BuildContext context) {
    final map = _map;
    final places = [
      for (final p in placesIn(widget.layers))
        if (map?.has(p.id) ?? true) p,
    ];
    final sel = _selected == null ? null : geoPlaceById[_selected];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore the map'),
        actions: [
          Row(
            children: [
              const Text('Names'),
              Switch(value: _names, onChanged: (v) => setState(() => _names = v)),
            ],
          ),
        ],
      ),
      body: map == null
          ? const Center(child: CircularProgressIndicator())
          : GeoSplitLayout(
              map: ChinaMap(
                data: map,
                layers: widget.layers,
                tappable: places.map((p) => p.id),
                marks: {?_selected: GeoMark.selected},
                labels: _names ? {for (final p in places) p.id: p.hanzi} : const {},
                onTap: (id) => setState(() => _selected = id),
              ),
              panel: sel == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Tap a place on the map.',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      ),
                    )
                  : GeoPlaceCard(place: sel, approx: map.approx.contains(sel.id)),
            ),
    );
  }
}

/// A place's name, pinyin, English, details and study note, with a button to hear it.
class GeoPlaceCard extends StatelessWidget {
  final GeoPlace place;
  final bool approx;
  const GeoPlaceCard({super.key, required this.place, this.approx = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = place;
    final capital = p.capitalOf == null ? null : geoPlaceById[p.capitalOf!];
    return ListView(
      padding: pagePadding(context, const EdgeInsets.all(16)),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Text(p.hanzi, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.volume_up),
              tooltip: 'Listen',
              onPressed: () => Speech.instance.say(p.hanzi),
            ),
          ],
        ),
        Text(
          p.pinyin,
          style: TextStyle(fontSize: 20, color: scheme.primary, fontWeight: FontWeight.w600),
        ),
        Text(p.english, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Chip(label: Text('${p.kind.english} ${p.kind.hanzi}'), visualDensity: VisualDensity.compact),
            if (p.short != null) Chip(label: Text('简称 ${p.short}'), visualDensity: VisualDensity.compact),
            if (capital != null)
              Chip(
                label: Text(
                  p.kind == GeoKind.capital
                      ? 'Capital of ${capital.hanzi}'
                      : 'Capital ${capital.hanzi} ${capital.pinyin}',
                ),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        if (p.full != null) ...[
          const SizedBox(height: 8),
          Text('Full name: ${p.full}', style: TextStyle(color: scheme.onSurfaceVariant)),
        ],
        const SizedBox(height: 8),
        HanziText(p.note),
        if (approx) ...[
          const SizedBox(height: 8),
          Text(
            'Its position on this map is approximate.',
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

/// The map beside a side panel on wide screens, above it on narrow ones.
class GeoSplitLayout extends StatelessWidget {
  final Widget map;
  final Widget panel;
  final double panelWidth;
  const GeoSplitLayout({super.key, required this.map, required this.panel, this.panelWidth = 380});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      if (c.maxWidth >= 820) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(padding: const EdgeInsets.all(12), child: map),
            ),
            SizedBox(width: panelWidth, child: panel),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: (c.maxHeight * 0.45).clamp(220.0, 420.0),
            child: Padding(padding: const EdgeInsets.all(8), child: map),
          ),
          Expanded(child: panel),
        ],
      );
    },
  );
}
