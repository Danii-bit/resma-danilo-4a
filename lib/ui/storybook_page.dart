import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design/q_tales_tokens.dart';

/// The shared page chrome for every Q-Tales screen.
///
/// A white Material app bar made the journey screens feel like a different app
/// from the illustrated front page. This header is a slim painted horizon -
/// sky, sun, low green hills and a palm or two - so every page opens inside the
/// same Quezon countryside while the title stays dark and easy to read.
///
/// Keep the band short: it is chrome, not content. The one-screen-first rule
/// still applies to everything below it.
class StorybookAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? overline;
  final List<Widget> actions;
  final bool showBack;

  /// Replaces the back button, e.g. the games' confirmed-exit close button.
  final Widget? leading;

  /// Extra rows pinned under the header (tabs, a progress rail, ...).
  final double extraHeight;

  const StorybookAppBar({
    super.key,
    required this.title,
    this.overline,
    this.actions = const [],
    this.showBack = true,
    this.leading,
    this.extraHeight = 0,
  });

  static const double _contentHeight = 58;

  @override
  Size get preferredSize =>
      Size.fromHeight(_contentHeight + extraHeight);

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final canPop = showBack && Navigator.of(context).canPop();
    return PreferredSize(
      preferredSize: Size.fromHeight(_contentHeight + extraHeight + top),
      child: Semantics(
        header: true,
        child: Container(
          // Drawn in the foreground so the 1.2 px edge never eats into the
          // header's fixed height.
          foregroundDecoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: QTalesColors.warmBorder, width: 1.2),
            ),
          ),
          child: CustomPaint(
            painter: _HorizonPainter(),
            child: Padding(
              padding: EdgeInsets.only(top: top),
              child: Column(
                children: [
                  SizedBox(
                    height: _contentHeight,
                    child: Row(
                      children: [
                        if (leading != null)
                          Padding(
                            padding: const EdgeInsets.only(left: QTalesSpace.sm),
                            child: leading,
                          )
                        else if (canPop)
                          Padding(
                            padding: const EdgeInsets.only(left: QTalesSpace.sm),
                            child: _RoundBackButton(
                              onTap: () => Navigator.maybePop(context),
                            ),
                          )
                        else
                          const SizedBox(width: QTalesSpace.lg),
                        const SizedBox(width: QTalesSpace.xs),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (overline != null)
                                Text(
                                  overline!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: QTalesType.overline.copyWith(
                                    color: QTalesColors.primaryDeep,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: QTalesType.headline.copyWith(
                                  fontSize: 21,
                                  color: QTalesColors.inkStrong,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (actions.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final a in actions) ...[
                                a,
                                const SizedBox(width: QTalesSpace.xs),
                              ],
                            ],
                          ),
                        const SizedBox(width: QTalesSpace.sm),
                      ],
                    ),
                  ),
                  if (extraHeight > 0) SizedBox(height: extraHeight),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The complete page shell: illustrated header, paper body and, when a hub
/// screen asks for it, the shared bottom navigation.
class StorybookPageScaffold extends StatelessWidget {
  final String title;
  final String? overline;
  final List<Widget> actions;
  final Widget child;
  final Widget? bottomNavigationBar;
  final Color backgroundColor;
  final bool showBack;

  const StorybookPageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.overline,
    this.actions = const [],
    this.bottomNavigationBar,
    this.backgroundColor = QTalesColors.canvas,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: backgroundColor,
    appBar: StorybookAppBar(
      title: title,
      overline: overline,
      actions: actions,
      showBack: showBack,
    ),
    bottomNavigationBar: bottomNavigationBar,
    body: child,
  );
}

class _RoundBackButton extends StatelessWidget {
  final VoidCallback onTap;
  const _RoundBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Back',
    child: Tooltip(
      message: 'Back',
      child: Material(
        color: QTalesColors.surface.withValues(alpha: 0.92),
        shape: CircleBorder(
          side: BorderSide(
            color: QTalesColors.primary.withValues(alpha: 0.28),
            width: 1.2,
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: QTalesColors.primaryDeep,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Sky, sun, hills and two palm fans - the same world as the front page,
/// reduced to a 58 px strip.
class _HorizonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, QTalesColors.paper],
        ).createShader(rect),
    );

    // Warm sun, upper right, behind the hills and far from the title.
    canvas.drawCircle(
      Offset(w * 0.9, h * 0.18),
      h * 0.5,
      Paint()..color = QTalesColors.goldSoft.withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      Offset(w * 0.9, h * 0.18),
      h * 0.2,
      Paint()..color = QTalesColors.goldBright.withValues(alpha: 0.45),
    );

    _hills(canvas, w, h, 0.66, const Color(0xFFEDF5E2), h * 0.34, 2);
    _hills(canvas, w, h, 0.86, const Color(0xFFE1EFD2), h * 0.26, 1.4);

    // Palms stay on the left, clear of the header actions on the right.
    _palm(canvas, Offset(-8, h * 0.99), h * 0.44);
    _palm(canvas, Offset(14, h * 1.0), h * 0.30);

    // Gold seam, the thread shared with the bottom navigation.
    canvas.drawRect(
      Rect.fromLTWH(0, h - 2, w, 2),
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Colors.transparent,
            QTalesColors.gold,
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, h - 2, w, 2)),
    );
  }

  void _hills(
    Canvas canvas,
    double w,
    double h,
    double baseline,
    Color color,
    double amplitude,
    double phase,
  ) {
    final path = Path()..moveTo(0, h * baseline);
    for (var i = 0; i <= 4; i++) {
      final x0 = w * i / 4;
      final x1 = w * (i + 1) / 4;
      path.quadraticBezierTo(
        (x0 + x1) / 2,
        h * baseline - amplitude * (0.6 + 0.4 * math.sin(i + phase)),
        x1,
        h * baseline,
      );
    }
    path
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.5));
  }

  void _palm(Canvas canvas, Offset base, double scale) {
    final trunk = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.6, scale * 0.09)
      ..strokeCap = StrokeCap.round
      ..color = QTalesColors.bark.withValues(alpha: 0.5);
    final crown = base.translate(-scale * 0.18, -scale);
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(
          base.dx + scale * 0.12,
          base.dy - scale * 0.55,
          crown.dx,
          crown.dy,
        ),
      trunk,
    );
    final frond = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, scale * 0.06)
      ..strokeCap = StrokeCap.round
      ..color = QTalesColors.forestLight.withValues(alpha: 0.45);
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi * 0.85 + i * math.pi * 0.28;
      canvas.drawPath(
        Path()
          ..moveTo(crown.dx, crown.dy)
          ..quadraticBezierTo(
            crown.dx + math.cos(angle) * scale * 0.34,
            crown.dy + math.sin(angle) * scale * 0.34 - scale * 0.08,
            crown.dx + math.cos(angle) * scale * 0.6,
            crown.dy + math.sin(angle) * scale * 0.6,
          ),
        frond,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HorizonPainter oldDelegate) => false;
}
