import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/geography/modules.dart';
import '../logic/geography.dart';
import '../logic/progress.dart';
import '../logic/settings.dart';
import '../logic/speech.dart';
import '../widgets/anim.dart';
import '../widgets/china_map.dart';
import '../widgets/hanzi_answer.dart';
import '../widgets/quiz_parts.dart';
import 'geography_screen.dart' show GeoSplitLayout;

const _roundSize = 10;

/// One question to answer in Chinese.
class _Question {
  final String item; // progress key
  final String prompt;
  final String? sub;
  final GeoAnswer answer;
  final String? place; // shown on the map
  final String explain;
  const _Question(this.item, this.prompt, this.sub, this.answer, this.place, this.explain);
}

/// The question, the answer box, and after answering: right or wrong, the answer and a note.
class _QuestionPanel extends StatefulWidget {
  final _Question q;
  final int index;
  final int total;
  final ValueChanged<bool> onAnswered;
  final VoidCallback onNext;

  /// Shown under the feedback, e.g. a small map for question cards.
  final Widget? afterAnswer;
  const _QuestionPanel({
    super.key,
    required this.q,
    required this.index,
    required this.total,
    required this.onAnswered,
    required this.onNext,
    this.afterAnswer,
  });

  @override
  State<_QuestionPanel> createState() => _QuestionPanelState();
}

class _QuestionPanelState extends State<_QuestionPanel> {
  HanziAnswerResult? _result;

