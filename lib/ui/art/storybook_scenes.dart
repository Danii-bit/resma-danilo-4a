/// The painted illustration kit for the reference-style screens.
///
/// Every picture in the app is drawn with canvas primitives: no bitmaps, no
/// network fetch, nothing to bundle. The recipe is deliberately the same for
/// all of them - bright sky, warm sun, layered hills, one hero landmark and a
/// foreground fringe of flowers - so a thumbnail and a full-width hero read as
/// the same world.
///
/// The colours here are intentionally more saturated than the interface
/// tokens: illustrations in a children's storybook should be the brightest
/// thing on the page, and the cards that hold them stay pale.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/q_tales_tokens.dart';

/// A bright, flat 2D storybook scene.
///
/// `scene` chooses the composition:
/// * `countryside` - the Quezon landscape: river, hills, houses and palms.
/// * `homestead` - the home sweet home house and its yard.
/// * `school` - the school building and its flag.
/// * `island` - the Quezon coast.
/// * `family` - a mother and her children at home.
/// * `sweep` / `tidy` / `bin` / `clean` - the four cleanup events.
/// * `garden`, `reading`, `detective`, `library`, `games`.
class StorybookScene extends StatelessWidget {
  final String scene;
  final double height;
  final double? width;
  final double radius;

  const StorybookScene({
    super.key,
    required this.scene,
    this.height = 120,
    this.width,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: width ?? double.infinity,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(painter: _ScenePainter(scene)),
    ),
  );
}

/// One painted object: the little pictures that sit inside rows, chips and
/// answer choices.
class ObjectArt extends StatelessWidget {
  final String name;
  final double size;

  const ObjectArt({super.key, required this.name, this.size = 28});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _ObjectPainter(name)),
  );
}

/// A pastel rounded tile holding one [ObjectArt]. Used for settings rows,
/// headers and answer options so every icon has the same friendly frame.
class ArtTile extends StatelessWidget {
  final String art;
  final double size;
  final Color background;
  final Color? border;

  const ArtTile({
    super.key,
    required this.art,
    this.size = 42,
    this.background = const Color(0xFFEAF6FF),
    this.border,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(size * 0.3),
      border: Border.all(
        color: border ?? QTalesColors.inkStrong.withValues(alpha: 0.08),
        width: 1.2,
      ),
    ),
    padding: EdgeInsets.all(size * 0.16),
    child: ObjectArt(name: art, size: size * 0.68),
  );
}

// ===========================================================================
// Painting helpers
// ===========================================================================

class _B {
  final Canvas c;
  final Size size;
  _B(this.c, this.size);

  double get w => size.width;
  double get h => size.height;
  double get u => math.min(w, h);

