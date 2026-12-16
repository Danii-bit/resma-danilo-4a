import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/ui/game_art.dart';
import 'package:q_tales/ui/journey_strip.dart';
import 'package:q_tales/ui/storybook_background.dart';

void main() {
  testWidgets('painted game surfaces render for every state', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              const StoryCard(faceUp: false, child: Text('face down')),
              const StoryCard(
                faceUp: true,
                cornerMark: '1',
                child: Text('face up'),
              ),
              for (final n in [
                'Basket',
                'Coins',
                'Fish',
                'House',
                'Tree',
                'River',
                'Market',
                'Something else',
              ])
                PaintedProp(name: n, child: Text(n)),
              const PaintedWordTile(word: 'river'),
              const PaintedWordTile(word: 'bank', selected: true),
              const PaintedWordTile(word: 'used', used: true),
              SizedBox(
                height: 70,
                child: CustomPaint(
                  painter: MazeGroundPainter(
                    walked: ['market'],
                    route: ['market', 'river'],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('face down'), findsOneWidget);
    expect(find.text('Something else'), findsOneWidget);
  });

  testWidgets('journey strip shows the four steps and the current one', (
    tester,
  ) async {
    for (var step = 0; step < 4; step++) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JourneyStrip(current: step, gameLabel: 'STORY MATCH'),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('READ'), findsOneWidget);
      expect(find.text('TASKS'), findsOneWidget);
      expect(find.text('GAME'), findsOneWidget);
      expect(find.text('RESULT'), findsOneWidget);
    }
  });

  testWidgets('journey strip labels fit a narrow phone at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child ?? const SizedBox(),
        ),
        home: const Scaffold(
          body: JourneyStrip(current: 0, gameLabel: 'STORY MATCH'),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('READ'), findsOneWidget);
    expect(find.text('TASKS'), findsOneWidget);
    expect(find.text('GAME'), findsOneWidget);
    expect(find.text('RESULT'), findsOneWidget);
  });

  testWidgets('journey strip marks an unavailable game step as locked', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JourneyStrip(
            current: 1,
            gameLabel: 'STORY MAKER',
            gameAvailable: false,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testWidgets('storybook background wraps content', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StorybookBackground(
            child: Center(child: Text('inside the world')),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('inside the world'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
