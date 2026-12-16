import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/services/music_service.dart';
import 'package:q_tales/services/sound_service.dart';
import 'package:q_tales/state/learning_state.dart';

/// The sound settings must really control the sound, must survive a restart,
/// and must not switch off the word pronunciation a learner needs.
void main() {
  tearDown(() {
    MusicService.backendOverride = null;
    SoundService.backendOverride = null;
    SoundService.sfxEnabled = true;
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

  test('the music is enabled at launch even with no save file', () async {
    // The bug: the audio engine was only told what to do when a save file
    // existed. On a fresh install the music service stayed disabled while the
    // switch in Settings showed it as on, so nothing ever played.
    final calls = <bool>[];
    MusicService.backendOverride = (on) async => calls.add(on);

    final state = LearningState();
    await state.init(const []);
    await Future<void>.delayed(Duration.zero);

    expect(state.musicOn, isTrue, reason: 'music is on by default');
    expect(
      calls,
      contains(true),
      reason: 'the engine is told to play at launch',
    );
    expect(MusicService.instance.enabled, isTrue);
  });

  test('the sound effects switch is separate from the music switch', () async {
    final music = <bool>[];
    final effects = <String>[];
    MusicService.backendOverride = (on) async => music.add(on);
    SoundService.backendOverride = (asset) async => effects.add(asset);

    final state = LearningState();
    state.setSfx(false);
    await Future<void>.delayed(Duration.zero);
    expect(SoundService.sfxEnabled, isFalse);

    await SoundService.correct();
    await SoundService.celebrate();
    expect(effects, isEmpty, reason: 'the effects switch really mutes them');

    state.setSfx(true);
    await SoundService.correct();
    expect(effects.length, 1);
    expect(effects.first, contains('correct'));

    // Turning the music off does not touch the effects.
    final musicBefore = music.length;
    state.setMusic(false);
    await Future<void>.delayed(Duration.zero);
    expect(music.length, greaterThan(musicBefore));
    await SoundService.tap();
    expect(effects.length, 2);
  });

  test('each effect has its own sound', () async {
    final effects = <String>[];
    SoundService.backendOverride = (asset) async => effects.add(asset);
    SoundService.sfxEnabled = true;

    await SoundService.tap();
    await SoundService.correct();
    await SoundService.incorrect();
    await SoundService.celebrate();

    expect(effects.length, 4);
    expect(effects.toSet().length, 4, reason: 'four different sounds');
    expect(effects[0], contains('tap'));
    expect(effects[1], contains('correct'));
    expect(effects[2], contains('incorrect'));
    expect(effects[3], contains('celebrate'));
  });

  test('the sound settings survive a restart', () async {
    final state = LearningState();
    state.setMusic(false);
    state.setSfx(false);

    final restarted = LearningState();
    restarted.fromDict(state.toDict());

    expect(restarted.musicOn, isFalse);
    expect(restarted.sfxOn, isFalse);
    expect(SoundService.sfxEnabled, isFalse);
  });

  test('re-entering a screen does not start a second music player', () async {
    final calls = <bool>[];
    MusicService.backendOverride = (on) async => calls.add(on);
    final service = MusicService.instance;

    await service.configure(enabled: true);
    final before = calls.length;

    // Every screen change and every tap calls the retry hook.
    for (var i = 0; i < 10; i++) {
      await service.retryIfNeeded();
    }
    expect(calls.length, before, reason: 'no second player, no restart');
  });

  test('music that is off is never started by a tap', () async {
    final calls = <bool>[];
    MusicService.backendOverride = (on) async => calls.add(on);
    final service = MusicService.instance;

    await service.configure(enabled: false, startNow: false);
    await service.retryIfNeeded();
    expect(calls, [false]);
    expect(service.playing, isFalse);
  });

  test('with no audio engine available, nothing throws', () async {
    MusicService.backendOverride = null;
    SoundService.backendOverride = null;
    final service = MusicService.instance;

    await service.configure(enabled: false, startNow: false);
    await service.retryIfNeeded();
    await SoundService.correct();
    await SoundService.incorrect();
    await SoundService.celebrate();
    await SoundService.tap();
  });
}