  void sky(List<Color> colors) {
    c.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(Offset.zero & size),
    );
  }

  void sun(Offset o, double r) {
    c.drawCircle(
      o,
      r * 2.1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF0A8).withValues(alpha: 0.55),
            const Color(0xFFFFF0A8).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: o, radius: r * 2.1)),
    );
    c.drawCircle(o, r, Paint()..color = const Color(0xFFFFEFA3));
  }

  void cloud(Offset o, double scale) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.9);
    c.drawOval(
      Rect.fromCenter(
        center: o.translate(0, 0),
        width: scale * 2.4,
        height: scale,
      ),
      p,
    );
    c.drawCircle(o.translate(-scale * 0.55, -scale * 0.18), scale * 0.55, p);
    c.drawCircle(o.translate(scale * 0.35, -scale * 0.28), scale * 0.68, p);
  }

  /// A rolling band that fills to the bottom of the canvas.
  void hill(double baseline, double amplitude, Color color, {double phase = 0}) {
    final path = Path()..moveTo(0, h * baseline);
    for (var i = 0; i < 4; i++) {
      final x0 = w * i / 4;
      final x1 = w * (i + 1) / 4;
      path.quadraticBezierTo(
        (x0 + x1) / 2,
        h * baseline - amplitude * (0.55 + 0.45 * math.sin(i + phase)),
        x1,
        h * baseline,
      );
    }
    path
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    c.drawPath(path, Paint()..color = color);
  }

  void ground(double top, Color near, Color far) {
    c.drawRect(
      Rect.fromLTWH(0, h * top, w, h * (1 - top)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [far, near],
        ).createShader(Rect.fromLTWH(0, h * top, w, h * (1 - top))),
    );
  }

  void rect(Rect r, Color color, [double radius = 0]) {
    if (radius <= 0) {
      c.drawRect(r, Paint()..color = color);
    } else {
      c.drawRRect(
        RRect.fromRectAndRadius(r, Radius.circular(radius)),
        Paint()..color = color,
      );
    }
  }

  void circle(Offset o, double r, Color color) =>
      c.drawCircle(o, r, Paint()..color = color);

  void oval(Rect r, Color color) =>
      c.drawOval(r, Paint()..color = color);

  void shape(Path p, Color color) => c.drawPath(p, Paint()..color = color);

  void ink(Path p, Color color, double width) => c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = color,
  );

  void line(Offset a, Offset b, Color color, double width) => c.drawLine(
    a,
    b,
    Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round,
  );

  // --- motifs ------------------------------------------------------------

  void palm(Offset base, double height, {bool leaning = false}) {
    final bend = (leaning ? -1 : 1) * height * 0.10;
    final trunk = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx + bend * 0.4,
        base.dy - height * 0.55,
        base.dx + bend,
        base.dy - height,
      );
    ink(trunk, const Color(0xFF8A5A38), height * 0.085);
    ink(
      trunk,
      const Color(0xFFA8724A),
      height * 0.055,
    );
    final crown = Offset(base.dx + bend, base.dy - height);
    for (var i = 0; i < 7; i++) {
      final a = -math.pi * 0.95 + i * (math.pi * 0.92 / 6);
      final tip = crown.translate(
        math.cos(a) * height * 0.46,
        math.sin(a) * height * 0.34 - height * 0.04,
      );
      final mid = crown.translate(
        math.cos(a) * height * 0.24,
        math.sin(a) * height * 0.30 - height * 0.14,
      );
      c.drawPath(
        Path()
          ..moveTo(crown.dx, crown.dy)
          ..quadraticBezierTo(mid.dx, mid.dy, tip.dx, tip.dy)
          ..quadraticBezierTo(
            crown.dx + (tip.dx - crown.dx) * 0.55,
            crown.dy + (tip.dy - crown.dy) * 0.55,
            crown.dx,
            crown.dy,
          )
          ..close(),
        Paint()..color = i.isEven
            ? const Color(0xFF2E9E5B)
            : const Color(0xFF3FB86C),
      );
    }
    circle(crown.translate(-height * 0.04, height * 0.05), height * 0.045,
        const Color(0xFF7A4A21));
    circle(crown.translate(height * 0.05, height * 0.07), height * 0.04,
        const Color(0xFF8B5A2B));
  }

  void tree(Offset base, double height, {Color? leaf}) {
    final canopy = leaf ?? const Color(0xFF3E9E4F);
    rect(
      Rect.fromLTWH(
        base.dx - height * 0.05,
        base.dy - height * 0.45,
        height * 0.10,
        height * 0.45,
      ),
      const Color(0xFF8A5A38),
      height * 0.03,
    );
    circle(base.translate(0, -height * 0.62), height * 0.26, canopy);
    circle(base.translate(-height * 0.16, -height * 0.50), height * 0.18,
        canopy);
    circle(base.translate(height * 0.16, -height * 0.52), height * 0.19,
        canopy);
    circle(
      base.translate(-height * 0.06, -height * 0.72),
      height * 0.15,
      Color.lerp(canopy, Colors.white, 0.16)!,
    );
  }

  void bush(Offset base, double width, {Color? leaf, Color? bloom}) {
    final colour = leaf ?? const Color(0xFF4CAF50);
    oval(
      Rect.fromCenter(
        center: base.translate(0, -width * 0.20),
        width: width,
        height: width * 0.62,
      ),
      colour,
    );
    oval(
      Rect.fromCenter(
        center: base.translate(-width * 0.22, -width * 0.16),
        width: width * 0.56,
        height: width * 0.46,
      ),
      Color.lerp(colour, Colors.white, 0.10)!,
    );
    if (bloom != null) {
      for (var i = 0; i < 3; i++) {
        circle(
          base.translate(width * (-0.28 + i * 0.28), -width * 0.24),
          width * 0.055,
          bloom,
        );
      }
    }
  }

  void flower(Offset c, double r, Color petal) {
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * 2 / 5;
      circle(
        c.translate(math.cos(a) * r * 0.7, math.sin(a) * r * 0.7),
        r * 0.55,
        petal,
      );
    }
    circle(c, r * 0.42, const Color(0xFFFFC93C));
  }

  /// A Filipino home: cream walls, a deep red roof, blue windows.
  void house(
    Offset base,
    double s, {
    Color roof = const Color(0xFFD9534F),
    Color wall = const Color(0xFFFFF1D6),
    bool twoStorey = false,
  }) {
    final bodyH = twoStorey ? s * 1.10 : s * 0.72;
    final bodyW = s * 1.12;
    final left = base.dx - bodyW / 2;
    final top = base.dy - bodyH;
    oval(
      Rect.fromCenter(
        center: base.translate(0, -s * 0.04),
        width: bodyW * 1.25,
        height: s * 0.24,
      ),
      const Color(0x2A2F5D1E),
    );
    rect(Rect.fromLTWH(left, top, bodyW, bodyH), wall, s * 0.06);
    // Roof: overhanging gable.
    final roofPath = Path()
      ..moveTo(left - s * 0.17, top + s * 0.10)
      ..lineTo(base.dx, top - s * 0.52)
      ..lineTo(left + bodyW + s * 0.17, top + s * 0.10)
      ..quadraticBezierTo(
        left + bodyW,
        top + s * 0.17,
        left + bodyW - s * 0.02,
        top + s * 0.22,
      )
      ..lineTo(left + s * 0.02, top + s * 0.22)
      ..quadraticBezierTo(
        left - s * 0.06,
        top + s * 0.20,
        left - s * 0.17,
        top + s * 0.10,
      )
      ..close();
    shape(roofPath, roof);
    shape(
      Path()
        ..moveTo(left - s * 0.17, top + s * 0.10)
        ..lineTo(base.dx, top - s * 0.52)
        ..lineTo(base.dx, top - s * 0.40)
        ..lineTo(left - s * 0.05, top + s * 0.14)
        ..close(),
      Color.lerp(roof, Colors.white, 0.18)!,
    );
    // Eave shadow.
    rect(
      Rect.fromLTWH(left, top + s * 0.20, bodyW, s * 0.06),
      const Color(0x18000000),
    );

    // Door.
    rect(
      Rect.fromLTWH(
        base.dx - s * 0.17,
        base.dy - s * 0.40,
        s * 0.34,
        s * 0.40,
      ),
      const Color(0xFF8B5A2B),
    );
    rect(
      Rect.fromLTWH(
        base.dx - s * 0.17,
        base.dy - s * 0.40,
        s * 0.34,
        s * 0.05,
      ),
      const Color(0xFF6B4423),
    );
    circle(
      base.translate(s * 0.10, -s * 0.20),
      s * 0.032,
      const Color(0xFFFFD452),
    );

    // Windows with white mullions.
    final rows = twoStorey ? [top + s * 0.30, top + s * 0.74] : [top + s * 0.34];
    for (final y in rows) {
      for (final dx in [-0.36, 0.30]) {
        final r = Rect.fromLTWH(
          base.dx + s * dx,
          y,
          s * 0.26,
          s * 0.24,
        );
        rect(r, const Color(0xFFA8DCF4), s * 0.03);
        rect(
          Rect.fromLTWH(r.left, r.center.dy - s * 0.008, r.width, s * 0.016),
          Colors.white,
        );
        rect(
          Rect.fromLTWH(r.center.dx - s * 0.008, r.top, s * 0.016, r.height),
          Colors.white,
        );
        rect(
          Rect.fromLTWH(r.left - s * 0.03, r.bottom, r.width + s * 0.06, s * 0.05),
          const Color(0xFFB9743F),
          s * 0.02,
        );
        for (var i = 0; i < 2; i++) {
          circle(
            Offset(r.left + r.width * (0.5 + (i - 0.5) * 0.6), r.bottom + s * 0.06),
            s * 0.03,
            const Color(0xFFE85D75),
          );
        }
      }
    }
  }

  void fence(double left, double bottom, double width, double height) {
    final post = const Color(0xFFC98B4B);
    rect(
      Rect.fromLTWH(left, bottom - height * 0.78, width, height * 0.13),
      post,
      height * 0.05,
    );
    rect(
      Rect.fromLTWH(left, bottom - height * 0.40, width, height * 0.13),
      post,
      height * 0.05,
    );
    final count = math.max(3, (width / (height * 0.42)).round());
    for (var i = 0; i <= count; i++) {
      final x = left + width * i / count;
      rect(
        Rect.fromLTWH(x - width / count * 0.10, bottom - height, width / count * 0.20, height),
        const Color(0xFFE0A863),
        height * 0.08,
      );
    }
  }

  void river(double topY, double bottomY) {
    final p = Path()
      ..moveTo(-w * 0.05, h * topY)
      ..cubicTo(w * 0.30, h * (topY - 0.02), w * 0.60, h * (topY + 0.08), w * 1.05, h * (topY + 0.02))
      ..lineTo(w * 1.05, h * (bottomY + 0.20))
      ..cubicTo(w * 0.62, h * (bottomY + 0.32), w * 0.34, h * (bottomY + 0.10), -w * 0.05, h * (bottomY + 0.22))
      ..close();
    shape(p, const Color(0xFF58B8E8));
    shape(
      Path()
        ..moveTo(-w * 0.05, h * (topY + 0.02))
        ..cubicTo(w * 0.30, h * topY, w * 0.60, h * (topY + 0.10), w * 1.05, h * (topY + 0.04))
        ..lineTo(w * 1.05, h * (topY + 0.07))
        ..cubicTo(w * 0.60, h * (topY + 0.13), w * 0.30, h * (topY + 0.03), -w * 0.05, h * (topY + 0.05))
        ..close(),
      const Color(0xFF8FD8F5),
    );
    for (var i = 0; i < 5; i++) {
      final y = h * (topY + 0.05 + i * 0.045);
      line(
        Offset(w * (0.12 + i * 0.09), y),
        Offset(w * (0.26 + i * 0.10), y),
        Colors.white.withValues(alpha: 0.55),
        math.max(1.2, h * 0.006),
      );
    }
  }

  void boat(Offset c, double s) {
    shape(
      Path()
        ..moveTo(c.dx - s * 0.6, c.dy)
        ..lineTo(c.dx + s * 0.6, c.dy)
        ..lineTo(c.dx + s * 0.36, c.dy + s * 0.26)
        ..lineTo(c.dx - s * 0.36, c.dy + s * 0.26)
        ..close(),
      const Color(0xFF9C6B3F),
    );
    line(Offset(c.dx, c.dy), Offset(c.dx, c.dy - s * 0.8), const Color(0xFF7A4A21), math.max(1.4, s * 0.05));
    shape(
      Path()
        ..moveTo(c.dx + s * 0.02, c.dy - s * 0.78)
        ..lineTo(c.dx + s * 0.44, c.dy - s * 0.22)
        ..lineTo(c.dx + s * 0.02, c.dy - s * 0.22)
        ..close(),
      const Color(0xFFFFF6E2),
    );
  }

  /// A friendly child head-and-shoulders, used inside scenes.
  void kid(Offset base, double s, {Color skin = const Color(0xFFB57A4E), Color shirt = const Color(0xFF4C9BD6), Color hair = const Color(0xFF33241C), bool girl = true}) {
    oval(
      Rect.fromCenter(center: base.translate(0, -s * 0.02), width: s * 0.9, height: s * 0.28),
      const Color(0x22123456),
    );
    // Body.
    shape(
      Path()
        ..moveTo(base.dx - s * 0.34, base.dy)
        ..quadraticBezierTo(base.dx - s * 0.30, base.dy - s * 0.62, base.dx, base.dy - s * 0.66)
        ..quadraticBezierTo(base.dx + s * 0.30, base.dy - s * 0.62, base.dx + s * 0.34, base.dy)
        ..close(),
      shirt,
    );
    // Neck + head.
    rect(Rect.fromLTWH(base.dx - s * 0.06, base.dy - s * 0.78, s * 0.12, s * 0.14), skin, s * 0.04);
    circle(base.translate(0, -s * 0.96), s * 0.27, skin);
    // Hair.
    if (girl) {
      shape(
        Path()
          ..moveTo(base.dx - s * 0.30, base.dy - s * 0.94)
          ..quadraticBezierTo(base.dx - s * 0.34, base.dy - s * 1.34, base.dx, base.dy - s * 1.30)
          ..quadraticBezierTo(base.dx + s * 0.34, base.dy - s * 1.34, base.dx + s * 0.30, base.dy - s * 0.94)
          ..quadraticBezierTo(base.dx + s * 0.30, base.dy - s * 1.10, base.dx + s * 0.18, base.dy - s * 1.12)
          ..lineTo(base.dx - s * 0.18, base.dy - s * 1.12)
          ..quadraticBezierTo(base.dx - s * 0.30, base.dy - s * 1.10, base.dx - s * 0.30, base.dy - s * 0.94)
          ..close(),
        hair,
      );
      circle(base.translate(-s * 0.29, -s * 0.88), s * 0.08, hair);
      circle(base.translate(s * 0.29, -s * 0.88), s * 0.08, hair);
    } else {
      shape(
        Path()
          ..moveTo(base.dx - s * 0.28, base.dy - s * 1.00)
          ..quadraticBezierTo(base.dx - s * 0.28, base.dy - s * 1.30, base.dx, base.dy - s * 1.26)
          ..quadraticBezierTo(base.dx + s * 0.28, base.dy - s * 1.30, base.dx + s * 0.28, base.dy - s * 1.00)
          ..quadraticBezierTo(base.dx, base.dy - s * 1.16, base.dx - s * 0.28, base.dy - s * 1.00)
          ..close(),
        hair,
      );
    }
    // Face.
    circle(base.translate(-s * 0.09, -s * 0.98), s * 0.028, const Color(0xFF2B2118));
    circle(base.translate(s * 0.09, -s * 0.98), s * 0.028, const Color(0xFF2B2118));
    c.drawArc(
      Rect.fromCenter(center: base.translate(0, -s * 0.88), width: s * 0.14, height: s * 0.12),
      0.25,
      math.pi - 0.5,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.024
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF9A5B3B),
    );
    circle(base.translate(-s * 0.17, -s * 0.90), s * 0.045, const Color(0x33E86A8A));
    circle(base.translate(s * 0.17, -s * 0.90), s * 0.045, const Color(0x33E86A8A));
  }
}

