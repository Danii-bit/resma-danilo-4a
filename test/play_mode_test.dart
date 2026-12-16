import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:q_tales/ui/avatar_painter.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/avatar_screen.dart';
import 'package:q_tales/screens/pair_setup_screen.dart';
import 'package:q_tales/screens/welcome_screen.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/ui/partner_turn_bar.dart';

List<ResultAttempt> results(int correct, int total) => [
  for (var i = 0; i < total; i++)
    ResultAttempt(
      activityId: 'a$i',
      skill: 'main_idea',
      type: 'main_idea',
      correct: i < correct,
    ),
];

LearningState withReaders({bool partner = true}) {
  final state = LearningState();
  state.playMode = partner ? PlayMode.partner : PlayMode.individual;
  state.player1 = PlayerProfile(index: 1, gender: 'girl', name: 'Ana')
    ..customised = true;
  if (partner) {
    state.player2 = PlayerProfile(index: 2, gender: 'boy', name: 'Ben')
      ..customised = true;
  }
  state.confirmPair();
  return state;
}

void main() {
  group('reading mode', () {
    test('Individual Mode needs one reader and links only that learner', () {
      final state = withReaders(partner: false);
      final ana = state.student(state.slotStudent['1']!)!;

      expect(state.pairReady, isTrue);
      expect(state.isPairConfigured(), isTrue);
      expect(state.slotStudent['2'], '');
      expect(state.visibleStudents.map((s) => s.id), [ana.id]);
      expect(state.activeStudentId, ana.id);
      expect(state.partnerOf(ana.id), isNull);
    });

    test('Partner Mode still needs both readers', () {
      final state = withReaders();
      final ana = state.student(state.slotStudent['1']!)!;
      final ben = state.student(state.slotStudent['2']!)!;

      expect(state.pairReady, isTrue);
      expect(state.isPairConfigured(), isTrue);
      expect(state.visibleStudents.map((s) => s.id), [ana.id, ben.id]);
      expect(state.partnerOf(ana.id)?.id, ben.id);
    });

    test('a partner name is not required in Individual Mode', () {
      final state = LearningState()..playMode = PlayMode.individual;
      state.player1 = PlayerProfile(index: 1, gender: 'girl', name: 'Ana')
        ..customised = true;

      expect(state.isPairConfigured(), isTrue);
      state.confirmPair();
      expect(state.pairReady, isTrue);
      expect(state.students.length, 1);
    });

    test('Partner Mode refuses an incomplete pair', () {
      final state = LearningState()..playMode = PlayMode.partner;
      state.player1 = PlayerProfile(index: 1, gender: 'girl', name: 'Ana')
        ..customised = true;

      expect(state.isPairConfigured(), isFalse);
      state.confirmPair();
      expect(state.pairReady, isFalse);
    });

    test(
      'switching to Individual Mode hides but never deletes partner two',
      () {
        final state = withReaders();
        final ana = state.student(state.slotStudent['1']!)!;
        final ben = state.student(state.slotStudent['2']!)!;
        state.setActiveStudent(ben.id);
        state.recordAttempt(1, results(2, 2), ben.id);

        state.setPlayMode(PlayMode.individual);

        expect(state.visibleStudents.map((s) => s.id), [ana.id]);
        expect(state.activeStudentId, ana.id);
        expect(state.student(ben.id), isNotNull);
        expect(state.studentSummary(ben.id)['completed'], 1);
        expect(state.studentSummary(ana.id)['completed'], 0);
      },
    );

    test('individual work is recorded for one learner only', () {
      final state = withReaders();
      final ana = state.student(state.slotStudent['1']!)!;
      final ben = state.student(state.slotStudent['2']!)!;
      state.setPlayMode(PlayMode.individual);

      state.recordAnswer(
        storyId: 1,
        activityId: 'a1',
        skill: 'main_idea',
        type: 'main_idea',
        correct: true,
      );
      state.recordAttempt(1, results(2, 2));

      expect(state.studentSummary(ana.id)['questions'], 2);
      expect(state.studentSummary(ana.id)['completed'], 1);
      expect(state.studentSummary(ben.id)['questions'], 0);
      expect(state.studentSummary(ben.id)['completed'], 0);
    });

    test('partner turns keep each learner record separate', () {
      final state = withReaders();
      final ana = state.student(state.slotStudent['1']!)!;
      final ben = state.student(state.slotStudent['2']!)!;

      state.recordAnswer(
        storyId: 1,
        activityId: 'a1',
        skill: 'main_idea',
        type: 'main_idea',
        correct: true,
        studentId: ana.id,
      );
      state.recordAnswer(
        storyId: 1,
        activityId: 'a2',
        skill: 'main_idea',
        type: 'main_idea',
        correct: false,
        studentId: ben.id,
      );

      expect(state.studentSummary(ana.id)['questions'], 1);
      expect(state.studentSummary(ana.id)['correct'], 1);
      expect(state.studentSummary(ben.id)['questions'], 1);
      expect(state.studentSummary(ben.id)['correct'], 0);

      state.setActiveStudent(ben.id);
      expect(state.resolveLearner(), ben.id);
      state.recordAttempt(1, results(2, 2), ben.id);
      expect(state.studentSummary(ben.id)['completed'], 1);
      expect(state.studentSummary(ana.id)['completed'], 0);
    });

    test('the mode survives a save round trip', () {
      final state = withReaders(partner: false);
      final saved = jsonDecode(jsonEncode(state.toDict())) as Map;

      final copy = LearningState();
      copy.fromDict(Map<String, dynamic>.from(saved));

      expect(copy.playMode, PlayMode.individual);
      expect(copy.slotStudent['1'], state.slotStudent['1']);
      expect(copy.slotStudent['2'], '');
    });

    test('a save without a mode stays a partner save', () {
      final state = withReaders();
      final saved = Map<String, dynamic>.from(state.toDict())
        ..remove('play_mode');

      final copy = LearningState();
      copy.fromDict(saved);

      expect(copy.playMode, PlayMode.partner);
      expect(copy.visibleStudents.length, 2);
    });
  });

  group('mode screens', () {
    testWidgets('the setup screen hides the second reader in Individual Mode', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final state = LearningState();
      await tester.pumpWidget(
        MaterialApp(
          home: PairSetupScreen(state: state),
          routes: {'/avatar': (_) => const Scaffold(body: Text('avatar'))},
        ),
      );
      await tester.pump();

      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('Customize Avatars'), findsOneWidget);

      await tester.tap(find.text('Individual'));
      await tester.pump();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Customize Avatar'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Ana');
      await tester.tap(find.text('Customize Avatar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(state.playMode, PlayMode.individual);
      expect(state.player1.name, 'Ana');
      expect(state.player2.name, isEmpty);
      expect(find.text('avatar'), findsOneWidget);
    });

    testWidgets('Individual Mode skips the second avatar and finishes setup', (
      tester,
    ) async {
      final state = LearningState()..playMode = PlayMode.individual;
      state.player1 = PlayerProfile(index: 1, gender: 'girl', name: 'Ana');

      await tester.pumpWidget(
        MaterialApp(
          routes: {
            '/': (_) => AvatarScreen(state: state),
            '/avatar': (_) => const Scaffold(body: Text('second reader')),
            '/stories': (_) => const Scaffold(body: Text('stories')),
          },
        ),
      );
      await tester.pump();

      expect(find.text('Finish Setup'), findsOneWidget);
      await tester.tap(find.text('Finish Setup'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('stories'), findsOneWidget);
      expect(find.text('second reader'), findsNothing);
      expect(state.pairReady, isTrue);
      expect(state.students.length, 1);
    });

    testWidgets('the welcome screen shows core actions without splash avatar clutter', (
      tester,
    ) async {
      final state = LearningState()..playMode = PlayMode.individual;
      state.player1 = PlayerProfile(index: 1, gender: 'girl', name: 'Ana')
        ..customised = true;
      state.player2 = PlayerProfile(index: 2, gender: 'boy', name: 'Ben')
        ..customised = true;
      state.pairReady = true;

      await tester.pumpWidget(MaterialApp(home: WelcomeScreen(state: state)));
      await tester.pump();

      expect(find.text('Start'), findsOneWidget);
      expect(find.text('Set Up Readers'), findsOneWidget);
      expect(find.text('Read • Explore • Understand'), findsOneWidget);
      // Opening screen stays uncluttered: no learner avatar row/badge on splash.
      expect(find.byType(AvatarView), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the partner turn bar names the reader and passes the turn', (
      tester,
    ) async {
      final state = withReaders();
      final ana = state.student(state.slotStudent['1']!)!;
      final ben = state.student(state.slotStudent['2']!)!;
      state.setActiveStudent(ana.id);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PartnerTurnBar(state: state, learnerId: ana.id),
          ),
        ),
      );
      await tester.pump();

      expect(find.textContaining("Ana's turn"), findsOneWidget);
      await tester.tap(find.text('Ben'));
      await tester.pump();

      expect(state.activeStudentId, ben.id);
      expect(find.textContaining("Ben's turn next"), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
    });
  });
}
