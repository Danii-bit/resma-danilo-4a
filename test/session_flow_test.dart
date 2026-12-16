import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/activity_host_screen.dart';
import 'package:q_tales/screens/game_screen.dart';
import 'package:q_tales/screens/story_reader_screen.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/ui/design/storybook_widgets.dart';

/// The journey itself, from the last practice activity to the reward game.
///
/// The eight session games keep their content in a map, while the older games
/// used a list of rounds. These tests protect both shapes and make sure the
/// game is not skipped after the final activity.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  /// A state whose fourth slot is deliberately marked as awaiting source.
  ///
  /// The real curriculum is complete, but the app's honest pending screens
  /// still need to work if a future session arrives without its source file.
  LearningState pendingState() {
    final state = buildState();
    state.stories = [
      for (final s in stories)
        if (s.id == 4)
          StoryData(
            id: 4,
            title: s.title,
            session: 4,
            contentReady: false,
            contentStatus: 'awaiting_source',
            contentNote:
                'The story text and answer key have not been supplied.',
            illustration: s.illustration,
            competency: s.competency,
            learnTitle: s.learnTitle,
            learnIntro: s.learnIntro,
            learnBody: s.learnBody,
          )
        else
          s,
    ];
    return state;
  }

  test('both game content shapes count as playable, empty ones do not', () {
    final session = stories.firstWhere((s) => s.id == 1);
    expect(session.hasGameContent('main_idea_board'), isTrue);
    expect(session.hasGameContent('word_search'), isFalse);

    final practice = stories.firstWhere((s) => s.id == 9);
    final legacyId = practice.gameContent.entries
        .firstWhere((e) => e.value is List && (e.value as List).isNotEmpty)
        .key;
    expect(practice.hasGameContent(legacyId), isTrue);
    expect(practice.hasGameContent('missing_game'), isFalse);
  });

  testWidgets('the last activity opens the session game, not the result', (
    tester,
  ) async {
    final state = buildState();
    final story = state.story(2)!;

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
                        'story_id': 2,
                        'index': 0,
                        'results': <Map<String, dynamic>>[],
                      },
                    ),
                    builder: (_) => ActivityHostScreen(state: state),
                  ),
                ),
                child: const Text('start journey'),
              ),
            ),
          ),
        ),
        onGenerateRoute: (settings) {
          if (settings.name == '/game') {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => GameScreen(state: state),
            );
          }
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
    await tester.tap(find.text('start journey'));
    await tester.pumpAndSettle();

    for (final act in story.activities) {
      final correct = act.choices[act.answer];
      final card = find.widgetWithText(StorybookOptionCard, correct);
      expect(card, findsOneWidget, reason: 'activity ${act.id}');
      await tester.tap(card);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
    }

    expect(find.byType(GameScreen), findsOneWidget);
    expect(find.byType(ActivityHostScreen), findsNothing);
    // Word Search is session 2's designated game, and it really did open.
    expect(find.text('KINDNESS'), findsOneWidget);
  });

  testWidgets('a pending session names its missing story in the reader', (
    tester,
  ) async {
    final state = pendingState();
    final pending = state.story(4)!;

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
                      arguments: {'story_id': 4},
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
    await tester.pumpAndSettle();

    expect(find.text('This story is not ready yet'), findsOneWidget);
    expect(find.text(pending.contentNote), findsOneWidget);
  });

  testWidgets('a pending session names its missing activities', (tester) async {
    final state = pendingState();
    final pending = state.story(4)!;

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
                        'story_id': 4,
                        'index': 0,
                        'results': <Map<String, dynamic>>[],
                      },
                    ),
                    builder: (_) => ActivityHostScreen(state: state),
                  ),
                ),
                child: const Text('open activity'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open activity'));
    await tester.pumpAndSettle();

    expect(find.text('This session is not ready yet'), findsOneWidget);
    expect(find.text(pending.contentNote), findsOneWidget);
  });
}
