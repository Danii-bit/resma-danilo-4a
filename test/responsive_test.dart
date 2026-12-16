import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/app/app.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/state/learning_state.dart';

void main() {
  final sizes = <Size>[
    const Size(360, 800),
    const Size(390, 844),
    const Size(412, 915),
    const Size(430, 932),
  ];

  for (final size in sizes) {
    testWidgets(
      'shell renders at ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final state = LearningState();
        state.stories = [
          StoryData(
            id: 1,
            title: 'The Whispering River',
            location: 'The Riverbank',
            pages: [
              PageData(
                text: 'Once the river whispered.',
                illustration: 'river',
              ),
            ],
            activities: const [],
          ),
        ];
        state.pairReady = true;

        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(QTalesApp(state: state));
        await tester.pump();

        // The wordmark is painted, so the name is carried by image semantics.
        expect(find.bySemanticsLabel('Q-Tales'), findsOneWidget);
        expect(tester.takeException(), isNull);
        semantics.dispose();
      },
    );
  }
}
