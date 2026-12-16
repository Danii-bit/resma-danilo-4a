import 'package:flutter/material.dart';

import 'design/q_tales_tokens.dart';

/// The journey strip: READ -> TASKS -> GAME -> RESULT.
///
/// It is a readout, never a gate: it tells a child where they are and what
/// comes next. The steps sit on a golden trail so the order is visible at a
/// glance, and the labels stay short enough to read on a narrow phone.
///
/// [gameLabel] carries the full reward-game title for screen readers; the
/// visible step stays simply "GAME" so four labels always fit across the
/// screen.
class JourneyStrip extends StatelessWidget {
  final int current;
  final String gameLabel;
  final bool gameAvailable;

  const JourneyStrip({
    super.key,
    required this.current,
    this.gameLabel = 'GAME',
    this.gameAvailable = true,
  });

  @override
  Widget build(BuildContext context) {
    const steps = <_Step>[
      _Step(Icons.auto_stories_rounded, 'READ'),
      _Step(Icons.psychology_alt_rounded, 'TASKS'),
      _Step(Icons.sports_esports_rounded, 'GAME'),
      _Step(Icons.emoji_events_rounded, 'RESULT'),
    ];

    final gameName = gameLabel.trim().isEmpty
        ? 'game'
        : gameLabel.toLowerCase();
    final stepLabel = current == 2
        ? gameName
        : steps[current].label.toLowerCase();
    final suffix = (current == 2 && !gameAvailable)
        ? ' (not available yet)'
        : '';
    return Semantics(
      container: true,
      label: 'Reading journey, step ${current + 1} of 4: $stepLabel$suffix',
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // The golden trail behind the steps.
              Positioned(
                left: 26,
                right: 26,
                child: CustomPaint(
                  size: const Size(double.infinity, 6),
                  painter: _TrailPainter(),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < steps.length; i++)
                    Expanded(
                      child: _StepBadge(
                        step: steps[i],
                        state: i < current
                            ? _State.done
                            : i == current
                            ? _State.active
                            : (i == 2 && !gameAvailable)
                            ? _State.unavailable
                            : _State.waiting,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _State { done, active, waiting, unavailable }

class _Step {
  final IconData icon;
  final String label;
  const _Step(this.icon, this.label);
}

class _StepBadge extends StatelessWidget {
  final _Step step;
  final _State state;

  const _StepBadge({required this.step, required this.state});

  @override
  Widget build(BuildContext context) {
    final Color fill;
    final Color iconColor;
    final Color labelColor;
    switch (state) {
      case _State.done:
        fill = QTalesColors.success;
        iconColor = Colors.white;
        labelColor = QTalesColors.journeyDone;
      case _State.active:
        fill = QTalesColors.teal;
        iconColor = Colors.white;
        labelColor = QTalesColors.journeyCurrent;
      case _State.unavailable:
        fill = QTalesColors.lockedSoft;
        iconColor = QTalesColors.inkMuted;
        labelColor = QTalesColors.journeyUnavailable;
      case _State.waiting:
        fill = QTalesColors.cream;
        iconColor = QTalesColors.journeyWaiting;
        labelColor = QTalesColors.journeyWaiting;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(
              color: state == _State.active
                  ? QTalesColors.goldBright
                  : QTalesColors.border,
              width: state == _State.active ? 2.4 : 1.4,
            ),
            boxShadow: state == _State.active
                ? [
                    BoxShadow(
                      color: QTalesColors.gold.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            state == _State.unavailable ? Icons.lock_outline : step.icon,
            size: 16,
            color: iconColor,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          step.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: QTalesType.caption.copyWith(
            fontSize: 11,
            height: 1.1,
            letterSpacing: 0.4,
            color: labelColor,
            fontWeight: state == _State.active
                ? FontWeight.w800
                : FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _TrailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final path = Path()
      ..moveTo(0, y)
      ..lineTo(size.width, y);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = QTalesColors.gold.withValues(alpha: 0.65),
    );
  }

  @override
  bool shouldRepaint(covariant _TrailPainter oldDelegate) => false;
}
