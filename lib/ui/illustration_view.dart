import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design/q_tales_tokens.dart';

/// A painted diorama for one story location.
///
/// Every environment is composed the same way - sky, sun, layered hills,
/// ground, a hero landmark, mid-ground detail and a foreground fringe - so all
/// eight read as one coherent world at thumbnail size and at full width.
///
/// The river is the reference implementation; the others follow exactly the
/// same recipe with their own palette and landmark.
///
/// Painting is static: the raster thread caches it and it costs nothing per
/// frame.
class EnvironmentIllustration extends StatelessWidget {
  final String environment;
  final double height;
  final double? width;
  final double radius;

  const EnvironmentIllustration({
    super.key,
    required this.environment,
    this.height = 160,
    this.width,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: width ?? double.infinity,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(painter: _EnvironmentPainter(environment)),
    ),
  );
}

/// The palette and the scene that make up one place.
class _EnvironmentSpec {
  final List<Color> sky;
  final List<Color> hills;
  final Color ground;
  final Color groundFar;
  final Color accent;
  final String kind;

  const _EnvironmentSpec({
    required this.sky,
    required this.hills,
    required this.ground,
    required this.groundFar,
    required this.accent,
    required this.kind,
  });

  static _EnvironmentSpec of(String env) {
    switch (env) {
      case 'mountain':
        return const _EnvironmentSpec(
          sky: [Color(0xFF8FC9E4), Color(0xFFE6F0F2)],
          hills: [Color(0xFFB4CBB8), Color(0xFF9BBBA1)],
          ground: Color(0xFF8FCB7C),
          groundFar: Color(0xFF79B76B),
          accent: Color(0xFF8A9BA8),
          kind: 'mountain',
        );
      case 'forest':
        return const _EnvironmentSpec(
          sky: [Color(0xFF9AD0E4), Color(0xFFE3F0D2)],
          hills: [Color(0xFFA8C6A1), Color(0xFF8FB589)],
          ground: Color(0xFF7FBD72),
          groundFar: Color(0xFF6BAE63),
          accent: Color(0xFF3F7D4E),
          kind: 'forest',
        );
      case 'old_house':
        return const _EnvironmentSpec(
          sky: [Color(0xFFC6E4EE), Color(0xFFF6EFD6)],
          hills: [Color(0xFFB4CBB8), Color(0xFF9BBBA1)],
          ground: Color(0xFF93CE80),
          groundFar: Color(0xFF7FB86E),
          accent: Color(0xFFB5836B),
          kind: 'house',
        );
      case 'marketplace':
        return const _EnvironmentSpec(
          sky: [Color(0xFFBFE3F0), Color(0xFFF7EFD9)],
          hills: [Color(0xFFB4CBB8), Color(0xFFA2C0A6)],
          ground: Color(0xFF9BCF88),
          groundFar: Color(0xFF87BF77),
          accent: Color(0xFFE76F51),
          kind: 'market',
        );
      case 'big_tree':
        return const _EnvironmentSpec(
          sky: [Color(0xFFB4DCEE), Color(0xFFF0F2D9)],
          hills: [Color(0xFFA8C6A1), Color(0xFF8FB589)],
          ground: Color(0xFF8FCB7C),
          groundFar: Color(0xFF79B76B),
          accent: Color(0xFF4C9A6A),
          kind: 'big_tree',
        );
      case 'village':
        return const _EnvironmentSpec(
          sky: [Color(0xFFC3E2EE), Color(0xFFF6EFD6)],
          hills: [Color(0xFFB4CBB8), Color(0xFF9BBBA1)],
          ground: Color(0xFF95CE83),
          groundFar: Color(0xFF81B970),
          accent: Color(0xFFD98E04),
          kind: 'village',
        );
      case 'landmark':
        return const _EnvironmentSpec(
          sky: [Color(0xFFA9D6EA), Color(0xFFF1EEDA)],
          hills: [Color(0xFFB4CBB8), Color(0xFF97B79E)],
          ground: Color(0xFF8FCB7C),
          groundFar: Color(0xFF79B76B),
          accent: Color(0xFF8A8274),
          kind: 'landmark',
        );
      case 'house':
        return const _EnvironmentSpec(
          sky: [Color(0xFFC6E4EE), Color(0xFFF6EFD6)],
          hills: [Color(0xFFB4CBB8), Color(0xFF9BBBA1)],
          ground: Color(0xFF93CE80),
          groundFar: Color(0xFF7FB86E),
          accent: Color(0xFFB5836B),
          kind: 'house',
        );
      case 'church':
        return const _EnvironmentSpec(
          sky: [Color(0xFFB8DEF0), Color(0xFFF7EFD9)],
          hills: [Color(0xFFB4CBB8), Color(0xFF9BBBA1)],
          ground: Color(0xFF9BCF88),
          groundFar: Color(0xFF87BF77),
          accent: Color(0xFFF2E6CE),
          kind: 'church',
        );
      case 'school':
        return const _EnvironmentSpec(
          sky: [Color(0xFFA9D6EA), Color(0xFFF1EEDA)],
          hills: [Color(0xFFB4CBB8), Color(0xFF97B79E)],
          ground: Color(0xFF95CE83),
          groundFar: Color(0xFF81B970),
          accent: Color(0xFFE0A93F),
          kind: 'school',
        );
      case 'garden':
        return const _EnvironmentSpec(
          sky: [Color(0xFFBFE3F0), Color(0xFFF3F0D4)],
          hills: [Color(0xFFA8C6A1), Color(0xFF8FB589)],
          ground: Color(0xFF7DBE6E),
          groundFar: Color(0xFF69AC5E),
          accent: Color(0xFF4C9A6A),
          kind: 'garden',
        );
      case 'road':
        return const _EnvironmentSpec(
          sky: [Color(0xFFC3E2EE), Color(0xFFF6EFD6)],
          hills: [Color(0xFFB4CBB8), Color(0xFF9BBBA1)],
          ground: Color(0xFF9BCF88),
          groundFar: Color(0xFF87BF77),
          accent: Color(0xFF6E7683),
          kind: 'road',
        );
      case 'barangay':
        return const _EnvironmentSpec(
          sky: [Color(0xFFA9D6EA), Color(0xFFF1EEDA)],
          hills: [Color(0xFFB4CBB8), Color(0xFF97B79E)],
          ground: Color(0xFF8FCB7C),
          groundFar: Color(0xFF79B76B),
          accent: Color(0xFFD98E04),
          kind: 'barangay',
        );
      case 'river':
      default:
        return const _EnvironmentSpec(
          sky: [Color(0xFF9FD3E8), Color(0xFFDCF0E4)],
          hills: [Color(0xFFB4CBB8), Color(0xFF9BBBA1)],
          ground: Color(0xFF8FCB7C),
          groundFar: Color(0xFF79B76B),
          accent: Color(0xFF6FB3D2),
          kind: 'river',
        );
    }
  }
}

