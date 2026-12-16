import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/state/learning_state.dart';

/// Q-Tales is built for two learners sharing one device. Every one of them
/// must keep their own learning history, and the pair's shared progress must
/// never be copied into an individual record.
void main() {
  List<ResultAttempt> results(bool correct) => [
    ResultAttempt(
      activityId: 'a1',
      skill: 'main_idea',
      type: 'multiple_choice',
      correct: correct,
    ),
    ResultAttempt(
      activityId: 'a2',
      skill: 'detail',
      type: 'multiple_choice',
      correct: correct,
    ),
  ];

  test('two learners get two different ids', () {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    final ben = state.createStudent('Ben', 'boy', const Avatar(gender: 'boy'))!;

    expect(ana.id, isNot(ben.id));
    expect(state.students.length, 2);
    expect(state.student(ana.id)?.name, 'Ana');
    expect(state.student(ben.id)?.name, 'Ben');
  });

  test('each learner keeps their own answers', () {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    final ben = state.createStudent('Ben', 'boy', const Avatar(gender: 'boy'))!;

    state.recordAttempt(1, results(true), ana.id);
    state.recordAttempt(1, results(false), ben.id);

    final anaSummary = state.studentSummary(ana.id);
    final benSummary = state.studentSummary(ben.id);

    expect(anaSummary['questions'], 2);
    expect(anaSummary['correct'], 2);
    expect(anaSummary['accuracy'], 1.0);

    expect(benSummary['questions'], 2);
    expect(benSummary['correct'], 0);
    expect(benSummary['accuracy'], 0.0);

    // The two records are genuinely separate.
    expect(state.studentProgress[ana.id], isNot(state.studentProgress[ben.id]));
  });

  test('switching learners changes what the dashboard shows', () {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    final ben = state.createStudent('Ben', 'boy', const Avatar(gender: 'boy'))!;

    state.recordAttempt(1, results(true), ana.id);
    state.setActiveStudent(ana.id);
    expect(state.studentSummary(state.activeStudentId)['questions'], 2);

    state.setActiveStudent(ben.id);
    expect(state.activeStudentId, ben.id);
    expect(state.studentSummary(state.activeStudentId)['questions'], 0);
  });

  test('the pair reward is shared, the work is not', () {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    final ben = state.createStudent('Ben', 'boy', const Avatar(gender: 'boy'))!;

    state.recordAttempt(1, results(true), ana.id);

    // The pair earns the star.
    expect(state.stars, 1);
    expect(state.completedStories.contains(1), isTrue);

    // The pair's star is not copied into Ben's record.
    expect(state.studentSummary(ben.id)['completed'], 0);
    expect(state.studentSummary(ana.id)['completed'], 1);
  });

  test('the progress survives a restart', () {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    state.recordAttempt(1, results(true), ana.id);
    state.noteVocabulary('river', ana.id);

    // A restart reads the save back.
    final restarted = LearningState();
    restarted.fromDict(state.toDict());

    expect(restarted.student(ana.id)?.name, 'Ana');
    expect(restarted.studentSummary(ana.id)['questions'], 2);
    expect(restarted.studentSummary(ana.id)['words'], 1);
    expect(restarted.activeStudentId, ana.id);
  });

  test('a save from an older version keeps its progress', () {
    // A save written before the item and log keys existed. It must still load,
    // and the older skill totals must still count.
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    final legacy = {
      'version': 3,
      'students': {
        'active_id': ana.id,
        'next': 2,
        'slots': {'1': ana.id, '2': ''},
        'list': [ana.toJson()],
        'progress': {
          ana.id: {
            'stories': {
              '1': {
                'attempts': 1,
                'best': 1.0,
                'latest': 1.0,
                'completed': true,
              },
            },
            'skills': {
              'main_idea': {'attempts': 1, 'questions': 1, 'correct': 1},
            },
            'vocab': {
              'river': {'opens': 2},
            },
            'history': <Object>[],
            'games': <String, Object>{},
            'games_by_story': <String, Object>{},
          },
        },
      },
    };

    final loaded = LearningState();
    loaded.fromDict(legacy);

    expect(loaded.student(ana.id)?.name, 'Ana');
    expect(loaded.studentSummary(ana.id)['questions'], 1);
    expect(loaded.studentSummary(ana.id)['correct'], 1);
    expect(loaded.studentSummary(ana.id)['words'], 1);
    // The new keys simply start empty for an old save.
    final progress = loaded.studentProgress[ana.id]!;
    expect(progress.containsKey('items'), isFalse);
  });

  test('a damaged learner entry cannot wipe the live progress', () {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    state.recordAttempt(1, results(true), ana.id);

    // A save whose learner list is the wrong shape.
    final broken = state.toDict();
    (broken['students'] as Map)['list'] = 'not a list';

    expect(() => state.fromDict(broken), throwsA(anything));
    // The live record is still there.
    expect(state.studentSummary(ana.id)['questions'], 2);
  });

  test('saving an avatar does not move the work back to the first learner', () {
    // The bug: confirmPair always set the active learner to reader 1, so
    // changing the second child's hairstyle sent all of their work to the
    // first child.
    final state = LearningState();
    state.player1 = PlayerProfile(index: 1, gender: 'girl', name: 'Ana')
      ..customised = true;
    state.player2 = PlayerProfile(index: 2, gender: 'boy', name: 'Ben')
      ..customised = true;
    state.confirmPair();

    final ben = state.students.firstWhere((s) => s.name == 'Ben');

    // The teacher picks Ben.
    state.setActiveStudent(ben.id);
    expect(state.activeStudentId, ben.id);

    // Then the avatar screen is saved again.
    state.confirmPair();
    expect(state.activeStudentId, ben.id, reason: 'the active learner stays');
  });

  test('a rename in the pair setup keeps the history', () {
    // The bug: learners were matched by name, so a slightly different name
    // minted a brand new learner with no history.
    final state = LearningState();
    state.player1 = PlayerProfile(index: 1, gender: 'girl', name: 'Ana')
      ..customised = true;
    state.player2 = PlayerProfile(index: 2, gender: 'boy', name: 'Ben')
      ..customised = true;
    state.confirmPair();

    final ben = state.students.firstWhere((s) => s.name == 'Ben');
    state.recordAttempt(1, results(true), ben.id);
    expect(state.studentSummary(ben.id)['questions'], 2);

    // The teacher corrects the spelling in the pair setup.
    state.player2 = PlayerProfile(index: 2, gender: 'boy', name: 'Benn')
      ..customised = true;
    state.confirmPair();

    expect(state.students.length, 2, reason: 'no duplicate learner');
    final same = state.student(ben.id)!;
    expect(same.name, 'Benn');
    expect(
      state.studentSummary(ben.id)['questions'],
      2,
      reason: 'history kept',
    );
  });

  test('a result for an unknown learner is not thrown away', () {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;

    state.recordGameResult(
      GameResult(
        gameId: 'story_match',
        storyId: 1,
        studentId: 's404', // a learner that no longer exists
        score: 0.5,
        attempts: 4,
        correct: 2,
        incorrect: 2,
        hints: 0,
        completed: true,
        skillsTrained: const ['sentence_meaning'],
      ),
    );

    // The work is filed against the learner that does exist.
    expect(state.studentSummary(ana.id)['questions'], greaterThan(0));
  });

  test('a game result is filed against the learner who played it', () {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    final ben = state.createStudent('Ben', 'boy', const Avatar(gender: 'boy'))!;

    state.recordGameResult(
      GameResult(
        gameId: 'story_match',
        storyId: 1,
        studentId: ben.id,
        score: 1.0,
        attempts: 2,
        correct: 2,
        incorrect: 0,
        hints: 0,
        completed: true,
        skillsTrained: const ['sentence_meaning'],
      ),
    );

    expect(state.studentSummary(ben.id)['questions'], greaterThan(0));
    expect(state.studentSummary(ana.id)['questions'], 0);
  });

  test('the learner is resolved even without an explicit choice', () {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;

    expect(state.resolveLearner(), ana.id);
    expect(state.resolveLearner(''), ana.id);
    expect(state.resolveLearner('nope'), ana.id);
    expect(state.resolveLearner(ana.id), ana.id);
  });

  test('an empty slot never points at a learner that does not exist', () {
    final state = LearningState();
    state.player1 = PlayerProfile(index: 1, gender: 'girl', name: 'Ana')
      ..customised = true;
    state.player2 = PlayerProfile(index: 2, gender: 'boy')..customised = true;
    state.confirmPair();

    expect(state.slotStudent['2'], '');
    expect(state.student(''), isNull);
  });

  test('an answer is kept even when the story is never finished', () {
    // The child answers two questions and then stops. The work must not be
    // lost, because the story summary is only worked out at the end.
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;

    state.recordAnswer(
      storyId: 1,
      activityId: 's1_main_idea',
      skill: 'main_idea',
      type: 'main_idea',
      correct: true,
      studentId: ana.id,
    );
    state.recordAnswer(
      storyId: 1,
      activityId: 's1_detail',
      skill: 'detail',
      type: 'detail',
      correct: false,
      studentId: ana.id,
    );

    final summary = state.studentSummary(ana.id);
    expect(summary['questions'], 2);
    expect(summary['correct'], 1);
    expect(summary['accuracy'], 0.5);

    // The story itself is not counted as finished.
    expect(summary['completed'], 0);
    expect(summary['attempted'], 0);
  });

  test('an answer is not counted twice when the story is finished', () {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;

    final answers = [
      ResultAttempt(
        activityId: 's1_main_idea',
        skill: 'main_idea',
        type: 'main_idea',
        correct: true,
      ),
      ResultAttempt(
        activityId: 's1_detail',
        skill: 'detail',
        type: 'detail',
        correct: false,
      ),
    ];

    // The answers are saved as they are given...
    for (final r in answers) {
      state.recordAnswer(
        storyId: 1,
        activityId: r.activityId,
        skill: r.skill,
        type: r.type,
        correct: r.correct,
        studentId: ana.id,
      );
    }
    // ...and the finished story is recorded once.
    state.recordAttempt(1, answers, ana.id);

    final summary = state.studentSummary(ana.id);
    expect(summary['questions'], 2, reason: 'no double counting');
    expect(summary['correct'], 1);
    expect(summary['completed'], 0, reason: 'half right is not a pass');
    expect(summary['attempted'], 1);
  });

  test('a story recorded without the answers still counts them', () {
    // The older path, kept working for a save written by an earlier version.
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
        type: 'main_idea',
        correct: true,
      ),
    ], ana.id);

    expect(state.studentSummary(ana.id)['questions'], 1);
    expect(state.studentSummary(ana.id)['correct'], 1);
  });
}
