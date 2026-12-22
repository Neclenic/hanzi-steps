import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/geography/modules.dart';
import '../logic/daily_review.dart';
import '../logic/exercises.dart';
import '../logic/geography.dart';
import '../logic/progress.dart';
import '../logic/speech.dart';
import '../widgets/anim.dart';
import '../widgets/china_map.dart';
import '../widgets/choice_view.dart';
import '../widgets/geo_question.dart';
import '../widgets/quiz_parts.dart';
import 'geography_screen.dart' show GeoSplitLayout;

/// The daily review: everything that is due today in one go, words, textbook characters and
/// geography mixed. A card you miss comes back at the end until you get it right. Every answer is
/// saved straight away, so you can stop at any point.
class DailyReviewScreen extends StatefulWidget {
  final Progress progress;
  const DailyReviewScreen({super.key, required this.progress});

  @override
  State<DailyReviewScreen> createState() => DailyReviewScreenState();
}

class DailyReviewScreenState extends State<DailyReviewScreen> {
  late List<ReviewItem> _queue;
  late int _cards; // different cards in this round
  int _i = 0;
  int? _selected;
  bool _checked = false;
  bool _wasRight = false;
  int _right = 0; // right on the first try
  bool _done = false;
  int _xp = 0;
  GeoMapData? _map;

  /// The card on the screen (for tests).
  @visibleForTesting
  ReviewItem get current => _queue[_i];

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _queue = dailyReview(widget.progress, withAudio: Speech.instance.available.value);
    _cards = _queue.length;
    _i = 0;
    _selected = null;
    _checked = false;
    _right = 0;
    _done = false;
    if (_map == null && _queue.any((q) => q is GeoReview)) {
      GeoMapData.load().then((m) {
        if (mounted) setState(() => _map = m);
      });
    }
    _autoPlay();
  }

  ChoiceStep? get _step => switch (_queue[_i]) {
        WordReview(:final step) || TextbookReview(:final step) => step,
        GeoReview() => null,
      };

  /// Is this another try at a card missed earlier in the round?
  bool get _again => _i >= _cards;

  void _autoPlay() {
    if (_queue.isEmpty) return;
    final text = _step?.speak;
    if (text == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_done) Speech.instance.say(text);
    });
  }

  Future<void> _answered(bool right) async {
    final card = _queue[_i], again = _again;
    setState(() {
      _checked = true;
      _wasRight = right;
      if (right && !again) _right++;
      if (!right) _queue.add(card); // ask it again at the end
    });
    await widget.progress.recordReview(
      switch (card) { WordReview() => 'word', TextbookReview() => 'tb', GeoReview() => 'geo' },
      card.item,
      right,
      again: again,
    );
  }

  void _select(int i) {
    final step = _step;
    if (step == null || _checked || i >= step.options.length) return;
    setState(() => _selected = i);
    if (step.options[i].speak case final audio?) Speech.instance.say(audio);
  }

  void _press() {
    final step = _step;
    if (_done || step == null) return;
    if (_checked) {
      _next();
      return;
    }
    if (_selected == null) return;
    _answered(_selected == step.correct);
    final audio = step.options[step.correct].speak ?? step.speak ?? _queue[_i].item;
    Speech.instance.say(audio);
  }

  Future<void> _next() async {
    if (_i + 1 >= _queue.length) {
      _xp = 5 + _right;
      await widget.progress.finishReview(_xp);
      if (mounted) setState(() => _done = true);
      return;
    }
    setState(() {
      _i++;
      _selected = null;
      _checked = false;
    });
    _autoPlay();
  }

  /// Leaving early keeps the answers and gives the XP earned so far.
  Future<void> _leave() async {
    if (!_done && _right > 0) {
      _done = true;
      await widget.progress.finishReview(_right, whole: false);
    }
    if (mounted) Navigator.pop(context);
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent || _queue.isEmpty) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.escape) {
      _leave();
      return KeyEventResult.handled;
    }
    if (_done || _step == null) return KeyEventResult.ignored; // geography has its own answer box
    if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter || k == LogicalKeyboardKey.space) {
      _press();
      return KeyEventResult.handled;
    }
    if (int.tryParse(e.character ?? '') case final n? when n >= 1) {
      _select(n - 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final counted = _again ? 'the ones you missed' : '${_i + 1} of $_cards';
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: Scaffold(
          appBar: AppBar(
            title: Text(_done || _queue.isEmpty ? 'Daily review' : 'Daily review · $counted'),
            bottom: _done || _queue.isEmpty
                ? null
                : PreferredSize(
                    preferredSize: const Size.fromHeight(6),
                    child: AnimatedBar(value: _i / _queue.length, color: quizGreen, height: 6),
                  ),
          ),
          body: _queue.isEmpty
              ? const Center(child: Text('Nothing is due today. 太好了!'))
              : _done
                  ? _results()
                  : switch (_queue[_i]) {
                      WordReview(:final step) || TextbookReview(:final step) => _choice(step),
                      GeoReview(:final question) => _geo(question),
                    },
        ),
      ),
    );
  }

  Widget _results() {
    final left = dueCount(widget.progress);
    return RoundResults(
      title: left == 0 ? 'All done for today! 太棒了!' : 'Round done!',
      right: _right,
      total: _cards,
      xp: _xp,
      note: left == 0
          ? 'Each card comes back on the day you would be about to forget it.'
          : '$left more ${left == 1 ? 'card is' : 'cards are'} due today.',
      onAgain: left == 0 ? null : () => setState(_start),
      againLabel: 'KEEP GOING',
    );
  }

  Widget _choice(ChoiceStep step) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(children: [
            Expanded(
              child: SingleChildScrollView(
                key: ValueKey(_i),
                padding: const EdgeInsets.all(24),
                child: ChoiceView(step: step, selected: _selected, checked: _checked, onSelect: _select),
              ),
            ),
            QuizBottomBar(
              checked: _checked,
              right: _wasRight,
              canPress: _checked || _selected != null,
              correctAnswer: step.options[step.correct].label,
              explain: [
                ?step.explain,
                if (_queue[_i] case WordReview(:final sentence?)) 'You met it in: $sentence',
              ].join('\n'),
              onPressed: _press,
            ),
          ]),
        ),
      );

  Widget _geo(GeoQuestion q) {
    final map = _map;
    final place = q.place;
    final shown = place != null && map != null && map.has(place);
    Widget panel(Widget? afterAnswer) => GeoQuestionPanel(
          key: ValueKey('g$_i'),
          q: q,
          index: _i,
          total: _queue.length,
          showProgress: false,
          onAnswered: _answered,
          onNext: _next,
          afterAnswer: afterAnswer,
        );
    if (q.isPlace) {
      if (map == null) return const Center(child: CircularProgressIndicator());
      return GeoSplitLayout(
        panelWidth: 420,
        map: ChinaMap(data: map, layers: layersFor(geoPlaceById[place!]!.kind), marks: {place: GeoMark.target}),
        panel: panel(null),
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        // After answering, the place is shown on the map.
        child: panel(shown
            ? SizedBox(
                height: 260,
                child: ChinaMap(data: map, layers: layersFor(geoPlaceById[place]!.kind), marks: {place: GeoMark.right}),
              )
            : null),
      ),
    );
  }
}
