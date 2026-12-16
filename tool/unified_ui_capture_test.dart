import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/activity_host_screen.dart';
import 'package:q_tales/screens/avatar_screen.dart';
import 'package:q_tales/screens/game_screen.dart';
import 'package:q_tales/screens/games_screen.dart';
import 'package:q_tales/screens/how_to_play_screen.dart';
import 'package:q_tales/screens/library_screen.dart';
import 'package:q_tales/screens/pair_setup_screen.dart';
import 'package:q_tales/screens/profile_screen.dart';
import 'package:q_tales/screens/progress_screen.dart';
import 'package:q_tales/screens/settings_screen.dart';
import 'package:q_tales/screens/story_intro_screen.dart';
import 'package:q_tales/screens/story_list_screen.dart';
import 'package:q_tales/screens/story_reader_screen.dart';
import 'package:q_tales/screens/story_result_screen.dart';
import 'package:q_tales/screens/welcome_screen.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/services/sound_service.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/theme/q_tales_theme.dart';
import 'package:q_tales/ui/design/storybook_widgets.dart';

/// Review-only capture harness for the unified UI pass.
///
///     flutter test tool/unified_ui_capture_test.dart
///
/// It renders the real, populated screens at a 390x844 phone viewport and
/// writes PNGs under `review/QTALES_UNIFIED_UI_DESIGN/<--dart-define dir>/`.
/// Nothing here ships in the app.
const _outDir = String.fromEnvironment(
  'QT_CAPTURE_DIR',
  defaultValue: 'review/QTALES_UNIFIED_UI_DESIGN/screens',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const root = ValueKey('capture-root');
  final outDir = Directory(_outDir);
  late List<StoryData> stories;

  setUpAll(() async {
    await _loadFont('Baloo2', 'assets/fonts/Baloo2-Variable.ttf');
    await _loadFont('Nunito', 'assets/fonts/Nunito-Variable.ttf');
    await _loadMaterialIcons();
    stories = await ContentService().loadStories();
    await outDir.create(recursive: true);
  });

  LearningState buildState({bool pairReady = true}) {
    final state = LearningState();
    state.stories = stories;
    state.sfxOn = false;
    state.musicOn = false;
    SoundService.sfxEnabled = false;
    state.player1 = PlayerProfile(index: 1, gender: 'girl', name: 'Ana')
      ..customised = true;
    state.player2 = PlayerProfile(index: 2, gender: 'boy', name: 'Ben')
      ..customised = true;
    state.playMode = PlayMode.partner;
    if (pairReady) state.confirmPair();
    return state;
  }

  void setSize(WidgetTester tester, [Size size = const Size(390, 844)]) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
  }

  /// The smallest phone the app targets. The header must survive it without
  /// clipping its title or its actions.
  const small = Size(320, 568);

  Widget host(Widget child) => RepaintBoundary(
    key: root,
    child: MaterialApp(theme: QTalesTheme.theme(), home: child),
  );

  Widget routedApp(
    LearningState state,
    Widget screen, {
    Map<String, dynamic>? arguments,
  }) => RepaintBoundary(
    key: root,
    child: MaterialApp(
      theme: QTalesTheme.theme(),
      onGenerateRoute: (settings) => MaterialPageRoute<void>(
        settings: RouteSettings(name: settings.name, arguments: arguments),
        builder: (_) => screen,
      ),
    ),
  );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> shot(WidgetTester tester, String name) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(root),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('${outDir.path}/$name.png').writeAsBytes(
        data!.buffer.asUint8List(),
      );
      image.dispose();
    });
    // ignore: avoid_print
    print('captured $name');
  }

  Future<void> capture(
    WidgetTester tester,
    String name,
    Widget screen, {
    LearningState? state,
    Map<String, dynamic>? arguments,
  }) async {
    setSize(tester);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      state == null
          ? host(screen)
          : routedApp(state, screen, arguments: arguments),
    );
    await settle(tester);
    expect(tester.takeException(), isNull, reason: '$name threw');
    await shot(tester, name);
  }

  testWidgets('01 welcome', (tester) async {
    await capture(tester, '01_welcome', WelcomeScreen(state: buildState()));
  });

  testWidgets('02 learner setup', (tester) async {
    await capture(
      tester,
      '02_learner_setup',
      PairSetupScreen(state: buildState(pairReady: false)),
    );
  });

  testWidgets('03 avatar', (tester) async {
    final state = buildState();
    await capture(
      tester,
      '03_avatar',
      AvatarScreen(state: state),
      state: state,
      arguments: {'index': 1},
    );
  });

  testWidgets('04 home map', (tester) async {
    await capture(tester, '04_home_map', StoryListScreen(state: buildState()));
  });

  testWidgets('05 story list', (tester) async {
    await capture(
      tester,
      '05_story_list',
      LibraryScreen(state: buildState()),
    );
  });

  testWidgets('06 story intro', (tester) async {
    final state = buildState();
    await capture(
      tester,
      '06_story_intro',
      StoryIntroScreen(state: state),
      state: state,
      arguments: {'story_id': 1},
    );
  });

  testWidgets('07 story reader', (tester) async {
    final state = buildState();
    await capture(
      tester,
      '07_story_reader',
      StoryReaderScreen(state: state),
      state: state,
      arguments: {'story_id': 1},
    );
  });

  testWidgets('08 word help', (tester) async {
    final state = buildState();
    setSize(tester);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      routedApp(
        state,
        StoryReaderScreen(state: state),
        arguments: {'story_id': 1},
      ),
    );
    await settle(tester);
    final word = find.widgetWithText(
      StorybookPill,
      state.story(1)!.vocabulary.first.word,
    );
    expect(word, findsWidgets);
    await tester.ensureVisible(word.first);
    await tester.pump();
    await tester.tap(word.first);
    await settle(tester);
    await shot(tester, '08_word_help');
  });

  testWidgets('09 learn activity', (tester) async {
    final state = buildState();
    await capture(
      tester,
      '09_learn_activity',
      ActivityHostScreen(state: state),
      state: state,
      arguments: {
        'story_id': 1,
        'index': 0,
        'results': <Map<String, dynamic>>[],
      },
    );
  });

  testWidgets('10 put in order game', (tester) async {
    final state = buildState();
    await capture(
      tester,
      '10_put_in_order',
      GameScreen(state: state),
      state: state,
      arguments: {
        'game_id': GameRegistry.pictureOrder,
        'story_id': 3,
      },
    );
  });

  testWidgets('11 word hunt game', (tester) async {
    final state = buildState();
    await capture(
      tester,
      '11_word_hunt',
      GameScreen(state: state),
      state: state,
      arguments: {'game_id': GameRegistry.wordHunt, 'story_id': 4},
    );
  });

  testWidgets('12 make a sentence game', (tester) async {
    final state = buildState();
    await capture(
      tester,
      '12_make_a_sentence',
      GameScreen(state: state),
      state: state,
      arguments: {
        'game_id': GameRegistry.sentenceBuilder,
        'story_id': 6,
      },
    );
  });

  testWidgets('13 story result', (tester) async {
    final state = buildState();
    await capture(
      tester,
      '13_story_result',
      StoryResultScreen(state: state),
      state: state,
      arguments: {
        'story_id': 1,
        'summary': {
          'passed': true,
          'score': 0.9,
          'best': 0.9,
          'correct': 9,
          'total': 10,
          'unlocked_next': true,
          'results': <Map<String, dynamic>>[],
        },
      },
    );
  });

  testWidgets('14 progress', (tester) async {
    await capture(tester, '14_progress', ProgressScreen(state: buildState()));
  });

  testWidgets('15 games library', (tester) async {
    await capture(tester, '15_games', GamesScreen(state: buildState()));
  });

  testWidgets('16 profile', (tester) async {
    await capture(tester, '16_profile', ProfileScreen(state: buildState()));
  });

  testWidgets('17 settings', (tester) async {
    await capture(tester, '17_settings', SettingsScreen(state: buildState()));
  });

  testWidgets('18 how to play', (tester) async {
    await capture(tester, '18_how_to_play', const HowToPlayScreen());
  });

  testWidgets('19 small phone hub screens', (tester) async {
    for (final (name, screen) in <(String, Widget)>[
      ('19_small_stories', StoryListScreen(state: buildState())),
      ('19_small_games', GamesScreen(state: buildState())),
      ('19_small_profile', ProfileScreen(state: buildState())),
      ('19_small_settings', SettingsScreen(state: buildState())),
      ('19_small_how_to_play', const HowToPlayScreen()),
    ]) {
      setSize(tester, small);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(host(screen));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: '$name threw');
      await shot(tester, name);
    }
  });

  testWidgets('20 small phone reader and activity', (tester) async {
    for (final (name, screen, args) in <(String, Widget, Map<String, dynamic>)>[
      (
        '20_small_reader',
        StoryReaderScreen(state: buildState()),
        {'story_id': 1},
      ),
      (
        '20_small_activity',
        ActivityHostScreen(state: buildState()),
        {
          'story_id': 1,
          'index': 0,
          'results': <Map<String, dynamic>>[],
        },
      ),
    ]) {
      setSize(tester, small);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        routedApp(buildState(), screen, arguments: args),
      );
      await settle(tester);
      expect(tester.takeException(), isNull, reason: '$name threw');
      await shot(tester, name);
    }
  });
}

Future<void> _loadFont(String family, String asset) async {
  final loader = FontLoader(family)..addFont(rootBundle.load(asset));
  await loader.load();
}

Future<void> _loadMaterialIcons() async {
  final candidates = <String>[];
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null && flutterRoot.isNotEmpty) {
    candidates.add(
      '$flutterRoot/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    );
  }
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
