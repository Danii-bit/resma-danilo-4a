import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/screens/library_screen.dart';
import 'package:q_tales/screens/progress_screen.dart';
import 'package:q_tales/screens/settings_screen.dart';
import 'package:q_tales/screens/story_intro_screen.dart';
import 'package:q_tales/screens/story_list_screen.dart';
import 'package:q_tales/screens/story_reader_screen.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/theme/q_tales_theme.dart';

/// Final UI/UX Verification Suite.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<LearningState> readyState() async {
    final stories = await ContentService().loadStories();
    return LearningState()
      ..stories = stories
      ..students = [StudentRecord(id: 's1', name: 'Ana')]
      ..activeStudentId = 's1'
      ..bestScores = {1: 0.9, 3: 0.75};
  }

  Widget wrap(Widget child, LearningState state) =>
      MaterialApp(theme: QTalesTheme.theme(), home: child);

  testWidgets('Visual Inspection Suite', (tester) async {
    final state = await readyState();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // List of screens to verify
    final screens = [
      StoryListScreen(state: state),
      StoryIntroScreen(state: state),
      StoryReaderScreen(state: state),
      LibraryScreen(state: state),
      ProgressScreen(state: state),
      SettingsScreen(state: state),
      // Activity and Games require arguments, skip or use specialized setup
    ];

    for (final screen in screens) {
      debugPrint('Testing screen: ${screen.runtimeType}');
      await tester.pumpWidget(wrap(screen, state));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      // If this doesn't throw, layout is likely stable.
      expect(
        tester.takeException(),
        isNull,
        reason: 'Overflow in ${screen.runtimeType}',
      );
    }
  });
}
