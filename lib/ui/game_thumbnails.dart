import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../games/game_registry.dart';
import 'design/q_tales_tokens.dart';

/// Cohesive, original procedural thumbnails for the 8 official mini-games.
/// Painted at runtime (no external image assets, offline, no extra deps).
class GameThumbnail extends StatelessWidget {
  final String gameId;
  final double size;
  const GameThumbnail({super.key, required this.gameId, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GameThumbPainter(gameId)),
    );
  }
}

class GameThumbnailCard extends StatelessWidget {
  final String gameId;
  final double width;
  final double height;
  const GameThumbnailCard({
    super.key,
    required this.gameId,
    this.width = 140,
    this.height = 96,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(QTalesRadius.md),
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(painter: _GameThumbPainter(gameId, banner: true)),
      ),
    );
  }
}

class _GameThumbPainter extends CustomPainter {
  final String gameId;
  final bool banner;
  _GameThumbPainter(this.gameId, {this.banner = false});

  Color get _accent {
    final def = GameRegistry.byId(gameId);
    return def == null ? QTalesColors.primary : Color(def.color);
  }

  RRect _rr(Offset center, double w, double h, double radius) =>
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: w, height: h),
        Radius.circular(radius),
      );

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(banner ? 12 : size.width * 0.22),
    );
    canvas.save();
    canvas.clipRRect(r);
    final base = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(_accent, Colors.white, 0.68)!,
          Color.lerp(_accent, QTalesColors.skyHaze, 0.40)!,
          Color.lerp(_accent, QTalesColors.primaryDeep, 0.08)!,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, base);
    // subtle depth glow
    canvas.drawCircle(
      Offset(size.width * 0.18, size.height * 0.2),
      size.shortestSide * 0.42,
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );
    final spark = Paint()..color = Colors.white.withValues(alpha: 0.28);
    for (var i = 0; i < 4; i++) {
      final dx = size.width * (0.18 + 0.2 * i);
      final dy = size.height * (0.14 + 0.12 * ((i * 3) % 4));
      canvas.drawCircle(Offset(dx, dy), size.shortestSide * 0.025, spark);
    }
    switch (gameId) {
      case GameRegistry.mainIdeaBoard:
        _board(canvas, size);
      case GameRegistry.wordSearch:
        _grid(canvas, size);
      case GameRegistry.pictureOrder:
        _cards(canvas, size);
      case GameRegistry.wordHunt:
        _magnifier(canvas, size);
      case GameRegistry.wordGarden:
        _garden(canvas, size);
      case GameRegistry.sentenceBuilder:
        _tiles(canvas, size);
      case GameRegistry.missionBoard:
        _missions(canvas, size);
      case GameRegistry.treasureQuest:
        _treasure(canvas, size);
      case GameRegistry.storyMatch:
        _storyMatchThumb(canvas, size);
      case GameRegistry.readingHunt:
        _readingHunt(canvas, size);
      case GameRegistry.wordQuest:
        _wordQuestThumb(canvas, size);
      case GameRegistry.buildStory:
        _buildStoryThumb(canvas, size);
      case GameRegistry.adventureMaze:
        _adventureMazeThumb(canvas, size);
      case GameRegistry.storyPath:
        _storyPathThumb(canvas, size);
      case GameRegistry.clueCollector:
        _clueCollectorThumb(canvas, size);
      case GameRegistry.storyMaker:
        _storyMakerThumb(canvas, size);
      default:
        _generic(canvas, size);
    }
    canvas.restore();
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.55),
    );
    canvas.drawLine(
      Offset(8, 4),
      Offset(size.width - 12, 4),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  // 1. Build the Main Idea: illustrated lightbulb with open book / highlighted idea
  void _board(Canvas c, Size s) {
    final cx = s.width * 0.5;
    // open book
    final book = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, s.height * 0.7), width: s.width * 0.62, height: s.height * 0.26), const Radius.circular(6));
    c.drawRRect(book.shift(const Offset(1.5, 2)), Paint()..color = Colors.black.withValues(alpha: 0.08));
    c.drawRRect(book, Paint()..shader = const LinearGradient(colors: [Color(0xFFFFFDF6), Color(0xFFF4E8C8)]).createShader(book.outerRect));
    c.drawRRect(book, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = const Color(0xFFD8C08A));
    c.drawLine(Offset(cx, s.height * 0.58), Offset(cx, s.height * 0.82), Paint()..color = const Color(0xFFD8C08A)..strokeWidth = 1.2);
    for (var i = 0; i < 3; i++) {
      final y = s.height * (0.63 + i * 0.055);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - s.width * 0.24, y, s.width * 0.18, s.height * 0.018), const Radius.circular(2)), Paint()..color = const Color(0xFFB8CFE2).withValues(alpha: 0.8));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx + s.width * 0.06, y, s.width * 0.18, s.height * 0.018), const Radius.circular(2)), Paint()..color = const Color(0xFFB8CFE2).withValues(alpha: 0.8));
    }
    // highlighted main-idea bar
    final hi = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, s.height * 0.695), width: s.width * 0.34, height: s.height * 0.045), const Radius.circular(4));
    c.drawRRect(hi, Paint()..color = const Color(0xFFFFE082).withValues(alpha: 0.95));
    c.drawRRect(hi, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = QTalesColors.goldDeep.withValues(alpha: 0.5));
    // lightbulb
    final bC = Offset(cx, s.height * 0.34);
    final br = s.shortestSide * 0.17;
    c.drawCircle(bC.translate(0, 2), br, Paint()..color = Colors.black.withValues(alpha: 0.08));
    c.drawCircle(bC, br, Paint()..shader = RadialGradient(colors: [const Color(0xFFFFF6B8), const Color(0xFFFFD54F)]).createShader(Rect.fromCircle(center: bC, radius: br)));
    c.drawCircle(bC, br, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0xFFD4A017).withValues(alpha: 0.7));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: bC.translate(0, br * 0.95), width: br * 0.8, height: br * 0.45), const Radius.circular(3)), Paint()..color = const Color(0xFFB0BEC5));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: bC.translate(0, br * 1.18), width: br * 0.55, height: br * 0.2), const Radius.circular(2)), Paint()..color = const Color(0xFF90A4AE));
    // filament
    c.drawPath(Path()..moveTo(bC.dx - br*0.22, bC.dy + br*0.45)..quadraticBezierTo(bC.dx, bC.dy + br*0.15, bC.dx + br*0.22, bC.dy + br*0.45), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0xFFE6A800));
    c.drawCircle(bC.translate(-br * 0.3, -br * 0.25), br * 0.22, Paint()..color = Colors.white.withValues(alpha: 0.55));
    // rays / idea connectors
    for (var a in [-2.3, -1.57, -0.84]) {
      final p1 = Offset(bC.dx + math.cos(a) * br * 1.15, bC.dy + math.sin(a) * br * 1.15);
      final p2 = Offset(bC.dx + math.cos(a) * br * 1.55, bC.dy + math.sin(a) * br * 1.55);
      c.drawLine(p1, p2, Paint()..color = QTalesColors.goldBright..strokeWidth = 2.2..strokeCap = StrokeCap.round);
    }
    _star(c, Offset(s.width * 0.2, s.height * 0.24), s.shortestSide * 0.055, QTalesColors.goldBright);
    _star(c, Offset(s.width * 0.82, s.height * 0.28), s.shortestSide * 0.045, const Color(0xFFFFF3B0));
  }

  // 2. Word Search: colorful letter grid with magnifying glass
  void _grid(Canvas c, Size s) {
    final gridW = s.width * 0.58, gridH = s.height * 0.52;
    final left = s.width * 0.12, top = s.height * 0.18;
    const cols = 4, rows = 3;
    final cellW = gridW / cols, cellH = gridH / rows;
    final panel = RRect.fromRectAndRadius(Rect.fromLTWH(left - 4, top - 4, gridW + 8, gridH + 8), const Radius.circular(8));
    c.drawRRect(panel.shift(const Offset(1.5, 2)), Paint()..color = Colors.black.withValues(alpha: 0.06));
    c.drawRRect(panel, Paint()..color = Colors.white.withValues(alpha: 0.92));
    c.drawRRect(panel, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = QTalesColors.borderStrong);
    final palette = [QTalesColors.primary, QTalesColors.secondary, QTalesColors.goldDeep, QTalesColors.success, QTalesColors.primary, QTalesColors.secondary];
    for (var r0 = 0; r0 < rows; r0++) {
      for (var col = 0; col < cols; col++) {
        final rr = RRect.fromRectAndRadius(Rect.fromLTWH(left + col * cellW + 1.5, top + r0 * cellH + 1.5, cellW - 3, cellH - 3), const Radius.circular(4));
        final hi = r0 == 1 && col <= 2;
        c.drawRRect(rr, Paint()..color = hi ? const Color(0xFFDFF5E6) : const Color(0xFFF7FAFD));
        c.drawRRect(rr, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = hi ? QTalesColors.success : QTalesColors.border);
        final colr = hi ? QTalesColors.success : palette[(r0 * cols + col) % palette.length].withValues(alpha: 0.55);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(left + col * cellW + cellW / 2, top + r0 * cellH + cellH / 2), width: cellW * 0.34, height: cellH * 0.18), const Radius.circular(2)), Paint()..color = colr);
      }
    }
    final hiRect = RRect.fromRectAndRadius(Rect.fromLTWH(left + 1.5, top + cellH + 1.5, cellW * 3 - 3, cellH - 3), const Radius.circular(4));
    c.drawRRect(hiRect, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..color = QTalesColors.goldDeep.withValues(alpha: 0.9));
    // magnifying glass
    final gC = Offset(s.width * 0.74, s.height * 0.62);
    final gr = s.shortestSide * 0.16;
    c.drawCircle(gC, gr, Paint()..color = const Color(0xFFBEE7FA).withValues(alpha: 0.8));
    c.drawCircle(gC, gr, Paint()..style = PaintingStyle.stroke..strokeWidth = 3.4..color = QTalesColors.primary);
    c.drawCircle(gC.translate(-gr*0.28,-gr*0.28), gr*0.26, Paint()..color = Colors.white.withValues(alpha: 0.6));
    c.drawLine(gC.translate(gr*0.7, gr*0.7), gC.translate(gr*1.28, gr*1.28), Paint()..color = const Color(0xFF8B5A2B)..strokeWidth = 4.6..strokeCap = StrokeCap.round);
    c.drawLine(gC.translate(gr*0.78, gr*0.78), gC.translate(gr*1.2, gr*1.2), Paint()..color = const Color(0xFFC9965A)..strokeWidth = 2.2..strokeCap = StrokeCap.round);
  }

  // 3. Picture Ordering: sequence of illustrated story picture tiles
  void _cards(Canvas c, Size s) {
    final ys = [0.55, 0.48, 0.55];
    final frames = [const Color(0xFFDCEBFF), const Color(0xFFFFEAB8), const Color(0xFFDDF3DD)];
    for (var i = 0; i < 3; i++) {
      final dx = s.width * (0.22 + i * 0.28);
      final dy = s.height * ys[i];
      final card = _rr(Offset(dx, dy), s.width * 0.24, s.height * 0.5, 7);
      c.drawRRect(card.shift(const Offset(2, 3)), Paint()..color = Colors.black.withValues(alpha: 0.08));
      c.drawRRect(card, Paint()..color = Colors.white.withValues(alpha: 0.98));
      c.drawRRect(card, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = QTalesColors.borderStrong);
      final pic = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(dx, dy - s.height * 0.07), width: s.width * 0.17, height: s.height * 0.22), const Radius.circular(4));
      c.drawRRect(pic, Paint()..color = frames[i]);
      // mini scenes
      if (i == 0) {
        c.drawCircle(Offset(dx - s.width*0.03, dy - s.height*0.12), s.shortestSide*0.03, Paint()..color = const Color(0xFFFFD54F)); // sun
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(dx + s.width*0.01, dy - s.height*0.03), width: s.width*0.08, height: s.height*0.05), const Radius.circular(2)), Paint()..color = const Color(0xFF7BC67B)); // ground
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(dx, dy - s.height*0.055), width: s.width*0.035, height: s.height*0.04), const Radius.circular(1)), Paint()..color = const Color(0xFF8D6E63));
      } else if (i == 1) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(dx, dy - s.height*0.045), width: s.width*0.11, height: s.height*0.06), const Radius.circular(2)), Paint()..color = const Color(0xFF90CAF9));
        c.drawPath(Path()..moveTo(dx-s.width*0.045, dy-s.height*0.075)..lineTo(dx, dy-s.height*0.12)..lineTo(dx+s.width*0.045, dy-s.height*0.075)..close(), Paint()..color = const Color(0xFFE57373));
      } else {
        c.drawCircle(Offset(dx, dy - s.height*0.08), s.shortestSide*0.028, Paint()..color = const Color(0xFFF2C9A0));
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(dx, dy - s.height*0.04), width: s.width*0.06, height: s.height*0.045), const Radius.circular(3)), Paint()..color = const Color(0xFF64B5F6));
        _star(c, Offset(dx + s.width*0.04, dy - s.height*0.13), s.shortestSide*0.03, QTalesColors.goldBright);
      }
      final badge = Offset(dx, dy + s.height * 0.14);
      c.drawCircle(badge, s.shortestSide * 0.06, Paint()..color = [QTalesColors.primary, QTalesColors.goldDeep, QTalesColors.success][i]);
      c.drawCircle(badge, s.shortestSide * 0.06, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = Colors.white.withValues(alpha: 0.8));
      _text(c, '${i + 1}', badge, s.shortestSide * 0.07, Colors.white, FontWeight.w800);
      if (i < 2) {
        final ax = dx + s.width * 0.14;
        c.drawLine(Offset(ax - s.width*0.03, dy), Offset(ax + s.width*0.03, dy), Paint()..color = QTalesColors.goldDeep..strokeWidth = 2.2..strokeCap = StrokeCap.round);
        c.drawPath(Path()..moveTo(ax + s.width*0.015, dy - s.height*0.02)..lineTo(ax + s.width*0.035, dy)..lineTo(ax + s.width*0.015, dy + s.height*0.02), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = QTalesColors.goldDeep);
      }
    }
  }

  // 4. Word Hunt: magnifying glass searching through colorful letters
  void _magnifier(Canvas c, Size s) {
    final left = s.width * 0.12, top = s.height * 0.22;
    const cols = 4, rows = 3;
    final cell = s.shortestSide * 0.145;
    final colors = [QTalesColors.primary, QTalesColors.secondary, QTalesColors.goldDeep, QTalesColors.success, QTalesColors.primary, const Color(0xFF7E57C2)];
    for (var r0 = 0; r0 < rows; r0++) {
      for (var col = 0; col < cols; col++) {
        final center = Offset(left + col * cell + cell / 2, top + r0 * cell + cell / 2);
        final hi = (r0 == 1 && col >= 1 && col <= 3);
        c.drawCircle(center, cell * 0.4, Paint()..color = hi ? const Color(0xFFFFF3C4) : Colors.white.withValues(alpha: 0.92));
        c.drawCircle(center, cell * 0.4, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1..color = hi ? QTalesColors.goldDeep : QTalesColors.border);
        final bar = RRect.fromRectAndRadius(Rect.fromCenter(center: center, width: cell * 0.26, height: cell * 0.14), const Radius.circular(2));
        c.drawRRect(bar, Paint()..color = hi ? QTalesColors.goldDeep.withValues(alpha: 0.8) : colors[(r0 * cols + col) % colors.length].withValues(alpha: 0.45));
      }
    }
    // traced found path
    final pts = [Offset(left + 1.5*cell, top + 1.5*cell), Offset(left + 2.5*cell, top + 1.5*cell), Offset(left + 3.5*cell, top + 1.5*cell)];
    final trace = Path()..moveTo(pts[0].dx, pts[0].dy)..lineTo(pts[1].dx, pts[1].dy)..lineTo(pts[2].dx, pts[2].dy);
    c.drawPath(trace, Paint()..style = PaintingStyle.stroke..strokeWidth = 4.5..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = QTalesColors.goldBright.withValues(alpha: 0.5));
    // magnifier over letters
    final gC = Offset(s.width * 0.66, s.height * 0.58);
    final gr = s.shortestSide * 0.17;
    c.drawCircle(gC, gr, Paint()..color = const Color(0xFFBEE7FA).withValues(alpha: 0.78));
    c.drawCircle(gC, gr, Paint()..style = PaintingStyle.stroke..strokeWidth = 3.6..color = QTalesColors.secondary);
    c.drawCircle(gC.translate(-gr*0.28, -gr*0.28), gr*0.24, Paint()..color = Colors.white.withValues(alpha: 0.55));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: gC, width: gr*0.5, height: gr*0.16), const Radius.circular(2)), Paint()..color = QTalesColors.primary.withValues(alpha: 0.55));
    c.drawLine(gC.translate(gr*0.72, gr*0.72), gC.translate(gr*1.3, gr*1.3), Paint()..color = const Color(0xFF8B5A2B)..strokeWidth = 4.8..strokeCap = StrokeCap.round);
    c.drawLine(gC.translate(gr*0.8, gr*0.8), gC.translate(gr*1.22, gr*1.22), Paint()..color = const Color(0xFFC9965A)..strokeWidth = 2.2..strokeCap = StrokeCap.round);
  }

  // 5. Grow the Word Garden: flower growing from a book / garden
  void _garden(Canvas c, Size s) {
    final cx = s.width * 0.56;
    // book base
    final book = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s.width * 0.38, s.height * 0.72), width: s.width * 0.42, height: s.height * 0.18), const Radius.circular(5));
    c.drawRRect(book.shift(const Offset(1, 2)), Paint()..color = Colors.black.withValues(alpha: 0.08));
    c.drawRRect(book, Paint()..color = const Color(0xFF5C8DB8));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s.width * 0.38, s.height * 0.72), width: s.width * 0.36, height: s.height * 0.12), const Radius.circular(3)), Paint()..color = const Color(0xFFFFFDF6));
    c.drawLine(Offset(s.width * 0.38, s.height * 0.66), Offset(s.width * 0.38, s.height * 0.78), Paint()..color = const Color(0xFFD8C08A)..strokeWidth = 1);
    // soil/garden mound
    c.drawOval(Rect.fromCenter(center: Offset(s.width * 0.62, s.height * 0.78), width: s.width * 0.5, height: s.height * 0.18), Paint()..color = const Color(0xFF8D6E63).withValues(alpha: 0.55));
    c.drawOval(Rect.fromCenter(center: Offset(s.width * 0.62, s.height * 0.76), width: s.width * 0.44, height: s.height * 0.1), Paint()..color = const Color(0xFF7BC67B).withValues(alpha: 0.55));
    // stem and leaves
    c.drawPath(Path()..moveTo(cx, s.height*0.75)..quadraticBezierTo(cx - s.width*0.02, s.height*0.52, cx + s.width*0.01, s.height*0.38), Paint()..style = PaintingStyle.stroke..strokeWidth = 3.2..strokeCap = StrokeCap.round..color = const Color(0xFF4C9A6A));
    final leaf1 = Path()..moveTo(cx - s.width*0.01, s.height*0.56)..quadraticBezierTo(cx - s.width*0.12, s.height*0.5, cx - s.width*0.06, s.height*0.62)..close();
    final leaf2 = Path()..moveTo(cx + s.width*0.01, s.height*0.48)..quadraticBezierTo(cx + s.width*0.12, s.height*0.42, cx + s.width*0.07, s.height*0.54)..close();
    c.drawPath(leaf1, Paint()..color = const Color(0xFF66BB6A));
    c.drawPath(leaf2, Paint()..color = const Color(0xFF81C784));
    // flower with word tag
    final fC = Offset(cx + s.width*0.01, s.height*0.3);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      c.drawCircle(Offset(fC.dx + math.cos(a)*s.width*0.055, fC.dy + math.sin(a)*s.width*0.055), s.shortestSide*0.045, Paint()..color = [const Color(0xFFFF8A80), const Color(0xFFFFCC80), const Color(0xFFCE93D8)][i % 3].withValues(alpha: 0.95));
    }
    c.drawCircle(fC, s.shortestSide*0.04, Paint()..color = const Color(0xFFFFD54F));
    c.drawCircle(fC, s.shortestSide*0.04, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0xFFE0A800));
    c.drawCircle(fC.translate(-s.width*0.012, -s.height*0.012), s.shortestSide*0.012, Paint()..color = Colors.white.withValues(alpha: 0.6));
    _star(c, Offset(s.width*0.82, s.height*0.26), s.shortestSide*0.045, QTalesColors.goldBright);
  }

  // 6. Sentence Builder: colorful word blocks arranged into a sentence
  void _tiles(Canvas c, Size s) {
    final y = s.height * 0.38;
    final widths = [0.16, 0.2, 0.15, 0.17];
    final xs = [0.19, 0.4, 0.6, 0.79];
    final cols = [const Color(0xFF81D4FA), const Color(0xFFFFE082), const Color(0xFFA5D6A7), const Color(0xFFFFAB91)];
    final strokes = [const Color(0xFF4FC3F7), const Color(0xFFFFCA28), const Color(0xFF66BB6A), const Color(0xFFFF8A65)];
    for (var i = 0; i < widths.length; i++) {
      final rr = _rr(Offset(s.width * xs[i], y), s.width * widths[i], s.height * 0.22, 6);
      c.drawRRect(rr.shift(const Offset(1.5, 2.5)), Paint()..color = Colors.black.withValues(alpha: 0.1));
      c.drawRRect(rr, Paint()..color = cols[i]);
      c.drawRRect(rr, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = strokes[i]);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s.width * xs[i], y), width: s.width * widths[i] * 0.55, height: s.height * 0.045), const Radius.circular(2.5)), Paint()..color = Colors.white.withValues(alpha: 0.85));
    }
    // arrow showing arrangement
    c.drawPath(Path()..moveTo(s.width*0.27, y + s.height*0.14)..quadraticBezierTo(s.width*0.32, y + s.height*0.22, s.width*0.34, y + s.height*0.14), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = QTalesColors.goldDeep.withValues(alpha: 0.7));
    // sentence strip/slots
    final strip = RRect.fromRectAndRadius(Rect.fromLTWH(s.width * 0.1, s.height * 0.62, s.width * 0.8, s.height * 0.2), const Radius.circular(8));
    c.drawRRect(strip, Paint()..color = Colors.white.withValues(alpha: 0.85));
    c.drawRRect(strip, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = QTalesColors.primary.withValues(alpha: 0.35));
    for (var i = 0; i < 4; i++) {
      final sx = s.width * (0.22 + i * 0.19);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(sx, s.height * 0.72), width: s.width * 0.13, height: s.height * 0.04), const Radius.circular(3)), Paint()..color = cols[i].withValues(alpha: 0.45));
    }
    c.drawCircle(Offset(s.width * 0.84, s.height * 0.72), s.shortestSide * 0.022, Paint()..color = QTalesColors.primary.withValues(alpha: 0.7));
  }

  // 7. Barangay Mission Board: community mission board with house and people
  void _missions(Canvas c, Size s) {
    // wooden board
    final frame = RRect.fromRectAndRadius(Rect.fromLTWH(s.width * 0.14, s.height * 0.16, s.width * 0.72, s.height * 0.6), const Radius.circular(8));
    c.drawRRect(frame.shift(const Offset(1.5, 2)), Paint()..color = Colors.black.withValues(alpha: 0.08));
    c.drawRRect(frame, Paint()..shader = const LinearGradient(colors: [Color(0xFFE6CFA3), Color(0xFFD7B57A)]).createShader(frame.outerRect));
    c.drawRRect(frame, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..color = const Color(0xFF9C6B3B).withValues(alpha: 0.7));
    // mission notes
    final notes = [
      (Offset(s.width * 0.32, s.height * 0.34), const Color(0xFFFFF3B0)),
      (Offset(s.width * 0.52, s.height * 0.33), const Color(0xFFDCEBFF)),
      (Offset(s.width * 0.68, s.height * 0.38), const Color(0xFFDDF3DD)),
    ];
    for (final n in notes) {
      final note = _rr(n.$1, s.width * 0.16, s.height * 0.14, 3);
      c.drawRRect(note, Paint()..color = n.$2);
      c.drawRRect(note, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = QTalesColors.borderStrong.withValues(alpha: 0.6));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: n.$1.translate(0, -s.height*0.015), width: s.width*0.09, height: s.height*0.015), const Radius.circular(2)), Paint()..color = QTalesColors.inkMuted.withValues(alpha: 0.25));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: n.$1.translate(-s.width*0.01, s.height*0.015), width: s.width*0.07, height: s.height*0.015), const Radius.circular(2)), Paint()..color = QTalesColors.inkMuted.withValues(alpha: 0.2));
    }
    c.drawCircle(Offset(s.width * 0.32, s.height * 0.27), s.shortestSide * 0.022, Paint()..color = QTalesColors.danger.withValues(alpha: 0.85));
    c.drawCircle(Offset(s.width * 0.52, s.height * 0.26), s.shortestSide * 0.022, Paint()..color = QTalesColors.primary.withValues(alpha: 0.85));
    // house and people at bottom of board
    final hx = s.width * 0.3, hy = s.height * 0.58;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(hx, hy + s.height*0.04), width: s.width*0.14, height: s.height*0.1), const Radius.circular(2)), Paint()..color = const Color(0xFFFFE0B2));
    c.drawPath(Path()..moveTo(hx-s.width*0.085, hy)..lineTo(hx, hy-s.height*0.09)..lineTo(hx+s.width*0.085, hy)..close(), Paint()..color = const Color(0xFFE57373));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(hx, hy + s.height*0.06), width: s.width*0.035, height: s.height*0.05), const Radius.circular(1.5)), Paint()..color = const Color(0xFF8D6E63));
    // people
    for (var i = 0; i < 2; i++) {
      final px = s.width * (0.56 + i * 0.12), py = s.height * 0.58;
      c.drawCircle(Offset(px, py - s.height*0.01), s.shortestSide*0.03, Paint()..color = const Color(0xFFF2C9A0));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(px, py + s.height*0.045), width: s.width*0.055, height: s.height*0.06), Radius.circular(s.width*0.02)), Paint()..color = [const Color(0xFF64B5F6), const Color(0xFF81C784)][i]);
    }
  }

  // Reading Hunt: clue card and magnifying glass over illustrated objects
  void _readingHunt(Canvas c, Size s) {
    // clue card
    final card = _rr(Offset(s.width * 0.34, s.height * 0.52), s.width * 0.42, s.height * 0.52, 7);
    c.drawRRect(card.shift(const Offset(1.5, 2)), Paint()..color = QTalesColors.primaryDeep.withValues(alpha: 0.10));
    c.drawRRect(card, Paint()..color = QTalesColors.cream.withValues(alpha: 0.98));
    c.drawRRect(card, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = QTalesColors.borderStrong);
    for (var i = 0; i < 3; i++) {
      final y = s.height * (0.38 + i * 0.09);
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(s.width * 0.2, y, s.width * (0.22 - i * 0.03), s.height * 0.035), const Radius.circular(2)),
        Paint()..color = QTalesColors.primary.withValues(alpha: 0.22 + (2 - i) * 0.06),
      );
    }
    // small answer tokens (story objects as colorful chips)
    final chips = [
      (Offset(s.width * 0.68, s.height * 0.36), QTalesColors.goldSoft, QTalesColors.goldDeep),
      (Offset(s.width * 0.78, s.height * 0.58), QTalesColors.secondarySoft, QTalesColors.secondary),
      (Offset(s.width * 0.64, s.height * 0.74), QTalesColors.primarySoft, QTalesColors.primary),
    ];
    for (final chip in chips) {
      c.drawRRect(_rr(chip.$1, s.width * 0.18, s.height * 0.16, 5), Paint()..color = Colors.white.withValues(alpha: 0.95));
      c.drawRRect(_rr(chip.$1, s.width * 0.18, s.height * 0.16, 5), Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = chip.$3.withValues(alpha: 0.35));
      c.drawCircle(chip.$1.translate(-s.width * 0.03, 0), s.shortestSide * 0.045, Paint()..color = chip.$2);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: chip.$1.translate(s.width * 0.018, 0), width: s.width * 0.055, height: s.height * 0.02), const Radius.circular(2)), Paint()..color = chip.$3.withValues(alpha: 0.45));
    }
    // magnifying glass
    final glassC = Offset(s.width * 0.52, s.height * 0.43);
    final gr = s.shortestSide * 0.17;
    c.drawCircle(glassC, gr, Paint()..color = const Color(0xFFBEE7FA).withValues(alpha: 0.85));
    c.drawCircle(glassC, gr, Paint()..style = PaintingStyle.stroke..strokeWidth = 3.2..color = QTalesColors.goldDeep);
    c.drawCircle(glassC.translate(-gr * 0.28, -gr * 0.28), gr * 0.28, Paint()..color = Colors.white.withValues(alpha: 0.55));
    c.drawLine(glassC.translate(gr * 0.7, gr * 0.7), glassC.translate(gr * 1.25, gr * 1.25), Paint()..color = const Color(0xFF8B5A2B)..strokeWidth = 4.2..strokeCap = StrokeCap.round);
    c.drawLine(glassC.translate(gr * 0.78, gr * 0.78), glassC.translate(gr * 1.18, gr * 1.18), Paint()..color = const Color(0xFFB77746)..strokeWidth = 2.0..strokeCap = StrokeCap.round);
    _star(c, Offset(s.width * 0.18, s.height * 0.24), s.shortestSide * 0.06, QTalesColors.goldBright);
  }

  // 8. Story Treasure Quest: treasure chest, map, and golden key
  void _treasure(Canvas c, Size s) {
    // map scroll
    final map = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s.width * 0.3, s.height * 0.48), width: s.width * 0.34, height: s.height * 0.42), const Radius.circular(6));
    c.drawRRect(map.shift(const Offset(1.5, 2)), Paint()..color = Colors.black.withValues(alpha: 0.08));
    c.drawRRect(map, Paint()..color = const Color(0xFFF6E7C1));
    c.drawRRect(map, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0xFFD2B06A));
    c.drawPath(Path()..moveTo(s.width*0.18, s.height*0.62)..quadraticBezierTo(s.width*0.26, s.height*0.48, s.width*0.34, s.height*0.52)..quadraticBezierTo(s.width*0.4, s.height*0.56, s.width*0.42, s.height*0.38), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..strokeCap = StrokeCap.round..color = const Color(0xFFD97A3A).withValues(alpha: 0.85));
    c.drawCircle(Offset(s.width*0.18, s.height*0.62), s.shortestSide*0.025, Paint()..color = QTalesColors.primary);
    _star(c, Offset(s.width*0.42, s.height*0.36), s.shortestSide*0.035, QTalesColors.goldDeep);
    // treasure chest
    final chestC = Offset(s.width * 0.7, s.height * 0.62);
    final base = RRect.fromRectAndRadius(Rect.fromCenter(center: chestC.translate(0, s.height*0.03), width: s.width * 0.28, height: s.height * 0.2), const Radius.circular(5));
    final lid = RRect.fromRectAndRadius(Rect.fromCenter(center: chestC.translate(0, -s.height*0.05), width: s.width * 0.28, height: s.height * 0.1), const Radius.circular(5));
    c.drawRRect(base.shift(const Offset(1.5, 2)), Paint()..color = Colors.black.withValues(alpha: 0.1));
    c.drawRRect(base, Paint()..shader = const LinearGradient(colors: [Color(0xFFB77746), Color(0xFF8B5A2B)]).createShader(base.outerRect));
    c.drawRRect(lid, Paint()..shader = const LinearGradient(colors: [Color(0xFFC9894E), Color(0xFFA86832)]).createShader(lid.outerRect));
    c.drawRRect(base, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = const Color(0xFF6E4320));
    c.drawRRect(lid, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = const Color(0xFF6E4320));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: chestC.translate(0, -s.height*0.005), width: s.width*0.04, height: s.height*0.05), const Radius.circular(2)), Paint()..color = QTalesColors.goldBright);
    c.drawCircle(chestC.translate(0, -s.height*0.005), s.shortestSide*0.012, Paint()..color = const Color(0xFF8A5A1E));
    // golden key
    c.save();
    c.translate(s.width * 0.72, s.height * 0.3);
    c.rotate(-0.6);
    c.drawCircle(const Offset(0, 0), s.shortestSide*0.045, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = QTalesColors.goldDeep);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s.shortestSide*0.09, 0), width: s.shortestSide*0.14, height: s.shortestSide*0.03), const Radius.circular(2)), Paint()..color = QTalesColors.goldDeep);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s.shortestSide*0.14, s.shortestSide*0.025), width: s.shortestSide*0.03, height: s.shortestSide*0.05), const Radius.circular(1.5)), Paint()..color = QTalesColors.goldDeep);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s.shortestSide*0.11, s.shortestSide*0.022), width: s.shortestSide*0.03, height: s.shortestSide*0.04), const Radius.circular(1.5)), Paint()..color = QTalesColors.goldDeep);
    c.restore();
    _star(c, Offset(s.width*0.82, s.height*0.2), s.shortestSide*0.045, QTalesColors.goldBright);
    _star(c, Offset(s.width*0.58, s.height*0.24), s.shortestSide*0.03, const Color(0xFFFFF3B0));
  }

  // Story Match: two illustrated story cards connected by a matching line
  void _storyMatchThumb(Canvas c, Size s) {
    RRect card(Offset ctr, double w, double h, Color fill, Color border) {
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: ctr, width: w, height: h), const Radius.circular(7));
      c.drawRRect(r.shift(const Offset(1.5, 2)), Paint()..color = Colors.black.withValues(alpha: 0.08));
      c.drawRRect(r, Paint()..color = fill);
      c.drawRRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = border);
      return r;
    }
    final left = Offset(s.width * 0.28, s.height * 0.5);
    final right = Offset(s.width * 0.72, s.height * 0.5);
    card(left, s.width * 0.3, s.height * 0.44, const Color(0xFFFFFDF6), const Color(0xFFBFA6E8));
    card(right, s.width * 0.3, s.height * 0.44, const Color(0xFFEAF6FF), const Color(0xFF9EC5E8));
    // mini illustrations on cards
    c.drawCircle(left.translate(-s.width*0.04, -s.height*0.05), s.shortestSide*0.03, Paint()..color = const Color(0xFFF2C9A0));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: left.translate(0.02*s.width, s.height*0.04), width: s.width*0.12, height: s.height*0.03), const Radius.circular(2)), Paint()..color = const Color(0xFFCE93D8).withValues(alpha: 0.5));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: left.translate(0, s.height*0.1), width: s.width*0.14, height: s.height*0.03), const Radius.circular(2)), Paint()..color = const Color(0xFFCE93D8).withValues(alpha: 0.35));
    c.drawCircle(right.translate(0, -s.height*0.04), s.shortestSide*0.045, Paint()..color = const Color(0xFFFFD54F).withValues(alpha: 0.35));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: right.translate(0, s.height*0.04), width: s.width*0.14, height: s.height*0.03), const Radius.circular(2)), Paint()..color = const Color(0xFF64B5F6).withValues(alpha: 0.45));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: right.translate(-s.width*0.01, s.height*0.1), width: s.width*0.12, height: s.height*0.03), const Radius.circular(2)), Paint()..color = const Color(0xFF64B5F6).withValues(alpha: 0.35));
    // connecting line
    final p1 = Offset(s.width * 0.43, s.height * 0.5);
    final p2 = Offset(s.width * 0.57, s.height * 0.5);
    c.drawLine(p1, p2, Paint()..color = QTalesColors.goldDeep..strokeWidth = 3..strokeCap = StrokeCap.round);
    c.drawCircle(Offset((p1.dx+p2.dx)/2, p1.dy), 5, Paint()..color = QTalesColors.goldBright);
    c.drawCircle(Offset((p1.dx+p2.dx)/2, p1.dy), 5, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = QTalesColors.goldDeep);
  }

  // Word Quest: magical book, letters, or word treasure
  void _wordQuestThumb(Canvas c, Size s) {
    final cx = s.width * 0.46, cy = s.height * 0.56;
    // magical book
    final book = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy), width: s.width * 0.46, height: s.height * 0.36), const Radius.circular(6));
    c.drawRRect(book.shift(const Offset(1.5, 2)), Paint()..color = Colors.black.withValues(alpha: 0.08));
    c.drawRRect(book, Paint()..shader = const LinearGradient(colors: [Color(0xFF6A8FE8), Color(0xFF4A6FC4)]).createShader(book.outerRect));
    c.drawRRect(book, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = const Color(0xFF3558A8));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy), width: s.width*0.38, height: s.height*0.28), const Radius.circular(4)), Paint()..color = const Color(0xFFFFFDF6));
    c.drawLine(Offset(cx, cy - s.height*0.14), Offset(cx, cy + s.height*0.14), Paint()..color = const Color(0xFFD8C08A)..strokeWidth = 1);
    // floating letters
    void letter(Offset o, Color col) { c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: s.width*0.08, height: s.height*0.08), const Radius.circular(3)), Paint()..color = col); c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: s.width*0.04, height: s.height*0.035), const Radius.circular(1.5)), Paint()..color = Colors.white.withValues(alpha: 0.9)); }
    letter(Offset(s.width*0.72, s.height*0.3), const Color(0xFFFFD54F));
    letter(Offset(s.width*0.78, s.height*0.48), const Color(0xFFFF8A65));
    letter(Offset(s.width*0.68, s.height*0.18), const Color(0xFF81C784));
    _star(c, Offset(s.width*0.28, s.height*0.24), s.shortestSide*0.05, const Color(0xFFFFF176));
    _star(c, Offset(s.width*0.58, s.height*0.18), s.shortestSide*0.035, const Color(0xFFFFD54F));
    // treasure sparkle
    c.drawCircle(Offset(s.width*0.22, s.height*0.42), s.shortestSide*0.04, Paint()..color = const Color(0xFFFFD54F).withValues(alpha: 0.9));
  }

  // Build The Story: illustrated story panels or puzzle pieces arranged in sequence
  void _buildStoryThumb(Canvas c, Size s) {
    final ys = [0.48, 0.42, 0.48];
    final cols = [const Color(0xFFDCEBFF), const Color(0xFFFFEAB8), const Color(0xFFDDF3DD)];
    for (var i = 0; i < 3; i++) {
      final dx = s.width * (0.22 + i * 0.28);
      final dy = s.height * ys[i];
      final panel = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(dx, dy), width: s.width*0.22, height: s.height*0.38), const Radius.circular(5));
      c.drawRRect(panel.shift(const Offset(1.5, 2)), Paint()..color = Colors.black.withValues(alpha: 0.08));
      c.drawRRect(panel, Paint()..color = cols[i]);
      c.drawRRect(panel, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = QTalesColors.borderStrong);
      // puzzle tab
      if (i < 2) c.drawCircle(Offset(dx + s.width*0.11, dy), s.shortestSide*0.03, Paint()..color = cols[i+1]);
      // mini scene
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(dx, dy - s.height*0.05), width: s.width*0.12, height: s.height*0.08), const Radius.circular(3)), Paint()..color = Colors.white.withValues(alpha: 0.7));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(dx, dy + s.height*0.06), width: s.width*0.14, height: s.height*0.025), const Radius.circular(2)), Paint()..color = QTalesColors.primary.withValues(alpha: 0.35));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(dx - s.width*0.015, dy + s.height*0.11), width: s.width*0.11, height: s.height*0.025), const Radius.circular(2)), Paint()..color = QTalesColors.primary.withValues(alpha: 0.25));
    }
    // arrow indicating sequence
    c.drawPath(Path()..moveTo(s.width*0.36, s.height*0.74)..lineTo(s.width*0.64, s.height*0.74), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..strokeCap = StrokeCap.round..color = QTalesColors.goldDeep);
    c.drawPath(Path()..moveTo(s.width*0.61, s.height*0.71)..lineTo(s.width*0.65, s.height*0.74)..lineTo(s.width*0.61, s.height*0.77), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeJoin = StrokeJoin.round..strokeCap = StrokeCap.round..color = QTalesColors.goldDeep);
  }

  // Adventure Maze: colorful maze with character finding the path
  void _adventureMazeThumb(Canvas c, Size s) {
    final l = s.width*0.16, t = s.height*0.18, w = s.width*0.68, h = s.height*0.64;
    final panel = RRect.fromRectAndRadius(Rect.fromLTWH(l, t, w, h), const Radius.circular(8));
    c.drawRRect(panel, Paint()..color = const Color(0xFFEFFBF0));
    c.drawRRect(panel, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = const Color(0xFF9BCB9A));
    final wall = Paint()..color = const Color(0xFF7A9E7E)..strokeWidth = 3.2..strokeCap = StrokeCap.round;
    // maze walls
    c.drawLine(Offset(l + w*0.35, t), Offset(l + w*0.35, t + h*0.45), wall);
    c.drawLine(Offset(l + w*0.35, t + h*0.45), Offset(l + w*0.65, t + h*0.45), wall);
    c.drawLine(Offset(l + w*0.65, t + h*0.2), Offset(l + w*0.65, t + h*0.45), wall);
    c.drawLine(Offset(l, t + h*0.65), Offset(l + w*0.5, t + h*0.65), wall);
    c.drawLine(Offset(l + w*0.5, t + h*0.65), Offset(l + w*0.5, t + h*0.85), wall);
    // path
    final path = Path()..moveTo(l + w*0.15, t + h*0.85)..lineTo(l + w*0.15, t + h*0.3)..lineTo(l + w*0.5, t + h*0.3)..lineTo(l + w*0.5, t + h*0.55)..lineTo(l + w*0.82, t + h*0.55)..lineTo(l + w*0.82, t + h*0.18);
    c.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 4.5..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = const Color(0xFFFFD54F).withValues(alpha: 0.55));
    c.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = QTalesColors.goldDeep);
    // character at start
    final ch = Offset(l + w*0.15, t + h*0.82);
    c.drawCircle(ch.translate(0,-6), 5, Paint()..color = const Color(0xFFF2C9A0));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: ch.translate(0,2), width: 9, height: 10), const Radius.circular(3)), Paint()..color = const Color(0xFF64B5F6));
    // goal
    _star(c, Offset(l + w*0.82, t + h*0.15), s.shortestSide*0.055, QTalesColors.goldBright);
  }

  // Story Path: winding illustrated path with story landmarks
  void _storyPathThumb(Canvas c, Size s) {
    final path = Path()..moveTo(s.width*0.12, s.height*0.78)..quadraticBezierTo(s.width*0.3, s.height*0.55, s.width*0.45, s.height*0.6)..quadraticBezierTo(s.width*0.62, s.height*0.66, s.width*0.72, s.height*0.38)..quadraticBezierTo(s.width*0.78, s.height*0.22, s.width*0.88, s.height*0.24);
    c.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 10..strokeCap = StrokeCap.round..color = const Color(0xFFFFE4CC));
    c.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 3.5..strokeCap = StrokeCap.round..color = const Color(0xFFF0B47A));
    for (var t in [0.0, 0.35, 0.68, 1.0]) {
      final m = path.computeMetrics().first;
      final pos = m.getTangentForOffset(m.length * t)!.position;
      c.drawCircle(pos, s.shortestSide*0.045, Paint()..color = Colors.white);
      c.drawCircle(pos, s.shortestSide*0.045, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = QTalesColors.primary.withValues(alpha: 0.6));
    }
    // landmarks
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s.width*0.22, s.height*0.6), width: s.width*0.08, height: s.height*0.08), const Radius.circular(2)), Paint()..color = const Color(0xFFFFCC80)); // house
    c.drawCircle(Offset(s.width*0.52, s.height*0.42), s.shortestSide*0.05, Paint()..color = const Color(0xFF81C784)); // tree
    _star(c, Offset(s.width*0.84, s.height*0.2), s.shortestSide*0.055, QTalesColors.goldBright);
  }

  // Clue Collector: detective-style magnifying glass collecting clues
  void _clueCollectorThumb(Canvas c, Size s) {
    // clue cards
    final cards = [Offset(s.width*0.24, s.height*0.34), Offset(s.width*0.38, s.height*0.28), Offset(s.width*0.26, s.height*0.56)];
    for (var i = 0; i < cards.length; i++) {
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: cards[i], width: s.width*0.2, height: s.height*0.22), const Radius.circular(5));
      c.drawRRect(r.shift(const Offset(1.5,2)), Paint()..color = Colors.black.withValues(alpha: 0.08));
      c.drawRRect(r, Paint()..color = [const Color(0xFFFFF8E8), const Color(0xFFEAF6FF), const Color(0xFFF1FBF1)][i]);
      c.drawRRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = [const Color(0xFFE7C76A), const Color(0xFF9EC5E8), const Color(0xFF9BCB9A)][i]);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: cards[i].translate(0, -s.height*0.03), width: s.width*0.1, height: s.height*0.02), const Radius.circular(2)), Paint()..color = QTalesColors.inkMuted.withValues(alpha: 0.3));
      c.drawCircle(cards[i].translate(0, s.height*0.03), s.shortestSide*0.025, Paint()..color = QTalesColors.goldDeep.withValues(alpha: 0.8));
    }
    // detective magnifying glass
    final gC = Offset(s.width * 0.68, s.height * 0.56);
    final gr = s.shortestSide * 0.19;
    c.drawCircle(gC, gr, Paint()..color = const Color(0xFFBEE7FA).withValues(alpha: 0.78));
    c.drawCircle(gC, gr, Paint()..style = PaintingStyle.stroke..strokeWidth = 4.0..color = const Color(0xFF5D4037));
    c.drawCircle(gC.translate(-gr*0.28,-gr*0.28), gr*0.24, Paint()..color = Colors.white.withValues(alpha: 0.55));
    c.drawLine(gC.translate(gr*0.72, gr*0.72), gC.translate(gr*1.35, gr*1.35), Paint()..color = const Color(0xFF5D4037)..strokeWidth = 5.2..strokeCap = StrokeCap.round);
    c.drawLine(gC.translate(gr*0.8, gr*0.8), gC.translate(gr*1.25, gr*1.25), Paint()..color = const Color(0xFF8D6E63)..strokeWidth = 2.4..strokeCap = StrokeCap.round);
    _star(c, Offset(s.width*0.82, s.height*0.22), s.shortestSide*0.045, QTalesColors.goldBright);
  }

  // Story Maker: open storybook with colorful characters and creative elements
  void _storyMakerThumb(Canvas c, Size s) {
    final cx = s.width*0.5, cy = s.height*0.56;
    // open book
    final left = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx - s.width*0.17, cy), width: s.width*0.34, height: s.height*0.42), const Radius.circular(6));
    final right = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx + s.width*0.17, cy), width: s.width*0.34, height: s.height*0.42), const Radius.circular(6));
    c.drawRRect(left.shift(const Offset(1,2)), Paint()..color = Colors.black.withValues(alpha: 0.08));
    c.drawRRect(right.shift(const Offset(1,2)), Paint()..color = Colors.black.withValues(alpha: 0.08));
    c.drawRRect(left, Paint()..color = const Color(0xFFFFFDF6));
    c.drawRRect(right, Paint()..color = const Color(0xFFFFFDF6));
    c.drawRRect(left, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0xFFD8C08A));
    c.drawRRect(right, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0xFFD8C08A));
    // characters and elements on pages
    c.drawCircle(Offset(cx - s.width*0.2, cy - s.height*0.04), s.shortestSide*0.04, Paint()..color = const Color(0xFFF2C9A0));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx - s.width*0.2, cy + s.height*0.05), width: s.width*0.07, height: s.height*0.08), const Radius.circular(3)), Paint()..color = const Color(0xFF64B5F6));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx - s.width*0.1, cy + s.height*0.02), width: s.width*0.1, height: s.height*0.06), const Radius.circular(3)), Paint()..color = const Color(0xFFFFCC80));
    c.drawCircle(Offset(cx + s.width*0.16, cy - s.height*0.05), s.shortestSide*0.045, Paint()..color = const Color(0xFFFFD54F)); // sun
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx + s.width*0.18, cy + s.height*0.08), width: s.width*0.14, height: s.height*0.05), const Radius.circular(3)), Paint()..color = const Color(0xFF81C784));
    _star(c, Offset(s.width*0.18, s.height*0.22), s.shortestSide*0.05, const Color(0xFFFFD54F));
    _star(c, Offset(s.width*0.82, s.height*0.2), s.shortestSide*0.04, const Color(0xFFCE93D8));
    // pencil/creative sparkle
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s.width*0.82, s.height*0.4), width: s.width*0.04, height: s.height*0.16), const Radius.circular(2)), Paint()..color = const Color(0xFFFFB74D));
    c.drawPath(Path()..moveTo(s.width*0.8, s.height*0.48)..lineTo(s.width*0.82, s.height*0.54)..lineTo(s.width*0.84, s.height*0.48)..close(), Paint()..color = const Color(0xFFF2C9A0));
  }

  void _generic(Canvas c, Size s) {
    c.drawCircle(
      Offset(s.width * 0.5, s.height * 0.5),
      s.shortestSide * 0.22,
      Paint()..color = _accent.withValues(alpha: 0.25),
    );
  }

  void _star(Canvas c, Offset o, double r, Color col) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final rr = i.isEven ? r : r * 0.45;
      final p = Offset(o.dx + math.cos(a) * rr, o.dy + math.sin(a) * rr);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    c.drawPath(path, Paint()..color = col);
  }

  void _text(Canvas c, String t, Offset center, double fontSize, Color color,
      FontWeight weight) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _GameThumbPainter old) =>
      old.gameId != gameId || old.banner != banner;
}
