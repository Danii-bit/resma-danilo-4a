import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Procedural game surfaces.
///
/// These replace flat Material cards with painted storybook objects. Everything
/// is pure `Canvas` work, so nothing is added to the APK and nothing has to be
/// downloaded: the same licence-clean position the Godot project held.

const parchment = Color(0xFFFFF6E5);
const parchmentEdge = Color(0xFFE0CFA8);
const inkBlue = Color(0xFF2E5266);

/// A storybook card face, optionally face-down.
class StoryCardPainter extends CustomPainter {
  final bool faceUp;
  final String? cornerMark;
  final List<Color> tints;

  const StoryCardPainter({
    required this.faceUp,
    this.cornerMark,
    this.tints = const [],
  });

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
    );
    if (!faceUp) {
      canvas.drawRRect(r, Paint()..color = const Color(0xFF3A6B8A));
      canvas.drawRRect(
        r.deflate(6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0x66FFFFFF),
      );
      canvas.drawCircle(
        size.center(Offset.zero),
        size.width * 0.16,
        Paint()..color = const Color(0x33FFFFFF),
      );
      final p = Path()
        ..moveTo(size.width * 0.5, size.height * 0.28)
        ..lineTo(size.width * 0.62, size.height * 0.5)
        ..lineTo(size.width * 0.5, size.height * 0.72)
        ..lineTo(size.width * 0.38, size.height * 0.5)
        ..close();
      canvas.drawPath(p, Paint()..color = const Color(0xFFE9C46A));
      return;
    }

    canvas.drawRRect(r, Paint()..color = parchment);
    canvas.drawRRect(
      r.deflate(3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = parchmentEdge,
    );
    // page edge highlight, lit from up-left like everything else in the app
    canvas.drawLine(
      Offset(8, 6),
      Offset(size.width - 8, 6),
      Paint()
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.8),
    );
    if (tints.isNotEmpty) {
      final swatch = Paint()..color = tints.first.withValues(alpha: 0.18);
      canvas.drawRRect(r.deflate(8), swatch);
    }
    if (cornerMark != null) {
      final tp = TextPainter(
        text: TextSpan(
          text: cornerMark,
          style: const TextStyle(fontSize: 18, color: Color(0x552E5266)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(size.width - tp.width - 8, 6));
    }
  }

  @override
  bool shouldRepaint(covariant StoryCardPainter old) =>
      old.faceUp != faceUp || old.cornerMark != cornerMark;
}

/// Polished 2D storybook icon art for Reading Hunt props.
/// Draws into the icon tile so all Reading Hunt answers share one style.
class PropIconPainter extends CustomPainter {
  final String name;
  const PropIconPainter({required this.name});

  static const _outline = Color(0xFF35536B);

  void _softShadow(Canvas c, Path p, {double dy = 2.2}) {
    c.save();
    c.translate(0, dy);
    c.drawPath(p, Paint()..color = const Color(0x1A153A5A));
    c.restore();
  }

