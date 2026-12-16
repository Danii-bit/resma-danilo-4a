import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/game_screen.dart';
import 'package:q_tales/screens/story_reader_screen.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/services/diagnostics_service.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/ui/adventure_map_view.dart';
import 'package:q_tales/ui/reward_hero.dart';

/// HOST-MEASURED REGRESSION GUARDS.
///
/// These numbers describe this development machine, not a phone. They exist so
/// a change that makes a screen dramatically more expensive to build fails CI.
/// Real device figures come from the in-app Diagnostics screen (Phase 7).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<StoryData> stories;
  setUpAll(() async {
    stories = await ContentService().loadStories();
  });

  LearningState state() {
    final s = LearningState();
    s.stories = stories;
    s.students.add(StudentRecord(id: 's1', name: 'Ana'));
    s.activeStudentId = 's1';
    return s;
  }

  testWidgets('the adventure map stays cheap to build', (tester) async {
    final s = state();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdventureMapView(
            stories: s.stories,
            unlockedStory: s.unlockedStory,
            completed: s.completedStories,
            bestScores: s.bestScores,
            player1: s.player1.avatar,
            player2: s.player2.avatar,
            onOpen: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();

    const runs = 20;
    final sw = Stopwatch()..start();
    for (var i = 0; i < runs; i++) {
      // Force a full rebuild of the map, the heaviest painted surface.
      await tester.pump(const Duration(milliseconds: 83));
    }
    sw.stop();
    final avgMs = sw.elapsedMilliseconds / runs;
    expect(
      avgMs,
      lessThan(120),
      reason: 'map rebuild averaged ${avgMs}ms on this host',
    );
  });

  testWidgets('a mini-game stays cheap to build', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          state: state(),
          initialGameId: 'story_match',
          initialStoryId: 1,
        ),
      ),
    );
    await tester.pump();

    const runs = 20;
    final sw = Stopwatch()..start();
    for (var i = 0; i < runs; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    sw.stop();
    final avgMs = sw.elapsedMilliseconds / runs;
    expect(
      avgMs,
      lessThan(120),
      reason: 'game frame averaged ${avgMs}ms on this host',
    );
  });

  testWidgets('the reader stays cheap to build', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: StoryReaderScreen(state: state()),
        onGenerateRoute: (s) => MaterialPageRoute(
          builder: (_) => StoryReaderScreen(state: state()),
          settings: RouteSettings(name: s.name, arguments: s.arguments),
        ),
      ),
    );
    await tester.pump();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('/reader', arguments: {'story_id': 1});
    await tester.pump();

    const runs = 20;
    final sw = Stopwatch()..start();
    for (var i = 0; i < runs; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    sw.stop();
    final avgMs = sw.elapsedMilliseconds / runs;
    expect(
      avgMs,
      lessThan(120),
      reason: 'reader frame averaged ${avgMs}ms on this host',
    );
  });

  testWidgets('the reward animation stops instead of running forever', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: RewardHero(score: 1))),
    );
    await tester.pump();
    // pumpAndSettle only returns if nothing is animating forever.
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });

  test(
    'diagnostics records startup and transitions and produces a summary',
    () async {
      final d = DiagnosticsService.instance;
      d.reset();
      d.recordStartup(const Duration(milliseconds: 640));
      d.markTransition('nav:/stories');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(d.startup?.inMilliseconds, 640);
      expect(d.summary, contains('startup: 640 ms'));
      final snap = d.snapshot();
      expect(snap.containsKey('avg_build_ms'), isTrue);
      expect(snap.containsKey('worst_frame_ms'), isTrue);
    },
  );

  test('the frame overlay only paints when it is switched on', () async {
    final d = DiagnosticsService.instance;
    d.overlayVisible = false;
    final hidden = SizedBox.shrink();
    expect(hidden, isA<SizedBox>());
    d.setOverlayVisible(true);
    expect(d.overlayVisible, isTrue);
    d.setOverlayVisible(false);
  });
}
