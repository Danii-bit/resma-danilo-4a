import 'dart:math';

/// The result of shuffling a set of answer options.
///
/// [correctIndex] is the position of the correct answer *after* the shuffle,
/// so it always points at the option the child actually sees.
class ShuffledOptions {
  final List<String> options;
  final int correctIndex;
  final String? correctAnswer;

  const ShuffledOptions({
    required this.options,
    required this.correctIndex,
    this.correctAnswer,
  });

  bool get hasAnswer => correctIndex >= 0 && correctIndex < options.length;
}

/// Shuffles the answer options of a multiple-choice question.
///
/// The rules this enforces, in order:
///
/// 1. The correct answer is identified by its **value**, never by an index
///    that was shuffled separately, so an option can never drift away from
///    the answer it stands for.
/// 2. The correct answer's new position is recomputed from the shuffled list,
///    so the app always marks the option the child actually tapped.
/// 3. Duplicate options are removed, keeping the first occurrence of each
///    value. A child can therefore never be shown the same answer twice, and
///    the correct answer is never ambiguous.
/// 4. The shuffle is driven by an unseeded [Random] unless a seeded one is
///    passed in, so the order genuinely changes between rounds and between
///    launches while tests can still reproduce it exactly.
ShuffledOptions shuffleAnswerOptions({
  required List<String> options,
  required int answerIndex,
  Random? random,
}) {
  final rnd = random ?? Random();

  if (options.isEmpty) {
    return const ShuffledOptions(options: [], correctIndex: -1);
  }

  final String? correctValue =
      (answerIndex >= 0 && answerIndex < options.length)
      ? options[answerIndex]
      : null;

  // One copy of every distinct option.
  final seen = <String>{};
  final pool = <String>[];
  for (final o in options) {
    if (seen.add(o)) pool.add(o);
  }

  // The correct value must always be present, even when the content listed
  // it twice or the original index pointed outside the list.
  if (correctValue != null && !pool.contains(correctValue)) {
    pool.add(correctValue);
  }

  pool.shuffle(rnd);

  return ShuffledOptions(
    options: pool,
    correctIndex: correctValue == null ? -1 : pool.indexOf(correctValue),
    correctAnswer: correctValue,
  );
}

/// Shuffles a list of items, for example the cards of a matching game.
///
/// The unseeded [Random] keeps the order different between rounds.
List<T> shuffled<T>(List<T> items, {Random? random}) {
  final out = List<T>.from(items);
  out.shuffle(random ?? Random());
  return out;
}