  void _stroke(Canvas c, Path p, {double w = 1.6, Color? color}) => c.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = color ?? _outline.withValues(alpha: 0.38),
      );

  void _highlight(Canvas c, Offset center, double r) {
    c.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white.withValues(alpha: 0.55), Colors.transparent],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = name.toLowerCase();
    final c = Offset(size.width / 2, size.height / 2 + size.height * 0.03);
    final s = math.min(size.width, size.height) * 0.34;

    if (n.contains('coin')) {
      // Stack of golden coins with highlights and depth.
      for (var i = 0; i < 3; i++) {
        final dy = s * (0.42 - i * 0.28);
        final rect = Rect.fromCenter(center: c.translate(0, dy), width: s * 1.95, height: s * 0.58);
        final rim = RRect.fromRectAndRadius(rect, Radius.circular(s * 0.22));
        canvas.drawRRect(rim.shift(const Offset(0, 1.5)), Paint()..color = const Color(0x22000000));
        canvas.drawRRect(rim, Paint()..color = const Color(0xFFC78A17));
        final face = RRect.fromRectAndRadius(rect.deflate(s * 0.05).translate(0, -s * 0.06), Radius.circular(s * 0.22));
        canvas.drawRRect(face, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFFFFE59A), const Color(0xFFF3BE39)]).createShader(rect));
        canvas.drawRRect(face, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0xFFB47A12).withValues(alpha: 0.5));
      }
      final top = c.translate(0, -s * 0.14);
      canvas.drawCircle(top, s * 0.28, Paint()..color = const Color(0xFFFFF0B8));
      canvas.drawCircle(top, s * 0.28, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = const Color(0xFFB98618));
      final tp = TextPainter(text: const TextSpan(text: '₱', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFFB98618))), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(top.dx - tp.width / 2, top.dy - tp.height / 2));
      _highlight(canvas, c.translate(-s * 0.45, -s * 0.45), s * 0.28);
    } else if (n.contains('basket')) {
      // Detailed woven market basket.
      final body = Path()
        ..moveTo(c.dx - s * 1.02, c.dy - s * 0.18)
        ..quadraticBezierTo(c.dx - s * 1.12, c.dy - s * 0.55, c.dx - s * 0.7, c.dy - s * 0.55)
        ..lineTo(c.dx + s * 0.7, c.dy - s * 0.55)
        ..quadraticBezierTo(c.dx + s * 1.12, c.dy - s * 0.55, c.dx + s * 1.02, c.dy - s * 0.18)
        ..lineTo(c.dx + s * 0.7, c.dy + s * 0.92)
        ..quadraticBezierTo(c.dx, c.dy + s * 1.05, c.dx - s * 0.7, c.dy + s * 0.92)
        ..close();
      _softShadow(canvas, body);
      canvas.drawPath(body, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [const Color(0xFFE7B97B), const Color(0xFFC98549)]).createShader(Rect.fromCenter(center: c, width: s * 2.3, height: s * 2.0)));
      _stroke(canvas, body);
      for (var i = -2; i <= 2; i++) {
        canvas.drawLine(Offset(c.dx + i * s * 0.33, c.dy - s * 0.5), Offset(c.dx + i * s * 0.24, c.dy + s * 0.82), Paint()..color = const Color(0xFF9A6034).withValues(alpha: 0.7)..strokeWidth = 1.4);
      }
      for (var t = -0.22; t <= 0.72; t += 0.31) {
        canvas.drawArc(Rect.fromCenter(center: Offset(c.dx, c.dy + t * s), width: s * (2.0 - t.abs() * 0.35), height: s * 0.26), 0.18, math.pi - 0.36, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0xFFB87442).withValues(alpha: 0.7));
      }
      final rim = RRect.fromRectAndRadius(Rect.fromCenter(center: c.translate(0, -s * 0.58), width: s * 2.2, height: s * 0.26), Radius.circular(s * 0.14));
      canvas.drawRRect(rim, Paint()..color = const Color(0xFF865426));
      _stroke(canvas, Path()..addRRect(rim), w: 1.2);
      final handle = Path()..moveTo(c.dx - s * 0.52, c.dy - s * 0.62)..quadraticBezierTo(c.dx, c.dy - s * 1.5, c.dx + s * 0.52, c.dy - s * 0.62);
      canvas.drawPath(handle, Paint()..style = PaintingStyle.stroke..strokeWidth = 4.2..strokeCap = StrokeCap.round..color = const Color(0xFF7A4A21));
      canvas.drawPath(handle, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.0..strokeCap = StrokeCap.round..color = const Color(0xFFA96934));
      _highlight(canvas, c.translate(-s * 0.4, -s * 0.05), s * 0.22);
    } else if (n.contains('house') || n.contains('home')) {
      // Charming small illustrated house.
      final wall = RRect.fromRectAndRadius(Rect.fromCenter(center: c.translate(0, s * 0.3), width: s * 1.85, height: s * 1.3), Radius.circular(s * 0.1));
      final roof = Path()..moveTo(c.dx - s * 1.12, c.dy - s * 0.22)..lineTo(c.dx, c.dy - s * 1.22)..lineTo(c.dx + s * 1.12, c.dy - s * 0.22)..close();
      _softShadow(canvas, Path()..addRRect(wall));
      _softShadow(canvas, roof);
      canvas.drawRRect(wall, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [const Color(0xFFFFF4DE), const Color(0xFFF1D8A6)]).createShader(wall.outerRect));
      _stroke(canvas, Path()..addRRect(wall));
      canvas.drawPath(roof, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFFF07152), const Color(0xFFC84D33)]).createShader(Rect.fromCenter(center: c.translate(0, -s*0.7), width: s*2.3, height: s*1.1)));
      _stroke(canvas, roof);
      final door = RRect.fromRectAndRadius(Rect.fromCenter(center: c.translate(0, s * 0.52), width: s * 0.48, height: s * 0.82), Radius.circular(s * 0.1));
      canvas.drawRRect(door, Paint()..color = const Color(0xFF7A4A21));
      canvas.drawCircle(c.translate(s * 0.12, s * 0.55), s * 0.045, Paint()..color = const Color(0xFFF3C84B));
      for (final dx in [-s * 0.52, s * 0.52]) {
        final win = RRect.fromRectAndRadius(Rect.fromCenter(center: c.translate(dx, s * 0.12), width: s * 0.4, height: s * 0.4), Radius.circular(s * 0.06));
        canvas.drawRRect(win, Paint()..color = const Color(0xFFBEE7FA));
        canvas.drawRRect(win, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = Colors.white.withValues(alpha: 0.9));
        canvas.drawLine(Offset(c.dx + dx, c.dy - s * 0.08), Offset(c.dx + dx, c.dy + s * 0.32), Paint()..color = Colors.white..strokeWidth = 1.2);
        canvas.drawLine(Offset(c.dx + dx - s * 0.2, c.dy + s * 0.12), Offset(c.dx + dx + s * 0.2, c.dy + s * 0.12), Paint()..color = Colors.white..strokeWidth = 1.2);
      }
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(c.dx + s * 0.42, c.dy - s * 0.98, s * 0.2, s * 0.42), Radius.circular(s * 0.04)), Paint()..color = const Color(0xFF8B5A2B));
      _highlight(canvas, c.translate(-s * 0.45, -s * 0.02), s * 0.2);
    } else if (n.contains('fish')) {
      // Colorful illustrated fish.
      final body = Path()
        ..moveTo(c.dx - s * 1.0, c.dy)
        ..quadraticBezierTo(c.dx - s * 0.35, c.dy - s * 0.75, c.dx + s * 0.55, c.dy - s * 0.2)
        ..quadraticBezierTo(c.dx + s * 0.9, c.dy, c.dx + s * 0.55, c.dy + s * 0.2)
        ..quadraticBezierTo(c.dx - s * 0.35, c.dy + s * 0.75, c.dx - s * 1.0, c.dy)
        ..close();
      final tail = Path()..moveTo(c.dx + s * 0.5, c.dy)..lineTo(c.dx + s * 1.22, c.dy - s * 0.52)..quadraticBezierTo(c.dx + s * 0.95, c.dy, c.dx + s * 1.22, c.dy + s * 0.52)..close();
      final fin = Path()..moveTo(c.dx - s * 0.05, c.dy - s * 0.5)..quadraticBezierTo(c.dx + s * 0.2, c.dy - s * 1.0, c.dx + s * 0.35, c.dy - s * 0.26)..close();
      _softShadow(canvas, body);
      canvas.drawPath(tail, Paint()..color = const Color(0xFF2E90B5));
      canvas.drawPath(fin, Paint()..color = const Color(0xFF59CDE3));
      canvas.drawPath(body, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF8BE7F5), const Color(0xFF42AECD), const Color(0xFF2C86AA)]).createShader(Rect.fromCenter(center: c, width: s*2.3, height: s*1.6)));
      for (final p in [tail, fin, body]) { _stroke(canvas, p, w: 1.4); }
      for (final dx in [-0.05, 0.18, 0.4]) {
        canvas.drawArc(Rect.fromCenter(center: c.translate(dx * s, 0), width: s * 0.2, height: s * 0.5), -1.1, 2.2, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1..color = const Color(0xFF1F6E8E).withValues(alpha: 0.35));
      }
      canvas.drawCircle(c.translate(-s * 0.58, -s * 0.12), s * 0.12, Paint()..color = Colors.white);
      canvas.drawCircle(c.translate(-s * 0.56, -s * 0.12), s * 0.065, Paint()..color = const Color(0xFF16384D));
      canvas.drawCircle(c.translate(-s * 0.53, -s * 0.15), s * 0.024, Paint()..color = Colors.white);
      canvas.drawArc(Rect.fromCenter(center: c.translate(-s*0.82, s*0.04), width: s*0.16, height: s*0.16), -0.8, 1.6, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1..color = _outline.withValues(alpha: 0.35));
      _highlight(canvas, c.translate(-s * 0.18, -s * 0.28), s * 0.25);
    } else if (n.contains('tree')) {
      // Detailed green tree with trunk and foliage.
      final trunk = RRect.fromRectAndRadius(Rect.fromCenter(center: c.translate(0, s * 0.72), width: s * 0.36, height: s * 0.9), Radius.circular(s * 0.08));
      final canopy = Path()..addOval(Rect.fromCenter(center: c.translate(0, -s * 0.02), width: s * 2.05, height: s * 1.65));
      final left = Path()..addOval(Rect.fromCenter(center: c.translate(-s * 0.52, s * 0.08), width: s * 1.25, height: s * 1.15));
      final right = Path()..addOval(Rect.fromCenter(center: c.translate(s * 0.52, s * 0.1), width: s * 1.2, height: s * 1.1));
      _softShadow(canvas, canopy);
      canvas.drawRRect(trunk, Paint()..shader = LinearGradient(colors: [const Color(0xFF935C2B), const Color(0xFF6B3F1D)]).createShader(trunk.outerRect));
      _stroke(canvas, Path()..addRRect(trunk), w: 1.2);
      for (final p in [canopy, left, right]) { canvas.drawPath(p, Paint()..color = const Color(0xFF3F9150)); }
      canvas.drawPath(canopy, Paint()..shader = RadialGradient(center: const Alignment(-0.25, -0.35), colors: [const Color(0xFF86E28F), const Color(0xFF3F9150)]).createShader(Rect.fromCenter(center: c.translate(0,-s*0.02), width: s*2.1, height: s*1.7)));
      for (final p in [canopy, left, right]) { _stroke(canvas, p, w: 1.2, color: _outline.withValues(alpha: 0.25)); }
      for (final o in [Offset(-s*0.48,-s*0.22), Offset(s*0.1,-s*0.42), Offset(s*0.52,-s*0.02)]) {
        canvas.drawCircle(c + o, s * 0.17, Paint()..color = const Color(0xFFA4F0A8).withValues(alpha: 0.42));
      }
      _highlight(canvas, c.translate(-s * 0.3, -s * 0.38), s * 0.26);
    } else if (n.contains('vegetable')) {
      // Market produce in a basket.
      final basket = Path()..moveTo(c.dx - s * 0.98, c.dy + s * 0.12)..lineTo(c.dx - s * 0.68, c.dy + s * 0.98)..quadraticBezierTo(c.dx, c.dy + s * 1.1, c.dx + s * 0.68, c.dy + s * 0.98)..lineTo(c.dx + s * 0.98, c.dy + s * 0.12)..close();
      _softShadow(canvas, basket);
      canvas.drawPath(basket, Paint()..shader = LinearGradient(colors: [const Color(0xFFE0AA68), const Color(0xFFC98549)]).createShader(Rect.fromCenter(center: c, width: s*2.1, height: s*1.8)));
      _stroke(canvas, basket, w: 1.3);
      // eggplant
      canvas.drawOval(Rect.fromCenter(center: c.translate(-s*0.38,-s*0.18), width: s*0.55, height: s*0.95), Paint()..color = const Color(0xFF6B4FA3));
      // squash
      canvas.drawOval(Rect.fromCenter(center: c.translate(s*0.05,-s*0.35), width: s*0.62, height: s*0.95), Paint()..color = const Color(0xFFF2B233));
      // tomato
      canvas.drawCircle(c.translate(s*0.45,-s*0.08), s*0.32, Paint()..color = const Color(0xFFE0523D));
      // leafy greens
      canvas.drawOval(Rect.fromCenter(center: c.translate(-s*0.05,-s*0.05), width: s*0.75, height: s*0.5), Paint()..color = const Color(0xFF5FB35A));
      canvas.drawPath(Path()..moveTo(c.dx-s*0.4,c.dy-s*0.62)..quadraticBezierTo(c.dx-s*0.62,c.dy-s*0.95,c.dx-s*0.18,c.dy-s*0.78)..close(), Paint()..color = const Color(0xFF4C9A6A));
      canvas.drawPath(Path()..moveTo(c.dx+s*0.05,c.dy-s*0.78)..quadraticBezierTo(c.dx+s*0.02,c.dy-s*1.12,c.dx+s*0.32,c.dy-s*0.85)..close(), Paint()..color = const Color(0xFF4C9A6A));
      for (final hl in [Offset(-s*0.38,-s*0.38), Offset(s*0.05,-s*0.55), Offset(s*0.45,-s*0.18)]) { canvas.drawCircle(c+hl, s*0.08, Paint()..color = Colors.white.withValues(alpha: 0.35)); }
      final rim = RRect.fromRectAndRadius(Rect.fromCenter(center: c.translate(0, s*0.1), width: s*2.1, height: s*0.22), Radius.circular(s*0.1)); canvas.drawRRect(rim, Paint()..color = const Color(0xFF865426));
      _highlight(canvas, c.translate(-s*0.25, -s*0.45), s*0.18);
    } else if (n.contains('vendor') || n.contains('seller')) {
      // Friendly market vendor at a stall.
      final counter = RRect.fromRectAndRadius(Rect.fromCenter(center: c.translate(0, s*0.58), width: s*2.15, height: s*0.75), Radius.circular(s*0.08));
      canvas.drawRRect(counter, Paint()..shader = LinearGradient(colors: [const Color(0xFFC9894E), const Color(0xFFA86832)]).createShader(counter.outerRect));
      _stroke(canvas, Path()..addRRect(counter), w: 1.3);
      final awning = Path()..moveTo(c.dx - s*1.18, c.dy - s*0.02)..lineTo(c.dx - s*0.92, c.dy - s*0.52)..lineTo(c.dx + s*0.92, c.dy - s*0.52)..lineTo(c.dx + s*1.18, c.dy - s*0.02)..close();
      canvas.drawPath(awning, Paint()..shader = LinearGradient(colors: [const Color(0xFFFF9A76), const Color(0xFFE76F51)]).createShader(Rect.fromCenter(center: c, width: s*2.4, height: s)));
      for (var i = -2; i <= 2; i++) { canvas.drawLine(Offset(c.dx + i*s*0.37, c.dy - s*0.5), Offset(c.dx + i*s*0.44, c.dy - s*0.03), Paint()..color = Colors.white.withValues(alpha: 0.35)..strokeWidth = 2); }
      _stroke(canvas, awning, w: 1.3);
      // vendor figure
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: c.translate(0, s*0.18), width: s*0.62, height: s*0.7), Radius.circular(s*0.2)), Paint()..color = const Color(0xFF3A7CA5));
      canvas.drawCircle(c.translate(0, -s*0.38), s*0.3, Paint()..color = const Color(0xFFF3CCA3));
      canvas.drawPath(Path()..moveTo(c.dx-s*0.32,c.dy-s*0.48)..quadraticBezierTo(c.dx,c.dy-s*0.78,c.dx+s*0.32,c.dy-s*0.48)..quadraticBezierTo(c.dx,c.dy-s*0.58,c.dx-s*0.32,c.dy-s*0.48), Paint()..color = const Color(0xFF5D3A1A)); // hair
      _stroke(canvas, Path()..addOval(Rect.fromCircle(center: c.translate(0,-s*0.38), radius: s*0.3)), w: 1.1);
      for (final dx in [-0.1, 0.1]) { canvas.drawCircle(c.translate(dx*s, -s*0.42), s*0.035, Paint()..color = _outline); }
      canvas.drawArc(Rect.fromCenter(center: c.translate(0,-s*0.31), width: s*0.18, height: s*0.12), 0.15, math.pi-0.3, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = _outline);
      _highlight(canvas, c.translate(-s*0.08, -s*0.48), s*0.1);
    } else if (n.contains('sign')) {
      // Wooden signpost with readable board.
      final post = RRect.fromRectAndRadius(Rect.fromCenter(center: c.translate(-s*0.05, s*0.45), width: s*0.2, height: s*1.45), Radius.circular(s*0.06));
      canvas.drawRRect(post, Paint()..shader = LinearGradient(colors: [const Color(0xFF9A6533), const Color(0xFF7A4A21)]).createShader(post.outerRect));
      _stroke(canvas, Path()..addRRect(post), w: 1.1);
      final board = Path()..moveTo(c.dx - s*1.02, c.dy - s*1.02)..lineTo(c.dx + s*0.8, c.dy - s*1.02)..lineTo(c.dx + s*1.1, c.dy - s*0.68)..lineTo(c.dx + s*0.8, c.dy - s*0.34)..lineTo(c.dx - s*1.02, c.dy - s*0.34)..close();
      _softShadow(canvas, board);
      canvas.drawPath(board, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFFFFE79A), const Color(0xFFF2BE45)]).createShader(Rect.fromCenter(center: c.translate(0,-s*0.68), width: s*2.2, height: s*0.8)));
      _stroke(canvas, board, w: 1.4, color: const Color(0xFF8A5A1E).withValues(alpha: 0.55));
      for (var i = 0; i < 2; i++) {
        final y = c.dy - s * (0.82 - i * 0.22);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(c.dx - s*0.02, y), width: s * (1.2 - i * 0.25), height: s * 0.1), Radius.circular(s*0.05)), Paint()..color = const Color(0xFFB9851D).withValues(alpha: 0.45));
      }
      _highlight(canvas, c.translate(-s*0.4, -s*0.86), s*0.18);
    } else {
      // Fallback: clearly labelled storybook token.
      final token = RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: s * 2.25, height: s * 1.1), Radius.circular(s * 0.3));
      canvas.drawRRect(token.shift(const Offset(0, 2)), Paint()..color = const Color(0x22000000));
      canvas.drawRRect(token, Paint()..shader = const LinearGradient(colors: [Color(0xFFFFE79A), Color(0xFFF2BE45)]).createShader(token.outerRect));
      canvas.drawRRect(token, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = const Color(0xFFB9851D));
      final tp = TextPainter(text: TextSpan(text: name.trim().isEmpty ? '?' : name.trim(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF6E4A0C))), textDirection: TextDirection.ltr, maxLines: 1, ellipsis: '…')..layout(maxWidth: s * 1.9);
      tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant PropIconPainter old) => old.name != name;
}

