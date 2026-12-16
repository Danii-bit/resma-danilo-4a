import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design/q_tales_tokens.dart';

/// Reward hero - the burst, gold stars and a score medallion on the result
/// screen. The animation runs for a fixed, short time and then stops, so the
/// result screen costs nothing to leave open.
class RewardHero extends StatefulWidget {
  final double score;
  final bool celebrate;
  const RewardHero({super.key, required this.score, this.celebrate = true});

  @override
  State<RewardHero> createState() => _RewardHeroState();
}

class _RewardHeroState extends State<RewardHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: QTalesMotion.reveal,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) {
      // Show the finished picture immediately instead of animating into it.
      _c.value = 1.0;
    } else if (widget.celebrate && !_c.isAnimating && _c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 190,
    width: 220,
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, _) =>
          CustomPaint(painter: _RewardPainter(widget.score, _c.value)),
    ),
  );
}

class _RewardPainter extends CustomPainter {
  final double score;
  final double t;
  _RewardPainter(this.score, this.t);

  // Paints are created once, not once per frame.
  final Paint _burst = Paint()..color = const Color(0xFFFFE08A);
  final Paint _medallionFill = Paint()..color = QTalesColors.card;
  final Paint _medallionEdge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.5
    ..color = QTalesColors.goldBright;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);

    // The burst behind the stars.
    _burst.color = const Color(0xFFFFE08A).withValues(alpha: 0.35);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final r1 = 52 + 18 * t;
      canvas.drawCircle(
        Offset(c.dx + math.cos(a) * r1, c.dy + math.sin(a) * r1 * 0.6),
        3 + 2 * (1 - t),
        _burst,
      );
    }

    // Stars pop in one after another.
    final filled = (score * 5).round().clamp(0, 5);
    for (var i = 0; i < 5; i++) {
      final local = ((t * 2.2) - i * 0.12).clamp(0.0, 1.0);
      final scale = Curves.easeOutBack.transform(local);
      if (scale <= 0) continue;
      final x = c.dx + (i - 2) * 34;
      final y = c.dy - 34;
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale);
      _star(
        canvas,
        Offset.zero,
        13,
        i < filled ? QTalesColors.goldBright : const Color(0xFFD8D2C4),
      );
      canvas.restore();
    }

    // The medallion, with the score written inside it.
    final medal = c.translate(0, 36);
    canvas.drawCircle(
      medal.translate(0, 2),
      27,
      Paint()..color = const Color(0x221E3018),
    );
    canvas.drawCircle(medal, 26, _medallionFill);
    canvas.drawCircle(medal, 26, _medallionEdge);
    final tp = TextPainter(
      text: TextSpan(
        text: '${(score * 100).round()}%',
        style: const TextStyle(
          fontFamily: 'Baloo2',
          fontWeight: FontWeight.w800,
          fontSize: 17,
          color: QTalesColors.goldDeep,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(medal.dx - tp.width / 2, medal.dy - tp.height / 2));

    // Confetti drift.
    final rnd = math.Random(3);
    for (var i = 0; i < 14; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = (rnd.nextDouble() * size.height + t * 40) % size.height;
      canvas.drawCircle(
        Offset(x, y),
        2.5,
        Paint()
          ..color = Color.fromARGB(
            200,
            rnd.nextInt(255),
            rnd.nextInt(200),
            rnd.nextInt(150),
          ),
      );
    }
  }

  void _star(Canvas canvas, Offset c, double r, Color color) {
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
  }

  @override
  bool shouldRepaint(covariant _RewardPainter old) =>
      old.t != t || old.score != score;
}
