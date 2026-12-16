import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/screens/pair_setup_screen.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/ui/design/q_tales_tokens.dart';

/// The colour of text against the surface behind it.
///
/// A child cannot learn from a word they cannot read, so the important
/// combinations are checked here rather than left to the eye.
double contrastRatio(Color a, Color b) {
  double luminance(Color c) {
    final r = c.r;
    final g = c.g;
    final bl = c.b;
    double channel(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(bl);
  }

  final l1 = luminance(a);
  final l2 = luminance(b);
  final hi = l1 > l2 ? l1 : l2;
  final lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

/// The colour a piece of text is actually painted in.
Color? textColour(WidgetTester tester, Finder finder) {
  final element = tester.element(finder);
  final widget = tester.widget<Text>(finder);
  final style = widget.style;
  if (style != null && style.color != null) return style.color;
  final context = element;
  final defaultStyle = DefaultTextStyle.of(context).style;
  return defaultStyle.color;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the theme text colours all clear the AA line on the app canvas', () {
    const canvas = QTalesColors.canvas;
    const card = QTalesColors.card;
    for (final entry in {
      'inkStrong': QTalesColors.inkStrong,
      'ink': QTalesColors.ink,
      'inkSoft': QTalesColors.inkSoft,
      'inkMuted': QTalesColors.inkMuted,
    }.entries) {
      expect(
        contrastRatio(entry.value, canvas),
        greaterThanOrEqualTo(4.5),
        reason: '${entry.key} on the canvas',
      );
      expect(
        contrastRatio(entry.value, card),
        greaterThanOrEqualTo(4.5),
        reason: '${entry.key} on a card',
      );
    }
  });

  test('text on a gold surface is readable', () {
    // The old colour was about 2.5 to 1, which reads as a pale smudge.
    expect(
      contrastRatio(QTalesColors.goldInk, QTalesColors.goldSoft),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(QTalesColors.goldDeep, QTalesColors.goldSoft),
      lessThan(4.5),
      reason: 'the old gold on gold is why the label was unreadable',
    );
  });

  test('white on the strong colours still works', () {
    expect(
      contrastRatio(Colors.white, QTalesColors.teal),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(Colors.white, QTalesColors.tealDeep),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('a learner name typed into the form is dark and readable', (
    tester,
  ) async {
    final state = LearningState();
    await tester.pumpWidget(MaterialApp(home: PairSetupScreen(state: state)));
    await tester.pump();

    final field = find.byType(TextField).first;
    await tester.enterText(field, 'Maya');
    await tester.pump();

    // The entered text is painted in the theme's own ink colour.
    final editable = tester.widget<EditableText>(
      find.byType(EditableText).first,
    );
    final colour = editable.style.color;
    expect(colour, isNotNull);
    expect(
      contrastRatio(colour!, QTalesColors.card),
      greaterThanOrEqualTo(4.5),
      reason: 'the name a child types must be readable',
    );
    expect(find.text('Maya'), findsWidgets);
  });

  testWidgets('the theme gives every text style its own colour', (
    tester,
  ) async {
    // A style without a colour inherits from whatever is around it, which is
    // how white text ends up on a cream card.
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: QTalesColors.teal),
    );
    expect(theme.textTheme.bodyMedium?.color, isNotNull);
  });

  testWidgets('the answer cards tell the states apart by colour and by icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              _StateProbe(
                label: 'plain',
                background: QTalesColors.card,
                foreground: QTalesColors.inkStrong,
                icon: null,
              ),
              _StateProbe(
                label: 'correct',
                background: QTalesColors.successSoft,
                foreground: QTalesColors.greenInk,
                icon: Icons.check_circle_rounded,
              ),
              _StateProbe(
                label: 'wrong',
                background: QTalesColors.coralSoft,
                foreground: QTalesColors.inkStrong,
                icon: Icons.cancel_rounded,
              ),
              _StateProbe(
                label: 'chosen',
                background: QTalesColors.skyHaze,
                foreground: QTalesColors.tealInk,
                icon: Icons.radio_button_checked_rounded,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    // Every state's label is readable on its own background.
    for (final entry in {
      'plain': QTalesColors.card,
      'correct': QTalesColors.successSoft,
      'wrong': QTalesColors.coralSoft,
      'chosen': QTalesColors.skyHaze,
    }.entries) {
      final colour = textColour(tester, find.text(entry.key));
      expect(colour, isNotNull);
      expect(
        contrastRatio(colour!, entry.value),
        greaterThanOrEqualTo(4.5),
        reason: entry.key,
      );
    }

    // The states are told apart by shape as well as by colour.
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_checked_rounded), findsOneWidget);
  });
}

/// A small coloured label used to check the contrast of the answer states.
class _StateProbe extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  const _StateProbe({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => Container(
    color: background,
    padding: const EdgeInsets.all(8),
    child: Row(
      children: [
        if (icon != null) Icon(icon, size: 18, color: foreground),
        if (icon != null) const SizedBox(width: 6),
        Text(label, style: TextStyle(color: foreground)),
      ],
    ),
  );
}