/// Option-card background for Reading Hunt (polished, consistent).
class PropCardPainter extends CustomPainter {
  final bool correct;
  const PropCardPainter({required this.correct});

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16));
    canvas.drawRRect(r.shift(const Offset(0, 2.5)), Paint()..color = const Color(0x140F2C47));
    canvas.drawRRect(r, Paint()..color = correct ? const Color(0xFFEAF8EF) : Colors.white);
    canvas.drawRRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = correct ? const Color(0xFF4C9A6A) : const Color(0xFFD6E6F2));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(10, 5, size.width - 20, 3), const Radius.circular(2)), Paint()..color = Colors.white.withValues(alpha: correct ? 0.55 : 0.85));
  }

  @override
  bool shouldRepaint(covariant PropCardPainter old) => old.correct != correct;
}

/// A wooden word tile for Build The Story and Story Maker.
class WordTilePainter extends CustomPainter {
  final bool used;
  final bool selected;
  const WordTilePainter({this.used = false, this.selected = false});

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(10),
    );
    canvas.drawRRect(
      r,
      Paint()..color = used ? const Color(0xFFD8CFB8) : const Color(0xFFE8CFA0),
    );
    canvas.drawRRect(
      r.deflate(2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? 2.5 : 1.5
        ..color = selected ? const Color(0xFF3A6B8A) : const Color(0xFFBFA070),
    );
    // grain
    final grain = Paint()
      ..color = const Color(0x22FFFFFF)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(4, y), Offset(size.width - 4, y), grain);
    }
  }

  @override
  bool shouldRepaint(covariant WordTilePainter old) =>
      old.used != used || old.selected != selected;
}

