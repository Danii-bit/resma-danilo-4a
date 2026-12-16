import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design/q_tales_tokens.dart';

/// The opening of Q-Tales: a storybook that opens.
///
/// One `AnimationController` drives the whole sequence, so the scene, the
/// title, the book, the sparkles, the greeting mascot and the call to action
/// all move together. The sequence is short, never blocks interaction (a tap
/// anywhere skips to the end) and disappears completely when the system asks
/// for reduced motion - in that case the finished picture is shown at once.
class OpeningSequence extends StatefulWidget {
  final Widget child;
  final Widget? title;
  final Widget? mascot;
  final Duration duration;

  const OpeningSequence({
    super.key,
    required this.child,
    this.title,
    this.mascot,
    this.duration = const Duration(milliseconds: 3600),
  });

  @override
  State<OpeningSequence> createState() => _OpeningSequenceState();
}

class _OpeningSequenceState extends State<OpeningSequence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  bool _finished = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce && _c.value == 0) {
      // Reduced motion: show the finished storybook straight away.
      _c.value = 1;
      _finished = true;
    } else if (!_finished) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Jump to the end: the reader asked to skip the opening.
  void _skip() {
    if (_finished) return;
    _c.animateTo(1, duration: const Duration(milliseconds: 260));
  }

  /// A gentle stage between two values, eased.
  ///
  /// The eased result is clamped because some curves (easeOutBack) deliberately
  /// overshoot 1.0. These stages feed Opacity, which only accepts 0..1, so an
  /// unclamped overshoot would assert on the first frame.
  double _stage(double from, double to, {Curve curve = Curves.easeOutCubic}) {
    if (_c.value <= from) return 0;
    if (_c.value >= to) return 1;
    final t = ((_c.value - from) / (to - from)).clamp(0.0, 1.0);
    return curve.transform(t).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onTap: _skip,
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final sky = _stage(0.00, 0.18);
        final clouds = _stage(0.12, 0.46);
        final mountains = _stage(0.30, 0.68);
        final hills = _stage(0.46, 0.82);
        final ground = _stage(0.60, 0.94);
        // A slow camera settle: the world eases back into place.
        final camera = _stage(0.00, 0.72, curve: Curves.easeOutCubic);
        final title = _stage(0.70, 0.94, curve: Curves.easeOutBack);
        final book = _stage(0.78, 1.0, curve: Curves.easeOutCubic);
        final sparkle = _stage(0.86, 1.0);
        final content = _stage(0.88, 1.0);
        final greet = _stage(0.92, 1.0);

        return Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _OpeningPainter(
                  sky: sky,
                  clouds: clouds,
                  mountains: mountains,
                  hills: hills,
                  ground: ground,
                  sparkle: sparkle,
                  camera: camera,
                ),
              ),
            ),
            if (widget.title != null)
              Align(
                alignment: Alignment.topCenter,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 26,
                      left: 20,
                      right: 20,
                    ),
                    child: Opacity(
                      opacity: title,
                      child: Transform.scale(
                        scale: 0.86 + 0.14 * title,
                        child: widget.title,
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.mascot != null)
              Positioned(
                right: 18,
                bottom: 26,
                child: Opacity(
                  opacity: greet,
                  child: Transform.translate(
                    offset: Offset(0, 10 * (1 - greet)),
                    child: Transform.rotate(
                      angle: 0.06 * math.sin(greet * math.pi),
                      child: widget.mascot,
                    ),
                  ),
                ),
              ),
            Center(
              child: Opacity(
                opacity: content,
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - content)),
                  child: widget.child,
                ),
              ),
            ),
            if (book > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _BookPainter(book),
                    size: const Size(double.infinity, 120),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// The world that opens: sky, sun, clouds, mountains, hills, meadow and a
/// foreground frame. Every layer arrives in its own time.
class _OpeningPainter extends CustomPainter {
  final double sky;
  final double clouds;
  final double mountains;
  final double hills;
  final double ground;
  final double sparkle;
  final double camera;

  const _OpeningPainter({
    required this.sky,
    required this.clouds,
    required this.mountains,
    required this.hills,
    required this.ground,
    required this.sparkle,
    required this.camera,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // The camera settles: the scene starts a touch too large and eases back,
    // like a camera pulling back over the world.
    if (camera < 1) {
      final scale = 1.045 - 0.045 * camera;
      canvas.save();
      canvas.translate(w / 2, h * 0.62);
      canvas.scale(scale);
      canvas.translate(-w / 2, -h * 0.62);
    }

    // Sky.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(QTalesColors.skyHaze, QTalesColors.skyHigh, sky)!,
            Color.lerp(QTalesColors.skyHaze, QTalesColors.sky, sky)!,
            Color.lerp(QTalesColors.skyHaze, QTalesColors.skySoft, sky * 0.85)!,
            QTalesColors.skyHaze,
          ],
          stops: const [0, 0.28, 0.50, 0.72],
        ).createShader(rect),
    );

    // Warm sun with halo and soft rays (grounded, non-distracting).
    final sun = Offset(w * 0.12, h * 0.095);
    canvas.drawCircle(
      sun,
      h * 0.19,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF5D0).withValues(alpha: 0.95 * sky),
            const Color(0xFFFFE9A8).withValues(alpha: 0.25 * sky),
            const Color(0xFFFFE9A8).withValues(alpha: 0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: sun, radius: h * 0.19)),
    );
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        sun + Offset(math.cos(a) * h * 0.055, math.sin(a) * h * 0.055),
        sun + Offset(math.cos(a) * h * 0.105, math.sin(a) * h * 0.105),
        Paint()
          ..color = const Color(0xFFFFF2C8).withValues(alpha: 0.22 * sky)
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(
      sun,
      h * 0.046,
      Paint()..color = const Color(0xFFFFFAE8).withValues(alpha: sky),
    );

    // Clouds drift in from the sides (layered, soft).
    void cloud(double cx, double cy, double s, double alpha, double driftMul) {
      final drift = (1 - clouds) * driftMul;
      final x = w * cx + drift;
      final y = h * cy;
      final p = Paint()..color = Colors.white.withValues(alpha: alpha * clouds);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: s * 3.4, height: s * 1.45),
        p,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + s * 0.95, y - s * 0.22),
          width: s * 1.95,
          height: s * 1.1,
        ),
        p,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x - s * 0.92, y - s * 0.14),
          width: s * 1.65,
          height: s * 0.98,
        ),
        p,
      );
    }

    cloud(0.16, 0.075, h * 0.031, 0.68, -42);
    cloud(0.48, 0.115, h * 0.025, 0.52, 36);
    cloud(0.78, 0.085, h * 0.028, 0.60, 44);
    cloud(0.33, 0.045, h * 0.018, 0.38, -24);
    cloud(0.90, 0.145, h * 0.020, 0.42, 28);

    // Mountains rise into place.
    if (mountains > 0) {
      final rise = (1 - mountains) * h * 0.05;
      canvas.save();
      canvas.translate(0, rise);
      _range(
        canvas,
        w,
        h,
        base: 0.42,
        color: const Color(0xFFA9C2C9).withValues(alpha: mountains),
        peaks: 3,
        height: h * 0.085,
      );
      _range(
        canvas,
        w,
        h,
        base: 0.48,
        color: QTalesColors.meadowFar.withValues(alpha: mountains),
        peaks: 4,
        height: h * 0.055,
      );
      canvas.restore();
    }

    // Hills roll in.
    if (hills > 0) {
      final rise = (1 - hills) * h * 0.04;
      canvas.save();
      canvas.translate(0, rise);
      _rolling(
        canvas,
        w,
        h,
        0.53,
        QTalesColors.meadowLight.withValues(alpha: hills),
        h * 0.04,
      );
      canvas.restore();
    }

    // The meadow and its path.
    if (ground > 0) {
      final top = h * 0.60;
      canvas.drawRect(
        Rect.fromLTWH(0, top, w, h - top),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(
                QTalesColors.skyHaze,
                const Color(0xFF9BCF88),
                ground,
              )!,
              Color.lerp(
                QTalesColors.skyHaze,
                const Color(0xFF83BE72),
                ground,
              )!,
            ],
          ).createShader(Rect.fromLTWH(0, top, w, h - top)),
      );

      // The golden trail, exactly as on the adventure map.
      final path = Path()
        ..moveTo(w * 0.40, h)
        ..quadraticBezierTo(w * 0.50, h * 0.86, w * 0.47, h * 0.74)
        ..lineTo(w * 0.60, h * 0.74)
        ..quadraticBezierTo(w * 0.64, h * 0.86, w * 0.72, h)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = QTalesColors.goldDeep.withValues(alpha: 0.5 * ground),
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.415, h)
          ..quadraticBezierTo(w * 0.512, h * 0.86, w * 0.478, h * 0.745)
          ..lineTo(w * 0.592, h * 0.745)
          ..quadraticBezierTo(w * 0.632, h * 0.86, w * 0.705, h)
          ..close(),
        Paint()..color = QTalesColors.goldBright.withValues(alpha: ground),
      );

      // Trees frame the meadow, in the same four silhouettes as the map.
      _tree(canvas, w * 0.10, h * 0.72, w * 0.10, ground, 0);
      _tree(canvas, w * 0.19, h * 0.70, w * 0.075, ground, 2);
      _tree(canvas, w * 0.86, h * 0.75, w * 0.12, ground, 1);
      _tree(canvas, w * 0.93, h * 0.71, w * 0.08, ground, 3);
    }

    // Foreground grass.
    if (ground > 0) {
      canvas.drawPath(
        Path()
          ..moveTo(0, h)
          ..lineTo(0, h * 0.965)
          ..quadraticBezierTo(w * 0.35, h * 0.94, w * 0.70, h * 0.972)
          ..quadraticBezierTo(w * 0.88, h * 0.99, w, h * 0.955)
          ..lineTo(w, h)
          ..close(),
        Paint()..color = const Color(0xD93F6B3C).withValues(alpha: ground),
      );
    }

    // Golden sparkles drifting up.
    if (sparkle > 0) {
      final rnd = math.Random(5);
      for (var i = 0; i < 10; i++) {
        final t = ((sparkle * 1.6) - i * 0.11).clamp(0.0, 1.0);
        final x = w * (0.08 + 0.09 * i) + math.sin(i * 2.1) * w * 0.04;
        final y = h * (0.62 - 0.30 * t);
        final a = (math.sin(t * math.pi) * 0.9).clamp(0.0, 1.0);
        if (a <= 0.01) continue;
        canvas.drawCircle(
          Offset(x, y),
          2.6 + rnd.nextDouble() * 1.6,
          Paint()..color = QTalesColors.goldSoft.withValues(alpha: a),
        );
      }
    }

    if (camera < 1) canvas.restore();
  }

  void _range(
    Canvas canvas,
    double w,
    double h, {
    required double base,
    required Color color,
    required int peaks,
    required double height,
  }) {
    final path = Path()..moveTo(0, h * base);
    final step = w / peaks;
    for (var i = 0; i < peaks; i++) {
      final x = i * step;
      path.lineTo(x + step * 0.5, h * base - height * (i.isEven ? 1 : 0.72));
      path.lineTo(x + step, h * base);
    }
    path
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _rolling(
    Canvas canvas,
    double w,
    double h,
    double base,
    Color color,
    double bump,
  ) {
    final y = h * base;
    final path = Path()..moveTo(0, y);
    for (var i = 0; i < 4; i++) {
      final x = w * i / 4;
      final step = w * 0.06;
      path.cubicTo(
        x + step,
        y - bump,
        x + w * 0.18 - step,
        y - bump,
        x + w * 0.24,
        y,
      );
    }
    path
      ..lineTo(w * 1.06, y)
      ..lineTo(w * 1.06, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  /// A tree in the same four silhouettes as the adventure map, so the opening
  /// and the map read as one world.
  void _tree(
    Canvas canvas,
    double x,
    double y,
    double size,
    double alpha,
    int kind,
  ) {
    final leaf = QTalesColors.forest;
    final deep = const Color(0xFF2A4A2C);
    final light = const Color(0xFF4C9A6A);
    final bark = kind == 3 ? const Color(0xFFE3DACB) : QTalesColors.bark;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + size * 0.25, y + size * 0.06),
        width: size * 1.5,
        height: size * 0.5,
      ),
      Paint()..color = const Color(0x221E3018).withValues(alpha: alpha),
    );
    switch (kind) {
      case 0: // round bushy
        canvas.drawRect(
          Rect.fromLTWH(
            x - size * 0.08,
            y - size * 0.5,
            size * 0.16,
            size * 0.52,
          ),
          Paint()..color = bark.withValues(alpha: alpha),
        );
        canvas.drawCircle(
          Offset(x, y - size * 0.68),
          size * 0.5,
          Paint()..color = leaf.withValues(alpha: alpha),
        );
        canvas.drawCircle(
          Offset(x - size * 0.28, y - size * 0.52),
          size * 0.32,
          Paint()..color = deep.withValues(alpha: alpha),
        );
        canvas.drawCircle(
          Offset(x + size * 0.26, y - size * 0.54),
          size * 0.30,
          Paint()..color = light.withValues(alpha: alpha),
        );
      case 1: // tall poplar
        canvas.drawRect(
          Rect.fromLTWH(
            x - size * 0.07,
            y - size * 0.7,
            size * 0.14,
            size * 0.74,
          ),
          Paint()..color = bark.withValues(alpha: alpha),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y - size * 0.95),
            width: size * 0.62,
            height: size * 1.4,
          ),
          Paint()..color = leaf.withValues(alpha: alpha),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x + size * 0.13, y - size * 0.88),
            width: size * 0.30,
            height: size * 1.05,
          ),
          Paint()..color = deep.withValues(alpha: alpha),
        );
      case 2: // pine
        for (var i = 0; i < 3; i++) {
          final top = y - size * (1.15 - i * 0.30);
          final half = size * (0.48 - i * 0.10);
          canvas.drawPath(
            Path()
              ..moveTo(x, top)
              ..lineTo(x + half, top + size * 0.48)
              ..lineTo(x - half, top + size * 0.48)
              ..close(),
            Paint()
              ..color = (i == 0 ? light : (i == 1 ? leaf : deep)).withValues(
                alpha: alpha,
              ),
          );
        }
      default: // slim birch
        canvas.drawRect(
          Rect.fromLTWH(
            x - size * 0.06,
            y - size * 0.85,
            size * 0.12,
            size * 0.88,
          ),
          Paint()..color = bark.withValues(alpha: alpha),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y - size * 0.95),
            width: size * 0.62,
            height: size * 0.72,
          ),
          Paint()..color = leaf.withValues(alpha: alpha),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x + size * 0.16, y - size * 0.80),
            width: size * 0.40,
            height: size * 0.48,
          ),
          Paint()..color = deep.withValues(alpha: alpha),
        );
    }
  }

  @override
  bool shouldRepaint(covariant _OpeningPainter old) =>
      old.sky != sky ||
      old.clouds != clouds ||
      old.mountains != mountains ||
      old.hills != hills ||
      old.ground != ground ||
      old.sparkle != sparkle ||
      old.camera != camera;
}

