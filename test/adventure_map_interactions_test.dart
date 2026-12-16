import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/ui/adventure_map_view.dart';

StoryData _session(int id) => StoryData(
  id: id,
  title: 'Session $id',
  session: id,
  isPlaceholder: false,
  contentReady: true,
  environment: 'house',
  mapPosition: {'x': 0.1 + 0.08 * id, 'y': 0.3},
);

List<StoryData> _eightSessions() =>
    List<StoryData>.generate(8, (i) => _session(i + 1));

Widget _map({
  int unlocked = 1,
  Set<int> completed = const <int>{},
  AdventureMapTravel? travel,
  ValueChanged<StoryData>? onOpen,
  bool reduceMotion = false,
}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 390,
          height: 844,
          child: AdventureMapView(
            stories: _eightSessions(),
            unlockedStory: unlocked,
            completed: completed,
            bestScores: const <int, double>{},
            player1: const Avatar(gender: 'boy'),
            player2: const Avatar(gender: 'girl'),
            travel: travel,
            onOpen: onOpen ?? (_) {},
          ),
        ),
      ),
    ),
  );
}

/// Alpha of the cool halo behind a locked pad.
double _lockGlowAlpha(WidgetTester tester, int storyId) {
  final container = tester.widget<Container>(
    find.byKey(ValueKey('map-lock-glow-$storyId')),
  );
  final decoration = container.decoration! as BoxDecoration;
  return decoration.boxShadow!.single.color.a;
}

/// Direction of the cool wash turning over a locked pad.
double _lockWashX(WidgetTester tester, int storyId) {
  final box = tester.widget<DecoratedBox>(
    find.byKey(ValueKey('map-lock-wash-$storyId')),
  );
  final gradient =
      (box.decoration as BoxDecoration).gradient! as LinearGradient;
  return (gradient.begin as Alignment).x;
}

class _Pixels {
  _Pixels(this.bytes, this.width, this.height);

  final List<int> bytes;
  final int width;
  final int height;

  int alpha(int x, int y) => bytes[(y * width + x) * 4 + 3];
  int red(int x, int y) => bytes[(y * width + x) * 4];
  int green(int x, int y) => bytes[(y * width + x) * 4 + 1];
  int blue(int x, int y) => bytes[(y * width + x) * 4 + 2];
}

Future<_Pixels> _paint(CustomPainter painter, Size size) async {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), size);
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.round(), size.height.round());
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  picture.dispose();
  image.dispose();
  return _Pixels(
    data!.buffer.asUint8List(),
    size.width.round(),
    size.height.round(),
  );
}

/// Coarse hue bucket (12 bins) used to prove the confetti is multi-coloured.
int _hue(int r, int g, int b) {
  final maxC = math.max(r, math.max(g, b)).toDouble();
  final minC = math.min(r, math.min(g, b)).toDouble();
  final delta = maxC - minC;
  if (delta == 0) return 0;
  double h;
  if (maxC == r) {
    h = ((g - b) / delta) % 6;
  } else if (maxC == g) {
    h = (b - r) / delta + 2;
  } else {
    h = (r - g) / delta + 4;
  }
  return ((h * 60 + 360) % 360 ~/ 30);
}

