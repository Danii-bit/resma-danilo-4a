import 'package:flutter/material.dart';

import 'design/q_tales_tokens.dart';
import 'design/storybook_widgets.dart';
import 'journey_strip.dart';

/// The shared journey readout in a ticket frame.
///
/// Phase 1 established the journey strip as an information surface, never a
/// gate. This frame keeps the four steps legible on a phone and makes the
/// reader and the introduction read as the same book.
class JourneyTicket extends StatelessWidget {
  final int current;
  final String gameLabel;
  final bool gameAvailable;

  const JourneyTicket({
    super.key,
    required this.gameLabel,
    this.current = 0,
    this.gameAvailable = true,
  });

  @override
  Widget build(BuildContext context) => StorybookCard(
    padding: const EdgeInsets.symmetric(
      horizontal: QTalesSpace.sm,
      vertical: 6,
    ),
    radius: QTalesRadius.lg,
    color: QTalesColors.surface,
    ornament: false,
    child: JourneyStrip(
      current: current,
      gameLabel: gameLabel,
      gameAvailable: gameAvailable,
    ),
  );
}