/// The original storybook that opens at the bottom of the scene.
///
/// Two covers swing open and a warm page-light rises from between them.
class _BookPainter extends CustomPainter {
  final double open;
  const _BookPainter(this.open);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final base = h * 0.82;
    final half = w * 0.26;
    final lift = h * 0.16;

    // The glow of the page.
    final glow = Rect.fromCircle(
      center: Offset(cx, base - lift * 0.6),
      radius: half * 1.5,
    );
    canvas.drawCircle(
      Offset(cx, base - lift * 0.6),
      half * 1.5,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF0BE).withValues(alpha: 0.55 * open),
            const Color(0xFFFFF0BE).withValues(alpha: 0),
          ],
        ).createShader(glow),
    );

    // The covers.
    final cover = Paint()..color = const Color(0xFF7B4B2E);
    final page = Paint()..color = const Color(0xFFFFF6E5);

    for (final side in [-1, 1]) {
      canvas.save();
      canvas.translate(cx, base);
      canvas.rotate(side * (1 - open) * 0.9);
      final left = Path()
        ..moveTo(0, 0)
        ..lineTo(side * half, -lift * 0.9)
        ..lineTo(side * half, -lift * 0.9 + h * 0.06)
        ..lineTo(0, h * 0.08)
        ..close();
      canvas.drawPath(left, cover);
      final sheet = Path()
        ..moveTo(side * 6, 0)
        ..lineTo(side * (half - 8), -lift * 0.82)
        ..lineTo(side * (half - 8), -lift * 0.82 + h * 0.05)
        ..lineTo(side * 6, h * 0.06)
        ..close();
      canvas.drawPath(sheet, page);
      canvas.restore();
    }

    // The spine.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, base - h * 0.03),
          width: 7,
          height: h * 0.12,
        ),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF5E3A22),
    );
  }

  @override
  bool shouldRepaint(covariant _BookPainter old) => old.open != open;
}
