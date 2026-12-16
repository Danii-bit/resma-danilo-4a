import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/game_screen.dart';
import 'package:q_tales/state/learning_state.dart';

StoryData _story9() {
  final raw = File('assets/stories/story_09_whispering_river.json').readAsStringSync();
  return StoryData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

LearningState _stateWithStory9() {
  final state = LearningState();
  state.stories = [_story9()];
  state.loading = false;
  state.playMode = PlayMode.individual;
  state.player1 = PlayerProfile(index: 1, gender: 'girl', name: 'Mia')
    ..avatar = Avatar(gender: 'girl')
    ..customised = true;
  state.player2 = PlayerProfile(index: 2, gender: 'boy', name: '');
  state.confirmPair();
  state.activeStudentId = state.slotStudent['1'] ??
      (state.students.isNotEmpty ? state.students.first.id : '');
  return state;
}

Future<void> _pumpStoryMatch(WidgetTester tester, LearningState state) async {
  await tester.pumpWidget(MaterialApp(
    home: GameScreen(state: state, initialGameId: GameRegistry.storyMatch, initialStoryId: 9),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _dismissDialogs(WidgetTester tester, {int rounds = 12}) async {
  const labels = ['Continue', 'Try again', 'Show me', 'Keep looking', 'Keep building', 'Got it', 'OK'];
  for (var i = 0; i < rounds; i++) {
    await tester.pump(const Duration(milliseconds: 220));
    var tapped = false;
    for (final label in labels) {
      final f = find.text(label);
      if (f.evaluate().isNotEmpty) {
        await tester.tap(f.last, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 220));
        tapped = true;
        break;
      }
    }
    if (!tapped) break;
  }
  await tester.pump(const Duration(milliseconds: 120));
}

Future<void> _tapPairById(WidgetTester tester, int storyId, int meaningId) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 220));
    await _dismissDialogs(tester, rounds: 2);
    final s = find.byKey(ValueKey('story-tap-$storyId'));
    final m = find.byKey(ValueKey('meaning-tap-$meaningId'));
    if (s.evaluate().isNotEmpty && m.evaluate().isNotEmpty) {
      await tester.ensureVisible(s.first);
      await tester.tap(s.first, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 140));
      await tester.ensureVisible(m.first);
      await tester.tap(m.first, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 300));
      await _dismissDialogs(tester, rounds: 12);
      return;
    }
  }
  fail('Could not match story $storyId to meaning $meaningId');
}

Future<void> _tapPair(WidgetTester tester, String story, String meaning) async {
  final storyId = _pairs.indexWhere((p) => p[0] == story);
  final meaningId = _pairs.indexWhere((p) => p[1] == meaning);
  if (storyId < 0 || meaningId < 0) fail('Unknown pair texts');
  await _tapPairById(tester, storyId, meaningId);
}

