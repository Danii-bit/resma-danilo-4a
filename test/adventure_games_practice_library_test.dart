import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/game_screen.dart';
import 'package:q_tales/screens/games_screen.dart';
import 'package:q_tales/state/learning_state.dart';

const _advIds = <String>[
  GameRegistry.storyMatch,
  GameRegistry.readingHunt,
  GameRegistry.wordQuest,
  GameRegistry.buildStory,
  GameRegistry.adventureMaze,
  GameRegistry.storyPath,
  GameRegistry.clueCollector,
  GameRegistry.storyMaker,
];

LearningState _loadedState() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final files = <String>[
    'assets/sessions/session_01.json',
    'assets/sessions/session_02.json',
    'assets/sessions/session_03.json',
    'assets/sessions/session_04.json',
    'assets/sessions/session_05.json',
    'assets/sessions/session_06.json',
    'assets/sessions/session_07.json',
    'assets/sessions/session_08.json',
    'assets/stories/story_09_whispering_river.json',
  ];
  final stories = <StoryData>[];
  for (final f in files) {
    final raw = File(f).readAsStringSync();
    stories.add(StoryData.fromJson(jsonDecode(raw) as Map<String, dynamic>));
  }
  stories.sort((a, b) => a.id.compareTo(b.id));
  final state = LearningState();
  state.stories = stories;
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

Map<String, Object> _progressSnapshot(LearningState s) => {
      'completed': Set<int>.from(s.completedStories),
      'unlocked': s.unlockedStory,
      'best': Map<int, double>.from(s.bestScores),
      'attempts': Map<int, int>.from(s.attempts),
    };

Future<void> _pumpApp(WidgetTester tester, Widget home) async {
  await tester.pumpWidget(MaterialApp(home: home));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _tapText(WidgetTester tester, String text, {bool last = false}) async {
  final f = find.text(text);
  expect(f, findsWidgets, reason: 'missing text "$text"');
  await tester.tap(last ? f.last : f.first, warnIfMissed: false);
  await tester.pump(const Duration(milliseconds: 120));
}

Future<void> _dismissDialogs(WidgetTester tester, {int rounds = 8}) async {
  const labels = ['Continue', 'Try again', 'Show me', 'Keep looking', 'Keep building', 'Got it', 'OK'];
  for (var i = 0; i < rounds; i++) {
    await tester.pump(const Duration(milliseconds: 300));
    var tapped = false;
    for (final label in labels) {
      final f = find.text(label);
      if (f.evaluate().isNotEmpty) {
        await tester.tap(f.last, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 250));
        tapped = true;
        break;
      }
    }
    if (!tapped && find.byType(AlertDialog).evaluate().isEmpty) break;
  }
  await tester.pump(const Duration(milliseconds: 150));
}