class _ScenePainter extends CustomPainter {
  final String scene;
  const _ScenePainter(this.scene);

  @override
  void paint(Canvas canvas, Size size) {
    final b = _B(canvas, size);
    switch (scene) {
      case 'homestead':
        _homestead(b);
      case 'school':
        _school(b);
      case 'island':
        _island(b);
      case 'family':
        _family(b);
      case 'sweep':
        _sweep(b);
      case 'tidy':
        _tidy(b);
      case 'bin':
        _bin(b);
      case 'clean':
        _clean(b);
      case 'garden':
        _garden(b);
      case 'reading':
        _reading(b);
      case 'detective':
        _detective(b);
      case 'library':
        _library(b);
      case 'games':
        _games(b);
      case 'countryside':
      default:
        _countryside(b);
    }
    // A warm rim of light along the top edge, and a soft vignette at the
    // bottom, so every scene has the same photographic depth.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.03),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.92, size.width, size.height * 0.08),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0x00000000),
            const Color(0x22000000),
          ],
        ).createShader(
          Rect.fromLTWH(0, size.height * 0.92, size.width, size.height * 0.08),
        ),
    );
  }

  void _countryside(_B b) {
    b.sky(const [Color(0xFF87D3F2), Color(0xFFD8F1FB)]);
    b.sun(Offset(b.w * 0.16, b.h * 0.16), b.u * 0.07);
    b.cloud(Offset(b.w * 0.68, b.h * 0.14), b.u * 0.10);
    b.cloud(Offset(b.w * 0.86, b.h * 0.26), b.u * 0.07);
    b.hill(0.52, b.h * 0.16, const Color(0xFF7FBF6A), phase: 0.4);
    b.hill(0.62, b.h * 0.13, const Color(0xFF5FA653), phase: 2.1);
    b.ground(0.70, const Color(0xFF78C157), const Color(0xFF5FA653));
    b.river(0.70, 0.86);
    b.house(Offset(b.w * 0.26, b.h * 0.78), b.u * 0.42);
    b.house(
      Offset(b.w * 0.74, b.h * 0.76),
      b.u * 0.32,
      roof: const Color(0xFFC86A4A),
    );
    b.palm(Offset(b.w * 0.08, b.h * 0.84), b.u * 0.52);
    b.palm(Offset(b.w * 0.93, b.h * 0.88), b.u * 0.44, leaning: true);
    b.bush(Offset(b.w * 0.45, b.h * 0.92), b.u * 0.22, bloom: const Color(0xFFE85D75));
    b.bush(Offset(b.w * 0.62, b.h * 0.96), b.u * 0.18);
    for (var i = 0; i < 5; i++) {
      b.flower(
        Offset(b.w * (0.16 + i * 0.17), b.h * 0.94),
        b.u * 0.022,
        i.isEven ? const Color(0xFFFF9BB1) : const Color(0xFFFFD452),
      );
    }
  }

  void _homestead(_B b) {
    b.sky(const [Color(0xFF8FD6F4), Color(0xFFE4F6EE)]);
    b.sun(Offset(b.w * 0.82, b.h * 0.14), b.u * 0.06);
    b.cloud(Offset(b.w * 0.22, b.h * 0.13), b.u * 0.09);
    b.hill(0.56, b.h * 0.15, const Color(0xFF7DBF63), phase: 1.2);
    b.ground(0.68, const Color(0xFF83C95F), const Color(0xFF69B153));
    b.house(Offset(b.w * 0.50, b.h * 0.82), b.u * 0.74);
    b.fence(b.w * 0.06, b.h * 0.96, b.w * 0.30, b.h * 0.20);
    b.fence(b.w * 0.66, b.h * 0.96, b.w * 0.30, b.h * 0.20);
    b.palm(Offset(b.w * 0.13, b.h * 0.90), b.u * 0.56);
    b.palm(Offset(b.w * 0.88, b.h * 0.94), b.u * 0.48, leaning: true);
    b.bush(Offset(b.w * 0.30, b.h * 0.98), b.u * 0.20, bloom: const Color(0xFFFF9BB1));
    b.bush(Offset(b.w * 0.70, b.h * 0.99), b.u * 0.17);
    for (var i = 0; i < 4; i++) {
      b.flower(
        Offset(b.w * (0.14 + i * 0.24), b.h * 0.99),
        b.u * 0.022,
        i.isEven ? const Color(0xFFFFD452) : const Color(0xFFE85D75),
      );
    }
  }

  void _school(_B b) {
    b.sky(const [Color(0xFF8ED5F3), Color(0xFFE7F7F1)]);
    b.sun(Offset(b.w * 0.14, b.h * 0.15), b.u * 0.065);
    b.cloud(Offset(b.w * 0.74, b.h * 0.14), b.u * 0.09);
    b.hill(0.54, b.h * 0.14, const Color(0xFF7ABB66), phase: 0.8);
    b.ground(0.66, const Color(0xFF88CC63), const Color(0xFF6CB454));
    final s = b.u;
    final base = b.h * 0.80;
    // Building.
    final bodyW = b.w * 0.72;
    final left = (b.w - bodyW) / 2;
    b.rect(Rect.fromLTWH(left, base - s * 0.52, bodyW, s * 0.52), const Color(0xFFFFF2D4), s * 0.03);
    b.rect(Rect.fromLTWH(left - s * 0.04, base - s * 0.64, bodyW + s * 0.08, s * 0.14), const Color(0xFFF2B33D), s * 0.04);
    b.rect(Rect.fromLTWH(left - s * 0.06, base - s * 0.70, bodyW + s * 0.12, s * 0.08), const Color(0xFFD9534F), s * 0.03);
    for (var i = 0; i < 4; i++) {
      final r = Rect.fromLTWH(left + bodyW * (0.08 + i * 0.22), base - s * 0.44, bodyW * 0.14, s * 0.22);
      b.rect(r, const Color(0xFFA8DCF4), s * 0.02);
      b.rect(Rect.fromLTWH(r.left, r.center.dy - s * 0.008, r.width, s * 0.016), Colors.white);
    }
    b.rect(Rect.fromLTWH(b.w * 0.47, base - s * 0.30, s * 0.14, s * 0.30), const Color(0xFF8B5A2B), s * 0.02);
    // Flag.
    b.line(Offset(left + s * 0.10, base), Offset(left + s * 0.10, base - s * 1.00), const Color(0xFF9AA5B1), math.max(1.6, s * 0.035));
    b.shape(
      Path()
        ..moveTo(left + s * 0.11, base - s * 0.99)
        ..lineTo(left + s * 0.44, base - s * 0.90)
        ..lineTo(left + s * 0.11, base - s * 0.80)
        ..close(),
      const Color(0xFF2F6FBF),
    );
    b.tree(Offset(b.w * 0.08, b.h * 0.92), s * 0.60);
    b.tree(Offset(b.w * 0.94, b.h * 0.94), s * 0.52);
    b.bush(Offset(b.w * 0.22, b.h * 0.99), s * 0.18);
    b.circle(Offset(b.w * 0.70, b.h * 0.94), s * 0.07, const Color(0xFFE85D75));
    b.circle(Offset(b.w * 0.70, b.h * 0.94), s * 0.03, Colors.white);
  }

  void _island(_B b) {
    b.sky(const [Color(0xFF8BD5F2), Color(0xFFDDF4FD)]);
    b.sun(Offset(b.w * 0.80, b.h * 0.16), b.u * 0.08);
    b.cloud(Offset(b.w * 0.26, b.h * 0.15), b.u * 0.09);
    // Sea.
    b.rect(Rect.fromLTWH(0, b.h * 0.52, b.w, b.h * 0.48), const Color(0xFF4FB3E0));
    b.rect(Rect.fromLTWH(0, b.h * 0.52, b.w, b.h * 0.10), const Color(0xFF74C9EC));
    for (var i = 0; i < 4; i++) {
      b.line(
        Offset(b.w * (0.08 + i * 0.06), b.h * (0.66 + i * 0.07)),
        Offset(b.w * (0.30 + i * 0.07), b.h * (0.66 + i * 0.07)),
        Colors.white.withValues(alpha: 0.5),
        math.max(1.2, b.h * 0.008),
      );
    }
    // Island.
    b.oval(
      Rect.fromCenter(center: Offset(b.w * 0.44, b.h * 0.78), width: b.w * 0.62, height: b.h * 0.26),
      const Color(0xFFF6DFA8),
    );
    b.oval(
      Rect.fromCenter(center: Offset(b.w * 0.44, b.h * 0.75), width: b.w * 0.46, height: b.h * 0.14),
      const Color(0xFF8CCB5C),
    );
    b.palm(Offset(b.w * 0.36, b.h * 0.76), b.u * 0.52);
    b.palm(Offset(b.w * 0.50, b.h * 0.77), b.u * 0.42, leaning: true);
    b.boat(Offset(b.w * 0.74, b.h * 0.80), b.u * 0.16);
    // Distant island.
    b.oval(
      Rect.fromCenter(center: Offset(b.w * 0.84, b.h * 0.58), width: b.w * 0.26, height: b.h * 0.08),
      const Color(0xFF68B06A),
    );
  }

  void _family(_B b) {
    b.sky(const [Color(0xFFFFE9C8), Color(0xFFFFF7E8)]);
    // Room hint: a window and a framed picture.
    b.rect(Rect.fromLTWH(b.w * 0.06, b.h * 0.10, b.w * 0.26, b.h * 0.26), const Color(0xFFA8DCF4), b.u * 0.02);
    b.line(Offset(b.w * 0.19, b.h * 0.10), Offset(b.w * 0.19, b.h * 0.36), Colors.white, b.u * 0.015);
    b.line(Offset(b.w * 0.06, b.h * 0.23), Offset(b.w * 0.32, b.h * 0.23), Colors.white, b.u * 0.015);
    b.circle(Offset(b.w * 0.80, b.h * 0.18), b.u * 0.06, const Color(0xFFFFD452));
    b.rect(Rect.fromLTWH(0, b.h * 0.72, b.w, b.h * 0.28), const Color(0xFFF3D9B0));
    b.rect(Rect.fromLTWH(0, b.h * 0.72, b.w, b.h * 0.03), const Color(0xFFE0BE8E));
    // Mother: long hair, purple blouse, arms around the child.
    final mx = b.w * 0.44;
    final mb = b.h * 0.90;
    b.shape(
      Path()
        ..moveTo(mx - b.u * 0.26, mb)
        ..quadraticBezierTo(mx - b.u * 0.24, mb - b.u * 0.68, mx, mb - b.u * 0.72)
        ..quadraticBezierTo(mx + b.u * 0.24, mb - b.u * 0.68, mx + b.u * 0.26, mb)
        ..close(),
      const Color(0xFF8E6BB8),
    );
    b.circle(Offset(mx, mb - b.u * 0.86), b.u * 0.19, const Color(0xFFC98A5C));
    b.shape(
      Path()
        ..moveTo(mx - b.u * 0.21, mb - b.u * 0.86)
        ..quadraticBezierTo(mx - b.u * 0.23, mb - b.u * 1.20, mx, mb - b.u * 1.16)
        ..quadraticBezierTo(mx + b.u * 0.23, mb - b.u * 1.20, mx + b.u * 0.21, mb - b.u * 0.86)
        ..quadraticBezierTo(mx + b.u * 0.18, mb - b.u * 1.02, mx, mb - b.u * 1.02)
        ..quadraticBezierTo(mx - b.u * 0.18, mb - b.u * 1.02, mx - b.u * 0.21, mb - b.u * 0.86)
        ..close(),
      const Color(0xFF3B2A22),
    );
    // Child leaning in.
    final cx = b.w * 0.62;
    final cb = b.h * 0.88;
    b.shape(
      Path()
        ..moveTo(cx - b.u * 0.16, cb)
        ..quadraticBezierTo(cx - b.u * 0.15, cb - b.u * 0.44, cx, cb - b.u * 0.48)
        ..quadraticBezierTo(cx + b.u * 0.15, cb - b.u * 0.44, cx + b.u * 0.16, cb)
        ..close(),
      const Color(0xFF4FB08A),
    );
    b.circle(Offset(cx, cb - b.u * 0.60), b.u * 0.13, const Color(0xFFC98A5C));
    b.shape(
      Path()
        ..moveTo(cx - b.u * 0.14, cb - b.u * 0.62)
        ..quadraticBezierTo(cx - b.u * 0.15, cb - b.u * 0.82, cx, cb - b.u * 0.80)
        ..quadraticBezierTo(cx + b.u * 0.15, cb - b.u * 0.82, cx + b.u * 0.14, cb - b.u * 0.62)
        ..close(),
      const Color(0xFF33241C),
    );
    // Arms.
    b.ink(
      Path()
        ..moveTo(mx - b.u * 0.20, mb - b.u * 0.44)
        ..quadraticBezierTo(cx - b.u * 0.06, mb - b.u * 0.30, cx + b.u * 0.04, mb - b.u * 0.36),
      const Color(0xFFC98A5C),
      b.u * 0.055,
    );
    // Smiles.
    for (final f in [Offset(mx, mb - b.u * 0.82), Offset(cx, cb - b.u * 0.56)]) {
      b.c.drawArc(
        Rect.fromCenter(center: f, width: b.u * 0.07, height: b.u * 0.05),
        0.25,
        math.pi - 0.5,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = b.u * 0.012
          ..color = const Color(0xFF8A4B2E),
      );
    }
    b.flower(Offset(b.w * 0.86, b.h * 0.80), b.u * 0.035, const Color(0xFFFF9BB1));
    b.flower(Offset(b.w * 0.10, b.h * 0.86), b.u * 0.030, const Color(0xFFFFD452));
  }

  void _sweep(_B b) {
    b.sky(const [Color(0xFFFFF3D6), Color(0xFFFFFBF0)]);
    b.rect(Rect.fromLTWH(0, b.h * 0.74, b.w, b.h * 0.26), const Color(0xFFE8D2A8));
    b.rect(Rect.fromLTWH(0, b.h * 0.74, b.w, b.h * 0.03), const Color(0xFFD2B685));
    b.kid(Offset(b.w * 0.56, b.h * 0.80), b.u * 0.52, shirt: const Color(0xFFE86A8A));
    // Broom.
    b.line(
      Offset(b.w * 0.30, b.h * 0.40),
      Offset(b.w * 0.44, b.h * 0.82),
      const Color(0xFFB07A45),
      b.u * 0.035,
    );
    b.shape(
      Path()
        ..moveTo(b.w * 0.40, b.h * 0.80)
        ..lineTo(b.w * 0.52, b.h * 0.84)
        ..lineTo(b.w * 0.50, b.h * 0.97)
        ..lineTo(b.w * 0.34, b.h * 0.94)
        ..close(),
      const Color(0xFFF2C14E),
    );
    for (var i = 0; i < 4; i++) {
      b.line(
        Offset(b.w * (0.40 + i * 0.03), b.h * 0.84),
        Offset(b.w * (0.36 + i * 0.04), b.h * 0.95),
        const Color(0xFFC79A34),
        b.u * 0.012,
      );
    }
  }

  void _tidy(_B b) {
    b.sky(const [Color(0xFFEAF6FF), Color(0xFFFFFFFF)]);
    b.rect(Rect.fromLTWH(0, b.h * 0.78, b.w, b.h * 0.22), const Color(0xFFE0CBA8));
    // Shelf.
    b.rect(Rect.fromLTWH(b.w * 0.08, b.h * 0.30, b.w * 0.52, b.h * 0.08), const Color(0xFFB07A45), b.u * 0.02);
    b.rect(Rect.fromLTWH(b.w * 0.08, b.h * 0.56, b.w * 0.52, b.h * 0.08), const Color(0xFFB07A45), b.u * 0.02);
    final colours = [
      const Color(0xFFE85D75),
      const Color(0xFF4C9BD6),
      const Color(0xFFF2C14E),
      const Color(0xFF58B368),
      const Color(0xFF9B72C9),
    ];
    for (var i = 0; i < 5; i++) {
      b.rect(
        Rect.fromLTWH(b.w * (0.11 + i * 0.09), b.h * 0.30 - b.h * 0.14, b.w * 0.07, b.h * 0.14),
        colours[i],
        b.u * 0.012,
      );
    }
    for (var i = 0; i < 3; i++) {
      b.rect(
        Rect.fromLTWH(b.w * (0.12 + i * 0.09), b.h * 0.56 - b.h * 0.11, b.w * 0.07, b.h * 0.11),
        colours[(i + 2) % 5],
        b.u * 0.012,
      );
    }
    b.kid(Offset(b.w * 0.76, b.h * 0.84), b.u * 0.46, shirt: const Color(0xFF4C9BD6), girl: false);
    // A book being placed.
    b.rect(Rect.fromLTWH(b.w * 0.60, b.h * 0.46, b.w * 0.14, b.h * 0.07), const Color(0xFF9B72C9), b.u * 0.012);
  }

  void _bin(_B b) {
    b.sky(const [Color(0xFFEAF7E8), Color(0xFFFFFFFF)]);
    b.rect(Rect.fromLTWH(0, b.h * 0.76, b.w, b.h * 0.24), const Color(0xFFCBE3B0));
    // Bin.
    final w = b.w * 0.40;
    final left = b.w * 0.16;
    b.rect(Rect.fromLTWH(left, b.h * 0.42, w, b.h * 0.38), const Color(0xFF3E9E5B), b.u * 0.03);
    b.rect(Rect.fromLTWH(left - b.w * 0.03, b.h * 0.36, w + b.w * 0.06, b.h * 0.09), const Color(0xFF2F7D48), b.u * 0.03);
    for (var i = 0; i < 3; i++) {
      b.line(
        Offset(left + w * (0.25 + i * 0.25), b.h * 0.50),
        Offset(left + w * (0.25 + i * 0.25), b.h * 0.74),
        const Color(0x55327D49),
        b.u * 0.02,
      );
    }
    // Loose paper and a bottle going in.
    b.rect(Rect.fromLTWH(b.w * 0.62, b.h * 0.60, b.w * 0.14, b.h * 0.10), const Color(0xFFFFFFFF), b.u * 0.01);
    b.line(Offset(b.w * 0.65, b.h * 0.64), Offset(b.w * 0.73, b.h * 0.64), const Color(0xFFC7D6E2), b.u * 0.01);
    b.rect(Rect.fromLTWH(b.w * 0.70, b.h * 0.44, b.w * 0.06, b.h * 0.16), const Color(0xFF8FD8F5), b.u * 0.02);
    b.rect(Rect.fromLTWH(b.w * 0.71, b.h * 0.40, b.w * 0.04, b.h * 0.05), const Color(0xFF4C9BD6), b.u * 0.01);
    b.bush(Offset(b.w * 0.88, b.h * 0.98), b.u * 0.16);
  }

  void _clean(_B b) {
    b.sky(const [Color(0xFFFFF7E2), Color(0xFFFFFFFF)]);
    b.rect(Rect.fromLTWH(0, b.h * 0.80, b.w, b.h * 0.20), const Color(0xFFE9D6B4));
    // A tidy room: bed, rug, plant, window.
    b.rect(Rect.fromLTWH(b.w * 0.08, b.h * 0.16, b.w * 0.30, b.h * 0.26), const Color(0xFFA8DCF4), b.u * 0.02);
    b.line(Offset(b.w * 0.23, b.h * 0.16), Offset(b.w * 0.23, b.h * 0.42), Colors.white, b.u * 0.015);
    b.rect(Rect.fromLTWH(b.w * 0.56, b.h * 0.46, b.w * 0.34, b.h * 0.24), const Color(0xFFF2A5B8), b.u * 0.03);
    b.rect(Rect.fromLTWH(b.w * 0.54, b.h * 0.40, b.w * 0.10, b.h * 0.30), const Color(0xFFD989A0), b.u * 0.03);
    b.rect(Rect.fromLTWH(b.w * 0.60, b.h * 0.44, b.w * 0.16, b.h * 0.08), Colors.white, b.u * 0.03);
    b.oval(Rect.fromLTWH(b.w * 0.16, b.h * 0.78, b.w * 0.44, b.h * 0.12), const Color(0xFFF2C14E));
    b.flower(Offset(b.w * 0.90, b.h * 0.62), b.u * 0.04, const Color(0xFFE85D75));
    b.rect(Rect.fromLTWH(b.w * 0.84, b.h * 0.66, b.w * 0.12, b.h * 0.14), const Color(0xFFC98B4B), b.u * 0.02);
  }

  void _garden(_B b) {
    b.sky(const [Color(0xFF9BDCF5), Color(0xFFEEF9E2)]);
    b.sun(Offset(b.w * 0.82, b.h * 0.14), b.u * 0.06);
    b.hill(0.52, b.h * 0.12, const Color(0xFF7FC068), phase: 0.3);
    b.ground(0.62, const Color(0xFF8ACB62), const Color(0xFF6EB254));
    for (var row = 0; row < 2; row++) {
      final y = b.h * (0.72 + row * 0.13);
      b.oval(Rect.fromLTWH(b.w * 0.06, y, b.w * 0.64, b.h * 0.12), const Color(0xFF9C7B4F));
      for (var i = 0; i < 5; i++) {
        final x = b.w * (0.13 + i * 0.12);
        b.circle(Offset(x, y - b.h * 0.02), b.u * 0.038, const Color(0xFF3E9E4F));
        b.circle(Offset(x - b.u * 0.02, y - b.h * 0.05), b.u * 0.028, const Color(0xFF4FB866));
      }
    }
    b.rect(Rect.fromLTWH(b.w * 0.78, b.h * 0.66, b.w * 0.14, b.h * 0.14), const Color(0xFF6E8FA8), b.u * 0.02);
    b.line(Offset(b.w * 0.78, b.h * 0.74), Offset(b.w * 0.68, b.h * 0.66), const Color(0xFF6E8FA8), b.u * 0.035);
    b.flower(Offset(b.w * 0.74, b.h * 0.92), b.u * 0.03, const Color(0xFFFF9BB1));
  }

  void _reading(_B b) {
    b.sky(const [Color(0xFFDCF0FB), Color(0xFFFFFBF0)]);
    b.circle(Offset(b.w * 0.5, b.h * 0.60), b.u * 0.42, const Color(0x22F2C14E));
    // Open book.
    final cx = b.w * 0.5;
    final cy = b.h * 0.68;
    final s = b.u * 0.9;
    b.shape(
      Path()
        ..moveTo(cx, cy - s * 0.22)
        ..quadraticBezierTo(cx - s * 0.34, cy - s * 0.36, cx - s * 0.52, cy - s * 0.18)
        ..lineTo(cx - s * 0.52, cy + s * 0.24)
        ..quadraticBezierTo(cx - s * 0.30, cy + s * 0.10, cx, cy + s * 0.28)
        ..close(),
      const Color(0xFFFFF6E2),
    );
    b.shape(
      Path()
        ..moveTo(cx, cy - s * 0.22)
        ..quadraticBezierTo(cx + s * 0.34, cy - s * 0.36, cx + s * 0.52, cy - s * 0.18)
        ..lineTo(cx + s * 0.52, cy + s * 0.24)
        ..quadraticBezierTo(cx + s * 0.30, cy + s * 0.10, cx, cy + s * 0.28)
        ..close(),
      const Color(0xFFF0E2C6),
    );
    b.ink(
      Path()
        ..moveTo(cx, cy - s * 0.22)
        ..lineTo(cx, cy + s * 0.28),
      const Color(0xFFC9A87A),
      math.max(1.2, s * 0.02),
    );
    for (var i = 0; i < 4; i++) {
      final y = cy - s * 0.08 + i * s * 0.08;
      b.line(Offset(cx - s * 0.42, y), Offset(cx - s * 0.12, y + s * 0.03), const Color(0xFFC7BBA4), math.max(1, s * 0.018));
      b.line(Offset(cx + s * 0.12, y + s * 0.03), Offset(cx + s * 0.42, y), const Color(0xFFC7BBA4), math.max(1, s * 0.018));
    }
    for (var i = 0; i < 3; i++) {
      b.flower(
        Offset(b.w * (0.20 + i * 0.30), b.h * 0.22),
        b.u * 0.03,
        i.isEven ? const Color(0xFFFFD452) : const Color(0xFFFF9BB1),
      );
    }
  }

  void _detective(_B b) {
    b.sky(const [Color(0xFFDCEFFF), Color(0xFFFFFBF0)]);
    b.circle(Offset(b.w * 0.5, b.h * 0.62), b.u * 0.44, const Color(0x1A4C9BD6));
    b.kid(Offset(b.w * 0.44, b.h * 0.90), b.u * 0.62, shirt: const Color(0xFFF2C14E), girl: false, hair: const Color(0xFF3B2A22));
    // Deerstalker hat.
    b.shape(
      Path()
        ..moveTo(b.w * 0.30, b.h * 0.36)
        ..quadraticBezierTo(b.w * 0.44, b.h * 0.18, b.w * 0.58, b.h * 0.36)
        ..close(),
      const Color(0xFF8B5A2B),
    );
    b.rect(Rect.fromLTWH(b.w * 0.28, b.h * 0.34, b.w * 0.32, b.h * 0.04), const Color(0xFF6B4423), b.u * 0.02);
    // Magnifier.
    b.circle(Offset(b.w * 0.74, b.h * 0.64), b.u * 0.14, const Color(0x66A8DCF4));
    b.c.drawCircle(
      Offset(b.w * 0.74, b.h * 0.64),
      b.u * 0.14,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = b.u * 0.035
        ..color = const Color(0xFF4C718A),
    );
    b.line(Offset(b.w * 0.84, b.h * 0.76), Offset(b.w * 0.92, b.h * 0.88), const Color(0xFF8B5A2B), b.u * 0.045);
  }

  void _library(_B b) {
    b.sky(const [Color(0xFFFFF6E4), Color(0xFFFFFDF7)]);
    // Shelves with colourful spines.
    for (var row = 0; row < 3; row++) {
      final y = b.h * (0.16 + row * 0.27);
      b.rect(Rect.fromLTWH(b.w * 0.04, y + b.h * 0.19, b.w * 0.92, b.h * 0.035), const Color(0xFFC98B4B), b.u * 0.02);
      final colours = [
        const Color(0xFFE85D75),
        const Color(0xFF4C9BD6),
        const Color(0xFFF2C14E),
        const Color(0xFF58B368),
        const Color(0xFF9B72C9),
        const Color(0xFFE98A5B),
      ];
      for (var i = 0; i < 8; i++) {
        final dx = 0.06 + i * 0.11;
        final hh = 0.17 - (i % 3) * 0.025;
        b.rect(
          Rect.fromLTWH(b.w * dx, y + b.h * (0.19 - hh), b.w * 0.08, b.h * hh),
          colours[(i + row) % colours.length],
          b.u * 0.012,
        );
      }
    }
  }

  void _games(_B b) {
    b.sky(const [Color(0xFFE3F1FF), Color(0xFFFFFBF0)]);
    b.circle(Offset(b.w * 0.5, b.h * 0.55), b.u * 0.44, const Color(0x1A4C9BD6));
    // Controller.
    final cw = b.w * 0.56;
    final ch = b.h * 0.34;
    final r = Rect.fromCenter(center: Offset(b.w * 0.5, b.h * 0.56), width: cw, height: ch);
    b.rect(r, const Color(0xFF3E6EA8), b.u * 0.10);
    b.circle(Offset(r.left + cw * 0.12, r.center.dy), ch * 0.34, const Color(0xFF3E6EA8));
    b.circle(Offset(r.right - cw * 0.12, r.center.dy), ch * 0.34, const Color(0xFF3E6EA8));
    // D-pad.
    b.rect(Rect.fromCenter(center: Offset(r.left + cw * 0.28, r.center.dy), width: ch * 0.16, height: ch * 0.48), const Color(0xFF223E60), b.u * 0.015);
    b.rect(Rect.fromCenter(center: Offset(r.left + cw * 0.28, r.center.dy), width: ch * 0.48, height: ch * 0.16), const Color(0xFF223E60), b.u * 0.015);
    // Buttons.
    b.circle(Offset(r.right - cw * 0.30, r.center.dy - ch * 0.18), ch * 0.11, const Color(0xFFE85D75));
    b.circle(Offset(r.right - cw * 0.22, r.center.dy + ch * 0.12), ch * 0.11, const Color(0xFFF2C14E));
    b.circle(Offset(r.right - cw * 0.38, r.center.dy + ch * 0.12), ch * 0.11, const Color(0xFF58B368));
    b.circle(Offset(r.right - cw * 0.30, r.center.dy), ch * 0.11, const Color(0xFF4C9BD6));
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) =>
      oldDelegate.scene != scene;
}

