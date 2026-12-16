import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Speaks a single word out loud for the word-help dialog.
///
/// Pronunciation comes from the device's own speech engine (Android TTS,
/// browser speech synthesis on web), so there is nothing extra to download
/// with the app.
///
/// The service never latches itself off after a single failure: a device that
/// is still starting its speech engine, or an engine that is installed later,
/// still works. Instead the UI asks [available] so it can tell the child that
/// no voice is installed rather than leaving a silent button.
class WordAudioService {
  WordAudioService._();
  static final WordAudioService instance = WordAudioService._();

  FlutterTts? _tts;
  bool _unavailable = false;
  bool _probed = false;
  String? _failure;

  /// True when a speech engine answered and can speak English.
  bool get available => _probed && !_unavailable;

  /// True once the engine has been probed and refused to work.
  bool get unavailable => _probed && _unavailable;

  /// Why pronunciation is not available, in words a teacher can read.
  String? get failureReason => _failure;

  Future<void> _ensure() async {
    if (_tts != null) return;
    try {
      final tts = FlutterTts();
      await tts.awaitSpeakCompletion(true);
      await tts.setLanguage('en-US');
      await tts.setSpeechRate(0.45);
      await tts.setVolume(1.0);
      await tts.setPitch(1.0);
      _tts = tts;
      _probed = true;
    } catch (e) {
      _probed = true;
      _unavailable = true;
      _failure = 'This device has no English voice installed.';
      debugPrint('Q-Tales speech engine unavailable: $e');
    }
  }

  /// Speaks [word]. Returns false when no engine could speak it.
  Future<bool> speak(String word) async {
    await _ensure();
    final tts = _tts;
    if (tts == null) return false;
    try {
      await tts.stop();
      await tts.speak(word);
      return true;
    } catch (e) {
      // A platform channel missing in a unit test, or an engine that died
      // mid-sentence: report it instead of pretending it worked.
      _failure = 'This device could not play the pronunciation.';
      debugPrint('Q-Tales could not speak "$word": $e');
      return false;
    }
  }

  /// Forgets a failed engine so the next request tries again.
  void reset() {
    _unavailable = false;
    _probed = false;
    _failure = null;
  }
}