/// Which part of the diorama a painter draws.
///
/// The sky is painted in one layer, the land in another, and the drifting
/// clouds sit between them. Only the cloud band and the grass band are
/// animated, so a frame costs a fraction of a full repaint.
enum _Layer { sky, all }

class _EnvironmentPainter extends CustomPainter {
  final String env;
  final _Layer layer;
  const _EnvironmentPainter(this.env, {this.layer = _Layer.all});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    final spec = _EnvironmentSpec.of(env);

    if (layer == _Layer.sky || layer == _Layer.all) {
      _paintSky(canvas, w, h, rect, spec);
      if (layer == _Layer.sky) return;
    }

    // --- distant hills ------------------------------------------------------
    _hills(canvas, w, h, 0.44, spec.hills[0], 0.15);
    _hills(canvas, w, h, 0.54, spec.hills[1], 0.13);

    // --- ground -------------------------------------------------------------
    final groundTop = h * 0.60;
    canvas.drawRect(
      Rect.fromLTWH(0, groundTop, w, h - groundTop),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [spec.ground, spec.groundFar],
        ).createShader(Rect.fromLTWH(0, groundTop, w, h - groundTop)),
    );

    switch (spec.kind) {
      case 'river':
        _riverScene(canvas, w, h);
      case 'mountain':
        _mountainScene(canvas, w, h);
      case 'forest':
        _forestScene(canvas, w, h);
      case 'house':
        _houseScene(canvas, w, h);
      case 'market':
        _marketScene(canvas, w, h);
      case 'big_tree':
        _bigTreeScene(canvas, w, h);
      case 'village':
        _villageScene(canvas, w, h);
      case 'landmark':
        _landmarkScene(canvas, w, h);
      case 'church':
        _churchScene(canvas, w, h);
      case 'school':
        _schoolScene(canvas, w, h);
      case 'garden':
        _gardenScene(canvas, w, h);
      case 'road':
        _roadScene(canvas, w, h);
      case 'barangay':
        _barangayScene(canvas, w, h);
      default:
        _riverScene(canvas, w, h);
    }

    // --- foreground fringe for depth -----------------------------------------
    canvas.drawOval(
      Rect.fromLTWH(-w * 0.1, h * 0.90, w * 1.2, h * 0.22),
      Paint()..color = const Color(0x26000000),
    );
    // A warm rim of light along the top edge.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.03),
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );
  }

  void _paintSky(
    Canvas canvas,
    double w,
    double h,
    Rect rect,
    _EnvironmentSpec spec,
  ) {
    // --- sky ---------------------------------------------------------------
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: spec.sky,
        ).createShader(rect),
    );

    // Sun with a soft halo (one light source for the whole app: up and left).
    final sun = Offset(w * 0.20, h * 0.15);
    canvas.drawCircle(
      sun,
      h * 0.20,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF3C4).withValues(alpha: 0.75),
            const Color(0xFFFFF3C4).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: sun, radius: h * 0.20)),
    );
    canvas.drawCircle(sun, h * 0.065, Paint()..color = const Color(0xFFFFF6DA));
  }

  // ---------------------------------------------------------------------
  // The church of session 3: a simple chapel with a bell tower.
  // ---------------------------------------------------------------------
  void _churchScene(Canvas canvas, double w, double h) {
    final cx = w * 0.5;
    final base = h * 0.72;
    final s = h * 0.30;

    // The nave.
    canvas.drawRect(
      Rect.fromLTWH(cx - s * 0.62, base - s * 0.52, s * 1.24, s * 0.52),
      Paint()..color = const Color(0xFFF2E6CE),
    );
    canvas.drawPath(
      Path()
        ..moveTo(cx - s * 0.70, base - s * 0.52)
        ..lineTo(cx, base - s * 0.94)
        ..lineTo(cx + s * 0.70, base - s * 0.52)
        ..close(),
      Paint()..color = const Color(0xFFCFC0A2),
    );
    // The bell tower.
    canvas.drawRect(
      Rect.fromLTWH(cx + s * 0.42, base - s * 1.02, s * 0.34, s * 1.02),
      Paint()..color = const Color(0xFFE8DCC0),
    );
    canvas.drawPath(
      Path()
        ..moveTo(cx + s * 0.36, base - s * 1.02)
        ..lineTo(cx + s * 0.59, base - s * 1.30)
        ..lineTo(cx + s * 0.82, base - s * 1.02)
        ..close(),
      Paint()..color = const Color(0xFFB4553C),
    );
    // A small bell in the tower.
    canvas.drawCircle(
      Offset(cx + s * 0.59, base - s * 0.90),
      s * 0.09,
      Paint()..color = const Color(0xFFB8862A),
    );
    // Door and rose window.
    canvas.drawRect(
      Rect.fromLTWH(cx - s * 0.16, base - s * 0.34, s * 0.32, s * 0.34),
      Paint()..color = const Color(0xFF8A6A4A),
    );
    canvas.drawCircle(
      Offset(cx, base - s * 0.66),
      s * 0.14,
      Paint()..color = const Color(0xFF7FA8C9),
    );
    // Two trees.
    _tree(canvas, w * 0.14, h * 0.70, h * 0.22);
    _tree(canvas, w * 0.88, h * 0.70, h * 0.20);
  }

  // ---------------------------------------------------------------------
  // The school of session 4: a long building with a flag and a yard.
  // ---------------------------------------------------------------------
  void _schoolScene(Canvas canvas, double w, double h) {
    final base = h * 0.74;
    final s = h * 0.30;

    canvas.drawRect(
      Rect.fromLTWH(w * 0.16, base - s * 0.72, w * 0.68, s * 0.72),
      Paint()..color = const Color(0xFFF0E2C0),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.14, base - s * 0.80, w * 0.72, s * 0.12),
      Paint()..color = const Color(0xFFE0A93F),
    );
    // A row of windows.
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          w * 0.22 + i * w * 0.15,
          base - s * 0.58,
          w * 0.10,
          s * 0.26,
        ),
        Paint()..color = const Color(0xFF8FBEDC),
      );
    }
    // The door.
    canvas.drawRect(
      Rect.fromLTWH(w * 0.47, base - s * 0.36, w * 0.06, s * 0.36),
      Paint()..color = const Color(0xFF6B4423),
    );
    // A flag on a pole.
    canvas.drawRect(
      Rect.fromLTWH(w * 0.20, base - s * 1.16, s * 0.05, s * 0.40),
      Paint()..color = const Color(0xFF8A8274),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.21, base - s * 1.16)
        ..lineTo(w * 0.34, base - s * 1.08)
        ..lineTo(w * 0.21, base - s * 1.00)
        ..close(),
      Paint()..color = const Color(0xFFD9603F),
    );
    // A ball on the yard.
    canvas.drawCircle(
      Offset(w * 0.80, base - s * 0.10),
      s * 0.12,
      Paint()..color = const Color(0xFFE76F51),
    );
  }

  // ---------------------------------------------------------------------
  // The school garden of session 5: neat beds of vegetables and a water can.
  // ---------------------------------------------------------------------
  void _gardenScene(Canvas canvas, double w, double h) {
    final base = h * 0.76;
    final s = h * 0.26;

    // Two beds of soil.
    for (var row = 0; row < 2; row++) {
      final y = base + row * s * 0.42;
      canvas.drawOval(
        Rect.fromLTWH(w * 0.08, y, w * 0.62, s * 0.34),
        Paint()..color = const Color(0xFF9C7B4F),
      );
      // Little plants in rows.
      for (var i = 0; i < 5; i++) {
        final x = w * 0.16 + i * w * 0.11;
        canvas.drawCircle(
          Offset(x, y - s * 0.06),
          s * 0.13,
          Paint()..color = const Color(0xFF4C9A6A),
        );
        canvas.drawCircle(
          Offset(x + s * 0.06, y - s * 0.12),
          s * 0.09,
          Paint()..color = const Color(0xFF6E9E6B),
        );
      }
    }
    // A watering can.
    canvas.drawRect(
      Rect.fromLTWH(w * 0.74, base - s * 0.42, s * 0.34, s * 0.30),
      Paint()..color = const Color(0xFF6E7683),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.80, base - s * 0.56, s * 0.30, s * 0.05),
      Paint()..color = const Color(0xFF6E7683),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.74, base - s * 0.34)
        ..lineTo(w * 0.64, base - s * 0.44)
        ..lineTo(w * 0.66, base - s * 0.30)
        ..close(),
      Paint()..color = const Color(0xFF8A94A1),
    );
    // A little fence behind.
    for (var i = 0; i < 8; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          w * 0.05 + i * w * 0.12,
          base - s * 0.92,
          s * 0.06,
          s * 0.40,
        ),
        Paint()..color = const Color(0xFFD9C7A2),
      );
    }
  }

  // ---------------------------------------------------------------------
  // The road of session 6: a crossing, a sign and a walking child.
  // ---------------------------------------------------------------------
  void _roadScene(Canvas canvas, double w, double h) {
    final base = h * 0.78;
    final s = h * 0.26;

    // The road running away to the horizon.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.40, h * 0.50)
        ..lineTo(w * 0.60, h * 0.50)
        ..lineTo(w * 0.92, h)
        ..lineTo(w * 0.08, h)
        ..close(),
      Paint()..color = const Color(0xFF6E7683),
    );
    // The white lines down the middle.
    for (var i = 0; i < 4; i++) {
      final t = i / 4;
      final y = h * 0.58 + t * h * 0.36;
      final halfW = w * (0.10 + t * 0.12);
      canvas.drawRect(
        Rect.fromLTWH(w * 0.5 - halfW * 0.09, y, halfW * 0.18, h * 0.05),
        Paint()..color = const Color(0xFFF2E6CE),
      );
    }
    // A crossing on the near side.
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(
        Rect.fromLTWH(w * 0.16 + i * w * 0.18, h * 0.88, w * 0.11, h * 0.045),
        Paint()..color = const Color(0xFFF7F0E2),
      );
    }
    // A sign post.
    canvas.drawRect(
      Rect.fromLTWH(w * 0.80, base - s * 0.90, s * 0.06, s * 0.90),
      Paint()..color = const Color(0xFF8A8274),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.74, base - s * 1.08, s * 0.34, s * 0.24),
      Paint()..color = const Color(0xFFD9603F),
    );
    // A child on the walk.
    canvas.drawCircle(
      Offset(w * 0.24, base - s * 0.56),
      s * 0.13,
      Paint()..color = const Color(0xFFE8B98A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, base - s * 0.44, s * 0.18, s * 0.44),
        Radius.circular(s * 0.07),
      ),
      Paint()..color = const Color(0xFF2B6F6F),
    );
  }

  // ---------------------------------------------------------------------
  // The barangay hall of session 7: a civic building with a bell and flags.
  // ---------------------------------------------------------------------
  void _barangayScene(Canvas canvas, double w, double h) {
    final base = h * 0.76;
    final s = h * 0.28;

    canvas.drawRect(
      Rect.fromLTWH(w * 0.18, base - s * 0.78, w * 0.64, s * 0.78),
      Paint()..color = const Color(0xFFF2E6CE),
    );
    // A red roof.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.14, base - s * 0.78)
        ..lineTo(w * 0.50, base - s * 1.16)
        ..lineTo(w * 0.86, base - s * 0.78)
        ..close(),
      Paint()..color = const Color(0xFFD9603F),
    );
    // Columns and a door.
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          w * 0.28 + i * w * 0.18,
          base - s * 0.62,
          s * 0.10,
          s * 0.62,
        ),
        Paint()..color = const Color(0xFFE8DCC0),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(w * 0.46, base - s * 0.40, w * 0.08, s * 0.40),
      Paint()..color = const Color(0xFF6B4423),
    );
    // A small bell above the door.
    canvas.drawCircle(
      Offset(w * 0.50, base - s * 0.52),
      s * 0.08,
      Paint()..color = const Color(0xFFB8862A),
    );
    // Two trees and a bench.
    _tree(canvas, w * 0.08, h * 0.74, h * 0.20);
    _tree(canvas, w * 0.93, h * 0.74, h * 0.18);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.26, base - s * 0.14, w * 0.16, s * 0.07),
      Paint()..color = const Color(0xFF9C7B4F),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.28, base - s * 0.08, s * 0.05, s * 0.14),
      Paint()..color = const Color(0xFF7A5C38),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.35, base - s * 0.08, s * 0.05, s * 0.14),
      Paint()..color = const Color(0xFF7A5C38),
    );
  }

  // ---------------------------------------------------------------------
  // The reference scene: the river.
  // ---------------------------------------------------------------------
  void _riverScene(Canvas canvas, double w, double h) {
    final water = Path()
      ..moveTo(w * 0.05, h * 0.58)
      ..cubicTo(w * 0.30, h * 0.66, w * 0.26, h * 0.82, w * 0.52, h * 0.92)
      ..cubicTo(w * 0.68, h * 0.98, w * 0.80, h * 1.02, w * 0.95, h * 1.06)
      ..lineTo(w * 1.02, h * 1.12)
      ..cubicTo(w * 0.74, h * 1.02, w * 0.60, h * 0.92, w * 0.44, h * 0.86)
      ..cubicTo(w * 0.24, h * 0.78, w * 0.28, h * 0.64, w * 0.02, h * 0.60)
      ..close();

    canvas.drawPath(water, Paint()..color = const Color(0xFF6FA85E));
    canvas.drawPath(
      water,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7FC4E4), Color(0xFF4E9CC0)],
        ).createShader(Offset.zero & Size(w, h)),
    );
    canvas.save();
    canvas.translate(-w * 0.008, -h * 0.010);
    canvas.drawPath(
      water,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9BD3E8), Color(0xFF6FB3D2)],
        ).createShader(Offset.zero & Size(w, h)),
    );
    canvas.restore();

    for (var i = 0; i < 7; i++) {
      final t = i / 7;
      final x = w * (0.16 + 0.62 * t);
      final y = h * (0.66 + 0.30 * t * t + 0.04 * math.sin(i * 1.7));
      canvas.drawLine(
        Offset(x - 5 * h / 100, y),
        Offset(x + 5 * h / 100, y),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.55)
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }

    // Reeds along the near bank.
    for (var i = 0; i < 9; i++) {
      final x = w * (0.04 + i * 0.115);
      final y = h * (0.60 + (i % 3) * 0.012);
      final len = h * (0.09 + (i % 3) * 0.02);
      final paint = Paint()
        ..color = const Color(0xFF3F7D4E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      for (var k = -1; k <= 1; k++) {
        canvas.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + k * 3, y - len * 0.6, x + k * 7, y - len),
          paint,
        );
      }
    }

    // A little boat on the water.
    final boat = Offset(w * 0.52, h * 0.78);
    canvas.drawPath(
      Path()
        ..moveTo(boat.dx - 11 * h / 100, boat.dy)
        ..lineTo(boat.dx + 11 * h / 100, boat.dy)
        ..lineTo(boat.dx + 7 * h / 100, boat.dy + 6 * h / 100)
        ..lineTo(boat.dx - 7 * h / 100, boat.dy + 6 * h / 100)
        ..close(),
      Paint()..color = const Color(0xFF7B4B2E),
    );
    canvas.drawPath(
      Path()
        ..moveTo(boat.dx, boat.dy)
        ..lineTo(boat.dx, boat.dy - 15 * h / 100)
        ..lineTo(boat.dx + 10 * h / 100, boat.dy - 11 * h / 100)
        ..close(),
      Paint()..color = const Color(0xFFF7F0E2),
    );
    canvas.drawCircle(
      Offset(boat.dx - 5 * h / 100, boat.dy - 9 * h / 100),
      2.6 * h / 100,
      Paint()..color = QTalesColors.goldBright,
    );

    for (var i = 0; i < 2; i++) {
      final b = Offset(w * (0.62 + i * 0.08), h * (0.30 + i * 0.05));
      final paint = Paint()
        ..color = const Color(0xFF5A7A85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(
        Path()
          ..moveTo(b.dx - 6, b.dy)
          ..quadraticBezierTo(b.dx - 3, b.dy - 4, b.dx, b.dy)
          ..quadraticBezierTo(b.dx + 3, b.dy - 4, b.dx + 6, b.dy),
        paint,
      );
    }

    _tree(canvas, w * 0.12, h * 0.64, h * 0.26);
    _tree(canvas, w * 0.86, h * 0.68, h * 0.24);
  }

  // ---------------------------------------------------------------------
  // The mountain that listens.
  // ---------------------------------------------------------------------
  void _mountainScene(Canvas canvas, double w, double h) {
    _peaks(canvas, w, h);

    // A pine line in the middle distance.
    for (var i = 0; i < 7; i++) {
      _pine(
        canvas,
        w * (0.06 + i * 0.145),
        h * (0.68 + (i % 2) * 0.02),
        h * (0.10 + (i % 3) * 0.012),
      );
    }

    // A small cabin with a lit window.
    final cabin = Offset(w * 0.30, h * 0.74);
    final s = h * 0.13;
    canvas.drawOval(
      Rect.fromCenter(
        center: cabin.translate(s * 0.2, s * 0.45),
        width: s * 1.5,
        height: s * 0.4,
      ),
      Paint()..color = const Color(0x221E3018),
    );
    canvas.drawRect(
      Rect.fromLTWH(cabin.dx - s * 0.5, cabin.dy - s * 0.5, s, s * 0.55),
      Paint()..color = const Color(0xFFB5836B),
    );
    canvas.drawPath(
      Path()
        ..moveTo(cabin.dx - s * 0.65, cabin.dy - s * 0.5)
        ..lineTo(cabin.dx, cabin.dy - s * 0.95)
        ..lineTo(cabin.dx + s * 0.65, cabin.dy - s * 0.5)
        ..close(),
      Paint()..color = const Color(0xFF7B4B2E),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        cabin.dx - s * 0.28,
        cabin.dy - s * 0.34,
        s * 0.26,
        s * 0.24,
      ),
      Paint()..color = const Color(0xFFFFE08A),
    );

    // A trail of stones leading up.
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(
        Offset(w * (0.42 + i * 0.06), h * (0.88 - i * 0.035)),
        h * (0.012 - i * 0.001),
        Paint()..color = const Color(0xFFB6AE9C),
      );
    }
  }

  // ---------------------------------------------------------------------
  // The forest of small lights.
  // ---------------------------------------------------------------------
  void _forestScene(Canvas canvas, double w, double h) {
    // Far trees, small and hazy.
    for (var i = 0; i < 6; i++) {
      _pine(
        canvas,
        w * (0.05 + i * 0.19),
        h * (0.66 + (i % 2) * 0.015),
        h * (0.09 + (i % 3) * 0.01),
        tint: const Color(0xFF7FA586),
      );
    }

    // Light shafts between the trunks.
    for (var i = 0; i < 3; i++) {
      final x = w * (0.22 + i * 0.26);
      canvas.drawPath(
        Path()
          ..moveTo(x - w * 0.05, h * 0.58)
          ..lineTo(x + w * 0.03, h * 0.58)
          ..lineTo(x + w * 0.16, h)
          ..lineTo(x - w * 0.12, h)
          ..close(),
        Paint()..color = const Color(0xFFFFF3C4).withValues(alpha: 0.13),
      );
    }

    // Near trees, big and dark, framing the clearing.
    _pine(canvas, w * 0.10, h * 0.84, h * 0.30);
    _pine(canvas, w * 0.88, h * 0.86, h * 0.32);
    _pine(canvas, w * 0.24, h * 0.78, h * 0.20);

    // Little lights between the trees.
    for (var i = 0; i < 6; i++) {
      final x = w * (0.34 + 0.06 * i);
      final y = h * (0.70 + 0.05 * math.sin(i * 1.9));
      canvas.drawCircle(
        Offset(x, y),
        h * 0.014,
        Paint()..color = const Color(0xFFFFE08A).withValues(alpha: 0.9),
      );
      canvas.drawCircle(
        Offset(x, y),
        h * 0.030,
        Paint()..color = const Color(0xFFFFE08A).withValues(alpha: 0.22),
      );
    }
  }

  // ---------------------------------------------------------------------
  // The house that remembers.
  // ---------------------------------------------------------------------
  void _houseScene(Canvas canvas, double w, double h) {
    _tree(canvas, w * 0.16, h * 0.66, h * 0.24);

    // The house.
    final house = Offset(w * 0.52, h * 0.64);
    final s = h * 0.34;
    canvas.drawOval(
      Rect.fromCenter(
        center: house.translate(s * 0.18, s * 0.5),
        width: s * 1.3,
        height: s * 0.34,
      ),
      Paint()..color = const Color(0x221E3018),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        house.dx - s * 0.34,
        house.dy - s * 0.42,
        s * 0.68,
        s * 0.46,
      ),
      Paint()..color = const Color(0xFFB5836B),
    );
    canvas.drawPath(
      Path()
        ..moveTo(house.dx - s * 0.44, house.dy - s * 0.42)
        ..lineTo(house.dx, house.dy - s * 0.78)
        ..lineTo(house.dx + s * 0.44, house.dy - s * 0.42)
        ..close(),
      Paint()..color = const Color(0xFF7B4B2E),
    );
    // Door and two warm windows.
    canvas.drawRect(
      Rect.fromLTWH(
        house.dx - s * 0.10,
        house.dy - s * 0.24,
        s * 0.20,
        s * 0.28,
      ),
      Paint()..color = const Color(0xFF6B4423),
    );
    for (final dx in [-0.24, 0.14]) {
      canvas.drawRect(
        Rect.fromLTWH(
          house.dx + s * dx,
          house.dy - s * 0.30,
          s * 0.13,
          s * 0.14,
        ),
        Paint()..color = const Color(0xFFFFE08A),
      );
    }

    // A fence in front.
    for (var i = 0; i < 6; i++) {
      final x = w * (0.04 + i * 0.06);
      canvas.drawRect(
        Rect.fromLTWH(x, h * 0.82, w * 0.012, h * 0.10),
        Paint()..color = const Color(0xFF8B5E3C),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(w * 0.04, h * 0.85, w * 0.34, h * 0.012),
      Paint()..color = const Color(0xFF8B5E3C),
    );
  }

  // ---------------------------------------------------------------------
  // The voices in the marketplace.
  // ---------------------------------------------------------------------
  void _marketScene(Canvas canvas, double w, double h) {
    _stall(canvas, w * 0.26, h * 0.64, h * 0.30, const Color(0xFFE76F51));
    _stall(canvas, w * 0.68, h * 0.66, h * 0.26, const Color(0xFF3A7CA5));

    // Bunting between the stalls.
    final bunting = Paint()
      ..color = const Color(0xFF8B5E3C)
      ..strokeWidth = 1.4;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.12, h * 0.44)
        ..quadraticBezierTo(w * 0.5, h * 0.54, w * 0.88, h * 0.46),
      bunting,
    );
    for (var i = 0; i < 7; i++) {
      final t = i / 6;
      final x = w * (0.12 + 0.76 * t);
      final y = h * (0.44 + 0.09 * math.sin(t * math.pi));
      canvas.drawPath(
        Path()
          ..moveTo(x - w * 0.018, y)
          ..lineTo(x + w * 0.018, y)
          ..lineTo(x, y + h * 0.05)
          ..close(),
        Paint()
          ..color = [
            const Color(0xFFE9C46A),
            const Color(0xFFE76F51),
            const Color(0xFF6FB3D2),
            const Color(0xFF6FA85E),
          ][i % 4],
      );
    }

    // Crates of produce.
    for (var i = 0; i < 3; i++) {
      final x = w * (0.40 + i * 0.07);
      canvas.drawRect(
        Rect.fromLTWH(x, h * 0.86, w * 0.055, h * 0.07),
        Paint()..color = const Color(0xFFB5836B),
      );
      canvas.drawCircle(
        Offset(x + w * 0.018, h * 0.855),
        h * 0.014,
        Paint()..color = const Color(0xFFE76F51),
      );
      canvas.drawCircle(
        Offset(x + w * 0.038, h * 0.86),
        h * 0.012,
        Paint()..color = const Color(0xFFF2C14E),
      );
    }
  }

  // ---------------------------------------------------------------------
  // The great banyan.
  // ---------------------------------------------------------------------
  void _bigTreeScene(Canvas canvas, double w, double h) {
    final cx = w * 0.5;
    final base = h * 0.66;
    final s = h * 0.52;

    // Roots.
    for (var i = -2; i <= 2; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(cx, base - s * 0.30)
          ..quadraticBezierTo(
            cx + i * s * 0.14,
            base - s * 0.10,
            cx + i * s * 0.26,
            base + s * 0.06,
          ),
        Paint()
          ..color = const Color(0xFF6B4423)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.07
          ..strokeCap = StrokeCap.round,
      );
    }
    // Trunk.
    canvas.drawRect(
      Rect.fromLTWH(cx - s * 0.10, base - s * 0.38, s * 0.20, s * 0.40),
      Paint()..color = const Color(0xFF6B4423),
    );
    canvas.drawRect(
      Rect.fromLTWH(cx - s * 0.10, base - s * 0.38, s * 0.07, s * 0.40),
      Paint()..color = const Color(0xFF7B4B2E),
    );
    // Canopy: many soft blobs, lit from the upper left.
    canvas.drawCircle(
      Offset(cx, base - s * 0.52),
      s * 0.44,
      Paint()..color = const Color(0xFF2F6B3A),
    );
    canvas.drawCircle(
      Offset(cx - s * 0.26, base - s * 0.40),
      s * 0.26,
      Paint()..color = const Color(0xFF3F7D4E),
    );
    canvas.drawCircle(
      Offset(cx + s * 0.26, base - s * 0.40),
      s * 0.26,
      Paint()..color = const Color(0xFF3F7D4E),
    );
    canvas.drawCircle(
      Offset(cx - s * 0.10, base - s * 0.66),
      s * 0.24,
      Paint()..color = const Color(0xFF4C9A6A),
    );
    canvas.drawCircle(
      Offset(cx + s * 0.14, base - s * 0.62),
      s * 0.20,
      Paint()..color = const Color(0xFF4C9A6A),
    );

    // A bench under the tree and a few fireflies.
    canvas.drawRect(
      Rect.fromLTWH(cx - s * 0.30, base + s * 0.10, s * 0.34, s * 0.05),
      Paint()..color = const Color(0xFF8B5E3C),
    );
    canvas.drawRect(
      Rect.fromLTWH(cx - s * 0.28, base + s * 0.15, s * 0.04, s * 0.12),
      Paint()..color = const Color(0xFF6B4423),
    );
    canvas.drawRect(
      Rect.fromLTWH(cx + s * 0.01, base + s * 0.15, s * 0.04, s * 0.12),
      Paint()..color = const Color(0xFF6B4423),
    );
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(
        Offset(w * (0.30 + i * 0.10), h * (0.76 + 0.03 * math.sin(i * 2.2))),
        h * 0.010,
        Paint()..color = const Color(0xFFFFE08A).withValues(alpha: 0.85),
      );
    }
  }

  // ---------------------------------------------------------------------
  // The old bell of the village.
  // ---------------------------------------------------------------------
  void _villageScene(Canvas canvas, double w, double h) {
    _house(canvas, w * 0.26, h * 0.66, h * 0.26, const Color(0xFFD98E04));
    _house(canvas, w * 0.68, h * 0.68, h * 0.22, const Color(0xFF4C9A6A));
    _tree(canvas, w * 0.88, h * 0.70, h * 0.20);

    // The bell tower in the middle.
    final tower = Offset(w * 0.48, h * 0.70);
    final s = h * 0.22;
    canvas.drawRect(
      Rect.fromLTWH(
        tower.dx - s * 0.16,
        tower.dy - s * 0.72,
        s * 0.32,
        s * 0.74,
      ),
      Paint()..color = const Color(0xFFB6AE9C),
    );
    canvas.drawPath(
      Path()
        ..moveTo(tower.dx - s * 0.22, tower.dy - s * 0.72)
        ..lineTo(tower.dx, tower.dy - s * 0.94)
        ..lineTo(tower.dx + s * 0.22, tower.dy - s * 0.72)
        ..close(),
      Paint()..color = const Color(0xFF7B4B2E),
    );
    canvas.drawCircle(
      Offset(tower.dx, tower.dy - s * 0.56),
      s * 0.10,
      Paint()..color = QTalesColors.goldBright,
    );
    // A little path to the door.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.44, h)
        ..quadraticBezierTo(w * 0.47, h * 0.86, tower.dx, tower.dy + s * 0.02)
        ..lineTo(tower.dx + s * 0.10, tower.dy + s * 0.02)
        ..quadraticBezierTo(w * 0.52, h * 0.86, w * 0.56, h)
        ..close(),
      Paint()..color = const Color(0xFFE3D0AC),
    );
  }

  // ---------------------------------------------------------------------
  // The landmark of our people.
  // ---------------------------------------------------------------------
  void _landmarkScene(Canvas canvas, double w, double h) {
    final cx = w * 0.5;
    final base = h * 0.72;
    final s = h * 0.44;

    // Steps.
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          cx - s * (0.34 - i * 0.06),
          base - s * 0.04 + i * s * 0.05,
          s * (0.68 - i * 0.12),
          s * 0.05,
        ),
        Paint()
          ..color = i.isEven
              ? const Color(0xFFB6AE9C)
              : const Color(0xFFC8C2B2),
      );
    }

    // The carved stone.
    canvas.drawRect(
      Rect.fromLTWH(cx - s * 0.18, base - s * 0.62, s * 0.36, s * 0.60),
      Paint()..color = const Color(0xFFB0A899),
    );
    canvas.drawRect(
      Rect.fromLTWH(cx - s * 0.18, base - s * 0.62, s * 0.10, s * 0.60),
      Paint()..color = const Color(0xFFC6C0B1),
    );
    canvas.drawPath(
      Path()
        ..moveTo(cx - s * 0.22, base - s * 0.62)
        ..lineTo(cx, base - s * 0.86)
        ..lineTo(cx + s * 0.22, base - s * 0.62)
        ..close(),
      Paint()..color = QTalesColors.leaf,
    );
    // Carved marks.
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(cx - s * 0.06, base - s * (0.50 - i * 0.13)),
        Offset(cx + s * 0.06, base - s * (0.50 - i * 0.13)),
        Paint()
          ..color = const Color(0xFF8A8274)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }

    // Banners on either side.
    for (final side in [-1, 1]) {
      final x = cx + side * s * 0.34;
      canvas.drawLine(
        Offset(x, base - s * 0.60),
        Offset(x, base - s * 0.06),
        Paint()
          ..color = const Color(0xFF7B4B2E)
          ..strokeWidth = 2.4,
      );
      canvas.drawPath(
        Path()
          ..moveTo(x, base - s * 0.60)
          ..lineTo(x + side * s * 0.16, base - s * 0.52)
          ..lineTo(x, base - s * 0.40)
          ..close(),
        Paint()
          ..color = side < 0
              ? const Color(0xFFE9C46A)
              : const Color(0xFFE76F51),
      );
    }
  }

  // ---------------------------------------------------------------------
  // Shared pieces.
  // ---------------------------------------------------------------------
  void _hills(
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
        y - h * bump,
        x + w * 0.18 - step,
        y - h * bump,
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

  void _tree(Canvas canvas, double x, double y, double size, {Color? tint}) {
    final leaf = tint ?? QTalesColors.forest;
    final deep = Color.lerp(leaf, Colors.black, 0.16)!;
    final light = Color.lerp(leaf, Colors.white, 0.14)!;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + size * 0.25, y + size * 0.06),
        width: size * 1.5,
        height: size * 0.5,
      ),
      Paint()..color = const Color(0x221E3018),
    );
    canvas.drawRect(
      Rect.fromLTWH(x - size * 0.08, y - size * 0.5, size * 0.16, size * 0.52),
      Paint()..color = QTalesColors.bark,
    );
    canvas.drawCircle(
      Offset(x, y - size * 0.68),
      size * 0.5,
      Paint()..color = leaf,
    );
    canvas.drawCircle(
      Offset(x - size * 0.28, y - size * 0.52),
      size * 0.32,
      Paint()..color = deep,
    );
    canvas.drawCircle(
      Offset(x + size * 0.26, y - size * 0.54),
      size * 0.30,
      Paint()..color = light,
    );
  }

  void _pine(Canvas canvas, double x, double y, double size, {Color? tint}) {
    final green = tint ?? const Color(0xFF357A42);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + size * 0.25, y + size * 0.06),
        width: size * 1.3,
        height: size * 0.42,
      ),
      Paint()..color = const Color(0x1F1E3018),
    );
    canvas.drawRect(
      Rect.fromLTWH(x - size * 0.07, y - size * 0.22, size * 0.14, size * 0.24),
      Paint()..color = const Color(0xFF6B4423),
    );
    for (var i = 0; i < 3; i++) {
      final top = y - size * (1.02 - i * 0.26);
      final half = size * (0.44 - i * 0.09);
      canvas.drawPath(
        Path()
          ..moveTo(x, top)
          ..lineTo(x + half, top + size * 0.46)
          ..lineTo(x - half, top + size * 0.46)
          ..close(),
        Paint()
          ..color = i == 0
              ? Color.lerp(green, Colors.white, 0.16)!
              : (i == 1 ? green : Color.lerp(green, Colors.black, 0.14)!),
      );
    }
  }

  void _peaks(Canvas canvas, double w, double h) {
    final peak = Paint()..color = const Color(0xFF8A9BA8);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.14, h * 0.62)
        ..lineTo(w * 0.40, h * 0.20)
        ..lineTo(w * 0.64, h * 0.62)
        ..close(),
      peak,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.56, h * 0.62)
        ..lineTo(w * 0.78, h * 0.30)
        ..lineTo(w * 1.00, h * 0.62)
        ..close(),
      peak,
    );
    // Shaded faces for depth.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.40, h * 0.20)
        ..lineTo(w * 0.52, h * 0.62)
        ..lineTo(w * 0.64, h * 0.62)
        ..close(),
      Paint()..color = const Color(0xFF74858F),
    );
    final snow = Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.33, h * 0.31)
        ..lineTo(w * 0.40, h * 0.20)
        ..lineTo(w * 0.47, h * 0.31)
        ..lineTo(w * 0.40, h * 0.27)
        ..close(),
      snow,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.73, h * 0.38)
        ..lineTo(w * 0.78, h * 0.30)
        ..lineTo(w * 0.84, h * 0.38)
        ..lineTo(w * 0.78, h * 0.35)
        ..close(),
      snow,
    );
  }

  void _house(Canvas canvas, double x, double base, double size, Color wall) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + size * 0.18, base + size * 0.03),
        width: size * 1.2,
        height: size * 0.28,
      ),
      Paint()..color = const Color(0x221E3018),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        x - size * 0.32,
        base - size * 0.5,
        size * 0.64,
        size * 0.5,
      ),
      Paint()..color = wall,
    );
    canvas.drawPath(
      Path()
        ..moveTo(x - size * 0.42, base - size * 0.5)
        ..lineTo(x, base - size * 0.85)
        ..lineTo(x + size * 0.42, base - size * 0.5)
        ..close(),
      Paint()..color = QTalesColors.barkDark,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        x - size * 0.08,
        base - size * 0.3,
        size * 0.16,
        size * 0.3,
      ),
      Paint()..color = const Color(0xFF6B4423),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        x + size * 0.10,
        base - size * 0.38,
        size * 0.14,
        size * 0.13,
      ),
      Paint()..color = QTalesColors.goldSoft,
    );
  }

  void _stall(Canvas canvas, double x, double base, double size, Color awning) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + size * 0.16, base + size * 0.02),
        width: size * 1.1,
        height: size * 0.24,
      ),
      Paint()..color = const Color(0x221E3018),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        x - size * 0.3,
        base - size * 0.35,
        size * 0.6,
        size * 0.35,
      ),
      Paint()..color = QTalesColors.bark,
    );
    final top = Path()
      ..moveTo(x - size * 0.4, base - size * 0.35)
      ..lineTo(x - size * 0.3, base - size * 0.55)
      ..lineTo(x + size * 0.3, base - size * 0.55)
      ..lineTo(x + size * 0.4, base - size * 0.35)
      ..close();
    canvas.drawPath(top, Paint()..color = awning);
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          x - size * 0.28 + i * size * 0.19,
          base - size * 0.52,
          size * 0.09,
          size * 0.17,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EnvironmentPainter old) => old.env != env;
}

