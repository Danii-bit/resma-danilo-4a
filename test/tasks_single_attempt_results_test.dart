import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/activity_host_screen.dart';
import 'package:q_tales/state/learning_state.dart';

/// Spec: TASKS single-attempt answering and accurate results.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const size = Size(800, 2400);

  Future<void> settle(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 150));
  }

  StoryData twoChoiceStory() => StoryData(
        id: 1,
        title: 'Test',
        requiredScore: 0.8,
        pages: [PageData(text: 'Hi.', illustration: 'house')],
        activities: [
          ActivityData(
            id: 'c1', type: 'multiple_choice', skill: 'detail',
            prompt: 'Q1?', choices: const ['Right', 'Wrong'], answer: 0,
            explanation: 'Because right.',
          ),
          ActivityData(
            id: 'c2', type: 'multiple_choice', skill: 'detail',
            prompt: 'Q2?', choices: const ['Nope', 'Yes'], answer: 1,
            explanation: 'Because yes.',
          ),
        ],
      );

  testWidgets('choice single-attempt: wrong shows correct answer, proceeds, 0 pts; accurate recording', (tester) async {
    tester.view.physicalSize = size; tester.view.devicePixelRatio = 1.0; addTearDown(tester.view.reset);
    final state = LearningState(); state.stories = [twoChoiceStory()];
    final learner = state.createStudent('Ana', 'girl', const Avatar(gender: 'girl'))!; state.activeStudentId = learner.id;
    final routes = <String>[];

    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (c) => Scaffold(body: TextButton(
        onPressed: () => Navigator.of(c).pushNamed('/activity', arguments: {'story_id': 1, 'index': 0, 'results': <Map<String,dynamic>>[]}),
        child: const Text('open')))),
      onGenerateRoute: (s) {
        routes.add(s.name ?? '');
        return MaterialPageRoute(settings: s, builder: (_) {
          if (s.name == '/activity') {
            final args = s.arguments;
            if (args is Map && (args['index'] as int? ?? -1) == 0) return ActivityHostScreen(state: state);
          }
          return Scaffold(body: Text('nav:${s.name}'));
        });
      },
    ));
    await tester.tap(find.text('open')); await settle(tester);
    await tester.tap(find.text('Wrong').first); await settle(tester);
    expect(find.textContaining('Correct answer').evaluate().isNotEmpty || find.textContaining('Right').evaluate().isNotEmpty, isTrue);
    expect(find.textContaining('Your answer').evaluate().isNotEmpty, isTrue);
    await tester.tap(find.widgetWithText(FilledButton, 'Continue').last); await settle(tester); await settle(tester);
    expect(routes.where((r) => r == '/activity').length, greaterThanOrEqualTo(2), reason: 'proceeds to next (no retry required)');
    final log = (state.studentProgress[learner.id]?['log'] as List).cast<Map>();
    expect(log.last['correct'], false);
    expect(log.last['points_earned'], 0);
    expect(log.last['selected_answer'], 'Wrong');
    expect(log.last['correct_answer'], 'Right');
  });

  testWidgets('Partner Mode: responses attributed to correct learner, no leakage', (tester) async {
    tester.view.physicalSize = size; tester.view.devicePixelRatio = 1.0; addTearDown(tester.view.reset);
    final state = LearningState(); state.stories = [twoChoiceStory()];
    state.playMode = PlayMode.partner;
    final elaine = state.createStudent('Elaine', 'girl', const Avatar(gender: 'girl'))!;
    final danilo = state.createStudent('Danilo', 'boy', const Avatar(gender: 'boy'))!;
    state.setActiveStudent(elaine.id);

    await tester.pumpWidget(MaterialApp(
      onGenerateRoute: (s) {
        if (s.name == '/activity') {
          return MaterialPageRoute(
            settings: s,
            builder: (_) => ActivityHostScreen(state: state),
          );
        }
        if (s.name == '/') {
          return MaterialPageRoute(builder: (c) => Scaffold(body: TextButton(
            onPressed: () => Navigator.of(c).pushNamed('/activity', arguments: {'story_id': 1, 'index': 0, 'results': <Map<String,dynamic>>[]}),
            child: const Text('open'))));
        }
        return MaterialPageRoute(settings: s, builder: (_) => Scaffold(body: Text('nav:${s.name}')));
      },
    ));
    await tester.tap(find.text('open')); await settle(tester);
    await tester.tap(find.text('Wrong').first); await settle(tester);
    Finder cont = find.widgetWithText(FilledButton, 'Continue');
    if (cont.evaluate().isEmpty) cont = find.text('Continue');
    await tester.tap(cont.last); await settle(tester);

    final elaineLog = (state.studentProgress[elaine.id]?['log'] as List?)?.cast<Map>() ?? [];
    final daniloLog = (state.studentProgress[danilo.id]?['log'] as List?)?.cast<Map>() ?? [];
    expect(elaineLog.any((e) => e['correct'] == false), isTrue, reason: "Elaine's answer recorded under Elaine");
    expect(daniloLog, isEmpty, reason: 'No leakage to Danilo when Elaine answers');
  });

  test('final results: mixed correct/incorrect, score accurate, completion!=passing, 80% unchanged', () async {
    final state = LearningState();
    state.stories = [StoryData(id: 1, title: 'T', requiredScore: 0.8, pages: const [], activities: const [])];
    final learner = state.createStudent('Ana', 'girl', const Avatar(gender: 'girl'))!;
    expect(state.requiredScore(1), 0.8);

    final results = [
      ResultAttempt(activityId: 'a1', skill: 's', type: 'mc', correct: true, selectedAnswer: 'A', correctAnswer: 'A', learnerId: learner.id),
      ResultAttempt(activityId: 'a2', skill: 's', type: 'mc', correct: false, selectedAnswer: 'B', correctAnswer: 'C', learnerId: learner.id),
      ResultAttempt(activityId: 'a3', skill: 's', type: 'mc', correct: true, selectedAnswer: 'D', correctAnswer: 'D', learnerId: learner.id),
      ResultAttempt(activityId: 'a4', skill: 's', type: 'mc', correct: false, selectedAnswer: 'E', correctAnswer: 'F', learnerId: learner.id),
      ResultAttempt(activityId: 'a5', skill: 's', type: 'mc', correct: true, selectedAnswer: 'G', correctAnswer: 'G', learnerId: learner.id),
    ];
    final summary = state.recordAttempt(1, results, learner.id);
    expect(summary['total'], 5);
    expect(summary['correct'], 3);
    expect((summary['score'] as num).toDouble(), closeTo(0.6, 0.001));
    expect(summary['passed'], isFalse, reason: '60% < 80%: completion!=passing');
    expect(summary['required'], 0.8);
    expect(state.completedStories.contains(1), isFalse);
    final stored = (summary['results'] as List);
    expect(stored.where((r) => (r as ResultAttempt).correct).length, 3);
    expect(stored.where((r) => !(r as ResultAttempt).correct).length, 2);
  });
}
