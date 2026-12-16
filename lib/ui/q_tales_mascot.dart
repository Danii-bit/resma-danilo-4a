import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design/q_tales_tokens.dart';

/// Q-Tales' permanent welcoming mascot: a friendly reading adventurer.
///
/// IMPORTANT: This is NOT a learner avatar. Learner avatars remain the actual
/// selected profiles in setup, progress, and reader identity. This mascot is a
/// fixed Q-Tales character used only for welcoming/presentation.
///
/// Original code artwork (offline, bundled in source).
class QTalesMascot extends StatefulWidget {
  final double size;

  /// Plays a short, lightweight welcoming wave/blink once, then settles.
  /// Set false to show the friendly static pose immediately.
  final bool animate;

  const QTalesMascot({super.key, this.size = 132, this.animate = true});

  @override
  State<QTalesMascot> createState() => _QTalesMascotState();
}

class _QTalesMascotState extends State<QTalesMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  bool _reduceMotion = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce != _reduceMotion) {
      _reduceMotion = reduce;
      if (_reduceMotion) {
        _controller.value = 0.18; // friendly static pose
        _controller.stop();
      }
    }
    if (!_started && !_reduceMotion && widget.animate) {
      _started = true;
      _controller.forward(from: 0);
    } else if (_reduceMotion || !widget.animate) {
      _controller.value = _reduceMotion ? 0.18 : 0.22;
    }
  }

  @override
  void didUpdateWidget(covariant QTalesMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_reduceMotion || !widget.animate) return;
    if (!_started) {
      _started = true;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _reduceMotion ? 0.18 : _controller.value;
        final wave = math.sin(t * math.pi * 2) * 0.16;
        final bob = _reduceMotion ? 0.0 : math.sin(t * math.pi * 2) * 1.4;
        final blinkPhase = (t * 2.2) % 1.0;
        final blink = !_reduceMotion && blinkPhase > 0.92
            ? ((blinkPhase - 0.92) / 0.08 * math.pi).clamp(0.0, math.pi)
            : 0.0;
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Transform.translate(
            offset: Offset(0, bob),
            child: CustomPaint(
              painter: _QTalesMascotPainter(wave: wave, blink: blink),
            ),
          ),
        );
      },
    );
  }
}

/// Compact mascot badge for tight spaces.
class QTalesMascotBadge extends StatelessWidget {
  final double size;
  const QTalesMascotBadge({super.key, this.size = 54});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [QTalesColors.goldSoft, QTalesColors.skyHaze],
        ),
        shape: BoxShape.circle,
        border: Border.all(color: QTalesColors.gold, width: 2),
        boxShadow: [
          BoxShadow(
            color: QTalesColors.primaryInk.withValues(alpha: 0.10),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const ClipOval(child: QTalesMascot(size: 48, animate: false)),
    );
  }
}

class _QTalesMascotPainter extends CustomPainter {
  final double wave;
  final double blink;

