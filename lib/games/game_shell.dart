import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'game_registry.dart';
import '../services/game_session.dart';
import '../ui/game_thumbnails.dart';
import '../ui/storybook_page.dart';

/// Lets the session screen inject the journey strip into any game without every
/// game having to know about it.
class JourneyStripScope extends InheritedWidget {
  final Widget? strip;
  const JourneyStripScope({
    super.key,
    required this.strip,
    required super.child,
  });

  static Widget? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<JourneyStripScope>()?.strip;

  @override
  bool updateShouldNotify(JourneyStripScope old) => old.strip != strip;
}

/// Shared shell for every mini-game: header, round counter, three-rung hint
/// ladder, centered feedback modal and a confirmed exit path.
class GameShell extends StatelessWidget {
  final GameDefinition def;
  final GameSession session;
  final int round;
  final int totalRounds;
  final int hintsLeft;
  final String hintLabel;
  final VoidCallback onHintPressed;
  final VoidCallback onExit;
  final Widget child;
  final Widget? topStrip;

  /// Overrides the registry subtitle when the game had to open in a different
  /// mode (for example the Mission Board's question fallback).
  final String? subtitle;

  const GameShell({
    super.key,
    required this.def,
    required this.session,
    required this.round,
    required this.totalRounds,
    required this.hintsLeft,
    required this.hintLabel,
    required this.onHintPressed,
    required this.onExit,
    required this.child,
    this.topStrip,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final strip = topStrip ?? JourneyStripScope.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit(context);
      },
      child: Scaffold(
        backgroundColor: QTalesColors.canvas,
        appBar: StorybookAppBar(
          title: def.title,
          overline: 'PRACTISE',
          showBack: false,
          leading: StorybookIconButton(
            icon: Icons.close_rounded,
            tooltip: 'Close game',
            onPressed: () => _confirmExit(context),
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (strip != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  QTalesSpace.lg,
                  QTalesSpace.md,
                  QTalesSpace.lg,
                  0,
                ),
                child: strip,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                QTalesSpace.lg,
                QTalesSpace.md,
                QTalesSpace.lg,
                QTalesSpace.sm,
              ),
              child: StorybookCard(
                ornament: false,
                padding: const EdgeInsets.all(QTalesSpace.md),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(QTalesRadius.md),
                      child: GameThumbnail(gameId: def.id, size: 46),
                    ),
                    const SizedBox(width: QTalesSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'ROUND ${round + 1} OF $totalRounds',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: QTalesType.overline.copyWith(
                              color: QTalesColors.primary,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const SizedBox(height: QTalesSpace.xs),
                          StorybookProgressRail(
                            value: totalRounds == 0
                                ? 0
                                : (round + 1) / totalRounds,
                            height: 8,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if ((subtitle ?? def.subtitle).isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  QTalesSpace.lg,
                  0,
                  QTalesSpace.lg,
                  QTalesSpace.sm,
                ),
                child: Text(
                  subtitle ?? def.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: QTalesType.bodySmall.copyWith(
                    color: QTalesColors.inkMuted,
                  ),
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  QTalesSpace.lg,
                  QTalesSpace.xs,
                  QTalesSpace.lg,
                  QTalesSpace.md,
                ),
                child: child,
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: QTalesColors.surface,
                border: Border(
                  top: BorderSide(
                    color: QTalesColors.border,
                    width: QTalesMetrics.borderWidth,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14123A5A),
                    blurRadius: 12,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(
                QTalesSpace.lg,
                QTalesSpace.md,
                QTalesSpace.lg,
                QTalesSpace.md,
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: hintsLeft > 0 ? onHintPressed : null,
                    icon: const Icon(Icons.lightbulb_rounded),
                    label: Text(
                      hintsLeft > 0
                          ? '$hintLabel ($hintsLeft left)'
                          : 'No hints left',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmExit(BuildContext context) async {
    final leave = await showStorybookDialog<bool>(
      context: context,
      icon: Icons.exit_to_app_rounded,
      accent: QTalesColors.goldDeep,
      title: 'Leave this game?',
      builder: (ctx) => Text(
        'Your answered rounds are saved, but this run will be marked incomplete.',
        style: QTalesType.body.copyWith(color: QTalesColors.inkSoft),
      ),
      actions: [
        Builder(
          builder: (ctx) => OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Playing'),
          ),
        ),
        Builder(
          builder: (ctx) => FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Leave'),
          ),
        ),
      ],
    );
    if (leave == true) onExit();
  }
}

/// Centered feedback modal used by every game.
Future<void> showGameFeedback(
  BuildContext context, {
  required bool correct,
  required String title,
  required String explanation,
  String? buttonLabel,
}) {
  return showStorybookDialog<void>(
    context: context,
    icon: correct ? Icons.star_rounded : Icons.lightbulb_rounded,
    accent: correct ? QTalesColors.goldDeep : QTalesColors.primary,
    title: title,
    builder: (ctx) => SingleChildScrollView(
      child: Text(
        explanation,
        style: QTalesType.body.copyWith(color: QTalesColors.inkSoft),
      ),
    ),
    actions: [
      Builder(
        builder: (ctx) => FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(buttonLabel ?? 'Continue'),
        ),
      ),
    ],
  );
}

/// The answer row every game shares: a tactile paper card that can show
/// itself as correct or wrong.
Widget optionCard(
  String label, {
  required VoidCallback? onTap,
  bool? correct,
  bool enabled = true,
  int? letter,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
    child: StorybookOptionCard(
      label: label,
      onTap: onTap,
      correct: correct,
      enabled: enabled,
      leading: letter == null ? null : GameLetterBadge(letter: letter),
    ),
  );
}

/// The A / B / C badge the games and the activities share.
class GameLetterBadge extends StatelessWidget {
  final int letter;
  const GameLetterBadge({super.key, required this.letter});

  @override
  Widget build(BuildContext context) {
    final name = String.fromCharCode(65 + letter);
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: QTalesColors.goldSoft,
        shape: BoxShape.circle,
        border: Border.all(color: QTalesColors.gold, width: 1.4),
      ),
      alignment: Alignment.center,
      child: Text(
        name,
        style: QTalesType.label.copyWith(color: QTalesColors.goldInk),
      ),
    );
  }
}