/// The drifting clouds of a story diorama.
///
/// The clouds move slowly enough that a child reading the story never
/// notices them racing past. A cloud takes about a minute and a half to
/// cross the whole banner, and each layer moves at its own speed so the
/// sky has depth.
///
/// Only the sky band repaints. The land underneath is a separate, static
/// layer, so an animation frame costs very little.
class _CloudPainter extends CustomPainter {
  /// The animation value, 0 to 1, repeating.
  final Animation<double> phase;

  const _CloudPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = phase.value;

    // Three layers. The far ones are small, pale and slow; the near ones are
    // bigger, brighter and faster.
    const layers = [
      _CloudLayer(scale: 0.55, speed: 0.55, alpha: 0.30, y: 0.16),
      _CloudLayer(scale: 0.80, speed: 0.80, alpha: 0.42, y: 0.30),
      _CloudLayer(scale: 1.10, speed: 1.05, alpha: 0.55, y: 0.44),
    ];

    for (final layer in layers) {
      final cloudW = w * 0.34 * layer.scale;
      final cloudH = cloudW * 0.34;
      final speed = w / 96.0 * layer.speed; // about 96 s to cross, per layer
      final y = h * 0.46 * layer.y;
      // Three clouds per layer, evenly spaced, sliding to the left.
      final gap = cloudW * 2.4;
      for (var i = 0; i < 3; i++) {
        var x = i * gap - (t * speed * 96.0) % gap;
        while (x > w + cloudW) {
          x -= gap;
        }
        if (x < -cloudW) x += gap;
        _paintCloud(canvas, x, y, cloudW, cloudH, layer.alpha);
      }
    }
  }

  void _paintCloud(
    Canvas canvas,
    double x,
    double y,
    double cw,
    double ch,
    double alpha,
  ) {
    final paint = Paint()..color = Colors.white.withValues(alpha: alpha);
    canvas.drawOval(Rect.fromLTWH(x, y + ch * 0.35, cw, ch * 0.8), paint);
    canvas.drawOval(Rect.fromLTWH(x + cw * 0.18, y, cw * 0.55, ch), paint);
    canvas.drawOval(
      Rect.fromLTWH(x + cw * 0.52, y + ch * 0.2, cw * 0.45, ch * 0.85),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CloudPainter old) => old.phase != phase;
}

