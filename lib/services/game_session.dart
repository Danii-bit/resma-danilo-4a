import '../games/game_registry.dart';
import 'sound_service.dart';

class GameSession {
  final GameDefinition definition;
  final String gameId;
  final int storyId;
  final String studentId;
  int answered = 0, correct = 0, incorrect = 0, hints = 0;
  bool completed = false;
  List<String> skills = [];

  GameSession({
    required this.definition,
    required this.storyId,
    required this.studentId,
  }) : gameId = definition.id,
       skills = [definition.primarySkill];

  void hit() {
    answered++;
    correct++;
    SoundService.correct();
  }

  void miss() {
    answered++;
    incorrect++;
    SoundService.incorrect();
  }

  void useHint() => hints++;

  /// Score is correctness only. Never speed: a child who reads slowly must not
  /// be punished, and rounds never reached are not counted as wrong.
  double score() => answered == 0 ? 0 : correct / answered;

  Map<String, dynamic> toResult() => {
    'game_id': gameId,
    'story_id': storyId,
    'student_id': studentId,
    'score': score(),
    'attempts': answered,
    'correct': correct,
    'incorrect': incorrect,
    'hints_used': hints,
    'completed': completed,
    'skills_trained': skills,
  };
}
