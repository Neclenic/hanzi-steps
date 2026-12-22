import 'package:fsrs/fsrs.dart' as fsrs;

/// What the app knows about how well one card is remembered. Days are counted from 1970.
///
/// The numbers come from FSRS, an open scheduling method that estimates your memory of each card
/// from your own answers. [stability] is the number of days after which you'd still remember the
/// card 9 times out of 10; [difficulty] runs from 1 (easy) to 10 (hard). A card that was put on
/// the review list but never answered has neither yet.
class CardState {
  final double? stability;
  final double? difficulty;
  final int? last; // the day of the last answer
  final int due;
  final int reps; // answers so far
  final int lapses; // times it was forgotten
  const CardState({this.stability, this.difficulty, this.last, required this.due, this.reps = 0, this.lapses = 0});

  /// A card that is waiting for its first answer.
  const CardState.fresh(this.due)
      : stability = null,
        difficulty = null,
        last = null,
        reps = 0,
        lapses = 0;

  @override
  String toString() => 'CardState(stability: $stability, difficulty: $difficulty, last: $last, due: $due, '
      'reps: $reps, lapses: $lapses)';
}

/// From this stability on, a card counts as learned (used for the geography totals).
const learnedStability = 4.0;

/// From this stability on, a card counts as well remembered.
const strongStability = 7.0;

/// How often you should still remember a card when it comes back.
const targetRecall = 0.9;

// No minute-long learning steps: the app works in whole days, and a round asks a missed card again.
fsrs.Scheduler _scheduler(bool fuzz) => fsrs.Scheduler(
      desiredRetention: targetRecall,
      learningSteps: const [],
      relearningSteps: const [],
      maximumInterval: 365,
      enableFuzzing: fuzz,
    );
final _fuzzy = _scheduler(true), _exact = _scheduler(false);

/// The number of a day, counted from 1970.
int dayNumber(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;

DateTime _date(int day) => DateTime.fromMillisecondsSinceEpoch(day * 86400000, isUtc: true);

fsrs.Card _card(CardState c) => fsrs.Card(
      cardId: 0,
      state: c.stability == null ? fsrs.State.learning : fsrs.State.review,
      stability: c.stability,
      difficulty: c.difficulty,
      due: _date(c.due),
      lastReview: c.last == null ? null : _date(c.last!),
    );

/// How well you knew a card. Quizzes only know right ([good]) and wrong ([again]); with flip cards
/// you say it yourself.
enum ReviewRating {
  again('Again', fsrs.Rating.again),
  hard('Hard', fsrs.Rating.hard),
  good('Good', fsrs.Rating.good),
  easy('Easy', fsrs.Rating.easy);

  final String label;
  final fsrs.Rating _fsrs;
  const ReviewRating(this.label, this._fsrs);

  bool get isRight => this != again;
}

/// The card after a right or a wrong answer today. See [rateCard].
CardState answerCard(CardState? card, bool right, int today, {bool fuzz = true}) =>
    rateCard(card, right ? ReviewRating.good : ReviewRating.again, today, fuzz: fuzz);

/// The card after an answer today. Right: it comes back when you'd be about to forget it. Wrong: it
/// stays due today, until you get it right. [fuzz] moves longer waits by a day or so, so that cards
/// learned together don't always come back together.
CardState rateCard(CardState? card, ReviewRating rating, int today, {bool fuzz = true}) {
  final right = rating.isRight;
  final before = card ?? CardState.fresh(today);
  final after = (fuzz ? _fuzzy : _exact).reviewCard(_card(before), rating._fsrs, reviewDateTime: _date(today)).card;
  return CardState(
    stability: after.stability,
    difficulty: after.difficulty,
    last: today,
    due: right ? after.due.millisecondsSinceEpoch ~/ 86400000 : today,
    reps: before.reps + 1,
    lapses: before.lapses + (right || before.stability == null ? 0 : 1),
  );
}

/// How likely you are to remember the card today, from 0 to 1. 0 for a card never answered.
double recallChance(CardState card, int today) =>
    card.stability == null ? 0 : _exact.getCardRetrievability(_card(card), currentDateTime: _date(today));

/// How long each of the six review boxes of versions up to 1.10 waited, in days.
const _boxDays = [0, 1, 2, 4, 7, 15, 30];

/// Turns an old review box into a card. The day it is due stays the same, so nothing new piles up
/// after the change. A card in box 5 had been remembered well enough to wait 15 days, so that is
/// its stability. Words that were often answered wrong ([trouble]) start out harder.
CardState cardFromBox(int box, int due, int today, {int trouble = 0}) {
  final days = _boxDays[box.clamp(1, 6)];
  final last = due - days;
  return CardState(
    stability: days.toDouble(),
    difficulty: (5 + 0.5 * trouble).clamp(5, 9).toDouble(),
    last: last > today ? today : last,
    due: due,
    reps: box,
  );
}