void main() {
  testWidgets('locked pads breathe in a muted tone and keep their padlock', (
    tester,
  ) async {
    await tester.pumpWidget(_map(unlocked: 2));
    await tester.pump();

    // Six locked destinations: padlocks, no numbers, no gold.
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(6));
    expect(find.text('1'), findsOneWidget); // current
    expect(find.text('2'), findsOneWidget); // available
    expect(find.text('3'), findsNothing); // still locked

    final glow = <double>[_lockGlowAlpha(tester, 3)];
    final wash = <double>[_lockWashX(tester, 3)];
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 700));
      glow.add(_lockGlowAlpha(tester, 3));
      wash.add(_lockWashX(tester, 3));
    }
    final low = glow.reduce(math.min);
    final high = glow.reduce(math.max);

    // It moves, but stays a quiet slate shimmer far below the current stop's
    // gold halo, so a locked pad can never read as open.
    expect(high - low, greaterThan(0.01));
    expect(high, lessThan(0.24));
    // The cool wash genuinely turns over the pad rather than sitting still.
    expect(wash.reduce(math.max) - wash.reduce(math.min), greaterThan(0.5));
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(6));
    expect(find.text('3'), findsNothing);
  });

  testWidgets('a tap sparkles at the pin, then opens the destination', (
    tester,
  ) async {
    StoryData? opened;
    await tester.pumpWidget(_map(onOpen: (story) => opened = story));
    await tester.pump();

    final box = tester.getRect(find.byType(AdventureMapView));
    final first = storyMapPosition(_eightSessions().first, box.size);
    await tester.tapAt(Offset(box.left + first.dx, box.top + first.dy));
    await tester.pump();

    expect(find.byKey(const ValueKey('map-selection-burst')), findsOneWidget);
    expect(opened, isNull);

    // The burst is not just present, it actually paints warm gold on screen.
    await tester.pump(const Duration(milliseconds: 120));
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('map-selection-burst')),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      var gold = 0;
      for (var i = 0; i < data!.lengthInBytes; i += 4) {
        final r = data.getUint8(i);
        final g = data.getUint8(i + 1);
        final b = data.getUint8(i + 2);
        final a = data.getUint8(i + 3);
        if (a > 40 && r > 150 && g > 110 && b < 190 && r - b > 40) gold++;
      }
      image.dispose();
      expect(gold, greaterThan(60));
    });

    await tester.pump(
      AdventureMapView.selectionBeat + const Duration(milliseconds: 40),
    );
    expect(opened?.id, 1);

    // The sparkle clears itself so it cannot linger over the map.
    await tester.pump(AdventureMapView.selectionBurst);
    await tester.pump();
    expect(find.byKey(const ValueKey('map-selection-burst')), findsNothing);
  });

  testWidgets('the tap burst paints gold sparks that fade', (tester) async {
    await tester.runAsync(() async {
      final early = await _paint(
        AdventureSelectionBurstPainter(progress: 0.25),
        const Size(120, 120),
      );
      final late = await _paint(
        AdventureSelectionBurstPainter(progress: 0.85),
        const Size(120, 120),
      );
      int lit(_Pixels pixels) {
        var count = 0;
        for (var y = 0; y < pixels.height; y++) {
          for (var x = 0; x < pixels.width; x++) {
            if (pixels.alpha(x, y) > 8) count++;
          }
        }
        return count;
      }

      int ink(_Pixels pixels) {
        var total = 0;
        for (var y = 0; y < pixels.height; y++) {
          for (var x = 0; x < pixels.width; x++) {
            total += pixels.alpha(x, y);
          }
        }
        return total;
      }

      expect(lit(early), greaterThan(120));
      // The burst keeps travelling outward but fades as it goes.
      expect(ink(late), lessThan(ink(early)));
    });
  });

  testWidgets(
    'the arrival burst paints colourful confetti all around the pin',
    (tester) async {
      await tester.runAsync(() async {
        final pixels = await _paint(
          AdventureArrivalBurstPainter(progress: 0.35),
          const Size(360, 320),
        );
        // The painter grows its burst from the bottom centre of its box.
        final centreY = 320 - 32;
        var lower = 0;
        var sides = 0;
        final hues = <int>{};
        for (var y = 0; y < pixels.height; y++) {
          for (var x = 0; x < pixels.width; x++) {
            if (pixels.alpha(x, y) < 20) continue;
            final r = pixels.red(x, y);
            final g = pixels.green(x, y);
            final b = pixels.blue(x, y);
            final maxC = math.max(r, math.max(g, b));
            final minC = math.min(r, math.min(g, b));
            if (maxC - minC < 40) continue;
            final hue = _hue(r, g, b);
            hues.add(hue);
            if (y > centreY) lower++;
            if ((x - 180).abs() > 70) sides++;
          }
        }
        // Confetti shows below and beside the pin, in several distinct colours,
        // so the arrival card above it cannot hide the celebration.
        expect(lower, greaterThan(200));
        expect(sides, greaterThan(40));
        expect(hues.length, greaterThanOrEqualTo(4));
      });
    },
  );

  testWidgets('reduced motion opens a destination with no sparkle or wait', (
    tester,
  ) async {
    StoryData? opened;
    await tester.pumpWidget(
      _map(reduceMotion: true, onOpen: (story) => opened = story),
    );
    await tester.pump();

    final box = tester.getRect(find.byType(AdventureMapView));
    final first = storyMapPosition(_eightSessions().first, box.size);
    await tester.tapAt(Offset(box.left + first.dx, box.top + first.dy));
    await tester.pump();

    expect(opened?.id, 1);
    expect(find.byKey(const ValueKey('map-selection-burst')), findsNothing);
  });

  testWidgets('unlocking ends in a celebration around the new destination', (
    tester,
  ) async {
    var completed = false;
    await tester.pumpWidget(
      _map(
        unlocked: 2,
        completed: const <int>{1},
        travel: AdventureMapTravel(
          fromStoryId: 1,
          toStoryId: 2,
          avatars: const <Avatar>[Avatar(gender: 'girl')],
          onCompleted: () => completed = true,
        ),
      ),
    );
    await tester.pump();

    // Mid-journey the learner is on the road, with no celebration yet.
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.byKey(const ValueKey('map-arrival-celebration')), findsNothing);
    expect(find.byKey(const ValueKey('travel-avatar-1')), findsOneWidget);

    // Arrival: confetti and stars play around the unlocked stop while the
    // arrival card is shown.
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('We made it!'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('map-arrival-celebration')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('travel-avatar-1')), findsOneWidget);
    expect(completed, isFalse);

    // The celebration is short; the map then settles onto the new stop.
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pump();
    expect(find.byKey(const ValueKey('map-arrival-celebration')), findsNothing);
    expect(completed, isTrue);
    expect(tester.takeException(), isNull);
  });
}
