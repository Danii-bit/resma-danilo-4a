import 'package:flutter/material.dart';

import 'design/q_tales_tokens.dart';

/// The illustrated world that sits behind the app shell.
///
/// It is painted once and never animated, so it costs nothing per frame. The
/// scene is built in depth layers - sky, sun, far hills, meadow, path, trees,
/// foreground - and uses the same palette and the same upper-left light as
/// the adventure map, so the app reads as one place.
class StorybookBackground extends StatelessWidget {
  final Widget child;
  final bool withHills;

  const StorybookBackground({
    super.key,
    required this.child,
    this.withHills = true,
  });

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      CustomPaint(painter: _StorybookPainter(withHills: withHills)),
      child,
    ],
  );
}

class _StorybookPainter extends CustomPainter {
  final bool withHills;
  const _StorybookPainter({required this.withHills});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // Sky.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            QTalesColors.sky,
            QTalesColors.skySoft,
            QTalesColors.skyHaze,
          ],
          stops: [0, 0.45, 0.7],
        ).createShader(rect),
    );

    // Sun with a warm halo, upper-left.
    final sun = Offset(w * 0.16, h * 0.10);
    canvas.drawCircle(
      sun,
      h * 0.20,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF3C4).withValues(alpha: 0.8),
            const Color(0xFFFFF3C4).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: sun, radius: h * 0.20)),
    );
    canvas.drawCircle(sun, h * 0.05, Paint()..color = const Color(0xFFFFF6DA));

    // Soft clouds.
    for (var i = 0; i < 3; i++) {
      final x = w * (0.18 + i * 0.34);
      final y = h * (0.07 + i * 0.045);
      final s = h * (0.030 - i * 0.005);
      final p = Paint()..color = Colors.white.withValues(alpha: 0.55);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: s * 3.2, height: s * 1.4),
        p,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + s * 0.9, y - s * 0.25),
          width: s * 1.9,
          height: s * 1.1,
        ),
        p,
      );
    }

    if (withHills) {
      // Layered hills, hazier the further away they are.
      _hills(canvas, w, h, 0.46, QTalesColors.meadowFar, 0.10);
      _hills(canvas, w, h, 0.55, QTalesColors.meadowLight, 0.09);
      _hills(canvas, w, h, 0.64, const Color(0xFF97BE8E), 0.08);

      // Meadow.
      canvas.drawRect(
        Rect.fromLTWH(0, h * 0.70, w, h * 0.30),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF9BCF88), Color(0xFF7FB972)],
          ).createShader(Rect.fromLTWH(0, h * 0.70, w, h * 0.30)),
      );

      // A winding path.
      final path = Path()
        ..moveTo(w * 0.40, h)
        ..quadraticBezierTo(w * 0.50, h * 0.86, w * 0.47, h * 0.74)
        ..lineTo(w * 0.58, h * 0.74)
        ..quadraticBezierTo(w * 0.62, h * 0.86, w * 0.70, h)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = QTalesColors.goldDeep.withValues(alpha: 0.55),
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.415, h)
          ..quadraticBezierTo(w * 0.512, h * 0.86, w * 0.478, h * 0.745)
          ..lineTo(w * 0.572, h * 0.745)
          ..quadraticBezierTo(w * 0.612, h * 0.86, w * 0.685, h)
          ..close(),
        Paint()..color = QTalesColors.goldBright,
      );

      // Trees along the meadow edge.
      _tree(canvas, w * 0.08, h * 0.78, w * 0.10);
      _tree(canvas, w * 0.90, h * 0.82, w * 0.12);
      _tree(canvas, w * 0.17, h * 0.90, w * 0.08);

      // Foreground band that frames the page.
      canvas.drawPath(
        Path()
          ..moveTo(0, h)
          ..lineTo(0, h * 0.965)
          ..quadraticBezierTo(w * 0.35, h * 0.94, w * 0.70, h * 0.972)
          ..quadraticBezierTo(w * 0.88, h * 0.99, w, h * 0.955)
          ..lineTo(w, h)
          ..close(),
        Paint()..color = const Color(0xD93F6B3C),
      );
    }

    // A soft vignette so cream cards read on top.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.95,
          colors: [Colors.transparent, const Color(0x24102840)],
          stops: const [0.55, 1.0],
        ).createShader(rect),
    );
  }

  void _hills(
    Canvas canvas,
    double w,
    double h,
    double base,
    Color color,
    double bump,
  ) {
    final path = Path()..moveTo(0, h * base);
    for (var i = 0; i <= 4; i++) {
      final x = w * i / 4;
      path.quadraticBezierTo(
        x + w * 0.12,
        h * (base - bump),
        x + w * 0.24,
        h * base,
      );
    }
    path
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _tree(Canvas canvas, double x, double y, double size) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + size * 0.25, y + size * 0.06),
        width: size * 1.5,
        height: size * 0.5,
      ),
      Paint()..color = const Color(0x22102840),
    );
    canvas.drawRect(
      Rect.fromLTWH(x - size * 0.08, y - size * 0.5, size * 0.16, size * 0.52),
      Paint()..color = QTalesColors.bark,
    );
    canvas.drawCircle(
      Offset(x, y - size * 0.68),
      size * 0.50,
      Paint()..color = QTalesColors.forest,
    );
    canvas.drawCircle(
      Offset(x - size * 0.28, y - size * 0.52),
      size * 0.32,
      Paint()..color = QTalesColors.forestLight,
    );
    canvas.drawCircle(
      Offset(x + size * 0.26, y - size * 0.54),
      size * 0.30,
      Paint()..color = const Color(0xFF357A42),
    );
  }

  @override
  bool shouldRepaint(covariant _StorybookPainter oldDelegate) =>
      oldDelegate.withHills != withHills;
}
