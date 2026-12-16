import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/app/app.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/library_screen.dart';
import 'package:q_tales/screens/how_to_play_screen.dart';
import 'package:q_tales/screens/activity_host_screen.dart';
import 'package:q_tales/screens/game_screen.dart';
import 'package:q_tales/screens/story_result_screen.dart';
import 'package:q_tales/screens/story_intro_screen.dart';
import 'package:q_tales/screens/story_list_screen.dart';
import 'package:q_tales/screens/story_reader_screen.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/theme/q_tales_theme.dart';
import 'package:q_tales/ui/adventure_map_view.dart';
import 'package:q_tales/ui/illustration_view.dart';
import 'package:q_tales/ui/reward_hero.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<StoryData> stories;
  setUpAll(() async {
    stories = await ContentService().loadStories();
  });

  LearningState readyState() {
    final s = LearningState();
    s.stories = stories;
    s.pairReady = true;
    s.player1.name = 'Ana';
    s.player2.name = 'Miguel';
    return s;
  }

  /// The real curriculum, with the fourth slot made pending on purpose.
  ///
  /// All eight sessions now have source content, but the app must still render
  /// an honest pending screen if a future file is missing.
  LearningState pendingState() {
    final s = readyState();
    s.stories = [
      for (final story in stories)
        if (story.id == 4)
          StoryData(
            id: 4,
            title: story.title,
            session: 4,
            contentReady: false,
            contentStatus: 'awaiting_source',
            contentNote:
                'The story text and answer key have not been supplied.',
            illustration: story.illustration,
            competency: story.competency,
            learnTitle: story.learnTitle,
            learnIntro: story.learnIntro,
            learnBody: story.learnBody,
          )
        else
          story,
    ];
    return s;
  }

  Future<void> openIntro(
    WidgetTester tester,
    LearningState state,
    int storyId, {
    double textScale = 1.0,
    RouteFactory? onGenerateRoute,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: QTalesTheme.theme(),
        onGenerateRoute: onGenerateRoute,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child ?? const SizedBox(),
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    settings: RouteSettings(
                      name: '/intro',
                      arguments: {'story_id': storyId},
                    ),
                    builder: (_) => StoryIntroScreen(state: state),
                  ),
                ),
                child: const Text('open intro'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open intro'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> openReader(
    WidgetTester tester,
    LearningState state,
    int storyId, {
    double textScale = 1.0,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: QTalesTheme.theme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child ?? const SizedBox(),
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    settings: RouteSettings(
                      name: '/reader',
                      arguments: {'story_id': storyId},
                    ),
                    builder: (_) => StoryReaderScreen(state: state),
                  ),
                ),
                child: const Text('open reader'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open reader'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> openActivity(
    WidgetTester tester,
    LearningState state,
    int storyId,
    int index, {
    double textScale = 1.0,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: QTalesTheme.theme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child ?? const SizedBox(),
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    settings: RouteSettings(
                      name: '/activity',
                      arguments: {
                        'story_id': storyId,
                        'index': index,
                        'results': <Map<String, dynamic>>[],
                      },
                    ),
                    builder: (_) => ActivityHostScreen(state: state),
                  ),
                ),
                child: const Text('open activity'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open activity'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> openResult(
    WidgetTester tester,
    LearningState state,
    int storyId, {
    double textScale = 1.0,
  }) async {
    final summary = <String, dynamic>{
      'passed': true,
      'score': 0.9,
      'correct': 5,
      'total': 5,
      'best': 0.9,
      'unlocked_next': true,
      'results': [
        {'skill': 'main_idea', 'correct': true},
        {'skill': 'detail', 'correct': false},
      ],
    };
    await tester.pumpWidget(
      MaterialApp(
        theme: QTalesTheme.theme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child ?? const SizedBox(),
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    settings: RouteSettings(
                      name: '/result',
                      arguments: {'story_id': storyId, 'summary': summary},
                    ),
                    builder: (_) => StoryResultScreen(state: state),
                  ),
                ),
                child: const Text('open result'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open result'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
  }

  void usePhoneSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets(
    'adventure map renders and tapping a marker opens the story intro',
    (tester) async {
      final state = readyState();
      StoryData? opened;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdventureMapView(
              stories: state.stories,
              unlockedStory: state.unlockedStory,
              completed: state.completedStories,
              bestScores: state.bestScores,
              player1: state.player1.avatar,
              player2: state.player2.avatar,
              onOpen: (s) => opened = s,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);

      // Tapping a marker opens that destination. The authored layout is a
      // journey band rather than flat fractions, so use the same helper the
      // painter and hit-test use instead of a stale hard-coded coordinate.
      final box = tester.getRect(find.byType(AdventureMapView));
      final first = storyMapPosition(state.stories.first, box.size);
      await tester.tapAt(Offset(box.left + first.dx, box.top + first.dy + 8));
      await tester.pump();
      // A tap answers with a short sparkle before the story opens, so the
      // learner sees the map respond instead of a screen instantly replacing it.
      expect(find.byKey(const ValueKey('map-selection-burst')), findsOneWidget);
      await tester.pump(
        AdventureMapView.selectionBeat + const Duration(milliseconds: 40),
      );
      expect(opened?.id, 1);
    },
  );

  testWidgets('library filters and lists the sessions', (tester) async {
    final state = readyState();
    await tester.pumpWidget(MaterialApp(home: LibraryScreen(state: state)));
    await tester.pump();

    // The story number is a badge beside the title, not part of the title text.
    expect(find.text('A Loving Family'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    expect(find.text('All'), findsOneWidget);

    // The ready filter shows the completed curriculum, and the pending filter
    // is empty because every session now has its source content.
    await tester.tap(find.text('Ready'));
    await tester.pump();
    expect(find.text('A Loving Family'), findsOneWidget);

    await tester.tap(find.text('Content pending'));
    await tester.pump();
    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.textContaining('Content pending'), findsWidgets);
  });

  testWidgets('story intro announces the session adventure', (tester) async {
    final state = readyState();
    await tester.pumpWidget(
      MaterialApp(
        home: StoryIntroScreen(state: state),
        onGenerateRoute: (s) => MaterialPageRoute(
          builder: (_) => StoryIntroScreen(state: state),
          settings: RouteSettings(name: s.name, arguments: s.arguments),
        ),
      ),
    );
    await tester.pump();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('/intro', arguments: {'story_id': 1});
    await tester.pump();

    // The reward game is named lower down the page.
    await tester.scrollUntilVisible(
      find.textContaining('Build the Main Idea'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Build the Main Idea'), findsWidgets);
    expect(find.text('Start Reading'), findsWidgets);
  });

  testWidgets('story intro holds together on a narrow phone at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = readyState();
    await openIntro(tester, state, 1, textScale: 1.3);

    expect(find.text('TASKS'), findsOneWidget);
    expect(find.text('GAME'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Your reward game'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Build the Main Idea'), findsWidgets);
  });

  testWidgets('a pending session shows its status before the lesson', (
    tester,
  ) async {
    usePhoneSurface(tester);

    final state = pendingState();
    final pending = state.story(4)!;
    await openIntro(tester, state, 4);

    expect(
      find.text('This session is still waiting for its story'),
      findsOneWidget,
    );
    expect(find.text(pending.contentNote), findsOneWidget);
    expect(find.text('Story not ready yet'), findsOneWidget);

    final button = tester.widget<FilledButton>(
      find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    expect(button.onPressed, isNull);

    final statusTop = tester
        .getTopLeft(find.text('This session is still waiting for its story'))
        .dy;
    final lessonTop = tester.getTopLeft(find.text('What you will learn')).dy;
    expect(statusTop, lessThan(lessonTop));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a pending session fits a narrow phone at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = pendingState();
    final pending = state.story(4)!;
    await openIntro(tester, state, 4, textScale: 1.3);

    expect(
      find.text('This session is still waiting for its story'),
      findsOneWidget,
    );
    expect(find.text(pending.contentNote), findsOneWidget);
    expect(find.text('Story not ready yet'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Your reward game'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a target word still opens its full word panel', (tester) async {
    usePhoneSurface(tester);

    final state = readyState();
    await openIntro(tester, state, 1);
    await tester.scrollUntilVisible(
      find.text('arranged'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    // The anchored reading bar covers the last few pixels of the viewport, so
    // give the tile a little more room before tapping it.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -100));
    await tester.pump();

    await tester.tap(find.text('arranged'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('put things in order'), findsOneWidget);
    expect(find.text('Inayos'), findsOneWidget);
    expect(find.text('Gihan-ay'), findsWidgets);
    expect(find.text('Got it'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Start Reading opens the reader for a ready story', (
    tester,
  ) async {
    usePhoneSurface(tester);

    final state = readyState();
    await openIntro(
      tester,
      state,
      1,
      onGenerateRoute: (settings) {
        if (settings.name == '/reader') {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => const Scaffold(body: Text('Reader opened')),
          );
        }
        return null;
      },
    );

    await tester.tap(find.text('Start Reading'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Reader opened'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reader holds together on a narrow phone at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = readyState();
    await openReader(tester, state, 1, textScale: 1.3);

    expect(find.text('Page 1 of 4'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Page 2 of 4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('activity holds together on a narrow phone at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = readyState();
    await openActivity(tester, state, 1, 0, textScale: 1.3);

    expect(find.text('TASKS'), findsWidgets);
    expect(find.text('Challenge 1 of 5'), findsWidgets);
    expect(
      find.text('Is this the main idea or a supporting detail?'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'ordering activity holds together on a narrow phone at large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final state = readyState();
      await openActivity(tester, state, 3, 0, textScale: 1.3);

      expect(find.text('Your order'), findsOneWidget);
      expect(
        find.text('Arrange these events in the correct order.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('game shell holds together on a narrow phone at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = readyState();
    await tester.pumpWidget(
      MaterialApp(
        theme: QTalesTheme.theme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child ?? const SizedBox(),
        ),
        home: GameScreen(
          state: state,
          initialGameId: 'main_idea_board',
          initialStoryId: 1,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('ROUND'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('result holds together on a narrow phone at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = readyState();
    await openResult(tester, state, 1, textScale: 1.3);

    expect(find.text('Story Complete!'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Best score'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Best score'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Back to the Map'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Back to the Map'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('how to play explains the flow', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HowToPlayScreen()));
    await tester.pump();
    expect(find.text('How to Play'), findsOneWidget);
    expect(find.text('Answer'), findsOneWidget);
    expect(find.text('Result'), findsOneWidget);
  });

  testWidgets('reward hero and illustrations paint without error', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              const RewardHero(score: 0.8),
              for (final s in stories)
                EnvironmentIllustration(
                  environment: s.illustration,
                  height: 60,
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1600));
    expect(tester.takeException(), isNull);
  });

  LearningState modeState(PlayMode mode) {
    final state = readyState();
    state.playMode = mode;
    state.player1.customised = true;
    state.player2.customised = true;
    state.confirmPair();
    return state;
  }

  Future<void> pumpHome(WidgetTester tester, LearningState state) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: QTalesTheme.theme(),
        home: StoryListScreen(state: state),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    // The setup helper queues a disk save; let that timer complete before the
    // test ends.
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('individual greeting names one pupil', (tester) async {
    final state = modeState(PlayMode.individual);
    await pumpHome(tester, state);

    expect(find.text('Hi, Ana!'), findsOneWidget);
    expect(find.text('Hi, Ana & Miguel!'), findsNothing);
    expect(find.byKey(const ValueKey('learner-avatar-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('learner-avatar-2')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('partner greeting names both pupils', (tester) async {
    final state = modeState(PlayMode.partner);
    await pumpHome(tester, state);

    expect(find.text('Hi, Ana & Miguel!'), findsOneWidget);
    expect(find.byKey(const ValueKey('learner-avatar-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('learner-avatar-2')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home greeting updates when the reading mode changes', (
    tester,
  ) async {
    final state = modeState(PlayMode.partner);
    await pumpHome(tester, state);

    expect(find.text('Hi, Ana & Miguel!'), findsOneWidget);

    state.setPlayMode(PlayMode.individual);
    await tester.pump();

    expect(find.text('Hi, Ana!'), findsOneWidget);
    expect(find.text('Hi, Ana & Miguel!'), findsNothing);
    expect(find.byKey(const ValueKey('learner-avatar-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('learner-avatar-2')), findsNothing);

    // The mode change queues a save; let that timer complete before the test
    // ends.
    await tester.pump(const Duration(milliseconds: 400));
  });

  testWidgets('home counts the eight sessions, not the practice story', (
    tester,
  ) async {
    final state = readyState()
      ..completedStories = {1, 2, 9}
      ..unlockedStory = 3;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: QTalesTheme.theme(),
        home: StoryListScreen(state: state),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('2 of 8 stories'), findsOneWidget);
    expect(find.text('STORY 3 OF 8'), findsOneWidget);
    expect(find.textContaining('of 9'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('full app shell starts on the welcome screen', (tester) async {
    await tester.pumpWidget(QTalesApp(state: readyState()));
    await tester.pump();
    expect(find.text('Start'), findsWidgets);
    await tester.tap(find.widgetWithText(GestureDetector, 'Start').first);
    // The map animates its marker layer on a periodic timer, so pumpAndSettle
    // would never return; advance a fixed amount instead.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Adventure Map'), findsOneWidget);
  });
}
