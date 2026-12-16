import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/screens/settings_screen.dart';
import 'package:q_tales/screens/welcome_screen.dart';
import 'package:q_tales/state/learning_state.dart';

const godotSave =
    '{"version":3,'
    '"player_1":{"index":1,"name":"Andrei","gender":"boy","avatar":{"gender":"boy","hair_style":"spiky","skin":"s2","hair_color":"h1","outfit":"c1","accessory":"cap"},"customised":true},'
    '"player_2":{"index":2,"name":"Maria","gender":"girl","avatar":{"gender":"girl"},"customised":true},'
    '"pair_ready":true,'
    '"team":{"unlocked_story":2,"best_scores":{"1":0.8},"activity_results":{},"completed_stories":["1"],"attempts":{"1":2}},'
    '"rewards":{"stars":1,"coins":12,"badges":[]},'
    '"students":{"active_id":"s1","next":3,"slots":{"1":"s1"},'
    '"list":[{"id":"s1","name":"Andrei","grade":"Grade 4","gender":"boy","avatar":{"gender":"boy","hair_style":"spiky"},"customised":true,"created_at":1}],'
    '"progress":{"s1":{"stories":{"1":{"attempts":2,"best":0.8,"latest":0.8,"completed":true}},"skills":{},"vocab":{},"history":[],"games":{}}}}}';

void main() {
  testWidgets('welcome explains a recovered save instead of failing silently', (
    tester,
  ) async {
    final state = LearningState();
    state.saveProblem = 'The save could not be read.';
    state.recoveredFromBackup = true;

    await tester.pumpWidget(MaterialApp(home: WelcomeScreen(state: state)));
    await tester.pump();

    expect(find.textContaining('restored from backup'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(find.textContaining('restored from backup'), findsNothing);
  });

  testWidgets(
    'settings imports a Godot save after a preview and a confirmation',
    (tester) async {
      final state = LearningState();
      await tester.binding.setSurfaceSize(const Size(800, 1800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(home: SettingsScreen(state: state)));
      await tester.pump();

      await tester.tap(find.text('Import from Q-Tales (Godot)'));
      await tester.pumpAndSettle();
      expect(find.text('Import a Godot save'), findsOneWidget);

      await tester.enterText(find.byType(TextField), godotSave);
      await tester.tap(find.text('Preview'));
      await tester.pumpAndSettle();

      expect(find.text('Import this progress?'), findsOneWidget);
      expect(find.textContaining('Stories completed: 1'), findsOneWidget);

      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();

      expect(state.player1.name, 'Andrei');
      expect(state.unlockedStory, 2);
      expect(find.text('Progress imported.'), findsOneWidget);
    },
  );

  testWidgets('a damaged save is refused with an explanation', (tester) async {
    final state = LearningState();
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(home: SettingsScreen(state: state)));
    await tester.pump();

    await tester.tap(find.text('Import from Q-Tales (Godot)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'this is not json');
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Cannot import'), findsOneWidget);
    expect(state.pairReady, isFalse);
  });

  testWidgets('audio settings are wired to persisted state', (tester) async {
    final state = LearningState();
    await tester.pumpWidget(MaterialApp(home: SettingsScreen(state: state)));
    await tester.pump();

    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pumpAndSettle();
    expect(state.musicOn, isFalse);

    await tester.tap(find.text('Sound effects'));
    await tester.pumpAndSettle();
    expect(state.sfxOn, isFalse);
  });
}
