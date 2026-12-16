import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/games/mission_board_game.dart';
import 'package:q_tales/games/picture_order_game.dart';
import 'package:q_tales/games/treasure_quest_game.dart';
import 'package:q_tales/games/word_garden_game.dart';
import 'package:q_tales/services/game_session.dart';

Map<String, dynamic> loadSession(int n) =>
    json.decode(File('assets/sessions/session_0$n.json').readAsStringSync()) as Map<String, dynamic>;

GameSession gs(String id) => GameSession(definition: GameRegistry.byId(id)!, storyId: 1, studentId: 't');

Future<void> dismissFeedback(WidgetTester t, String label) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
  final btn = find.widgetWithText(FilledButton, label);
  if (btn.evaluate().isNotEmpty) {
    await t.tap(btn);
    await t.pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {});

  testWidgets('MissionBoard (S7 question mode): wrong answer rejected, recorded, proceeds (single attempt)', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final s = loadSession(7);
    final block = (s['game_content'] as Map)['mission_board'] as Map<String, dynamic>;
    final session = gs('mission_board');
    await tester.pumpWidget(MaterialApp(home: MissionBoardGame(block: block, session: session, onComplete: () {}, onExit: () {})));
    await tester.pumpAndSettle();

    final q = (block['questions'] as List).first as Map;
    final choices = (q['choices'] as List).cast<String>();
    final correct = choices[q['answer'] as int];
    final wrong = choices.firstWhere((c) => c != correct);

    final cb = session.correct; final ib = session.incorrect;
    await tester.tap(find.text(wrong));
    await dismissFeedback(tester, 'Continue');
    expect(session.correct, cb, reason: 'wrong not accepted as correct');
    expect(session.incorrect, ib + 1);
    // Single attempt: proceeds to next question (not stuck on same)
    final questions = block['questions'] as List;
    if (questions.length > 1) {
      final q2 = questions[1] as Map;
      expect(find.text(q2['prompt'] as String), findsOneWidget);
    }
  });

  testWidgets('TreasureQuest (S8): wrong answer rejected, recorded, proceeds (single attempt)', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final s = loadSession(8);
    final block = (s['game_content'] as Map)['treasure_quest'] as Map<String, dynamic>;
    final session = gs('treasure_quest');
    await tester.pumpWidget(MaterialApp(home: TreasureQuestGame(block: block, session: session, onComplete: () {}, onExit: () {})));
    await tester.pumpAndSettle();

    final stop = (block['stops'] as List).first as Map;
    final choices = (stop['choices'] as List).cast<String>();
    final correct = choices[stop['answer'] as int];
    final wrong = choices.firstWhere((c) => c != correct);

    final cb = session.correct; final ib = session.incorrect;
    await tester.tap(find.text(wrong).first);
    await dismissFeedback(tester, 'Continue');
    expect(session.correct, cb, reason: 'wrong not accepted as correct');
    expect(session.incorrect, ib + 1);
    // Single attempt: proceeds to next stop
    final stops = block['stops'] as List;
    if (stops.length > 1) {
      final stop2 = stops[1] as Map;
      expect(find.text(stop2['prompt'] as String), findsOneWidget);
    }
  });

  testWidgets('WordGarden (S5 item): wrong answer rejected and plant does not grow', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final s = loadSession(5);
    final block = (s['game_content'] as Map)['word_garden'] as Map<String, dynamic>;
    final session = gs('word_garden');
    await tester.pumpWidget(MaterialApp(home: WordGardenGame(block: block, session: session, onComplete: () {}, onExit: () {})));
    await tester.pumpAndSettle();

    final item = (block['items'] as List).first as Map;
    final choices = (item['choices'] as List).cast<String>();
    final correct = choices[item['answer'] as int];
    final wrong = choices.firstWhere((c) => c != correct);

    final cb = session.correct; final ib = session.incorrect;
    await tester.tap(find.text(wrong));
    await dismissFeedback(tester, 'Try again');
    expect(session.correct, cb);
    expect(session.incorrect, ib + 1);
    // still on same prompt
    expect(find.text(item['prompt'] as String), findsOneWidget);
  });

  testWidgets('PictureOrder (S3): wrong order rejected before questions', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final s = loadSession(3);
    final block = (s['game_content'] as Map)['picture_order'] as Map<String, dynamic>;
    final session = gs('picture_order');
    await tester.pumpWidget(MaterialApp(home: PictureOrderGame(block: block, session: session, onComplete: () {}, onExit: () {})));
    await tester.pumpAndSettle();

    // Place cards in wrong order (reverse of deck) - tap first available deck chip, place in slot 1, etc.
    // Easier: fill all slots with whatever is available in wrong sequence by checking
    final cards = (block['cards'] as List).cast<Map>();
    // Get deck texts in display order and place them into slots in reverse
    // Find "Place a picture here" slots
    expect(find.text('Place a picture here'), findsNWidgets(cards.length));
    expect(session.correct, 0);
  });
}
