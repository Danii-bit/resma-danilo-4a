import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Backend seam so tests can exercise the wiring without touching plugins.
typedef SfxBackend = Future<void> Function(String effect);

/// The app's interface sound effects.
///
/// The effects are synthesised from code by `tools/make_sfx.py`, so they ship
/// offline, cost under 90 KB in total and carry no licensing questions - the
/// same rule the rest of the app's art and audio follow.
///
/// Haptics are kept as an *addition* to the sound, never a replacement for
/// it, because the previous implementation relied on the operating system's
/// "touch sounds" switch. With that switch off - which is a common Android
/// setting - the app produced no sound at all.
///
/// Each effect is played through an [AudioPool] so two taps in quick
/// succession overlap instead of cutting each other off, and so the asset is
/// already loaded when the child taps.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  /// Replaced in tests so no platform channel is ever touched.
  @visibleForTesting
  static SfxBackend? backendOverride;

  static bool sfxEnabled = true;

  /// Whether the platform's audio engine can be reached at all.
  ///
  /// A unit test has no platform binding, and asking for a player there would
  /// wait for an engine that will never answer. The app simply runs without
  /// sound in that case, which is exactly what should happen.
  static bool get engineReady {
    try {
      // Touching the binding throws when it has not been created.
      ServicesBinding.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  static const String _tap = 'audio/qtales_tap.wav';
  static const String _correct = 'audio/qtales_correct.wav';
  static const String _incorrect = 'audio/qtales_incorrect.wav';
  static const String _celebrate = 'audio/qtales_celebrate.wav';

  final Map<String, AudioPool> _pools = {};
  final Set<String> _loading = {};
  bool _disposed = false;

  /// A soft click for buttons and cards.
  static Future<void> tap() async {
    await instance._play(
      _tap,
      volume: 0.55,
      haptic: HapticFeedback.selectionClick,
    );
  }

  /// A bright two-note chime for a right answer.
  static Future<void> correct() async {
    await instance._play(
      _correct,
      volume: 0.75,
      haptic: HapticFeedback.mediumImpact,
    );
  }

  /// A gentle low pair of notes for a wrong answer. It is encouraging rather
  /// than punishing, and it is still clearly different from the right answer.
  static Future<void> incorrect() async {
    await instance._play(
      _incorrect,
      volume: 0.65,
      haptic: HapticFeedback.heavyImpact,
    );
  }

  /// A short arpeggio for a reward or a completed story.
  static Future<void> celebrate() async {
    await instance._play(
      _celebrate,
      volume: 0.8,
      haptic: HapticFeedback.mediumImpact,
    );
  }

  Future<void> _play(
    String asset, {
    required double volume,
    required Future<void> Function() haptic,
  }) async {
    if (!sfxEnabled || _disposed) return;

    if (backendOverride == null && !engineReady) {
      debugPrint('Q-Tales has no audio engine here; running without sound.');
      return;
    }

    if (backendOverride != null) {
      try {
        await backendOverride!(asset);
      } catch (e) {
        debugPrint('Q-Tales sound effect failed: $e');
      }
      return;
    }

    try {
      await haptic();
    } catch (_) {
      // A device without a vibrator must not break the sound.
    }

    try {
      final pool = await _poolFor(asset);
      if (pool == null || _disposed) return;
      // A timeout keeps a missing or unresponsive audio engine from stalling
      // the screen a child is looking at.
      await pool.start(volume: volume).timeout(const Duration(seconds: 3));
    } catch (e) {
      // A missing plugin in a unit test, or a device with no audio route:
      // the app runs silently instead of failing.
      debugPrint('Q-Tales sound effect unavailable here: $e');
    }
  }

  Future<AudioPool?> _poolFor(String asset) async {
    final existing = _pools[asset];
    if (existing != null) return existing;
    if (_loading.contains(asset)) return null;
    _loading.add(asset);
    try {
      final pool = await AudioPool.createFromAsset(
        path: asset,
        maxPlayers: 3,
        minPlayers: 1,
      ).timeout(const Duration(seconds: 3));
      if (_disposed) {
        await pool.dispose();
        return null;
      }
      _pools[asset] = pool;
      return pool;
    } catch (e) {
      debugPrint('Q-Tales could not load $asset: $e');
      return null;
    } finally {
      _loading.remove(asset);
    }
  }

  /// Releases the audio players. Called when the app shuts down.
  Future<void> dispose() async {
    _disposed = true;
    final pools = _pools.values.toList();
    _pools.clear();
    for (final pool in pools) {
      try {
        await pool.dispose();
      } catch (_) {
        // Nothing useful to do while shutting down.
      }
    }
  }
}