const _pairs = [
  ['The vendors called out their goods.', 'The sellers announced what they were selling.'],
  ['Maria carried the basket carefully.', 'She was being careful with the food.'],
  ['Maria counted the coins in her small purse.', 'She wanted to know how much money she had before she bought the food.'],
  ['The river kept whispering.', 'It was reminding the village to work together.'],
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('all cards visible immediately with no hidden/flip memory mechanic', (tester) async {
    final state = _stateWithStory9();
    await _pumpStoryMatch(tester, state);

    expect(find.text('Read the story cards. Find the meaning that matches each one!'), findsOneWidget);
    expect(find.text('Story Cards'), findsOneWidget);
    expect(find.text('Meaning Cards'), findsOneWidget);
    // All Story 9 story/meaning texts visible from start.
    for (final p in _pairs) {
      expect(find.text(p[0]), findsWidgets);
      expect(find.text(p[1]), findsWidgets);
    }
    // No memory/flip UI.
    expect(find.text('Flip two cards. Match each line of the story with what it means.'), findsNothing);
    expect(find.byIcon(Icons.auto_stories), findsNothing); // face-down card icon in old design
  });

  testWidgets('meaning cards are shuffled independently on fresh attempt/play again', (tester) async {
    String meaningOrderSignature() {
      final texts = <String>[];
      for (final e in find.byType(Text).evaluate()) {
        final t = (e.widget as Text).data ?? '';
        if (_pairs.any((p) => p[1] == t)) texts.add(t);
      }
      return texts.join('|');
    }

    final orders = <String>{};
    for (var i = 0; i < 8; i++) {
      final state = _stateWithStory9();
      await _pumpStoryMatch(tester, state);
      orders.add(meaningOrderSignature());
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
    expect(orders.length, greaterThan(1), reason: 'meaning column should be freshly shuffled across attempts');
  });

  testWidgets('correct and incorrect matches evaluated/recorded; wrong reveals correct and does not block; no duplicates', (tester) async {
    final state = _stateWithStory9();
    await _pumpStoryMatch(tester, state);

    // Wrong attempt on pair 0 (single attempt) - feedback shown then dismissed.
    await _tapPairById(tester, 0, 1);
    // After wrong match: correct relationship revealed on resolved story card.
    expect(find.textContaining('Correct meaning: ${_pairs[0][1]}'), findsWidgets);
    expect(find.textContaining('Your choice: ${_pairs[1][1]}'), findsWidgets);
    expect(find.textContaining('Incorrect: 1'), findsWidgets);
    expect(find.textContaining('Correct: 0'), findsWidgets);

    // Pair 0 cannot be re-attempted for duplicate scoring.
    await tester.ensureVisible(find.byKey(const ValueKey('story-tap-0')).first);
    await tester.tap(find.byKey(const ValueKey('story-tap-0')).first, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 250));
    await _dismissDialogs(tester, rounds: 2);
    expect(find.textContaining('Incorrect: 1'), findsWidgets);
    expect(find.textContaining('Correct: 0'), findsWidgets);

    // Correct matches for remaining pairs; progression not blocked.
    await _tapPair(tester, _pairs[1][0], _pairs[1][1]);
    await _tapPair(tester, _pairs[2][0], _pairs[2][1]);
    await _tapPair(tester, _pairs[3][0], _pairs[3][1]);

    // Completion/result screen with accurate score.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 250));
      await _dismissDialogs(tester, rounds: 2);
      if (find.text('Back to Games').evaluate().isNotEmpty) break;
    }
    expect(find.text('Back to Games'), findsWidgets);
    expect(find.text('Correct'), findsWidgets);
    expect(find.text('Incorrect'), findsWidgets);
    expect(find.text('3'), findsWidgets); // correct matches
    expect(find.text('1'), findsWidgets); // incorrect matches
    expect(find.text('75%'), findsWidgets); // 3/4
    expect(find.text('Practice Adventure: Your official story progress stays safe!'), findsOneWidget);
  });

  testWidgets('Play Again creates a fresh arrangement and resets progress', (tester) async {
    final state = _stateWithStory9();
    await _pumpStoryMatch(tester, state);

    for (final p in _pairs) {
      await _tapPair(tester, p[0], p[1]);
    }
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 250));
      await _dismissDialogs(tester, rounds: 2);
      if (find.text('Play Again').evaluate().isNotEmpty) break;
    }
    final playAgain = find.text('Play Again');
    expect(playAgain, findsWidgets);
    await tester.ensureVisible(playAgain.first);
    await tester.tap(playAgain.first, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('Read the story cards. Find the meaning that matches each one!'), findsOneWidget);
    expect(find.textContaining('0 of 4 matched'), findsWidgets);
    expect(find.textContaining('Correct: 0'), findsWidgets);
    expect(find.textContaining('Incorrect: 0'), findsWidgets);
    for (final p in _pairs) {
      expect(find.text(p[0]), findsWidgets);
      expect(find.text(p[1]), findsWidgets);
    }
  });

  testWidgets('practice results do not affect official Sessions 1–8 or 80% progression threshold', (tester) async {
    final state = _stateWithStory9();
    final beforeCompleted = Set<int>.from(state.completedStories);
    final beforeUnlocked = state.unlockedStory;
    final beforeBest = Map<int, double>.from(state.bestScores);
    final beforeAttempts = Map<int, int>.from(state.attempts);

    await _pumpStoryMatch(tester, state);
    for (final p in _pairs) {
      await _tapPair(tester, p[0], p[1]);
    }
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 250));
      await _dismissDialogs(tester, rounds: 2);
      if (find.text('Back to Games').evaluate().isNotEmpty) break;
    }
    expect(find.text('Back to Games'), findsWidgets);

    expect(state.completedStories, equals(beforeCompleted));
    expect(state.unlockedStory, beforeUnlocked);
    expect(state.bestScores, equals(beforeBest));
    expect(state.attempts, equals(beforeAttempts));
  });
}
