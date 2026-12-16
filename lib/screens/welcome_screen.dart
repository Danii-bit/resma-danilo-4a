import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/learning_state.dart';
import '../ui/design/q_tales_tokens.dart';

/// The Q-Tales opening screen: a full-bleed illustrated tropical countryside
/// with the Q-Tales sticker logo, the reading tagline and one golden Start
/// action.
///
/// Everything is painted with [CustomPainter] primitives so the screen stays
/// offline, resolution independent and free of bitmap assets. The scene is
/// built in depth layers - sky, clouds, mountains, fields, village, river,
/// trees, foreground foliage - and the light comes from the upper left, as it
/// does everywhere else in the app.
///
/// Navigation is unchanged:
/// - Start + readers configured -> /stories
/// - Start + not configured     -> /pair
/// - Set Up Readers             -> /pair
class WelcomeScreen extends StatefulWidget {
  final LearningState state;
  const WelcomeScreen({super.key, required this.state});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 14000),
  );
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce != _reduceMotion) {
      _reduceMotion = reduce;
      if (_reduceMotion) {
        _ambient.value = 0.18;
        _ambient.stop();
      } else {
        _ambient.repeat();
      }
    } else if (!_reduceMotion && !_ambient.isAnimating) {
      _ambient.repeat();
    }
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  void _start() {
    final state = widget.state;
    Navigator.pushNamed(context, state.pairReady ? '/stories' : '/pair');
  }

  void _setupReaders() {
    Navigator.pushNamed(context, '/pair');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final state = widget.state;
        return Scaffold(
          body: AnimatedBuilder(
            animation: _ambient,
            builder: (context, _) {
              final phase = _reduceMotion ? 0.18 : _ambient.value;
              return Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: _TropicalWelcomePainter(
                        phase: phase,
                        reduceMotion: _reduceMotion,
                      ),
                    ),
                  ),
                  SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        final h = constraints.maxHeight;
                        final short = h < 680;
                        // The lockup never grows wider than a comfortable
                        // reading column and never taller than the sky it
                        // sits in, so a small phone keeps both the logo and
                        // the Start button fully visible.
                        final logoWidth = math.min(
                          w * (short ? 0.86 : 0.92),
                          math.min(440.0, h * 0.62),
                        );
                        final buttonWidth = math.min(w * 0.82, 340.0);

                        return Stack(
                          children: [
                            Positioned(
                              top: h * (short ? 0.022 : 0.042),
                              left: 12,
                              right: 12,
                              child: Center(
                                child: _BrandLockup(width: logoWidth),
                              ),
                            ),
                            Positioned(
                              left: 22,
                              right: 22,
                              bottom: h * (short ? 0.075 : 0.105),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (state.saveProblem != null)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: _MiniRecovery(state: state),
                                    ),
                                  _StartButton(
                                    onPressed: _start,
                                    width: buttonWidth,
                                    compact: short,
                                  ),
                                  const SizedBox(height: 10),
                                  _SetupReadersButton(
                                    onPressed: _setupReaders,
                                    compact: short,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Branding
// ---------------------------------------------------------------------------

class _BrandLockup extends StatelessWidget {
  final double width;
  const _BrandLockup({required this.width});

  @override
  Widget build(BuildContext context) {
    final taglineSize = (width * 0.049).clamp(12.0, 19.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          image: true,
          label: 'Q-Tales',
          child: CustomPaint(
            size: Size(width, width * 0.66),
            painter: const _LogoPainter(),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Read • Explore • Understand',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Baloo2',
            fontWeight: FontWeight.w800,
            fontSize: taglineSize,
            letterSpacing: 0.2,
            height: 1.2,
            color: const Color(0xFF0D3A63),
            shadows: const [
              Shadow(color: Color(0xE6FFFFFF), blurRadius: 8),
              Shadow(color: Color(0x99FFFFFF), blurRadius: 18),
              Shadow(
                color: Color(0x330B2D4F),
                offset: Offset(0, 1.5),
                blurRadius: 3,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Paints the open-book emblem and the chunky "Q-Tales" wordmark as one
/// sticker: navy outer outline, white keyline, then the colour fill.
class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Book geometry: it sits above the wordmark and overlaps its top a little,
    // the way the reference lockup stacks the two elements.
    final bookW = w * 0.335;
    final bookH = bookW * 0.55;
    final bookBase = h * 0.455;
    canvas.save();
    canvas.translate(w / 2, bookBase);
    canvas.rotate(-0.07);
    canvas.translate(-w / 2, -bookBase);
    _book(canvas, Offset(w / 2, bookBase), bookW, bookH);
    canvas.restore();
    _sparkle(canvas, Offset(w * 0.325, bookBase - bookH * 0.72), w * 0.019);
    _sparkle(canvas, Offset(w * 0.695, bookBase - bookH * 0.55), w * 0.015);
    _sparkle(canvas, Offset(w * 0.285, bookBase - bookH * 0.12), w * 0.010);
    _sparkle(canvas, Offset(w * 0.722, bookBase + bookH * 0.02), w * 0.011);

    // Wordmark. Measure at a fixed size, then scale so the whole lockup,
    // including its outline, always fits the painted box with a margin.
    final probeQ = _measure('Q', 100);
    final probeTales = _measure('-Tales', 100);
    final probeWidth = probeQ.width + probeTales.width * 0.98;
    final targetWidth = w * 0.86;
    final fontSize = math.min(
      w * 0.255,
      100 * targetWidth / probeWidth,
    );
    final q = _measure('Q', fontSize * 1.06);
    final tales = _measure('-Tales', fontSize * 0.86);
    final total = q.width + tales.width * 0.98;

    final wordTop = h - q.height - w * 0.012;
    final left = (w - total) / 2;

    final qRect = Rect.fromLTWH(
      left,
      wordTop,
      q.width,
      q.height,
    );
    final talesRect = Rect.fromLTWH(
      left + q.width * 0.99,
      wordTop + q.height * 0.06,
      tales.width,
      tales.height,
    );

    _stickerText(
      canvas,
      q,
      Offset(qRect.left, qRect.top),
      fontSize,
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0xFFFFF0A6), Color(0xFFFFD34D), Color(0xFFF3A712)],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(qRect),
    );
    _stickerText(
      canvas,
      tales,
      Offset(talesRect.left, talesRect.top),
      fontSize * 0.86,
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0xFFFFFFFF), Color(0xFFDDF3FF), Color(0xFFA9D8F7)],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(talesRect),
    );
  }

  TextPainter _measure(String text, double size) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'Baloo2',
        fontWeight: FontWeight.w800,
        fontSize: size,
        height: 1.0,
        letterSpacing: -size * 0.012,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  void _stickerText(
    Canvas canvas,
    TextPainter painter,
    Offset at,
    double fontSize,
    Shader fill,
  ) {
    TextStyle style(Paint paint) => TextStyle(
      fontFamily: 'Baloo2',
      fontWeight: FontWeight.w800,
      fontSize: painter.text!.style!.fontSize,
      height: 1.0,
      letterSpacing: painter.text!.style!.letterSpacing,
      foreground: paint,
    );

    TextPainter withPaint(Paint paint) => TextPainter(
      text: TextSpan(
        text: (painter.text! as TextSpan).text,
        style: style(paint),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    // Soft drop shadow.
    withPaint(
      Paint()
        ..color = const Color(0x420B2D4F)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, fontSize * 0.055),
    ).paint(canvas, at.translate(0, fontSize * 0.055));

    // Dark outer outline, then the white keyline.
    withPaint(
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = fontSize * 0.155
        ..color = const Color(0xFF123A5F),
    ).paint(canvas, at);
    withPaint(
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = fontSize * 0.075
        ..color = const Color(0xFFFFFFFF),
    ).paint(canvas, at);
    withPaint(Paint()..shader = fill).paint(canvas, at);
  }

  void _book(Canvas canvas, Offset c, double bw, double bh) {
    final left = c.dx - bw * 0.5;
    final right = c.dx + bw * 0.5;
    final top = c.dy - bh * 0.55;
    final bottom = c.dy + bh * 0.30;

    // Ground shadow.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx, bottom + bh * 0.06),
        width: bw * 0.86,
        height: bh * 0.16,
      ),
      Paint()..color = const Color(0x1A0B2D4F),
    );

    // Cover, slightly larger than the pages.
    final cover = Path()
      ..moveTo(c.dx, top - bh * 0.02)
      ..cubicTo(
        c.dx - bw * 0.22,
        top - bh * 0.30,
        left + bw * 0.06,
        top - bh * 0.22,
        left,
        top + bh * 0.06,
      )
      ..quadraticBezierTo(
        left + bw * 0.02,
        bottom - bh * 0.02,
        left + bw * 0.10,
        bottom + bh * 0.04,
      )
      ..quadraticBezierTo(
        c.dx - bw * 0.22,
        bottom + bh * 0.16,
        c.dx,
        bottom,
      )
      ..quadraticBezierTo(
        c.dx + bw * 0.22,
        bottom + bh * 0.16,
        right - bw * 0.10,
        bottom + bh * 0.04,
      )
      ..quadraticBezierTo(
        right - bw * 0.02,
        bottom - bh * 0.02,
        right,
        top + bh * 0.06,
      )
      ..cubicTo(
        right - bw * 0.06,
        top - bh * 0.22,
        c.dx + bw * 0.22,
        top - bh * 0.30,
        c.dx,
        top - bh * 0.02,
      )
      ..close();
    canvas.drawPath(cover, Paint()..color = const Color(0xFFC98B2E));
    canvas.drawPath(
      cover,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.6, bw * 0.012)
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF123A5F),
    );

    // Left and right pages.
    final leftPage = Path()
      ..moveTo(c.dx, top + bh * 0.06)
      ..cubicTo(
        c.dx - bw * 0.20,
        top - bh * 0.18,
        left + bw * 0.13,
        top - bh * 0.10,
        left + bw * 0.075,
        top + bh * 0.12,
      )
      ..quadraticBezierTo(
        left + bw * 0.085,
        bottom - bh * 0.02,
        left + bw * 0.14,
        bottom + bh * 0.02,
      )
      ..quadraticBezierTo(
        c.dx - bw * 0.24,
        bottom + bh * 0.14,
        c.dx,
        bottom - bh * 0.02,
      )
      ..close();
    final rightPage = Path()
      ..moveTo(c.dx, top + bh * 0.06)
      ..cubicTo(
        c.dx + bw * 0.20,
        top - bh * 0.18,
        right - bw * 0.13,
        top - bh * 0.10,
        right - bw * 0.075,
        top + bh * 0.12,
      )
      ..quadraticBezierTo(
        right - bw * 0.085,
        bottom - bh * 0.02,
        right - bw * 0.14,
        bottom + bh * 0.02,
      )
      ..quadraticBezierTo(
        c.dx + bw * 0.24,
        bottom + bh * 0.14,
        c.dx,
        bottom - bh * 0.02,
      )
      ..close();

    final pagePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFFFF), Color(0xFFFFF8E4), Color(0xFFF4E4B8)],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTRB(left, top, right, bottom));
    final pageOutline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.3, bw * 0.010)
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF2A4A6A);
    for (final page in [leftPage, rightPage]) {
      canvas.drawPath(page, pagePaint);
      canvas.drawPath(page, pageOutline);
    }

    // Ruled lines, following each page's tilt.
    final linePaint = Paint()
      ..color = const Color(0xFFC9B583).withValues(alpha: 0.85)
      ..strokeWidth = math.max(1.0, bw * 0.008)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final t = i / 3.0;
      canvas.drawLine(
        Offset(
          c.dx - bw * 0.33 + bw * 0.02,
          top + bh * (0.18 + t * 0.30),
        ),
        Offset(
          c.dx - bw * 0.10,
          top + bh * (0.13 + t * 0.30),
        ),
        linePaint,
      );
      canvas.drawLine(
        Offset(
          c.dx + bw * 0.10,
          top + bh * (0.13 + t * 0.30),
        ),
        Offset(
          c.dx + bw * 0.33 - bw * 0.02,
          top + bh * (0.18 + t * 0.30),
        ),
        linePaint,
      );
    }

    // Spine highlight.
    canvas.drawLine(
      Offset(c.dx, top + bh * 0.08),
      Offset(c.dx, bottom - bh * 0.02),
      Paint()
        ..color = const Color(0xFFB89A63).withValues(alpha: 0.7)
        ..strokeWidth = math.max(1.0, bw * 0.007),
    );
  }

  void _sparkle(Canvas canvas, Offset c, double r) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * 0.22, c.dy - r * 0.22, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * 0.22, c.dy + r * 0.22, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * 0.22, c.dy + r * 0.22, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * 0.22, c.dy - r * 0.22, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFE07A));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, r * 0.16)
        ..color = const Color(0xFFE8A81B),
    );
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Actions
// ---------------------------------------------------------------------------

