import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/games/session_game.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/services/game_session.dart';
import 'package:q_tales/state/learning_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the registry keeps stable, unique ids', () {
    expect(GameRegistry.ids.toSet().length, GameRegistry.ids.length);
    expect(GameRegistry.byId('story_match')!.title, 'Story Match');
    // The eight session games are all registered.
    for (final id in GameRegistry.sessionGames) {
      expect(GameRegistry.ids, contains(id.id));
    }
    expect(GameRegistry.sessionGames.length, 8);
  });

  test('every session supplies the content for its own game', () async {
    final stories = await ContentService().loadStories();
    for (final s in stories.where((s) => s.isSession)) {
      final gid = SessionGame.designatedGame(s.id);
      expect(gid, isNotEmpty, reason: 'session ${s.session} has no game');
      expect(
        GameRegistry.ids,
        contains(gid),
        reason: 'session ${s.session} names an unregistered game',
      );
      final deck = s.gameContent[gid];
      if (s.isAwaitingSource) {
        // A session that is still waiting for its source material says so
        // instead of pretending to have content.
        expect(
          deck,
          isNull,
          reason: 'session ${s.session} has invented content',
        );
        expect(s.contentNote, isNotEmpty);
        continue;
      }
      expect(
        deck,
        isNotNull,
        reason: 'session ${s.session} has no $gid content',
      );
      expect(deck, isA<Map>(), reason: '$gid content is not a block');
      expect((deck as Map).length, greaterThan(0), reason: '$gid is empty');
    }
  });

  test('the extra practice story keeps the older games', () async {
    final stories = await ContentService().loadStories();
    final extra = stories.firstWhere((s) => s.id == 9);
    for (final id in [
      'story_match',
      'reading_hunt',
      'word_quest',
      'build_story',
      'adventure_maze',
      'story_path',
      'clue_collector',
      'story_maker',
    ]) {
      final deck = extra.gameContent[id];
      expect(deck, isNotNull, reason: 'missing $id');
      expect(
        (deck as List).length,
        greaterThan(0),
        reason: '$id has no rounds',
      );
    }
  });

  test(
    'game session scores correctness only and ignores unanswered rounds',
    () {
      final s = GameSession(
        definition: GameRegistry.byId('story_match')!,
        storyId: 1,
        studentId: 's1',
      );
      s.hit();
      s.miss();
      s.useHint();
      expect(s.answered, 2);
      expect(s.score(), 0.5);
      expect(s.hints, 1);
      expect(s.toResult()['completed'], false);

      final empty = GameSession(
        definition: GameRegistry.byId('word_quest')!,
        storyId: 1,
        studentId: 's1',
      );
      expect(empty.score(), 0.0);
    },
  );

  test('every session has its own designated game, in rising difficulty', () {
    expect(SessionGame.audit(), isEmpty);
    expect(SessionGame.isComplete, isTrue);
    final assigned = <String>{};
    for (var id = 1; id <= 8; id++) {
      final gid = SessionGame.designatedGame(id);
      expect(gid, isNotEmpty, reason: 'session $id has no game');
      expect(GameRegistry.ids, contains(gid));
      expect(assigned.add(gid), isTrue, reason: '$gid used twice');
    }
    expect(SessionGame.teaserTitle(1), 'Build the Main Idea');
    expect(SessionGame.teaserTitle(2), '???');
    expect(SessionGame.fullTitle(6), 'Tap to Make a Sentence');
    // The eight session games are the ones the session-flow document names.
    expect(SessionGame.sessionGames, {
      1: 'main_idea_board',
      2: 'word_search',
      3: 'picture_order',
      4: 'word_hunt',
      5: 'word_garden',
      6: 'sentence_builder',
      7: 'mission_board',
      8: 'treasure_quest',
    });
  });

  test('game results are recorded per learner and never unlock a story', () {
    final s = LearningState();
    s.stories = [
      StoryData(
        id: 1,
        title: 'A',
        requiredScore: 0.8,
        pages: [PageData(text: 'x', illustration: 'river')],
        activities: const [],
      ),
      StoryData(
        id: 2,
        title: 'B',
        requiredScore: 0.8,
        pages: [PageData(text: 'x', illustration: 'river')],
        activities: const [],
      ),
    ];
    s.students.add(StudentRecord(id: 's1', name: 'Ana'));
    s.students.add(StudentRecord(id: 's2', name: 'Maria'));
    s.activeStudentId = 's1';

    GameResult make(String id) => GameResult(
      gameId: 'story_match',
      storyId: 1,
      studentId: id,
      score: 1.0,
      attempts: 4,
      correct: 4,
      incorrect: 0,
      hints: 0,
      completed: true,
      skillsTrained: const ['sentence_meaning'],
    );

    s.recordGameResult(make('s1'));
    s.recordGameResult(make('s2'));

    expect(s.unlockedStory, 1, reason: 'games must never unlock a story');
    expect(s.completedStories, isEmpty);
    final g1 = (s.studentProgress['s1']!['games'] as Map)['story_match'] as Map;
    final g2 = (s.studentProgress['s2']!['games'] as Map)['story_match'] as Map;
    expect(g1['plays'], 1);
    expect(g2['plays'], 1);
    expect(s.studentProgress['s1']!['games_by_story'], isNotEmpty);
  });
}
