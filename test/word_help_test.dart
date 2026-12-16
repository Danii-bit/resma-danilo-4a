import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/story_reader_screen.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/state/learning_state.dart';

/// Word help for every word:
/// - every word on the story pages has a meaning (key words + everyday words)
/// - tapping an everyday word explains it and offers a spoken pronunciation
/// - key words keep their example sentence
/// - the story text carries no highlight styling any more
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<StoryData> stories;
  setUpAll(() async {
    stories = await ContentService().loadStories();
  });

  LearningState state() {
    final s = LearningState();
    s.stories = stories;
    return s;
  }

  Finder pageParagraph(String pageText) => find.byWidgetPredicate(
    (w) => w is RichText && w.text.toPlainText() == pageText,
  );

  test('every word in story 1 has a meaning for the reader', () {
    final story = stories.firstWhere((s) => s.id == 1);
    final keys = <String>{
      for (final v in story.vocabulary) v.word.toLowerCase(),
      ...story.wordHelp.keys,
    };
    final missing = <String>{};
    for (final page in story.pages) {
      for (final m in RegExp(
        r"[A-Za-z]+(?:'[A-Za-z]+)*",
      ).allMatches(page.text)) {
        final token = m.group(0)!.toLowerCase();
        if (!keys.contains(token)) missing.add(token);
      }
    }
    expect(missing, isEmpty, reason: 'Words without a meaning: $missing');
  });

  testWidgets('tapping an everyday word explains it and offers pronunciation', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(500, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = state();
    await tester.pumpWidget(MaterialApp(home: StoryReaderScreen(state: s)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 'Mom' is an everyday word of page 1, not one of the key words.
    final story = s.story(1)!;
    await tester.tapOnText(
      find.textRange.ofSubstring(
        'Mom',
        descendentOf: pageParagraph(story.pages.first.text),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Mom'), findsWidgets);
    expect(find.textContaining('a child'), findsOneWidget);
    expect(find.byIcon(Icons.volume_up), findsOneWidget);

    // Hearing the word must not crash when no speech engine exists (tests).
    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Got it'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Got it'), findsNothing);
  });

  testWidgets('key words keep their example sentence in word help', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(500, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = state();
    await tester.pumpWidget(MaterialApp(home: StoryReaderScreen(state: s)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final story = s.story(1)!;
    // "arranged" is on the story's second page.
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tapOnText(
      find.textRange.ofSubstring(
        'arranged',
        descendentOf: pageParagraph(story.pages[1].text),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('things were put in order'), findsOneWidget);
    expect(find.text('Example'), findsOneWidget);
    expect(
      find.text('Maria Gleen arranged the clean plates on the table.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
  });

  testWidgets('the story text has no highlights, but every word is tappable', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(500, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = state();
    await tester.pumpWidget(MaterialApp(home: StoryReaderScreen(state: s)));
    await tester.pump();

    final story = s.story(1)!;
    final rich = tester.widget<RichText>(pageParagraph(story.pages.first.text));
    var tappable = 0;
    var styled = 0;
    rich.text.visitChildren((span) {
      if (span is TextSpan &&
          span.text != null &&
          RegExp(r'[A-Za-z]').hasMatch(span.text!)) {
        if (span.recognizer != null) tappable++;
        final style = span.style;
        if (style != null &&
            (style.decoration == TextDecoration.underline ||
                style.fontWeight == FontWeight.w700 ||
                style.color == const Color(0xFF2B6F6F))) {
          styled++;
        }
      }
      return true;
    });
    final words = RegExp(
      r"[A-Za-z]+(?:'[A-Za-z]+)*",
    ).allMatches(story.pages.first.text).length;
    expect(tappable, words);
    expect(styled, 0);
  });
}