class _StartButton extends StatefulWidget {
  final VoidCallback onPressed;
  final double width;
  final bool compact;
  const _StartButton({
    required this.onPressed,
    required this.width,
    required this.compact,
  });

  @override
  State<_StartButton> createState() => _StartButtonState();
}

class _StartButtonState extends State<_StartButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final height = widget.compact ? 60.0 : 68.0;
    return Semantics(
      button: true,
      label: 'Start',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _down ? 0.972 : 1.0,
          duration: const Duration(milliseconds: 90),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            height: height,
            width: widget.width,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _down
                    ? const [
                        Color(0xFFF6C33C),
                        Color(0xFFE9A81C),
                        Color(0xFFC98510),
                      ]
                    : const [
                        Color(0xFFFFE071),
                        Color(0xFFFFC93C),
                        Color(0xFFE8A114),
                      ],
                stops: const [0.0, 0.55, 1.0],
              ),
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(
                color: const Color(0xFFC98A0E),
                width: 2.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6B4A08).withValues(alpha: 0.45),
                  blurRadius: _down ? 8 : 18,
                  offset: Offset(0, _down ? 4 : 10),
                ),
                BoxShadow(
                  color: const Color(0xFFFFF2B0).withValues(alpha: 0.55),
                  blurRadius: 2,
                  offset: const Offset(0, -1),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Glossy top highlight.
                Positioned(
                  left: 26,
                  right: 26,
                  top: 6,
                  child: Container(
                    height: height * 0.28,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(height),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.55),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Text(
                  'Start',
                  style: TextStyle(
                    fontFamily: 'Baloo2',
                    fontWeight: FontWeight.w800,
                    fontSize: widget.compact ? 28 : 31,
                    height: 1.0,
                    letterSpacing: 0.2,
                    color: const Color(0xFF17395C),
                    shadows: const [
                      Shadow(
                        color: Color(0x66FFFFFF),
                        offset: Offset(0, -1),
                        blurRadius: 1,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SetupReadersButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool compact;
  const _SetupReadersButton({
    required this.onPressed,
    required this.compact,
  });

  @override
  State<_SetupReadersButton> createState() => _SetupReadersButtonState();
}

class _SetupReadersButtonState extends State<_SetupReadersButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Set Up Readers',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onPressed,
        child: AnimatedOpacity(
          opacity: _down ? 0.75 : 1.0,
          duration: const Duration(milliseconds: 90),
          child: Container(
            height: widget.compact ? 40 : 44,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: const Color(0xFF0E3A66).withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(QTalesRadius.pill),
              border: Border.all(color: const Color(0x88FFFFFF), width: 1.4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x330B2D4F),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.group_add_rounded,
                  color: Colors.white,
                  size: 17,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    'Set Up Readers',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: QTalesType.button.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: widget.compact ? 13.5 : 14.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The illustrated world
// ---------------------------------------------------------------------------

/// A full-bleed tropical countryside: bright sky, soft clouds, low green
/// mountains, a village on the river flats, palms and banana plants, and a
/// winding blue river that carries the eye down to the Start button.
class _TropicalWelcomePainter extends CustomPainter {
  final double phase;
  final bool reduceMotion;
  const _TropicalWelcomePainter({
    required this.phase,
    required this.reduceMotion,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = phase * math.pi * 2;
    _sky(canvas, w, h);
    _light(canvas, w, h);
    _clouds(canvas, w, h, t);
    _mountains(canvas, w, h);
    _haze(canvas, w, h);
    _fields(canvas, w, h);
    _river(canvas, w, h, t);
    _village(canvas, w, h);
    _trees(canvas, w, h, t);
    _riverBankDetails(canvas, w, h, t);
    _foreground(canvas, w, h, t);
  }

  // --- Sky -----------------------------------------------------------------

  void _sky(Canvas canvas, double w, double h) {
    final rect = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2C9BE4),
            Color(0xFF62BDF0),
            Color(0xFFA6DFF9),
            Color(0xFFDDF4FF),
          ],
          stops: [0.0, 0.34, 0.60, 0.82],
        ).createShader(rect),
    );
  }

  void _light(Canvas canvas, double w, double h) {
    final c = Offset(w * 0.18, h * 0.02);
    canvas.drawCircle(
      c,
      h * 0.52,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF6C9).withValues(alpha: 0.30),
            const Color(0xFFFFF6C9).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: h * 0.52)),
    );
  }

  void _cloud(
    Canvas canvas,
    double x,
    double y,
    double s,
    double alpha,
  ) {
    final body = Paint()..color = Colors.white.withValues(alpha: alpha);
    final shade = Paint()
      ..color = const Color(0xFFD7EFFC).withValues(alpha: alpha * 0.55);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + s * 0.10, y + s * 0.28),
        width: s * 2.05,
        height: s * 0.62,
      ),
      shade,
    );
    canvas.drawCircle(Offset(x - s * 0.62, y + s * 0.10), s * 0.40, body);
    canvas.drawCircle(Offset(x - s * 0.18, y - s * 0.18), s * 0.52, body);
    canvas.drawCircle(Offset(x + s * 0.34, y - s * 0.10), s * 0.46, body);
    canvas.drawCircle(Offset(x + s * 0.78, y + s * 0.14), s * 0.38, body);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + s * 0.10, y + s * 0.24),
        width: s * 1.78,
        height: s * 0.48,
      ),
      body,
    );
  }

  void _clouds(Canvas canvas, double w, double h, double t) {
    final drift1 = reduceMotion ? 0.0 : math.sin(t) * w * 0.010;
    final drift2 = reduceMotion ? 0.0 : math.cos(t * 0.7) * w * 0.008;
    _cloud(canvas, w * 0.12 + drift1, h * 0.115, w * 0.070, 0.92);
    _cloud(canvas, w * 0.70 - drift2, h * 0.085, w * 0.058, 0.88);
    _cloud(canvas, w * 0.90 + drift1 * 0.6, h * 0.205, w * 0.042, 0.72);
    _cloud(canvas, w * 0.34 - drift2 * 0.8, h * 0.315, w * 0.036, 0.55);
    _cloud(canvas, w * 0.06 + drift2, h * 0.355, w * 0.030, 0.46);
  }

  // --- Mountains and fields ------------------------------------------------

  void _ridge(
    Canvas canvas,
    double w,
    double h,
    double base,
    double amp,
    List<double> peaks,
    Color color,
  ) {
    final path = Path()..moveTo(0, h * base);
    const heights = [0.98, 0.62, 0.86, 0.55, 1.0, 0.72, 0.90];
    var previous = 0.0;
    for (var i = 0; i < peaks.length; i++) {
      final px = w * peaks[i];
      final py = h * (base - amp * heights[i % heights.length]);
      path.quadraticBezierTo((previous + px) / 2, py, px, h * base);
      previous = px;
    }
    path
      ..lineTo(w, h * base)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _mountains(Canvas canvas, double w, double h) {
    // Three ridges, hazier and paler with distance.
    _ridge(canvas, w, h, 0.492, 0.130, [
      0.08,
      0.26,
      0.46,
      0.64,
      0.82,
      0.97,
    ], const Color(0xFFBCE2B2));
    _ridge(canvas, w, h, 0.506, 0.100, [
      0.16,
      0.36,
      0.56,
      0.76,
      0.94,
    ], const Color(0xFF97CE89));
    _ridge(canvas, w, h, 0.519, 0.072, [
      0.05,
      0.23,
      0.41,
      0.60,
      0.83,
      0.96,
    ], const Color(0xFF7BBB6D));
  }

  void _haze(Canvas canvas, double w, double h) {
    final rect = Rect.fromLTWH(0, h * 0.44, w, h * 0.16);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(rect),
    );
  }

  void _fields(Canvas canvas, double w, double h) {
    final meadow = Path()
      ..moveTo(0, h * 0.548)
      ..quadraticBezierTo(w * 0.18, h * 0.508, w * 0.38, h * 0.532)
      ..quadraticBezierTo(w * 0.58, h * 0.556, w * 0.74, h * 0.526)
      ..quadraticBezierTo(w * 0.88, h * 0.504, w, h * 0.538)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      meadow,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9CD47B), Color(0xFF7CBF62), Color(0xFF5CA34C)],
          stops: [0.0, 0.42, 1.0],
        ).createShader(Rect.fromLTWH(0, h * 0.50, w, h * 0.50)),
    );

    // Sunlit field strips on both river flats.
    final light = Paint()..color = const Color(0xFFB7E08B).withValues(alpha: 0.55);
    for (final strip in [
      [0.03, 0.14, 0.596],
      [0.20, 0.33, 0.578],
      [0.70, 0.83, 0.575],
      [0.86, 0.98, 0.592],
    ]) {
      final p = Path()
        ..moveTo(w * strip[0], h * strip[2])
        ..quadraticBezierTo(
          w * (strip[0] + strip[1]) / 2,
          h * (strip[2] - 0.012),
          w * strip[1],
          h * strip[2],
        )
        ..lineTo(w * strip[1], h * (strip[2] + 0.020))
        ..quadraticBezierTo(
          w * (strip[0] + strip[1]) / 2,
          h * (strip[2] + 0.008),
          w * strip[0],
          h * (strip[2] + 0.020),
        )
        ..close();
      canvas.drawPath(p, light);
    }

    // Fine grass texture keeps the flats from reading as flat vector shapes.
    final tuft = Paint()
      ..color = const Color(0xFF4F9642).withValues(alpha: 0.45)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (final spot in [
      [0.055, 0.620],
      [0.115, 0.640],
      [0.175, 0.608],
      [0.240, 0.632],
      [0.295, 0.660],
      [0.365, 0.630],
      [0.415, 0.600],
      [0.585, 0.604],
      [0.640, 0.636],
      [0.700, 0.664],
      [0.760, 0.632],
      [0.825, 0.606],
      [0.880, 0.640],
      [0.935, 0.618],
      [0.085, 0.700],
      [0.210, 0.712],
      [0.790, 0.706],
      [0.915, 0.690],
    ]) {
      final x = w * spot[0];
      final y = h * spot[1];
      for (var i = 0; i < 3; i++) {
        canvas.drawPath(
          Path()
            ..moveTo(x + (i - 1) * 2.2, y)
            ..quadraticBezierTo(
              x + (i - 1) * 3.0,
              y - h * 0.012,
              x + (i - 1) * 4.2,
              y - h * 0.019,
            ),
          tuft,
        );
      }
    }
  }

  // --- River ---------------------------------------------------------------

  Path _riverPath(double w, double h) {
    // A gentle S: the water slips left around the village, then swings back
    // under the Start button and spreads out at the foot of the screen.
    return Path()
      ..moveTo(w * 0.452, h * 0.512)
      ..cubicTo(
        w * 0.428,
        h * 0.586,
        w * 0.360,
        h * 0.646,
        w * 0.338,
        h * 0.712,
      )
      ..cubicTo(
        w * 0.322,
        h * 0.772,
        w * 0.352,
        h * 0.836,
        w * 0.386,
        h * 0.900,
      )
      ..cubicTo(
        w * 0.386,
        h * 0.944,
        w * 0.316,
        h * 0.980,
        w * 0.300,
        h * 1.02,
      )
      ..lineTo(w * 0.740, h * 1.02)
      ..cubicTo(
        w * 0.728,
        h * 0.960,
        w * 0.700,
        h * 0.918,
        w * 0.660,
        h * 0.872,
      )
      ..cubicTo(
        w * 0.626,
        h * 0.808,
        w * 0.612,
        h * 0.756,
        w * 0.628,
        h * 0.710,
      )
      ..cubicTo(
        w * 0.648,
        h * 0.648,
        w * 0.582,
        h * 0.586,
        w * 0.548,
        h * 0.512,
      )
      ..close();
  }

  void _river(Canvas canvas, double w, double h, double t) {
    final river = _riverPath(w, h);

    // Grassy lip and a broken sandy edge, so the banks do not read as a
    // drawn outline.
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(8.0, w * 0.026)
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF63A752),
    );
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(3.0, w * 0.010)
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFE9D9A6).withValues(alpha: 0.85),
    );
    canvas.drawPath(
      river,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFC6F1FC),
            Color(0xFF74CDEE),
            Color(0xFF2E9BD6),
            Color(0xFF17689F),
          ],
          stops: [0.0, 0.28, 0.66, 1.0],
        ).createShader(Rect.fromLTWH(w * 0.10, h * 0.50, w * 0.80, h * 0.52)),
    );

    // Reflected greenery along both edges, clipped to the water, then a soft
    // dark rim so the surface has depth instead of an even fill.
    canvas.save();
    canvas.clipPath(river);
    for (final reflection in [
      [0.350, 0.665, 0.070, 0.140],
      [0.372, 0.785, 0.075, 0.140],
      [0.636, 0.665, 0.070, 0.140],
      [0.650, 0.785, 0.075, 0.140],
      [0.428, 0.585, 0.050, 0.100],
      [0.572, 0.585, 0.050, 0.100],
    ]) {
      final rect = Rect.fromCenter(
        center: Offset(w * reflection[0], h * reflection[1]),
        width: w * reflection[2],
        height: h * reflection[3],
      );
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFF1E6B3A).withValues(alpha: 0.28),
              const Color(0xFF1E6B3A).withValues(alpha: 0.0),
            ],
          ).createShader(rect),
      );
    }
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.045
        ..color = const Color(0xFF0E5D7E).withValues(alpha: 0.28)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.016),
    );
    canvas.restore();

    // Moving sparkle bands.
    for (var i = 0; i < 6; i++) {
      final f = i / 6.0;
      final y = h * (0.565 + f * 0.40);
      final cx = w * (0.50 + math.sin(f * 3.4 + 0.8) * 0.10);
      final sway = reduceMotion ? 0.0 : math.sin(t + i * 1.1) * w * 0.006;
      final wide = w * (0.05 + f * 0.05);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + sway, y),
          width: wide,
          height: h * 0.009,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.28 - f * 0.02),
      );
    }

    // Short ripples across the flow.
    for (var i = 0; i < 9; i++) {
      final f = i / 9.0;
      final y = h * (0.555 + f * 0.395);
      final cx = w * (0.50 + math.sin(f * 3.1 + 1.2) * 0.13);
      final len = w * (0.035 + f * 0.030);
      final sway = reduceMotion ? 0.0 : math.sin(t * 1.3 + i) * 1.8;
      canvas.drawPath(
        Path()
          ..moveTo(cx - len, y)
          ..quadraticBezierTo(cx, y - h * 0.004, cx + len, y + sway * 0.2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: 0.42),
      );
    }

    // Two soft current lines.
    for (final side in [-1.0, 1.0]) {
      final path = Path()
        ..moveTo(w * (0.50 + side * 0.022), h * 0.53)
        ..cubicTo(
          w * (0.50 + side * 0.075),
          h * 0.64,
          w * (0.50 + side * 0.155),
          h * 0.74,
          w * (0.50 + side * 0.215),
          h * 0.90,
        );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: 0.30),
      );
    }

    // A little island with a shrub, for depth.
    final island = Rect.fromCenter(
      center: Offset(w * 0.505, h * 0.690),
      width: w * 0.070,
      height: h * 0.017,
    );
    canvas.drawOval(island, Paint()..color = const Color(0xFFE6D6A2));
    canvas.drawOval(
      island.deflate(w * 0.006),
      Paint()..color = const Color(0xFF7CC267),
    );
    _bush(canvas, w * 0.505, h * 0.690, h * 0.010, const Color(0xFF4E9A45));

    // Wet rocks along the banks add the hand-painted detail of the reference.
    for (final rock in [
      [0.344, 0.716, 0.016],
      [0.366, 0.800, 0.019],
      [0.632, 0.716, 0.015],
      [0.652, 0.798, 0.018],
      [0.398, 0.900, 0.021],
      [0.688, 0.896, 0.020],
    ]) {
      final centre = Offset(w * rock[0], h * rock[1]);
      canvas.drawOval(
        Rect.fromCenter(
          center: centre.translate(0, h * 0.003),
          width: w * rock[2] * 1.6,
          height: h * rock[2] * 0.55,
        ),
        Paint()..color = const Color(0x330B2D4F),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: centre,
          width: w * rock[2] * 1.45,
          height: h * rock[2] * 0.48,
        ),
        Paint()..color = const Color(0xFFB9BDB2),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: centre.translate(-w * 0.002, -h * 0.002),
          width: w * rock[2] * 0.90,
          height: h * rock[2] * 0.28,
        ),
        Paint()..color = const Color(0xFFD8DCD2),
      );
    }
  }

  // --- Village -------------------------------------------------------------

  void _village(Canvas canvas, double w, double h) {
    final houses = [
      // Left cluster, stepping back from the river.
      [0.104, 0.578, 0.096, 0xFFE07A6A, 0xFFFFF7EC],
      [0.226, 0.592, 0.084, 0xFFC96A5A, 0xFFFFF1E2],
      [0.330, 0.574, 0.068, 0xFFD98B4A, 0xFFFFFAF0],
      [0.196, 0.548, 0.040, 0xFFD9A05A, 0xFFFFFBF2],
      // A pair farther up the valley, either side of the water.
      [0.412, 0.548, 0.036, 0xFFB85F52, 0xFFFFF6EA],
      [0.590, 0.548, 0.036, 0xFFCE7A48, 0xFFFFF8EC],
      // Right cluster.
      [0.664, 0.566, 0.060, 0xFFD96A5A, 0xFFFFF7EC],
      [0.764, 0.582, 0.074, 0xFFE08A5A, 0xFFFFF3E4],
      [0.886, 0.570, 0.076, 0xFFC4685C, 0xFFFFFAF0],
      [0.828, 0.546, 0.038, 0xFFCE8A62, 0xFFFFFBF2],
    ];
    for (final house in houses) {
      _house(
        canvas,
        w * house[0],
        h * house[1],
        h * house[2],
        Color(house[3].toInt()),
        Color(house[4].toInt()),
      );
    }

    // Hedges and fence posts tie the houses to the ground.
    for (final x in [0.06, 0.175, 0.30, 0.41, 0.63, 0.74, 0.86, 0.955]) {
      _bush(canvas, w * x, h * 0.572, h * 0.016, const Color(0xFF4E9A45));
    }
  }

  void _house(
    Canvas canvas,
    double x,
    double baseY,
    double s,
    Color roof,
    Color wall,
  ) {
    final bodyTop = baseY - s * 0.52;
    // Ground shadow.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + s * 0.10, baseY + s * 0.02),
        width: s * 1.15,
        height: s * 0.20,
      ),
      Paint()..color = const Color(0x22204A1E),
    );
    // Wall.
    final wallRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(x - s * 0.46, bodyTop, x + s * 0.46, baseY),
      Radius.circular(s * 0.05),
    );
    canvas.drawRRect(wallRect, Paint()..color = wall);
    canvas.drawRRect(
      wallRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, s * 0.030)
        ..color = const Color(0xFF6B4A3A).withValues(alpha: 0.55),
    );
    // Roof with a small overhang.
    final roofPath = Path()
      ..moveTo(x - s * 0.60, bodyTop + s * 0.02)
      ..lineTo(x, bodyTop - s * 0.44)
      ..lineTo(x + s * 0.60, bodyTop + s * 0.02)
      ..close();
    canvas.drawPath(roofPath, Paint()..color = roof);
    canvas.drawPath(
      roofPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, s * 0.028)
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF6B3F33).withValues(alpha: 0.65),
    );
    canvas.drawPath(
      Path()
        ..moveTo(x - s * 0.60, bodyTop + s * 0.02)
        ..lineTo(x, bodyTop - s * 0.44)
        ..lineTo(x + s * 0.02, bodyTop - s * 0.40)
        ..lineTo(x - s * 0.52, bodyTop + s * 0.06)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );
    // Door.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          x - s * 0.09,
          baseY - s * 0.26,
          x + s * 0.09,
          baseY,
        ),
        Radius.circular(s * 0.02),
      ),
      Paint()..color = const Color(0xFF8B5A3C),
    );
    // Windows.
    for (final wx in [x - s * 0.33, x + s * 0.18]) {
      final rect = Rect.fromLTWH(wx, bodyTop + s * 0.12, s * 0.15, s * 0.14);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * 0.02)),
        Paint()..color = const Color(0xFFFFF3BE),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * 0.02)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.8, s * 0.02)
          ..color = const Color(0xFF7A5240).withValues(alpha: 0.6),
      );
    }
  }

  // --- Planting ------------------------------------------------------------

  void _bush(Canvas canvas, double x, double y, double s, Color color) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + s * 0.18, y + s * 0.30),
        width: s * 1.5,
        height: s * 0.42,
      ),
      Paint()..color = const Color(0x1F123A18),
    );
    canvas.drawCircle(
      Offset(x - s * 0.38, y),
      s * 0.48,
      Paint()..color = Color.lerp(color, Colors.black, 0.10)!,
    );
    canvas.drawCircle(Offset(x + s * 0.34, y - s * 0.04), s * 0.46, Paint()..color = color);
    canvas.drawCircle(
      Offset(x, y - s * 0.28),
      s * 0.52,
      Paint()..color = Color.lerp(color, Colors.white, 0.08)!,
    );
  }

  void _roundTree(
    Canvas canvas,
    double x,
    double baseY,
    double size,
    Color foliage,
    double sway,
  ) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + size * 0.14, baseY + size * 0.02),
        width: size * 0.85,
        height: size * 0.16,
      ),
      Paint()..color = const Color(0x26123A18),
    );
    final trunk = Path()
      ..moveTo(x - size * 0.055, baseY)
      ..quadraticBezierTo(
        x - size * 0.035 + sway * size * 0.04,
        baseY - size * 0.32,
        x + size * 0.01,
        baseY - size * 0.50,
      );
    canvas.drawPath(
      trunk,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.11
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF7B5230),
    );
    canvas.save();
    canvas.translate(x, baseY - size * 0.52);
    canvas.rotate(sway * 0.03);
    canvas.drawCircle(
      Offset(-size * 0.16, size * 0.04),
      size * 0.26,
      Paint()..color = Color.lerp(foliage, Colors.black, 0.08)!,
    );
    canvas.drawCircle(Offset(size * 0.16, size * 0.06), size * 0.24, Paint()..color = foliage);
    canvas.drawCircle(
      Offset(0, -size * 0.08),
      size * 0.30,
      Paint()..color = Color.lerp(foliage, Colors.white, 0.10)!,
    );
    canvas.restore();
  }

  void _palm(
    Canvas canvas,
    double x,
    double baseY,
    double height,
    double sway,
  ) {
    final topX = x + sway * height * 0.06;
    final topY = baseY - height;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + height * 0.06, baseY + height * 0.01),
        width: height * 0.42,
        height: height * 0.06,
      ),
      Paint()..color = const Color(0x26123A18),
    );
    final trunk = Path()
      ..moveTo(x - height * 0.045, baseY)
      ..quadraticBezierTo(
        x - height * 0.02,
        baseY - height * 0.55,
        topX - height * 0.022,
        topY,
      );
    canvas.drawPath(
      trunk,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = height * 0.070
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF8D5F38),
    );
    canvas.drawPath(
      trunk,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = height * 0.030
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFB08552),
    );

    // Coconuts.
    for (final o in [
      const Offset(-0.028, 0.012),
      const Offset(0.0, 0.026),
      const Offset(0.028, 0.010),
    ]) {
      canvas.drawCircle(
        Offset(topX + height * o.dx, topY + height * o.dy),
        height * 0.026,
        Paint()..color = const Color(0xFF6E4A24),
      );
    }

    // Fronds: drooping curved blades, two layers for fullness.
    for (var layer = 0; layer < 2; layer++) {
      for (var i = 0; i < 9; i++) {
        final spread = math.pi * (layer == 0 ? 0.92 : 0.72);
        final angle = -spread + (i / 8.0) * spread * 2 + sway * 0.05;
        final len =
            height * (layer == 0 ? 0.30 + (i % 3) * 0.035 : 0.34 + (i % 2) * 0.03);
        canvas.save();
        canvas.translate(topX, topY);
        canvas.rotate(angle);
        final frond = Path()
          ..moveTo(0, 0)
          ..cubicTo(
            len * 0.30,
            -len * 0.20,
            len * 0.72,
            -len * 0.14,
            len,
            len * 0.24,
          )
          ..cubicTo(
            len * 0.66,
            len * 0.10,
            len * 0.28,
            len * 0.02,
            0,
            height * 0.012,
          )
          ..close();
        canvas.drawPath(
          frond,
          Paint()
            ..color = layer == 0
                ? (i.isEven
                    ? const Color(0xFF357F35)
                    : const Color(0xFF3F8F3A))
                : (i.isEven
                    ? const Color(0xFF4EA344)
                    : const Color(0xFF5CB34E)),
        );
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(
              len * 0.52,
              -len * 0.06,
              len * 0.94,
              len * 0.22,
            ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = height * 0.006
            ..color = const Color(0xFF2C6B2C).withValues(alpha: 0.45),
        );
        canvas.restore();
      }
    }
  }

  void _banana(
    Canvas canvas,
    double x,
    double baseY,
    double size,
    double sway,
  ) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + size * 0.10, baseY + size * 0.01),
        width: size * 0.55,
        height: size * 0.10,
      ),
      Paint()..color = const Color(0x26123A18),
    );
    final top = Offset(x + sway * size * 0.03, baseY - size * 0.62);
    canvas.drawPath(
      Path()
        ..moveTo(x - size * 0.03, baseY)
        ..quadraticBezierTo(x - size * 0.02, baseY - size * 0.34, top.dx, top.dy),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.055
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF6F9A3E),
    );
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi * 0.86 + i * (math.pi * 0.40) + sway * 0.06;
      final len = size * (0.46 - (i % 2) * 0.06);
      canvas.save();
      canvas.translate(top.dx, top.dy);
      canvas.rotate(angle);
      final leaf = Path()
        ..moveTo(0, 0)
        ..cubicTo(-len * 0.28, -len * 0.30, -len * 0.20, -len * 0.82, 0, -len)
        ..cubicTo(len * 0.22, -len * 0.78, len * 0.30, -len * 0.28, 0, 0)
        ..close();
      canvas.drawPath(
        leaf,
        Paint()
          ..color = i.isEven
              ? const Color(0xFF4FA644)
              : const Color(0xFF3F8F3A),
      );
      canvas.drawLine(
        Offset(0, 0),
        Offset(0, -len * 0.90),
        Paint()
          ..strokeWidth = size * 0.008
          ..color = const Color(0xFF2F7030).withValues(alpha: 0.7),
      );
      canvas.restore();
    }
  }

  void _trees(Canvas canvas, double w, double h, double t) {
    final sway = reduceMotion ? 0.0 : math.sin(t) * 0.6;

    // Distant tree line on the flats.
    for (final entry in [
      [0.045, 0.545, 0.020],
      [0.19, 0.542, 0.016],
      [0.30, 0.548, 0.014],
      [0.405, 0.545, 0.013],
      [0.61, 0.548, 0.013],
      [0.72, 0.542, 0.016],
      [0.845, 0.545, 0.018],
      [0.965, 0.548, 0.019],
    ]) {
      _bush(canvas, w * entry[0], h * entry[1], h * entry[2], const Color(0xFF4C9245));
    }

    _palm(canvas, w * 0.040, h * 0.716, h * 0.155, sway);
    _palm(canvas, w * 0.960, h * 0.700, h * 0.170, -sway);
    _palm(canvas, w * 0.170, h * 0.600, h * 0.095, -sway * 0.6);
    _palm(canvas, w * 0.845, h * 0.598, h * 0.090, sway * 0.5);
    _banana(canvas, w * 0.225, h * 0.618, h * 0.098, sway * 0.8);
    _banana(canvas, w * 0.800, h * 0.612, h * 0.090, -sway * 0.7);
    _roundTree(canvas, w * 0.072, h * 0.706, h * 0.105, const Color(0xFF57A94F), sway * 0.5);
    _roundTree(canvas, w * 0.924, h * 0.714, h * 0.110, const Color(0xFF4C9C45), -sway * 0.4);
    _roundTree(canvas, w * 0.296, h * 0.664, h * 0.078, const Color(0xFF5FB055), sway * 0.4);
    _roundTree(canvas, w * 0.700, h * 0.674, h * 0.080, const Color(0xFF54A44C), -sway * 0.4);

    // Scattered shrubs fill the open meadow between the village and the banks.
    for (final shrub in [
      [0.075, 0.640, 0.020],
      [0.205, 0.672, 0.024],
      [0.278, 0.706, 0.019],
      [0.408, 0.668, 0.017],
      [0.455, 0.722, 0.021],
      [0.590, 0.700, 0.019],
      [0.660, 0.658, 0.017],
      [0.735, 0.700, 0.023],
      [0.860, 0.664, 0.021],
      [0.935, 0.706, 0.019],
      [0.905, 0.626, 0.015],
      [0.055, 0.722, 0.016],
    ]) {
      _bush(canvas, w * shrub[0], h * shrub[1], h * shrub[2], const Color(0xFF4A9741));
    }

    // Smaller trees fill the gaps between houses so the village sits inside
    // the grove instead of on bare grass.
    _roundTree(canvas, w * 0.382, h * 0.604, h * 0.042, const Color(0xFF6BBA59), sway * 0.3);
    _roundTree(canvas, w * 0.606, h * 0.606, h * 0.040, const Color(0xFF54A44C), -sway * 0.3);
    _roundTree(canvas, w * 0.960, h * 0.620, h * 0.050, const Color(0xFF5FB055), sway * 0.2);
  }

  /// Reeds, shrubs and flowers that soften the river edge.
  void _riverBankDetails(Canvas canvas, double w, double h, double t) {
    final sway = reduceMotion ? 0.0 : math.sin(t * 1.4) * 0.5;
    for (final bank in [
      [0.408, 0.604, 1.0],
      [0.352, 0.668, 0.9],
      [0.344, 0.728, 1.0],
      [0.372, 0.804, 0.85],
      [0.398, 0.884, 0.95],
      [0.588, 0.602, 0.95],
      [0.640, 0.666, 0.85],
      [0.632, 0.730, 1.0],
      [0.656, 0.806, 0.9],
      [0.688, 0.888, 1.0],
    ]) {
      final x = w * bank[0];
      final y = h * bank[1];
      final s = h * 0.018 * bank[2];
      _bush(canvas, x, y, s * 0.9, const Color(0xFF4A9741));
      final reed = Paint()
        ..color = const Color(0xFF3D8A36).withValues(alpha: 0.9)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 4; i++) {
        final lean = (i - 1.5) * s * 0.35 + sway;
        canvas.drawPath(
          Path()
            ..moveTo(x + (i - 1.5) * s * 0.22, y)
            ..quadraticBezierTo(
              x + (i - 1.5) * s * 0.30 + lean,
              y - s * 1.5,
              x + (i - 1.5) * s * 0.42 + lean * 1.4,
              y - s * 2.5,
            ),
          reed,
        );
      }
    }
  }

  // --- Foreground ----------------------------------------------------------

  void _leaf(
    Canvas canvas,
    Offset base,
    double length,
    double width,
    double angle,
    Color color,
  ) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(0, 0)
      ..cubicTo(-width * 0.55, -length * 0.30, -width * 0.42, -length * 0.80, 0, -length)
      ..cubicTo(width * 0.42, -length * 0.80, width * 0.55, -length * 0.30, 0, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawLine(
      Offset(0, 0),
      Offset(0, -length * 0.92),
      Paint()
        ..strokeWidth = math.max(1.0, width * 0.05)
        ..color = Color.lerp(color, Colors.white, 0.22)!
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _flower(
    Canvas canvas,
    double x,
    double y,
    double s,
    Color petal,
    double sway,
  ) {
    final top = Offset(x + sway * s * 1.4, y);
    canvas.drawLine(
      Offset(x, y + s * 0.2),
      Offset(x, y + s * 1.1),
      Paint()
        ..color = const Color(0xFF4F8F3F)
        ..strokeWidth = math.max(1.2, s * 0.12)
        ..strokeCap = StrokeCap.round,
    );
    for (var i = 0; i < 5; i++) {
      final a = (i / 5.0) * math.pi * 2;
      canvas.drawCircle(
        Offset(top.dx + math.cos(a) * s * 0.20, top.dy + math.sin(a) * s * 0.20),
        s * 0.15,
        Paint()..color = petal,
      );
    }
    canvas.drawCircle(top, s * 0.12, Paint()..color = const Color(0xFFFFE066));
  }

  void _foreground(Canvas canvas, double w, double h, double t) {
    final sway = reduceMotion ? 0.0 : math.sin(t * 1.3) * 0.035;

    // Soft bank of greenery behind the Start button, so the gold reads clearly.
    final mound = Path()
      ..moveTo(0, h * 0.982)
      ..quadraticBezierTo(w * 0.26, h * 0.938, w * 0.50, h * 0.966)
      ..quadraticBezierTo(w * 0.76, h * 0.996, w, h * 0.952)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      mound,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6DB85A), Color(0xFF55A148), Color(0xFF3E843A)],
        ).createShader(Rect.fromLTWH(0, h * 0.90, w, h * 0.10)),
    );

    // Corner foliage frames the composition. Several overlapping leaves per
    // corner keep it reading as a lush bank rather than a few flat blades.
    final dark = const Color(0xFF2F7A37);
    final mid = const Color(0xFF3E9444);
    final light = const Color(0xFF58A94F);
    for (final side in [-1.0, 1.0]) {
      final x = side < 0 ? 0.0 : w;
      _leaf(canvas, Offset(x + side * -w * 0.01, h * 1.02), h * 0.155, w * 0.072, side * 0.50 + sway, dark);
      _leaf(canvas, Offset(x + side * -w * 0.06, h * 1.03), h * 0.195, w * 0.082, side * 0.26 - sway, mid);
      _leaf(canvas, Offset(x + side * -w * 0.12, h * 1.03), h * 0.140, w * 0.066, side * 0.08, light);
      _leaf(canvas, Offset(x + side * -w * 0.18, h * 1.04), h * 0.110, w * 0.058, side * -0.16 - sway, mid);
      _bush(canvas, w * (side < 0 ? 0.055 : 0.945), h * 1.010, h * 0.048, const Color(0xFF367F33));
    }

    // Bushes and grasses along the bottom edge.
    for (final entry in [
      [0.10, 0.955, 0.055],
      [0.30, 0.985, 0.045],
      [0.50, 0.995, 0.040],
      [0.70, 0.985, 0.045],
      [0.90, 0.955, 0.052],
    ]) {
      _bush(canvas, w * entry[0], h * entry[1], h * entry[2], const Color(0xFF418C3C));
    }

    // Grass blades.
    final grass = Paint()
      ..color = const Color(0xFF3F8A38).withValues(alpha: 0.85)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0;
    for (var i = 0; i < 22; i++) {
      final x = w * (i / 21.0);
      final lift = h * (0.020 + (i % 3) * 0.008);
      final bend = reduceMotion ? 0.0 : math.sin(t + i * 0.6) * 2.4;
      canvas.drawPath(
        Path()
          ..moveTo(x - 3, h)
          ..quadraticBezierTo(x + bend, h - lift, x + 3, h - lift * 0.4),
        grass,
      );
    }

    _flower(canvas, w * 0.135, h * 0.930, h * 0.012, const Color(0xFFFF8A80), sway);
    _flower(canvas, w * 0.245, h * 0.958, h * 0.011, const Color(0xFFF7A8C4), -sway);
    _flower(canvas, w * 0.755, h * 0.955, h * 0.011, const Color(0xFFFFCC80), sway);
    _flower(canvas, w * 0.870, h * 0.928, h * 0.012, const Color(0xFFE1A8F0), -sway);
  }

  @override
  bool shouldRepaint(covariant _TropicalWelcomePainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.reduceMotion != reduceMotion;
}

class _MiniRecovery extends StatelessWidget {
  final LearningState state;
  const _MiniRecovery({required this.state});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(QTalesRadius.md),
      border: Border.all(color: QTalesColors.gold.withValues(alpha: 0.6)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x260B2D4F),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Row(
      children: [
        const Icon(
          Icons.warning_amber_rounded,
          size: 18,
          color: QTalesColors.goldInk,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            state.recoveredFromBackup
                ? 'Progress restored from backup.'
                : 'Saved progress could not be read, so Q-Tales started fresh.',
            style: QTalesType.caption.copyWith(color: QTalesColors.goldInk),
          ),
        ),
        InkWell(
          onTap: state.dismissSaveProblem,
          child: const Icon(Icons.close, size: 16, color: QTalesColors.goldInk),
        ),
      ],
    ),
  );
}
