import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design/q_tales_tokens.dart';
import '../models/app_models.dart';
import 'adventure_map_life.dart';
import 'avatar_painter.dart';
import 'motion_preference.dart';

/// A one-time avatar journey shown when a destination becomes unlocked.
class AdventureMapTravel {
  final int fromStoryId;
  final int toStoryId;
  final List<Avatar> avatars;
  final VoidCallback onCompleted;

  const AdventureMapTravel({
    required this.fromStoryId,
    required this.toStoryId,
    required this.avatars,
    required this.onCompleted,
  });

  String get key => '$fromStoryId->$toStoryId';
}

/// The illustrated Adventure Map of the Quezon, Tagbina countryside.
///
/// The environmental art - sky, mountains, palms, river, wooden bridge,
/// barangay houses, chapel, school, gardens and the winding dirt road - is a
/// single painted reference image. Everything the app must control is a real
/// Flutter widget layered above it:
///
///  * the eight destination markers (locked / available / completed / current)
///  * the breathing light and chevron on the current destination
///  * the learner avatars standing at the current destination
///  * the one-time travel animation along the painted road
///  * celebration sparkles when the traveller arrives
///
/// The picture keeps its own portrait aspect ratio at every screen size. It is
/// fitted with a uniform scale (never stretched) and the overlay geometry is
/// expressed in image-space coordinates, so markers stay on their platforms at
/// every width and height. A soft, blurred derivative of the same artwork fills
/// the page margins, so phones and wide screens both feel like one place.
class AdventureMapView extends StatefulWidget {
  final List<StoryData> stories;
  final int unlockedStory;
  final Set<int> completed;
  final Map<int, double> bestScores;
  final Avatar player1;
  final Avatar player2;
  final void Function(StoryData story) onOpen;

  /// False when another route covers the map: the idle motion stops.
  final bool active;

  /// Optional one-time travel animation for a newly unlocked destination.
  final AdventureMapTravel? travel;

  /// How long the tap sparkle plays before the destination opens.
  ///
  /// Without this short beat the next screen would cover the map in the same
  /// frame as the tap, and the learner would never see the map answer them.
  static const Duration selectionBeat = Duration(milliseconds: 320);

  /// The full length of the tap sparkle. Must exceed [selectionBeat].
  static const Duration selectionBurst = Duration(milliseconds: 620);

  /// When true both learner avatars stand at the current destination.
  ///
  /// The travel animation already receives its own avatar list, so Partner
  /// Mode journeys keep both readers even when this flag is left at its
  /// individual-mode default.
  final bool partnerMode;

  const AdventureMapView({
    super.key,
    required this.stories,
    required this.unlockedStory,
    required this.completed,
    required this.bestScores,
    required this.player1,
    required this.player2,
    required this.onOpen,
    this.active = true,
    this.travel,
    this.partnerMode = false,
  });

  @override
  State<AdventureMapView> createState() => _AdventureMapViewState();
}