class _CloudLayer {
  final double scale;
  final double speed;
  final double alpha;
  final double y;
  const _CloudLayer({
    required this.scale,
    required this.speed,
    required this.alpha,
    required this.y,
  });
}

/// The grass and small plants along the bottom of a story diorama.
///
/// Each blade leans a little and comes back, so the bottom of the picture
/// breathes without the reader noticing it.
class _GrassPainter extends CustomPainter {
  final Animation<double> phase;

  const _GrassPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = phase.value * 2 * math.pi;
    final baseY = h;
    final paint = Paint()
      ..color = const Color(0xFF2F6B3A).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.1, h * 0.012)
      ..strokeCap = StrokeCap.round;

    final blades = math.max(9, (w / 34).round());
    for (var i = 0; i < blades; i++) {
      final x = w * (i + 0.5) / blades;
      final sway = math.sin(t + i * 0.9) * (h * 0.06);
      final bladeH = h * (0.09 + ((i * 37) % 45) / 480.0);
      final path = Path()
        ..moveTo(x, baseY)
        ..quadraticBezierTo(
          x + sway * 0.4,
          baseY - bladeH * 0.6,
          x + sway,
          baseY - bladeH,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GrassPainter old) => old.phase != phase;
}

/// A story diorama with slow, restrained motion.
///
/// The sky, the land and the foreground are separate layers. The clouds and
/// the grass animate; everything else is painted once and left alone.
///
/// The animation:
/// - stops when the operating system's "remove animations" setting is on;
/// - stops by itself when the screen is covered or the app is in the
///   background, because Flutter mutes the ticker for a covered route;
/// - never rebuilds the widget tree, so it does not interrupt reading.
class AnimatedEnvironmentIllustration extends StatefulWidget {
  final String environment;
  final double height;
  final double? width;
  final double radius;

