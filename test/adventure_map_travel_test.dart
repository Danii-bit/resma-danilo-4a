import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/story_list_screen.dart';
import 'package:q_tales/state/learning_state.dart';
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

void main() {
  group('Adventure Map travel persistence', () {
    test('seen map travels persist in save dict and restore', () {
      final state = LearningState();
      state.markMapTravelSeen(1, 2);
      expect(state.seenMapTravels.contains('1->2'), isTrue);
      final dict = state.toDict();
      final team = (dict['team'] as Map).cast<String, dynamic>();
      expect(team['seen_map_travels'], contains('1->2'));

      final restored = LearningState();
      restored.fromDict(Map<String, dynamic>.from(dict));
      expect(restored.seenMapTravels.contains('1->2'), isTrue);
    });

    test('legacy saves without travel state do not replay reached unlocks', () {
      final state = LearningState();
      final dict = {
        'version': 3,
        'content_version': 2,
        'play_mode': 'individual',
        'pair_ready': true,
        'player_1': {'name': 'Ana', 'gender': 'girl'},
        'player_2': {'name': '', 'gender': 'boy'},
        'team': {
          'unlocked_story': 3,
          'best_scores': <String, dynamic>{},
          'activity_results': <String, dynamic>{},
          'completed_stories': ['1', '2'],
          'attempts': <String, dynamic>{},
        },
        'rewards': {'stars': 0, 'coins': 0, 'badges': <dynamic>[]},
        'settings': {'music': false, 'sfx': false, 'text_scale': 1.0},
        'students': {
          'active_id': '',
          'next': 1,
          'slots': {'1': '', '2': ''},
          'list': <dynamic>[],
          'progress': <String, dynamic>{},
        },
      };
      state.fromDict(dict);
      expect(state.seenMapTravels.contains('1->2'), isTrue);
      expect(state.seenMapTravels.contains('2->3'), isTrue);
    });
  });

  group('AdventureMapView travel animation', () {
    testWidgets(
      'travels from previous to newly unlocked destination and marks seen',
      (tester) async {
        var completed = false;
        final travel = AdventureMapTravel(
          fromStoryId: 1,
          toStoryId: 2,
          avatars: const [
            Avatar(gender: 'boy'),
            Avatar(gender: 'girl'),
          ],
          onCompleted: () => completed = true,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 800,
                height: 600,
                child: AdventureMapView(
                  stories: _eightSessions(),
                  unlockedStory: 2,
                  completed: const {1},
                  bestScores: const {1: 0.9},
                  player1: const Avatar(gender: 'boy'),
                  player2: const Avatar(gender: 'girl'),
                  active: true,
                  travel: travel,
                  onOpen: (_) {},
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        expect(find.byKey(const ValueKey('travel-avatar-1')), findsOneWidget);
        expect(find.byKey(const ValueKey('travel-avatar-2')), findsOneWidget);

        // Mid-travel: avatars should still be present and moving.
        await tester.pump(const Duration(milliseconds: 1200));
        expect(find.byKey(const ValueKey('travel-avatar-1')), findsOneWidget);

        // Complete travel into celebration.
        await tester.pump(const Duration(milliseconds: 2200));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('We made it!'), findsOneWidget);
        expect(find.text('Story 2 is ready to explore.'), findsOneWidget);

        // Celebration finishes and travel is marked seen/completed once.
        await tester.pump(const Duration(milliseconds: 1800));
        await tester.pump();
        expect(completed, isTrue);
      },
    );

    testWidgets('partner mode moves both configured learner avatars', (
      tester,
    ) async {
      final travel = AdventureMapTravel(
        fromStoryId: 1,
        toStoryId: 2,
        avatars: const [
          Avatar(gender: 'boy', outfit: 'c1'),
          Avatar(gender: 'girl', outfit: 'c2'),
        ],
        onCompleted: () {},
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 600,
              child: AdventureMapView(
                stories: _eightSessions(),
                unlockedStory: 2,
                completed: const {1},
                bestScores: const {},
                player1: const Avatar(gender: 'boy', outfit: 'c1'),
                player2: const Avatar(gender: 'girl', outfit: 'c2'),
                active: true,
                travel: travel,
                onOpen: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('travel-avatar-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('travel-avatar-2')), findsOneWidget);
    });

    testWidgets('reduced motion skips animation and reaches arrival safely', (
      tester,
    ) async {
      var completed = false;
      final travel = AdventureMapTravel(
        fromStoryId: 1,
        toStoryId: 2,
        avatars: const [Avatar(gender: 'boy')],
        onCompleted: () => completed = true,
      );
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 800,
                height: 600,
                child: AdventureMapView(
                  stories: _eightSessions(),
                  unlockedStory: 2,
                  completed: const {1},
                  bestScores: const {},
                  player1: const Avatar(gender: 'boy'),
                  player2: const Avatar(gender: 'girl'),
                  active: true,
                  travel: travel,
                  onOpen: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('We made it!'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1200));
      expect(completed, isTrue);
    });

    testWidgets('all eight destinations are ordered, separated and in bounds', (
      tester,
    ) async {
      final stories = _eightSessions();
      for (final size in const [
        Size(360, 560), // small phone, compact scrolling canvas
        Size(360, 620), // short phone canvas when there is more room
        Size(390, 688), // standard phone
        Size(430, 776), // larger phone
        Size(800, 600), // browser / tablet
        Size(1200, 800), // wide browser
      ]) {
        final positions = stories
            .map((s) => storyMapPosition(s, size))
            .toList();

        for (final p in positions) {
          expect(p.dx, greaterThanOrEqualTo(size.width * 0.08 - 0.01));
          expect(p.dx, lessThanOrEqualTo(size.width * 0.92 + 0.01));
          expect(p.dy, greaterThanOrEqualTo(size.height * 0.235 - 0.01));
          expect(p.dy, lessThanOrEqualTo(size.height * 0.82 + 0.01));
        }

        // The route reads top-to-bottom in Session 1-8 order.
        for (var i = 0; i < positions.length - 1; i++) {
          expect(
            positions[i + 1].dy,
            greaterThan(positions[i].dy),
            reason:
                'Story ${stories[i + 1].id} should sit below story '
                '${stories[i].id} at $size',
          );
        }

        // Markers never collide, even at the most compact map size.
        for (var i = 0; i < positions.length; i++) {
          for (var j = i + 1; j < positions.length; j++) {
            expect(
              (positions[i] - positions[j]).distance,
              greaterThanOrEqualTo(60),
              reason:
                  'Stories ${stories[i].id} and ${stories[j].id} are too '
                  'close at $size',
            );
          }
        }

        // Every consecutive segment exists, starts and ends on its markers,
        // and no unrelated destination sits on the road.
        for (var i = 0; i < stories.length - 1; i++) {
          final metrics = trailSegmentPath(
            stories,
            size,
            i,
            i + 1,
          ).computeMetrics().toList();
          expect(metrics, isNotEmpty);
          final metric = metrics.first;
          final start = metric.getTangentForOffset(0)!.position;
          final end = metric.getTangentForOffset(metric.length)!.position;
          expect((start - positions[i]).distance, lessThan(0.5));
          expect((end - positions[i + 1]).distance, lessThan(0.5));

          for (final (index, story) in stories.indexed) {
            if (index == i || index == i + 1) continue;
            for (var d = 0.0; d <= metric.length; d += 2) {
              final point = metric.getTangentForOffset(d)!.position;
              expect(
                (point - positions[index]).distance,
                greaterThanOrEqualTo(36),
                reason: 'The road passes through story ${story.id} at $size',
              );
            }
          }
        }
      }
    });
  });

  testWidgets('reopening map does not replay already-seen travel', (
    tester,
  ) async {
    final state = LearningState();
    state.stories = _eightSessions();
    state.unlockedStory = 2;
    state.completedStories = {1};
    state.pairReady = true;
    state.playMode = PlayMode.individual;
    state.player1 = PlayerProfile(
      index: 1,
      name: 'Ana',
      gender: 'girl',
      customised: true,
    )..avatar = const Avatar(gender: 'girl');
    state.seenMapTravels = {'1->2'};

    await tester.pumpWidget(MaterialApp(home: StoryListScreen(state: state)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('travel-avatar-1')), findsNothing);
    expect(state.seenMapTravels.contains('1->2'), isTrue);
  });

  testWidgets('short phone scrolls the map instead of covering lower stops', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = LearningState();
    state.stories = _eightSessions();
    state.unlockedStory = 2;
    state.completedStories = {1};
    state.pairReady = true;
    state.playMode = PlayMode.individual;
    state.player1 = PlayerProfile(
      index: 1,
      name: 'Ana',
      gender: 'girl',
      customised: true,
    )..avatar = const Avatar(gender: 'girl');
    state.seenMapTravels = {'1->2'};

    await tester.pumpWidget(MaterialApp(home: StoryListScreen(state: state)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final mapRect = tester.getRect(find.byType(AdventureMapView));
    // The compact canvas keeps every stop well separated and above the
    // bottom navigation on a 360 x 640 phone.
    expect(mapRect.height, greaterThanOrEqualTo(560));
    final last = storyMapPosition(state.stories.last, mapRect.size);
    expect(mapRect.top + last.dy, lessThan(mapRect.bottom));
    // Above the bottom navigation strip on this 360 x 640 phone.
    expect(
      mapRect.top + last.dy,
      lessThan(tester.view.physicalSize.height - 80),
    );

    // The Next Up card flows below the map rather than sitting on top of it.
    final next = tester.getRect(find.text('NEXT UP'));
    expect(next.top, greaterThanOrEqualTo(mapRect.bottom));

    // The page scrolls cleanly to the card with no overflow.
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -420),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Continue Learning'), findsOneWidget);
  });
}