  const _QTalesMascotPainter({required this.wave, required this.blink});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // Ground shadow (contact)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + w * 0.03, h * 0.935),
        width: w * 0.58,
        height: h * 0.09,
      ),
      Paint()..color = QTalesColors.primaryInk.withValues(alpha: 0.13),
    );

    // Legs (adventure trousers) with shading
    for (var i = 0; i < 2; i++) {
      final dx = i == 0 ? -w * 0.075 : w * 0.075;
      final legRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx + dx, h * 0.835),
          width: w * 0.095,
          height: h * 0.14,
        ),
        Radius.circular(w * 0.03),
      );
      canvas.drawRRect(legRect, Paint()..color = const Color(0xFF2F4A6E));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx + dx - w * 0.048, h * 0.765, w * 0.03, h * 0.12),
          Radius.circular(w * 0.02),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.08),
      );
      // boots
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx + dx + w * 0.01, h * 0.905),
            width: w * 0.12,
            height: h * 0.055,
          ),
          Radius.circular(w * 0.025),
        ),
        Paint()..color = QTalesColors.barkDark,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx + dx - w * 0.045, h * 0.875, w * 0.09, h * 0.018),
          Radius.circular(w * 0.01),
        ),
        Paint()..color = QTalesColors.gold.withValues(alpha: 0.7),
      );
    }

    // Body / adventure vest with depth
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, h * 0.67),
        width: w * 0.36,
        height: h * 0.29,
      ),
      Radius.circular(w * 0.09),
    );
    canvas.drawRRect(bodyRect, Paint()..color = QTalesColors.primary);
    // highlight
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.17, h * 0.535, w * 0.12, h * 0.22),
        Radius.circular(w * 0.06),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.10),
    );
    // inner shirt
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, h * 0.66),
          width: w * 0.14,
          height: h * 0.22,
        ),
        Radius.circular(w * 0.04),
      ),
      Paint()..color = const Color(0xFFF7FBFF),
    );
    // vest opening stroke
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = QTalesColors.primaryDeep
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    // satchel strap
    canvas.drawLine(
      Offset(cx - w * 0.15, h * 0.56),
      Offset(cx + w * 0.09, h * 0.78),
      Paint()
        ..color = QTalesColors.goldDeep
        ..strokeWidth = w * 0.028
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(cx + w * 0.07, h * 0.75),
      w * 0.028,
      Paint()..color = QTalesColors.gold,
    );

    // Open book (left hand)
    final bookCenter = Offset(cx - w * 0.22, h * 0.66);
    _drawBook(canvas, bookCenter, w, h);

    // Left arm (holding book)
    final leftArm = Path()
      ..moveTo(cx - w * 0.17, h * 0.59)
      ..quadraticBezierTo(
        cx - w * 0.27,
        h * 0.62,
        bookCenter.dx + w * 0.03,
        bookCenter.dy - h * 0.005,
      );
    canvas.drawPath(
      leftArm,
      Paint()
        ..color = QTalesColors.primaryLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.058
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      leftArm,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(bookCenter.dx + w * 0.03, bookCenter.dy - h * 0.005),
      w * 0.034,
      Paint()..color = const Color(0xFFF3CFA8),
    );

    // Right waving arm
    canvas.save();
    final shoulder = Offset(cx + w * 0.17, h * 0.585);
    canvas.translate(shoulder.dx, shoulder.dy);
    canvas.rotate(-0.82 + wave);
    final armPaint = Paint()
      ..color = QTalesColors.primaryLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.058
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, Offset(w * 0.015, -h * 0.175), armPaint);
    canvas.drawCircle(
      Offset(w * 0.015, -h * 0.185),
      w * 0.036,
      Paint()..color = const Color(0xFFF3CFA8),
    );
    final fingerPaint = Paint()
      ..color = const Color(0xFFF3CFA8)
      ..strokeWidth = w * 0.018
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(-0.005 * w, -h * 0.212),
      Offset(-w * 0.03, -h * 0.242),
      fingerPaint,
    );
    canvas.drawLine(
      Offset(w * 0.012, -h * 0.216),
      Offset(w * 0.012, -h * 0.252),
      fingerPaint,
    );
    canvas.drawLine(
      Offset(w * 0.03, -h * 0.212),
      Offset(w * 0.05, -h * 0.24),
      fingerPaint,
    );
    canvas.restore();

    // Neck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, h * 0.51),
          width: w * 0.095,
          height: h * 0.06,
        ),
        Radius.circular(w * 0.025),
      ),
      Paint()..color = const Color(0xFFF1CFA8),
    );

    // Head
    final headCenter = Offset(cx, h * 0.40);
    canvas.drawCircle(
      headCenter,
      w * 0.152,
      Paint()..color = const Color(0xFFF6D7B0),
    );
    // cheek/jaw shading
    canvas.drawCircle(
      Offset(cx + w * 0.06, h * 0.43),
      w * 0.11,
      Paint()..color = const Color(0xFFF0CFA4).withValues(alpha: 0.35),
    );
    // ears
    for (final dx in [-w * 0.152, w * 0.152]) {
      canvas.drawCircle(
        Offset(cx + dx, h * 0.405),
        w * 0.03,
        Paint()..color = const Color(0xFFF0CCA2),
      );
    }

    // Adventure cap/hair
    final cap = Path()
      ..moveTo(cx - w * 0.162, h * 0.395)
      ..quadraticBezierTo(cx - w * 0.165, h * 0.25, cx, h * 0.235)
      ..quadraticBezierTo(cx + w * 0.165, h * 0.25, cx + w * 0.162, h * 0.395)
      ..quadraticBezierTo(cx + w * 0.05, h * 0.365, cx, h * 0.372)
      ..quadraticBezierTo(cx - w * 0.05, h * 0.365, cx - w * 0.162, h * 0.395)
      ..close();
    canvas.drawPath(cap, Paint()..color = QTalesColors.primaryDeep);
    // cap highlight
    canvas.drawPath(
      Path()
        ..moveTo(cx - w * 0.08, h * 0.28)
        ..quadraticBezierTo(cx - w * 0.02, h * 0.255, cx + w * 0.04, h * 0.275)
        ..quadraticBezierTo(cx, h * 0.30, cx - w * 0.08, h * 0.28)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );
    // brim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx + w * 0.03, h * 0.372),
          width: w * 0.34,
          height: h * 0.038,
        ),
        Radius.circular(w * 0.02),
      ),
      Paint()..color = QTalesColors.gold,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.13, h * 0.353, w * 0.20, h * 0.012),
        Radius.circular(w * 0.01),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );
    _drawStar(canvas, Offset(cx, h * 0.30), w * 0.03, QTalesColors.goldSoft);

    // Face
    final eyeY = h * 0.398;
    final eyeH = math.max(
      0.004,
      w * 0.023 * (1 - math.sin(blink).clamp(0.0, 1.0)),
    );
    for (final dx in [-w * 0.054, w * 0.054]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + dx, eyeY),
          width: w * 0.046,
          height: eyeH * 2.1,
        ),
        Paint()..color = Colors.white,
      );
      if (blink < 1.2) {
        canvas.drawCircle(
          Offset(cx + dx + w * 0.006, eyeY),
          w * 0.0145,
          Paint()..color = QTalesColors.inkStrong,
        );
        canvas.drawCircle(
          Offset(cx + dx + w * 0.012, eyeY - w * 0.005),
          w * 0.005,
          Paint()..color = Colors.white,
        );
      }
    }
    // eyebrows
    for (final side in [-1.0, 1.0]) {
      final ex = cx + side * w * 0.054;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(ex, eyeY - w * 0.032),
          width: w * 0.052,
          height: w * 0.03,
        ),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = QTalesColors.primaryDeep
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.013
          ..strokeCap = StrokeCap.round,
      );
    }
    // smile
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h * 0.438),
        width: w * 0.115,
        height: w * 0.078,
      ),
      0.12 * math.pi,
      0.76 * math.pi,
      false,
      Paint()
        ..color = QTalesColors.inkStrong
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.015
        ..strokeCap = StrokeCap.round,
    );
    // cheeks
    for (final dx in [-w * 0.1, w * 0.1]) {
      canvas.drawCircle(
        Offset(cx + dx, h * 0.428),
        w * 0.024,
        Paint()..color = const Color(0xFFFF9FB5).withValues(alpha: 0.26),
      );
    }
  }

  void _drawBook(Canvas canvas, Offset center, double w, double h) {
    final bw = w * 0.145;
    final bh = h * 0.105;
    // glow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: bw + 7, height: bh + 7),
        Radius.circular(w * 0.02),
      ),
      Paint()..color = QTalesColors.gold.withValues(alpha: 0.20),
    );
    canvas.save();
    canvas.translate(center.dx, center.dy);
    // left page
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-bw * 0.48, -bh * 0.42, bw * 0.46, bh * 0.84),
        Radius.circular(w * 0.012),
      ),
      Paint()..color = const Color(0xFFFFFAF0),
    );
    // right page
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(bw * 0.02, -bh * 0.42, bw * 0.46, bh * 0.84),
        Radius.circular(w * 0.012),
      ),
      Paint()..color = Colors.white,
    );
    // spine
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: w * 0.013,
          height: bh * 0.86,
        ),
        Radius.circular(2),
      ),
      Paint()..color = QTalesColors.goldDeep,
    );
    // cover edge
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-bw * 0.5, -bh * 0.44, bw * 1.0, bh * 0.88),
        Radius.circular(w * 0.015),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = QTalesColors.gold.withValues(alpha: 0.45),
    );
    // lines
    final linePaint = Paint()
      ..color = QTalesColors.sky.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = -bh * 0.18 + i * bh * 0.18;
      canvas.drawLine(Offset(-bw * 0.38, y), Offset(-bw * 0.12, y), linePaint);
      canvas.drawLine(Offset(bw * 0.12, y), Offset(bw * 0.38, y), linePaint);
    }
    canvas.restore();
  }

  void _drawStar(Canvas canvas, Offset c, double r, Color color) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = Offset(c.dx + math.cos(a) * rad, c.dy + math.sin(a) * rad);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _QTalesMascotPainter oldDelegate) =>
      oldDelegate.wave != wave || oldDelegate.blink != blink;
}
