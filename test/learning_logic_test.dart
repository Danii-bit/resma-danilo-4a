import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/state/learning_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('story text strips known markup but keeps real content brackets', () {
    expect(StoryText.plain('On [url]Market[/url] day'), 'On Market day');
    expect(StoryText.plain('A [sic] note'), 'A [sic] note');
    expect(StoryText.plain('Line one [b]bold[/b] line'), 'Line one bold line');
  });

  test('content bundle loads the eight sessions and the extra story', () async {
    final stories = await ContentService().loadStories();
    expect(stories.length, 9);
    final s1 = stories.firstWhere((s) => s.id == 1);
    expect(s1.session, 1);
    expect(s1.title, 'A Loving Family');
    expect(s1.pages.length, 4);
    expect(s1.activities.length, 5);
    expect(s1.requiredScore, 0.8);
    // All eight sessions carry the client's source material, and the extra
    // practice story sits outside the sequence. Nothing is left pending.
    expect(stories.where((s) => s.contentReady).length, 9);
    expect(stories.where((s) => s.isAwaitingSource).length, 0);
    expect(stories.where((s) => s.isSession).length, 8);
  });

  test('the extra practice story stays open outside the sequence', () async {
    final stories = await ContentService().loadStories();
    final state = LearningState()..stories = stories;

    expect(state.storyState(1), 'unlocked');
    expect(state.storyState(2), 'locked');
    expect(state.storyState(9), 'unlocked');
  });

  group('scoring and progression', () {
    StoryData story() => StoryData(
      id: 1,
      title: 'Test Story',
      requiredScore: 0.8,
      pages: [PageData(text: 'Once.', illustration: 'river')],
      activities: const [],
    );

    LearningState freshState() {
      final s = LearningState();
      s.stories = [story(), story().copyWithId(2)];
      return s;
    }

    test('80% passes and unlocks the next story', () {
      final s = freshState();
      final results = [
        ResultAttempt(
          activityId: 'a1',
          skill: 'main_idea',
          type: 'main_idea',
          correct: true,
        ),
        ResultAttempt(
          activityId: 'a2',
          skill: 'detail',
          type: 'detail',
          correct: true,
        ),
        ResultAttempt(
          activityId: 'a3',
          skill: 'ordering',
          type: 'ordering',
          correct: true,
        ),
        ResultAttempt(
          activityId: 'a4',
          skill: 'sentence_meaning',
          type: 'sentence_meaning',
          correct: true,
        ),
        ResultAttempt(
          activityId: 'a5',
          skill: 'inference',
          type: 'inference',
          correct: false,
        ),
      ];
      final summary = s.recordAttempt(1, results);
      expect(summary['score'], 0.8);
      expect(summary['passed'], true);
      expect(s.unlockedStory, 2);
    });

    test('replays cannot farm rewards', () {
      final s = freshState();
      s.students.add(StudentRecord(id: 's1', name: 'Ana'));
      s.activeStudentId = 's1';
      s.students.first.avatar = const Avatar();
      final results = List.generate(
        5,
        (i) => ResultAttempt(
          activityId: 'a$i',
          skill: 'main_idea',
          type: 'main_idea',
          correct: true,
        ),
      );
      s.recordAttempt(1, results);
      final stars = s.stars;
      final coins = s.coins;
      for (var i = 0; i < 5; i++) {
        s.recordAttempt(1, results);
      }
      expect(s.stars, stars);
      expect(s.coins, coins);
    });

    test('learner records stay separate', () {
      final s = freshState();
      s.students.add(StudentRecord(id: 's1', name: 'Ana'));
      s.students.add(StudentRecord(id: 's2', name: 'Maria'));
      s.activeStudentId = 's1';
      final results = List.generate(
        5,
        (i) => ResultAttempt(
          activityId: 'a$i',
          skill: 'main_idea',
          type: 'main_idea',
          correct: i < 4,
        ),
      );
      s.recordAttempt(1, results);
      final ana = s.studentSummary('s1');
      s.setActiveStudent('s2');
      s.recordAttempt(
        1,
        List.generate(
          5,
          (i) => ResultAttempt(
            activityId: 'a$i',
            skill: 'main_idea',
            type: 'main_idea',
            correct: i < 2,
          ),
        ),
      );
      expect(s.studentSummary('s1')['correct'], 4);
      expect(s.studentSummary('s2')['correct'], 2);
      expect(ana['completed'], 1);
    });
  });
}

extension on StoryData {
  StoryData copyWithId(int id) => StoryData(
    id: id,
    title: title,
    requiredScore: requiredScore,
    pages: pages,
    activities: activities,
  );
}