class _AdventureMapViewState extends State<AdventureMapView>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  /// The breathing phase of the current destination, 0..1.
  ///
  /// The same gentle clock also feeds the locked pads, which breathe far more
  /// slowly and in a muted slate tone so they never read as available.
  final ValueNotifier<double> _pulse = ValueNotifier<double>(0);

  Timer? _timer;
  bool _running = false;
  bool _appVisible = true;

  /// One small timer for the whole map. Only the current marker listens to it.
  static const _tick = Duration(milliseconds: 130);

  AnimationController? _travelController;
  Animation<double>? _travelAnim;
  String? _handledTravelKey;
  bool _travelArrived = false;
  bool _celebrating = false;
  Timer? _celebrationTimer;

  /// The marker the learner just tapped, and the sparkle that answers it.
  late final AnimationController _selection;
  Offset? _selectionAt;
  Timer? _openTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _selection =
        AnimationController(
          vsync: this,
          duration: AdventureMapView.selectionBurst,
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) {
            setState(() => _selectionAt = null);
          }
        });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStartTravel());
  }

  @override
  void didUpdateWidget(covariant AdventureMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _syncTimer();
      // A route covering the map pauses the sparkle's ticker mid-flight. Clear
      // it here so a stale burst cannot pop up when the learner comes back.
      if (!widget.active) {
        _openTimer?.cancel();
        _openTimer = null;
        _selection.stop();
        _selectionAt = null;
      }
    }
    if (widget.active &&
        widget.travel != null &&
        widget.travel!.key != oldWidget.travel?.key) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStartTravel());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Nothing moves while the app is in the background.
    _appVisible = state == AppLifecycleState.resumed;
    _syncTimer();
  }

  /// The idle breath only runs while the map is visible, the app is in the
  /// foreground and the system does not ask for reduced motion.
  void _syncTimer() {
    final reduce = prefersReducedMotion(context);
    final shouldRun = widget.active && _appVisible && !reduce;
    if (shouldRun && !_running) {
      _running = true;
      _timer = Timer.periodic(_tick, (_) {
        // A calm 2.6 second breath for the current destination.
        _pulse.value = (_pulse.value + _tick.inMilliseconds / 2600) % 1.0;
      });
    } else if (!shouldRun && _running) {
      _running = false;
      _timer?.cancel();
      _timer = null;
      // Hold one calm phase so the scene still looks alive but never moves.
      _pulse.value = 0.25;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _celebrationTimer?.cancel();
    _openTimer?.cancel();
    _travelController?.dispose();
    _selection.dispose();
    _pulse.dispose();
    super.dispose();
  }

  /// Answers a tap with a small sparkle at the pin, then opens the story.
  ///
  /// The burst is purely decorative: the destination itself is opened by the
  /// same callback after [AdventureMapView.selectionBeat], and reduced motion
  /// skips straight to it with no sparkle and no wait.
  void _select(StoryData story, Size size) {
    _openTimer?.cancel();
    _openTimer = null;
    if (prefersReducedMotion(context)) {
      widget.onOpen(story);
      return;
    }
    setState(() => _selectionAt = storyMapPosition(story, size));
    _selection.forward(from: 0);
    _openTimer = Timer(AdventureMapView.selectionBeat, () {
      _openTimer = null;
      if (mounted) widget.onOpen(story);
    });
  }

  void _maybeStartTravel() {
    if (!mounted || !widget.active) return;
    final travel = widget.travel;
    if (travel == null || travel.avatars.isEmpty) return;
    if (_handledTravelKey == travel.key || _celebrating) return;
    final reduce = prefersReducedMotion(context);
    _handledTravelKey = travel.key;
    _celebrationTimer?.cancel();
    _travelController?.dispose();
    _travelController = null;
    _travelAnim = null;
    if (reduce) {
      setState(() {
        _travelArrived = true;
        _celebrating = true;
      });
      _celebrationTimer = Timer(
        const Duration(milliseconds: 1200),
        _finishTravel,
      );
      return;
    }
    _travelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    _travelAnim = CurvedAnimation(
      parent: _travelController!,
      curve: Curves.easeInOutCubic,
    );
    setState(() {
      _travelArrived = false;
      _celebrating = false;
    });
    _travelController!.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _travelArrived = true;
          _celebrating = true;
        });
        _celebrationTimer = Timer(
          const Duration(milliseconds: 1700),
          _finishTravel,
        );
      }
    });
    _travelController!.forward(from: 0);
  }

  void _finishTravel() {
    if (!mounted) return;
    final travel = widget.travel;
    setState(() {
      _celebrating = false;
    });
    if (travel != null) travel.onCompleted();
  }

  bool get _travelVisible =>
      widget.travel != null &&
      (_celebrating || (_travelController != null && !_travelArrived));

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        if (size.isEmpty) return const SizedBox.shrink();
        final visibleStories = widget.stories
            .where((story) => story.isSession)
            .toList(growable: false);
        final current = _currentLocation(size, visibleStories);
        final stage = mapStageRect(size);
        final markerD = _markerDiameter(stage);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final hit = _hitTest(
              details.localPosition,
              size,
              visibleStories,
              markerD,
            );
            if (hit != null) _select(hit, size);
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. The soft extension of the artwork into the page margins.
              const Positioned.fill(
                child: RepaintBoundary(child: _MapBackdrop()),
              ),

              // 2. The painted world itself, at its true portrait aspect ratio.
              _stageWidget(stage),

              // 3. The interactive destination pins.
              _markerLayer(visibleStories, size, current, markerD),

              // 4. The sparkle that answers a tap on a destination.
              if (_selectionAt != null) ..._selectionWidget(markerD),

              // 5. The learners standing on the current platform.
              if (current != null && !_travelVisible)
                ..._currentAvatarWidgets(current, size, stage, markerD),

              // 6. The one-time journey along the painted road.
              if (_travelVisible)
                _TravelOverlay(
                  stories: visibleStories,
                  mapSize: size,
                  travel: widget.travel!,
                  progress: _travelAnim ?? const AlwaysStoppedAnimation(1.0),
                  arrived: _travelArrived,
                  celebrating: _celebrating,
                ),

              // 7. Transparent, correctly-sized targets so a screen reader can
              //    announce and open each marker. They do not intercept finger
              //    taps - those stay on the full-canvas hit test above.
              for (final s in visibleStories) _markerSemantics(s, size),
            ],
          ),
        );
      },
    );
  }

  Widget _stageWidget(Rect stage) {
    final radius = BorderRadius.circular(math.min(20, stage.width * 0.045));
    return Positioned.fromRect(
      rect: stage,
      child: IgnorePointer(
        child: RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33102840),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/map/countryside_adventure_map.jpg',
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.high,
                    gaplessPlayback: true,
                  ),
                  // Ambient life lives strictly above the approved artwork and
                  // below the interactive markers. It never takes a tap.
                  AdventureMapLife(active: widget.active),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  StoryData? _currentLocation(Size size, List<StoryData> stories) {
    for (final s in stories) {
      final done = widget.completed.contains(s.id);
      if (!done && s.id <= widget.unlockedStory) return s;
    }
    return null;
  }

  /// All eight pins in one layer.
  ///
  /// The share of the map that moves is tiny, so a single [ValueNotifier] can
  /// rebuild the pinned layer without touching the painting, the header or the
  /// page. When no pad is current and none is locked the layer stays static
  /// and the map schedules no frames at all.
  Widget _markerLayer(
    List<StoryData> stories,
    Size size,
    StoryData? current,
    double markerD,
  ) {
    final animated =
        current != null || stories.any((s) => s.id > widget.unlockedStory);

    Widget pins(double phase) => Stack(
      clipBehavior: Clip.none,
      children: [
        for (final s in stories)
          _markerWidget(s, size, current, markerD, phase),
      ],
    );

    return Positioned.fill(
      child: IgnorePointer(
        child: animated
            ? ValueListenableBuilder<double>(
                valueListenable: _pulse,
                builder: (context, phase, _) => pins(phase),
              )
            : pins(0),
      ),
    );
  }

  Widget _markerWidget(
    StoryData s,
    Size size,
    StoryData? current,
    double markerD,
    double phase,
  ) {
    final pos = storyMapPosition(s, size);
    final isCurrent = current?.id == s.id;
    final locked = s.id > widget.unlockedStory;
    final completed = widget.completed.contains(s.id);

    return Positioned(
      left: pos.dx - markerD / 2,
      top: pos.dy - markerD / 2,
      width: markerD,
      height: markerD,
      child: IgnorePointer(
        child: _MapMarker(
          number: s.id,
          locked: locked,
          completed: completed,
          current: isCurrent,
          bestScore: widget.bestScores[s.id],
          diameter: markerD,
          pulse: isCurrent || locked ? phase : 0,
        ),
      ),
    );
  }

  /// The short sparkle that answers a tap, painted over the pin itself.
  List<Widget> _selectionWidget(double markerD) {
    final at = _selectionAt;
    if (at == null) return const <Widget>[];
    final side = markerD * 2.6;
    return [
      Positioned(
        left: at.dx - side / 2,
        top: at.dy - side / 2,
        width: side,
        height: side,
        child: IgnorePointer(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _selection,
              builder: (context, _) => CustomPaint(
                key: const ValueKey('map-selection-burst'),
                painter: AdventureSelectionBurstPainter(
                  progress: Curves.easeOutCubic.transform(_selection.value),
                ),
              ),
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _currentAvatarWidgets(
    StoryData current,
    Size size,
    Rect stage,
    double markerD,
  ) {
    final pos = storyMapPosition(current, size);
    final avatarSize = _avatarSize(stage);
    final avatars = <Avatar>[
      widget.player1,
      if (widget.partnerMode) widget.player2,
    ];
    final pair = avatars.length > 1;
    final gap = avatarSize * 0.08;
    final total = pair ? avatarSize * 2 + gap : avatarSize;
    final left = pos.dx - total / 2;
    // The readers stand at the front rim of the platform, below the badge, so
    // they never cover the session number.
    final top = pos.dy + markerD * 0.48;

    return [
      for (var i = 0; i < avatars.length; i++)
        Positioned(
          left: left + i * (avatarSize + gap),
          top: top,
          width: avatarSize,
          height: avatarSize,
          child: _MapAvatar(
            key: ValueKey('map-avatar-${i + 1}'),
            avatar: avatars[i],
            size: avatarSize,
            second: i == 1,
          ),
        ),
    ];
  }

  Widget _markerSemantics(StoryData s, Size size) {
    final pos = storyMapPosition(s, size);
    final unlocked = s.id <= widget.unlockedStory;
    final done = widget.completed.contains(s.id);
    final best = widget.bestScores[s.id];
    final bestText = best == null
        ? ''
        : ' Best score ${(best * 100).round()} percent.';
    final label = done
        ? 'Story ${s.id}: ${s.title}. Completed.$bestText'
        : unlocked
        ? 'Story ${s.id}: ${s.title}. Unlocked.$bestText Double tap to open.'
        : 'Story ${s.id}: ${s.title}. Locked. Finish an earlier story to unlock it.';
    return Positioned(
      left: pos.dx - 32,
      top: pos.dy - 40,
      width: 64,
      height: 64,
      child: Semantics(
        container: true,
        button: true,
        label: label,
        onTap: () => widget.onOpen(s),
        child: const SizedBox.expand(),
      ),
    );
  }

  StoryData? _hitTest(
    Offset p,
    Size size,
    List<StoryData> stories,
    double markerD,
  ) {
    StoryData? best;
    var bestDist = double.infinity;
    final radius = math.max(30.0, markerD * 0.70);
    for (final s in stories) {
      final pos = storyMapPosition(s, size);
      final d = (p - pos).distance;
      if (d < bestDist && d <= radius) {
        bestDist = d;
        best = s;
      }
    }
    return best;
  }
}

/// The soft page colour around the portrait stage.
///
/// It is a small, pre-blurred derivative of the same map so the artwork feels
/// continuous instead of sitting on a plain rectangle, without paying for a
/// live blur on every frame.
class _MapBackdrop extends StatelessWidget {
  const _MapBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/map/countryside_adventure_map_ambient.jpg',
          fit: BoxFit.cover,
          filterQuality: FilterQuality.low,
          gaplessPlayback: true,
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xE0FFFBF3), Color(0xC9FFFBF3)],
            ),
          ),
        ),
      ],
    );
  }
}

