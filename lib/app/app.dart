import 'dart:async';

import 'package:flutter/material.dart';

import '../services/music_service.dart';
import '../state/learning_state.dart';
import '../screens/welcome_screen.dart';
import '../screens/pair_setup_screen.dart';
import '../screens/avatar_screen.dart';
import '../screens/story_list_screen.dart';
import '../screens/story_intro_screen.dart';
import '../screens/story_reader_screen.dart';
import '../screens/activity_host_screen.dart';
import '../screens/story_result_screen.dart';
import '../screens/progress_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/library_screen.dart';
import '../screens/how_to_play_screen.dart';
import '../screens/diagnostics_screen.dart';
import '../ui/perf_overlay.dart';
import '../ui/q_tales_route_observer.dart';
import '../screens/games_screen.dart';
import '../screens/game_screen.dart';
import '../theme/q_tales_theme.dart';

class QTalesApp extends StatelessWidget {
  final LearningState state;
  const QTalesApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Q-Tales',
    debugShowCheckedModeBanner: false,
    theme: QTalesTheme.theme(),
    initialRoute: '/',
    navigatorObservers: [qTalesRouteObserver],
    builder: (context, child) =>
        _AppShell(state: state, child: child ?? const SizedBox()),
    routes: {
      '/': (_) => WelcomeScreen(state: state),
      '/pair': (_) => PairSetupScreen(state: state),
      '/avatar': (_) => AvatarScreen(state: state),
      '/stories': (_) => StoryListScreen(state: state),
      '/intro': (_) => StoryIntroScreen(state: state),
      '/reader': (_) => StoryReaderScreen(state: state),
      '/activity': (_) => ActivityHostScreen(state: state),
      '/result': (_) => StoryResultScreen(state: state),
      '/progress': (_) => ProgressScreen(state: state),
      '/games': (_) => GamesScreen(state: state),
      '/library': (_) => LibraryScreen(state: state),
      '/how': (_) => const HowToPlayScreen(),
      '/diagnostics': (_) => const DiagnosticsScreen(),
      '/game': (_) => GameScreen(state: state),
      '/profile': (_) => ProfileScreen(state: state),
      '/settings': (_) => SettingsScreen(state: state),
    },
  );
}

/// Wraps the app in the text-scale setting and the audio unlock listener.
///
/// It listens to the learning state but **only rebuilds when the text size
/// changes**. Tapping a word in the reader notifies the state on every tap,
/// and rebuilding the whole app for that would redraw the screen a child is
/// reading.
class _AppShell extends StatefulWidget {
  final LearningState state;
  final Widget child;

  const _AppShell({required this.state, required this.child});

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  late double _scale = widget.state.textScale;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (widget.state.textScale != _scale) {
      setState(() => _scale = widget.state.textScale);
    }
  }

  @override
  Widget build(BuildContext context) {
    // The in-app text size multiplies with the phone's own accessibility
    // setting instead of replacing it, so a teacher's choice never cancels
    // a system-wide one.
    final media = MediaQuery.of(context);
    final system = media.textScaler.scale(1);
    final effective = (system * _scale).clamp(0.5, 2.0);
    return MediaQuery(
      data: media.copyWith(textScaler: TextScaler.linear(effective)),
      child: Listener(
        // Browsers only allow audio after a real interaction; on Android
        // this is also the first moment there is anything to hear. Either
        // way, music starts with the child's first tap, not before.
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => unawaited(MusicService.instance.retryIfNeeded()),
        child: Stack(children: [widget.child, const PerfOverlay()]),
      ),
    );
  }
}
