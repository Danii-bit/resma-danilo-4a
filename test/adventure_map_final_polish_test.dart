import 'package:flutter/material.dart';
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

const _sizes = <Size>[
  Size(360, 560), // compact scrolling canvas on a small phone
  Size(360, 640), // short phone
  Size(390, 688), // standard phone
  Size(390, 844), // tall phone
  Size(430, 776), // larger phone
  Size(430, 932), // large phone
  Size(800, 600), // browser / tablet
  Size(1200, 800), // wide browser
  Size(1440, 900), // wide desktop
];

double _pointToSegmentDistance(Offset p, Offset a, Offset b) {
  final ab = b - a;
  final denom = ab.dx * ab.dx + ab.dy * ab.dy;
  if (denom == 0) return (p - a).distance;
  final t = (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / denom).clamp(0.0, 1.0);
  return (a + ab * t - p).distance;
}

List<Offset> _riverPolyline(Size size) {
  final points = <Offset>[];
  for (final metric in riverPath(size).computeMetrics()) {
    for (var d = 0.0; d <= metric.length; d += 3) {
      points.add(metric.getTangentForOffset(d)!.position);
    }
  }
  return points;
}

double _distanceToRiver(List<Offset> river, Offset p) {
  var best = double.infinity;
  for (var i = 0; i < river.length - 1; i++) {
    final d = _pointToSegmentDistance(p, river[i], river[i + 1]);
    if (d < best) best = d;
    if (best <= 1) break;
  }
  return best;
}

void main() {
  group('Adventure Map river and bridges', () {
    test('the river never touches a destination marker', () {
      final stories = _eightSessions();
      for (final size in _sizes) {
        final river = _riverPolyline(size);
        final positions = stories
            .map((s) => storyMapPosition(s, size))
            .toList();
        for (var i = 0; i < positions.length; i++) {
          final d = _distanceToRiver(river, positions[i]);
          expect(
            d,
            greaterThanOrEqualTo(26),
            reason:
                'Session ${stories[i].id} sits ${d.toStringAsFixed(1)}px '
                'from the river at $size - the marker would not read clearly',
          );
        }
      }
    });

    test('bridges cross the road on the water, clear of every marker', () {
      final stories = _eightSessions();
      for (final size in _sizes) {
        final crossings = findRiverRoadCrossings(stories, size);
        expect(
          crossings,
          isNotEmpty,
          reason: 'The trail must cross the river on a bridge at $size',
        );
        expect(crossings.length, lessThanOrEqualTo(3));
        for (final crossing in crossings) {
          expect(
            crossing.position.dx,
            greaterThanOrEqualTo(0),
            reason: 'Bridge outside the map horizontally at $size',
          );
          expect(
            crossing.position.dx,
            lessThanOrEqualTo(size.width),
            reason: 'Bridge outside the map horizontally at $size',
          );
          expect(
            crossing.position.dy,
            greaterThanOrEqualTo(0),
            reason: 'Bridge outside the map vertically at $size',
          );
          expect(
            crossing.position.dy,
            lessThanOrEqualTo(size.height),
            reason: 'Bridge outside the map vertically at $size',
          );
          for (final story in stories) {
            final pos = storyMapPosition(story, size);
            final d = (crossing.position - pos).distance;
            expect(
              d,
              greaterThanOrEqualTo(56),
              reason: 'The bridge covers Session ${story.id} at $size',
            );
          }
        }
      }
    });

    test('the bridge angle follows the road direction', () {
      final stories = _eightSessions();
      for (final size in _sizes) {
        for (final crossing in findRiverRoadCrossings(stories, size)) {
          // A bridge deck is symmetric, so angle and angle + pi are the same
          // deck. Fold it back to [-pi/2, pi/2] and require a sensible,
          // road-following orientation: anything past ~70 degrees would
          // stand the deck on end.
          var a = crossing.angle % 3.14159;
          if (a > 1.5708) a -= 3.14159;
          expect(
            a.abs(),
            lessThan(1.2),
            reason: 'Bridge deck is rotated too far at $size',
          );
        }
      }
    });
  });
}
