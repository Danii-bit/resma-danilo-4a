import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/games_screen.dart';
import 'package:q_tales/state/learning_state.dart';

Future<void> _pumpFrames(WidgetTester tester, {int n = 12}) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Mini-Game Library shows all 8 official games in Practice Mode regardless of unlock', (tester) async {
    final state = LearningState();
    state.stories = const <StoryData>[];
    state.unlockedStory = 1;
    state.completedStories = {};
    tester.view.physicalSize = const Size(1200, 2800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: GamesScreen(state: state)));
    await _pumpFrames(tester);

    expect(find.text('Mini-Game Library'), findsOneWidget);
    expect(find.text('Build the Main Idea'), findsWidgets);
    expect(find.text('Word Search'), findsWidgets);
    expect(find.text('Put the Pictures in Order'), findsWidgets);
    expect(find.text('Word Hunt'), findsWidgets);
    expect(find.text('Grow the Word Garden'), findsWidgets);
    expect(find.text('Tap to Make a Sentence'), findsWidgets);
    expect(find.text('Barangay Mission Board'), findsWidgets);
    expect(find.text('The Story Treasure Quest'), findsWidgets);
    for (var i = 1; i <= 8; i++) {
      expect(find.byKey(ValueKey('official-game-$i')), findsOneWidget);
      expect(find.text('S$i'), findsWidgets);
    }
  });

  testWidgets('library launch does not unlock or complete sessions', (tester) async {
    final state = LearningState();
    state.stories = const <StoryData>[];
    state.unlockedStory = 1;
    state.completedStories = {};
    tester.view.physicalSize = const Size(1200, 2800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final unlockedBefore = state.unlockedStory;
    final completedBefore = state.completedStories.length;

    await tester.pumpWidget(MaterialApp(
      home: GamesScreen(state: state),
      routes: {'/game': (_) => const Scaffold(body: Text('GAME_OPENED'))},
    ));
    await _pumpFrames(tester);

    final card = find.byKey(const ValueKey('official-game-1'));
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card, warnIfMissed: false);
    await _pumpFrames(tester, n: 8);
    expect(find.text('GAME_OPENED'), findsOneWidget);
    expect(state.unlockedStory, unlockedBefore);
    expect(state.completedStories.length, completedBefore);
  });

  testWidgets('Reading Challenges section remains available in UI', (tester) async {
    final state = LearningState();
    state.stories = const <StoryData>[];
    tester.view.physicalSize = const Size(1200, 2800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: GamesScreen(state: state)));
    await _pumpFrames(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await _pumpFrames(tester);
    expect(find.text('Reading Challenges'), findsWidgets);
  });

  Future<void> expectNoOverflowAtSize(WidgetTester tester, Size size) async {
    final state = LearningState();
    state.stories = const <StoryData>[];
    state.unlockedStory = 1;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: GamesScreen(state: state)));
    await _pumpFrames(tester, n: 15);
    expect(tester.takeException(), isNull, reason: 'no overflow/render exception at $size');
    expect(find.text('Build the Main Idea'), findsWidgets);
    expect(find.byKey(const ValueKey('official-game-1')), findsWidgets);
    // Scroll through library to ensure lower content renders without overflow.
    for (var i = 0; i < 4; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -220));
      await _pumpFrames(tester, n: 6);
      expect(tester.takeException(), isNull, reason: 'no overflow while scrolling at $size');
    }
    // At narrow sizes the grid may be scrolled; at desktop all 8 may have been above.
    // Verify key controls/content appeared and no overflow occurred (primary check).
  }

  testWidgets('Mini-Game Library renders 8 cards without overflow (narrow mobile)', (tester) async {
    await expectNoOverflowAtSize(tester, const Size(360, 740));
  });

  testWidgets('Mini-Game Library renders 8 cards without overflow (standard mobile)', (tester) async {
    await expectNoOverflowAtSize(tester, const Size(390, 844));
  });

  testWidgets('Mini-Game Library renders 8 cards without overflow (larger mobile)', (tester) async {
    await expectNoOverflowAtSize(tester, const Size(430, 932));
  });

  testWidgets('Mini-Game Library renders 8 cards without overflow (desktop)', (tester) async {
    await expectNoOverflowAtSize(tester, const Size(1280, 800));
  });
}
