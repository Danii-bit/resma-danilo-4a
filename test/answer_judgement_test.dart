import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/games/main_idea_board_game.dart';
import 'package:q_tales/games/mission_board_game.dart';
import 'package:q_tales/games/picture_order_game.dart';
import 'package:q_tales/games/sentence_builder_game.dart';
import 'package:q_tales/games/treasure_quest_game.dart';
import 'package:q_tales/games/word_garden_game.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/story_reader_screen.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/services/game_session.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/ui/design/storybook_widgets.dart';

/// Answer judging must follow the option the child actually tapped.
///
/// Every question phase shuffles its options before showing them, so the
/// position of the correct answer changes from question to question. The app
/// must therefore judge the tapped option by its value (or by the shuffled
/// list's recomputed correct index), never by the answer index the content
/// happened to author.
///
/// These tests drive the real flows and tap the correct option **by text**,
/// which is what a learner does. They are seed-independent: they fail whenever
/// a shuffle moves the answer and the judge still compares positions.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const Size testSurface = Size(800, 2400);

  late List<StoryData> stories;
  setUpAll(() async {
    stories = await ContentService().loadStories();
  });

  LearningState buildState() {
    final state = LearningState()..stories = stories;
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    state.activeStudentId = ana.id;
    return state;
  }

  GameSession makeSession(String gameId) => GameSession(
    definition: GameRegistry.byId(gameId)!,
    storyId: 1,
    studentId: 's1',
  );

  Future<void> tapAndPump(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump();
  }

  /// Taps a button inside the feedback dialog, the way a finger would.
  Future<void> tapDialogButton(WidgetTester tester, String label) async {
    await tapAndPump(
      tester,
      find.descendant(
        of: find.byType(StorybookDialog),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The reader keeps a light animation running, so it never reports itself
  /// as settled. Bounded pumps are the convention for driving it, exactly as
  /// the other reader tests do.
  Future<void> pumpSettle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('the story check judges the option the learner tapped', (
    tester,
  ) async {
    final state = buildState();
    final session = state.story(1)!;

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
                      name: '/reader',
                      arguments: {'story_id': 1},
                    ),
                    builder: (_) => StoryReaderScreen(state: state),
                  ),
                ),
                child: const Text('open reader'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open reader'));
    await pumpSettle(tester);

    // Page to the last page of the story.
    var guard = 0;
    while (find.text('Story Check').evaluate().isEmpty && guard < 30) {
      await tester.tap(find.text('Next'));
      await pumpSettle(tester);
      guard++;
    }
    expect(find.text('Story Check'), findsOneWidget);

    await tester.tap(find.text('Story Check'));
    await pumpSettle(tester);

    // Every question: tap the authored correct answer by its text. It must be
    // marked correct no matter where the shuffle put it.
    for (final q in session.exploreQuestions) {
      final correct = q.choices[q.answer];
      final card = find.widgetWithText(StorybookOptionCard, correct);
      expect(
        card,
        findsOneWidget,
        reason: 'question ${q.id} shows its correct option "$correct"',
      );
      await tester.tap(card);
      await pumpSettle(tester);
      expect(
        find.text('Well read!'),
        findsOneWidget,
        reason:
            'question ${q.id}: tapping the correct option "$correct" must be '
            'judged correct, not judged against the shuffled position',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(StorybookDialog),
          matching: find.text('Continue'),
        ),
      );
      await pumpSettle(tester);
    }

    // The finished check hands over to the activities step.
    expect(find.text('Take Activities'), findsOneWidget);
  });

  testWidgets('the garden grows for the answer the learner tapped', (
    tester,
  ) async {
    var completed = 0;
    final session = makeSession(GameRegistry.wordGarden);
    final block = <String, dynamic>{
      'title': 'Grow the Word Garden',
      'intro': 'Help the seeds.',
      'items': [
        {
          'id': 'w1',
          'word': 'SUN',
          'prompt': 'Which one fits the sun plot?',
          'clue': 'Bright and warm.',
          'choices': ['Answer alpha', 'Answer beta', 'Answer gamma', 'Delta'],
          'answer': 0,
        },
        {
          'id': 'w2',
          'word': 'RAIN',
          'prompt': 'Which one fits the rain plot?',
          'clue': 'Falls from clouds.',
          'choices': ['Choice one', 'Choice two', 'Choice three', 'Four'],
          'answer': 2,
        },
        {
          'id': 'w3',
          'word': 'SOIL',
          'prompt': 'Which one fits the soil plot?',
          'clue': 'Under the plant.',
          'choices': ['Option A', 'Option B', 'Option C', 'Option D'],
          'answer': 3,
        },
      ],
      'questions': const [],
    };

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: WordGardenGame(
          block: block,
          session: session,
          onComplete: () => completed++,
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    const answers = ['Answer alpha', 'Choice three', 'Option D'];
    for (final answer in answers) {
      await tapAndPump(
        tester,
        find.widgetWithText(StorybookOptionCard, answer),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Your plant grew!'),
        findsOneWidget,
        reason: 'tapping the correct option "$answer" must grow the plant',
      );
      await tapDialogButton(tester, 'Continue');
    }

    expect(find.textContaining('Your garden grew'), findsOneWidget);
    expect(completed, 1);
    expect(session.score(), 1.0);
  });

  testWidgets('the main idea board judges its questions by the option shown', (
    tester,
  ) async {
    var completed = 0;
    final session = makeSession(GameRegistry.mainIdeaBoard);
    final block = <String, dynamic>{
      'title': 'Build the Main Idea',
      'intro': 'Build the board.',
      'ideas': [
        {'id': 'i1', 'text': 'The family helped each other', 'correct': true},
      ],
      'details': [
        {'id': 'd1', 'text': 'They shared the housework', 'correct': true},
      ],
      'questions': [
        {
          'id': 'q1',
          'prompt': 'Why is that the main idea?',
          'choices': ['First pick', 'Second pick', 'Third pick', 'Fourth'],
          'answer': 0,
        },
        {
          'id': 'q2',
          'prompt': 'Which detail shows it?',
          'choices': ['Alpha detail', 'Beta detail', 'Gamma detail', 'Delta'],
          'answer': 2,
        },
        {
          'id': 'q3',
          'prompt': 'What is the story mostly about?',
          'choices': ['Red choice', 'Blue choice', 'Green choice', 'Black'],
          'answer': 3,
        },
      ],
    };

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MainIdeaBoardGame(
          block: block,
          session: session,
          onComplete: () => completed++,
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapAndPump(
      tester,
      find.widgetWithText(StorybookOptionCard, 'The family helped each other'),
    );
    await tester.pumpAndSettle();
    expect(find.text('That is the main idea!'), findsOneWidget);
    await tapDialogButton(tester, 'Continue');

    await tapAndPump(
      tester,
      find.widgetWithText(StorybookOptionCard, 'They shared the housework'),
    );
    await tester.pumpAndSettle();
    expect(find.text('The detail fits!'), findsOneWidget);
    await tapDialogButton(tester, 'Continue');

    const answers = ['First pick', 'Gamma detail', 'Black'];
    for (final answer in answers) {
      await tapAndPump(
        tester,
        find.widgetWithText(StorybookOptionCard, answer),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Correct!'),
        findsOneWidget,
        reason: 'tapping the correct option "$answer" must be judged correct',
      );
      await tapDialogButton(tester, 'Continue');
    }

    expect(
      find.textContaining('Your main idea board is finished'),
      findsOneWidget,
    );
    expect(completed, 1);
  });

  testWidgets('the treasure chest opens for the answer the learner tapped', (
    tester,
  ) async {
    var completed = 0;
    final session = makeSession(GameRegistry.treasureQuest);
    final block = <String, dynamic>{
      'title': 'The Story Treasure Quest',
      'stops': [
        {
          'id': 't1',
          'prompt': 'Who helped the neighbor?',
          'place': 'the yard',
          'choices': ['Jio', 'The neighbor', 'A stranger', 'Nobody'],
          'answer': 1,
        },
        {
          'id': 't2',
          'prompt': 'Where did they go first?',
          'place': 'the gate',
          'choices': ['The market', 'The church', 'The gate', 'The river'],
          'answer': 2,
        },
        {
          'id': 't3',
          'prompt': 'Why did they hurry?',
          'place': 'the path',
          'choices': ['To rest', 'To play', 'To meet a friend', 'The rain'],
          'answer': 3,
        },
      ],
    };

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: TreasureQuestGame(
          block: block,
          session: session,
          onComplete: () => completed++,
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    const answers = ['The neighbor', 'The gate', 'The rain'];
    for (final answer in answers) {
      await tapAndPump(
        tester,
        find.widgetWithText(StorybookOptionCard, answer),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('The chest opens!'),
        findsOneWidget,
        reason: 'tapping the correct option "$answer" must open the chest',
      );
      await tapDialogButton(tester, 'Continue');
    }

    expect(find.textContaining('You reached the end'), findsOneWidget);
    expect(completed, 1);
    expect(session.score(), 1.0);
  });

  testWidgets('the sentence builder judges its questions by the option shown', (
    tester,
  ) async {
    var completed = 0;
    final session = makeSession(GameRegistry.sentenceBuilder);
    final block = <String, dynamic>{
      'title': 'Tap to Make a Sentence',
      'sentences': [
        {
          'id': 's1',
          'words': ['The', 'children', 'helped'],
          'answer': ['The', 'children', 'helped'],
          'meaning': 'The children helped.',
        },
      ],
      'questions': [
        {
          'id': 'q1',
          'prompt': 'Who helped in the story?',
          'choices': ['The children', 'The teacher', 'The neighbor', 'Nobody'],
          'answer': 0,
        },
        {
          'id': 'q2',
          'prompt': 'What did they do?',
          'choices': ['Ran away', 'Slept well', 'Helped a lot', 'Waited'],
          'answer': 2,
        },
        {
          'id': 'q3',
          'prompt': 'How did the story end?',
          'choices': ['With a storm', 'With a game', 'With a song', 'Kindly'],
          'answer': 3,
        },
      ],
    };

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: SentenceBuilderGame(
          block: block,
          session: session,
          onComplete: () => completed++,
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapAndPump(tester, find.text('The'));
    await tapAndPump(tester, find.text('children'));
    await tapAndPump(tester, find.text('helped'));
    await tapAndPump(tester, find.text('Check Sentence'));
    await tester.pumpAndSettle();
    expect(find.text('A perfect sentence!'), findsOneWidget);
    await tapDialogButton(tester, 'Continue');

    const answers = ['The children', 'Helped a lot', 'Kindly'];
    for (final answer in answers) {
      await tapAndPump(
        tester,
        find.widgetWithText(StorybookOptionCard, answer),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Correct!'),
        findsOneWidget,
        reason: 'tapping the correct option "$answer" must be judged correct',
      );
      await tapDialogButton(tester, 'Continue');
    }

    expect(find.textContaining('You made'), findsOneWidget);
    expect(completed, 1);
    expect(session.score(), 1.0);
  });

  testWidgets('the mission board judges its questions by the option shown', (
    tester,
  ) async {
    var completed = 0;
    final session = makeSession(GameRegistry.missionBoard);
    final block = <String, dynamic>{
      'title': 'Barangay Mission Board',
      'missions': [
        {
          'id': 'm1',
          'task': 'The neighbor needed help',
          'person': 'Jio',
          'actions': ['Shared the harvest', 'Did nothing'],
          'answer': 1,
        },
      ],
      'questions': [
        {
          'id': 'q1',
          'prompt': 'Who helped the neighbor?',
          'choices': ['Jio', 'The neighbor', 'A visitor', 'No one'],
          'answer': 0,
        },
        {
          'id': 'q2',
          'prompt': 'What did Jio do?',
          'choices': ['Left early', 'Shared food', 'Slept late', 'Ran away'],
          'answer': 1,
        },
        {
          'id': 'q3',
          'prompt': 'Why is helping important?',
          'choices': ['It is not', 'For praise', 'It binds us', 'For points'],
          'answer': 2,
        },
      ],
    };

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MissionBoardGame(
          block: block,
          session: session,
          onComplete: () => completed++,
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapAndPump(tester, find.text('Jio'));
    await tester.pumpAndSettle();
    await tapAndPump(
      tester,
      find.widgetWithText(StorybookOptionCard, 'Did nothing'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Task complete!'), findsOneWidget);
    await tapDialogButton(tester, 'Continue');

    const answers = ['Jio', 'Shared food', 'It binds us'];
    for (final answer in answers) {
      await tapAndPump(
        tester,
        find.widgetWithText(StorybookOptionCard, answer),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Correct!'),
        findsOneWidget,
        reason: 'tapping the correct option "$answer" must be judged correct',
      );
      await tapDialogButton(tester, 'Continue');
    }

    expect(
      find.textContaining('Every task on the board is complete'),
      findsOneWidget,
    );
    expect(completed, 1);
    expect(session.score(), 1.0);
  });

  testWidgets(
    'the picture order game judges its questions by the option shown',
    (tester) async {
      var completed = 0;
      final session = makeSession(GameRegistry.pictureOrder);
      final block = <String, dynamic>{
        'title': 'Put the Pictures in Order',
        'intro': 'Four illustrated cards.',
        'cards': [
          {'id': 'c1', 'text': 'First', 'label': 'A'},
          {'id': 'c2', 'text': 'Second', 'label': 'B'},
        ],
        'questions': [
          {
            'id': 'q1',
            'prompt': 'What happened first?',
            'choices': [
              'First choice',
              'Second choice',
              'Third choice',
              'Fourth',
            ],
            'answer': 0,
          },
          {
            'id': 'q2',
            'prompt': 'What happened next?',
            'choices': ['Alpha', 'Beta', 'Gamma', 'Delta'],
            'answer': 2,
          },
          {
            'id': 'q3',
            'prompt': 'How did it end?',
            'choices': ['Red', 'Blue', 'Green', 'Black'],
            'answer': 3,
          },
        ],
      };

      tester.view.physicalSize = testSurface;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: PictureOrderGame(
            block: block,
            session: session,
            onComplete: () => completed++,
            onExit: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Put the pictures in the right order.
      await tapAndPump(tester, find.text('First'));
      await tester.pumpAndSettle();
      await tapAndPump(tester, find.text('Place a picture here').first);
      await tester.pumpAndSettle();
      await tapAndPump(tester, find.text('Second'));
      await tester.pumpAndSettle();
      await tapAndPump(tester, find.text('Place a picture here').first);
      await tester.pumpAndSettle();
      await tapAndPump(tester, find.text('Check Order'));
      await tester.pumpAndSettle();
      expect(find.text('The order is right!'), findsOneWidget);
      await tapDialogButton(tester, 'Continue');
      await tester.pumpAndSettle();

      const answers = ['First choice', 'Gamma', 'Black'];
      for (final answer in answers) {
        await tapAndPump(
          tester,
          find.widgetWithText(StorybookOptionCard, answer),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Correct!'),
          findsOneWidget,
          reason: 'tapping the correct option "$answer" must be judged correct',
        );
        await tapDialogButton(tester, 'Continue');
      }

      expect(completed, 1);
      expect(session.score(), 1.0);
    },
  );

  test('every session question keeps at least two distinct options', () {
    // The shuffling helper removes duplicate options so an answer is never
    // ambiguous. That is only safe while the authored content offers at least
    // two distinct choices, so guard it for the sessions that are ready.
    final ready = stories.where((s) => s.contentReady);
    for (final story in ready) {
      for (final q in story.exploreQuestions) {
        expect(
          q.choices.toSet().length,
          greaterThanOrEqualTo(2),
          reason: '${story.title} / ${q.id}',
        );
      }
      final block = story.gameContent.entries.isNotEmpty
          ? story.gameContent.values.first
          : null;
      if (block is Map<String, dynamic>) {
        for (final key in ['questions', 'items', 'stops']) {
          final list = block[key];
          if (list is! List) continue;
          for (final raw in list) {
            if (raw is! Map) continue;
            final choices = raw['choices'];
            if (choices is! List) continue;
            final values = choices.map((e) => '$e').toSet();
            expect(
              values.length,
              greaterThanOrEqualTo(2),
              reason: '${story.title} / $key',
            );
          }
        }
      }
    }
  });
}