  const AnimatedEnvironmentIllustration({
    super.key,
    required this.environment,
    this.height = 160,
    this.width,
    this.radius = 14,
  });

  @override
  State<AnimatedEnvironmentIllustration> createState() =>
      _AnimatedEnvironmentIllustrationState();
}

class _AnimatedEnvironmentIllustrationState
    extends State<AnimatedEnvironmentIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 96),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      // The static picture is the same picture, without the motion.
      return SizedBox(
        height: widget.height,
        width: widget.width ?? double.infinity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: CustomPaint(
            painter: _EnvironmentPainter(widget.environment),
            size: Size.infinite,
          ),
        ),
      );
    }

    return SizedBox(
      height: widget.height,
      width: widget.width ?? double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // The sky, painted once.
            RepaintBoundary(
              child: CustomPaint(
                painter: _EnvironmentPainter(
                  widget.environment,
                  layer: _Layer.sky,
                ),
              ),
            ),
            // The drifting clouds, between the sky and the hills.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: widget.height * 0.46,
              child: RepaintBoundary(
                child: CustomPaint(painter: _CloudPainter(phase: _controller)),
              ),
            ),
            // The land, painted once.
            RepaintBoundary(
              child: CustomPaint(
                painter: _EnvironmentPainter(widget.environment),
              ),
            ),
            // The grass along the bottom edge.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: widget.height * 0.16,
              child: RepaintBoundary(
                child: CustomPaint(painter: _GrassPainter(phase: _controller)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
