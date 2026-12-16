import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/state/skill_analytics.dart';

/// The dashboard must report what the learner actually did. It must not
/// invent a score for work that was never done, and it must not count an
/// unattempted activity as a wrong answer.
void main() {
  LearningState stateWith(Map<String, dynamic> progress) {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    state.studentProgress[ana.id] = progress;
    state.activeStudentId = ana.id;
    return state;
  }

  test('a skill with no answers has no score', () {
    final state = stateWith({
      'stories': <String, dynamic>{},
      'skills': <String, dynamic>{},
      'vocab': <String, dynamic>{},
    });
    final analytics = state.learnerAnalytics(state.activeStudentId);

    expect(analytics.skills, isEmpty);
    expect(analytics.hasEvidence, isFalse);
    expect(analytics.overallAccuracy, isNull);
    expect(analytics.totalQuestions, 0);
  });

  test('the accuracy is correct answers over questions answered', () {
    final state = stateWith({
      'stories': <String, dynamic>{},
      'skills': {
        'main_idea': {'attempts': 3, 'questions': 4, 'correct': 3},
      },
      'vocab': <String, dynamic>{},
    });
    final analytics = state.learnerAnalytics(state.activeStudentId);
    final skill = analytics.skills.firstWhere(
      (s) => s.definition.key == 'main_idea',
    );

    expect(skill.questions, 4);
    expect(skill.correct, 3);
    expect(skill.accuracy, closeTo(0.75, 0.0001));
    expect(skill.hasEvidence, isTrue);
  });

  test('unattempted stories are not counted as wrong answers', () {
    final state = stateWith({
      'stories': {
        '1': {'attempts': 1, 'best': 1.0, 'latest': 1.0, 'completed': true},
      },
      'skills': {
        'main_idea': {'attempts': 1, 'questions': 1, 'correct': 1},
      },
      'vocab': <String, dynamic>{},
    });
    final analytics = state.learnerAnalytics(state.activeStudentId);

    // One question answered, one correct. The seven stories that were never
    // opened do not drag the accuracy down.
    expect(analytics.totalQuestions, 1);
    expect(analytics.totalCorrect, 1);
    expect(analytics.overallAccuracy, 1.0);
    expect(analytics.storiesAttempted, 1);
  });

  test('the learning areas are the ones the content actually uses', () {
    final state = stateWith({
      'stories': <String, dynamic>{},
      'skills': {
        'vocabulary': {'attempts': 1, 'questions': 1, 'correct': 1},
        'sentence_meaning': {'attempts': 1, 'questions': 1, 'correct': 1},
        'main_idea': {'attempts': 1, 'questions': 1, 'correct': 1},
        'detail': {'attempts': 1, 'questions': 1, 'correct': 1},
        'inference': {'attempts': 1, 'questions': 1, 'correct': 1},
        'ordering': {'attempts': 1, 'questions': 1, 'correct': 1},
      },
      'vocab': <String, dynamic>{},
    });
    final analytics = state.learnerAnalytics(state.activeStudentId);
    final categories = analytics.skills
        .map((s) => s.definition.category)
        .toSet();

    expect(
      categories,
      containsAll([
        'Vocabulary knowledge',
        'Sentence structure',
        'Reading comprehension',
        'Contextual understanding',
        'Story sequencing',
      ]),
    );
  });

  test('a skill that is not on the curated list is still shown', () {
    final state = stateWith({
      'stories': <String, dynamic>{},
      'skills': {
        'a_new_skill': {'attempts': 2, 'questions': 2, 'correct': 1},
      },
      'vocab': <String, dynamic>{},
    });
    final analytics = state.learnerAnalytics(state.activeStudentId);

    expect(analytics.skills.length, 1);
    expect(analytics.skills.first.questions, 2);
    expect(analytics.skills.first.definition.category, 'Other skills');
  });

  test('the items that need more practice are named', () {
    final state = stateWith({
      'stories': <String, dynamic>{},
      'skills': {
        'main_idea': {'attempts': 4, 'questions': 4, 'correct': 2},
      },
      'items': {
        'main_idea': {
          's1_main_idea': {'attempts': 4, 'correct': 1},
          's1_detail': {'attempts': 4, 'correct': 4},
        },
      },
      'vocab': <String, dynamic>{},
    });
    final analytics = state.learnerAnalytics(state.activeStudentId);
    final skill = analytics.skills.first;

    expect(skill.weakItems.length, 1);
    expect(skill.weakItems.first.id, 's1_main_idea');
    expect(skill.weakItems.first.attempts, 4);
    expect(skill.weakItems.first.correct, 1);
  });

  test('the recommendation follows the measured result', () {
    // A weak skill must be recommended, a strong one must not.
    final state = stateWith({
      'stories': <String, dynamic>{},
      'skills': {
        'inference': {'attempts': 5, 'questions': 5, 'correct': 1},
        'vocabulary': {'attempts': 5, 'questions': 5, 'correct': 5},
      },
      'vocab': <String, dynamic>{},
    });
    final analytics = state.learnerAnalytics(state.activeStudentId);

    expect(analytics.recommendations.length, 1);
    expect(analytics.recommendations.first.skillKey, 'inference');
    expect(analytics.recommendations.first.title, contains('clues'));
  });

  test('no recommendation is invented when nothing was attempted', () {
    final state = stateWith({
      'stories': <String, dynamic>{},
      'skills': <String, dynamic>{},
      'vocab': <String, dynamic>{},
    });
    final analytics = state.learnerAnalytics(state.activeStudentId);
    expect(analytics.recommendations, isEmpty);
  });

  test('the recent answers show whether the learner is improving', () {
    final state = stateWith({
      'stories': <String, dynamic>{},
      'skills': {
        'detail': {'attempts': 8, 'questions': 8, 'correct': 6},
      },
      'log': [
        {'skill': 'detail', 'correct': false, 'at': 1},
        {'skill': 'detail', 'correct': false, 'at': 2},
        {'skill': 'detail', 'correct': false, 'at': 3},
        {'skill': 'detail', 'correct': false, 'at': 4},
        {'skill': 'detail', 'correct': true, 'at': 5},
        {'skill': 'detail', 'correct': true, 'at': 6},
        {'skill': 'detail', 'correct': true, 'at': 7},
        {'skill': 'detail', 'correct': true, 'at': 8},
      ],
      'vocab': <String, dynamic>{},
    });
    final analytics = state.learnerAnalytics(state.activeStudentId);
    final skill = analytics.skills.first;

    // The five most recent answers are the four right ones and the first
    // wrong one.
    expect(skill.recentAccuracy, closeTo(0.8, 0.0001));
    expect(skill.trend, isNotNull);
    expect(skill.trend!, greaterThan(0));
  });

  test('the recorded answers build the analytics as they happen', () {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;

    state.recordAttempt(1, [
      ResultAttempt(
        activityId: 's1_main_idea',
        skill: 'main_idea',
        type: 'multiple_choice',
        correct: true,
      ),
      ResultAttempt(
        activityId: 's1_detail',
        skill: 'detail',
        type: 'multiple_choice',
        correct: false,
      ),
    ], ana.id);

    final analytics = state.learnerAnalytics(ana.id);
    expect(analytics.totalQuestions, 2);
    expect(analytics.totalCorrect, 1);
    expect(analytics.overallAccuracy, 0.5);
    expect(analytics.storiesAttempted, 1);

    // The weak question is named, so the teacher knows what to revisit.
    final detail = analytics.skills.firstWhere(
      (s) => s.definition.key == 'detail',
    );
    expect(detail.weakItems.first.id, 's1_detail');
  });

  test('the curated skill list has a practice route for every skill', () {
    for (final d in kSkillDefinitions) {
      expect(d.practice, isNotEmpty, reason: d.key);
      expect(d.practiceStoryId, greaterThan(0), reason: d.key);
      expect(d.category, isNotEmpty, reason: d.key);
    }
  });
}