/// The painted ground the maze route is walked across.
class MazeGroundPainter extends CustomPainter {
  final List<String> walked;
  final List<String> route;

  const MazeGroundPainter({required this.walked, required this.route});

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(14),
    );
    canvas.drawRRect(r, Paint()..color = const Color(0xFFEFE3C4));
    canvas.drawRRect(
      r.deflate(2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFD8C39A),
    );

    // dashed path
    final paint = Paint()
      ..color = const Color(0xFFC0A870)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < route.length; i++) {
      final y =
          size.height * (0.25 + 0.5 * (i / math.max(route.length - 1, 1)));
      final x1 = size.width * 0.14;
      final x2 = size.width * 0.86;
      for (double x = x1; x < x2; x += 16) {
        canvas.drawLine(Offset(x, y), Offset(x + 9, y), paint);
      }
      final done = i < walked.length;
      canvas.drawCircle(
        Offset(x1, y),
        8,
        Paint()
          ..color = done ? const Color(0xFF4C9A6A) : const Color(0xFFFFFFFF),
      );
      canvas.drawCircle(
        Offset(x1, y),
        8,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = done ? const Color(0xFF2F6B3A) : const Color(0xFFBFA070),
      );
    }
  }

  @override
  bool shouldRepaint(covariant MazeGroundPainter old) =>
      old.walked.length != walked.length || old.route.length != route.length;
}