/// A destination pin that sits in the middle of a painted platform.
class _MapMarker extends StatelessWidget {
  final int number;
  final bool locked;
  final bool completed;
  final bool current;
  final double? bestScore;
  final double diameter;

  /// 0..1 breathing phase. Current and locked markers receive a live phase;
  /// completed and available pads hold a still pose.
  final double pulse;

  const _MapMarker({
    required this.number,
    required this.locked,
    required this.completed,
    required this.current,
    required this.bestScore,
    required this.diameter,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    final d = diameter;
    final breath = 0.5 + 0.5 * math.sin(pulse * 2 * math.pi);
    // Locked pads breathe on half the clock, so their motion is a slow, quiet
    // shimmer rather than the current destination's inviting pulse.
    final lockBreath = 0.5 + 0.5 * math.sin(pulse * math.pi * 2 * 0.5);
    final scale = current ? 1 + 0.035 * breath : 1.0;
    // Locked pads stay quiet so the painted countryside reads through them.
    // The gold "you are here" pad and the green completed pad are the only
    // saturated badges on the map.
    final base = locked
        ? const Color(0xFFFFF4E2)
        : completed
        ? QTalesColors.success
        : current
        ? QTalesColors.goldBright
        : QTalesColors.primary;
    final ink = locked
        ? QTalesColors.locked
        : current
        ? QTalesColors.goldInk
        : Colors.white;
    final edge = current ? Colors.white : const Color(0xFFFFF8E7);
    final darken = locked ? 0.05 : 0.12;

    return Transform.scale(
      scale: scale,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (current)
            Container(
              width: d,
              height: d,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: QTalesColors.goldSoft.withValues(
                      alpha: 0.45 + 0.25 * breath,
                    ),
                    blurRadius: d * 0.55,
                    spreadRadius: d * 0.10,
                  ),
                  BoxShadow(
                    color: QTalesColors.goldDeep.withValues(alpha: 0.20),
                    blurRadius: d * 0.9,
                    spreadRadius: d * 0.18,
                  ),
                ],
              ),
            ),
          // A locked pad is asleep, not locked out: a cool, barely-there halo
          // swells and settles around the stone rim. It is deliberately grey-
          // blue and far weaker than the gold halo of the current stop, and the
          // pad never shows its number, so it cannot be mistaken for an open
          // destination.
          if (locked)
            Container(
              key: ValueKey('map-lock-glow-$number'),
              width: d,
              height: d,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: QTalesColors.locked.withValues(
                      alpha: 0.07 + 0.15 * lockBreath,
                    ),
                    blurRadius: d * (0.34 + 0.22 * lockBreath),
                    spreadRadius: d * (0.03 + 0.06 * lockBreath),
                  ),
                ],
              ),
            ),
          Container(
            width: d,
            height: d,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(base, Colors.white, 0.18)!,
                  base,
                  Color.lerp(base, Colors.black, darken)!,
                ],
              ),
              border: Border.all(color: edge, width: math.max(2.5, d * 0.055)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x44102840),
                  blurRadius: d * 0.18,
                  offset: Offset(0, d * 0.05),
                ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // A cool wash of shade turns slowly over a locked pad, the
                // way light moves across a field under drifting cloud. It is
                // the one motion on the pad, it is always partly visible, and
                // it never uses the gold of an open stop.
                if (locked)
                  ClipOval(
                    child: DecoratedBox(
                      key: ValueKey('map-lock-wash-$number'),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(
                            math.cos(lockBreath * math.pi * 2),
                            math.sin(lockBreath * math.pi * 2),
                          ),
                          end: Alignment(
                            -math.cos(lockBreath * math.pi * 2),
                            -math.sin(lockBreath * math.pi * 2),
                          ),
                          colors: [
                            QTalesColors.locked.withValues(alpha: 0.16),
                            QTalesColors.lockedSoft.withValues(alpha: 0.02),
                            QTalesColors.surface.withValues(alpha: 0.20),
                          ],
                          stops: const <double>[0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                  ),
                Center(
                  child: locked
                      ? Transform.translate(
                          offset: Offset(0, 0.9 - 1.8 * lockBreath),
                          child: Icon(
                            Icons.lock_rounded,
                            size: d * 0.42,
                            color: ink.withValues(
                              alpha: 0.74 + 0.26 * lockBreath,
                            ),
                          ),
                        )
                      : Text(
                          '$number',
                          style: TextStyle(
                            fontFamily: 'Baloo2',
                            fontWeight: FontWeight.w800,
                            fontSize: d * 0.36,
                            height: 1.0,
                            color: ink,
                            shadows: current
                                ? null
                                : const [
                                    Shadow(
                                      color: Color(0x44102840),
                                      blurRadius: 2,
                                      offset: Offset(0, 1),
                                    ),
                                  ],
                          ),
                        ),
                ),
              ],
            ),
          ),
          if (completed)
            Positioned(
              right: -d * 0.02,
              bottom: -d * 0.02,
              child: _badge(Icons.check_rounded, QTalesColors.success, d),
            ),
          if (completed && bestScore != null)
            Positioned(
              left: -d * 0.16,
              right: -d * 0.16,
              top: d * 0.96,
              child: Center(child: _scorePill(d)),
            ),
          if (current)
            Positioned(
              left: 0,
              right: 0,
              top: -d * 0.52,
              child: Center(
                child: Transform.translate(
                  offset: Offset(0, -2 * breath),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: d * 0.55,
                    color: QTalesColors.goldBright,
                    shadows: const [
                      Shadow(
                        color: Color(0x66102840),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _badge(IconData icon, Color color, double d) {
    return Container(
      width: d * 0.34,
      height: d * 0.34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: QTalesColors.surface,
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33102840),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, size: d * 0.20, color: color),
    );
  }

  Widget _scorePill(double d) {
    final percent = ((bestScore ?? 0) * 100).round();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: d * 0.10, vertical: d * 0.035),
      decoration: BoxDecoration(
        color: QTalesColors.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(d),
        border: Border.all(
          color: QTalesColors.success.withValues(alpha: 0.30),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2A102840),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: d * 0.16,
            color: QTalesColors.goldBright,
          ),
          SizedBox(width: d * 0.025),
          Text(
            '$percent%',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w800,
              fontSize: d * 0.14,
              height: 1.0,
              color: QTalesColors.greenInk,
            ),
          ),
        ],
      ),
    );
  }
}

