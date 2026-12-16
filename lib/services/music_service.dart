import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Backend seam so tests can exercise the wiring without touching plugins.
typedef MusicBackend = Future<void> Function(bool on);

/// The app's single background-music player.
///
/// The loop is composed and synthesised by this project (`tools/make_music.py`),
/// so it ships offline at ~690 KB with no licensing questions - the same rule
/// the rest of the app's art follows.
///
/// Playback is deliberately defensive:
/// - browsers block audio until the first interaction, so [retryIfNeeded] is
///   called from the app's first pointer event;
/// - any plugin failure is caught and logged, never thrown at a child;
/// - music pauses when the app leaves the foreground and resumes on return;
/// - starting and stopping fade over about a second instead of clicking;
/// - only one player ever exists, so two tracks can never overlap.
class MusicService {
  MusicService._();
  static final MusicService instance = MusicService._();

  /// Replaced in tests so no platform channel is ever touched.
  @visibleForTesting
  static MusicBackend? backendOverride;

  /// The level the music settles at. The track itself is normalised to a
  /// -14 dBFS RMS, so this leaves it around -20 dBFS RMS on the device: clearly
  /// audible on a phone speaker, but quiet enough to sit under a teacher
  /// reading the story aloud.
  static const double _targetVolume = 0.5;
  static const String _asset = 'audio/qtales_ambient.wav';

  AudioPlayer? _player;
  bool _enabled = false;
  bool _inForeground = true;
  bool _playing = false;
  bool _busy = false;
  bool _prepared = false;
  bool _stopQueued = false;
  double _currentVolume = 0;
  AppLifecycleListener? _lifecycle;

  bool get enabled => _enabled;
  bool get playing => _playing;

  /// Kept alive for the process so the app hears about background/foreground.
  void attachLifecycle() {
    _lifecycle ??= AppLifecycleListener(
      onHide: () {
        _inForeground = false;
        unawaited(_stop());
      },
      onPause: () {
        _inForeground = false;
        unawaited(_stop());
      },
      onShow: () {
        _inForeground = true;
        unawaited(retryIfNeeded());
      },
      onResume: () {
        _inForeground = true;
        unawaited(retryIfNeeded());
      },
    );
  }

  /// Turns the music on or off. [startNow] is false while the app is still
  /// booting, because a browser will not allow sound before the first tap.
  Future<void> configure({required bool enabled, bool startNow = true}) async {
    _enabled = enabled;
    if (backendOverride != null) {
      await backendOverride!(enabled);
      return;
    }
    if (!enabled) {
      await _stop();
      return;
    }
    if (startNow) await _start();
  }

  /// Whether the platform's audio engine can be reached at all.
  ///
  /// A unit test has no platform binding, and asking for a player there would
  /// wait for an engine that will never answer.
  static bool get _engineReady {
    try {
      // Touching the binding throws when it has not been created.
      ServicesBinding.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Called on the first user interaction and whenever the app comes back.
  /// A no-op when music is off, already playing, or a start is in flight.
  Future<void> retryIfNeeded() async {
    if (backendOverride != null) return; // tests observe configure() only
    if (!_enabled || _playing || _busy || !_inForeground) return;
    await _start();
  }

  Future<void> _start() async {
    if (_busy || _playing || !_enabled || !_inForeground) return;
    if (backendOverride != null) {
      await backendOverride!(true);
      return;
    }
    if (!_engineReady) {
      debugPrint('Q-Tales has no audio engine here; running without music.');
      return;
    }
    _busy = true;
    try {
      final player = _player ??= AudioPlayer();
      if (!_prepared) {
        await player.setReleaseMode(ReleaseMode.loop);
        _prepared = true;
      }
      await player.setVolume(0);
      _currentVolume = 0;
      // A timeout keeps a missing or unresponsive audio engine from
      // stalling the app while it starts.
      await player
          .play(AssetSource(_asset))
          .timeout(const Duration(seconds: 5));
      _playing = true;
      unawaited(
        _fadeTo(
          _targetVolume,
          steps: 12,
          gap: const Duration(milliseconds: 100),
        ),
      );
    } catch (e) {
      // Missing plugins in tests, an autoplay rejection, a bad device: the app
      // simply runs without music rather than failing.
      _playing = false;
      debugPrint('Q-Tales music unavailable here: $e');
    } finally {
      _busy = false;
      if (_stopQueued) {
        _stopQueued = false;
        unawaited(_stop());
      }
    }
  }

  Future<void> _stop() async {
    if (!_playing) return;
    if (backendOverride != null) {
      await backendOverride!(false);
      return;
    }
    // A start is still in flight (the fade-in takes a second). Queue the stop
    // so the player is never left running behind the app's back.
    if (_busy) {
      _stopQueued = true;
      return;
    }
    _busy = true;
    try {
      await _fadeTo(0, steps: 6, gap: const Duration(milliseconds: 80));
      await _player?.stop();
      _playing = false;
    } catch (e) {
      debugPrint('Q-Tales music could not stop cleanly: $e');
      _playing = false;
    } finally {
      _busy = false;
      if (_stopQueued) {
        _stopQueued = false;
        unawaited(_stop());
      }
    }
  }

  Future<void> _fadeTo(
    double target, {
    required int steps,
    required Duration gap,
  }) async {
    final player = _player;
    if (player == null) return;
    try {
      final from = _currentVolume;
      for (var i = 1; i <= steps; i++) {
        final level = from + (target - from) * i / steps;
        await player.setVolume(level);
        _currentVolume = level;
        await Future<void>.delayed(gap);
      }
    } catch (_) {
      // Fading is a nicety; failing to fade must not throw.
    }
  }
}