/// Convenience wrappers ---------------------------------------------------------

class StoryCard extends StatelessWidget {
  final bool faceUp;
  final String? cornerMark;
  final Widget child;
  const StoryCard({
    super.key,
    required this.faceUp,
    this.cornerMark,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: StoryCardPainter(faceUp: faceUp, cornerMark: cornerMark),
    child: Padding(padding: const EdgeInsets.all(12), child: child),
  );
}

/// Illustrated answer option for Reading Hunt (polished 2D storybook style).
/// Keeps interaction external via [onTap] and supports legacy [child] content.
class PaintedProp extends StatelessWidget {
  final String name;
  final bool correct;
  final VoidCallback? onTap;
  final Widget? child;
  const PaintedProp({
    super.key,
    required this.name,
    this.correct = false,
    this.onTap,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final label = name.trim();
    return Semantics(
      button: onTap != null,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: CustomPaint(
            painter: PropCardPainter(correct: correct),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFF8FCFF), Color(0xFFEAF4FB)],
                        ),
                        border: Border.all(color: const Color(0xFFD7E8F5)),
                        boxShadow: const [
                          BoxShadow(color: Color(0x120F2C47), blurRadius: 4, offset: Offset(0, 2)),
                        ],
                      ),
                      padding: const EdgeInsets.all(5),
                      child: CustomPaint(
                        painter: PropIconPainter(name: name),
                        size: const Size.square(34),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: child ??
                          Text(
                            label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF153A5A),
                              height: 1.2,
                            ),
                          ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      correct ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
                      color: correct ? const Color(0xFF2F8F5B) : const Color(0xFF8AA7BF),
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PaintedWordTile extends StatelessWidget {
  final String word;
  final bool used;
  final bool selected;
  const PaintedWordTile({
    super.key,
    required this.word,
    this.used = false,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(),
    padding: EdgeInsets.zero,
    child: CustomPaint(
      painter: WordTilePainter(used: used, selected: selected),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          word,
          style: const TextStyle(
            fontFamily: 'Baloo2',
            color: Color(0xFF4A3B22),
          ),
        ),
      ),
    ),
  );
}
