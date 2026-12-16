import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/services/game_session.dart';
import 'package:q_tales/games/main_idea_board_game.dart';
import 'package:q_tales/games/mission_board_game.dart';
import 'package:q_tales/games/picture_order_game.dart';
import 'package:q_tales/games/sentence_builder_game.dart';
import 'package:q_tales/games/treasure_quest_game.dart';
import 'package:q_tales/games/word_garden_game.dart';
import 'package:q_tales/games/word_hunt_game.dart';
import 'package:q_tales/games/word_search_game.dart';
import 'package:q_tales/ui/design/storybook_widgets.dart';
import 'package:q_tales/ui/illustration_view.dart';

/// Game mechanics, updated for single-attempt assessment behavior:
/// wrong completed responses are recorded as incorrect (not scored as correct),
/// show feedback/correct answer where applicable, and proceed (no forced retry).
/// Correct responses are still accepted and scored.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const Size testSurface = Size(800, 2400);

  GameSession makeSession(String gameId) => GameSession(
        definition: GameRegistry.byId(gameId)!,
        storyId: 1,
        studentId: 's1',
      );

  Future<void> tapAndPump(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump();
  }

  Future<void> tapDialog(WidgetTester tester, String label) async {
    await tapAndPump(
      tester,
      find.descendant(of: find.byType(StorybookDialog), matching: find.text(label)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('picture order: wrong submission recorded (not scored correct), shows correct order, proceeds (single attempt)', (tester) async {
    var completed = 0;
    final session = makeSession(GameRegistry.pictureOrder);
    final block = <String, dynamic>{
      'title': 'Put the Pictures in Order',
      'intro': 'Four illustrated cards.',
      'cards': [
        {'id': 'c1', 'text': 'First', 'label': 'A'},
        {'id': 'c2', 'text': 'Second', 'label': 'B'},
      ],
      'questions': const [],
    };

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: PictureOrderGame(block: block, session: session, onComplete: () => completed++, onExit: () {})));
    await tester.pumpAndSettle();

    // Wrong order, check
    await tapAndPump(tester, find.text('Second'));
    await tapAndPump(tester, find.text('Place a picture here').first);
    await tapAndPump(tester, find.text('First'));
    await tapAndPump(tester, find.text('Place a picture here').first);
    await tapAndPump(tester, find.text('Check Order'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Order recorded').evaluate().isNotEmpty || find.textContaining('Correct order').evaluate().isNotEmpty, isTrue);
    expect(session.correct, 0, reason: 'wrong order must not be scored as correct');
    expect(session.incorrect, greaterThan(0));

    await tapDialog(tester, 'Continue');
    await tester.pumpAndSettle();
    // Proceeds (single attempt); completes because no questions
    expect(completed, 1);
  });

  testWidgets('word garden: wrong answer records miss (no plant grows), proceeds; correct grows plant', (tester) async {
    var completed = 0;
    final session = makeSession(GameRegistry.wordGarden);
    final block = <String, dynamic>{
      'title': 'Grow the Word Garden',
      'intro': 'Help the seed.',
      'items': [
        {
          'id': 'w1', 'word': 'CARE', 'prompt': 'What does care mean?',
          'clue': 'Being kind.', 'choices': ['Water the flowers', 'Water the plants'], 'answer': 1,
        },
        {
          'id': 'w2', 'word': 'KIND', 'prompt': 'What does kind mean?',
          'clue': 'Nice.', 'choices': ['Mean', 'Nice'], 'answer': 1,
        },
      ],
      'questions': const [],
    };

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: WordGardenGame(block: block, session: session, onComplete: () => completed++, onExit: () {})));
    await tester.pumpAndSettle();

    expect(find.text('seed'), findsNWidgets(2));
    // Wrong answer — single attempt, no plant, proceeds
    await tapAndPump(tester, find.widgetWithText(StorybookOptionCard, 'Water the flowers'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Answer recorded').evaluate().isNotEmpty || find.textContaining('Correct answer').evaluate().isNotEmpty, isTrue);
    expect(session.incorrect, greaterThan(0));
    expect(session.correct, 0);
    await tapDialog(tester, 'Continue');
    // Proceeds to item 2; first seed still not grown
    expect(find.text('What does kind mean?'), findsOneWidget);

    // Correct answer grows plant
    await tapAndPump(tester, find.widgetWithText(StorybookOptionCard, 'Nice'));
    await tester.pumpAndSettle();
    expect(find.text('Your plant grew!'), findsOneWidget);
    await tapDialog(tester, 'Continue');
    expect(completed, 1);
    expect(session.correct, 1);
  });

  testWidgets('sentence builder: wrong submission recorded (not scored correct), proceeds; correct accepted', (tester) async {
    var completed = 0;
    final session = makeSession(GameRegistry.sentenceBuilder);
    final block = <String, dynamic>{
      'title': 'Tap to Make a Sentence',
      'sentences': [
        {'id': 's1', 'words': ['The', 'children', 'helped'], 'answer': ['The', 'children', 'helped'], 'meaning': 'The children helped.'},
        {'id': 's2', 'words': ['We', 'play'], 'answer': ['We', 'play'], 'meaning': 'We play.'},
      ],
      'questions': const [],
    };

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: SentenceBuilderGame(block: block, session: session, onComplete: () => completed++, onExit: () {})));
    await tester.pumpAndSettle();

    // Wrong order submission
    await tapAndPump(tester, find.text('children'));
    await tapAndPump(tester, find.text('The'));
    await tapAndPump(tester, find.text('helped'));
    await tapAndPump(tester, find.text('Check Sentence'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sentence recorded').evaluate().isNotEmpty || find.textContaining('Correct sentence').evaluate().isNotEmpty, isTrue);
    expect(session.incorrect, greaterThan(0));
    expect(session.correct, 0);
    await tapDialog(tester, 'Continue');
    // Proceeds to sentence 2 (single attempt)
    expect(find.text('We play.'), findsWidgets);

    await tapAndPump(tester, find.text('We'));
    await tapAndPump(tester, find.text('play'));
    await tapAndPump(tester, find.text('Check Sentence'));
    await tester.pumpAndSettle();
    expect(find.text('A perfect sentence!'), findsOneWidget);
    await tapDialog(tester, 'Continue');
    expect(completed, 1);
    expect(session.correct, 1);
  });

  testWidgets('mission board task: wrong action recorded (not scored correct), task answered/proceeds; correct works', (tester) async {
    var completed = 0;
    final session = makeSession(GameRegistry.missionBoard);
    final block = <String, dynamic>{
      'title': 'Barangay Mission Board',
      'missions': [
        {'id': 'm1', 'task': 'The neighbor needed help', 'person': 'Jio', 'actions': ['Shared the harvest', 'Did nothing'], 'answer': 1},
        {'id': 'm2', 'task': 'Clean up', 'person': 'Ana', 'actions': ['Helped', 'Ignored'], 'answer': 0},
      ],
      'questions': const [],
    };

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: MissionBoardGame(block: block, session: session, onComplete: () => completed++, onExit: () {})));
    await tester.pumpAndSettle();

    await tapAndPump(tester, find.text('Jio')); await tester.pumpAndSettle();
    await tapAndPump(tester, find.widgetWithText(StorybookOptionCard, 'Shared the harvest'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Task recorded').evaluate().isNotEmpty || find.textContaining('Correct answer').evaluate().isNotEmpty, isTrue);
    expect(session.incorrect, greaterThan(0));
    expect(session.correct, 0);
    await tapDialog(tester, 'Continue');
    // Task 1 answered (incorrect) — proceeds; task 2 still available
    expect(find.text('Tasks finished: 1 of 2'), findsOneWidget);

    await tapAndPump(tester, find.text('Ana')); await tester.pumpAndSettle();
    await tapAndPump(tester, find.widgetWithText(StorybookOptionCard, 'Helped'));
    await tester.pumpAndSettle();
    expect(find.text('Task complete!'), findsOneWidget);
    await tapDialog(tester, 'Continue');
    expect(completed, 1);
    expect(session.correct, 1);
  });

  testWidgets('treasure quest: wrong answer recorded (miss), proceeds to next stop (single attempt)', (tester) async {
    var completed = 0;
    final session = makeSession(GameRegistry.treasureQuest);
    final block = <String, dynamic>{
      'title': 'The Story Treasure Quest',
      'stops': [
        {'id': 't1', 'prompt': 'Who helped the neighbor?', 'place': 'the yard', 'choices': ['Jio', 'The neighbor'], 'answer': 0},
        {'id': 't2', 'prompt': 'Where?', 'place': 'home', 'choices': ['Home', 'Away'], 'answer': 0},
      ],
    };

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: TreasureQuestGame(block: block, session: session, onComplete: () => completed++, onExit: () {})));
    await tester.pumpAndSettle();

    // Wrong answer — single attempt, chest not opened for score, proceeds
    await tapAndPump(tester, find.widgetWithText(StorybookOptionCard, 'The neighbor'));
    await tester.pumpAndSettle();
    expect(find.textContaining('The chest stays shut').evaluate().isNotEmpty || find.textContaining('Correct answer').evaluate().isNotEmpty, isTrue);
    expect(session.incorrect, greaterThan(0));
    expect(session.correct, 0);
    await tapDialog(tester, 'Continue');
    // Proceeds to stop 2
    expect(find.text('Where?'), findsOneWidget);

    await tapAndPump(tester, find.widgetWithText(StorybookOptionCard, 'Home'));
    await tester.pumpAndSettle();
    expect(find.text('The chest opens!'), findsOneWidget);
    await tapDialog(tester, 'Continue');
    expect(completed, 1);
    expect(session.correct, 1);
  });

  testWidgets('main idea board: correct idea/detail and question accepted; wrong question single-attempt proceeds', (tester) async {
    var completed = 0;
    final session = makeSession(GameRegistry.mainIdeaBoard);
    final block = <String, dynamic>{
      'title': 'Build the Main Idea',
      'intro': 'Build the board.',
      'ideas': [{'id': 'i1', 'text': 'The family helped each other', 'correct': true}],
      'details': [{'id': 'd1', 'text': 'They shared the housework', 'correct': true}],
      'questions': [
        {'id': 'q1', 'prompt': 'Why is that the main idea?', 'choices': ['Helping is good', 'No reason'], 'answer': 0},
      ],
    };

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: MainIdeaBoardGame(block: block, session: session, onComplete: () => completed++, onExit: () {})));
    await tester.pumpAndSettle();

    await tapAndPump(tester, find.widgetWithText(StorybookOptionCard, 'The family helped each other'));
    await tester.pumpAndSettle();
    expect(find.text('That is the main idea!'), findsOneWidget);
    await tapDialog(tester, 'Continue');

    await tapAndPump(tester, find.widgetWithText(StorybookOptionCard, 'They shared the housework'));
    await tester.pumpAndSettle();
    expect(find.text('The detail fits!'), findsOneWidget);
    await tapDialog(tester, 'Continue');

    await tapAndPump(tester, find.widgetWithText(StorybookOptionCard, 'Helping is good'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    await tapDialog(tester, 'Continue');
    expect(find.textContaining('Your main idea board is finished'), findsOneWidget);
    expect(completed, 1);
  });

  testWidgets('the word search opens its questions after the last word', (tester) async {
    var completed = 0;
    final session = makeSession(GameRegistry.wordSearch);
    const words = ['HELP', 'KIND'];
    final block = <String, dynamic>{
      'title': 'Word Search',
      'grid_size': 8,
      'words': [
        {'id': 'w1', 'word': 'HELP', 'meaning': 'assist'},
        {'id': 'w2', 'word': 'KIND', 'meaning': 'caring'},
      ],
      'questions': [
        {'id': 'q1', 'prompt': 'Who helped the neighbor?', 'choices': ['Jio', 'Katelyn'], 'answer': 0, 'explanation': 'Jio helped the neighbor.'},
      ],
    };
    final grid = WordSearchGrid.build(words, seed: 42, size: 8);

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: WordSearchGame(block: block, session: session, seed: 42, onComplete: () => completed++, onExit: () {})));
    await tester.pumpAndSettle();

    for (var i = 0; i < words.length; i++) {
      final cells = grid.placements[words[i]]!;
      final order = i.isEven ? cells : cells.reversed;
      for (final cell in order) {
        await tapAndPump(tester, find.byKey(ValueKey('word-search-${cell.row}-${cell.column}')));
      }
    }
    await tester.pumpAndSettle();

    expect(find.textContaining('All the words are found'), findsOneWidget);
    expect(find.text('Who helped the neighbor?'), findsOneWidget);
    await tapAndPump(tester, find.widgetWithText(StorybookOptionCard, 'Jio'));
    await tester.pumpAndSettle();
    expect(find.text('Well spotted!'), findsOneWidget);
    await tapDialog(tester, 'Continue');
    expect(completed, 1);
    expect(session.score(), 1.0);
  });

  testWidgets('the word search rejects a scattered selection', (tester) async {
    final session = makeSession(GameRegistry.wordSearch);
    final block = <String, dynamic>{
      'title': 'Word Search', 'grid_size': 8,
      'words': [{'id': 'w1', 'word': 'HELP', 'meaning': 'assist'}],
      'questions': [{'id': 'q1', 'prompt': 'Who helped the neighbor?', 'choices': ['Jio', 'Katelyn'], 'answer': 0}],
    };
    final grid = WordSearchGrid.build(const ['HELP'], seed: 42, size: 8);

    final byLetter = <String, List<GridCell>>{};
    for (var r = 0; r < grid.size; r++) {
      for (var c = 0; c < grid.size; c++) {
        byLetter.putIfAbsent(grid.letterAt(r, c), () => <GridCell>[]).add(GridCell(c, r));
      }
    }
    final chosen = <GridCell>[];
    bool touching(GridCell a, GridCell b) => (a.row - b.row).abs() <= 1 && (a.column - b.column).abs() <= 1;
    bool search(int index) {
      if (index == 4) return true;
      for (final cell in byLetter['HELP'[index]] ?? const <GridCell>[]) {
        if (chosen.isNotEmpty && touching(chosen.last, cell)) continue;
        chosen.add(cell);
        if (search(index + 1)) return true;
        chosen.removeLast();
      }
      return false;
    }
    expect(search(0), isTrue, reason: 'the grid needs four separated letters');

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: WordSearchGame(block: block, session: session, seed: 42, onComplete: () {}, onExit: () {})));
    await tester.pumpAndSettle();

    for (final cell in chosen) {
      await tapAndPump(tester, find.byKey(ValueKey('word-search-${cell.row}-${cell.column}')));
    }
    await tester.pumpAndSettle();

    expect(find.text('You found HELP!'), findsNothing);
    expect(session.answered, 0);
    expect(session.score(), 0);
  });

  testWidgets('the word hunt traces a grid word without scoring it, then scores the questions', (tester) async {
    var completed = 0;
    final session = makeSession(GameRegistry.wordHunt);
    final block = <String, dynamic>{
      'title': 'Word Hunt', 'intro': 'Trace each hidden word.',
      'words': [{'id': 'w1', 'word': 'clue', 'meaning': 'a hint', 'clue': 'The teacher gave a clue.', 'options': ['a loud noise', 'a hint']}],
      'questions': [{'id': 'q1', 'prompt': 'What does a clue do?', 'choices': ['It helps you understand.', 'It hides the answer.'], 'answer': 0, 'explanation': 'A clue helps you understand.'}],
    };

    final letters = List.generate(8, (_) => List.filled(8, 'X'));
    const path = [HuntCell(1, 0), HuntCell(1, 1), HuntCell(1, 2), HuntCell(1, 3)];
    const word = 'CLUE';
    for (var i = 0; i < path.length; i++) {
      letters[path[i].row][path[i].column] = word[i];
    }
    final grid = WordHuntGrid(
      size: 8,
      letters: letters,
      placements: const {'CLUE': path},
    );

    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: WordHuntGame(block: block, session: session, grid: grid, onComplete: () => completed++, onExit: () {})));
    await tester.pumpAndSettle();

    final start = tester.getCenter(find.byKey(const ValueKey('word-hunt-1-0')));
    final gesture = await tester.startGesture(start, kind: PointerDeviceKind.touch);
    await tester.pump(const Duration(milliseconds: 30));
    for (var i = 1; i < path.length; i++) {
      await gesture.moveTo(tester.getCenter(find.byKey(ValueKey('word-hunt-${path[i].row}-${path[i].column}'))));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.text('What does a clue do?'), findsOneWidget);
    expect(session.answered, 0, reason: 'finding a grid word must not add a scored item');
    await tapAndPump(tester, find.widgetWithText(StorybookOptionCard, 'It helps you understand.'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    await tapDialog(tester, 'Continue');

    expect(completed, 1);
    expect(session.answered, 1);
    expect(session.score(), 1.0);
  });

  Future<void> dragWord(WidgetTester tester, Iterable<GridCell> cells) async {
    final list = cells.toList();
    if (list.isEmpty) return;
    Finder k(GridCell c) => find.byKey(ValueKey('word-search-${c.row}-${c.column}'));
    final start = tester.getCenter(k(list.first));
    final gesture = await tester.startGesture(start, kind: PointerDeviceKind.touch);
    await tester.pump(const Duration(milliseconds: 30));
    for (var i = 1; i < list.length; i++) {
      await gesture.moveTo(tester.getCenter(k(list[i])));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
  }

  Future<void> dragWordMouse(WidgetTester tester, Iterable<GridCell> cells) async {
    final list = cells.toList();
    if (list.isEmpty) return;
    Finder k(GridCell c) => find.byKey(ValueKey('word-search-${c.row}-${c.column}'));
    final start = tester.getCenter(k(list.first));
    final gesture = await tester.startGesture(start, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 30));
    for (var i = 1; i < list.length; i++) {
      await gesture.moveTo(tester.getCenter(k(list[i])));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
  }

  testWidgets('word search: continuous drag selects word and validates on release (touch)', (tester) async {
    var completed = 0;
    final session = makeSession(GameRegistry.wordSearch);
    final block = <String, dynamic>{
      'title': 'Word Search', 'grid_size': 8,
      'words': [{'id': 'w1', 'word': 'HELP', 'meaning': 'assist'}],
      'questions': const [],
    };
    final grid = WordSearchGrid.build(const ['HELP'], seed: 42, size: 8);
    final cells = grid.placements['HELP']!;
    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: WordSearchGame(block: block, session: session, seed: 42, onComplete: () => completed++, onExit: () {})));
    await tester.pumpAndSettle();
    await dragWord(tester, cells);
    await tester.pumpAndSettle();
    expect(find.text('You found HELP!'), findsOneWidget);
    expect(session.correct, greaterThanOrEqualTo(1));
    // no-questions path: word is found/scored; completion follows existing flow
  });

  testWidgets('word search: reverse-direction drag selection works', (tester) async {
    final session = makeSession(GameRegistry.wordSearch);
    final block = <String, dynamic>{
      'title': 'Word Search', 'grid_size': 8,
      'words': [{'id': 'w1', 'word': 'HELP', 'meaning': 'assist'}],
      'questions': const [],
    };
    final grid = WordSearchGrid.build(const ['HELP'], seed: 42, size: 8);
    final cells = grid.placements['HELP']!.reversed.toList();
    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: WordSearchGame(block: block, session: session, seed: 42, onComplete: () {}, onExit: () {})));
    await tester.pumpAndSettle();
    await dragWord(tester, cells);
    await tester.pumpAndSettle();
    expect(find.text('You found HELP!'), findsOneWidget);
  });

  testWidgets('word search: vertical drag selection works', (tester) async {
    final session = makeSession(GameRegistry.wordSearch);
    final block = <String, dynamic>{
      'title': 'Word Search', 'grid_size': 8,
      'words': [{'id': 'w1', 'word': 'CAT', 'meaning': 'pet'}],
      'questions': const [],
    };
    final letters = List.generate(8, (_) => List.filled(8, 'X'));
    // vertical CAT down column 2, rows 1-3
    letters[1][2] = 'C'; letters[2][2] = 'A'; letters[3][2] = 'T';
    final grid = WordSearchGrid(size: 8, letters: letters, placements: {
      'CAT': [GridCell(2, 1), GridCell(2, 2), GridCell(2, 3)],
    });
    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: WordSearchGame(block: block, session: session, grid: grid, onComplete: () {}, onExit: () {})));
    await tester.pumpAndSettle();
    await dragWord(tester, [GridCell(2, 1), GridCell(2, 2), GridCell(2, 3)]);
    await tester.pumpAndSettle();
    expect(find.text('You found CAT!'), findsOneWidget);
  });

  testWidgets('word search: diagonal drag selection supported where path is contiguous', (tester) async {
    final session = makeSession(GameRegistry.wordSearch);
    final block = <String, dynamic>{
      'title': 'Word Search', 'grid_size': 6,
      'words': [{'id': 'w1', 'word': 'CAT', 'meaning': 'pet'}],
      'questions': const [],
    };
    final letters = List.generate(6, (_) => List.filled(6, 'X'));
    // diagonal CAT
    letters[1][1] = 'C'; letters[2][2] = 'A'; letters[3][3] = 'T';
    final grid = WordSearchGrid(size: 6, letters: letters, placements: {
      'CAT': [GridCell(1, 1), GridCell(2, 2), GridCell(3, 3)],
    });
    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: WordSearchGame(block: block, session: session, grid: grid, onComplete: () {}, onExit: () {})));
    await tester.pumpAndSettle();
    await dragWord(tester, [GridCell(1, 1), GridCell(2, 2), GridCell(3, 3)]);
    await tester.pumpAndSettle();
    expect(find.text('You found CAT!'), findsOneWidget);
  });

  testWidgets('word search: invalid non-contiguous/jump path does not score wrong word', (tester) async {
    final session = makeSession(GameRegistry.wordSearch);
    final block = <String, dynamic>{
      'title': 'Word Search', 'grid_size': 6,
      'words': [{'id': 'w1', 'word': 'CAT', 'meaning': 'pet'}],
      'questions': const [],
    };
    final letters = List.generate(6, (_) => List.filled(6, 'X'));
    letters[0][0] = 'C'; letters[0][1] = 'A'; letters[0][4] = 'T'; // T not contiguous
    // contiguous CAT exists at 0,0-0,1-0,2; T placed far away to simulate jump target
    letters[0][2] = 'T';
    final grid2 = WordSearchGrid(size: 6, letters: letters, placements: {
      'CAT': [GridCell(0, 0), GridCell(1, 0), GridCell(2, 0)],
    });
    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: WordSearchGame(block: block, session: session, grid: grid2, onComplete: () {}, onExit: () {})));
    await tester.pumpAndSettle();
    // Drag C,A then jump to non-adjacent T
    Finder k(GridCell c) => find.byKey(ValueKey('word-search-${c.row}-${c.column}'));
    final g = await tester.startGesture(tester.getCenter(k(GridCell(0, 0))), kind: PointerDeviceKind.touch);
    await tester.pump(const Duration(milliseconds: 30));
    await g.moveTo(tester.getCenter(k(GridCell(1, 0))));
    await tester.pump(const Duration(milliseconds: 16));
    await g.moveTo(tester.getCenter(k(GridCell(4, 0)))); // jump, should be ignored
    await tester.pump(const Duration(milliseconds: 16));
    await g.up();
    await tester.pumpAndSettle();
    expect(find.text('You found CAT!'), findsNothing);
    expect(session.answered, 0);
  });

  testWidgets('word search: duplicate drag scoring prevented', (tester) async {
    final session = makeSession(GameRegistry.wordSearch);
    final block = <String, dynamic>{
      'title': 'Word Search', 'grid_size': 8,
      'words': [
        {'id': 'w1', 'word': 'HELP', 'meaning': 'assist'},
        {'id': 'w2', 'word': 'KIND', 'meaning': 'caring'},
      ],
      'questions': const [],
    };
    final grid = WordSearchGrid.build(const ['HELP', 'KIND'], seed: 42, size: 8);
    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: WordSearchGame(block: block, session: session, seed: 42, onComplete: () {}, onExit: () {})));
    await tester.pumpAndSettle();
    await dragWord(tester, grid.placements['HELP']!);
    await tester.pumpAndSettle();
    expect(find.text('You found HELP!'), findsOneWidget);
    final scoreAfterFirst = session.answered;
    await dragWord(tester, grid.placements['HELP']!);
    await tester.pumpAndSettle();
    expect(find.textContaining('already found HELP'), findsOneWidget);
    expect(session.answered, scoreAfterFirst);
  });

  testWidgets('word search: mouse drag selects word (web pointer)', (tester) async {
    final session = makeSession(GameRegistry.wordSearch);
    final block = <String, dynamic>{
      'title': 'Word Search', 'grid_size': 8,
      'words': [{'id': 'w1', 'word': 'HELP', 'meaning': 'assist'}],
      'questions': const [],
    };
    final grid = WordSearchGrid.build(const ['HELP'], seed: 42, size: 8);
    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: WordSearchGame(block: block, session: session, seed: 42, onComplete: () {}, onExit: () {})));
    await tester.pumpAndSettle();
    await dragWordMouse(tester, grid.placements['HELP']!);
    await tester.pumpAndSettle();
    expect(find.text('You found HELP!'), findsOneWidget);
  });

  testWidgets('picture ordering: each card shows distinct story-aligned event illustration and correct sequence/scoring preserved', (tester) async {
    var completed = 0;
    final session = makeSession(GameRegistry.pictureOrder);
    final block = <String, dynamic>{
      'title': 'Put the Pictures in Order',
      'cards': [
        {'id': 'pic_a', 'label': 'A', 'text': 'John Marco, Rigie, and Reonah arrive at the church.', 'illustration': 'church'},
        {'id': 'pic_b', 'label': 'B', 'text': 'Sweet reminds the children to speak quietly.', 'illustration': 'church'},
        {'id': 'pic_c', 'label': 'C', 'text': 'Meldred helps an older visitor find a seat.', 'illustration': 'church'},
        {'id': 'pic_d', 'label': 'D', 'text': 'The visitor thanks Meldred, and the children continue their visit peacefully.', 'illustration': 'church'},
      ],
      'questions': [
        {'id': 'q1', 'prompt': 'What happened first?', 'choices': ['They arrived at church', 'They left'], 'answer': 0},
      ],
    };
    tester.view.physicalSize = testSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: PictureOrderGame(block: block, session: session, onComplete: () => completed++, onExit: () {})));
    await tester.pumpAndSettle();

    // Distinct story descriptions present (all 4 events represented)
    expect(find.text('John Marco, Rigie, and Reonah arrive at the church.'), findsWidgets);
    expect(find.text('Sweet reminds the children to speak quietly.'), findsWidgets);
    expect(find.text('Meldred helps an older visitor find a seat.'), findsWidgets);
    expect(find.text('The visitor thanks Meldred, and the children continue their visit peacefully.'), findsWidgets);
    // Each card renders an illustration surface (EnvironmentIllustration base) + overlay
    expect(find.byType(EnvironmentIllustration), findsAtLeastNWidgets(4));

    // Correct sequence still works (place by authored text in correct order A-D)
    const order = [
      'John Marco, Rigie, and Reonah arrive at the church.',
      'Sweet reminds the children to speak quietly.',
      'Meldred helps an older visitor find a seat.',
      'The visitor thanks Meldred, and the children continue their visit peacefully.',
    ];
    for (final text in order) {
      await tester.ensureVisible(find.text(text).last);
      await tapAndPump(tester, find.text(text).last);
      await tapAndPump(tester, find.text('Place a picture here').first);
    }
    await tapAndPump(tester, find.text('Check Order'));
    await tester.pumpAndSettle();
    expect(session.correct, greaterThanOrEqualTo(1), reason: 'correct picture sequence must be scored');
    // Success feedback shown (title may vary in copy) then continue to question.
    final continueBtn = find.descendant(of: find.byType(StorybookDialog), matching: find.text('Continue'));
    if (continueBtn.evaluate().isNotEmpty) {
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();
    }
    await tester.pumpAndSettle();
    expect(find.text('What happened first?'), findsOneWidget);
  });
}
