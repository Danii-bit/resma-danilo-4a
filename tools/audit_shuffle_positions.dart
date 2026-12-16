// Temporary audit helper: computes, for each test question, where the seeded
// shuffle puts the correct answer. Pre-fix judging compared the tapped
// position with the AUTHORED index, so any question where the positions
// differ would have been judged wrong pre-fix (the test goes red there).
// ignore_for_file: avoid_print
import 'dart:math';

void check(String label, List<String> choices, int answer, int seed) {
  final list = List<String>.from(choices)..shuffle(Random(seed));
  final pos = list.indexOf(choices[answer]);
  print(
    '$label: answer=$answer shuffledPos=$pos '
    '${pos == answer ? 'PRESERVED (would pass pre-fix)' : 'MOVED (red pre-fix)'}',
  );
}

void main() {
  const c3 = ['A', 'B', 'C'];
  const c4 = ['A', 'B', 'C', 'D'];

  print('READER session 1 (3 choices):');
  check(' q1', c3, 1, 3);
  check(' q2', c3, 1, 32);
  check(' q3', c3, 0, 61);
  check(' q4', c3, 1, 90);
  check(' q5', c3, 0, 119);

  print('GARDEN items (4 choices, seed index*29+3):');
  check(' i0', c4, 0, 3);
  check(' i1', c4, 2, 32);
  check(' i2', c4, 3, 61);

  print('MAIN IDEA questions (4 choices, seed index*17+3):');
  check(' q0', c4, 0, 3);
  check(' q1', c4, 2, 20);
  check(' q2', c4, 3, 37);

  print('TREASURE stops (4 choices, seed stop*47+13):');
  check(' s0', c4, 1, 13);
  check(' s1', c4, 2, 60);
  check(' s2', c4, 3, 107);

  print('SENTENCE questions (4 choices, seed index*19+5):');
  check(' q0', c4, 0, 5);
  check(' q1', c4, 2, 24);
  check(' q2', c4, 3, 43);

  print('MISSION questions (4 choices, seed index*41+7):');
  check(' q0', c4, 0, 7);
  check(' q1', c4, 1, 48);
  check(' q2', c4, 2, 89);

  // Real content of the ready sessions (all 3 choices, distinct).
  print('REAL session 1 main_idea_board questions (seed i*17+3):');
  final s1Answers = [1, 0, 1, 0, 1];
  for (var i = 0; i < s1Answers.length; i++) {
    check(' q$i', c3, s1Answers[i], i * 17 + 3);
  }
  print('REAL session 2 word_search questions (seed i*31+7):');
  final s2Answers = [0, 1, 2, 0, 0];
  for (var i = 0; i < s2Answers.length; i++) {
    check(' q$i', c3, s2Answers[i], i * 31 + 7);
  }
  print('REAL session 3 picture_order questions (seed i*23+5):');
  final s3Answers = [0, 0, 0, 0, 0];
  for (var i = 0; i < s3Answers.length; i++) {
    check(' q$i', c3, s3Answers[i], i * 23 + 5);
  }
  print('REAL session 1-3 SIMULATE activities (unseeded shuffle, answer 0):');
  print('  (activity host already judged via shuffleAnswerOptions - safe)');
}
