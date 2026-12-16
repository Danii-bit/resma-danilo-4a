import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'answer_shuffle.dart';
import 'choice_round_game.dart';
import 'game_shell.dart';
import '../services/game_session.dart';

/// Word Quest - read the clue and choose the word it asks for. The authored
/// options are used when present; otherwise the deck's vocabulary supplies them.
class WordQuestGame extends StatelessWidget {
  final List<Map<String, dynamic>> rounds;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const WordQuestGame({
    super.key,
    required this.rounds,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  ChoiceRound buildRound(Map<String, dynamic> r) {
    final answer = '${r['answer'] ?? ''}';
    final options = ((r['options'] as List?) ?? []).map((e) => '$e').toList();
    final all = <String>[answer, ...options.where((o) => o != answer)];
    final shuffled = shuffleAnswerOptions(options: all, answerIndex: 0);
    return ChoiceRound(
      title: 'Find the word',
      prompt: '${r['clue'] ?? ''}',
      options: shuffled.options,
      correct: shuffled.correctIndex,
      skill: '${r['skill'] ?? 'vocabulary'}',
      explain: '${r['explain'] ?? answer}',
      hint:
          '${r['hint'] ?? 'Read the clue slowly and think about the meaning.'}',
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