Future<void> _expectPracticeResult(WidgetTester tester) async {
  for (var i = 0; i < 50; i++) {
    await tester.pump(const Duration(milliseconds: 250));
    await _dismissDialogs(tester, rounds: 2);
    if (find.text('Back to Games').evaluate().isNotEmpty) {
      expect(find.textContaining('Your official story progress stays safe'), findsOneWidget);
      return;
    }
  }
  expect(find.text('Back to Games'), findsWidgets, reason: 'result screen not reached');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> openAdventureIntro(WidgetTester tester, String id) async {
    final list = find.byType(Scrollable).first;
    final tile = find.byKey(ValueKey('adventure-tile-$id'));
    await tester.scrollUntilVisible(tile, 300, scrollable: list);
    await tester.ensureVisible(tile);
    await tester.pump(const Duration(milliseconds: 150));
    await tester.tap(tile, warnIfMissed: false);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> startFromIntro(WidgetTester tester, String id) async {
    final start = find.byKey(ValueKey('adventure-start-$id'));
    final sheetScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(start, 200, scrollable: sheetScroll);
    expect(start, findsOneWidget, reason: 'missing Start Game for $id');
    await tester.ensureVisible(start);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(start, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
  }

  testWidgets('Games screen shows Adventure Games Practice Library with all 8 playable', (tester) async {
    final state = _loadedState();
    final story9 = state.story(9)!;
    await _pumpApp(tester, GamesScreen(state: state));

    expect(find.text('Mini-Game Library'), findsOneWidget);
    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Adventure Games Practice Library'), 400, scrollable: list);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Adventure Games Practice Library'), findsOneWidget);

    for (final id in _advIds) {
      final def = GameRegistry.byId(id)!;
      expect(story9.hasGameContent(id), isTrue);
      final tile = find.byKey(ValueKey('adventure-tile-$id'));
      await tester.scrollUntilVisible(tile, 300, scrollable: list);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tile, findsOneWidget, reason: 'missing tile for $id');
      expect(find.text(def.title), findsWidgets, reason: 'missing title for ${def.title}');
    }

    // Verify each tile opens correct intro and Back returns without creating attempt/progress.
    for (final id in _advIds) {
      final def = GameRegistry.byId(id)!;
      final snap = _progressSnapshot(state);
      await openAdventureIntro(tester, id);
      expect(find.byKey(ValueKey('adventure-intro-title-$id')), findsOneWidget, reason: 'wrong/missing intro title for $id');
      expect(find.text(def.title), findsWidgets, reason: 'intro missing title for $id');
      expect(find.text('How to Play'), findsOneWidget, reason: 'intro missing How to Play for $id');
      final sheetScroll = find.byType(Scrollable).last;
      final start = find.byKey(ValueKey('adventure-start-$id'));
      await tester.scrollUntilVisible(start, 220, scrollable: sheetScroll);
      expect(start, findsOneWidget, reason: 'start missing for $id');
      expect(_progressSnapshot(state), equals(snap), reason: 'opening intro must not change progress for $id');
      final back = find.byKey(const ValueKey('adventure-intro-back'));
      await tester.scrollUntilVisible(back, 220, scrollable: sheetScroll);
      await tester.ensureVisible(back);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(back);
      await tester.pump(const Duration(milliseconds: 300));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 120));
        if (find.byKey(const ValueKey('adventure-intro-back')).evaluate().isEmpty) break;
      }
      expect(find.byKey(const ValueKey('adventure-intro-back')), findsNothing, reason: 'intro should close for $id');
      expect(find.byType(GamesScreen), findsOneWidget);
    }
  });

  testWidgets('Adventure practice uses Story 9 and does not change official progression', (tester) async {
    final state = _loadedState();
    final snap = _progressSnapshot(state);
    await tester.pumpWidget(MaterialApp(
      routes: {
        '/': (_) => GamesScreen(state: state),
        '/game': (_) => GameScreen(state: state),
      },
      initialRoute: '/',
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Adventure Games Practice Library'), 400, scrollable: list);
    await openAdventureIntro(tester, GameRegistry.storyMatch);
    expect(find.text('How to Play'), findsOneWidget);
    expect(_progressSnapshot(state), equals(snap), reason: 'opening intro must not change progression');
    await startFromIntro(tester, GameRegistry.storyMatch);
    expect(find.text('Story Match'), findsWidgets);
    expect(state.story(9)!.isSession, isFalse);
    expect(_progressSnapshot(state), equals(snap));
  });

  testWidgets('Story Match: open-card gameplay completes with results and no official progression change', (tester) async {
    final state = _loadedState();
    final snap = _progressSnapshot(state);
    await _pumpApp(tester, GameScreen(state: state, initialGameId: GameRegistry.storyMatch, initialStoryId: 9));
    expect(find.text('Story Match'), findsWidgets);
    expect(find.text('Read the story cards. Find the meaning that matches each one!'), findsOneWidget);
    // All story/meaning texts visible from start (no hidden cards).
    expect(find.text('The vendors called out their goods.'), findsWidgets);
    expect(find.text('The sellers announced what they were selling.'), findsWidgets);

    Future<void> match(String story, String meaning) async {
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 220));
        await _dismissDialogs(tester, rounds: 3);
        if (find.text('Back to Games').evaluate().isNotEmpty) return;
        final s = find.text(story);
        final m = find.text(meaning);
        if (s.evaluate().isNotEmpty && m.evaluate().isNotEmpty) {
          await tester.ensureVisible(s.first);
          await tester.tap(s.first, warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 120));
          await tester.ensureVisible(m.first);
          await tester.tap(m.first, warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 250));
          await _dismissDialogs(tester, rounds: 8);
          return;
        }
      }
    }

    // Single-attempt: wrong match records 0, reveals correct relationship, continues.
    await match('The vendors called out their goods.', 'She was being careful with the food.');

    // Correct matches for remaining story cards.
    await match('Maria carried the basket carefully.', 'She was being careful with the food.');
    await match('Maria counted the coins in her small purse.', 'She wanted to know how much money she had before she bought the food.');
    await match('The river kept whispering.', 'It was reminding the village to work together.');

    await _expectPracticeResult(tester);
    expect(_progressSnapshot(state), equals(snap));
  });

  testWidgets('Reading Hunt: wrong and correct answers complete with results', (tester) async {
    final state = _loadedState();
    final snap = _progressSnapshot(state);
    await _pumpApp(tester, GameScreen(state: state, initialGameId: GameRegistry.readingHunt, initialStoryId: 9));

    // R1 correct Basket -> make a wrong choice first? single-attempt per round: choose wrong "Coins" on R1
    await _tapText(tester, 'Coins');
    await _dismissDialogs(tester);
    // R2 correct Coins (answer shown in Story 9): tap "Coins"
    await _tapText(tester, 'Coins', last: true);
    await _dismissDialogs(tester);
    await _tapText(tester, 'Fish');
    await _dismissDialogs(tester);
    await _tapText(tester, 'Vendors');
    await _dismissDialogs(tester);

    await _expectPracticeResult(tester);
    expect(_progressSnapshot(state), equals(snap));
  });

  testWidgets('Word Quest: wrong and correct answers complete with results', (tester) async {
    final state = _loadedState();
    final snap = _progressSnapshot(state);
    await _pumpApp(tester, GameScreen(state: state, initialGameId: GameRegistry.wordQuest, initialStoryId: 9));

    Future<void> choose(String text) async {
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 220));
        await _dismissDialogs(tester, rounds: 3);
        if (find.text('Back to Games').evaluate().isNotEmpty) return;
        final f = find.text(text);
        if (f.evaluate().isNotEmpty) {
          await tester.ensureVisible(f.first);
          await tester.tap(f.first, warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 200));
          await _dismissDialogs(tester, rounds: 8);
          return;
        }
      }
    }

    // Story 9 rounds: R1 answer market (wrong vendors), R2 answer vendors,
    // R3 answer coins, R4 answer coins.
    await choose('vendors'); // R1 wrong
    await choose('vendors'); // R2 correct
    await choose('coins');   // R3 correct
    await choose('coins');   // R4 correct

    await _expectPracticeResult(tester);
    expect(_progressSnapshot(state), equals(snap));
  });

  testWidgets('Build The Story: correct/wrong meaning answers complete with results', (tester) async {
    final state = _loadedState();
    final snap = _progressSnapshot(state);
    await _pumpApp(tester, GameScreen(state: state, initialGameId: GameRegistry.buildStory, initialStoryId: 9));

    Future<void> build(List<String> words) async {
      for (final w in words) {
        await tester.pump(const Duration(milliseconds: 80));
        await _tapText(tester, w);
      }
      await _tapText(tester, 'Check Sentence');
      await _dismissDialogs(tester);
    }

    await build(['Maria', 'went', 'to', 'the', 'market', 'with', 'her', 'mother']);
    await _tapText(tester, 'Maria stayed home alone.'); // wrong meaning choice
    await _dismissDialogs(tester);

    await build(['The', 'river', 'was', 'reminding', 'the', 'village', 'to', 'work', 'together']);
    await _tapText(tester, 'Work together.');
    await _dismissDialogs(tester);

    await build(['They', 'filled', 'the', 'basket', 'with', 'vegetables', 'and', 'fresh', 'fish']);
    await _tapText(tester, 'Vegetables and fresh fish.');
    await _dismissDialogs(tester);

    await _expectPracticeResult(tester);
    expect(_progressSnapshot(state), equals(snap));
  });

  testWidgets('Adventure Maze: wrong and correct route steps complete with results', (tester) async {
    final state = _loadedState();
    final snap = _progressSnapshot(state);
    await _pumpApp(tester, GameScreen(state: state, initialGameId: GameRegistry.adventureMaze, initialStoryId: 9));

    Future<void> tapChoice(String t) async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 220));
        await _dismissDialogs(tester, rounds: 4);
        if (find.text('Back to Games').evaluate().isNotEmpty) return;
        final f = find.text(t);
        if (f.evaluate().isNotEmpty) {
          final target = f.last;
          await tester.ensureVisible(target);
          await tester.pump(const Duration(milliseconds: 100));
          await tester.tap(target, warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 220));
          await _dismissDialogs(tester, rounds: 6);
          return;
        }
      }
    }

    // R1 route [market, river]: wrong on step0 (wants market), correct on step1.
    await tapChoice('home');
    await tapChoice('river');
    // R2 route [village, home]
    await tapChoice('market');
    await tapChoice('home');
    // Fallback for any remaining flow.
    for (var i = 0; i < 16 && find.text('Back to Games').evaluate().isEmpty; i++) {
      for (final c in ['market', 'river', 'village', 'home']) {
        await tapChoice(c);
        if (find.text('Back to Games').evaluate().isNotEmpty) break;
      }
    }

    await _expectPracticeResult(tester);
    expect(_progressSnapshot(state), equals(snap));
  });

  testWidgets('Story Path: wrong and correct inferences complete with results', (tester) async {
    final state = _loadedState();
    final snap = _progressSnapshot(state);
    await _pumpApp(tester, GameScreen(state: state, initialGameId: GameRegistry.storyPath, initialStoryId: 9));

    await _tapText(tester, 'She was looking for the river'); // wrong R1
    await _dismissDialogs(tester);
    await _tapText(tester, 'She did not want to drop the food her mother asked her to buy');
    await _dismissDialogs(tester);
    await _tapText(tester, 'Work together');
    await _dismissDialogs(tester);

    await _expectPracticeResult(tester);
    expect(_progressSnapshot(state), equals(snap));
  });

  testWidgets('Clue Collector: open clues, wrong and correct deductions complete with results', (tester) async {
    final state = _loadedState();
    final snap = _progressSnapshot(state);
    await _pumpApp(tester, GameScreen(state: state, initialGameId: GameRegistry.clueCollector, initialStoryId: 9));

    Future<void> solveRound({required String choice, required String waitForNextOrEnd}) async {
      for (var step = 0; step < 60; step++) {
        await tester.pump(const Duration(milliseconds: 220));
        await _dismissDialogs(tester, rounds: 4);
        if (find.text('Back to Games').evaluate().isNotEmpty) return;
        // Open all clues for this round.
        var openedAny = false;
        for (final label in ['Clue 1 - tap to open', 'Clue 2 - tap to open', 'Clue 3 - tap to open']) {
          final f = find.text(label);
          if (f.evaluate().isNotEmpty) {
            await tester.ensureVisible(f.first);
            await tester.tap(f.first, warnIfMissed: false);
            await tester.pump(const Duration(milliseconds: 150));
            openedAny = true;
          }
        }
        if (openedAny) continue;
        final c = find.text(choice);
        if (c.evaluate().isNotEmpty) {
          await tester.ensureVisible(c.first);
          await tester.tap(c.first, warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 250));
          await _dismissDialogs(tester, rounds: 12);
          return;
        }
      }
    }

    // R1: wrong answer (single-attempt round). R2: correct answer.
    await solveRound(choice: 'Selling the basket', waitForNextOrEnd: 'The sellers of the food');
    await solveRound(choice: 'The sellers of the food', waitForNextOrEnd: 'Back to Games');

    await _expectPracticeResult(tester);
    expect(_progressSnapshot(state), equals(snap));
  });

  testWidgets('Story Maker: sequence building completes with results', (tester) async {
    final state = _loadedState();
    final snap = _progressSnapshot(state);
    await _pumpApp(tester, GameScreen(state: state, initialGameId: GameRegistry.storyMaker, initialStoryId: 9));

    Future<void> check() async {
      await _tapText(tester, 'Check Order');
      await _dismissDialogs(tester);
    }

    // R1 correct order
    for (final b in [
      'Maria and her mother left the house.',
      'They walked down to the river market.',
      'Maria counted the coins in her small purse.',
      'They filled the basket with vegetables, fruits and fresh fish.',
      'Maria thanked the vendors for helping their community.',
    ]) {
      await tester.pump(const Duration(milliseconds: 100));
      await _tapText(tester, b, last: true);
    }
    await check();

    // R2 correct order
    for (final b in [
      'They filled the basket with vegetables, fruits and fresh fish.',
      'Maria thanked the vendors for helping their community.',
      'They walked back home while the river kept whispering.',
    ]) {
      await tester.pump(const Duration(milliseconds: 100));
      await _tapText(tester, b, last: true);
    }
    await check();

    await _expectPracticeResult(tester);
    expect(_progressSnapshot(state), equals(snap));
  });
}


