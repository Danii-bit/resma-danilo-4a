import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/activity_host_screen.dart';
import 'package:q_tales/state/learning_state.dart';

/// Regression: TASKS match single-attempt, accurate results, no forced retry.
/// - Learner's actual selection is recorded and visibly marked.
/// - Incorrect: 0 points, shows correct answer + explanation, NO retry, proceed.
/// - Correct: point awarded, feedback, proceed.
/// - Pair locks after answer; completion when ALL pairs answered (mixed OK).
/// - Completion != correctness; results reflect actual performance; no duplicates.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const size = Size(800, 2400);

  LearningState stateWithMatch() {
    final s = LearningState();
    final story = StoryData(
      id: 1,
      title: 'A Loving Family',
      requiredScore: 0.8,
      pages: [PageData(text: 'Once.', illustration: 'house')],
      activities: [
        ActivityData(
          id: 's1_sim_main_idea_or_detail',
          type: 'match',
          skill: 'main_idea',
          prompt: 'Is this the main idea or a supporting detail?',
          matchPairs: [
            MatchPair(
              prompt: 'The family helped one another.',
              options: const ['Main idea', 'Supporting detail'],
              answer: 0,
              explanation: 'This is the main idea.',
            ),
            MatchPair(
              prompt: 'Trexie swept the floor.',
              options: const ['Main idea', 'Supporting detail'],
              answer: 1,
              explanation: 'This is a supporting detail.',
            ),
          ],
        ),
        ActivityData(
          id: 'a2',
          type: 'multiple_choice',
          skill: 'vocabulary',
          prompt: 'Next?',
          choices: const ['ok', 'no'],
          answer: 0,
        ),
      ],
    );
    s.stories = [story];
    final st = s.createStudent('Elaine', 'girl', const Avatar(gender: 'girl'))!;
    s.activeStudentId = st.id;
    return s;
  }

  Future<void> pump(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 350));
    await t.pump(const Duration(milliseconds: 150));
  }

  Finder optionInPair(WidgetTester t, String prompt, String option) {
    final promptFinder = find.text(prompt);
    expect(promptFinder, findsWidgets);
    // options rendered after prompt in the same card context; use nearest-by-text fallback
    var f = find.text(option);
    if (f.evaluate().length > 1 && promptFinder.evaluate().isNotEmpty) {
      // pick the one closest below prompt
      final py = t.getCenter(promptFinder.first).dy;
      Element? best;
      var bestDy = double.infinity;
      for (final el in f.evaluate()) {
        try {
          final dy = t.getCenter(find.byElementPredicate((e) => e == el)).dy - py;
          if (dy > -6 && dy < bestDy) { bestDy = dy; best = el; }
        } catch (_) {}
      }
      if (best != null) return find.byElementPredicate((e) => e == best);
    }
    return f.first;
  }

  testWidgets('single-attempt match: wrong recorded (0 pts), shows correct answer, locks pair, no retry, completes mixed, accurate per-pair results',
      (tester) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final state = stateWithMatch();
    final captured = <List<Map<String, dynamic>>>[];
    final routes = <String>[];

    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).pushNamed('/activity', arguments: {
              'story_id': 1, 'index': 0, 'results': <Map<String, dynamic>>[],
            }),
            child: const Text('open'),
          ),
        ),
      ),
      onGenerateRoute: (settings) {
        routes.add(settings.name ?? '');
        final args = settings.arguments;
        if (args is Map && args['results'] is List) {
          captured.add((args['results'] as List).cast<Map>().map((e) => Map<String, dynamic>.from(e)).toList());
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => settings.name == '/activity'
              ? ActivityHostScreen(state: state)
              : Scaffold(body: Text('nav:${settings.name}')),
        );
      },
    ));
    await tester.tap(find.text('open'));
    await pump(tester);

    final learner = state.activeStudentId;
    // Pair 1: tap WRONG "Supporting detail" (correct is Main idea) — single attempt
    await tester.tap(optionInPair(tester, 'The family helped one another.', 'Supporting detail'), warnIfMissed: false);
    await pump(tester);

    var log = (state.studentProgress[learner]?['log'] as List?)?.cast<Map>() ?? [];
    expect(log.last['correct'], false, reason: 'Wrong tap recorded incorrect');
    expect(log.last['points_earned'], 0, reason: 'Incorrect earns 0 points');
    expect(log.last['selected_answer']?.toString(), contains('Supporting detail'));
    expect(log.last['correct_answer']?.toString(), contains('Main idea'));
    expect(find.textContaining('Your answer: Supporting detail'), findsWidgets);
    expect(find.textContaining('Correct answer: Main idea'), findsWidgets);

    // Pair 1 is locked — tapping correct now must NOT create a new score-increasing record
    final logCountAfterWrong = log.length;
    await tester.tap(optionInPair(tester, 'The family helped one another.', 'Main idea'), warnIfMissed: false);
    await pump(tester);
    log = (state.studentProgress[learner]?['log'] as List?)?.cast<Map>() ?? [];
    expect(log.length, logCountAfterWrong, reason: 'Answered pair must not accept retry/duplicate scoring');

    // Pair 2: answer correctly (single attempt)
    await tester.tap(optionInPair(tester, 'Trexie swept the floor.', 'Supporting detail'), warnIfMissed: false);
    await pump(tester);
    await pump(tester);
    await tester.pump(const Duration(milliseconds: 400));

    // Completion with mixed results (1/2 correct) — must NOT be blocked
    expect(find.textContaining('1 out of 2'), findsWidgets, reason: 'Completion summary shows actual performance');
    Finder cont = find.widgetWithText(FilledButton, 'Continue');
    if (cont.evaluate().isEmpty) cont = find.text('Continue');
    await tester.tap(cont.last, warnIfMissed: false);
    await pump(tester); await pump(tester);

    expect(find.text('Next?'), findsWidgets, reason: 'Progression allowed after mixed completion');
    final all = captured.expand((r) => r).toList();
    final actResults = all.where((r) => r['activity_id'] == 's1_sim_main_idea_or_detail').toList();
    expect(actResults, hasLength(2), reason: 'One ResultAttempt per pair, no duplicates');
    expect(actResults.where((r) => r['correct'] == true).length, 1);
    expect(actResults.where((r) => r['correct'] == false).length, 1);
    for (final r in actResults) {
      expect(r['selected_answer'], isNotNull);
      expect(r['correct_answer'], isNotNull);
      expect(r['points_earned'], r['correct'] == true ? 1 : 0);
      expect(r['learner_id'], learner);
    }
  });

  testWidgets('TASKS match attributes answers to the active learner (single attempt)',
      (tester) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final state = stateWithMatch();
    final elaine = state.students.firstWhere((s) => s.name == 'Elaine').id;
    state.setActiveStudent(elaine);

    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              settings: const RouteSettings(name: '/activity', arguments: {
                'story_id': 1, 'index': 0, 'results': <Map<String, dynamic>>[],
              }),
              builder: (_) => ActivityHostScreen(state: state),
            )),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await pump(tester);

    await tester.tap(optionInPair(tester, 'The family helped one another.', 'Supporting detail'), warnIfMissed: false);
    await pump(tester);
    final log = (state.studentProgress[elaine]?['log'] as List?)?.cast<Map>() ?? [];
    expect(log, isNotEmpty);
    expect(log.last['correct'], false);
    expect(log.last['selected_answer']?.toString(), contains('Supporting detail'));
  });

  testWidgets('match completion does not mean passing; 80% threshold unchanged', (tester) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final state = stateWithMatch();
    expect(state.requiredScore(1), 0.8);
    // Simulate a completed but low-scoring attempt
    final summary = state.recordAttempt(1, [
      ResultAttempt(activityId: 'q1', skill: 's', type: 'mc', correct: true, learnerId: state.activeStudentId),
      ResultAttempt(activityId: 'q2', skill: 's', type: 'mc', correct: false, learnerId: state.activeStudentId),
      ResultAttempt(activityId: 'q3', skill: 's', type: 'mc', correct: false, learnerId: state.activeStudentId),
      ResultAttempt(activityId: 'q4', skill: 's', type: 'mc', correct: false, learnerId: state.activeStudentId),
      ResultAttempt(activityId: 'q5', skill: 's', type: 'mc', correct: false, learnerId: state.activeStudentId),
    ], state.activeStudentId);
    expect(summary['score'], closeTo(0.2, 0.001));
    expect(summary['passed'], isFalse, reason: '20% must not pass 80% threshold');
    expect(summary['required'], 0.8);
    expect(state.completedStories.contains(1), isFalse, reason: 'Below 80% must not unlock/complete story');
    await tester.pump(const Duration(milliseconds: 400)); // flush save timer
  });
}
