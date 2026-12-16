import 'package:flutter/material.dart';

import 'answer_shuffle.dart';
import 'choice_round_game.dart';
import '../services/game_session.dart';
import '../ui/game_art.dart';

/// Reading Hunt - read a clue, then tap the object it describes.
class ReadingHuntGame extends StatelessWidget {
  final List<Map<String, dynamic>> rounds;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const ReadingHuntGame({
    super.key,
    required this.rounds,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  ChoiceRound buildRound(Map<String, dynamic> r) {
    final target = '${r['target'] ?? ''}';
    final distract = ((r['distractors'] as List?) ?? [])
        .map((e) => '$e')
        .toList();
    final options = <String>[target, ...distract];
    final shuffled = shuffleAnswerOptions(options: options, answerIndex: 0);
    return ChoiceRound(
      title: 'Clue: ${r['scene'] ?? 'the scene'}',
      prompt: '${r['clue'] ?? ''}',
      options: shuffled.options,
      correct: shuffled.correctIndex,
      skill: '${r['skill'] ?? 'detail'}',
      explain: '${r['explain'] ?? 'That is what the clue describes.'}',
      hint: '${r['hint'] ?? 'Read the clue again and think about the story.'}',
      optionBuilder: (context, label, index, isCorrect, onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: PaintedProp(
          name: label,
          correct: isCorrect,
          onTap: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ChoiceRoundGame(
    rounds: rounds,
    build: buildRound,
    session: session,
    onComplete: onComplete,
    onExit: onExit,
  );
}
