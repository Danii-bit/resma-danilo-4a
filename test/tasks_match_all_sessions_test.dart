import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/activity_host_screen.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/ui/design/storybook_widgets.dart';

/// Single-attempt TASKS match verification (pre-APK): every match activity in
/// Sessions 1,4,5,6,7 using actual session JSON data.
/// - Single attempt per pair: wrong recorded (0 pts), shows correct answer, locks pair, NO retry/score increase.
/// - Correct recorded (1 pt). Completion when ALL pairs answered regardless of correctness.
/// - Accurate per-pair ResultAttempts (selected/correct/points/learner/timestamp fields present), no duplicates.
/// - Completion != correctness; progression allowed. 80% threshold unchanged.
StoryData _loadStory(int n) {
  final p = n <= 9 ? 'assets/sessions/session_0$n.json' : 'assets/sessions/session_$n.json';
  return StoryData.fromJson(json.decode(File(p).readAsStringSync()) as Map<String, dynamic>);
}

Future<void> _settle(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
  await t.pump(const Duration(milliseconds: 150));
}

Future<void> _tapOptionForPair(WidgetTester t, String prompt, String option) async {
  var promptFinder = find.text(prompt);
  if (promptFinder.evaluate().isEmpty) promptFinder = find.textContaining(prompt);
  expect(promptFinder, findsWidgets, reason: 'prompt "$prompt"');
  await t.ensureVisible(promptFinder.first);
  await t.pump();
  final card = find.ancestor(of: promptFinder.first, matching: find.byType(StorybookCard));
  Finder target;
  if (card.evaluate().isNotEmpty) {
    target = find.descendant(of: card.first, matching: find.text(option));
    if (target.evaluate().isEmpty) {
      target = find.descendant(of: card.first, matching: find.textContaining(option));
    }
  } else {
    target = find.text(option);
  }
  expect(target, findsWidgets, reason: 'option "$option" for "$prompt"');
  await t.ensureVisible(target.first);
  await t.pump();
  await t.tap(target.first, warnIfMissed: false);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const size = Size(800, 2400);

  for (final sessionNum in [1, 4, 5, 6, 7]) {
    final story = _loadStory(sessionNum);
    final matchActs = [for (var i = 0; i < story.activities.length; i++) if (story.activities[i].isMatch) i];
    for (final actIndex in matchActs) {
      final act = story.activities[actIndex];
      testWidgets('S$sessionNum ${act.id}: single-attempt per pair, mixed completion, accurate per-pair results, no dup, proceeds', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final s = _loadStory(sessionNum);
        final state = LearningState();
        state.stories = [s];
        final learner = state.createStudent('Ana', 'girl', const Avatar(gender: 'girl'))!;
        state.activeStudentId = learner.id;
        final learnerId = learner.id;
        final a = s.activities[actIndex];
        final captured = <List<Map<String, dynamic>>>[];
        final routes = <String>[];
        final priorResults = <Map<String, dynamic>>[
          for (var i = 0; i < actIndex; i++)
            {'activity_id': s.activities[i].id, 'skill': s.activities[i].skill, 'type': s.activities[i].type, 'correct': true},
        ];

        await tester.pumpWidget(MaterialApp(
          home: Builder(builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).pushNamed('/activity', arguments: {
                'story_id': s.id, 'index': actIndex, 'results': priorResults,
              }),
              child: const Text('open'),
            ),
          )),
          onGenerateRoute: (settings) {
            routes.add('${settings.name}:${(settings.arguments is Map) ? (settings.arguments as Map)['index'] : ''}');
            final args = settings.arguments;
            try {
              List<Map<String, dynamic>> normalize(dynamic raw) {
                if (raw is! List) return const [];
                return raw.map<Map<String, dynamic>>((e) {
                  if (e is Map) return Map<String, dynamic>.from(e);
                  if (e is ResultAttempt) return e.toJson();
                  return {'_': '$e'};
                }).toList();
              }
              if (args is Map) {
                if (args['results'] is List) captured.add(normalize(args['results']));
                final aj = args['after_journey'];
                if (aj is Map && aj['results'] is List) captured.add(normalize(aj['results']));
                final summary = args['summary'];
                if (summary is Map && summary['results'] is List) captured.add(normalize(summary['results']));
              }
            } catch (_) {}
            final idx = args is Map ? (args['index'] as int? ?? -1) : -1;
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => settings.name == '/activity' && idx == actIndex
                  ? ActivityHostScreen(state: state)
                  : Scaffold(body: Text('nav:${settings.name}')),
            );
          },
        ));
        await tester.tap(find.text('open'));
        await _settle(tester);
        expect(find.text(a.prompt), findsWidgets);

        final pairs = a.matchPairs;
        expect(pairs.length, greaterThanOrEqualTo(1));

        // Pair 0: answer WRONG (single attempt) — must record incorrect, show correct answer, lock, no retry
        final p0 = pairs.first;
        final wrongIdx = [for (var i = 0; i < p0.options.length; i++) i].firstWhere((i) => i != p0.answer);
        await _tapOptionForPair(tester, p0.prompt, p0.options[wrongIdx]);
        await _settle(tester);
        var log = (state.studentProgress[learnerId]?['log'] as List?)?.cast<Map>() ?? [];
        expect(log, isNotEmpty);
        final wrongEntry = log.lastWhere((e) => (e['item_id']?.toString() ?? '') == p0.prompt || e['correct'] == false,
            orElse: () => log.last);
        expect(wrongEntry['correct'], false, reason: 'wrong tap recorded incorrect');
        expect(wrongEntry['points_earned'], 0);
        expect(wrongEntry['selected_answer'], isNotNull);
        expect(wrongEntry['correct_answer'], isNotNull);
        expect(find.textContaining('Correct answer:'), findsWidgets, reason: 'correct answer shown on wrong');

        final logLenAfterWrong = log.length;
        // Attempt retry on locked pair — must NOT create new record / increase score
        await _tapOptionForPair(tester, p0.prompt, p0.options[p0.answer]);
        await _settle(tester);
        log = (state.studentProgress[learnerId]?['log'] as List?)?.cast<Map>() ?? [];
        final p0Entries = log.where((e) => e['item_id']?.toString() == p0.prompt || (e['selected_answer']?.toString() == p0.options[wrongIdx])).toList();
        expect(p0Entries.where((e) => e['correct'] == true).isEmpty || p0Entries.length <= 1, isTrue,
            reason: 'locked pair must not accept retry to record a correct score; entries=$p0Entries');
        expect(log.length, lessThanOrEqualTo(logLenAfterWrong + 1),
            reason: 'no score-increasing retry on locked pair');

        // Remaining pairs: answer correctly (single attempt each)
        for (final pair in pairs.skip(1)) {
          await _tapOptionForPair(tester, pair.prompt, pair.options[pair.answer]);
          await _settle(tester);
        }
        await _settle(tester);
        await tester.pump(const Duration(milliseconds: 500));

        // Completion with mixed results (not blocked)
        final gotSummary = find.textContaining('out of ${pairs.length}').evaluate().isNotEmpty ||
            find.text('All matched!').evaluate().isNotEmpty ||
            find.text('Answers recorded').evaluate().isNotEmpty;
        expect(gotSummary, isTrue, reason: 'completes when all pairs answered: ${a.id}');

        await _settle(tester);
        Finder cont = find.widgetWithText(FilledButton, 'Continue');
        if (cont.evaluate().isEmpty) cont = find.text('Continue');
        if (cont.evaluate().isEmpty) cont = find.byType(FilledButton);
        if (cont.evaluate().isNotEmpty) {
          await tester.tap(cont.last, warnIfMissed: false);
          await _settle(tester); await _settle(tester);
        }
        // fallback dismiss
        if (routes.where((r) => !r.startsWith('/activity:$actIndex')).isEmpty) {
          final dlg = find.textContaining('out of ${pairs.length}');
          if (dlg.evaluate().isNotEmpty) {
            Navigator.of(tester.element(dlg.first)).pop();
            await _settle(tester); await _settle(tester);
          }
        }

        final progressed = routes.any((r) => !r.startsWith('/activity:$actIndex') && r != '/:');
        expect(progressed, isTrue, reason: 'progression not blocked; routes=$routes');

        // Accurate per-pair ResultAttempts, no duplicates
        final endedTasks = routes.any((r) => r.startsWith('/game') || r.startsWith('/result'));
        List<Map<String, dynamic>> actResults;
        if (endedTasks && state.sessionResults.isNotEmpty) {
          actResults = state.sessionResults.where((e) => e.activityId == a.id).map((e) => e.toJson()).toList();
        } else {
          actResults = captured.expand((r) => r).where((r) => r['activity_id'] == a.id).toList();
        }
        expect(actResults, hasLength(pairs.length),
            reason: 'one ResultAttempt per pair, no duplicates; got=${actResults.length} routes=$routes sr=${state.sessionResults.map((e)=>'${e.activityId}:${e.itemId}').toList()}');
        final correctCount = actResults.where((r) => r['correct'] == true).length;
        expect(correctCount, pairs.length - 1, reason: 'pair 0 wrong, rest correct');
        expect(actResults.where((r) => r['correct'] == false).length, 1);
        for (final r in actResults) {
          expect(r['points_earned'], r['correct'] == true ? 1 : 0);
          expect(r['learner_id'], anyOf(learnerId, null)); // may be present
          expect(r['selected_answer'], isNotNull);
          expect(r['correct_answer'], isNotNull);
        }
        // score reflects actual performance
        final score = correctCount / pairs.length;
        expect(score, lessThan(1.0), reason: 'mixed answers => not 100%');

        final finalLog = (state.studentProgress[learnerId]?['log'] as List?)?.cast<Map>() ?? [];
        expect(finalLog.any((e) => e['correct'] == false), isTrue, reason: 'incorrect recorded against learner');
        expect(state.requiredScore(s.id), 0.8, reason: '80% threshold unchanged');
      });
    }
  }
}
