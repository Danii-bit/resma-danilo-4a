import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/games/word_hunt_game.dart';
import 'package:q_tales/services/game_session.dart';
import 'package:q_tales/ui/design/q_tales_tokens.dart';
import 'package:q_tales/ui/design/storybook_widgets.dart';

const Size huntSurface = Size(800, 2600);

Map<String, dynamic> loadSession4() =>
    json.decode(File('assets/sessions/session_04.json').readAsStringSync())
        as Map<String, dynamic>;

Map<String, dynamic> huntBlock() =>
    (loadSession4()['game_content'] as Map)['word_hunt']
        as Map<String, dynamic>;

GameSession huntSession() => GameSession(
  definition: GameRegistry.byId(GameRegistry.wordHunt)!,
  storyId: 4,
  studentId: 'word-hunt-test',
);

void setupHuntView(WidgetTester tester) {
  tester.view.physicalSize = huntSurface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Finder huntCell(HuntCell cell) =>
    find.byKey(ValueKey('word-hunt-${cell.row}-${cell.column}'));

Future<void> dragHuntPath(
  WidgetTester tester,
  List<HuntCell> cells, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  if (cells.isEmpty) return;
  final gesture = await tester.startGesture(
    tester.getCenter(huntCell(cells.first)),
    kind: kind,
  );
  await tester.pump(const Duration(milliseconds: 30));
  for (var i = 1; i < cells.length; i++) {
    await gesture.moveTo(tester.getCenter(huntCell(cells[i])));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await gesture.up();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 80));
}

