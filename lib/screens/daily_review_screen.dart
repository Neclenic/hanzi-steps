import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/geography/modules.dart';
import '../logic/daily_review.dart';
import '../logic/exercises.dart';
import '../logic/geography.dart';
import '../logic/progress.dart';
import '../logic/settings.dart';
import '../logic/speech.dart';
import '../logic/srs.dart';
import '../widgets/anim.dart';
import '../widgets/china_map.dart';
import '../widgets/choice_view.dart';
import '../widgets/flip_card.dart';
import '../widgets/geo_question.dart';
import '../widgets/quiz_parts.dart';
import '../widgets/shortcuts.dart';
import 'geography_screen.dart' show GeoSplitLayout;

/// The daily review: everything that is due today in one go, words, textbook characters and
/// geography mixed. A card you miss comes back at the end until you get it right. Every answer is
/// saved straight away, so you can stop at any point.
///
/// Words and characters come as questions with answers to pick from, or as flip cards that you rate
/// yourself. Geography is always typed or written.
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
  bool _flip = Settings.instance.reviewFlip;
  bool _shown = false; // the flip card is turned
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
    _shown = false;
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
    if (_queue.isEmpty || _flip) return; // a flip card is heard when it is turned
    final text = _step?.speak;
    if (text == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_done) Speech.instance.say(text);
    });
  }

  static String _deck(ReviewItem card) =>
      switch (card) { WordReview() => 'word', TextbookReview() => 'tb', GeoReview() => 'geo' };

  Future<void> _answered(bool right, {ReviewRating? rating}) async {
    final card = _queue[_i], again = _again;
    setState(() {
      _checked = true;
      _wasRight = right;
      if (right && !again) _right++;
      if (!right) _queue.add(card); // ask it again at the end
    });
    await widget.progress.recordReview(
      _deck(card),
      card.item,
      right,
      again: again,
      rating: rating,
    );
  }

  // ---- Flip cards ----

  /// What the two sides of the card show.
  (String hanzi, String pinyin, String meaning, String? extra)? get _sides => switch (_queue[_i]) {
        WordReview(:final word, :final sentence) =>
          (word.hanzi, word.pinyin, word.meaning, sentence == null ? null : 'You met it in: $sentence'),
        TextbookReview(:final char) =>
          (char.char, char.pinyin, char.meaning, char.words.isEmpty ? null : char.words.join('  ')),
        GeoReview() => null,
      };

  void _show() {
    if (_shown || _done || _sides == null) return;
    setState(() => _shown = true);
    Speech.instance.say(_sides!.$1);
  }

  Future<void> _rate(ReviewRating rating) async {
    if (!_shown || _checked || _done) return; // a second press can't rate the same card twice
    await _answered(rating.isRight, rating: rating);
    if (mounted) await _next();
  }

  void _changeMode() {
    if (_checked || _done) return;
    setState(() {
      _flip = Settings.instance.reviewFlip = !_flip;
      _selected = null;
      _shown = false;
    });
    _autoPlay();
  }

  /// What R and S play: a question may not give its answer away.
  String? get _sound {
    if (_flip) return _sides?.$1;
    final step = _step;
    return _checked && step != null ? step.options[step.correct].speak ?? step.speak ?? _sides?.$1 : step?.speak;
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
    Speech.instance.say(step.options[step.correct].speak ?? step.speak ?? _sides!.$1);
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
      _shown = false;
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
    final go = k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter || k == LogicalKeyboardKey.space;
    if (_done) {
      if (!go) return KeyEventResult.ignored;
      dueCount(widget.progress) == 0 ? Navigator.pop(context) : setState(_start);
      return KeyEventResult.handled;
    }
    if (_step == null) return KeyEventResult.ignored; // geography has its own answer box
    if (k == LogicalKeyboardKey.keyF && !HardwareKeyboard.instance.isControlPressed && !HardwareKeyboard.instance.isMetaPressed) {
      _changeMode();
      return KeyEventResult.handled;
    }
    if (go) {
      if (!_flip) {
        _press();
      } else {
        _shown ? _rate(ReviewRating.good) : _show();
      }
      return KeyEventResult.handled;
    }
    if (int.tryParse(e.character ?? '') case final n? when n >= 1) {
      if (!_flip) {
        _select(n - 1);
      } else if (n <= ReviewRating.values.length) {
        _rate(ReviewRating.values[n - 1]);
      }
      return KeyEventResult.handled;
    }
    return soundKeys(e, _sound);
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
            actions: [if (!_done && _queue.isNotEmpty) _modeButton()],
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
                      WordReview() || TextbookReview() when _flip => _flipCard(),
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

  Widget _modeButton() {
    final icon = Icon(_flip ? Icons.quiz_outlined : Icons.style_outlined);
    final label = _flip ? 'Questions' : 'Flip cards';
    final onPressed = _checked ? null : _changeMode;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: MediaQuery.sizeOf(context).width < 600
          ? IconButton(onPressed: onPressed, icon: icon, tooltip: 'Change to ${label.toLowerCase()}')
          : TextButton.icon(onPressed: onPressed, icon: icon, label: Text(label)),
    );
  }

  Widget _flipCard() {
    final (hanzi, pinyin, meaning, extra) = _sides!;
    final card = _queue[_i];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                key: ValueKey(_i),
                padding: const EdgeInsets.all(16),
                child: FlipCard(
                  hanzi: hanzi,
                  pinyin: pinyin,
                  meaning: meaning,
                  extra: extra,
                  shown: _shown,
                  onShow: _show,
                ),
              ),
            ),
          ),
          RatingBar(
            shown: _shown,
            onShow: _show,
            days: _shown ? widget.progress.daysAfter(_deck(card), card.item) : const {},
            onRate: _rate,
          ),
          KeyHints(_shown
              ? const [('1 – 4', 'rate'), ('Space', 'Good'), ('R', 'listen'), ('S', 'slowly')]
              : const [('Space', 'turn'), ('R', 'listen'), ('S', 'slowly'), ('F', 'questions')]),
        ]),
      ),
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
            KeyHints([
              if (!_checked) ('1 – ${step.options.length}', 'pick'),
              ('Enter', _checked ? 'go on' : 'check'),
              if (_sound != null) ...const [('R', 'listen'), ('S', 'slowly')],
              if (!_checked) const ('F', 'flip cards'),
            ]),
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
