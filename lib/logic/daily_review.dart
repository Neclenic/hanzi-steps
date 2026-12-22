import 'dart:math';

import '../data/course.dart' show Word;
import '../data/textbook.dart' show TbChar;
import 'exercises.dart';
import 'geography.dart';
import 'progress.dart';
import 'textbook.dart';

/// One question of the daily review.
sealed class ReviewItem {
  /// What is being reviewed, within its deck.
  String get item;
}

/// A word from the HSK course, or one the learner added.
class WordReview extends ReviewItem {
  @override
  final String item;
  final Word word;
  final ChoiceStep step;
  final String? sentence; // where the learner met it, shown after answering
  WordReview(this.item, this.word, this.step, {this.sentence});
}

/// A character from the school textbook.
class TextbookReview extends ReviewItem {
  @override
  final String item;
  final TbChar char;
  final ChoiceStep step;
  TextbookReview(this.item, this.char, this.step);
}

/// A place on the map or a geography card, answered in Chinese.
class GeoReview extends ReviewItem {
  final GeoQuestion question;
  GeoReview(this.question);
  @override
  String get item => question.item;
}

/// How many cards one round of the daily review has.
const reviewRoundSize = 20;

/// How many cards are due today, over all decks.
int dueCount(Progress p) => p.dueWords.length + p.dueTextbookChars.length + p.dueGeo.length;

/// One round of the daily review: up to [n] of the cards that are due today, from all decks mixed
/// together. If more are due, each deck gets its share, starting with what you know least.
List<ReviewItem> dailyReview(Progress p, {int n = reviewRoundSize, Random? random, bool withAudio = false}) {
  final rnd = random ?? Random();
  final words = p.dueWords;
  final chars = [for (final c in p.dueTextbookChars) if (tbCharFor(c) case final x?) x];
  final geo = [for (final g in p.dueGeo) if (GeoQuestion.of(g) case final q?) q];
  final total = words.length + chars.length + geo.length;
  // Rounded up, so a small deck is never left out; cut to size below.
  int share(int due) => total <= n ? due : (due * n / total).ceil();
  final round = <ReviewItem>[
    for (final q in geo.take(share(geo.length))) GeoReview(q),
    for (final c in chars.take(share(chars.length))) TextbookReview(c.char, c, tbReviewStep(c, rnd)),
  ];
  for (final w in words.take(max(0, min(words.length, n - round.length)))) {
    round.add(WordReview(p.cardFor(w), w, reviewStep(w, words, rnd, withAudio: withAudio), sentence: p.sentenceFor(w)));
  }
  return round..shuffle(rnd);
}
