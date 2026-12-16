import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/services/music_service.dart';
import 'package:q_tales/state/learning_state.dart';

/// The music feature is only as good as its wiring: the switch must control the
/// player, and a missing or refusing player must never take the app down with it.
void main() {
  tearDown(() {
    MusicService.backendOverride = null;
  });

  test('the music switch drives the player, on and off', () async {
    final calls = <bool>[];
    MusicService.backendOverride = (on) async => calls.add(on);

    final state = LearningState();
    state.setMusic(false);
    await Future<void>.delayed(Duration.zero);
    expect(state.musicOn, isFalse);
    expect(calls, [false]);

    state.setMusic(true);
    await Future<void>.delayed(Duration.zero);
    expect(state.musicOn, isTrue);
    expect(calls, [false, true]);
  });

  test('a save that carries a music setting reaches the player', () async {
    final calls = <bool>[];
    MusicService.backendOverride = (on) async => calls.add(on);

    final state = LearningState();
    state.fromDict({
      ...state.toDict(),
      'settings': {'music': false, 'sfx': true},
    });
    await Future<void>.delayed(Duration.zero);
    expect(calls, [false]);
  });

  test('music starts only when it is wanted, and never twice', () async {
    final calls = <bool>[];
    MusicService.backendOverride = (on) async => calls.add(on);
    final service = MusicService.instance;

    await service.configure(enabled: false, startNow: false);
    await service.retryIfNeeded(); // music off: the first tap must do nothing
    expect(calls, [false]);
    expect(service.enabled, isFalse);

    await service.configure(enabled: true);
    expect(calls.last, isTrue);
    expect(service.enabled, isTrue);

    // Further taps while anything is playing must not restart the loop.
    final before = calls.length;
    await service.retryIfNeeded();
    expect(calls.length, before);
  });

  test(
    'a save without music data defaults to playing with the first tap',
    () async {
      final calls = <bool>[];
      MusicService.backendOverride = (on) async => calls.add(on);
      final state = LearningState();

      state.fromDict(state.toDict()); // no 'settings' key at all
      await Future<void>.delayed(Duration.zero);
      expect(state.musicOn, isTrue);
      expect(calls, [true]); // enabled, but playback waits for an interaction
    },
  );

  test(
    'with no player available, disabling music still cannot throw',
    () async {
      MusicService.backendOverride = null;
      await MusicService.instance.configure(enabled: false, startNow: false);
      await MusicService.instance.retryIfNeeded();
    },
  );
}
