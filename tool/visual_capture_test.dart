import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/answer_shuffle.dart';
import 'package:q_tales/games/session_game.dart';
import 'package:q_tales/games/word_search_game.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/activity_host_screen.dart';
import 'package:q_tales/screens/game_screen.dart';
import 'package:q_tales/screens/progress_screen.dart';
import 'package:q_tales/screens/story_intro_screen.dart';
import 'package:q_tales/screens/story_reader_screen.dart';
import 'package:q_tales/screens/story_result_screen.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/services/sound_service.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/theme/q_tales_theme.dart';
import 'package:q_tales/ui/design/storybook_widgets.dart';

/// Renders the real, populated Q-Tales game screens and saves them for visual
/// review. This is a review tool, not part of the shipped app; run it with:
///
///     flutter test tool/visual_capture_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const root = ValueKey('capture-root');
  final outDir = Directory('review/screenshots/experience');

  late List<StoryData> stories;

  setUpAll(() async {
    await _loadFont('Baloo2', 'assets/fonts/Baloo2-Variable.ttf');
    await _loadFont('Nunito', 'assets/fonts/Nunito-Variable.ttf');
    await _loadMaterialIcons();
    stories = await ContentService().loadStories();
    await outDir.create(recursive: true);
  });

  LearningState buildState() {
    final state = LearningState();
    state.stories = stories;
    // The capture harness has no audio plugins; the game still records the
    // same results, it just cannot play its reward sound.
    state.sfxOn = false;
    state.musicOn = false;
    SoundService.sfxEnabled = false;
    state.player1 = PlayerProfile(index: 1, gender: 'girl', name: 'Ana')
      ..customised = true;
    state.player2 = PlayerProfile(index: 2, gender: 'boy', name: 'Ben')
      ..customised = true;
    state.playMode = PlayMode.partner;
    state.confirmPair();
    return state;
  }

  Widget app(Widget child) => RepaintBoundary(
    key: root,
    child: MaterialApp(theme: QTalesTheme.theme(), home: child),
  );

  /// A themed app with the real journey routes, starting on an arbitrary route
  /// with its own arguments. This lets the harness walk the actual screens the
  /// learner uses instead of rendering each one in isolation.
  Widget journeyApp(
    LearningState state, {
    required String route,
    Map<String, dynamic>? arguments,
  }) {
    Route<dynamic> build(RouteSettings settings) {
      final name = settings.name ?? '/intro';
      final Widget screen;
      switch (name) {
        case '/reader':
          screen = StoryReaderScreen(state: state);
        case '/activity':
          screen = ActivityHostScreen(state: state);
        case '/game':
          screen = GameScreen(state: state);
        case '/result':
          screen = StoryResultScreen(state: state);
        case '/progress':
          screen = ProgressScreen(state: state);
        default:
          screen = StoryIntroScreen(state: state);
      }
      return MaterialPageRoute<dynamic>(
        settings: settings,
        builder: (_) => screen,
      );
    }

    return RepaintBoundary(
      key: root,
      child: MaterialApp(
        key: UniqueKey(),
        theme: QTalesTheme.theme(),
        onGenerateInitialRoutes: (_) => [
          build(RouteSettings(name: route, arguments: arguments)),
        ],
        onGenerateRoute: build,
      ),
    );
  }

  /// The storybook dioramas animate continuously, so pumpAndSettle would never
  /// return on journey screens. These helpers advance a fixed amount instead.
  Future<void> journeyPump(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump(const Duration(milliseconds: 450));
  }

  Future<void> journeyTap(
    WidgetTester tester,
    Finder finder, {
    bool first = false,
  }) async {
    final target = first ? finder.first : finder.last;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await journeyPump(tester);
  }

  Future<void> journeyDismiss(WidgetTester tester) async {
    final action = find.descendant(
      of: find.byType(StorybookDialog),
      matching: find.byType(FilledButton),
    );
    expect(action, findsWidgets, reason: 'no feedback action button');
    await tester.tap(action.last);
    await journeyPump(tester);
  }

  Future<void> journeyScrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await journeyPump(tester);
  }

  Future<void> setSize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    await tester.pump();
  }

  Future<void> shot(WidgetTester tester, String name) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(root),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(
        '${outDir.path}/$name.png',
      ).writeAsBytes(data!.buffer.asUint8List());
      image.dispose();
    });
    // ignore: avoid_print
    print('captured $name');
  }

  // ---------------------------------------------------------------------
  // Driving the real content to its feedback and completion states.
  // ---------------------------------------------------------------------

  Map<String, dynamic> blockFor(int sessionId, String gameId) {
    final story = stories.firstWhere((s) => s.id == sessionId);
    final raw = story.gameContent[gameId];
    expect(raw, isA<Map>(), reason: 'session $sessionId has no $gameId block');
    return Map<String, dynamic>.from(raw as Map);
  }

  List<Map<String, dynamic>> maps(Object? value) {
    if (value is! List) return const [];
    return value.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> tapFinder(
    WidgetTester tester,
    Finder finder, {
    bool first = false,
  }) async {
    final target = first ? finder.first : finder.last;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> tapOption(WidgetTester tester, String text) =>
      tapFinder(tester, find.widgetWithText(StorybookOptionCard, text));

  Future<void> dismissFeedback(WidgetTester tester) async {
    final action = find.descendant(
      of: find.byType(StorybookDialog),
      matching: find.byType(FilledButton),
    );
    expect(action, findsWidgets, reason: 'no feedback action button');
    await tester.tap(action.last);
    await tester.pumpAndSettle();
  }

  /// Answers a list of {choices, answer} rounds, capturing the first wrong and
  /// first correct feedback, then leaves the game on its finished screen.
  Future<void> answerRound(
    WidgetTester tester,
    List<Map<String, dynamic>> rounds, {
    required String prefix,
    bool capture = true,
  }) async {
    for (var i = 0; i < rounds.length; i++) {
      final round = rounds[i];
      final choices = ((round['choices'] as List?) ?? const [])
          .map((e) => '$e')
          .toList();
      expect(choices, isNotEmpty, reason: '$prefix round $i has no choices');
      final answer = (round['answer'] as num?)?.toInt() ?? 0;
      if (capture && i == 0) {
        await tapOption(tester, choices[(answer + 1) % choices.length]);
        await shot(tester, '${prefix}_wrong_360');
        await dismissFeedback(tester);
      }
      await tapOption(tester, choices[answer]);
      if (capture && i == 0) {
        await shot(tester, '${prefix}_correct_360');
      }
      await dismissFeedback(tester);
    }
  }

  /// Word Hunt hides the word behind every track, so the track at index 0 is
  /// always the first one still unknown.
  Future<void> catchFirstRemaining(
    WidgetTester tester,
    Map<String, dynamic> word, {
    String? wrongShot,
    String? correctShot,
  }) async {
    final track = find.text('A word track');
    await tapFinder(tester, track.first, first: true);

    final correct = '${word['meaning']}';
    final meanings = ((word['options'] as List?) ?? const [])
        .map((e) => '$e')
        .toList();
    if (wrongShot != null) {
      final wrong = meanings.firstWhere(
        (m) => m != correct,
        orElse: () => meanings.first,
      );
      await tapOption(tester, wrong);
      await shot(tester, wrongShot);
      await dismissFeedback(tester);
      await tapFinder(tester, find.text('A word track').first, first: true);
    }
    await tapOption(tester, correct);
    if (correctShot != null) await shot(tester, correctShot);
    await dismissFeedback(tester);
  }

  Future<void> findSearchWords(
    WidgetTester tester,
    Map<String, dynamic> block,
  ) async {
    final words = maps(block['words']).map((w) => '${w['word']}').toList();
    final size = (block['grid_size'] as num?)?.toInt() ?? 10;
    final grid = WordSearchGrid.build(words, size: size);
    for (final word in words) {
      final cells = grid.placements[word.toUpperCase()];
      expect(cells, isNotNull, reason: 'the grid has no placement for $word');
      for (final cell in cells!) {
        final finder = find.byKey(
          ValueKey('word-search-${cell.row}-${cell.column}'),
        );
        await tester.ensureVisible(finder);
        await tester.pump();
        await tester.tap(finder);
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }
  }

  Future<void> drive(WidgetTester tester, int sessionId, String gameId) async {
    final block = blockFor(sessionId, gameId);
    final prefix = 's${sessionId}_$gameId';
    await setSize(tester, const Size(360, 800));
    await tester.pumpAndSettle();

    switch (sessionId) {
      case 1:
        final ideas = maps(block['ideas']);
        final details = maps(block['details']);
        final questions = maps(block['questions']);
        final wrongIdea = ideas.firstWhere((i) => i['correct'] != true);
        await tapOption(tester, '${wrongIdea['text']}');
        await shot(tester, '${prefix}_wrong_360');
        await dismissFeedback(tester);
        final rightIdea = ideas.firstWhere((i) => i['correct'] == true);
        await tapOption(tester, '${rightIdea['text']}');
        await shot(tester, '${prefix}_correct_360');
        await dismissFeedback(tester);
        final rightDetail = details.firstWhere((d) => d['correct'] == true);
        await tapOption(tester, '${rightDetail['text']}');
        await dismissFeedback(tester);
        await answerRound(tester, questions, prefix: prefix, capture: false);
      case 2:
        await findSearchWords(tester, block);
        await answerRound(tester, maps(block['questions']), prefix: prefix);
      case 3:
        final cards = maps(block['cards']);
        final questions = maps(block['questions']);
        Future<void> place(String text) async {
          await tapFinder(tester, find.text(text));
          await tapFinder(
            tester,
            find.text('Place a picture here'),
            first: true,
          );
        }

        for (final card in cards.reversed) {
          await place('${card['text']}');
        }
        await tapFinder(tester, find.text('Check Order'));
        await shot(tester, '${prefix}_wrong_360');
        await dismissFeedback(tester);
        for (final card in cards) {
          await place('${card['text']}');
        }
        await tapFinder(tester, find.text('Check Order'));
        await shot(tester, '${prefix}_correct_360');
        await dismissFeedback(tester);
        await answerRound(tester, questions, prefix: prefix, capture: false);
      case 4:
        final words = maps(block['words']);
        final questions = maps(block['questions']);
        await catchFirstRemaining(
          tester,
          words[0],
          wrongShot: '${prefix}_wrong_360',
          correctShot: '${prefix}_correct_360',
        );
        for (var i = 1; i < words.length; i++) {
          await catchFirstRemaining(tester, words[i]);
        }
        await answerRound(tester, questions, prefix: prefix, capture: false);
      case 5:
        await answerRound(tester, maps(block['items']), prefix: prefix);
      case 6:
        final sentences = maps(block['sentences']);
        final questions = maps(block['questions']);
        Future<void> tapTile(String word) => tapFinder(tester, find.text(word));

        for (final word in (sentences[0]['answer'] as List).reversed) {
          await tapTile('$word');
        }
        await tapFinder(tester, find.text('Check Sentence'));
        await shot(tester, '${prefix}_wrong_360');
        await dismissFeedback(tester);
        for (final word in sentences[0]['answer'] as List) {
          await tapTile('$word');
        }
        await tapFinder(tester, find.text('Check Sentence'));
        await shot(tester, '${prefix}_correct_360');
        await dismissFeedback(tester);
        for (var i = 1; i < sentences.length; i++) {
          for (final word in sentences[i]['answer'] as List) {
            await tapTile('$word');
          }
          await tapFinder(tester, find.text('Check Sentence'));
          await dismissFeedback(tester);
        }
        await answerRound(tester, questions, prefix: prefix, capture: false);
      case 7:
        await answerRound(tester, maps(block['questions']), prefix: prefix);
      case 8:
        await answerRound(tester, maps(block['stops']), prefix: prefix);
    }

    expect(
      find.text('Play Again'),
      findsOneWidget,
      reason: 'session $sessionId did not reach the finished screen',
    );
    await shot(tester, '${prefix}_finish_360');
  }

  for (final entry in SessionGame.sessionGames.entries) {
    final sessionId = entry.key;
    final gameId = entry.value;

    testWidgets('capture session $sessionId $gameId', (tester) async {
      addTearDown(tester.view.reset);
      await setSize(tester, const Size(360, 800));

      await tester.pumpWidget(
        app(
          GameScreen(
            state: buildState(),
            initialGameId: gameId,
            initialStoryId: sessionId,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(tester.takeException(), isNull);
      await shot(tester, 's${sessionId}_${gameId}_360');

      // The hint ladder is shared by all eight games, but each game words its
      // dismiss button differently ("Keep trying", "Keep hunting", ...), so
      // dismiss whichever action the dialog put last in the tree.
      final hint = find.textContaining('Hint (');
      if (hint.evaluate().isNotEmpty) {
        await tester.tap(hint.first);
        await tester.pumpAndSettle();
        await shot(tester, 's${sessionId}_${gameId}_hint_360');
        final action = find.byType(FilledButton);
        if (action.evaluate().isNotEmpty) {
          await tester.tap(action.last);
          await tester.pumpAndSettle();
        }
      }

      await setSize(tester, const Size(430, 932));
      await tester.pump();
      await shot(tester, 's${sessionId}_${gameId}_430');
      expect(tester.takeException(), isNull);

      await drive(tester, sessionId, gameId);
      expect(tester.takeException(), isNull);
    });
  }

  // ---------------------------------------------------------------------
  // The learning journey: LEARN -> EXPLORE -> SIMULATE -> PLAY -> RESULT.
  // ---------------------------------------------------------------------

  for (final sessionId in SessionGame.sessionGames.keys) {
    testWidgets('capture journey learn and reader for session $sessionId', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      await setSize(tester, const Size(360, 800));
      final state = buildState();

      await tester.pumpWidget(
        journeyApp(state, route: '/intro', arguments: {'story_id': sessionId}),
      );
      await journeyPump(tester);
      expect(tester.takeException(), isNull);
      await shot(tester, 's${sessionId}_learn_360');

      await journeyTap(tester, find.text('Start Reading'));
      expect(tester.takeException(), isNull);
      await shot(tester, 's${sessionId}_reader_360');

      final word = state.story(sessionId)!.vocabulary.first.word;
      await journeyTap(
        tester,
        find.widgetWithText(StorybookPill, word),
        first: true,
      );
      await shot(tester, 's${sessionId}_word_help_360');
      await journeyDismiss(tester);
      await shot(tester, 's${sessionId}_reader_return_360');

      await setSize(tester, const Size(430, 932));
      await tester.pump();
      await shot(tester, 's${sessionId}_reader_430');
      expect(tester.takeException(), isNull);
    });

    testWidgets('capture journey activity for session $sessionId', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      await setSize(tester, const Size(360, 800));
      final state = buildState();

      await tester.pumpWidget(
        journeyApp(
          state,
          route: '/activity',
          arguments: {
            'story_id': sessionId,
            'index': 0,
            'results': <Map<String, dynamic>>[],
          },
        ),
      );
      await journeyPump(tester);
      expect(tester.takeException(), isNull);
      await shot(tester, 's${sessionId}_simulate_360');

      await setSize(tester, const Size(430, 932));
      await tester.pump();
      await shot(tester, 's${sessionId}_simulate_430');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('session 2 completes the whole journey', (tester) async {
    addTearDown(tester.view.reset);
    await setSize(tester, const Size(360, 800));
    final state = buildState();
    final story = state.story(2)!;

    await tester.pumpWidget(
      journeyApp(state, route: '/intro', arguments: {'story_id': 2}),
    );
    await journeyPump(tester);
    expect(state.storyState(2), 'locked', reason: 'a fresh pair starts at 1');

    await journeyTap(tester, find.text('Start Reading'));
    await shot(tester, 's2_journey_reader_360');

    // Word Help: open a real vocabulary word, close it, and confirm the
    // reader comes back exactly where it was.
    await journeyTap(
      tester,
      find.widgetWithText(StorybookPill, story.vocabulary.first.word),
      first: true,
    );
    await shot(tester, 's2_journey_word_help_360');
    await journeyDismiss(tester);
    expect(find.text('Page 1 of 4'), findsOneWidget);

    // Walk to the final page, then take the story check.
    for (var i = 0; i < story.pages.length - 1; i++) {
      await journeyTap(tester, find.text('Next'));
    }
    await journeyTap(tester, find.text('Story Check'));
    await shot(tester, 's2_journey_explore_360');

    for (var i = 0; i < story.exploreQuestions.length; i++) {
      final q = story.exploreQuestions[i];
      final options = shuffleAnswerOptions(
        options: q.choices,
        answerIndex: q.answer,
        random: Random(i * 29 + 3),
      );
      await journeyTap(
        tester,
        find.widgetWithText(
          StorybookOptionCard,
          options.options[options.correctIndex],
        ),
      );
      if (i == 0) {
        await shot(tester, 's2_journey_explore_correct_360');
      }
      await journeyDismiss(tester);
    }

    await journeyTap(tester, find.text('Take Activities'));
    await shot(tester, 's2_journey_simulate_360');

    for (var i = 0; i < story.activities.length; i++) {
      final act = story.activities[i];
      expect(act.type, 'multiple_choice');
      final correct = act.choices[act.answer];
      await journeyTap(
        tester,
        find.widgetWithText(StorybookOptionCard, correct),
      );
      if (i == 0) {
        await shot(tester, 's2_journey_simulate_correct_360');
      }
      await journeyDismiss(tester);
    }

    // The official walk hands over to the session's PLAY game.
    expect(find.textContaining('Word Search'), findsWidgets);
    await shot(tester, 's2_journey_play_360');
    final block = blockFor(2, 'word_search');
    await findSearchWords(tester, block);
    await answerRound(
      tester,
      maps(block['questions']),
      prefix: 's2_word_search',
      capture: false,
    );
    expect(find.text('Play Again'), findsOneWidget);
    await shot(tester, 's2_journey_play_finish_360');

    // The journey records the official attempt and unlocks session 3 at 80%.
    expect(state.storyState(3), isNot('locked'));
    expect(state.bestScore(2), greaterThanOrEqualTo(0.8));

    await journeyTap(tester, find.text('See My Story Result'));
    expect(find.text('Story Complete!'), findsOneWidget);
    await shot(tester, 's2_journey_result_360');

    await journeyScrollTo(tester, find.text('View Progress'));
    await journeyTap(tester, find.text('View Progress'));
    expect(find.text('Ana'), findsWidgets);
    await shot(tester, 's2_journey_progress_360');
    await journeyScrollTo(tester, find.text('Details'));
    await shot(tester, 's2_journey_progress_skills_360');
    expect(tester.takeException(), isNull);
  });

  testWidgets('individual mode keeps one learner and hides pair controls', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await setSize(tester, const Size(360, 800));
    final state = buildState();
    state.setPlayMode(PlayMode.individual);

    // The second reader is still saved, but the mode shows and credits one.
    expect(state.visibleStudents.length, 1);
    expect(state.partnerOf(state.activeStudentId), isNull);

    await tester.pumpWidget(
      journeyApp(
        state,
        route: '/activity',
        arguments: {
          'story_id': 1,
          'index': 0,
          'results': <Map<String, dynamic>>[],
        },
      ),
    );
    await journeyPump(tester);
    expect(find.textContaining('PARTNER MODE'), findsNothing);
    await shot(tester, 's1_individual_simulate_360');

    final ana = state.visibleStudents.first;
    state.studentProgress[ana.id] = {
      'stories': {
        '1': {'attempts': 1, 'best': 1.0, 'latest': 1.0, 'completed': true},
      },
      'skills': {
        'main_idea': {'attempts': 2, 'questions': 2, 'correct': 2},
      },
      'items': <String, Object>{},
      'log': <Object>[],
      'vocab': <String, Object>{},
      'history': <Object>[],
      'games': <String, Object>{},
      'games_by_story': <String, Object>{},
    };

    await tester.pumpWidget(journeyApp(state, route: '/progress'));
    await journeyPump(tester);
    expect(find.text('The pair'), findsNothing);
    expect(find.text('Ana'), findsWidgets);
    await shot(tester, 's1_individual_progress_360');
    expect(tester.takeException(), isNull);
  });
}

Future<void> _loadFont(String family, String asset) async {
  final loader = FontLoader(family)..addFont(rootBundle.load(asset));
  await loader.load();
}

/// Material icons live inside the Flutter SDK rather than this app, so a
/// widget test otherwise paints every icon as an empty box.
Future<void> _loadMaterialIcons() async {
  final candidates = <String>[];
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null && flutterRoot.isNotEmpty) {
    candidates.add(
      '$flutterRoot/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    );
  }
  // Resolve the SDK from the running test executable: <sdk>/bin/cache/dart-sdk.
  final exe = Platform.resolvedExecutable.replaceAll('\\', '/');
  final marker = exe.indexOf('/bin/cache/dart-sdk/');
  if (marker > 0) {
    candidates.add(
      '${exe.substring(0, marker)}'
      '/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    );
  }
  for (final path in candidates) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = await file.readAsBytes();
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
    return;
  }
  // ignore: avoid_print
  print('Material Icons font not found; icons will render as boxes.');
}
