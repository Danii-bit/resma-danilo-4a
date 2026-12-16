import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'answer_shuffle.dart';
import 'choice_round_game.dart';
import 'game_shell.dart';
import '../services/game_session.dart';

/// Story Path - read what happened, then choose the branch the story really
/// took. Inference as a decision.
class StoryPathGame extends StatelessWidget {
  final List<Map<String, dynamic>> rounds;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const StoryPathGame({
    super.key,
    required this.rounds,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  ChoiceRound buildRound(Map<String, dynamic> r) {
    final choices = ((r['choices'] as List?) ?? []).map((e) => '$e').toList();
    // The authored answer is found by its value, then its new position is
    // worked out. The correct answer therefore moves around instead of always
    // sitting in the same slot.
    final shuffled = shuffleAnswerOptions(
      options: choices,
      answerIndex: (r['correct'] as int?) ?? 0,
    );
    return ChoiceRound(
      title: 'What really happened?',
      prompt: '${r['situation'] ?? r['clue'] ?? ''}',
      options: shuffled.options,
      correct: shuffled.correctIndex,
      skill: '${r['skill'] ?? 'inference'}',
      explain: '${r['explain'] ?? 'That is what the story says happened.'}',
      hint: '${r['hint'] ?? 'Reread the story and ask which one it mentions.'}',
      optionBuilder: (context, label, index, isCorrect, onTap) => Padding(
        padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
        child: StorybookOptionCard(
          label: label,
          onTap: onTap,
          correct: isCorrect ? true : null,
          leading: GameLetterBadge(letter: index),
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