  void _answered(HanziAnswerResult r) {
    setState(() => _result = r);
    widget.onAnswered(r.right);
    Speech.instance.say(widget.q.answer.hanzi);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final q = widget.q;
    final r = _result;
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(value: (widget.index + (r == null ? 0 : 1)) / widget.total),
          const SizedBox(height: 12),
          Text(q.prompt, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          if (q.sub != null) ...[
            const SizedBox(height: 4),
            Text(q.sub!, style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
          if (Settings.instance.geoPinyinHint && r == null) ...[
            const SizedBox(height: 4),
            Text(
              'Hint: ${q.answer.pinyin}',
              style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 16),
          if (r == null)
            HanziAnswerBox(key: ValueKey(q.item), answer: q.answer, onAnswered: _answered)
          else
            FadeSlideIn(
              from: const Offset(0, 0.3),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: (r.right ? quizGreen : quizRed).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(r.right ? Icons.check_circle : Icons.cancel, color: r.right ? quizGreen : quizRed),
                        const SizedBox(width: 8),
                        Text(
                          r.right ? 'Right!' : 'Not quite',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: r.right ? quizGreen : quizRed,
                          ),
                        ),
                      ],
                    ),
                    if (r.message != null) ...[const SizedBox(height: 4), Text(r.message!)],
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Text(
                            q.answer.hanzi,
                            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.volume_up),
                          tooltip: 'Listen',
                          onPressed: () => Speech.instance.say(q.answer.hanzi),
                        ),
                      ],
                    ),
                    Text(
                      q.answer.pinyin,
                      style: TextStyle(fontSize: 18, color: scheme.primary, fontWeight: FontWeight.w600),
                    ),
                    Text(q.answer.english),
                    const SizedBox(height: 8),
                    Text(q.explain),
                  ],
                ),
              ),
            ),
          if (r != null && widget.afterAnswer != null) ...[const SizedBox(height: 12), widget.afterAnswer!],
          if (r != null) ...[
            const SizedBox(height: 16),
            FilledButton(
              autofocus: true,
              style: FilledButton.styleFrom(
                backgroundColor: r.right ? quizGreen : quizRed,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: widget.onNext,
              child: Text(widget.index + 1 < widget.total ? 'CONTINUE' : 'FINISH'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shared round logic: questions one after another, then the results.
mixin _Round<T extends StatefulWidget> on State<T> {
  late List<_Question> qs = buildQuestions();
  int i = 0;
  int right = 0;
  bool done = false;
  int xp = 0;
  bool _recorded = false;

  Progress get progress;
  List<_Question> buildQuestions();

  Future<void> answered(bool ok) async {
    if (_recorded) return;
    _recorded = true;
    if (ok) setState(() => right++);
    await progress.recordGeo(qs[i].item, ok);
  }

  Future<void> next() async {
    if (i + 1 < qs.length) {
      setState(() {
        i++;
        _recorded = false;
      });
      return;
    }
    xp = 5 + right;
    await progress.addXp(xp);
    if (mounted) setState(() => done = true);
  }

  void again() => setState(() {
    qs = buildQuestions();
    i = 0;
    right = 0;
    done = false;
    _recorded = false;
  });
}

/// Identify & write: a place lights up on the map; answer with its Chinese name.
class GeoIdentifyScreen extends StatefulWidget {
  final Progress progress;
  final Set<GeoLayer> layers;
  const GeoIdentifyScreen({super.key, required this.progress, required this.layers});

  @override
  State<GeoIdentifyScreen> createState() => _GeoIdentifyScreenState();
}

class _GeoIdentifyScreenState extends State<GeoIdentifyScreen> with _Round {
  GeoMapData? _map;

  @override
  Progress get progress => widget.progress;

  @override
  void initState() {
    super.initState();
    GeoMapData.load().then((m) {
      if (mounted) setState(() => _map = m);
    });
  }

  @override
  List<_Question> buildQuestions() {
    final places = placesIn(widget.layers);
    return [
      for (final p in pickGeoItems(places, (p) => geoPlaceItem(p.id), widget.progress, n: _roundSize))
        _Question(
          geoPlaceItem(p.id),
          'What is the ${p.kind.english.toLowerCase()} lit up on the map?',
          '${p.kind.hanzi}${Settings.instance.geoEnglishHint ? ' · ${p.english}' : ''}',
          GeoAnswer.place(p),
          p.id,
          p.note,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final map = _map;
    return Scaffold(
      appBar: AppBar(title: const Text('Identify & write')),
      body: done
          ? RoundResults(title: 'Map round done!', right: right, total: qs.length, xp: xp, onAgain: again)
          : map == null || qs.isEmpty
          ? Center(
              child: qs.isEmpty
                  ? const Text('Nothing to practise in these layers.')
                  : const CircularProgressIndicator(),
            )
          : GeoSplitLayout(
              panelWidth: 420,
              map: ChinaMap(data: map, layers: widget.layers, marks: {qs[i].place!: GeoMark.target}),
              panel: _QuestionPanel(
                key: ValueKey('q$i-${qs[i].item}'),
                q: qs[i],
                index: i,
                total: qs.length,
                onAnswered: answered,
                onNext: next,
              ),
            ),
    );
  }
}

/// Questions in English from one course module, answered in Chinese.
class GeoCardsScreen extends StatefulWidget {
  final Progress progress;
  final GeoModule module;
  const GeoCardsScreen({super.key, required this.progress, required this.module});

  @override
  State<GeoCardsScreen> createState() => _GeoCardsScreenState();
}

class _GeoCardsScreenState extends State<GeoCardsScreen> with _Round {
  GeoMapData? _map;

  @override
  Progress get progress => widget.progress;

  @override
  void initState() {
    super.initState();
    GeoMapData.load().then((m) {
      if (mounted) setState(() => _map = m);
    });
  }

  @override
  List<_Question> buildQuestions() => [
    for (final c in pickGeoItems(widget.module.cards, (c) => geoCardItem(c.id), widget.progress, n: _roundSize))
      _Question(geoCardItem(c.id), c.question, null, GeoAnswer.card(c), c.place, c.explain),
  ];

  @override
  Widget build(BuildContext context) {
    final q = done || qs.isEmpty ? null : qs[i];
    final map = _map;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.module.number}. ${widget.module.english}')),
      body: done
          ? RoundResults(title: 'Round done!', right: right, total: qs.length, xp: xp, onAgain: again)
          : q == null
          ? const Center(child: Text('No questions in this topic yet.'))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: _QuestionPanel(
                  key: ValueKey('q$i-${q.item}'),
                  q: q,
                  index: i,
                  total: qs.length,
                  onAnswered: answered,
                  onNext: next,
                  // After answering, a place is shown on the map.
                  afterAnswer: q.place != null && map != null && map.has(q.place!)
                      ? SizedBox(
                          height: 260,
                          child: ChinaMap(
                            data: map,
                            layers: _layersFor(geoPlaceById[q.place!]!.kind),
                            marks: {q.place!: GeoMark.right},
                          ),
                        )
                      : null,
                ),
              ),
            ),
    );
  }

  static Set<GeoLayer> _layersFor(GeoKind k) => {
    for (final l in GeoLayer.values)
      if (l.contains(k)) l,
  };
}

/// Label the map: put each name where it belongs. Drag a name onto the map, or tap a name and
/// then its place. The first try counts.
class GeoLabelScreen extends StatefulWidget {
  final Progress progress;
  final Set<GeoLayer> layers;
  const GeoLabelScreen({super.key, required this.progress, required this.layers});

  @override
  State<GeoLabelScreen> createState() => _GeoLabelScreenState();
}

class _GeoLabelScreenState extends State<GeoLabelScreen> {
  static const _perRound = 6;
  GeoMapData? _map;
  final _mapKey = GlobalKey<ChinaMapState>();
  List<GeoPlace> _round = [];

  /// The places of this round (for tests).
  @visibleForTesting
  List<GeoPlace> get round => _round;
  final Map<String, bool> _placed = {}; // id → right on the first try
  final Set<String> _missed = {}; // tried and missed at least once
  String? _selected;
  String? _wrongAt; // flashes red for a moment
  Timer? _flash;
  bool _done = false;
  int _xp = 0;

  @override
  void initState() {
    super.initState();
    GeoMapData.load().then((m) {
      if (!mounted) return;
      setState(() {
        _map = m;
        _newRound();
      });
    });
  }

  @override
  void dispose() {
    _flash?.cancel();
    super.dispose();
  }

  void _newRound() {
    final map = _map!;
    final pool = [
      for (final p in placesIn(widget.layers))
        if (map.has(p.id)) p,
    ];
    _round = pickGeoItems(pool, (p) => geoPlaceItem(p.id), widget.progress, n: _perRound)..shuffle(Random());
    _placed.clear();
    _missed.clear();
    _selected = null;
    _done = false;
  }

  Future<void> _tryPlace(String name, String? hitId) async {
    if (hitId == null || _placed.containsKey(name)) return;
    if (hitId == name) {
      final first = !_missed.contains(name);
      setState(() {
        _placed[name] = first;
        _selected = null;
      });
      await widget.progress.recordGeo(geoPlaceItem(name), first);
      if (_placed.length == _round.length) {
        final right = _placed.values.where((x) => x).length;
        _xp = 5 + right;
        await widget.progress.addXp(_xp);
        if (mounted) setState(() => _done = true);
      }
    } else {
      _flash?.cancel();
      setState(() {
        _missed.add(name);
        _wrongAt = hitId;
      });
      _flash = Timer(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _wrongAt = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final map = _map;
    final scheme = Theme.of(context).colorScheme;
    final right = _placed.values.where((x) => x).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Label the map')),
      body: map == null
          ? const Center(child: CircularProgressIndicator())
          : _done
          ? RoundResults(
              title: 'Map labelled!',
              right: right,
              total: _round.length,
              xp: _xp,
              note: 'Only names placed right on the first try count.',
              onAgain: () => setState(_newRound),
            )
          : GeoSplitLayout(
              panelWidth: 340,
              map: DragTarget<String>(
                onAcceptWithDetails: (d) => _tryPlace(d.data, _mapKey.currentState?.placeAtGlobal(d.offset)),
                builder: (context, candidates, _) => ChinaMap(
                  key: _mapKey,
                  data: map,
                  layers: widget.layers,
                  // Every place of these layers can be tapped, so a wrong guess is shown as wrong.
                  tappable: [
                    for (final p in placesIn(widget.layers))
                      if (map.has(p.id)) p.id,
                  ],
                  marks: {
                    for (final e in _placed.entries) e.key: e.value ? GeoMark.right : GeoMark.wrong,
                    if (_wrongAt != null && !_placed.containsKey(_wrongAt)) _wrongAt!: GeoMark.wrong,
                  },
                  labels: {for (final id in _placed.keys) id: geoPlaceById[id]!.hanzi},
                  onTap: (id) {
                    final sel = _selected;
                    if (sel != null) _tryPlace(sel, id);
                  },
                ),
              ),
              panel: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Drag each name onto the map, or tap a name and then its place.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_placed.length} of ${_round.length} placed',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final p in _round)
                        if (!_placed.containsKey(p.id)) _nameChip(p, scheme),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _nameChip(GeoPlace p, ColorScheme scheme) {
    final selected = _selected == p.id;
    final showPinyin = Settings.instance.geoPinyinHint;
    final chip = Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? scheme.primary : (_missed.contains(p.id) ? quizRed : Colors.transparent),
          width: 2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _selected = selected ? null : p.id),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(p.hanzi, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              if (showPinyin) Text(p.pinyin, style: TextStyle(fontSize: 12, color: scheme.primary)),
            ],
          ),
        ),
      ),
    );
    return Draggable<String>(
      data: p.id,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        color: Colors.transparent,
        child: FractionalTranslation(
          translation: const Offset(-0.5, -1.2),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(10)),
            child: Text(
              p.hanzi,
              style: TextStyle(fontSize: 20, color: scheme.onPrimary, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: chip),
      child: chip,
    );
  }
}
