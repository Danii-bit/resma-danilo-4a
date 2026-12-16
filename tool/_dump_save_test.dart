import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/services/sound_service.dart';
import 'package:q_tales/state/learning_state.dart';

/// Review-only: writes a pair-ready save for the browser screenshot run.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('dump save', (tester) async {
    SoundService.sfxEnabled = false;
    final state = LearningState();
    state.stories = await ContentService().loadStories();
    state.sfxOn = false;
    state.musicOn = false;
    state.player1 = PlayerProfile(index: 1, gender: 'girl', name: 'Ana')
      ..customised = true;
    state.player2 = PlayerProfile(index: 2, gender: 'boy', name: 'Ben')
      ..customised = true;
    state.playMode = PlayMode.partner;
    state.confirmPair();
    await tester.runAsync(() async {
      await File(
        'review/QTALES_UNIFIED_UI_DESIGN/_seed_save.json',
      ).writeAsString(jsonEncode(state.toDict()));
    });
  });
}
