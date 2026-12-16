import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/ui/adventure_map_life.dart';
import 'package:q_tales/ui/adventure_map_life_geometry.dart';
import 'package:q_tales/ui/adventure_map_view.dart';

/// The approved artwork is 941 x 1672. Crop rectangles and the PNGs derived
/// from them are both expressed against this fixed canvas.
const double _artWidth = 941;
const double _artHeight = 1672;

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

Widget _life({bool active = true, bool reduceMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(body: AdventureMapLife(active: active)),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ambient life assets', () {
    testWidgets('every foliage crop is a transparent, undistorted PNG', (
      tester,
    ) async {
      await tester.runAsync(() async {
        expect(adventureMapFoliage, hasLength(10));
        for (final overlay in adventureMapFoliage) {
          final data = await rootBundle.load(overlay.asset);
          expect(
            data.lengthInBytes,
            greaterThan(1000),
            reason: '${overlay.asset} is missing or empty',
          );

          final codec = await ui.instantiateImageCodec(
            data.buffer.asUint8List(),
          );
          final frame = await codec.getNextFrame();
          final image = frame.image;
          addTearDown(image.dispose);
          addTearDown(codec.dispose);

          // The PNG must cover exactly the rectangle it is painted into.
          // Otherwise the painting would be stretched or cropped when the
          // crop is laid back over the artwork.
          expect(
            image.width,
            closeTo(overlay.rect.width * _artWidth, 1.0),
            reason: '${overlay.asset} width no longer matches its rect',
          );
          expect(
            image.height,
            closeTo(overlay.rect.height * _artHeight, 1.0),
            reason: '${overlay.asset} height no longer matches its rect',
          );

          final rgba = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          expect(rgba, isNotNull);
          final bytes = rgba!.buffer.asUint8List();
          final pixelCount = bytes.length ~/ 4;

          var transparent = 0;
          for (var i = 3; i < bytes.length; i += 4) {
            if (bytes[i] == 0) transparent++;
          }
          expect(
            transparent,
            greaterThan(0),
            reason: '${overlay.asset} should be a cut-out, not a square',
          );
          expect(
            transparent / pixelCount,
            greaterThan(0.01),
            reason: '${overlay.asset} keeps too much background',
          );

          // The feathered border must be fully transparent so the crop fades
          // into the painting rather than showing a rectangle.
          int alphaAt(int x, int y) => bytes[(y * image.width + x) * 4 + 3];
          for (final corner in <Offset>[
            Offset.zero,
            Offset(image.width - 1, 0),
            Offset(0, image.height - 1),
            Offset(image.width - 1, image.height - 1),
          ]) {
            expect(
              alphaAt(corner.dx.toInt(), corner.dy.toInt()),
              0,
              reason: '${overlay.asset} must fade out at its corners',
            );
          }

          // The sway pivot is the base of the plant inside its own crop.
          expect(
            overlay.rect.inflate(0.01).contains(overlay.pivot),
            isTrue,
            reason: '${overlay.asset} pivots outside its crop',
          );
          expect(overlay.maxAngle, greaterThan(0));
          expect(overlay.period, greaterThan(0));
          // Every sway period divides the shared 120 s clock, so the scene
          // returns to its starting pose without a visible jump.
          final cycles = 120 / overlay.period;
          expect(
            cycles,
            closeTo(cycles.roundToDouble(), 1e-9),
            reason: '${overlay.asset} period does not fit the ambient loop',
          );
        }
      });
    });
  });

  group('river clip geometry', () {
    test('silhouette and flow axis stay on the painting', () {
      expect(adventureMapRiverClip, isNotEmpty);
      var points = 0;
      var minX = 1.0;
      var maxX = 0.0;
      var minY = 1.0;
      var maxY = 0.0;
      for (final contour in adventureMapRiverClip) {
        expect(contour.length, greaterThanOrEqualTo(3));
        for (final point in contour) {
          expect(point.dx, inInclusiveRange(0, 1));
          expect(point.dy, inInclusiveRange(0, 1));
          minX = point.dx < minX ? point.dx : minX;
          maxX = point.dx > maxX ? point.dx : maxX;
          minY = point.dy < minY ? point.dy : minY;
          maxY = point.dy > maxY ? point.dy : maxY;
          points++;
        }
      }
      expect(points, greaterThan(200));
      expect(maxX - minX, greaterThan(0.5));
      expect(maxY - minY, greaterThan(0.4));

      expect(adventureMapRiverFlow.length, greaterThanOrEqualTo(2));
      var length = 0.0;
      for (var i = 0; i < adventureMapRiverFlow.length; i++) {
        final point = adventureMapRiverFlow[i];
        expect(point.dx, inInclusiveRange(0, 1));
        expect(point.dy, inInclusiveRange(0, 1));
        if (i > 0) {
          length += (point - adventureMapRiverFlow[i - 1]).distance;
        }
      }
      // The flow axis must be long enough to carry highlights down the river.
      expect(length, greaterThan(0.5));
    });
  });

  group('ambient clock', () {
    testWidgets('runs while the map is active and never takes a tap', (
      tester,
    ) async {
      await tester.pumpWidget(_life());
      await tester.pump();

      final state = tester.state<AdventureMapLifeState>(
        find.byType(AdventureMapLife),
      );
      expect(state.isAnimating, isTrue);
      expect(tester.binding.hasScheduledFrame, isTrue);

      expect(find.byKey(const ValueKey('adventure-map-life')), findsOneWidget);
      final overlay = tester.widget<IgnorePointer>(
        find.byKey(const ValueKey('adventure-map-life')),
      );
      expect(overlay.ignoring, isTrue);
    });

    testWidgets('pauses when another route covers the map, then resumes', (
      tester,
    ) async {
      await tester.pumpWidget(_life());
      await tester.pump();
      final state = tester.state<AdventureMapLifeState>(
        find.byType(AdventureMapLife),
      );
      expect(state.isAnimating, isTrue);

      await tester.pumpWidget(_life(active: false));
      await tester.pump();
      expect(state.isAnimating, isFalse);

      await tester.pumpWidget(_life(active: true));
      await tester.pump();
      expect(state.isAnimating, isTrue);
    });

    testWidgets('stays still under reduced motion', (tester) async {
      await tester.pumpWidget(_life(reduceMotion: true));
      await tester.pump();

      final state = tester.state<AdventureMapLifeState>(
        find.byType(AdventureMapLife),
      );
      expect(state.isAnimating, isFalse);
      expect(find.byKey(const ValueKey('adventure-map-life')), findsNothing);

      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('stays still when a TickerMode ancestor turns it off', (
      tester,
    ) async {
      Widget build({required bool enabled}) => MaterialApp(
        home: TickerMode(
          enabled: enabled,
          child: const Scaffold(body: AdventureMapLife()),
        ),
      );

      await tester.pumpWidget(build(enabled: false));
      final state = tester.state<AdventureMapLifeState>(
        find.byType(AdventureMapLife),
      );
      expect(state.isAnimating, isFalse);

      await tester.pumpWidget(build(enabled: true));
      await tester.pump();
      expect(state.isAnimating, isTrue);
    });

    testWidgets('pauses while the app is in the background', (tester) async {
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await tester.pumpWidget(_life());
      await tester.pump();
      final state = tester.state<AdventureMapLifeState>(
        find.byType(AdventureMapLife),
      );
      expect(state.isAnimating, isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(state.isAnimating, isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(state.isAnimating, isTrue);
    });
  });

  group('map integration', () {
    testWidgets('markers stay tappable above the animated overlay', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final state = LearningState()..stories = _eightSessions();
      StoryData? opened;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdventureMapView(
              stories: state.stories,
              unlockedStory: 1,
              completed: const {},
              bestScores: const {},
              player1: state.player1.avatar,
              player2: state.player2.avatar,
              onOpen: (story) => opened = story,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AdventureMapLife), findsOneWidget);

      final box = tester.getRect(find.byType(AdventureMapView));
      final first = storyMapPosition(state.stories.first, box.size);
      await tester.tapAt(Offset(box.left + first.dx, box.top + first.dy + 8));
      await tester.pump();
      // The tap sparkle plays for one short beat before the destination opens.
      expect(find.byKey(const ValueKey('map-selection-burst')), findsOneWidget);
      await tester.pump(
        AdventureMapView.selectionBeat + const Duration(milliseconds: 40),
      );
      expect(opened?.id, 1);

      // A far destination must also resolve exactly; the story list screen is
      // what explains a lock, so the map itself still reports the hit.
      final far = storyMapPosition(state.stories[7], box.size);
      await tester.tapAt(Offset(box.left + far.dx, box.top + far.dy + 8));
      await tester.pump();
      await tester.pump(AdventureMapView.selectionBeat);
      expect(opened?.id, 8);
      expect(tester.takeException(), isNull);
    });
  });
}
