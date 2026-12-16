import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/activity_host_screen.dart';
import 'package:q_tales/state/learning_state.dart';

StoryData _load(int n) => StoryData.fromJson(
    json.decode(File(n <= 9 ? 'assets/sessions/session_0$n.json' : 'assets/sessions/session_$n.json').readAsStringSync()) as Map<String, dynamic>);

Future<void> _settle(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
  await t.pump(const Duration(milliseconds: 150));
}

Future<void> _dismissFeedback(WidgetTester t) async {
  await _settle(t);
  Finder b = find.widgetWithText(FilledButton, 'Continue');
  if (b.evaluate().isEmpty) b = find.text('Continue');
  if (b.evaluate().isEmpty) b = find.byType(FilledButton);
  if (b.evaluate().isNotEmpty) {
    await t.ensureVisible(b.last);
    await t.tap(b.last, warnIfMissed: false);
    await _settle(t); await _settle(t);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const size = Size(800, 2400);

  Future<(LearningState, String, List<String>)> runChoice(WidgetTester t, int session, int index, bool pickCorrect) async {
    t.view.physicalSize = size; t.view.devicePixelRatio = 1.0; addTearDown(t.view.reset);
    final story = _load(session);
    final state = LearningState(); state.stories = [story];
    final learner = state.createStudent('Ana', 'girl', const Avatar(gender: 'girl'))!; state.activeStudentId = learner.id;
    final act = story.activities[index];
    final routes = <String>[];
    final prior = <Map<String,dynamic>>[for (var i=0;i<index;i++) {'activity_id': story.activities[i].id,'skill':story.activities[i].skill,'type':story.activities[i].type,'correct':true}];
    await t.pumpWidget(MaterialApp(
      home: Builder(builder: (c) => Scaffold(body: TextButton(
        onPressed: () => Navigator.of(c).pushNamed('/activity', arguments: {'story_id': story.id, 'index': index, 'results': prior}),
        child: const Text('open')))),
      onGenerateRoute: (settings) {
        routes.add(settings.name ?? '');
        return MaterialPageRoute(settings: settings, builder: (_) => settings.name == '/activity'
            ? ActivityHostScreen(state: state) : Scaffold(body: Text('nav:${settings.name}')));
      },
    ));
    await t.tap(find.text('open')); await _settle(t);
    expect(find.text(act.prompt), findsWidgets);
    final correctText = act.choices[act.answer];
    final wrongText = act.choices.firstWhere((c) => c != correctText);
    await t.ensureVisible(find.text(pickCorrect ? correctText : wrongText).first);
    await t.tap(find.text(pickCorrect ? correctText : wrongText).first, warnIfMissed: false);
    await _settle(t);
    // Single-attempt feedback: correct="Great Job!", incorrect shows "Not quite" and correct answer
    if (pickCorrect) {
      expect(find.text('Great Job!'), findsWidgets);
    } else {
      expect(find.textContaining('Not quite').evaluate().isNotEmpty || find.textContaining('Correct answer').evaluate().isNotEmpty, isTrue,
          reason: 'Incorrect feedback shows correct answer');
    }
    await _dismissFeedback(t);
    // Single attempt: proceeds after wrong (no retry required)
    expect(routes.any((r) => r != '/activity' && r.isNotEmpty) || routes.length > 1, isTrue,
        reason: 'Must proceed after answer');
    return (state, learner.id, routes);
  }

  testWidgets('S2 multiple choice single-attempt: wrong recorded (0 pts, proceeds), correct recorded', (tester) async {
    final (state, lid, _) = await runChoice(tester, 2, 0, false);
    final log = (state.studentProgress[lid]?['log'] as List?)?.cast<Map>() ?? [];
    expect(log.last['correct'], false);
    expect(log.last['points_earned'], 0);
  });
  testWidgets('S2 multiple choice: correct earns point', (tester) async {
    final (state, lid, _) = await runChoice(tester, 2, 0, true);
    final log = (state.studentProgress[lid]?['log'] as List?)?.cast<Map>() ?? [];
    expect(log.last['correct'], true);
    expect(log.last['points_earned'], 1);
  });

  testWidgets('S3 choice activity single-attempt: wrong proceeds and recorded accurately', (tester) async {
    final (state, lid, _) = await runChoice(tester, 3, 1, false);
    expect(((state.studentProgress[lid]?['log'] as List).last as Map)['correct'], false);
  });

  testWidgets('S8 choice activity single-attempt: wrong proceeds and recorded accurately', (tester) async {
    final (stateW, lidW, _) = await runChoice(tester, 8, 0, false);
    expect(((stateW.studentProgress[lidW]?['log'] as List).last as Map)['correct'], false);
  });
}