Future<void> tapHuntDialog(WidgetTester tester, String label) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.tap(
    find.descendant(
      of: find.byType(StorybookDialog),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

WordHuntGrid gridFromPath(String word, List<HuntCell> path, {int size = 8}) {
  final letters = List.generate(size, (_) => List.filled(size, 'X'));
  for (var i = 0; i < path.length; i++) {
    letters[path[i].row][path[i].column] = word[i];
  }
  return WordHuntGrid(
    size: size,
    letters: letters,
    placements: {word: path},
  );
}

const List<HuntCell> cluePath = [
  HuntCell(1, 0),
  HuntCell(1, 1),
  HuntCell(1, 2),
  HuntCell(1, 3),
];

const List<HuntCell> confusedPath = [
  HuntCell(6, 0),
  HuntCell(6, 1),
  HuntCell(6, 2),
  HuntCell(6, 3),
  HuntCell(6, 4),
  HuntCell(6, 5),
  HuntCell(6, 6),
  HuntCell(6, 7),
];

WordHuntGrid twoWordGrid() {
  final letters = List.generate(10, (_) => List.filled(10, 'X'));
  for (var i = 0; i < cluePath.length; i++) {
    letters[cluePath[i].row][cluePath[i].column] = 'CLUE'[i];
  }
  for (var i = 0; i < confusedPath.length; i++) {
    letters[confusedPath[i].row][confusedPath[i].column] = 'CONFUSED'[i];
  }
  return WordHuntGrid(
    size: 10,
    letters: letters,
    placements: const {
      'CLUE': cluePath,
      'CONFUSED': confusedPath,
    },
  );
}

Map<String, dynamic> oneWordBlock({String question = 'Which word did you find?'}) {
  return <String, dynamic>{
    'title': 'Word Hunt',
    'intro': 'Trace the hidden word.',
    'hint': 'Look at the letters carefully.',
    'words': [
      {
        'id': 'w_clue',
        'word': 'clue',
        'meaning': 'information that helps someone understand or solve something',
        'clue': 'She showed him a clue in the words next to it.',
        'options': const [
          'information that helps someone understand or solve something',
          'a kind of chair',
          'a loud sound',
        ],
      },
    ],
    'questions': [
      {
        'id': 'q1',
        'prompt': question,
        'choices': const ['Clue', 'Chair', 'Sound'],
        'answer': 0,
        'skill': 'vocabulary',
        'explanation': 'The hidden word was clue.',
      },
    ],
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('WordHuntGrid places all five S4 words in straight contiguous paths', () {
    final block = huntBlock();
    final words = (block['words'] as List)
        .map((word) => '${(word as Map)['word']}'.toUpperCase())
        .toList();
    expect(words, const [
      'UNFAMILIAR',
      'EXPLAINED',
      'PARAGRAPH',
      'CLUE',
      'CONFUSED',
    ]);

    final grid = WordHuntGrid.build(words, seed: 42);
    expect(grid.placements.keys.toSet(), words.toSet());

    for (final word in words) {
      final path = grid.placements[word]!;
      expect(path.length, word.length, reason: '$word needs one cell per letter');
      expect(
        path.map((cell) => grid.letterAt(cell.row, cell.column)).join(),
        word,
        reason: '$word must be spelled by its placement cells',
      );

      final stepRow = path[1].row - path[0].row;
      final stepColumn = path[1].column - path[0].column;
      expect(
        stepRow.abs() <= 1 &&
            stepColumn.abs() <= 1 &&
            (stepRow != 0 || stepColumn != 0),
        isTrue,
        reason: '$word must use one of the eight straight directions',
      );
      for (var i = 1; i < path.length; i++) {
        expect(
          path[i].row - path[i - 1].row,
          stepRow,
          reason: '$word must stay on its row line',
        );
        expect(
          path[i].column - path[i - 1].column,
          stepColumn,
          reason: '$word must stay on its column line',
        );
        expect(
          path[i].row >= 0 &&
              path[i].row < grid.size &&
              path[i].column >= 0 &&
              path[i].column < grid.size,
          isTrue,
        );
      }
    }
  });

  testWidgets(
    'word hunt: touch-traces all five story words, then runs the five single-attempt questions',
    (tester) async {
      setupHuntView(tester);
      final block = huntBlock();
      final words = (block['words'] as List)
          .map((word) => '${(word as Map)['word']}'.toUpperCase())
          .toList();
      final grid = WordHuntGrid.build(words, seed: 42);
      final session = huntSession();
      var completed = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: WordHuntGame(
            block: block,
            session: session,
            grid: grid,
            onComplete: () => completed++,
            onExit: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (var i = 0; i < words.length; i++) {
        final word = words[i];
        await dragHuntPath(tester, grid.placements[word]!);
        await tester.pumpAndSettle();
        if (i < words.length - 1) {
          expect(
            find.text('Found ${i + 1} of 5 words.'),
            findsOneWidget,
            reason: 'the progress line must count $word exactly once',
          );
        }
        expect(session.answered, 0, reason: 'word finds are not scored items');
      }

      final questions = (block['questions'] as List).cast<Map>();
      expect(questions.length, 5);
      expect(find.text('${questions.first['prompt']}'), findsOneWidget);

      // First question: deliberately wrong. It must be recorded once and the
      // feedback must show the selected answer, the correct answer, and the
      // explanation before allowing the learner to continue.
      final firstChoices = (questions.first['choices'] as List).cast<String>();
      final firstCorrect = firstChoices[questions.first['answer'] as int];
      final firstWrong = firstChoices.firstWhere(
        (choice) => choice != firstCorrect,
      );
      await tester.tap(
        find.widgetWithText(StorybookOptionCard, firstWrong).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Not quite'), findsOneWidget);
      expect(find.textContaining('Your answer: $firstWrong'), findsOneWidget);
      expect(
        find.textContaining('Correct answer: $firstCorrect'),
        findsOneWidget,
      );
      expect(session.incorrect, 1);
      expect(session.correct, 0);
      expect(session.answered, 1);
      await tapHuntDialog(tester, 'Continue');

      // Remaining questions: correct. Single attempt each, then completion.
      for (var i = 1; i < questions.length; i++) {
        final question = questions[i];
        final choices = (question['choices'] as List).cast<String>();
        final correct = choices[question['answer'] as int];
        expect(find.text('${question['prompt']}'), findsOneWidget);
        await tester.tap(
          find.widgetWithText(StorybookOptionCard, correct).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Correct!'), findsOneWidget);
        await tapHuntDialog(tester, 'Continue');
      }

      expect(completed, 1);
      expect(session.answered, 5);
      expect(session.correct, 4);
      expect(session.incorrect, 1);
      expect(session.score(), closeTo(0.8, 0.0001));
    },
  );

  testWidgets('word hunt: mouse drag traces a word on the web-style pointer', (
    tester,
  ) async {
    setupHuntView(tester);
    final block = huntBlock();
    final words = (block['words'] as List)
        .map((word) => '${(word as Map)['word']}'.toUpperCase())
        .toList();
    final grid = WordHuntGrid.build(words, seed: 42);
    final session = huntSession();

    await tester.pumpWidget(
      MaterialApp(
        home: WordHuntGame(
          block: block,
          session: session,
          grid: grid,
          onComplete: () {},
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final path = grid.placements['UNFAMILIAR']!;
    await dragHuntPath(tester, path, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect(find.text('You found UNFAMILIAR!'), findsOneWidget);
    expect(find.text('Found 1 of 5 words.'), findsOneWidget);
    expect(session.answered, 0);
  });

  testWidgets('word hunt: the path highlights in real time before release', (
    tester,
  ) async {
    setupHuntView(tester);
    final block = oneWordBlock();
    const path = [
      HuntCell(2, 1),
      HuntCell(2, 2),
      HuntCell(2, 3),
      HuntCell(2, 4),
    ];
    final grid = gridFromPath('CLUE', path);
    final session = huntSession();

    await tester.pumpWidget(
      MaterialApp(
        home: WordHuntGame(
          block: block,
          session: session,
          grid: grid,
          onComplete: () {},
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final gesture = await tester.startGesture(
      tester.getCenter(huntCell(path.first)),
      kind: PointerDeviceKind.touch,
    );
    await tester.pump(const Duration(milliseconds: 30));
    await gesture.moveTo(tester.getCenter(huntCell(path[1])));
    await tester.pump(const Duration(milliseconds: 16));

    final selected = tester.widget<Container>(huntCell(path.first));
    final decoration = selected.decoration! as BoxDecoration;
    final border = decoration.border! as Border;
    expect(
      border.top.color,
      QTalesColors.goldDeep,
      reason: 'the traced letter must highlight before the finger lifts',
    );

    for (var i = 2; i < path.length; i++) {
      await gesture.moveTo(tester.getCenter(huntCell(path[i])));
      await tester.pump(const Duration(milliseconds: 16));
    }
    // Still highlighted during the drag, before release.
    final stillSelected = tester.widget<Container>(huntCell(path.last));
    final stillDecoration = stillSelected.decoration! as BoxDecoration;
    expect(
      (stillDecoration.border! as Border).top.color,
      QTalesColors.goldDeep,
    );

    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Which word did you find?'), findsOneWidget);
  });

  final orientations = <String, List<HuntCell>>{
    'horizontal': const [
      HuntCell(2, 1),
      HuntCell(2, 2),
      HuntCell(2, 3),
      HuntCell(2, 4),
    ],
    'vertical': const [
      HuntCell(1, 2),
      HuntCell(2, 2),
      HuntCell(3, 2),
      HuntCell(4, 2),
    ],
    'diagonal': const [
      HuntCell(1, 1),
      HuntCell(2, 2),
      HuntCell(3, 3),
      HuntCell(4, 4),
    ],
  };

  for (final entry in orientations.entries) {
    testWidgets('word hunt: ${entry.key} tracing is supported', (tester) async {
      setupHuntView(tester);
      final block = oneWordBlock();
      final grid = gridFromPath('CLUE', entry.value);
      final session = huntSession();

      await tester.pumpWidget(
        MaterialApp(
          home: WordHuntGame(
            block: block,
            session: session,
            grid: grid,
            onComplete: () {},
            onExit: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await dragHuntPath(tester, entry.value);
      await tester.pumpAndSettle();

      expect(find.text('Which word did you find?'), findsOneWidget);
      expect(session.answered, 0);
    });
  }

  testWidgets('word hunt: a word traced from the other end is accepted', (
    tester,
  ) async {
    setupHuntView(tester);
    final block = oneWordBlock();
    final grid = gridFromPath('CLUE', cluePath);
    final session = huntSession();

    await tester.pumpWidget(
      MaterialApp(
        home: WordHuntGame(
          block: block,
          session: session,
          grid: grid,
          onComplete: () => {},
          onExit: () => {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await dragHuntPath(tester, cluePath.reversed.toList());
    await tester.pumpAndSettle();

    expect(find.text('Which word did you find?'), findsOneWidget);
    expect(session.answered, 0);
  });

  testWidgets('word hunt: invalid jump is ignored and does not score', (
    tester,
  ) async {
    setupHuntView(tester);
    final block = oneWordBlock();
    final grid = gridFromPath('CLUE', cluePath, size: 10);
    final session = huntSession();

    await tester.pumpWidget(
      MaterialApp(
        home: WordHuntGame(
          block: block,
          session: session,
          grid: grid,
          onComplete: () {},
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Trace C-L, then jump to a far cell. The jump is ignored, so the path
    // is only the prefix CL; it must not count as a found word.
    final gesture = await tester.startGesture(
      tester.getCenter(huntCell(cluePath[0])),
      kind: PointerDeviceKind.touch,
    );
    await tester.pump(const Duration(milliseconds: 30));
    await gesture.moveTo(tester.getCenter(huntCell(cluePath[1])));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveTo(tester.getCenter(huntCell(const HuntCell(8, 8))));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('You found CLUE!'), findsNothing);
    expect(find.textContaining('not the whole word yet'), findsOneWidget);
    expect(session.answered, 0);

    // A proper trace finds it once; the question phase opens.
    await dragHuntPath(tester, cluePath);
    await tester.pumpAndSettle();
    expect(find.text('Which word did you find?'), findsOneWidget);
    expect(session.answered, 0);
    expect(session.correct, 0);
    expect(session.incorrect, 0);
  });

  testWidgets('word hunt: a duplicate find is reported without scoring', (
    tester,
  ) async {
    setupHuntView(tester);
    final block = oneWordBlock();
    final grid = twoWordGrid();
    final session = huntSession();

    await tester.pumpWidget(
      MaterialApp(
        home: WordHuntGame(
          block: <String, dynamic>{
            ...block,
            'words': [
              ...(block['words'] as List),
              {
                'id': 'w_confused',
                'word': 'confused',
                'meaning': 'unsure or unable to understand something',
                'clue': 'He felt confused.',
                'options': const ['very happy', 'fast asleep'],
              },
            ],
          },
          session: session,
          grid: grid,
          onComplete: () {},
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await dragHuntPath(tester, cluePath);
    await tester.pumpAndSettle();
    expect(find.text('You found CLUE!'), findsOneWidget);
    expect(find.text('Found 1 of 2 words.'), findsOneWidget);

    await dragHuntPath(tester, cluePath);
    await tester.pumpAndSettle();
    expect(find.text('You already found CLUE.'), findsOneWidget);
    expect(find.text('Found 1 of 2 words.'), findsOneWidget);
    expect(session.answered, 0);
    expect(session.correct, 0);
    expect(session.incorrect, 0);
  });

  testWidgets('word hunt: hint reveals a target location and uses one of three hints', (
    tester,
  ) async {
    setupHuntView(tester);
    final block = huntBlock();
    final words = (block['words'] as List)
        .map((word) => '${(word as Map)['word']}'.toUpperCase())
        .toList();
    final grid = WordHuntGrid.build(words, seed: 42);
    final session = huntSession();

    await tester.pumpWidget(
      MaterialApp(
        home: WordHuntGame(
          block: block,
          session: session,
          grid: grid,
          onComplete: () {},
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hint (3 left)'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Hint (3 left)'));
    await tester.pumpAndSettle();

    expect(find.text('Hint'), findsOneWidget);
    expect(find.textContaining('Look for UNFAMILIAR'), findsOneWidget);
    expect(find.textContaining('row'), findsOneWidget);
    expect(session.hints, 1);
    await tapHuntDialog(tester, 'Keep hunting');
    expect(find.text('Hint (2 left)'), findsOneWidget);
  });
}