/// A learner standing on the current platform.
class _MapAvatar extends StatelessWidget {
  final Avatar avatar;
  final double size;
  final bool second;

  const _MapAvatar({
    super.key,
    required this.avatar,
    required this.size,
    required this.second,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: QTalesColors.surface,
        border: Border.all(
          color: second ? QTalesColors.secondary : QTalesColors.primary,
          width: 1.8,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3A102840),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: AvatarView(avatar: avatar, size: size - 4),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Geometry
// ---------------------------------------------------------------------------

/// The exact portrait proportion of the supplied reference artwork.
const double _mapAspect = 941 / 1672;

/// The painted stage uses 92.5% of the available height. The small margin
/// keeps the current marker's chevron and the completion stars on screen while
/// still letting the map dominate the page.
const double _stageHeightShare = 0.925;

/// The soft rectangle occupied by the painted world inside [size].
///
/// The picture is always uniformly scaled: it is never stretched to fill a
/// different aspect ratio. When the map is tall and narrow the stage uses the
/// full width and is centred vertically; otherwise it is height-limited and
/// centred horizontally.
Rect mapStageRect(Size size) {
  if (size.isEmpty) return Rect.zero;
  var stageH = size.height * _stageHeightShare;
  var stageW = stageH * _mapAspect;
  if (stageW > size.width) {
    stageW = size.width;
    stageH = stageW / _mapAspect;
  }
  return Rect.fromLTWH(
    (size.width - stageW) / 2,
    (size.height - stageH) / 2,
    stageW,
    stageH,
  );
}

/// Converts a point written in normalised artwork coordinates (0..1) into the
/// map's local coordinates.
Offset _normalisedPoint(Size size, double x, double y) {
  final stage = mapStageRect(size);
  return Offset(stage.left + stage.width * x, stage.top + stage.height * y);
}

/// The painted platforms are wide, shallow ellipses. The marker is sized from
/// the platform's painted height (~9.9% of the artwork width) rather than its
/// width, so the badge always sits inside the stone rim instead of spilling
/// across the road and the scenery.
double _markerDiameter(Rect stage) => (stage.width * 0.115).clamp(34.0, 56.0);

double _avatarSize(Rect stage) => (stage.width * 0.075).clamp(18.0, 30.0);

/// Authored layout for the eight session destinations.
///
/// Values are normalised positions inside the reference artwork, measured from
/// the centres of the eight painted circular platforms. Keeping them in image
/// space means the markers can never drift away from their platforms when the
/// map is resized.
/// Values were measured from the painted platform centres (the middle of the
/// tan fill, inside the stone rim) of the supplied reference artwork.
const Map<int, Offset> sessionMapPositions = {
  1: Offset(0.217, 0.236), // upper-left - the house by the fence
  2: Offset(0.774, 0.252), // upper-right - across the wooden bridge
  3: Offset(0.264, 0.412), // second row, left - below the chapel
  4: Offset(0.731, 0.434), // second row, right - below the school
  5: Offset(0.243, 0.619), // third row, left - by the river bend
  6: Offset(0.743, 0.633), // third row, right - by the barangay hall
  7: Offset(0.266, 0.819), // bottom-left - beside the countryside house
  8: Offset(0.740, 0.827), // bottom-right - at the vegetable garden
};

Offset storyMapPosition(StoryData s, Size size) {
  final authored = sessionMapPositions[s.id];
  if (authored != null) {
    return _normalisedPoint(size, authored.dx, authored.dy);
  }

  // Practice stories may still carry their own authored map position.
  final x = (s.mapPosition['x'] as num?)?.toDouble() ?? 0.5;
  final y = (s.mapPosition['y'] as num?)?.toDouble() ?? 0.5;
  return _normalisedPoint(size, x.clamp(0.08, 0.92), y.clamp(0.10, 0.90));
}

/// Interior waypoints of the painted dirt road, in normalised artwork space.
///
/// The key is the story the leg leaves from. Each list was traced from the
/// centre of the painted road in the supplied reference artwork (centre-weighted
/// path search over the warm dirt colours), then resampled. Including these
/// points makes the Flutter journey follow the actual curves of the illustrated
/// road - including the wooden bridge - instead of cutting across fields between
/// platform centres.
const Map<int, List<Offset>> _roadWaypoints = {
  // 1 -> 2: along the top field and over the wooden bridge.
  1: [
    Offset(0.268, 0.236),
    Offset(0.318, 0.237),
    Offset(0.366, 0.240),
    Offset(0.415, 0.237),
    Offset(0.454, 0.226),
    Offset(0.497, 0.225),
    Offset(0.541, 0.226),
    Offset(0.582, 0.236),
    Offset(0.630, 0.240),
    Offset(0.675, 0.249),
    Offset(0.726, 0.249),
  ],
  // 2 -> 3: the S-bend down past the school, back toward the chapel.
  2: [
    Offset(0.738, 0.271),
    Offset(0.709, 0.294),
    Offset(0.672, 0.312),
    Offset(0.628, 0.322),
    Offset(0.581, 0.328),
    Offset(0.533, 0.332),
    Offset(0.484, 0.335),
    Offset(0.436, 0.339),
    Offset(0.389, 0.343),
    Offset(0.346, 0.354),
    Offset(0.310, 0.375),
    Offset(0.287, 0.398),
  ],
  // 3 -> 4: below the school grounds.
  3: [
    Offset(0.315, 0.411),
    Offset(0.364, 0.414),
    Offset(0.404, 0.426),
    Offset(0.451, 0.433),
    Offset(0.502, 0.433),
    Offset(0.552, 0.434),
    Offset(0.602, 0.435),
    Offset(0.652, 0.434),
    Offset(0.703, 0.434),
  ],
  // 4 -> 5: the long curve down past the hut.
  4: [
    Offset(0.727, 0.462),
    Offset(0.692, 0.477),
    Offset(0.656, 0.497),
    Offset(0.615, 0.512),
    Offset(0.569, 0.518),
    Offset(0.521, 0.523),
    Offset(0.472, 0.525),
    Offset(0.423, 0.528),
    Offset(0.375, 0.532),
    Offset(0.330, 0.539),
    Offset(0.291, 0.556),
    Offset(0.261, 0.578),
    Offset(0.259, 0.606),
  ],
  // 5 -> 6: across the lower field.
  5: [
    Offset(0.293, 0.618),
    Offset(0.341, 0.623),
    Offset(0.379, 0.640),
    Offset(0.430, 0.641),
    Offset(0.480, 0.642),
    Offset(0.531, 0.642),
    Offset(0.582, 0.642),
    Offset(0.629, 0.637),
    Offset(0.677, 0.633),
    Offset(0.728, 0.633),
  ],
  // 6 -> 7: down past the garden.
  6: [
    Offset(0.742, 0.661),
    Offset(0.704, 0.678),
    Offset(0.667, 0.696),
    Offset(0.625, 0.709),
    Offset(0.579, 0.717),
    Offset(0.532, 0.721),
    Offset(0.484, 0.725),
    Offset(0.435, 0.728),
    Offset(0.390, 0.736),
    Offset(0.349, 0.750),
    Offset(0.313, 0.770),
    Offset(0.298, 0.795),
    Offset(0.268, 0.817),
  ],
  // 7 -> 8: the last leg across the bottom of the valley.
  7: [
    Offset(0.317, 0.818),
    Offset(0.368, 0.818),
    Offset(0.417, 0.821),
    Offset(0.457, 0.836),
    Offset(0.507, 0.837),
    Offset(0.558, 0.837),
    Offset(0.607, 0.834),
    Offset(0.652, 0.827),
    Offset(0.703, 0.827),
  ],
};

/// The normalised points a leg follows on the painted road.
List<Offset> _legNodes(
  List<StoryData> stories,
  Size size,
  int fromIndex,
  int toIndex,
) {
  final from = stories[fromIndex];
  final to = stories[toIndex];
  final start = sessionMapPositions[from.id];
  final end = sessionMapPositions[to.id];
  final interior = _roadWaypoints[from.id];
  if (start != null &&
      end != null &&
      interior != null &&
      to.id == from.id + 1) {
    return [
      _normalisedPoint(size, start.dx, start.dy),
      for (final p in interior) _normalisedPoint(size, p.dx, p.dy),
      _normalisedPoint(size, end.dx, end.dy),
    ];
  }
  return [storyMapPosition(from, size), storyMapPosition(to, size)];
}

/// A smooth road through one leg of the journey.
///
/// The authored waypoints are joined with a Catmull-Rom style spline. The first
/// and last stops reflect their single neighbour, so the road leaves and enters
/// each platform in a calm, continuous direction without a straight elbow.
Path _legPath(List<StoryData> stories, Size size, int fromIndex, int toIndex) {
  final points = _legNodes(stories, size, fromIndex, toIndex);
  final path = Path();
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  if (points.length == 1) return path;
  for (var i = 0; i < points.length - 1; i++) {
    final a = points[i];
    final b = points[i + 1];
    final previous = i > 0 ? points[i - 1] : a * 2 - b;
    final next = i + 2 < points.length ? points[i + 2] : b * 2 - a;
    const tension = 0.86;
    final c1 = a + (b - previous) * (tension / 6);
    final c2 = b - (next - a) * (tension / 6);
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
  }
  return path;
}

/// A smooth winding road through the destinations.
///
/// The route has exactly as many stops as [stories] and ends at the last one;
/// there is no boundary connector. Each leg follows its authored road
/// waypoints, so the line is one continuous countryside path rather than a set
/// of straight connectors.
Path trailPath(List<StoryData> stories, Size size) {
  final path = Path();
  if (stories.isEmpty) return path;
  if (stories.length == 1) {
    final p = storyMapPosition(stories.single, size);
    path.moveTo(p.dx, p.dy);
    return path;
  }
  for (var i = 0; i < stories.length - 1; i++) {
    path.addPath(_legPath(stories, size, i, i + 1), Offset.zero);
  }
  return path;
}

/// The road segment between two consecutive session destinations.
Path trailSegmentPath(
  List<StoryData> stories,
  Size size,
  int fromIndex,
  int toIndex,
) {
  if (fromIndex < 0 || toIndex >= stories.length || toIndex != fromIndex + 1) {
    return Path();
  }
  return _legPath(stories, size, fromIndex, toIndex);
}

/// The river's centreline, written in normalised artwork space and traced from
/// the painted water.
const List<Offset> _riverWaypoints = [
  Offset(0.620, 0.135),
  Offset(0.570, 0.155),
  Offset(0.512, 0.180),
  Offset(0.466, 0.210),
  Offset(0.440, 0.240),
  Offset(0.400, 0.265),
  Offset(0.340, 0.285),
  Offset(0.270, 0.300),
  Offset(0.200, 0.325),
  Offset(0.150, 0.355),
  Offset(0.120, 0.395),
  Offset(0.115, 0.440),
  Offset(0.130, 0.485),
  Offset(0.145, 0.525),
  Offset(0.130, 0.570),
  Offset(0.100, 0.615),
  Offset(0.070, 0.660),
  Offset(0.045, 0.700),
];

/// The visible river: born at the top of the valley, through the wooden bridge,
/// then down the west countryside and out through the southwest corner.
///
/// It is exposed for tests and tooling so the water, the road and the markers
/// can be measured against one another instead of drifting apart silently.
Path riverPath(Size size) {
  final path = Path();
  final points = [
    for (final p in _riverWaypoints) _normalisedPoint(size, p.dx, p.dy),
  ];
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  for (var i = 0; i < points.length - 1; i++) {
    final a = points[i];
    final b = points[i + 1];
    final previous = i > 0 ? points[i - 1] : a * 2 - b;
    final next = i + 2 < points.length ? points[i + 2] : b * 2 - a;
    const tension = 0.86;
    final c1 = a + (b - previous) * (tension / 6);
    final c2 = b - (next - a) * (tension / 6);
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
  }
  return path;
}

/// Where the road meets the river, and the road's direction there.
class RiverCrossing {
  final Offset position;

  /// The trail's angle at the crossing, in radians.
  final double angle;

  const RiverCrossing(this.position, this.angle);
}

/// Finds where the road crosses [riverPath].
///
/// Both paths are sampled and the trail points that fall on the water are
/// clustered into single crossings. The result is capped at three entries.
List<RiverCrossing> findRiverRoadCrossings(List<StoryData> stories, Size size) {
  final h = size.height;
  final river = riverPath(size);
  final riverPoints = <Offset>[];
  for (final metric in river.computeMetrics()) {
    for (var d = 0.0; d <= metric.length; d += 3) {
      riverPoints.add(metric.getTangentForOffset(d)!.position);
    }
  }
  if (riverPoints.length < 2) return const [];

  // Half the painted water width, plus a small leeway so the bridge always
  // overhangs the banks instead of ending inside the water.
  final waterHalf = h * 0.010 + 4;
  double distanceToRiver(Offset p) {
    var best = double.infinity;
    for (var i = 0; i < riverPoints.length - 1; i++) {
      final d = _pointToSegmentDistance(p, riverPoints[i], riverPoints[i + 1]);
      if (d < best) best = d;
      if (best <= 1) break;
    }
    return best;
  }

  final crossings = <RiverCrossing>[];
  for (var i = 0; i < stories.length - 1; i++) {
    for (final metric in trailSegmentPath(
      stories,
      size,
      i,
      i + 1,
    ).computeMetrics()) {
      double? runStart;
      const step = 2.0;
      for (var d = 0.0; d <= metric.length; d += step) {
        final p = metric.getTangentForOffset(d)!.position;
        if (distanceToRiver(p) <= waterHalf) {
          runStart ??= d;
        } else if (runStart != null) {
          final mid = (runStart + d) / 2;
          final tangent = metric.getTangentForOffset(mid)!;
          crossings.add(RiverCrossing(tangent.position, tangent.angle));
          runStart = null;
        }
      }
      if (runStart != null) {
        final mid = (runStart + metric.length) / 2;
        final tangent = metric.getTangentForOffset(mid)!;
        crossings.add(RiverCrossing(tangent.position, tangent.angle));
      }
    }
  }
  return crossings.take(3).toList(growable: false);
}

double _pointToSegmentDistance(Offset p, Offset a, Offset b) {
  final ab = b - a;
  final denom = ab.dx * ab.dx + ab.dy * ab.dy;
  if (denom == 0) return (p - a).distance;
  final t = (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / denom).clamp(0.0, 1.0);
  return (a + ab * t - p).distance;
}

// ---------------------------------------------------------------------------
// Travel
// ---------------------------------------------------------------------------

Offset? _pointOnSegment(
  List<StoryData> stories,
  Size size,
  int fromStoryId,
  int toStoryId,
  double t,
) {
  final fromIndex = stories.indexWhere((s) => s.id == fromStoryId);
  final toIndex = stories.indexWhere((s) => s.id == toStoryId);
  if (fromIndex < 0 || toIndex < 0) return null;
  final path = trailSegmentPath(stories, size, fromIndex, toIndex);
  final metrics = path.computeMetrics().toList();
  if (metrics.isEmpty) return storyMapPosition(stories[toIndex], size);
  final metric = metrics.first;
  final distance = metric.length * t.clamp(0.0, 1.0);
  final tangent = metric.getTangentForOffset(distance);
  return tangent?.position ?? storyMapPosition(stories[toIndex], size);
}

class _TravelOverlay extends StatelessWidget {
  final List<StoryData> stories;
  final Size mapSize;
  final AdventureMapTravel travel;
  final Animation<double> progress;
  final bool arrived;
  final bool celebrating;

  const _TravelOverlay({
    required this.stories,
    required this.mapSize,
    required this.travel,
    required this.progress,
    required this.arrived,
    required this.celebrating,
  });

  /// One learner rosette on the road. Kept in one place so the travelling and
  /// celebrating poses cannot drift apart.
  Widget _travelAvatar(Avatar avatar, int i) {
    return Container(
      key: ValueKey('travel-avatar-${i + 1}'),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: QTalesColors.surface.withValues(alpha: 0.92),
        border: Border.all(
          color: i == 0 ? QTalesColors.primary : QTalesColors.secondary,
          width: 1.6,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(1.5),
      child: ClipOval(child: AvatarView(avatar: avatar, size: 24)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: progress,
          builder: (context, _) {
            final t = arrived ? 1.0 : progress.value;
            final pos =
                _pointOnSegment(
                  stories,
                  mapSize,
                  travel.fromStoryId,
                  travel.toStoryId,
                  t,
                ) ??
                storyMapPosition(
                  stories.firstWhere(
                    (s) => s.id == travel.toStoryId,
                    orElse: () => stories.first,
                  ),
                  mapSize,
                );
            final dest = storyMapPosition(
              stories.firstWhere(
                (s) => s.id == travel.toStoryId,
                orElse: () => stories.first,
              ),
              mapSize,
            );
            final bob = arrived
                ? 0.0
                : math.sin(progress.value * math.pi * 8) * 2.0;
            final avatars = travel.avatars.take(2).toList();
            final isPair = avatars.length > 1;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                if (celebrating)
                  Positioned(
                    left: dest.dx - 90,
                    top: dest.dy - 120,
                    width: 180,
                    height: 170,
                    child: const _ArrivalCelebration(),
                  ),
                for (var i = 0; i < avatars.length; i++)
                  Positioned(
                    left: pos.dx + (isPair ? (i == 0 ? -18 : 2) : -14),
                    top: pos.dy - 34 + bob + (isPair && i == 1 ? 2 : 0),
                    width: 28,
                    height: 28,
                    child: celebrating
                        ? _CelebrationHop(
                            delay: i * 0.22,
                            child: _travelAvatar(avatars[i], i),
                          )
                        : _travelAvatar(avatars[i], i),
                  ),
                if (celebrating)
                  Positioned(
                    left: dest.dx - 90,
                    top: dest.dy - 58,
                    width: 180,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: QTalesColors.surface.withValues(alpha: 0.96),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: QTalesColors.goldBright),
                            boxShadow: QTalesShadow.card,
                          ),
                          child: Column(
                            children: [
                              Text(
                                'We made it!',
                                textAlign: TextAlign.center,
                                style: QTalesType.label.copyWith(
                                  color: QTalesColors.primaryInk,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Story ${travel.toStoryId} is ready to explore.',
                                textAlign: TextAlign.center,
                                style: QTalesType.caption.copyWith(
                                  color: QTalesColors.inkSoft,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A short gold ring and a handful of sparks where the pin was tapped.
///
/// It is small on purpose: it should read as the map saying "yes?", not as a
/// second celebration sitting on top of the destination.
class AdventureSelectionBurstPainter extends CustomPainter {
  AdventureSelectionBurstPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final centre = size.center(Offset.zero);
    final shortest = size.shortestSide;
    final fade = 1 - progress;

    // Bold enough to read on a phone at a glance: a thin, faint ring simply
    // disappears against the painting, and then the tap feels unanswered.
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = QTalesColors.goldBright.withValues(alpha: 0.85 * fade)
      ..strokeWidth = 1.8 + 3.4 * fade;
    canvas.drawCircle(centre, shortest * (0.20 + 0.30 * progress), ring);

    // A second, weaker ring trails a beat behind the first.
    final late = (progress - 0.28).clamp(0.0, 1.0);
    if (late > 0) {
      final lateFade = 1 - late;
      ring
        ..color = QTalesColors.goldSoft.withValues(alpha: 0.6 * lateFade)
        ..strokeWidth = 1.4 + 2.4 * lateFade;
      canvas.drawCircle(centre, shortest * (0.10 + 0.26 * late), ring);
    }

    // Eight four-point sparks fly out from the pin and fade.
    final spark = Paint()..color = QTalesColors.goldBright;
    for (var i = 0; i < 8; i++) {
      final angle = i / 8 * math.pi * 2 + math.pi / 8;
      final distance = shortest * (0.12 + 0.34 * progress);
      final point =
          centre + Offset(math.cos(angle), math.sin(angle)) * distance;
      final radius = (4.6 - 2.4 * progress) * (i.isEven ? 1.0 : 0.75);
      if (radius <= 0.15) continue;
      spark.color = (i.isEven ? QTalesColors.goldBright : Colors.white)
          .withValues(alpha: fade);
      canvas.drawPath(_sparkPath(point, radius), spark);
    }
  }

  Path _sparkPath(Offset c, double r) {
    final path = Path();
    path.moveTo(c.dx, c.dy - r);
    path.quadraticBezierTo(c.dx + r * 0.18, c.dy - r * 0.18, c.dx + r, c.dy);
    path.quadraticBezierTo(c.dx + r * 0.18, c.dy + r * 0.18, c.dx, c.dy + r);
    path.quadraticBezierTo(c.dx - r * 0.18, c.dy + r * 0.18, c.dx - r, c.dy);
    path.quadraticBezierTo(c.dx - r * 0.18, c.dy - r * 0.18, c.dx, c.dy - r);
    return path..close();
  }

  @override
  bool shouldRepaint(covariant AdventureSelectionBurstPainter old) =>
      old.progress != progress;
}

/// The confetti colours. Warm, storybook tones that sit beside the painting
/// instead of fighting it.
const List<Color> _confettiColors = <Color>[
  QTalesColors.goldBright,
  QTalesColors.coral,
  QTalesColors.sky,
  QTalesColors.meadow,
  QTalesColors.violet,
  QTalesColors.sunny,
  Colors.white,
];

class _ArrivalCelebration extends StatefulWidget {
  const _ArrivalCelebration();

  @override
  State<_ArrivalCelebration> createState() => _ArrivalCelebrationState();
}

class _ArrivalCelebrationState extends State<_ArrivalCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => CustomPaint(
        key: const ValueKey('map-arrival-celebration'),
        painter: AdventureArrivalBurstPainter(progress: _c.value),
      ),
    );
  }
}

/// Confetti, stars and bouncing gold rings around a newly unlocked stop.
///
/// The burst is a full ring rather than an upward fountain, because the
/// arrival card sits directly above the pin: a ring keeps confetti visible to
/// the left, right and below the message instead of hiding it behind it.
class AdventureArrivalBurstPainter extends CustomPainter {
  AdventureArrivalBurstPainter({required this.progress});

  final double progress;

  static final List<_Confetti> _pieces = _buildConfetti();

  static List<_Confetti> _buildConfetti() {
    final rnd = math.Random(21);
    return List<_Confetti>.generate(26, (i) {
      return _Confetti(
        angle: i / 26 * math.pi * 2 + rnd.nextDouble() * 0.18,
        speed: 0.3 + rnd.nextDouble() * 0.9,
        delay: (i % 6) * 0.03,
        spin: (rnd.nextDouble() - 0.5) * 9,
        width: 4.0 + rnd.nextDouble() * 3.2,
        height: 2.4 + rnd.nextDouble() * 2.4,
        color: _confettiColors[i % _confettiColors.length],
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 32);

    // The warm burst that lights the newly opened stop.
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          QTalesColors.goldBright.withValues(alpha: 0.45),
          QTalesColors.goldSoft.withValues(alpha: 0.12),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 52));
    canvas.drawCircle(center, 52, glow);

    // Two gold rings bounce out of the pin, one after the other.
    for (var k = 0; k < 2; k++) {
      final t = ((progress * 1.35) + k * 0.5) % 1.0;
      final ringFade = (1 - t) * (1 - t);
      if (ringFade < 0.01) continue;
      canvas.drawCircle(
        center,
        size.shortestSide * (0.10 + 0.38 * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8 + 2.4 * (1 - t)
          ..color = QTalesColors.goldBright.withValues(alpha: 0.55 * ringFade),
      );
    }

    // Colourful confetti bursts outward around the stop, then falls with a
    // little spin. The ring keeps it clear of the arrival card.
    for (final piece in _pieces) {
      final span = (progress - piece.delay) / 0.78;
      if (span <= 0) continue;
      final t = span.clamp(0.0, 1.0);
      if (t >= 1) continue;
      final radius =
          size.width * (0.10 + 0.30 * t) + piece.speed * size.height * 0.10 * t;
      final angle = piece.angle + piece.spin * 0.12 * t;
      final p = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy +
            math.sin(angle) * radius * 0.85 +
            size.height * 0.12 * t * t,
      );
      final alpha = (1 - t) * 0.95;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(piece.spin * t * math.pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.width * (1 - 0.20 * t),
            height: piece.height * (1 - 0.20 * t),
          ),
          const Radius.circular(0.8),
        ),
        Paint()..color = piece.color.withValues(alpha: alpha),
      );
      canvas.restore();
    }

    // Stars orbit the stop and bob as they go.
    for (var i = 0; i < 10; i++) {
      final angle = (i / 10) * math.pi * 2 + progress * math.pi * 0.5;
      final r =
          18 +
          (i % 3) * 10 +
          math.sin(progress * math.pi * 2 + i) * 4 +
          math.sin(progress * math.pi * 4).abs() * 3;
      final p = center + Offset(math.cos(angle) * r, math.sin(angle) * r - 10);
      final starR = 3.0 + (i.isEven ? 1.5 : 0.5);
      _star(
        canvas,
        p,
        starR,
        i.isEven ? QTalesColors.goldBright : Colors.white,
      );
    }
  }

  void _star(Canvas canvas, Offset c, double r, Color color) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? r : r * 0.44;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = Offset(
        c.dx + math.cos(a) * radius,
        c.dy + math.sin(a) * radius,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant AdventureArrivalBurstPainter old) =>
      old.progress != progress;
}

class _Confetti {
  const _Confetti({
    required this.angle,
    required this.speed,
    required this.delay,
    required this.spin,
    required this.width,
    required this.height,
    required this.color,
  });

  final double angle;
  final double speed;
  final double delay;
  final double spin;
  final double width;
  final double height;
  final Color color;
}

/// A tiny hop for the arrival avatars while the confetti plays.
class _CelebrationHop extends StatefulWidget {
  const _CelebrationHop({required this.child, this.delay = 0});

  final Widget child;
  final double delay;

  @override
  State<_CelebrationHop> createState() => _CelebrationHopState();
}

class _CelebrationHopState extends State<_CelebrationHop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 640),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = (_c.value + widget.delay) % 1.0;
        // Two calm hops per cycle, landing softly.
        final lift = 3.5 * math.sin(math.pi * t * 2).abs();
        return Transform.translate(offset: Offset(0, -lift), child: child);
      },
    );
  }
}