// ===========================================================================
// Objects
// ===========================================================================

class _ObjectPainter extends CustomPainter {
  final String name;
  const _ObjectPainter(this.name);

  @override
  void paint(Canvas canvas, Size size) {
    final b = _B(canvas, size);
    final s = size.shortestSide;
    final c = Offset(size.width / 2, size.height / 2);
    final n = name.toLowerCase().trim();

    switch (n) {
      case 'house':
      case 'home':
        _houseObject(b, c, s);
      case 'school':
        _schoolObject(b, c, s);
      case 'island':
        _islandObject(b, c, s);
      case 'books':
      case 'book':
        _booksObject(b, c, s, n == 'book');
      case 'controller':
      case 'games':
        _controllerObject(b, c, s);
      case 'magnifier':
        _magnifierObject(b, c, s);
      case 'puzzle':
        _puzzleObject(b, c, s);
      case 'gear':
      case 'settings':
        _gearObject(b, c, s);
      case 'heart':
        _heartObject(b, c, s);
      case 'star':
        _starObject(b, c, s);
      case 'trophy':
        _trophyObject(b, c, s);
      case 'broom':
        _broomObject(b, c, s);
      case 'bin':
        _binObject(b, c, s);
      case 'frame':
        _frameObject(b, c, s);
      case 'ball':
        _ballObject(b, c, s);
      case 'plant':
        _plantObject(b, c, s);
      case 'wateringcan':
        _canObject(b, c, s);
      case 'bell':
        _bellObject(b, c, s);
      case 'flag':
        _flagObject(b, c, s);
      case 'pencil':
        _pencilObject(b, c, s);
      case 'plate':
        _plateObject(b, c, s);
      case 'shirt':
        _shirtObject(b, c, s);
      case 'bag':
        _bagObject(b, c, s);
      case 'clock':
        _clockObject(b, c, s);
      case 'sun':
        b.circle(c, s * 0.26, const Color(0xFFFFD452));
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          b.line(
            c.translate(math.cos(a) * s * 0.32, math.sin(a) * s * 0.32),
            c.translate(math.cos(a) * s * 0.44, math.sin(a) * s * 0.44),
            const Color(0xFFF2B33D),
            s * 0.06,
          );
        }
      case 'cloud':
        b.cloud(c.translate(0, s * 0.04), s * 0.17);
      case 'tree':
        b.tree(c.translate(0, s * 0.42), s * 0.92);
      case 'flower':
        b.flower(c, s * 0.20, const Color(0xFFFF9BB1));
      case 'window':
        b.rect(Rect.fromCenter(center: c, width: s * 0.62, height: s * 0.62), const Color(0xFFA8DCF4), s * 0.08);
        b.line(c.translate(0, -s * 0.31), c.translate(0, s * 0.31), Colors.white, s * 0.05);
        b.line(c.translate(-s * 0.31, 0), c.translate(s * 0.31, 0), Colors.white, s * 0.05);
      case 'apple':
      case 'fruit':
        b.circle(c.translate(0, s * 0.04), s * 0.28, const Color(0xFFE85D75));
        b.line(c.translate(0, -s * 0.20), c.translate(0, -s * 0.34), const Color(0xFF7A4A21), s * 0.045);
        b.oval(Rect.fromCenter(center: c.translate(s * 0.12, -s * 0.34), width: s * 0.20, height: s * 0.10), const Color(0xFF58B368));
      default:
        // A friendly default: a page of a storybook.
        b.rect(Rect.fromCenter(center: c, width: s * 0.56, height: s * 0.66), const Color(0xFFFFF6E2), s * 0.08);
        for (var i = 0; i < 3; i++) {
          b.line(
            c.translate(-s * 0.18, -s * 0.14 + i * s * 0.14),
            c.translate(s * 0.18, -s * 0.14 + i * s * 0.14),
            const Color(0xFFC9B79A),
            s * 0.035,
          );
        }
    }
  }

  void _houseObject(_B b, Offset c, double s) {
    b.shape(
      Path()
        ..moveTo(c.dx - s * 0.34, c.dy - s * 0.02)
        ..lineTo(c.dx, c.dy - s * 0.36)
        ..lineTo(c.dx + s * 0.34, c.dy - s * 0.02)
        ..close(),
      const Color(0xFFD9534F),
    );
    b.rect(Rect.fromLTWH(c.dx - s * 0.27, c.dy - s * 0.02, s * 0.54, s * 0.36), const Color(0xFFFFF1D6), s * 0.04);
    b.rect(Rect.fromLTWH(c.dx - s * 0.07, c.dy + s * 0.10, s * 0.14, s * 0.24), const Color(0xFF8B5A2B), s * 0.02);
    b.rect(Rect.fromLTWH(c.dx + s * 0.10, c.dy + s * 0.06, s * 0.12, s * 0.12), const Color(0xFFA8DCF4), s * 0.02);
  }

  void _schoolObject(_B b, Offset c, double s) {
    b.rect(Rect.fromCenter(center: c.translate(0, s * 0.06), width: s * 0.72, height: s * 0.42), const Color(0xFFFFF2D4), s * 0.05);
    b.rect(Rect.fromCenter(center: c.translate(0, -s * 0.16), width: s * 0.78, height: s * 0.12), const Color(0xFFF2B33D), s * 0.04);
    for (var i = 0; i < 3; i++) {
      b.rect(Rect.fromLTWH(c.dx - s * 0.28 + i * s * 0.22, c.dy - s * 0.02, s * 0.12, s * 0.12), const Color(0xFFA8DCF4), s * 0.02);
    }
    b.rect(Rect.fromLTWH(c.dx - s * 0.06, c.dy + s * 0.10, s * 0.12, s * 0.16), const Color(0xFF8B5A2B), s * 0.02);
  }

  void _islandObject(_B b, Offset c, double s) {
    b.oval(Rect.fromCenter(center: c.translate(0, s * 0.26), width: s * 0.86, height: s * 0.24), const Color(0xFFF6DFA8));
    b.palm(c.translate(s * 0.02, s * 0.22), s * 0.56);
    b.circle(c.translate(-s * 0.24, -s * 0.18), s * 0.10, const Color(0xFFFFD452));
  }

  void _booksObject(_B b, Offset c, double s, bool single) {
    final colours = single
        ? [const Color(0xFF4C9BD6)]
        : [
            const Color(0xFFE85D75),
            const Color(0xFF4C9BD6),
            const Color(0xFFF2C14E),
          ];
    for (var i = 0; i < colours.length; i++) {
      final w = s * (single ? 0.50 : 0.42);
      final h = s * (single ? 0.64 : 0.54);
      final left = c.dx - w / 2 + (i - (colours.length - 1) / 2) * s * 0.08;
      final top = c.dy - h / 2 + i * s * 0.04;
      b.rect(Rect.fromLTWH(left, top, w, h), colours[i], s * 0.06);
      b.rect(
        Rect.fromLTWH(left + w * 0.16, top + h * 0.18, w * 0.68, h * 0.08),
        Colors.white.withValues(alpha: 0.65),
        s * 0.02,
      );
      b.rect(
        Rect.fromLTWH(left + w * 0.16, top + h * 0.36, w * 0.46, h * 0.06),
        Colors.white.withValues(alpha: 0.45),
        s * 0.02,
      );
    }
  }

  void _controllerObject(_B b, Offset c, double s) {
    b.rect(Rect.fromCenter(center: c, width: s * 0.80, height: s * 0.48), const Color(0xFF3E6EA8), s * 0.16);
    b.circle(c.translate(-s * 0.34, 0), s * 0.18, const Color(0xFF3E6EA8));
    b.circle(c.translate(s * 0.34, 0), s * 0.18, const Color(0xFF3E6EA8));
    b.rect(Rect.fromCenter(center: c.translate(-s * 0.18, 0), width: s * 0.07, height: s * 0.24), const Color(0xFF223E60), s * 0.02);
    b.rect(Rect.fromCenter(center: c.translate(-s * 0.18, 0), width: s * 0.24, height: s * 0.07), const Color(0xFF223E60), s * 0.02);
    b.circle(c.translate(s * 0.12, -s * 0.08), s * 0.055, const Color(0xFFE85D75));
    b.circle(c.translate(s * 0.24, s * 0.06), s * 0.055, const Color(0xFFF2C14E));
  }

  void _magnifierObject(_B b, Offset c, double s) {
    b.circle(c.translate(-s * 0.06, -s * 0.06), s * 0.28, const Color(0x88A8DCF4));
    b.c.drawCircle(
      c.translate(-s * 0.06, -s * 0.06),
      s * 0.28,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.09
        ..color = const Color(0xFF4C718A),
    );
    b.line(c.translate(s * 0.14, s * 0.14), c.translate(s * 0.38, s * 0.38), const Color(0xFF8B5A2B), s * 0.10);
  }

  void _puzzleObject(_B b, Offset c, double s) {
    b.rect(Rect.fromCenter(center: c, width: s * 0.78, height: s * 0.78), const Color(0xFF9B72C9), s * 0.10);
    b.circle(c.translate(s * 0.39, -s * 0.10), s * 0.10, const Color(0xFF9B72C9));
    b.circle(c.translate(0, s * 0.39), s * 0.10, const Color(0xFFE3F1FF));
    b.rect(Rect.fromCenter(center: c.translate(0, 0), width: s * 0.30, height: s * 0.30), Colors.white.withValues(alpha: 0.55), s * 0.05);
  }

  void _gearObject(_B b, Offset c, double s) {
    b.circle(c, s * 0.34, const Color(0xFF4C9BD6));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      b.rect(
        Rect.fromCenter(
          center: c.translate(math.cos(a) * s * 0.36, math.sin(a) * s * 0.36),
          width: s * 0.14,
          height: s * 0.14,
        ),
        const Color(0xFF4C9BD6),
        s * 0.03,
      );
    }
    b.circle(c, s * 0.13, const Color(0xFFE3F1FF));
  }

  void _heartObject(_B b, Offset c, double s) {
    b.shape(
      Path()
        ..moveTo(c.dx, c.dy + s * 0.30)
        ..cubicTo(c.dx - s * 0.55, c.dy - s * 0.02, c.dx - s * 0.28, c.dy - s * 0.44, c.dx, c.dy - s * 0.16)
        ..cubicTo(c.dx + s * 0.28, c.dy - s * 0.44, c.dx + s * 0.55, c.dy - s * 0.02, c.dx, c.dy + s * 0.30)
        ..close(),
      const Color(0xFFE85D75),
    );
  }

  void _starObject(_B b, Offset c, double s) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final r = i.isEven ? s * 0.40 : s * 0.17;
      final pt = c.translate(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    p.close();
    b.shape(p, const Color(0xFFF2C14E));
  }

  void _trophyObject(_B b, Offset c, double s) {
    b.shape(
      Path()
        ..moveTo(c.dx - s * 0.24, c.dy - s * 0.34)
        ..lineTo(c.dx + s * 0.24, c.dy - s * 0.34)
        ..quadraticBezierTo(c.dx + s * 0.20, c.dy + s * 0.10, c.dx, c.dy + s * 0.14)
        ..quadraticBezierTo(c.dx - s * 0.20, c.dy + s * 0.10, c.dx - s * 0.24, c.dy - s * 0.34)
        ..close(),
      const Color(0xFFF2C14E),
    );
    b.rect(Rect.fromLTWH(c.dx - s * 0.05, c.dy + s * 0.12, s * 0.10, s * 0.14), const Color(0xFFC79A34));
    b.rect(Rect.fromLTWH(c.dx - s * 0.20, c.dy + s * 0.26, s * 0.40, s * 0.08), const Color(0xFFB07A45), s * 0.03);
    b.c.drawArc(
      Rect.fromCenter(center: c.translate(-s * 0.25, c.dy - s * 0.20), width: s * 0.24, height: s * 0.28),
      math.pi * 0.5,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.06
        ..color = const Color(0xFFC79A34),
    );
    b.c.drawArc(
      Rect.fromCenter(center: c.translate(s * 0.25, c.dy - s * 0.20), width: s * 0.24, height: s * 0.28),
      -math.pi * 0.5,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.06
        ..color = const Color(0xFFC79A34),
    );
  }

  void _broomObject(_B b, Offset c, double s) {
    b.line(c.translate(-s * 0.24, -s * 0.36), c.translate(s * 0.06, s * 0.12), const Color(0xFFB07A45), s * 0.09);
    b.shape(
      Path()
        ..moveTo(c.dx + s * 0.02, c.dy + s * 0.08)
        ..lineTo(c.dx + s * 0.22, c.dy + s * 0.18)
        ..lineTo(c.dx + s * 0.12, c.dy + s * 0.38)
        ..lineTo(c.dx - s * 0.14, c.dy + s * 0.28)
        ..close(),
      const Color(0xFFF2C14E),
    );
    for (var i = 0; i < 3; i++) {
      b.line(
        c.translate(-s * 0.06 + i * s * 0.06, s * 0.16),
        c.translate(-s * 0.10 + i * s * 0.08, s * 0.34),
        const Color(0xFFC79A34),
        s * 0.03,
      );
    }
  }

  void _binObject(_B b, Offset c, double s) {
    b.rect(Rect.fromCenter(center: c.translate(0, s * 0.06), width: s * 0.48, height: s * 0.56), const Color(0xFF3E9E5B), s * 0.06);
    b.rect(Rect.fromCenter(center: c.translate(0, -s * 0.24), width: s * 0.58, height: s * 0.12), const Color(0xFF2F7D48), s * 0.04);
    for (var i = 0; i < 3; i++) {
      b.line(c.translate(-s * 0.12 + i * s * 0.12, s * 0.0), c.translate(-s * 0.12 + i * s * 0.12, s * 0.28), const Color(0x55327D49), s * 0.04);
    }
  }

  void _frameObject(_B b, Offset c, double s) {
    b.rect(Rect.fromCenter(center: c, width: s * 0.78, height: s * 0.66), const Color(0xFFC98B4B), s * 0.06);
    b.rect(Rect.fromCenter(center: c, width: s * 0.58, height: s * 0.46), const Color(0xFFA8DCF4), s * 0.03);
    b.shape(
      Path()
        ..moveTo(c.dx - s * 0.29, c.dy + s * 0.20)
        ..lineTo(c.dx - s * 0.05, c.dy - s * 0.10)
        ..lineTo(c.dx + s * 0.12, c.dy + s * 0.10)
        ..lineTo(c.dx + s * 0.29, c.dy - s * 0.04)
        ..lineTo(c.dx + s * 0.29, c.dy + s * 0.20)
        ..close(),
      const Color(0xFF58B368),
    );
    b.circle(c.translate(s * 0.12, -s * 0.10), s * 0.06, const Color(0xFFFFD452));
  }

  void _ballObject(_B b, Offset c, double s) {
    b.circle(c, s * 0.36, const Color(0xFFE85D75));
    b.c.drawArc(
      Rect.fromCircle(center: c, radius: s * 0.36),
      -0.6,
      math.pi * 0.9,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.06
        ..color = Colors.white.withValues(alpha: 0.85),
    );
    b.circle(c, s * 0.10, Colors.white);
  }

  void _plantObject(_B b, Offset c, double s) {
    b.shape(
      Path()
        ..moveTo(c.dx - s * 0.06, c.dy - s * 0.02)
        ..quadraticBezierTo(c.dx - s * 0.34, c.dy - s * 0.16, c.dx - s * 0.22, c.dy - s * 0.38)
        ..quadraticBezierTo(c.dx - s * 0.06, c.dy - s * 0.28, c.dx - s * 0.02, c.dy - s * 0.06)
        ..close(),
      const Color(0xFF3E9E4F),
    );
    b.shape(
      Path()
        ..moveTo(c.dx + s * 0.04, c.dy - s * 0.06)
        ..quadraticBezierTo(c.dx + s * 0.34, c.dy - s * 0.20, c.dx + s * 0.24, c.dy - s * 0.42)
        ..quadraticBezierTo(c.dx + s * 0.06, c.dy - s * 0.30, c.dx + s * 0.02, c.dy - s * 0.08)
        ..close(),
      const Color(0xFF4FB866),
    );
    b.shape(
      Path()
        ..moveTo(c.dx - s * 0.30, c.dy + s * 0.02)
        ..lineTo(c.dx + s * 0.30, c.dy + s * 0.02)
        ..lineTo(c.dx + s * 0.20, c.dy + s * 0.36)
        ..lineTo(c.dx - s * 0.20, c.dy + s * 0.36)
        ..close(),
      const Color(0xFFD97A4A),
    );
    b.rect(Rect.fromLTWH(c.dx - s * 0.33, c.dy - s * 0.02, s * 0.66, s * 0.10), const Color(0xFFC4663A), s * 0.03);
  }

  void _canObject(_B b, Offset c, double s) {
    b.rect(Rect.fromLTWH(c.dx - s * 0.20, c.dy - s * 0.10, s * 0.40, s * 0.34), const Color(0xFF6E8FA8), s * 0.06);
    b.c.drawArc(
      Rect.fromCircle(center: c.translate(-s * 0.02, c.dy - s * 0.12), radius: s * 0.16),
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.06
        ..color = const Color(0xFF5A7A93),
    );
    b.line(c.translate(-s * 0.20, s * 0.02), c.translate(-s * 0.42, c.dy - s * 0.12), const Color(0xFF6E8FA8), s * 0.09);
    b.circle(c.translate(-s * 0.42, c.dy - s * 0.14), s * 0.06, const Color(0xFF5A7A93));
  }

  void _bellObject(_B b, Offset c, double s) {
    b.shape(
      Path()
        ..moveTo(c.dx - s * 0.30, c.dy + s * 0.18)
        ..quadraticBezierTo(c.dx - s * 0.16, c.dy - s * 0.02, c.dx - s * 0.18, c.dy - s * 0.28)
        ..quadraticBezierTo(c.dx, c.dy - s * 0.44, c.dx + s * 0.18, c.dy - s * 0.28)
        ..quadraticBezierTo(c.dx + s * 0.16, c.dy - s * 0.02, c.dx + s * 0.30, c.dy + s * 0.18)
        ..close(),
      const Color(0xFFF2C14E),
    );
    b.circle(c.translate(0, s * 0.24), s * 0.07, const Color(0xFFC79A34));
  }

  void _flagObject(_B b, Offset c, double s) {
    b.line(Offset(c.dx - s * 0.26, c.dy - s * 0.38), Offset(c.dx - s * 0.26, c.dy + s * 0.38), const Color(0xFF9AA5B1), s * 0.06);
    b.shape(
      Path()
        ..moveTo(c.dx - s * 0.24, c.dy - s * 0.36)
        ..lineTo(c.dx + s * 0.34, c.dy - s * 0.22)
        ..lineTo(c.dx - s * 0.24, c.dy - s * 0.06)
        ..close(),
      const Color(0xFF2F6FBF),
    );
  }

  void _pencilObject(_B b, Offset c, double s) {
    b.rect(
      Rect.fromCenter(center: c.translate(0, 0), width: s * 0.22, height: s * 0.72),
      const Color(0xFFF2C14E),
      s * 0.03,
    );
    b.shape(
      Path()
        ..moveTo(c.dx - s * 0.11, c.dy + s * 0.36)
        ..lineTo(c.dx + s * 0.11, c.dy + s * 0.36)
        ..lineTo(c.dx, c.dy + s * 0.52)
        ..close(),
      const Color(0xFFF0C9A0),
    );
    b.shape(
      Path()
        ..moveTo(c.dx - s * 0.04, c.dy + s * 0.44)
        ..lineTo(c.dx + s * 0.04, c.dy + s * 0.44)
        ..lineTo(c.dx, c.dy + s * 0.52)
        ..close(),
      const Color(0xFF3B2A22),
    );
    b.rect(Rect.fromLTWH(c.dx - s * 0.11, c.dy - s * 0.36, s * 0.22, s * 0.08), const Color(0xFFE85D75), s * 0.02);
  }

  void _plateObject(_B b, Offset c, double s) {
    b.circle(c, s * 0.38, const Color(0xFFF4F8FB));
    b.c.drawCircle(
      c,
      s * 0.38,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.04
        ..color = const Color(0xFFC7D6E2),
    );
    b.circle(c.translate(-s * 0.06, -s * 0.02), s * 0.14, const Color(0xFFE85D75));
    b.circle(c.translate(s * 0.10, s * 0.06), s * 0.09, const Color(0xFFF2C14E));
    b.shape(
      Path()
        ..moveTo(c.dx - s * 0.14, c.dy + s * 0.10)
        ..lineTo(c.dx + s * 0.02, c.dy + s * 0.06)
        ..lineTo(c.dx + s * 0.02, c.dy + s * 0.20)
        ..close(),
      const Color(0xFF58B368),
    );
  }

  void _shirtObject(_B b, Offset c, double s) {
    b.shape(
      Path()
        ..moveTo(c.dx - s * 0.22, c.dy - s * 0.28)
        ..lineTo(c.dx - s * 0.40, c.dy - s * 0.10)
        ..lineTo(c.dx - s * 0.26, c.dy + s * 0.08)
        ..lineTo(c.dx - s * 0.18, c.dy)
        ..lineTo(c.dx - s * 0.18, c.dy + s * 0.34)
        ..lineTo(c.dx + s * 0.18, c.dy + s * 0.34)
        ..lineTo(c.dx + s * 0.18, c.dy)
        ..lineTo(c.dx + s * 0.26, c.dy + s * 0.08)
        ..lineTo(c.dx + s * 0.40, c.dy - s * 0.10)
        ..lineTo(c.dx + s * 0.22, c.dy - s * 0.28)
        ..quadraticBezierTo(c.dx, c.dy - s * 0.16, c.dx - s * 0.22, c.dy - s * 0.28)
        ..close(),
      const Color(0xFF4C9BD6),
    );
  }

  void _bagObject(_B b, Offset c, double s) {
    b.c.drawArc(
      Rect.fromCenter(center: c.translate(0, -s * 0.06), width: s * 0.34, height: s * 0.34),
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.06
        ..color = const Color(0xFF8B5A2B),
    );
    b.rect(Rect.fromCenter(center: c.translate(0, s * 0.10), width: s * 0.60, height: s * 0.48), const Color(0xFFE98A5B), s * 0.08);
  }

  void _clockObject(_B b, Offset c, double s) {
    b.circle(c, s * 0.36, const Color(0xFFF4F8FB));
    b.c.drawCircle(
      c,
      s * 0.36,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.07
        ..color = const Color(0xFF4C9BD6),
    );
    b.line(c, c.translate(0, -s * 0.24), const Color(0xFF35536B), s * 0.05);
    b.line(c, c.translate(s * 0.18, s * 0.06), const Color(0xFF35536B), s * 0.05);
  }

  @override
  bool shouldRepaint(covariant _ObjectPainter oldDelegate) =>
      oldDelegate.name != name;
}
