import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/games/session_game.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/game_screen.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/state/learning_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Asset reads happen once, outside the fake-async test zone.
  late List<StoryData> stories;
  setUpAll(() async {
    stories = await ContentService().loadStories();
  });

  LearningState buildState() {
    final state = LearningState();
    state.stories = stories;
    state.students.add(StudentRecord(id: 's1', name: 'Ana'));
    state.activeStudentId = 's1';
    return state;
  }

  for (final entry in SessionGame.sessionGames.entries) {
    final id = entry.value;
    final session = entry.key;
    testWidgets('$id opens with its own shell and hint ladder', (tester) async {
      final story = stories.firstWhere((s) => s.id == session);
      // Every session now carries its own source content, so an empty deck is
      // a content fault, not an expected pending state.
      expect(story.contentReady, isTrue);
      expect(
        story.hasGameContent(id),
        isTrue,
        reason: 'session $session has no $id content',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            state: buildState(),
            initialGameId: id,
            initialStoryId: session,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text(GameRegistry.byId(id)!.title), findsWidgets);
      expect(find.textContaining('Hint'), findsOneWidget);
    });
  }

  for (final id in const [
    'story_match',
    'reading_hunt',
    'word_quest',
    'build_story',
    'adventure_maze',
    'story_path',
    'clue_collector',
    'story_maker',
  ]) {
    testWidgets('$id still opens from the extra practice story', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            state: buildState(),
            initialGameId: id,
            initialStoryId: 9,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text(GameRegistry.byId(id)!.title), findsWidgets);
    });
  }

  testWidgets('the word hunt shows its letter grid and five story words', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          state: buildState(),
          initialGameId: 'word_hunt',
          initialStoryId: 4,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('Found 0 of 5 words.'), findsOneWidget);
    expect(find.text('A word track'), findsNothing);
    for (final word in const [
      'UNFAMILIAR',
      'EXPLAINED',
      'PARAGRAPH',
      'CLUE',
      'CONFUSED',
    ]) {
      expect(
        find.text(word),
        findsOneWidget,
        reason: 'the target word $word must be shown above the grid',
      );
    }
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith('word-hunt-'),
      ),
      findsWidgets,
      reason: 'the restored letter grid must render letter cells',
    );
    expect(
      find.textContaining('Hold and slide across the letters'),
      findsOneWidget,
    );
    expect(find.text('Word Hunt'), findsWidgets);
  });

  testWidgets('the word search shows its grid and its target words', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          state: buildState(),
          initialGameId: 'word_search',
          initialStoryId: 2,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('KINDNESS'), findsOneWidget);
    expect(
      find.text('Touch and slide across the letters to spell each word. You can also tap letters if needed.'),
      findsOneWidget,
    );
  });

  testWidgets('the main idea board shows its three idea cards', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          state: buildState(),
          initialGameId: 'main_idea_board',
          initialStoryId: 1,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('The family helped one another clean their home.'),
      findsOneWidget,
    );
    expect(find.text('The family bought a new house.'), findsOneWidget);
    expect(find.text('Build the Main Idea'), findsWidgets);
  });

  testWidgets('the picture order game shows its four spaces', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          state: buildState(),
          initialGameId: 'picture_order',
          initialStoryId: 3,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Place a picture here'), findsNWidgets(4));
    expect(find.text('Check Order'), findsOneWidget);
  });

  testWidgets('every game fits a 360 px phone without overflowing', (
    tester,
  ) async {
    // The word search once built its letter grid without leaving room for the
    // tile margins, so the grid was 24 px wider than the phone and logged a
    // RenderFlex overflow. This walks all eight designated games at the
    // narrowest supported width so that class of defect cannot return quietly.
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final entry in SessionGame.sessionGames.entries) {
      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            state: buildState(),
            initialGameId: entry.value,
            initialStoryId: entry.key,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.takeException(),
        isNull,
        reason: '${entry.value} overflowed at 360 px',
      );
    }
  });
}
