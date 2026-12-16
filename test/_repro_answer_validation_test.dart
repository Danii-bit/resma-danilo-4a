import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/games/main_idea_board_game.dart';
import 'package:q_tales/services/game_session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MainIdeaBoard: incorrect question answer recorded (not accepted as correct), proceeds (single attempt)', (tester) async {
    final block = <String, dynamic>{
      'title': 'Build the Main Idea',
      'intro': 'Choose the main idea and a supporting detail.',
      'board_label': 'Main idea board',
      'ideas': [
        {'id': 'idea_house', 'text': 'The family bought a new house.', 'correct': false},
        {'id': 'idea_main', 'text': 'The family helped one another clean their home.', 'correct': true},
      ],
      'details': [
        {'id': 'detail_swept', 'text': 'Trexie swept the floor.', 'correct': true},
        {'id': 'detail_swim', 'text': 'The family went swimming.', 'correct': false},
      ],
      'questions': [
        {
          'id': 'q1',
          'prompt': 'Who arranged the plates?',
          'choices': ['Eric', 'Maria Gleen', 'Jheffe Love'],
          'answer': 1,
          'skill': 'detail',
          'explanation': 'Maria Gleen arranged the plates.',
        },
      ],
    };

    final gs = GameSession(
      definition: GameRegistry.byId('main_idea_board')!,
      storyId: 1,
      studentId: 'test',
    );

    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: MainIdeaBoardGame(block: block, session: gs, onComplete: () {}, onExit: () {}),
    ));
    await tester.pumpAndSettle();

    // Correct idea (single attempt feedback)
    await tester.tap(find.text('The family helped one another clean their home.'));
    await tester.pump(); await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    // Correct detail
    await tester.tap(find.text('Trexie swept the floor.'));
    await tester.pump(); await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Who arranged the plates?'), findsOneWidget);
    final correctBefore = gs.correct;
    final incorrectBefore = gs.incorrect;

    // Wrong answer: Eric — single attempt
    await tester.tap(find.text('Eric'));
    await tester.pump(); await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Not quite'), findsOneWidget);
    expect(find.textContaining('Correct answer'), findsWidgets);
    expect(gs.correct, correctBefore, reason: 'Correct must not increase on wrong answer');
    expect(gs.incorrect, incorrectBefore + 1);

    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    // Proceeds/completes (single attempt) — no retry on same question
    expect(find.textContaining('Your main idea board is finished'), findsOneWidget);
  });
}
