import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'adventure_map_life_geometry.dart';
import 'motion_preference.dart';

/// The gentle environmental animation painted above the approved map artwork.
///
/// Everything here is an overlay. The painted countryside itself is never
/// moved, redrawn or recoloured:
///
///  * one shared clock drives every layer, so there is a single controller;
///  * the river highlights are clipped by a silhouette extracted from the
///    artwork, so they can never spill onto its banks or the bridge;
///  * vegetation is drawn from transparent, colour-shaped crops of the same
///    artwork and only those crops rotate, around the plant's own base;
///  * the whole overlay is [IgnorePointer], so destination taps still reach
///    the map beneath it.
///
/// Motion pauses when the map is not visible, when the app leaves the
/// foreground, when the platform asks for reduced motion, or when a
/// [TickerMode] ancestor disables tickers.
class AdventureMapLife extends StatefulWidget {
  const AdventureMapLife({super.key, this.active = true});

  /// False when another route covers the map: the ambient motion stops.
  final bool active;

  @override
  State<AdventureMapLife> createState() => AdventureMapLifeState();
}

class AdventureMapLifeState extends State<AdventureMapLife>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  /// One slow cycle shared by all layers. Every period used below divides this
  /// value, so the scene loops without a visible jump.
  static const Duration ambientCycle = Duration(seconds: 120);

  late final AnimationController _ambient;
  final Map<String, ui.Image> _images = <String, ui.Image>{};
  final Map<String, ImageStream> _streams = <String, ImageStream>{};
  final Map<String, ImageStreamListener> _listeners =
      <String, ImageStreamListener>{};

  bool _imagesRequested = false;
  bool _reduceMotion = false;
  bool _tickerEnabled = true;
  bool _appVisible = true;
  int _revision = 0;

  /// Visible for tests: whether the ambient clock is currently running.
  @visibleForTesting
  bool get isAnimating => _ambient.isAnimating;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ambient = AnimationController(vsync: this, duration: ambientCycle);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = prefersReducedMotion(context);
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _loadImages();
    _sync();
  }

  @override
  void didUpdateWidget(covariant AdventureMapLife oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final visible = state == AppLifecycleState.resumed;
    if (visible == _appVisible) return;
    _appVisible = visible;
    _sync();
  }

  void _sync() {
    final shouldRun =
        widget.active && _appVisible && _tickerEnabled && !_reduceMotion;
    if (shouldRun) {
      if (!_ambient.isAnimating) _ambient.repeat();
    } else if (_ambient.isAnimating) {
      _ambient.stop();
      // Leave the artwork in its calm, at-rest pose when the map is covered.
      if (!widget.active) _ambient.value = 0;
    }
  }

  void _loadImages() {
    // Nothing needs to decode while the decoration is hidden for reduced
    // motion; didChangeDependencies calls back in if it is turned off again.
    if (_imagesRequested || !mounted || _reduceMotion) return;
    _imagesRequested = true;
    final configuration = createLocalImageConfiguration(context);
    for (final overlay in adventureMapFoliage) {
      final stream = AssetImage(overlay.asset).resolve(configuration);
      late final ImageStreamListener listener;
      listener = ImageStreamListener(
        (info, synchronousCall) {
          stream.removeListener(listener);
          if (!mounted) return;
          setState(() {
            _images[overlay.asset] = info.image;
            _revision++;
          });
        },
        onError: (Object error, StackTrace? stack) {
          stream.removeListener(listener);
          // Decoration must never take the map down with it.
          debugPrint(
            'AdventureMapLife could not load ${overlay.asset}: $error',
          );
        },
      );
      stream.addListener(listener);
      _streams[overlay.asset] = stream;
      _listeners[overlay.asset] = listener;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final entry in _streams.entries) {
      final listener = _listeners[entry.key];
      if (listener != null) entry.value.removeListener(listener);
    }
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion) return const SizedBox.shrink();
    return IgnorePointer(
      key: const ValueKey('adventure-map-life'),
      child: RepaintBoundary(
        child: CustomPaint(
          isComplex: true,
          willChange: true,
          painter: _AdventureMapLifePainter(
            clock: _ambient,
            images: _images,
            revision: _revision,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// One independently swaying crop of the artwork.
class AdventureMapFoliageOverlay {
  const AdventureMapFoliageOverlay({
    required this.asset,
    required this.rect,
    required this.pivot,
    required this.maxAngle,
    required this.period,
    required this.phase,
  });

  final String asset;

  /// Bounds of the crop in artwork-normalised (0..1) coordinates.
  final Rect rect;

  /// Rotation centre in artwork-normalised coordinates: the base of the plant.
  final Offset pivot;

  /// Maximum sway in radians.
  final double maxAngle;

  /// Seconds per sway. Divides [AdventureMapLifeState.ambientCycle].
  final double period;

  /// Phase offset in radians so neighbouring plants do not move together.
  final double phase;
}

const double _rad = math.pi / 180;

/// The vegetation crops, generated from the approved artwork. Each rectangle
/// matches the exact pixels stored in its PNG, so at rest the overlay is
/// indistinguishable from the painting beneath it.
///
/// Public so the test suite can check that every crop still lines up with the
/// painting and that its sway pivot stays on the plant.
const List<AdventureMapFoliageOverlay> adventureMapFoliage =
    <AdventureMapFoliageOverlay>[
      AdventureMapFoliageOverlay(
        asset: 'assets/map/life/palm_left.png',
        rect: Rect.fromLTRB(0.00000, 0.12978, 0.09989, 0.29187),
        pivot: Offset(0.058, 0.286),
        maxAngle: 0.9 * _rad,
        period: 7.5,
        phase: 0.0,
      ),
      AdventureMapFoliageOverlay(
        asset: 'assets/map/life/banana_left.png',
        rect: Rect.fromLTRB(0.00000, 0.69976, 0.11477, 0.88457),
        pivot: Offset(0.015, 0.878),
        maxAngle: 1.3 * _rad,
        period: 10,
        phase: 1.7,
      ),
      AdventureMapFoliageOverlay(
        asset: 'assets/map/life/hibiscus_right.png',
        rect: Rect.fromLTRB(0.65462, 0.85945, 0.80446, 0.96770),
        pivot: Offset(0.735, 0.962),
        maxAngle: 1.4 * _rad,
        period: 6,
        phase: 3.4,
      ),
      AdventureMapFoliageOverlay(
        asset: 'assets/map/life/canopy_top_right.png',
        rect: Rect.fromLTRB(0.81934, 0.00000, 1.00000, 0.09988),
        pivot: Offset(0.997, 0.003),
        maxAngle: 0.7 * _rad,
        period: 15,
        phase: 4.9,
      ),
      AdventureMapFoliageOverlay(
        asset: 'assets/map/life/garden_shrub.png',
        rect: Rect.fromLTRB(0.49947, 0.46471, 0.55792, 0.50658),
        pivot: Offset(0.530, 0.505),
        maxAngle: 2.0 * _rad,
        period: 5,
        phase: 2.2,
      ),
      AdventureMapFoliageOverlay(
        asset: 'assets/map/life/grass_bank.png',
        rect: Rect.fromLTRB(0.30181, 0.30682, 0.35919, 0.33194),
        pivot: Offset(0.330, 0.330),
        maxAngle: 2.2 * _rad,
        period: 4,
        phase: 5.6,
      ),
      AdventureMapFoliageOverlay(
        asset: 'assets/map/life/palm_church.png',
        rect: Rect.fromLTRB(0.00000, 0.26974, 0.14984, 0.34450),
        pivot: Offset(0.055, 0.338),
        maxAngle: 1.2 * _rad,
        period: 12,
        phase: 0.8,
      ),
      AdventureMapFoliageOverlay(
        asset: 'assets/map/life/banana_center.png',
        rect: Rect.fromLTRB(0.52922, 0.73445, 0.62487, 0.80144),
        pivot: Offset(0.592, 0.800),
        maxAngle: 1.4 * _rad,
        period: 8,
        phase: 4.1,
      ),
      AdventureMapFoliageOverlay(
        asset: 'assets/map/life/palm_right.png',
        rect: Rect.fromLTRB(0.89479, 0.27751, 1.00000, 0.39474),
        pivot: Offset(0.955, 0.393),
        maxAngle: 0.7 * _rad,
        period: 10,
        phase: 2.8,
      ),
      AdventureMapFoliageOverlay(
        asset: 'assets/map/life/hibiscus_green_house.png',
        rect: Rect.fromLTRB(0.86397, 0.56160, 0.98406, 0.61364),
        pivot: Offset(0.928, 0.612),
        maxAngle: 1.5 * _rad,
        period: 6,
        phase: 5.2,
      ),
    ];

class _AdventureMapLifePainter extends CustomPainter {
  _AdventureMapLifePainter({
    required this.clock,
    required this.images,
    required this.revision,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final Map<String, ui.Image> images;
  final int revision;

  Size? _geometrySize;
  Path? _river;
  List<Offset> _axis = const <Offset>[];
  List<double> _axisLengths = const <double>[];
  double _axisLength = 0;
  Paint? _sunGlow;
  Paint? _cloudPuff;

  final Paint _foliagePaint = Paint()
    ..filterQuality = FilterQuality.medium
    ..isAntiAlias = true;
  final Paint _strokePaint = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Paint _fillPaint = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.fill;

  @override
  bool shouldRepaint(_AdventureMapLifePainter oldDelegate) =>
      oldDelegate.revision != revision || oldDelegate.images != images;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    _ensureGeometry(size);
    final seconds = clock.value * AdventureMapLifeState.ambientCycle.inSeconds;

    _paintSunGlow(canvas, size);
    _paintClouds(canvas, size, seconds);
    _paintBirds(canvas, size, seconds);
    _paintRiver(canvas, size, seconds);
    _paintFoliage(canvas, size, seconds);
    _paintCritters(canvas, size, seconds);
  }

  void _ensureGeometry(Size size) {
    if (_geometrySize == size) return;
    _geometrySize = size;

    final river = Path()..fillType = PathFillType.evenOdd;
    for (final contour in adventureMapRiverClip) {
      if (contour.length < 3) continue;
      river.moveTo(
        contour.first.dx * size.width,
        contour.first.dy * size.height,
      );
      for (var i = 1; i < contour.length; i++) {
        river.lineTo(contour[i].dx * size.width, contour[i].dy * size.height);
      }
      river.close();
    }
    _river = river;

    _axis = <Offset>[
      for (final point in adventureMapRiverFlow)
        Offset(point.dx * size.width, point.dy * size.height),
    ];
    final lengths = <double>[0];
    var total = 0.0;
    for (var i = 1; i < _axis.length; i++) {
      total += (_axis[i] - _axis[i - 1]).distance;
      lengths.add(total);
    }
    _axisLengths = lengths;
    _axisLength = total;

    final glowCenter = Offset(size.width * 0.145, size.height * 0.055);
    _sunGlow = Paint()
      ..shader = ui.Gradient.radial(
        glowCenter,
        size.width * 0.20,
        const <Color>[Color(0x1AFFF4C8), Color(0x0AFFF4C8), Color(0x00FFF4C8)],
        const <double>[0.0, 0.45, 1.0],
      );

    _cloudPuff = Paint()
      ..shader = ui.Gradient.radial(
        Offset.zero,
        1.0,
        const <Color>[Color(0x16FFFFFF), Color(0x09FFFFFF), Color(0x00FFFFFF)],
        const <double>[0.0, 0.55, 1.0],
      );
  }

  void _paintSunGlow(Canvas canvas, Size size) {
    final glow = _sunGlow;
    if (glow == null) return;
    canvas.drawCircle(
      Offset(size.width * 0.145, size.height * 0.055),
      size.width * 0.20,
      glow,
    );
  }

  static const List<_CloudPuff> _puffs = <_CloudPuff>[
    _CloudPuff(-1.0, 0.10, 0.78),
    _CloudPuff(-0.35, -0.12, 1.0),
    _CloudPuff(0.35, -0.02, 0.86),
    _CloudPuff(0.95, 0.12, 0.68),
    _CloudPuff(0.12, 0.22, 0.92),
  ];

  void _paintClouds(Canvas canvas, Size size, double seconds) {
    final paint = _cloudPuff;
    if (paint == null) return;
    final progress = (seconds / 120) % 1.0;
    for (var i = 0; i < 4; i++) {
      final base = _cloudBases[i];
      final scale = size.width * _cloudScales[i];
      final x = ((base + progress) % 1.0) * size.width;
      final y = size.height * _cloudHeights[i];
      _drawCloud(canvas, paint, Offset(x, y), scale);
      // A second copy keeps the wrap at the left/right edge seamless.
      _drawCloud(canvas, paint, Offset(x - size.width, y), scale);
    }
  }

  static const List<double> _cloudBases = <double>[0.08, 0.37, 0.63, 0.86];
  static const List<double> _cloudScales = <double>[0.040, 0.031, 0.046, 0.034];
  static const List<double> _cloudHeights = <double>[
    0.070,
    0.105,
    0.055,
    0.092,
  ];

  void _drawCloud(Canvas canvas, Paint paint, Offset center, double scale) {
    for (final puff in _puffs) {
      canvas.save();
      canvas.translate(center.dx + puff.x * scale, center.dy + puff.y * scale);
      canvas.scale(scale * puff.radius);
      canvas.drawCircle(Offset.zero, 1.0, paint);
      canvas.restore();
    }
  }

  void _paintBirds(Canvas canvas, Size size, double seconds) {
    for (var i = 0; i < 3; i++) {
      final cycle = (seconds / 30 + i * 0.37) % 1.0;
      if (cycle > 0.84) continue;
      final progress = cycle / 0.84;
      final x = size.width * (-0.06 + 1.12 * progress);
      final y =
          size.height *
          (0.052 +
              i * 0.022 +
              math.sin(2 * math.pi * seconds / 12 + i) * 0.006);
      final flap = 0.5 + 0.5 * math.sin(2 * math.pi * seconds / 5 + i * 1.3);
      final wing = size.width * 0.0075;
      final path = Path()
        ..moveTo(x - wing, y + wing * flap)
        ..quadraticBezierTo(x - wing * 0.35, y - wing * 0.3, x, y)
        ..quadraticBezierTo(
          x + wing * 0.35,
          y - wing * 0.3,
          x + wing,
          y + wing * flap,
        );
      _strokePaint
        ..color = const Color(0x66324A5A)
        ..strokeWidth = math.max(0.8, size.width * 0.0016);
      canvas.drawPath(path, _strokePaint);
    }
  }

  ({Offset point, Offset tangent}) _axisAt(double u) {
    final wrapped = ((u % 1.0) + 1.0) % 1.0;
    final target = wrapped * _axisLength;
    var index = 1;
    while (index < _axisLengths.length - 1 && _axisLengths[index] < target) {
      index++;
    }
    final start = _axisLengths[index - 1];
    final segment = _axisLengths[index] - start;
    final fraction = segment <= 0
        ? 0.0
        : ((target - start) / segment).clamp(0.0, 1.0);
    final a = _axis[index - 1];
    final b = _axis[index];
    final point = Offset.lerp(a, b, fraction) ?? b;
    final tangent = segment <= 0 ? const Offset(0, 1) : (b - a) / segment;
    return (point: point, tangent: tangent);
  }

  void _paintRiver(Canvas canvas, Size size, double seconds) {
    final river = _river;
    if (river == null || _axisLength <= 0) return;

    canvas.save();
    canvas.clipPath(river);

    // A single broad band of sunlight drifts slowly across the water.
    final bandX = ((seconds / 30) % 1.0) * size.width * 1.6 - size.width * 0.3;
    canvas.save();
    canvas.translate(bandX, size.height * 0.44);
    canvas.rotate(-0.24);
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset.zero,
        width: size.width * 0.22,
        height: size.height * 1.5,
      ),
      Paint()..color = const Color(0x08FFFFFF),
    );
    canvas.restore();

    // Fine highlights travelling along the painted river.
    for (var i = 0; i < 26; i++) {
      final u = ((seconds / 24) + i / 26) % 1.0;
      final sample = _axisAt(u);
      final normal = Offset(-sample.tangent.dy, sample.tangent.dx);
      final lateral = (_hash(i) - 0.5) * size.width * 0.030;
      final point = sample.point + normal * lateral;
      final length = size.width * (0.010 + 0.010 * _hash(i + 11));
      final fade = 0.5 + 0.5 * math.sin(2 * math.pi * seconds / 6 + i);
      _strokePaint
        ..color = Color.fromRGBO(255, 255, 255, 0.08 + 0.08 * fade)
        ..strokeWidth = size.width * (0.0022 + 0.0016 * _hash(i + 3));
      canvas.drawLine(
        point - sample.tangent * (length * 0.5),
        point + sample.tangent * (length * 0.5),
        _strokePaint,
      );
    }

    // Small expanding ripples.
    for (var i = 0; i < 5; i++) {
      final cycle = (seconds / 6 + i * 0.2) % 1.0;
      final sample = _axisAt(0.12 + i * 0.17);
      final angle = math.atan2(sample.tangent.dy, sample.tangent.dx);
      canvas.save();
      canvas.translate(sample.point.dx, sample.point.dy);
      canvas.rotate(angle);
      final radius = size.width * (0.004 + 0.012 * cycle);
      _strokePaint
        ..color = Color.fromRGBO(255, 255, 255, (1 - cycle) * 0.15)
        ..strokeWidth = size.width * 0.0018;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: radius * 2,
          height: radius * 0.9,
        ),
        _strokePaint,
      );
      canvas.restore();
    }

    // Occasional four-point sparkles.
    for (var i = 0; i < 7; i++) {
      final pulse =
          0.5 + 0.5 * math.sin(2 * math.pi * (seconds / 4 + _hash(i + 31)));
      final alpha = pulse * pulse * pulse * 0.32;
      if (alpha < 0.02) continue;
      final sample = _axisAt(0.08 + i * 0.13);
      final normal = Offset(-sample.tangent.dy, sample.tangent.dx);
      final lateral = size.width * (_hash(i + 61) - 0.5) * 0.024;
      final point = sample.point + normal * lateral;
      final radius = size.width * 0.0045;
      _strokePaint
        ..color = Color.fromRGBO(255, 252, 235, alpha)
        ..strokeWidth = size.width * 0.0012;
      canvas.drawLine(
        point + Offset(-radius, 0),
        point + Offset(radius, 0),
        _strokePaint,
      );
      canvas.drawLine(
        point + Offset(0, -radius),
        point + Offset(0, radius),
        _strokePaint,
      );
    }

    canvas.restore();
  }

  void _paintFoliage(Canvas canvas, Size size, double seconds) {
    if (images.isEmpty) return;
    for (final overlay in adventureMapFoliage) {
      final image = images[overlay.asset];
      if (image == null) continue;
      final angle =
          overlay.maxAngle *
          (0.60 *
                  math.sin(
                    2 * math.pi * seconds / overlay.period + overlay.phase,
                  ) +
              0.28 *
                  math.sin(
                    4 * math.pi * seconds / overlay.period +
                        overlay.phase +
                        0.7,
                  ) +
              0.12 *
                  math.sin(
                    6 * math.pi * seconds / overlay.period +
                        overlay.phase +
                        1.9,
                  ));
      final destination = Rect.fromLTRB(
        overlay.rect.left * size.width,
        overlay.rect.top * size.height,
        overlay.rect.right * size.width,
        overlay.rect.bottom * size.height,
      );
      final pivot = Offset(
        overlay.pivot.dx * size.width,
        overlay.pivot.dy * size.height,
      );
      canvas.save();
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate(angle);
      canvas.translate(-pivot.dx, -pivot.dy);
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        destination,
        _foliagePaint,
      );
      canvas.restore();
    }
  }

  static const List<Offset> _butterflyCentres = <Offset>[
    Offset(0.615, 0.478),
    Offset(0.905, 0.585),
    Offset(0.700, 0.938),
    Offset(0.052, 0.228),
  ];

  void _paintCritters(Canvas canvas, Size size, double seconds) {
    for (var i = 0; i < _butterflyCentres.length; i++) {
      final centre = _butterflyCentres[i];
      final period = 12.0 + i * 4.0;
      final phase = 2 * math.pi * seconds / period + i * 1.1;
      final x = (centre.dx + math.sin(phase) * 0.020) * size.width;
      final y = (centre.dy + math.sin(phase * 1.7 + 0.8) * 0.010) * size.height;
      final flap = 0.5 + 0.5 * math.sin(2 * math.pi * seconds / 3 + i * 0.9);
      final wing = size.width * (0.0026 + 0.0010 * flap);
      canvas.save();
      canvas.translate(x, y);
      _fillPaint.color = const Color(0xB8FFD54F);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-wing * 0.75, 0),
          width: wing,
          height: wing * 1.7,
        ),
        _fillPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(wing * 0.75, 0),
          width: wing,
          height: wing * 1.7,
        ),
        _fillPaint,
      );
      _strokePaint
        ..color = const Color(0x883E2E12)
        ..strokeWidth = math.max(0.5, size.width * 0.0008);
      canvas.drawLine(
        Offset(0, -wing * 0.8),
        Offset(0, wing * 0.8),
        _strokePaint,
      );
      canvas.restore();
    }

    for (var i = 0; i < 14; i++) {
      final baseX = 0.06 + _hash(i * 3 + 1) * 0.88;
      final baseY = 0.32 + _hash(i * 7 + 5) * 0.60;
      final period = const <double>[20, 24, 30, 40][i % 4];
      final progress = ((seconds + i * 3.7) / period) % 1.0;
      final fade = math.sin(math.pi * progress);
      final alpha =
          (0.10 +
              0.22 *
                  (0.5 + 0.5 * math.sin(4 * math.pi * seconds / period + i))) *
          fade;
      if (alpha < 0.015) continue;
      final x =
          (baseX + math.sin(2 * math.pi * seconds / period + i) * 0.006) *
          size.width;
      final y = (baseY - progress * 0.05) * size.height;
      _fillPaint.color = Color.fromRGBO(255, 246, 190, alpha);
      canvas.drawCircle(
        Offset(x, y),
        size.width * (0.0012 + 0.0010 * _hash(i + 9)),
        _fillPaint,
      );
    }
  }

  static double _hash(int n) {
    final value = math.sin(n * 12.9898) * 43758.5453;
    return value - value.floorToDouble();
  }
}

class _CloudPuff {
  const _CloudPuff(this.x, this.y, this.radius);

  final double x;
  final double y;
  final double radius;
}
