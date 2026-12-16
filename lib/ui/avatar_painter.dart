import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import 'avatar_catalog.dart';

/// Original layered 2.5D storybook avatar renderer.
///
/// Everything is drawn from the stable [Avatar] ids: a soft ground shadow, back
/// hair, neck, layered garment, head, expressive face, front hair and an
/// accessory. One shared light direction (upper-left) keeps every combination
/// coherent. The painter is pure and has no assets, no network and no async
/// work, so it is crisp at any size and works offline.
///
/// [blink] (0 = open, 1 = closed) and [breath] (0..1) are driven by
/// [AvatarView] only when animation is explicitly enabled. [sway] is a small
/// -1..1 tilt used for the idle loop.
class AvatarPainter extends CustomPainter {
  final Avatar avatar;
  final double scale;
  final double blink;
  final double breath;
  final double sway;

  const AvatarPainter({
    required this.avatar,
    this.scale = 1.0,
    this.blink = 0.0,
    this.breath = 0.5,
    this.sway = 0.0,
  });

  static const _cream = Color(0xFFF6E7C8);
  static const _creamShade = Color(0xFFE3D0AC);
  static const _gold = Color(0xFFF2C14E);
  static const _goldDeep = Color(0xFFC48A23);
  static const _coral = Color(0xFFE98A74);
  static const _iris = Color(0xFF7A5B3A);
  static const _irisLight = Color(0xFFCDA066);
  static const _irisDark = Color(0xFF46311F);

  Color get _skin {
    final id = AvatarCatalog.safeSkin(avatar.skin);
    return AvatarCatalog.skinColors[id]!;
  }

  Color get _hair {
    final id = AvatarCatalog.safeHairColor(avatar.hairColor);
    return AvatarCatalog.hairColors[id]!;
  }

  Color get _outfit {
    final id = AvatarCatalog.safeOutfit(avatar.outfit);
    return AvatarCatalog.outfitColors[id]!;
  }

  String get _hairStyle => AvatarCatalog.safeHairStyle(avatar.hairStyle);
  String get _outfitId => AvatarCatalog.safeOutfit(avatar.outfit);
  String get _accessory => AvatarCatalog.safeAccessory(avatar.accessory);

  Color get _skinLight => Color.lerp(_skin, Colors.white, 0.20)!;
  Color get _skinShade => Color.lerp(_skin, const Color(0xFF6B4029), 0.22)!;
  Color get _skinDeep => Color.lerp(_skin, const Color(0xFF4A2B1C), 0.38)!;
  Color get _hairLight => Color.lerp(_hair, Colors.white, 0.28)!;
  Color get _hairShade => Color.lerp(_hair, Colors.black, 0.24)!;
  Color get _outfitLight => Color.lerp(_outfit, Colors.white, 0.30)!;
  Color get _outfitShade => Color.lerp(_outfit, Colors.black, 0.20)!;
  Color get _outfitDeep => Color.lerp(_outfit, Colors.black, 0.36)!;
  Color get _lash => Color.lerp(_hair, const Color(0xFF2A1710), 0.35)!;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width * scale;
    final h = size.height * scale;
    final side = math.min(w, h);
    if (side <= 0) return;
    final ox = (size.width - side) / 2;
    final oy = size.height - side;
    final unit = side / 100;

    // Ground shadow: fixed, never breathes or sways.
    canvas.save();
    canvas.translate(ox, oy);
    canvas.scale(unit);
    _drawGroundShadow(canvas);
    canvas.restore();

    canvas.save();
    canvas.translate(ox, oy);
    canvas.scale(unit);

    // A calm breathing lift (one cycle every 5.2 s) and a very small tilt.
    canvas.translate(0, (breath - 0.5) * 1.0);
    canvas.translate(50, 100);
    canvas.rotate(sway * 0.003);
    canvas.translate(-50, -100);

    _drawBackHair(canvas);
    _drawSleeves(canvas);
    _drawTorso(canvas);
    _drawHood(canvas);
    _drawNeck(canvas);
    _drawOutfitDetails(canvas);
    _drawHead(canvas);
    _drawFace(canvas);
    _drawHairlineShadow(canvas);
    _drawFrontHair(canvas);
    _drawAccessory(canvas);
    _drawRimLight(canvas);

    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // Painting helpers
  // ---------------------------------------------------------------------------

