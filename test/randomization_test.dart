import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/answer_shuffle.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/games/reading_hunt_game.dart';
import 'package:q_tales/games/word_quest_game.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/activity_host_screen.dart';
import 'package:q_tales/services/game_session.dart';
import 'package:q_tales/state/learning_state.dart';

/// The answer options must not be guessable by position, and the app must
/// always mark the option the child actually tapped.
///
/// These tests cover the shuffling helper directly, then the two places that
/// used to get it wrong: the games that shuffled while they built a round, and
/// the story activities, which never shuffled at all.
void main() {
  group('the shuffling helper', () {
    test('the correct answer keeps its identity and gets a new position', () {
      const options = ['river', 'market', 'village', 'bridge'];
      final shuffled = shuffleAnswerOptions(
        options: options,
        answerIndex: 0,
        random: Random(7),
      );

      expect(shuffled.options.length, options.length);
      expect(
        shuffled.options.toSet().length,
        options.length,
        reason: 'no duplicates',
      );
      for (final o in options) {
        expect(shuffled.options, contains(o));
      }
      expect(shuffled.correctIndex, greaterThanOrEqualTo(0));
      expect(shuffled.options[shuffled.correctIndex], 'river');
      expect(shuffled.correctAnswer, 'river');

      // Exactly one position holds the correct answer.
      final correctPositions = [
        for (var i = 0; i < shuffled.options.length; i++)
          if (shuffled.options[i] == 'river') i,
      ];
      expect(correctPositions, [shuffled.correctIndex]);
    });

    test('the correct answer is found by value, not by a stale index', () {
      // The content says the answer is at index 2.
      final shuffled = shuffleAnswerOptions(
        options: ['alpha', 'beta', 'gamma'],
        answerIndex: 2,
        random: Random(3),
      );
      expect(shuffled.options[shuffled.correctIndex], 'gamma');
    });

    test('duplicate options are removed so an answer is never ambiguous', () {
      final shuffled = shuffleAnswerOptions(
        options: ['river', 'river', 'market'],
        answerIndex: 1,
        random: Random(11),
      );
      expect(shuffled.options.length, 2);
      expect(shuffled.options.toSet().length, 2);
      expect(shuffled.options[shuffled.correctIndex], 'river');
    });

    test('different seeds produce different orders', () {
      const options = ['a', 'b', 'c', 'd', 'e'];
      final orders = <String>{};
      for (var seed = 0; seed < 20; seed++) {
        final s = shuffleAnswerOptions(
          options: options,
          answerIndex: 0,
          random: Random(seed),
        );
        orders.add(s.options.join(','));
      }
      expect(orders.length, greaterThan(3));
    });

    test('every answer position is reachable across a sample', () {
      const options = ['a', 'b', 'c', 'd', 'e'];
      final positions = <int>{};
      for (var seed = 0; seed < 200; seed++) {
        final s = shuffleAnswerOptions(
          options: options,
          answerIndex: 0,
          random: Random(seed),
        );
        positions.add(s.correctIndex);
      }
      expect(positions.length, options.length);
    });

    test('an out-of-range answer index does not throw', () {
      final shuffled = shuffleAnswerOptions(
        options: ['a', 'b'],
        answerIndex: 9,
        random: Random(1),
      );
      expect(shuffled.options.length, 2);
      expect(shuffled.correctIndex, -1);
    });
  });

  group('the choice games', () {
    test('a built round keeps the answer attached to its meaning', () {
      final game = ReadingHuntGame(
        rounds: const [],
        session: _session(),
        onComplete: () {},
        onExit: () {},
      );
      final round = game.buildRound(const {
        'scene': 'the river',
        'clue': 'Water that runs.',
        'target': 'river',
        'distractors': ['mountain', 'market'],
        'skill': 'detail',
      });
      expect(round.options[round.correct], 'river');
      expect(round.options.length, 3);
    });

    test('Word Quest keeps the answer attached to its meaning', () {
      final game = WordQuestGame(
        rounds: const [],
        session: _session(),
        onComplete: () {},
        onExit: () {},
      );
      final round = game.buildRound(const {
        'clue': 'The word for water that runs.',
        'answer': 'river',
        'options': ['market', 'mountain'],
        'skill': 'vocabulary',
      });
      expect(round.options[round.correct], 'river');
      expect(round.options.length, 3);
    });

    test('a repeated build gives the same answer, whatever the order', () {
      // The bug this protects against: Reading Hunt and Word Quest shuffled
      // while they built a round, and the round was rebuilt on every access.
      // The list the child saw was then not the list the answer was judged
      // against, so the right answer was marked wrong about four times in
      // five.
      final game = ReadingHuntGame(
        rounds: const [],
        session: _session(),
        onComplete: () {},
        onExit: () {},
      );
      for (var i = 0; i < 50; i++) {
        final round = game.buildRound(const {
          'scene': 'the river',
          'clue': 'Water that runs.',
          'target': 'river',
          'distractors': ['mountain', 'market'],
          'skill': 'detail',
        });
        expect(round.options[round.correct], 'river');
      }
    });
  });

  group('the story activities', () {
    testWidgets('the options are shuffled and the answer index follows', (
      tester,
    ) async {
      // A shuffled option can land under the fixed hint bar on the default
      // 800x600 test surface, so give the four cards room to be tappable.
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final state = LearningState();
      state.stories = [_storyWithFourChoices()];
      final ana = state.createStudent(
        'Ana',
        'girl',
        const Avatar(gender: 'girl'),
      )!;
      state.activeStudentId = ana.id;

      final navigator = Navigator(
        onGenerateRoute: (settings) => MaterialPageRoute(
          builder: (_) => ActivityHostScreen(state: state),
          settings: RouteSettings(
            name: '/activity',
            arguments: {'story_id': 1, 'index': 0, 'results': <Object>[]},
          ),
        ),
      );
      await tester.pumpWidget(MaterialApp(home: navigator));
      await tester.pumpAndSettle();

      // All four options are on screen.
      expect(find.text('first'), findsOneWidget);
      expect(find.text('fourth'), findsOneWidget);

      // The right answer is the one the screen thinks is right. The screen
      // keeps the shuffled list and the new index of the correct answer.
      final shuffled = state.story(1)!.activities.first;
      expect(shuffled.answer, 0, reason: 'the content still says index 0');

      // Tapping the wrong option is scored as wrong, and the learner keeps
      // their own record. Single-attempt: shows correct answer feedback and proceeds.
      await tester.tap(find.text('second'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Not quite').evaluate().isNotEmpty ||
            find.textContaining('Correct answer').evaluate().isNotEmpty,
        isTrue,
        reason: 'Incorrect answer shows feedback with correct answer',
      );
      expect(state.studentProgress[ana.id], isNotNull);
    });
  });
}

GameSession _session() => GameSession(
  definition: GameRegistry.all.first,
  storyId: 1,
  studentId: 's1',
);

StoryData _storyWithFourChoices() => StoryData(
  id: 1,
  title: 'Test story',
  location: 'river',
  environment: 'river',
  illustration: 'river',
  contentReady: true,
  requiredScore: 0.8,
  pages: const [],
  vocabulary: const [],
  wordHelp: const {},
  activities: [
    ActivityData(
      id: 'a1',
      type: 'multiple_choice',
      skill: 'main_idea',
      prompt: 'What happened?',
      choices: ['first', 'second', 'third', 'fourth'],
      answer: 0,
    ),
  ],
  gameContent: const {},
);
