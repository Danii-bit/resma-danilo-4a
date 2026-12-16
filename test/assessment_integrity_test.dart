import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/activity_host_screen.dart';
import 'package:q_tales/screens/games_screen.dart';
import 'package:q_tales/screens/game_screen.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/ui/design/storybook_widgets.dart';

/// Integrity checks for the guided assessment vs free practice split, for
/// invalid game mappings, and for learner isolation and persistence.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const Size testSurface = Size(800, 2400);

  LearningState freshState({int learners = 1}) {
    final s = LearningState();
    final story = StoryData(
      id: 1,
      title: 'Test Story',
      requiredScore: 0.8,
      pages: [PageData(text: 'Once.', illustration: 'river')],
      activities: [
        ActivityData(
          id: 'a1',
          type: 'multiple_choice',
          skill: 'main_idea',
          prompt: 'What happened?',
          choices: const ['right', 'wrong'],
          answer: 0,
        ),
      ],
    );
    final story2 = StoryData(
      id: 2,
      title: 'Test Story 2',
      requiredScore: 0.8,
      pages: story.pages,
      activities: story.activities,
      contentReady: true,
    );
    s.stories = [story, story2];
    for (var i = 0; i < learners; i++) {
      final st = s.createStudent(
        'Learner $i',
        'girl',
        const Avatar(gender: 'girl'),
      )!;
      if (i == 0) s.activeStudentId = st.id;
    }
    return s;
  }

  List<ResultAttempt> attempts(int correct, int total) => List.generate(
    total,
    (i) => ResultAttempt(
      activityId: 'a${i + 1}',
      skill: 'main_idea',
      type: 'main_idea',
      correct: i < correct,
    ),
  );

  Future<void> pumpAndSettleBounded(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  // ---------------------------------------------------------------- practice
  testWidgets(
    'practice activity does not create an official completion record',
    (tester) async {
      final state = freshState();
      final learnerId = state.activeStudentId;
      final beforeUnlocked = state.unlockedStory;
      final beforeCompleted = Set<int>.from(state.completedStories);
      final beforeBest = state.bestScore(1);
      final beforeAttempts = state.attempts[1] ?? 0;
      final beforeStars = state.stars;
      final beforeCoins = state.coins;
      final beforeHistory = List<Map<String, dynamic>>.from(
        (state.studentProgress[learnerId]!['history'] as List?)
                ?.cast<Map<String, dynamic>>() ??
            const [],
      );

      tester.view.physicalSize = testSurface;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      settings: const RouteSettings(
                        name: '/activity',
                        arguments: {
                          'story_id': 1,
                          'index': 0,
                          'results': <Map<String, dynamic>>[],
                          'practice': true,
                        },
                      ),
                      builder: (_) => ActivityHostScreen(state: state),
                    ),
                  ),
                  child: const Text('open practice'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open practice'));
      await pumpAndSettleBounded(tester);

      await tester.tap(find.widgetWithText(StorybookOptionCard, 'right'));
      await pumpAndSettleBounded(tester);
      expect(find.text('Great Job!'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(StorybookDialog),
          matching: find.text('Continue'),
        ),
      );
      await pumpAndSettleBounded(tester);

      expect(find.text('Practice complete'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(StorybookDialog),
          matching: find.text('Back to games'),
        ),
      );
      await pumpAndSettleBounded(tester);

      expect(state.unlockedStory, beforeUnlocked);
      expect(Set<int>.from(state.completedStories), beforeCompleted);
      expect(state.bestScore(1), beforeBest);
      expect(state.attempts[1] ?? 0, beforeAttempts);
      expect(state.stars, beforeStars);
      expect(state.coins, beforeCoins);
      final afterHistory = List<Map<String, dynamic>>.from(
        (state.studentProgress[learnerId]!['history'] as List?)
                ?.cast<Map<String, dynamic>>() ??
            const [],
      );
      expect(
        afterHistory.length,
        beforeHistory.length,
        reason: 'practice must not write a story-completion history entry',
      );

      final log =
          (state.studentProgress[learnerId]!['log'] as List?) ?? const [];
      expect(log, isNotEmpty, reason: 'practice answers feed analytics');
    },
  );

  testWidgets(
    'practice entry matches its displayed challenge and is honest when unavailable',
    (tester) async {
      final state = freshState();
      tester.view.physicalSize = testSurface;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: GamesScreen(state: state),
          onGenerateRoute: (settings) {
            if (settings.name == '/activity') {
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => ActivityHostScreen(state: state),
              );
            }
            return null;
          },
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Main Idea'), findsOneWidget);
      expect(find.text('Not available for this story yet'), findsWidgets);

      await tester.tap(find.text('Main Idea'));
      await pumpAndSettleBounded(tester);
      expect(find.text('Practice - Test Story'), findsOneWidget);
      expect(find.text('What happened?'), findsOneWidget);
    },
  );

  // --------------------------------------------------------------- integrity
  test('empty attempt never unlocks or scores perfectly', () {
    final s = freshState();
    final summary = s.recordAttempt(1, const []);
    expect(summary['passed'], false);
    expect(summary['score'], 0.0);
    expect(summary['total'], 0);
    expect(s.unlockedStory, 1);
    expect(s.completedStories, isEmpty);
    expect(s.bestScore(1), 0.0);
    expect(s.attempts[1] ?? 0, 0);
  });

  test('below-threshold attempt does not unlock', () {
    final s = freshState();
    final summary = s.recordAttempt(1, attempts(4, 6));
    expect(summary['passed'], false);
    expect(summary['score'], closeTo(0.6667, 0.001));
    expect(s.unlockedStory, 1);
    expect(s.completedStories, isEmpty);
  });

  test('80% attempt unlocks the next session', () {
    final s = freshState();
    final summary = s.recordAttempt(1, attempts(4, 5));
    expect(summary['passed'], true);
    expect(s.unlockedStory, 2);
    expect(s.completedStories, contains(1));
  });

  test('repeated completion does not duplicate rewards or progression', () {
    final s = freshState();
    final r = attempts(5, 5);
    s.recordAttempt(1, r);
    final stars = s.stars;
    final coins = s.coins;
    final badges = List<String>.from(s.badges);
    final completed = Set<int>.from(s.completedStories);
    final unlocked = s.unlockedStory;
    final attemptsCount = s.attempts[1];
    for (var i = 0; i < 5; i++) {
      s.recordAttempt(1, r);
    }
    expect(s.stars, stars);
    expect(s.coins, coins);
    expect(s.badges, badges);
    expect(Set<int>.from(s.completedStories), completed);
    expect(s.unlockedStory, unlocked);
    expect(s.completedStories.length, 1);
    expect(s.attempts[1], greaterThan(attemptsCount!));
  });

  test('two learners keep independent progress on the same session', () {
    final s = freshState(learners: 2);
    final ana = s.students[0].id;
    final ben = s.students[1].id;
    s.setActiveStudent(ana);
    s.recordAttempt(1, attempts(4, 5));
    s.setActiveStudent(ben);
    s.recordAttempt(1, attempts(2, 5));
    s.setActiveStudent(ana);
    expect(s.studentSummary(ana)['completed'], 1);
    expect((s.studentProgress[ana]!['stories'] as Map)['1']['best'], 0.8);
    expect(s.studentSummary(ben)['completed'], 0);
    expect((s.studentProgress[ben]!['stories'] as Map)['1']['best'], 0.4);
    expect(s.activeStudentId, ana);
  });

  test('restarting preserves both learners records', () {
    final s = freshState(learners: 2);
    final ana = s.students[0].id;
    final ben = s.students[1].id;
    s.setActiveStudent(ana);
    s.recordAttempt(1, attempts(4, 5));
    s.setActiveStudent(ben);
    s.recordAttempt(1, attempts(2, 5));
    final saved = s.toDict();
    final restored = LearningState()..fromDict(saved);
    expect(
      (restored.studentProgress[ana]!['stories'] as Map)['1']['best'],
      0.8,
    );
    expect(restored.studentSummary(ana)['completed'], 1);
    expect(
      (restored.studentProgress[ben]!['stories'] as Map)['1']['best'],
      0.4,
    );
    expect(restored.studentSummary(ben)['completed'], 0);
    expect(restored.unlockedStory, 2);
  });

  test('unattempted activity is not a zero or a perfect score', () {
    final s = freshState();
    final learner = s.students.first.id;
    final story = (s.studentProgress[learner]!['stories'] as Map)['1'] as Map?;
    expect(story?['attempts'] ?? 0, 0);
    expect(story?['completed'], isNot(true));
    expect(story?['best'] ?? 0.0, 0.0);
  });

  test('unknown and missing game ids are never silently remapped', () {
    expect(GameRegistry.byId(''), isNull);
    expect(GameRegistry.byId('no_such_game'), isNull);
    expect(GameRegistry.byId('word_search')?.title, 'Word Search');
  });

  testWidgets('unknown game id shows an unavailable state, not another game', (
    tester,
  ) async {
    final state = freshState();
    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(state: state, initialGameId: 'no_such_game'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('This game is not available'), findsOneWidget);
    expect(find.text('Story Match'), findsNothing);
    expect(find.text('Word Search'), findsNothing);
  });

  testWidgets('missing game id shows an unavailable state, not Story Match', (
    tester,
  ) async {
    final state = freshState();
    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: GameScreen(state: state)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('This game is not available'), findsOneWidget);
    expect(find.text('Story Match'), findsNothing);
  });

  testWidgets('valid game id opens its own game', (tester) async {
    final state = freshState();
    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(state: state, initialGameId: 'word_search'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Word Search'), findsWidgets);
    expect(find.text('This game is not available'), findsNothing);
  });

  test('replaying a game does not erase historical attempts', () {
    final s = freshState();
    final learner = s.students.first.id;
    final first = GameResult(
      gameId: 'g',
      storyId: 1,
      studentId: learner,
      score: 0.6,
      attempts: 4,
      correct: 2,
      incorrect: 2,
      hints: 1,
      completed: true,
      skillsTrained: const ['main_idea'],
    );
    s.recordGameResult(first);
    final g1 = (s.studentProgress[learner]!['games'] as Map)['g'] as Map;
    expect(g1['plays'], 1);
    expect(g1['best'], 0.6);

    final replay = GameResult(
      gameId: 'g',
      storyId: 1,
      studentId: learner,
      score: 0.4,
      attempts: 3,
      correct: 1,
      incorrect: 2,
      hints: 0,
      completed: true,
      skillsTrained: const ['main_idea'],
    );
    s.recordGameResult(replay);
    final g2 = (s.studentProgress[learner]!['games'] as Map)['g'] as Map;
    expect(g2['plays'], 2, reason: 'replay increments plays');
    expect(g2['best'], 0.6, reason: 'a worse replay does not erase the best');
    expect(g2['correct'], 3, reason: 'attempts accumulate, not replace');
  });

  test('cooperative pair view is a read-only aggregate, not a new record', () {
    final s = freshState(learners: 2);
    final ana = s.students[0].id;
    final ben = s.students[1].id;
    s.setActiveStudent(ana);
    s.recordAttempt(1, attempts(4, 5));
    s.setActiveStudent(ben);
    s.recordAttempt(1, attempts(2, 5));

    final anaBestBefore =
        (s.studentProgress[ana]!['stories'] as Map)['1']['best'];
    final benBestBefore =
        (s.studentProgress[ben]!['stories'] as Map)['1']['best'];
    final anaAttemptsBefore =
        (s.studentProgress[ana]!['stories'] as Map)['1']['attempts'];
    s.completedCount();
    s.unlockedStory;
    s.stars;
    expect(
      (s.studentProgress[ana]!['stories'] as Map)['1']['best'],
      anaBestBefore,
    );
    expect(
      (s.studentProgress[ben]!['stories'] as Map)['1']['best'],
      benBestBefore,
    );
    expect(
      (s.studentProgress[ana]!['stories'] as Map)['1']['attempts'],
      anaAttemptsBefore,
    );
    expect(s.studentSummary(ana)['correct'], 4);
    expect(s.studentSummary(ben)['correct'], 2);
  });
}
