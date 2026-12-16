import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/progress_screen.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/state/learning_state.dart';

/// The teacher-facing dashboard must show one learner's real numbers, including
/// the per-story breakdown and the reading skills they have practised.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<StoryData> stories;
  setUpAll(() async {
    stories = await ContentService().loadStories();
  });

  testWidgets('progress shows a per-story breakdown and skill bars', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(600, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = LearningState();
    s.stories = stories;
    final ana = s.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl', skin: 's2'),
    )!;
    final ben = s.createStudent(
      'Ben',
      'boy',
      const Avatar(gender: 'boy', skin: 's4'),
    )!;
    s.activeStudentId = ana.id;
    s.studentProgress[ana.id] = {
      'stories': {
        '1': {'attempts': 2, 'best': 0.9, 'latest': 0.8, 'completed': true},
      },
      'skills': {
        'main_idea': {'attempts': 2, 'questions': 2, 'correct': 1},
      },
      'vocab': {
        'whispering': {'opens': 3},
      },
      'history': <Object>[],
      'games': <String, Object>{},
      'games_by_story': <String, Object>{},
    };

    await tester.pumpWidget(MaterialApp(home: ProgressScreen(state: s)));
    await tester.pump();

    // The dashboard says whose work it is showing.
    expect(find.text('Ana'), findsWidgets);
    expect(
      find.text("Only this learner's answers are counted below."),
      findsOneWidget,
    );
    // The other learner can be picked from here.
    expect(find.widgetWithText(ChoiceChip, 'Ben'), findsOneWidget);
    expect(find.text('Best 90% - 2 attempts'), findsOneWidget);
    // The skill is shown with its real numbers.
    expect(find.text('Main idea'), findsOneWidget);
    expect(find.text('1 of 2 correct'), findsOneWidget);
    expect(find.text('Words opened'), findsOneWidget);
    // The skill is filed under its learning area.
    expect(find.text('Reading comprehension'), findsOneWidget);
    // 1 of 2 is 50%, for the learner overall and for the skill.
    expect(find.text('50%'), findsNWidgets(2));

    // Switching learner switches the dashboard.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Ben'));
    await tester.pump();
    expect(s.activeStudentId, ben.id);
    expect(find.text('Ben'), findsWidgets);
    expect(find.text('Best 90% - 2 attempts'), findsNothing);
    expect(find.text('Not attempted yet'), findsWidgets);
    await tester.pump(
      const Duration(milliseconds: 400),
    ); // drain the debounced save
  });

  testWidgets('an empty learner is told plainly what to do', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = LearningState();
    s.stories = stories;
    final ana = s.createStudent('Ana', 'girl', const Avatar(gender: 'girl'))!;
    s.activeStudentId = ana.id;

    await tester.pumpWidget(MaterialApp(home: ProgressScreen(state: s)));
    await tester.pump();

    expect(find.textContaining('No practice recorded yet'), findsOneWidget);
    // No answers yet, so no percentage is invented.
    expect(find.text('Not enough attempts yet'), findsWidgets);
    expect(find.text('0%'), findsNothing);
  });

  testWidgets('the skill evidence fits a 360 px phone', (tester) async {
    // The skill card once laid its evidence out in a single Row. With recent
    // accuracy and a trend badge present, that Row was 2 px wider than a
    // 360 px phone. The evidence now wraps, so this guards the narrow width.
    await tester.binding.setSurfaceSize(const Size(360, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = LearningState();
    s.stories = stories;
    final ana = s.createStudent('Ana', 'girl', const Avatar(gender: 'girl'))!;
    s.activeStudentId = ana.id;
    s.studentProgress[ana.id] = {
      'stories': {
        '2': {'attempts': 1, 'best': 1.0, 'latest': 1.0, 'completed': true},
      },
      'skills': {
        'detail': {'attempts': 6, 'questions': 6, 'correct': 6},
        'vocabulary': {'attempts': 5, 'questions': 5, 'correct': 5},
      },
      'items': <String, Object>{},
      'log': [
        for (var i = 0; i < 6; i++)
          {'skill': 'detail', 'correct': true, 'at': i},
        for (var i = 0; i < 5; i++)
          {'skill': 'vocabulary', 'correct': true, 'at': i},
      ],
      'vocab': <String, Object>{},
      'history': <Object>[],
      'games': <String, Object>{},
      'games_by_story': <String, Object>{},
    };

    await tester.pumpWidget(MaterialApp(home: ProgressScreen(state: s)));
    await tester.pump();

    expect(find.text('6 of 6 correct'), findsOneWidget);
    expect(find.text('Last answers 100%'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 400));
  });

  testWidgets('the pair view is separate from the learner view', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(600, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = LearningState();
    s.stories = stories;
    final ana = s.createStudent('Ana', 'girl', const Avatar(gender: 'girl'))!;
    s.createStudent('Ben', 'boy', const Avatar(gender: 'boy'));
    s.activeStudentId = ana.id;
    s.studentProgress[ana.id] = {
      'stories': {
        '1': {'attempts': 1, 'best': 1.0, 'latest': 1.0, 'completed': true},
      },
      'skills': {
        'main_idea': {'attempts': 1, 'questions': 1, 'correct': 1},
      },
      'vocab': <String, Object>{},
      'history': <Object>[],
      'games': <String, Object>{},
      'games_by_story': <String, Object>{},
    };

    await tester.pumpWidget(MaterialApp(home: ProgressScreen(state: s)));
    await tester.pump();

    expect(find.text('This learner'), findsOneWidget);
    expect(find.text('The pair'), findsOneWidget);

    await tester.tap(find.text('The pair'));
    await tester.pump();

    expect(find.text('Stars earned'), findsOneWidget);
    expect(find.text('Coins earned'), findsOneWidget);
    expect(find.text('Each learner'), findsOneWidget);
    // Ben has no answers, so his row says so rather than showing 0%.
    expect(find.text('Not enough attempts yet'), findsWidgets);
    expect(find.text('-'), findsOneWidget); // Ben's accuracy placeholder
    expect(s.activeStudentId, ana.id);
  });
}
