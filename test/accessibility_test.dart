import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/app/app.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/story_reader_screen.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/ui/adventure_map_view.dart';
import 'package:q_tales/ui/journey_strip.dart';
import 'package:q_tales/ui/reward_hero.dart';

/// Accessibility and reading-comfort features:
/// - the text size a teacher picks actually reaches the widgets, and is stored
/// - screen readers get real, labelled targets on the map and the journey strip
/// - reduced-motion users get a static picture instead of an animation
/// - the reader keeps its place in the story visible and offers a word list
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<StoryData> stories;
  setUpAll(() async {
    stories = await ContentService().loadStories();
  });

  LearningState state() {
    final s = LearningState();
    s.stories = stories;
    return s;
  }

  test('text size is clamped, saved and restored', () {
    final s = LearningState();
    expect(s.textScale, 1.0);

    s.setTextScale(1.3);
    expect(s.textScale, 1.3);

    s.setTextScale(9.0);
    expect(s.textScale, LearningState.maxTextScale);

    s.setTextScale(0.1);
    expect(s.textScale, LearningState.minTextScale);

    s.setTextScale(1.15);
    expect((s.toDict()['settings'] as Map)['text_scale'], 1.15);

    final restored = LearningState();
    restored.fromDict(s.toDict());
    expect(restored.textScale, 1.15);
  });

  test('a save without a text size keeps the designed size', () {
    final dict = LearningState().toDict();
    (dict['settings'] as Map).remove('text_scale');
    final restored = LearningState();
    restored.fromDict(dict);
    expect(restored.textScale, 1.0);
  });

  testWidgets('the app applies the chosen text size everywhere', (
    tester,
  ) async {
    final s = state();
    await tester.pumpWidget(QTalesApp(state: s));
    await tester.pump();

    final ctx = tester.element(
      find.text('Read • Explore • Understand').first,
    );
    expect(MediaQuery.of(ctx).textScaler.scale(10), closeTo(10, 0.01));

    s.setTextScale(1.3);
    await tester.pump();
    expect(MediaQuery.of(ctx).textScaler.scale(10), closeTo(13, 0.01));
    await tester.pump(
      const Duration(milliseconds: 400),
    ); // let the debounced save fire

    s.setTextScale(0.9);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(MediaQuery.of(ctx).textScaler.scale(10), closeTo(9, 0.01));
  });

  testWidgets('map markers are announced with their real state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final s = state();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 390,
            height: 700,
            child: AdventureMapView(
              stories: s.stories,
              unlockedStory: 1,
              completed: const {},
              bestScores: const {},
              player1: s.player1.avatar,
              player2: s.player2.avatar,
              onOpen: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(
      find.bySemanticsLabel(RegExp(r'^Story 1: .*\. Unlocked\.')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^Story 3: .*\. Locked\.')),
      findsWidgets,
    );
    handle.dispose();
  });

  testWidgets('a cleared story says so, with its best score', (tester) async {
    final handle = tester.ensureSemantics();
    final s = state();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 390,
            height: 700,
            child: AdventureMapView(
              stories: s.stories,
              unlockedStory: 2,
              completed: const {1},
              bestScores: const {1: 1.0},
              player1: s.player1.avatar,
              player2: s.player2.avatar,
              onOpen: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(
      find.bySemanticsLabel(
        RegExp(r'^Story 1: .*Completed\. Best score 100 percent\.'),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('the journey strip announces its step', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: JourneyStrip(current: 0, gameLabel: 'STORY MATCH'),
        ),
      ),
    );
    expect(
      find.bySemanticsLabel('Reading journey, step 1 of 4: read'),
      findsOneWidget,
    );
    handle.dispose();

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: JourneyStrip(
            current: 2,
            gameLabel: 'STORY MATCH',
            gameAvailable: false,
          ),
        ),
      ),
    );
    expect(
      find.bySemanticsLabel(
        'Reading journey, step 3 of 4: story match (not available yet)',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'the reader shows progress, a word list and works without buttons',
    (tester) async {
      final s = state();
      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navKey,
          home: const SizedBox(),
          onGenerateRoute: (settings) => MaterialPageRoute(
            builder: (_) => StoryReaderScreen(state: s),
            settings: RouteSettings(
              name: settings.name,
              arguments: settings.arguments,
            ),
          ),
        ),
      );
      navKey.currentState!.pushNamed('/reader', arguments: {'story_id': 1});
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Four pages in the bundled story: the first page is a quarter of the way.
      var bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, closeTo(0.25, 0.001));

      // Swiping forward works like turning a page.
      await tester.fling(
        find.byType(SingleChildScrollView).first,
        const Offset(-320, 0),
        900,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, closeTo(0.5, 0.001));

      // The word list opens from the app bar and shows the story's words.
      await tester.tap(find.byTooltip('Word list'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Word list'), findsWidgets);
      expect(find.text('arranged'), findsWidgets);

      // Opening a word counts it for the active learner and explains it.
      await tester.tap(find.text('arranged').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Got it'), findsOneWidget);
    },
  );

  testWidgets('reduced motion shows the finished reward picture at once', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: const RewardHero(score: 1),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('the map does not keep a timer running under reduced motion', (
    tester,
  ) async {
    final s = state();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: SizedBox(
                width: 390,
                height: 700,
                child: AdventureMapView(
                  stories: s.stories,
                  unlockedStory: 1,
                  completed: const {},
                  bestScores: const {},
                  player1: s.player1.avatar,
                  player2: s.player2.avatar,
                  onOpen: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