  Paint _fill(Color color) => Paint()..color = color;

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Shader _diag(Rect r, Color a, Color b, [Color? c]) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [a, b, ?c],
    stops: c == null ? const [0, 1] : const [0, 0.55, 1],
  ).createShader(r);

  Shader _vertical(Rect r, Color a, Color b) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [a, b],
  ).createShader(r);

  Shader _soft(Rect r, Color color) => RadialGradient(
    colors: [color, color.withValues(alpha: 0)],
    stops: const [0.1, 1],
  ).createShader(r);

  void _mirrored(Canvas canvas, void Function(Canvas) draw) {
    canvas.save();
    canvas.translate(100, 0);
    canvas.scale(-1, 1);
    draw(canvas);
    canvas.restore();
  }

  Path _star(Offset c, double outer, [double? inner]) {
    final path = Path();
    final innerR = inner ?? outer * 0.43;
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? outer : innerR;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final p = Offset(
        c.dx + math.cos(angle) * radius,
        c.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  // ---------------------------------------------------------------------------
  // Body
  // ---------------------------------------------------------------------------

  void _drawGroundShadow(Canvas c) {
    final r = Rect.fromCenter(
      center: const Offset(50, 97),
      width: 64,
      height: 10,
    );
    c.drawOval(r, Paint()..shader = _soft(r, const Color(0x3A33261E)));
  }

  Path _headPath() => Path()
    ..moveTo(50, 6.6)
    ..cubicTo(65.5, 6.6, 75.5, 16.6, 75.5, 31.6)
    ..cubicTo(75.5, 41.6, 71.5, 50.5, 63.5, 55.6)
    ..cubicTo(59.1, 58.4, 54.2, 59.9, 50, 59.9)
    ..cubicTo(45.8, 59.9, 40.9, 58.4, 36.5, 55.6)
    ..cubicTo(28.5, 50.5, 24.5, 41.6, 24.5, 31.6)
    ..cubicTo(24.5, 16.6, 34.5, 6.6, 50, 6.6)
    ..close();

  /// The torso silhouette: a narrow body between two shoulders.
  Path _torsoPath() => Path()
    ..moveTo(19.0, 100)
    ..cubicTo(21.0, 92.0, 24.2, 86.0, 29.2, 82.0)
    ..cubicTo(35.6, 78.6, 40.6, 72.8, 43.0, 65.2)
    ..lineTo(57.0, 65.2)
    ..cubicTo(59.4, 72.8, 64.4, 78.6, 70.8, 82.0)
    ..cubicTo(75.8, 86.0, 79.0, 92.0, 81.0, 100)
    ..close();

  /// One short sleeve, drawn on the left. The right one is mirrored.
  ///
  /// The inner edge runs *under* the torso so no background can leak between
  /// the arm and the body.
  Path _sleevePath() => Path()
    ..moveTo(33.0, 78.4)
    ..cubicTo(24.0, 76.6, 16.2, 78.2, 13.0, 83.2)
    ..cubicTo(10.6, 87.6, 10.0, 94.0, 10.6, 100)
    ..lineTo(21.5, 100)
    ..cubicTo(23.5, 92.0, 26.8, 86.5, 31.5, 82.2)
    ..cubicTo(32.6, 80.6, 33.4, 79.2, 33.0, 78.4)
    ..close();

  /// The seam where the sleeve meets the torso, drawn on the left.
  Path _sleeveSeam() => Path()
    ..moveTo(29.6, 81.4)
    ..cubicTo(24.6, 85.4, 21.4, 91.4, 19.5, 100);

  /// One shared fabric gradient so sleeves and torso read as one garment.
  Rect get _garmentRect => const Rect.fromLTRB(8.0, 62.0, 92.0, 100.0);

  void _drawSleeves(Canvas c) {
    final sleeve = _sleevePath();
    final blouse = _outfitId == 'c4';
    final base = blouse ? const Color(0xFFCFE0C6) : _outfit;
    final light = blouse ? const Color(0xFFE9F2E4) : _outfitLight;
    final shade = blouse ? const Color(0xFFA9BFA1) : _outfitShade;

    void paintSleeve(Canvas cc) {
      cc.drawPath(
        sleeve,
        Paint()..shader = _diag(_garmentRect, light, base, shade),
      );
      if (blouse) {
        cc.drawPath(
          sleeve,
          _stroke(const Color(0xFF9FB59A).withValues(alpha: 0.65), 0.9),
        );
      }
    }

    paintSleeve(c);
    _mirrored(c, paintSleeve);
  }

  void _drawNeck(Canvas c) {
    final rect = const Rect.fromLTWH(43.0, 51.0, 14, 17.5);
    c.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(7)),
      Paint()..shader = _vertical(rect, _skinShade, _skin),
    );
    // Soft shadow under the chin, cast on the neck.
    final shadow = Rect.fromCenter(
      center: const Offset(50, 60.4),
      width: 24,
      height: 10,
    );
    c.drawOval(
      shadow,
      Paint()..shader = _soft(shadow, const Color(0x40000000)),
    );
  }

  void _drawTorso(Canvas c) {
    final body = _torsoPath();
    final blouse = _outfitId == 'c4';
    final base = blouse ? const Color(0xFFCFE0C6) : _outfit;
    final light = blouse ? const Color(0xFFE9F2E4) : _outfitLight;
    final shade = blouse ? const Color(0xFFA9BFA1) : _outfitShade;
    c.drawPath(
      body,
      Paint()
        ..color = const Color(0x1A2B2418)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.6),
    );
    c.drawPath(body, Paint()..shader = _diag(_garmentRect, light, base, shade));
    c.drawPath(
      body,
      _stroke(
        Color.lerp(shade, Colors.black, 0.20)!.withValues(alpha: 0.40),
        0.7,
      ),
    );
    if (blouse) {
      c.drawPath(
        body,
        _stroke(const Color(0xFF9FB59A).withValues(alpha: 0.65), 0.9),
      );
    }
    // Arm seams keep the sleeve from melting into the torso.
    final seam = _stroke(
      (blouse ? const Color(0xFF8FA68C) : _outfitDeep).withValues(alpha: 0.30),
      1.0,
    );
    c.drawPath(_sleeveSeam(), seam);
    _mirrored(c, (cc) {
      cc.drawPath(_sleeveSeam(), seam);
    });

    c.save();
    c.clipPath(body);
    // Head shadow on the chest.
    final chestShadow = Rect.fromCenter(
      center: const Offset(50, 68.0),
      width: 34,
      height: 14,
    );
    c.drawOval(
      chestShadow,
      Paint()..shader = _soft(chestShadow, const Color(0x3A2B1A0F)),
    );
    // Soft fabric sheen on the lit side.
    final sheen = Path()
      ..moveTo(41, 68)
      ..quadraticBezierTo(37, 86, 35, 100)
      ..lineTo(43, 100)
      ..quadraticBezierTo(44, 86, 47, 68)
      ..close();
    c.drawPath(sheen, Paint()..color = Colors.white.withValues(alpha: 0.06));

    // Two soft folds: cloth that hangs, not a flat colour field.
    final fold = _stroke(
      (blouse ? const Color(0xFF8FA68C) : _outfitDeep).withValues(alpha: 0.16),
      1.4,
    );
    for (final f in const [
      [30.5, 82.0, 27.0, 100.0],
      [69.5, 82.0, 73.0, 100.0],
    ]) {
      c.drawPath(
        Path()
          ..moveTo(f[0], f[1])
          ..quadraticBezierTo(
            f[0] + (f[0] < 50 ? -1.5 : 1.5),
            92.0,
            f[2],
            f[3],
          ),
        fold,
      );
    }
    // And a highlight along the lit shoulder.
    c.drawPath(
      Path()
        ..moveTo(31.0, 80.0)
        ..quadraticBezierTo(26.0, 88.0, 24.5, 100.0),
      _stroke(Colors.white.withValues(alpha: 0.10), 1.8),
    );
    c.restore();
  }

  /// Garment details are painted after the neck so collars sit in front of it.
  void _drawOutfitDetails(Canvas c) {
    switch (_outfitId) {
      case 'c2':
        _drawHoodieDetails(c);
      case 'c3':
        _drawShirtDetails(c);
      case 'c4':
        _drawPinafore(c);
      case 'c5':
        _drawJacket(c);
      case 'c6':
        _drawPolo(c);
      default:
        _drawTee(c);
    }
  }

  void _drawTee(Canvas c) {
    // Ribbed crew neck that hugs the neck instead of floating like jewellery.
    final neck = Path()
      ..moveTo(41.8, 64.8)
      ..quadraticBezierTo(50, 69.2, 58.2, 64.8);
    c.drawPath(neck, _stroke(_cream, 3.4));
    c.drawPath(
      Path()
        ..moveTo(42.8, 63.4)
        ..quadraticBezierTo(50, 67.8, 57.2, 63.4),
      _stroke(Colors.black.withValues(alpha: 0.10), 0.7),
    );

    // Chest pocket with a stitched edge.
    final pocket = RRect.fromRectAndRadius(
      const Rect.fromLTWH(33.8, 81.2, 9.2, 8.4),
      const Radius.circular(1.8),
    );
    c.drawRRect(pocket, _fill(_outfitShade.withValues(alpha: 0.24)));
    c.drawRRect(
      pocket.deflate(0.6),
      _stroke(_outfitLight.withValues(alpha: 0.45), 0.6),
    );

    // A tiny river-star badge, original and subtle.
    final star = _star(const Offset(62.8, 84.2), 2.6);
    c.drawPath(star, _fill(_cream.withValues(alpha: 0.92)));
    c.drawPath(star, _stroke(_outfitDeep.withValues(alpha: 0.25), 0.5));
  }

  void _drawHoodieDetails(Canvas c) {
    // Kangaroo pocket.
    final pocket = Path()
      ..moveTo(33.5, 100)
      ..lineTo(35.4, 88.6)
      ..quadraticBezierTo(50, 84.6, 64.6, 88.6)
      ..lineTo(66.5, 100)
      ..close();
    c.drawPath(pocket, _fill(_outfitDeep.withValues(alpha: 0.28)));
    c.drawPath(pocket, _stroke(_outfitDeep.withValues(alpha: 0.30), 0.7));
    c.drawPath(
      Path()
        ..moveTo(35.4, 88.6)
        ..quadraticBezierTo(50, 84.6, 64.6, 88.6),
      _stroke(_cream.withValues(alpha: 0.42), 0.9),
    );
    // Ribbed hem hint at the crop.
    c.drawLine(
      const Offset(26, 97.5),
      const Offset(74, 97.5),
      _stroke(_outfitDeep.withValues(alpha: 0.18), 1.4),
    );
  }

  void _drawHood(Canvas c) {
    if (_outfitId != 'c2') return;
    final outer = Path()
      ..moveTo(33.5, 72.5)
      ..cubicTo(32.5, 61.5, 40.5, 56.2, 50, 56.2)
      ..cubicTo(59.5, 56.2, 67.5, 61.5, 66.5, 72.5)
      ..cubicTo(68.5, 79.5, 62.5, 85.0, 50, 86.0)
      ..cubicTo(37.5, 85.0, 31.5, 79.5, 33.5, 72.5)
      ..close();
    final inner = Path()
      ..moveTo(43.2, 73.0)
      ..cubicTo(43.6, 65.6, 46.4, 63.2, 50, 63.2)
      ..cubicTo(53.6, 63.2, 56.4, 65.6, 56.8, 73.0)
      ..cubicTo(55.0, 77.6, 52.6, 79.6, 50, 79.6)
      ..cubicTo(47.4, 79.6, 45.0, 77.6, 43.2, 73.0)
      ..close();
    final hood = Path.combine(PathOperation.difference, outer, inner);
    c.drawPath(
      hood,
      Paint()..shader = _diag(outer.getBounds(), _outfitShade, _outfitDeep),
    );
    c.drawPath(inner, _stroke(_outfitDeep.withValues(alpha: 0.55), 1.0));
    // Drawstrings.
    for (final side in [-1, 1]) {
      final x = 50 + side * 6.0;
      final cord = Path()
        ..moveTo(x, 78.5)
        ..quadraticBezierTo(x + side * 1.8, 85, x + side * 0.6, 90.0);
      c.drawPath(cord, _stroke(_cream, 1.3));
      c.drawCircle(Offset(x + side * 0.6, 90.7), 1.2, _fill(_creamShade));
    }
  }

  void _drawShirtDetails(Canvas c) {
    // Collar wings.
    final left = Path()
      ..moveTo(41.8, 64.8)
      ..lineTo(50, 69.6)
      ..lineTo(45.4, 73.8)
      ..lineTo(38.8, 66.8)
      ..close();
    c.drawPath(left, _fill(_cream));
    c.drawPath(left, _stroke(_outfitDeep.withValues(alpha: 0.25), 0.7));
    _mirrored(c, (cc) {
      final right = Path()
        ..moveTo(41.8, 64.8)
        ..lineTo(50, 69.6)
        ..lineTo(45.4, 73.8)
        ..lineTo(38.8, 66.8)
        ..close();
      cc.drawPath(right, _fill(_cream));
      cc.drawPath(right, _stroke(_outfitDeep.withValues(alpha: 0.25), 0.7));
    });
    // Placket and buttons.
    c.drawRect(
      const Rect.fromLTWH(48.5, 70.6, 3, 29.4),
      _fill(_creamShade.withValues(alpha: 0.55)),
    );
    for (final y in [75.0, 82.0, 90.0]) {
      c.drawCircle(Offset(50, y), 1.05, _fill(_gold));
      c.drawCircle(
        Offset(50, y),
        1.05,
        _stroke(_goldDeep.withValues(alpha: 0.55), 0.4),
      );
    }
    // Chest pocket.
    final pocket = RRect.fromRectAndRadius(
      const Rect.fromLTWH(33.4, 82.0, 8.8, 8.0),
      const Radius.circular(1.4),
    );
    c.drawRRect(pocket, _stroke(_outfitLight.withValues(alpha: 0.55), 0.6));
  }

  void _drawPinafore(Canvas c) {
    // Pinafore bodice.
    final bib = Path()
      ..moveTo(41.0, 70.0)
      ..quadraticBezierTo(43.4, 66.0, 50, 66.0)
      ..quadraticBezierTo(56.6, 66.0, 59.0, 70.0)
      ..lineTo(63.0, 100)
      ..lineTo(37.0, 100)
      ..close();
    c.drawPath(
      bib,
      Paint()
        ..shader = _diag(bib.getBounds(), _outfitLight, _outfit, _outfitDeep),
    );
    c.drawPath(bib, _stroke(_outfitDeep.withValues(alpha: 0.35), 0.8));
    // Straps over the shoulders.
    for (final side in [-1, 1]) {
      c.drawLine(
        Offset(50 + side * 8.8, 69.6),
        Offset(50 + side * 5.6, 66.0),
        _stroke(_outfit, 3.4),
      );
      c.drawCircle(Offset(50 + side * 8.8, 69.6), 1.9, _fill(_gold));
    }
    // Cream lace collar sits in front of the bib and the neck base.
    final collar = Path()
      ..moveTo(41.8, 64.8)
      ..quadraticBezierTo(50, 69.2, 58.2, 64.8);
    c.drawPath(collar, _stroke(_cream, 3.4));
    for (final x in [44.0, 50.0, 56.0]) {
      c.drawCircle(Offset(x, 67.3), 1.3, _fill(_cream));
      c.drawCircle(Offset(x, 67.3), 1.3, _stroke(_creamShade, 0.45));
    }
    // Tiny waist bow.
    final bowC = const Offset(50, 95.2);
    c.drawOval(
      Rect.fromCenter(center: bowC.translate(-3.2, 0), width: 6.4, height: 4.2),
      _fill(_outfitLight),
    );
    c.drawOval(
      Rect.fromCenter(center: bowC.translate(3.2, 0), width: 6.4, height: 4.2),
      _fill(_outfitLight),
    );
    c.drawCircle(bowC, 1.3, _fill(_gold));
  }

  void _drawJacket(Canvas c) {
    // Cream inner shirt.
    final inner = Path()
      ..moveTo(43.2, 64.8)
      ..lineTo(56.8, 64.8)
      ..lineTo(58.0, 100)
      ..lineTo(42.0, 100)
      ..close();
    c.drawPath(
      inner,
      Paint()..shader = _vertical(inner.getBounds(), Colors.white, _creamShade),
    );
    // Open jacket front edges.
    for (final side in [-1, 1]) {
      final edge = Path()
        ..moveTo(50 + side * 6.4, 65.0)
        ..quadraticBezierTo(50 + side * 8.5, 86, 50 + side * 8.0, 100)
        ..lineTo(50 + side * 13.0, 100)
        ..quadraticBezierTo(50 + side * 12.0, 84, 50 + side * 9.4, 64.4)
        ..close();
      c.drawPath(edge, _fill(_outfitShade.withValues(alpha: 0.55)));
      // Lapel.
      final lapel = Path()
        ..moveTo(50 + side * 4.0, 63.4)
        ..lineTo(50 + side * 10.5, 72.2)
        ..lineTo(50 + side * 7.2, 73.2)
        ..lineTo(50 + side * 2.8, 67.0)
        ..close();
      c.drawPath(lapel, _fill(_outfitDeep.withValues(alpha: 0.55)));
      c.drawPath(lapel, _stroke(_outfitLight.withValues(alpha: 0.25), 0.6));
      // Flap pocket.
      final pocket = RRect.fromRectAndRadius(
        Rect.fromLTWH(side < 0 ? 27.2 : 60.6, 85.5, 12.2, 4.2),
        const Radius.circular(1.0),
      );
      c.drawRRect(pocket, _fill(_outfitDeep.withValues(alpha: 0.5)));
      c.drawLine(
        Offset(side < 0 ? 27.8 : 61.2, 87.6),
        Offset(side < 0 ? 38.8 : 72.2, 87.6),
        _stroke(_gold.withValues(alpha: 0.8), 0.8),
      );
    }
    // Little trail badge.
    final star = _star(const Offset(64.2, 78.8), 2.7);
    c.drawPath(star, _fill(_gold));
    c.drawPath(star, _stroke(_goldDeep, 0.5));
    // Collar.
    c.drawPath(
      Path()
        ..moveTo(42.8, 63.4)
        ..lineTo(50, 68.0)
        ..lineTo(57.2, 63.4),
      _stroke(_outfitDeep, 1.5),
    );
  }

  void _drawPolo(Canvas c) {
    final left = Path()
      ..moveTo(41.8, 64.6)
      ..lineTo(50, 69.8)
      ..lineTo(42.8, 72.6)
      ..lineTo(38.4, 65.8)
      ..close();
    c.drawPath(left, _fill(_cream));
    c.drawPath(left, _stroke(_outfitDeep.withValues(alpha: 0.32), 0.7));
    _mirrored(c, (cc) {
      final right = Path()
        ..moveTo(41.8, 64.6)
        ..lineTo(50, 69.8)
        ..lineTo(42.8, 72.6)
        ..lineTo(38.4, 65.8)
        ..close();
      cc.drawPath(right, _fill(_cream));
      cc.drawPath(right, _stroke(_outfitDeep.withValues(alpha: 0.32), 0.7));
    });
    c.drawRect(
      const Rect.fromLTWH(48.8, 70.6, 2.4, 13.0),
      _fill(_creamShade.withValues(alpha: 0.7)),
    );
    for (final y in [73.8, 79.0]) {
      c.drawCircle(Offset(50, y), 1.0, _fill(_gold));
    }
    // Contrast chest stripe.
    c.drawRect(
      const Rect.fromLTWH(29, 88.2, 42, 2.6),
      _fill(_cream.withValues(alpha: 0.55)),
    );
  }

  // ---------------------------------------------------------------------------
  // Head and face
  // ---------------------------------------------------------------------------

  void _drawHead(Canvas c) {
    // Ears first so the head overlaps their inner edge.
    for (final side in [-1, 1]) {
      final ear = Rect.fromCenter(
        center: Offset(50 + side * 24.8, 39.0),
        width: 7.2,
        height: 10.5,
      );
      c.drawOval(ear, _fill(_skinShade));
      c.drawArc(
        ear.deflate(1.4),
        side < 0 ? 3.5 : -2.0,
        2.0,
        false,
        _stroke(_skinDeep.withValues(alpha: 0.45), 0.8),
      );
    }

    final head = _headPath();
    // A soft ambient halo lifts the character off whatever it stands on.
    c.drawPath(
      head,
      Paint()
        ..color = const Color(0x1F2B2418)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.2),
    );
    c.drawPath(
      head,
      Paint()..shader = _diag(head.getBounds(), _skinLight, _skin, _skinShade),
    );
    // The storybook edge: a hairline of shade around the silhouette.
    c.drawPath(
      head,
      _stroke(
        Color.lerp(_skinShade, Colors.black, 0.22)!.withValues(alpha: 0.42),
        0.7,
      ),
    );

    c.save();
    c.clipPath(head);
    // A gentle, soft shadow on the right/under side of the face.
    final sideShade = Rect.fromCircle(
      center: const Offset(66.0, 44.0),
      radius: 21.0,
    );
    c.drawOval(
      sideShade,
      Paint()..shader = _soft(sideShade, const Color(0x1C5A3522)),
    );
    // Forehead/cheek light from the upper left.
    final glow = Rect.fromCircle(center: const Offset(40, 29), radius: 22);
    c.drawCircle(
      const Offset(40, 29),
      22,
      Paint()..shader = _soft(glow, const Color(0x14FFFFFF)),
    );
    // Warm cheek blush.
    for (final x in [37.5, 62.5]) {
      final blush = Rect.fromCircle(center: Offset(x, 47.2), radius: 7.4);
      c.drawOval(
        blush,
        Paint()..shader = _soft(blush, _coral.withValues(alpha: 0.20)),
      );
    }
    // Soft jaw/chin shading.
    final jaw = Rect.fromCenter(
      center: const Offset(50, 57.5),
      width: 34,
      height: 12,
    );
    c.drawOval(jaw, Paint()..shader = _soft(jaw, const Color(0x1F5A3522)));
    // Two tiny freckles per cheek, intentionally subtle.
    for (final x in [34.6, 37.0, 63.0, 65.4]) {
      c.drawCircle(
        Offset(x, 48.0),
        0.42,
        _fill(_skinDeep.withValues(alpha: 0.30)),
      );
    }
    c.restore();
  }

  void _drawFace(Canvas c) {
    _drawBrows(c);
    _drawEye(c, const Offset(39.4, 39.0));
    _drawEye(c, const Offset(60.6, 39.0));
    _drawNose(c);
    _drawMouth(c);
  }

  void _drawBrows(Canvas c) {
    final paint = _stroke(
      Color.lerp(_hair, Colors.black, 0.30)!.withValues(alpha: 0.92),
      1.9,
    );
    final left = Path()
      ..moveTo(33.2, 29.6)
      ..quadraticBezierTo(38.2, 26.9, 44.6, 29.1);
    c.drawPath(left, paint);
    _mirrored(c, (cc) {
      final right = Path()
        ..moveTo(33.2, 29.6)
        ..quadraticBezierTo(38.2, 26.9, 44.6, 29.1);
      cc.drawPath(right, paint);
    });
  }

  void _drawEye(Canvas c, Offset center) {
    final open = (1 - blink).clamp(0.0, 1.0);
    if (open <= 0.16) {
      // Closed eyelid with a small outer lash.
      final lid = Path()
        ..moveTo(center.dx - 6.2, center.dy)
        ..quadraticBezierTo(
          center.dx,
          center.dy + 4.3,
          center.dx + 6.2,
          center.dy,
        );
      c.drawPath(lid, _stroke(_lash, 1.7));
      c.drawLine(
        Offset(center.dx + 5.6, center.dy + 0.8),
        Offset(center.dx + 7.1, center.dy + 0.1),
        _stroke(_lash, 1.0),
      );
      return;
    }

    final eyeW = 12.2;
    final eyeH = 13.6 * open;
    final eyeRect = Rect.fromCenter(center: center, width: eyeW, height: eyeH);
    final eyeRRect = RRect.fromRectAndRadius(
      eyeRect,
      Radius.circular(eyeW / 2),
    );

    c.save();
    c.clipRRect(eyeRRect);
    // Sclera.
    c.drawRRect(eyeRRect, _fill(const Color(0xFFFFFBF2)));
    final scleraShade = Rect.fromLTWH(
      eyeRect.left,
      eyeRect.top,
      eyeW,
      eyeH * 0.42,
    );
    c.drawRect(
      scleraShade,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0x246A4A33), const Color(0x006A4A33)],
        ).createShader(scleraShade),
    );

    // Iris, pupil and two catch-lights.
    final irisCenter = center.translate(0, 0.7);
    final irisRadius = 4.9 * (0.86 + 0.14 * open);
    final irisRect = Rect.fromCircle(center: irisCenter, radius: irisRadius);
    c.drawCircle(
      irisCenter,
      irisRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [_irisLight, _iris, _irisDark],
          stops: const [0, 0.62, 1],
        ).createShader(irisRect),
    );
    c.drawCircle(
      irisCenter,
      irisRadius,
      _stroke(_irisDark.withValues(alpha: 0.45), 0.7),
    );
    c.drawCircle(
      irisCenter.translate(0, 0.2),
      2.35,
      _fill(const Color(0xFF1F1A16)),
    );
    c.drawCircle(
      irisCenter.translate(-1.75, -1.35),
      1.75,
      _fill(Colors.white.withValues(alpha: 0.95)),
    );
    c.drawCircle(
      irisCenter.translate(1.65, 1.8),
      0.82,
      _fill(Colors.white.withValues(alpha: 0.72)),
    );

    // Inner lower-lid warmth.
    c.drawArc(
      Rect.fromCenter(
        center: center.translate(0, 0.6),
        width: eyeW - 1.4,
        height: eyeH - 1.8,
      ),
      0.35,
      2.45,
      false,
      _stroke(_skinDeep.withValues(alpha: 0.28), 0.6),
    );
    c.restore();

    // Upper lash line, always on top.
    final lash = Path()
      ..moveTo(center.dx - 6.2, center.dy - eyeH * 0.30)
      ..quadraticBezierTo(
        center.dx - 1.8,
        center.dy - eyeH * 0.58 - 0.6,
        center.dx + 5.0,
        center.dy - eyeH * 0.34,
      )
      ..quadraticBezierTo(
        center.dx + 6.4,
        center.dy - eyeH * 0.30,
        center.dx + 6.7,
        center.dy - eyeH * 0.22,
      );
    c.drawPath(lash, _stroke(_lash, 1.55));
    // Outer lash flick.
    c.drawLine(
      Offset(center.dx + 5.9, center.dy - eyeH * 0.30),
      Offset(center.dx + 7.3, center.dy - eyeH * 0.44),
      _stroke(_lash, 0.95),
    );
  }

  void _drawNose(Canvas c) {
    final nose = Path()
      ..moveTo(49.6, 42.4)
      ..quadraticBezierTo(52.2, 45.8, 49.3, 46.9);
    c.drawPath(nose, _stroke(_skinDeep.withValues(alpha: 0.55), 0.95));
    c.drawCircle(
      const Offset(49.9, 46.9),
      0.62,
      _fill(_skinDeep.withValues(alpha: 0.30)),
    );
    c.drawCircle(
      const Offset(48.6, 43.8),
      0.65,
      _fill(Colors.white.withValues(alpha: 0.20)),
    );
  }

  void _drawMouth(Canvas c) {
    final smile = Path()
      ..moveTo(43.4, 51.9)
      ..quadraticBezierTo(46.8, 55.7, 50.0, 55.9)
      ..quadraticBezierTo(53.2, 55.7, 56.6, 51.9);
    c.drawPath(smile, _stroke(const Color(0xFF8A4638), 1.45));
    // Lower-lip light.
    final lip = Path()
      ..moveTo(46.4, 54.4)
      ..quadraticBezierTo(50, 56.9, 53.6, 54.4)
      ..quadraticBezierTo(50, 55.7, 46.4, 54.4)
      ..close();
    c.drawPath(lip, _fill(_coral.withValues(alpha: 0.32)));
    // Smile corners.
    c.drawCircle(
      const Offset(43.1, 51.8),
      0.65,
      _fill(_skinDeep.withValues(alpha: 0.28)),
    );
    c.drawCircle(
      const Offset(56.9, 51.8),
      0.65,
      _fill(_skinDeep.withValues(alpha: 0.28)),
    );
  }

  void _drawHairlineShadow(Canvas c) {
    final head = _headPath();
    c.save();
    c.clipPath(head);
    final r = Rect.fromLTWH(27, 24, 46, 11);
    c.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0x42000000), const Color(0x00000000)],
        ).createShader(r),
    );
    c.restore();
  }

  // ---------------------------------------------------------------------------
  // Hair
  // ---------------------------------------------------------------------------

  void _drawBackHair(Canvas c) {
    switch (_hairStyle) {
      case 'long':
        _longBackHair(c);
      case 'curly':
        _curlyBackHair(c);
      case 'spiky':
        _spikyBackHair(c);
      case 'braids':
        _capBackHair(c, bottom: 52);
      default:
        _capBackHair(c, bottom: 47);
    }
  }

  void _capBackHair(Canvas c, {required double bottom}) {
    final path = Path()
      ..moveTo(50, 3.5)
      ..cubicTo(69, 3.5, 80.5, 17, 79.5, 36)
      ..cubicTo(78.8, 45, 75.5, bottom - 6, 70, bottom - 1)
      ..cubicTo(66, bottom - 8, 64, bottom - 14, 63.5, 38)
      ..cubicTo(58.5, 41, 41.5, 41, 36.5, 38)
      ..cubicTo(36, bottom - 14, 34, bottom - 8, 30, bottom - 1)
      ..cubicTo(24.5, bottom - 6, 21.2, 45, 20.5, 36)
      ..cubicTo(19.5, 17, 31, 3.5, 50, 3.5)
      ..close();
    c.drawPath(
      path,
      Paint()..shader = _diag(path.getBounds(), _hair, _hairShade),
    );
    // Soft shine along the crown.
    c.drawPath(
      Path()
        ..moveTo(31, 22)
        ..quadraticBezierTo(37, 9.5, 51, 7.5),
      _stroke(_hairLight.withValues(alpha: 0.30), 2.4),
    );
  }

  void _spikyBackHair(Canvas c) {
    _capBackHair(c, bottom: 48);
  }

  void _longBackHair(Canvas c) {
    final path = Path()
      ..moveTo(50, 3.0)
      ..cubicTo(70, 3.0, 81, 16.5, 80.5, 36)
      ..cubicTo(80, 53, 77, 68, 71, 79.5)
      ..cubicTo(67, 74, 63.2, 62, 63.0, 50)
      ..lineTo(37.0, 50)
      ..cubicTo(36.8, 62, 33, 74, 29, 79.5)
      ..cubicTo(23, 68, 20, 53, 19.5, 36)
      ..cubicTo(19, 16.5, 30, 3.0, 50, 3.0)
      ..close();
    final shader = _diag(
      const Rect.fromLTWH(18, 3, 64, 77),
      _hairLight,
      _hair,
      _hairShade,
    );
    // Fill the gap between the head and the outer mass; the head and neck are
    // painted afterwards, so this only shows as hair around the face.
    final inner = Path()..addOval(const Rect.fromLTWH(22.5, 9.0, 55.0, 56.0));
    c.drawPath(inner, Paint()..shader = shader);
    c.drawPath(path, Paint()..shader = shader);
    // Long strand highlights, kept inside the mass so they cannot read as
    // ribbons against a light background.
    for (final side in [-1, 1]) {
      final x = 50 + side * 20.5;
      c.drawPath(
        Path()
          ..moveTo(x, 28)
          ..quadraticBezierTo(x + side * 3.5, 45, x + side * 4.2, 66),
        _stroke(_hairLight.withValues(alpha: 0.16), 1.2),
      );
      c.drawPath(
        Path()
          ..moveTo(x + side * 2.2, 38)
          ..quadraticBezierTo(x + side * 4.2, 54, x + side * 5.0, 70),
        _stroke(_hairShade.withValues(alpha: 0.18), 1.0),
      );
    }
  }

  void _curlyBackHair(Canvas c) {
    _capBackHair(c, bottom: 50);
    const curls = [
      Offset(29, 21),
      Offset(37, 11.5),
      Offset(50, 7.5),
      Offset(63, 11.5),
      Offset(71, 21),
      Offset(23.5, 33),
      Offset(76.5, 33),
      Offset(24.5, 44),
      Offset(75.5, 44),
    ];
    for (final center in curls) {
      final r = Rect.fromCircle(center: center, radius: 8.4);
      c.drawCircle(
        center,
        8.4,
        Paint()..shader = _diag(r, _hairLight, _hair, _hairShade),
      );
      c.drawArc(
        Rect.fromCircle(center: center.translate(-1.8, -2.2), radius: 5.2),
        3.6,
        1.6,
        false,
        _stroke(_hairLight.withValues(alpha: 0.28), 1.6),
      );
    }
  }

  void _drawFrontHair(Canvas c) {
    switch (_hairStyle) {
      case 'spiky':
        _drawSpikyHair(c);
      case 'long':
        _drawLongHair(c);
      case 'braids':
        _drawBraidsHair(c);
      case 'curly':
        _drawCurlyHair(c);
      default:
        _drawShortHair(c);
    }
  }

  Path _capPath() => Path()
    ..moveTo(23.8, 35)
    ..cubicTo(22.0, 19, 32.5, 4.5, 50, 4.5)
    ..cubicTo(67.5, 4.5, 78.0, 19, 76.2, 35)
    ..cubicTo(73.5, 29.5, 69.5, 25.5, 63.5, 24.3)
    ..cubicTo(58.5, 23.3, 54.5, 27.2, 50, 28.2)
    ..cubicTo(45.2, 29.3, 41.2, 25.2, 35.5, 26.4)
    ..cubicTo(30.5, 27.5, 26.8, 30.7, 23.8, 35)
    ..close();

  void _drawHairCap(Canvas c, {Color? top, Color? bottom}) {
    final cap = _capPath();
    c.drawPath(
      cap,
      Paint()
        ..shader = _diag(
          cap.getBounds(),
          top ?? _hairLight,
          bottom ?? _hair,
          _hairShade,
        ),
    );
    c.drawPath(
      cap,
      _stroke(
        Color.lerp(_hairShade, Colors.black, 0.18)!.withValues(alpha: 0.5),
        0.7,
      ),
    );
    c.drawPath(
      Path()
        ..moveTo(30.5, 22)
        ..quadraticBezierTo(37, 10, 51, 7.4),
      _stroke(_hairLight.withValues(alpha: 0.42), 2.4),
    );
    // Root shadow along the hairline.
    c.drawPath(
      Path()
        ..moveTo(27, 31)
        ..quadraticBezierTo(37, 27, 49, 28.5)
        ..quadraticBezierTo(62, 30, 72, 31),
      _stroke(_hairShade.withValues(alpha: 0.28), 1.6),
    );
    // A few strands catching the light: this is what makes the hair read as
    // hair rather than a helmet.
    final strand = _hairLight.withValues(alpha: 0.16);
    for (final s in const [
      [35.0, 13.0, 39.5, 20.0],
      [41.0, 11.0, 46.0, 18.0],
      [47.0, 10.0, 53.0, 16.5],
      [54.0, 10.5, 60.0, 17.5],
    ]) {
      c.drawPath(
        Path()
          ..moveTo(s[0], s[1])
          ..quadraticBezierTo(s[0] + 2.0, s[1] + 4.0, s[2], s[3]),
        _stroke(strand, 1.0),
      );
    }
    // A darker rim on the shadow side of the crown.
    c.drawPath(
      Path()
        ..moveTo(70.5, 14)
        ..quadraticBezierTo(74.5, 22, 73.0, 33),
      _stroke(_hairShade.withValues(alpha: 0.45), 2.0),
    );
  }

  void _drawShortHair(Canvas c) {
    _drawHairCap(c);
    // Sideburns.
    for (final side in [-1, 1]) {
      final p = Path()
        ..moveTo(50 + side * 23.2, 28.5)
        ..quadraticBezierTo(50 + side * 24.6, 35, 50 + side * 22.4, 42.5)
        ..quadraticBezierTo(50 + side * 20.6, 36, 50 + side * 20.8, 29.6)
        ..close();
      c.drawPath(p, _fill(_hairShade));
    }
    // A small swept fringe piece for a friendly silhouette.
    c.drawPath(
      Path()
        ..moveTo(52, 24.5)
        ..quadraticBezierTo(61, 21.0, 69, 25.0),
      _stroke(_hairShade.withValues(alpha: 0.45), 2.6),
    );
  }

  void _drawSpikyHair(Canvas c) {
    final spikes = <List<double>>[
      // base x, base y, tip x, tip y
      [29.5, 17, 25.5, 2.5],
      [36.0, 11, 33.5, 0.8],
      [43.0, 8, 42.0, 0.5],
      [50.0, 7, 50.5, 0.0],
      [57.0, 8, 59.0, 0.7],
      [64.0, 11, 67.0, 1.2],
      [70.5, 17, 75.0, 3.0],
    ];
    final shaderBounds = const Rect.fromLTWH(23, 0, 54, 24);
    for (final s in spikes) {
      final path = Path()
        ..moveTo(s[0] - 4.2, s[1])
        ..quadraticBezierTo(s[0] - 2.8, (s[1] + s[3]) * 0.55, s[2], s[3])
        ..quadraticBezierTo(s[0] + 2.6, (s[1] + s[3]) * 0.55, s[0] + 4.4, s[1])
        ..close();
      c.drawPath(
        path,
        Paint()..shader = _diag(shaderBounds, _hair, _hairShade),
      );
    }
    _drawHairCap(c);
    for (final s in [spikes[1], spikes[3], spikes[5]]) {
      c.drawPath(
        Path()
          ..moveTo(s[0] - 1.8, s[1] - 1)
          ..quadraticBezierTo(s[0], (s[1] + s[3]) * 0.5, s[2], s[3] + 2.0),
        _stroke(_hairLight.withValues(alpha: 0.42), 1.8),
      );
    }
  }

  void _drawLongHair(Canvas c) {
    _drawHairCap(c);
    // A soft side-part sweep reads as shine instead of a flat wedge.
    c.drawPath(
      Path()
        ..moveTo(55, 9.5)
        ..quadraticBezierTo(46, 15, 39.5, 25),
      _stroke(_hairLight.withValues(alpha: 0.26), 3.2),
    );
    // Face-framing front locks, kept clear of the eyes and shaded darker so
    // they read as hair in front of the face.
    for (final side in [-1, 1]) {
      final lock = Path()
        ..moveTo(50 + side * 21.0, 27.0)
        ..cubicTo(
          50 + side * 28.0,
          36,
          50 + side * 27.5,
          52,
          50 + side * 25.0,
          67.0,
        )
        ..cubicTo(
          50 + side * 21.5,
          57,
          50 + side * 19.5,
          42,
          50 + side * 21.0,
          27.0,
        )
        ..close();
      c.drawPath(
        lock,
        Paint()
          ..shader = _vertical(
            lock.getBounds(),
            Color.lerp(_hair, Colors.black, 0.10)!,
            _hairShade,
          ),
      );
      // Soft shadow the lock casts on the cheek.
      c.drawPath(
        Path()
          ..moveTo(50 + side * 21.0, 27.0)
          ..cubicTo(
            50 + side * 19.5,
            42,
            50 + side * 21.5,
            57,
            50 + side * 25.0,
            67.0,
          ),
        _stroke(Colors.black.withValues(alpha: 0.13), 1.0),
      );
      c.drawPath(
        Path()
          ..moveTo(50 + side * 23.4, 33)
          ..quadraticBezierTo(50 + side * 23.6, 46, 50 + side * 23.0, 59),
        _stroke(_hairLight.withValues(alpha: 0.22), 1.2),
      );
    }
  }

  void _drawBraidsHair(Canvas c) {
    _drawHairCap(c);
    // Side-swept fringe highlight.
    c.drawPath(
      Path()
        ..moveTo(52, 9.5)
        ..quadraticBezierTo(43, 16, 37, 26),
      _stroke(_hairLight.withValues(alpha: 0.22), 3.0),
    );
    _drawBraid(c);
    _mirrored(c, (cc) {
      _drawBraid(cc);
    });
  }

  /// One plait, drawn on the left side; the right one is mirrored.
  void _drawBraid(Canvas c) {
    final plait = Path()
      ..moveTo(27.0, 36.0)
      ..cubicTo(20.0, 41.0, 18.6, 52.0, 20.4, 63.0)
      ..cubicTo(21.2, 69.0, 22.4, 74.0, 23.4, 78.5)
      ..lineTo(27.6, 77.6)
      ..cubicTo(26.4, 71.0, 25.8, 63.0, 27.0, 55.5)
      ..cubicTo(28.0, 48.5, 28.6, 41.0, 27.0, 36.0)
      ..close();
    c.drawPath(
      plait,
      Paint()..shader = _diag(plait.getBounds(), _hairLight, _hair, _hairShade),
    );
    // Plait chevrons read as woven hair rather than separate beads.
    for (var i = 0; i < 5; i++) {
      final y = 41.5 + i * 7.4;
      final flip = i.isEven ? 1.4 : -1.4;
      c.drawPath(
        Path()
          ..moveTo(22.2, y - flip)
          ..quadraticBezierTo(24.6, y + 1.2, 27.0, y + flip),
        _stroke(_hairShade.withValues(alpha: 0.42), 0.8),
      );
    }
    // Soft highlight along the outer edge.
    c.drawPath(
      Path()
        ..moveTo(25.4, 39.5)
        ..cubicTo(20.6, 45.0, 20.0, 55.0, 21.4, 65.0),
      _stroke(_hairLight.withValues(alpha: 0.32), 1.5),
    );
    // Tie and tail.
    final tie = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20.8, 78.2, 6.6, 3.4),
      const Radius.circular(1.4),
    );
    c.drawRRect(tie, _fill(_cream));
    c.drawRRect(tie, _stroke(_goldDeep.withValues(alpha: 0.55), 0.5));
    final tail = Path()
      ..moveTo(21.6, 81.2)
      ..quadraticBezierTo(19.6, 88.0, 21.4, 92.4)
      ..quadraticBezierTo(24.2, 87.4, 26.0, 80.8)
      ..close();
    c.drawPath(
      tail,
      Paint()..shader = _vertical(tail.getBounds(), _hair, _hairShade),
    );
    c.drawPath(
      Path()
        ..moveTo(23.6, 83.0)
        ..quadraticBezierTo(21.8, 87.0, 22.2, 90.4),
      _stroke(_hairLight.withValues(alpha: 0.24), 1.0),
    );
  }

  void _drawCurlyHair(Canvas c) {
    _drawHairCap(c);
    const curls = [
      Offset(29.5, 25.0),
      Offset(37.0, 18.5),
      Offset(46.0, 15.0),
      Offset(55.0, 15.5),
      Offset(64.0, 19.0),
      Offset(71.0, 26.0),
      Offset(26.0, 34.0),
      Offset(74.5, 34.0),
    ];
    for (final center in curls) {
      final r = Rect.fromCircle(center: center, radius: 7.2);
      c.drawCircle(
        center,
        7.2,
        Paint()..shader = _diag(r, _hairLight, _hair, _hairShade),
      );
      c.drawArc(
        Rect.fromCircle(center: center.translate(-1.3, -1.8), radius: 4.4),
        3.5,
        1.7,
        false,
        _stroke(_hairLight.withValues(alpha: 0.38), 1.4),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Accessories and light
  // ---------------------------------------------------------------------------

  void _drawAccessory(Canvas c) {
    switch (_accessory) {
      case 'cap':
        _drawCap(c);
      case 'star_pin':
        _drawStarPin(c);
      case 'glasses':
        _drawGlasses(c);
      case 'bow':
        _drawBow(c);
    }
  }

  void _drawCap(Canvas c) {
    final crown = Path()
      ..moveTo(28.5, 23.0)
      ..cubicTo(27.8, 9.5, 37.0, 3.8, 50.0, 3.8)
      ..cubicTo(63.0, 3.8, 72.2, 9.5, 71.5, 23.0)
      ..close();
    c.drawPath(
      crown,
      Paint()
        ..shader = _diag(
          crown.getBounds(),
          const Color(0xFF4A9891),
          const Color(0xFF235C58),
        ),
    );
    // Seams.
    c.drawPath(
      Path()
        ..moveTo(50, 4.4)
        ..quadraticBezierTo(48.5, 14, 44.0, 22.4),
      _stroke(const Color(0xFF173F3C).withValues(alpha: 0.45), 0.7),
    );
    c.drawPath(
      Path()
        ..moveTo(50, 4.4)
        ..quadraticBezierTo(51.5, 14, 56.0, 22.4),
      _stroke(const Color(0xFF173F3C).withValues(alpha: 0.45), 0.7),
    );
    // Button and a small original trail star.
    c.drawCircle(const Offset(50, 5.4), 1.4, _fill(const Color(0xFF1C4744)));
    final star = _star(const Offset(50, 13.4), 2.5);
    c.drawPath(star, _fill(_gold));
    c.drawPath(star, _stroke(_goldDeep.withValues(alpha: 0.8), 0.5));
    // Brim: a deep teal band with a warm edge so it reads as a cap, not a band.
    final brim = Path()
      ..moveTo(25.5, 22.2)
      ..quadraticBezierTo(37.0, 29.2, 50.0, 29.0)
      ..quadraticBezierTo(63.0, 29.2, 74.5, 22.2)
      ..quadraticBezierTo(63.0, 26.2, 50.0, 26.4)
      ..quadraticBezierTo(37.0, 26.2, 25.5, 22.2)
      ..close();
    c.drawPath(
      brim,
      Paint()
        ..shader = _vertical(
          brim.getBounds(),
          const Color(0xFF2A6661),
          const Color(0xFF173F3C),
        ),
    );
    c.drawPath(
      Path()
        ..moveTo(26.0, 26.0)
        ..quadraticBezierTo(50.0, 28.5, 74.0, 26.0),
      _stroke(_cream.withValues(alpha: 0.55), 0.65),
    );
    // Shadow under the brim.
    final shade = Rect.fromLTWH(29, 25.0, 42, 8.0);
    c.drawRect(
      shade,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0x33302010), const Color(0x00302010)],
        ).createShader(shade),
    );
  }

  void _drawStarPin(Canvas c) {
    final center = const Offset(69.8, 28.2);
    final star = _star(center, 5.0);
    c.drawPath(star, _fill(_gold));
    c.drawPath(star, _stroke(_goldDeep.withValues(alpha: 0.75), 0.7));
    c.drawCircle(
      center.translate(-1.2, -1.2),
      0.85,
      _fill(Colors.white.withValues(alpha: 0.75)),
    );
  }

  void _drawGlasses(Canvas c) {
    final frame = _stroke(const Color(0xFF2F4B4F), 1.55);
    final lensPaint = _fill(const Color(0x1FFFFFFF));
    for (final center in [const Offset(39.4, 39.0), const Offset(60.6, 39.0)]) {
      c.drawCircle(center, 7.15, lensPaint);
      c.drawCircle(center, 7.15, frame);
      c.drawPath(
        Path()
          ..moveTo(center.dx - 3.8, center.dy + 2.6)
          ..lineTo(center.dx + 0.4, center.dy - 2.8),
        _stroke(Colors.white.withValues(alpha: 0.38), 0.7),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(46.5, 38.2)
        ..quadraticBezierTo(50, 36.2, 53.5, 38.2),
      frame,
    );
    c.drawLine(const Offset(32.3, 38.4), const Offset(27.0, 37.0), frame);
    c.drawLine(const Offset(67.7, 38.4), const Offset(73.0, 37.0), frame);
    c.drawCircle(const Offset(32.5, 38.2), 0.9, _fill(_gold));
    c.drawCircle(const Offset(67.5, 38.2), 0.9, _fill(_gold));
  }

  void _drawBow(Canvas c) {
    const center = Offset(70.0, 26.0);
    for (final side in [-1, 1]) {
      c.save();
      c.translate(center.dx + side * 3.7, center.dy - 1.1);
      c.rotate(side * 0.35);
      final loop = Rect.fromCenter(
        center: Offset.zero,
        width: 10.5,
        height: 7.0,
      );
      c.drawOval(
        loop,
        Paint()..shader = _diag(loop, const Color(0xFFFFA48E), _coral),
      );
      c.drawOval(
        loop.deflate(1.0),
        _stroke(Colors.white.withValues(alpha: 0.30), 0.7),
      );
      c.restore();
    }
    final tail = Path()
      ..moveTo(center.dx - 2.0, center.dy + 2.0)
      ..quadraticBezierTo(center.dx - 4.5, 31, center.dx - 2.5, 34.5)
      ..lineTo(center.dx + 0.5, 31.0)
      ..close();
    c.drawPath(tail, _fill(_coral));
    c.drawCircle(center, 2.3, _fill(const Color(0xFFF7A18D)));
    c.drawCircle(
      center,
      2.3,
      _stroke(const Color(0xFFB85C4D).withValues(alpha: 0.5), 0.5),
    );
    c.drawCircle(
      center.translate(-0.7, -0.8),
      0.7,
      _fill(Colors.white.withValues(alpha: 0.6)),
    );
  }

  void _drawRimLight(Canvas c) {
    // Light from the upper left catches the cheek and the outer arm.
    c.drawPath(
      Path()
        ..moveTo(26.2, 34)
        ..quadraticBezierTo(27.5, 45, 34.0, 52.5),
      _stroke(Colors.white.withValues(alpha: 0.14), 1.1),
    );
    c.drawPath(
      Path()
        ..moveTo(12.4, 97)
        ..quadraticBezierTo(11.4, 89, 14.2, 84.5),
      _stroke(Colors.white.withValues(alpha: 0.16), 1.1),
    );
    c.drawPath(
      Path()
        ..moveTo(31.0, 19)
        ..quadraticBezierTo(38.0, 8.0, 48.0, 6.2),
      _stroke(Colors.white.withValues(alpha: 0.12), 1.2),
    );
    // The lit edge of the hair, and the light catching the top of the head:
    // this is the difference between a flat shape and a rounded one.
    c.drawPath(
      Path()
        ..moveTo(25.4, 33.0)
        ..quadraticBezierTo(22.5, 20.0, 33.0, 8.5)
        ..quadraticBezierTo(40.0, 2.5, 50.0, 3.0),
      _stroke(_hairLight.withValues(alpha: 0.42), 1.6),
    );
    c.drawPath(
      Path()
        ..moveTo(51.0, 4.4)
        ..quadraticBezierTo(62.0, 4.0, 70.0, 14.0),
      _stroke(_hairLight.withValues(alpha: 0.20), 1.2),
    );
    // A warm sliver of light on the shoulder.
    c.drawPath(
      Path()
        ..moveTo(31.5, 79.5)
        ..quadraticBezierTo(27.0, 87.0, 25.5, 96.0),
      _stroke(Colors.white.withValues(alpha: 0.13), 1.6),
    );
  }

  @override
  bool shouldRepaint(covariant AvatarPainter old) =>
      old.avatar.gender != avatar.gender ||
      old.avatar.skin != avatar.skin ||
      old.avatar.hairStyle != avatar.hairStyle ||
      old.avatar.hairColor != avatar.hairColor ||
      old.avatar.outfit != avatar.outfit ||
      old.avatar.accessory != avatar.accessory ||
      old.scale != scale ||
      old.blink != blink ||
      old.breath != breath ||
      old.sway != sway;
}

