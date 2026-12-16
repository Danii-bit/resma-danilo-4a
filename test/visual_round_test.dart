import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/screens/welcome_screen.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/ui/design/q_tales_tokens.dart';
import 'package:q_tales/ui/design/storybook_widgets.dart';
import 'package:q_tales/ui/illustration_view.dart';
import 'package:q_tales/ui/opening_sequence.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('design system', () {
    test('the tokens are complete and readable', () {
      // Every named colour is opaque so nothing disappears into the page.
      final colours = <String, Color>{
        'skyHigh': QTalesColors.skyHigh,
        'sky': QTalesColors.sky,
        'forest': QTalesColors.forest,
        'meadow': QTalesColors.meadow,
        'water': QTalesColors.water,
        'cream': QTalesColors.cream,
        'card': QTalesColors.card,
        'gold': QTalesColors.gold,
        'teal': QTalesColors.teal,
        'ink': QTalesColors.ink,
        'success': QTalesColors.success,
        'danger': QTalesColors.danger,
        'locked': QTalesColors.locked,
      };
      for (final entry in colours.entries) {
        expect(entry.value.a, 1.0, reason: '${entry.key} must be opaque');
      }
    });

    testWidgets('the shared card renders its child and its ornament', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: StorybookCard(child: Text('inside a card'))),
        ),
      );
      await tester.pump();
      expect(find.text('inside a card'), findsOneWidget);
      expect(find.byType(Card), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the themed dialog shows its content and closes', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showStorybookDialog<void>(
                  context: context,
                  title: 'A storybook dialog',
                  icon: Icons.auto_stories_rounded,
                  builder: (ctx) => const Text('the words inside'),
                  actions: [
                    Builder(
                      builder: (ctx) => FilledButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Close'),
                      ),
                    ),
                  ],
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('A storybook dialog'), findsOneWidget);
      expect(find.text('the words inside'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('the words inside'), findsNothing);
    });
  });

  group('environments', () {
    const environments = [
      'river',
      'mountain',
      'forest',
      'old_house',
      'marketplace',
      'big_tree',
      'village',
      'landmark',
    ];

    testWidgets('every environment paints without error', (tester) async {
      for (final env in environments) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: EnvironmentIllustration(environment: env, height: 160),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: env);
      }
    });

    testWidgets('an unknown environment still paints', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EnvironmentIllustration(environment: 'somewhere-else'),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('opening sequence', () {
    testWidgets('plays through and settles on the finished scene', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OpeningSequence(child: Text('the story starts here')),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('the story starts here'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 4000));
      await tester.pumpAndSettle();
      expect(find.text('the story starts here'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reduced motion shows the finished scene immediately', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: OpeningSequence(child: Text('the story starts here')),
            ),
          ),
        ),
      );
      await tester.pump();
      // No animation frame is needed: the scene is already at its end state.
      expect(tester.takeException(), isNull);
      expect(find.text('the story starts here'), findsOneWidget);
    });

    testWidgets('a tap skips to the end instead of blocking the reader', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OpeningSequence(child: Text('the story starts here')),
          ),
        ),
      );
      await tester.pump();
      await tester.tapAt(const Offset(24, 24));
      await tester.pumpAndSettle();
      expect(find.text('the story starts here'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the welcome screen opens with the storybook splash', (
      tester,
    ) async {
      final state = LearningState();
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: WelcomeScreen(state: state),
          ),
        ),
      );
      final semantics = tester.ensureSemantics();
      await tester.pump();
      // The wordmark is painted, so the name is exposed as image semantics.
      expect(find.bySemanticsLabel('Q-Tales'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      expect(find.text('Set Up Readers'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Start'), findsOneWidget);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  });
}