/// Draws an avatar and, when [animate] is true, gives it a calm idle life:
/// breathing, a periodic blink and a barely-there sway. Static by default so
/// lists, tests and long screens cost nothing.
class AvatarView extends StatefulWidget {
  final Avatar avatar;
  final double size;
  final bool animate;

  const AvatarView({
    super.key,
    required this.avatar,
    this.size = 72,
    this.animate = false,
  });

  @override
  State<AvatarView> createState() => _AvatarViewState();
}

class _AvatarViewState extends State<AvatarView>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce != _reduced ||
        (_controller == null && widget.animate && !reduce)) {
      _reduced = reduce;
      _syncController();
    }
  }

  @override
  void didUpdateWidget(covariant AvatarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) _syncController();
  }

  void _syncController() {
    final shouldRun = widget.animate && !_reduced;
    if (shouldRun && _controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 5200),
      )..repeat();
    } else if (!shouldRun && _controller != null) {
      _controller!.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget paint(double blink, double breath, double sway) => RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: AvatarPainter(
            avatar: widget.avatar,
            blink: blink,
            breath: breath,
            sway: sway,
          ),
        ),
      ),
    );

    final controller = _controller;
    if (controller == null) return paint(0, 0.5, 0);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        final breath = 0.5 + 0.5 * math.sin(t * math.pi * 2);
        double blink = 0;
        const blinkStart = 0.70;
        const blinkEnd = 0.742;
        if (t >= blinkStart && t <= blinkEnd) {
          final u = (t - blinkStart) / (blinkEnd - blinkStart);
          blink = math.sin(u * math.pi).clamp(0.0, 1.0);
        }
        final sway = math.sin(t * math.pi * 2 + 0.7);
        return paint(blink, breath, sway);
      },
    );
  }
}
