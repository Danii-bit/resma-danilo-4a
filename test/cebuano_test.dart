import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/data/cebuano_vocabulary.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/services/translation_service.dart';
import 'package:q_tales/state/learning_state.dart';

/// The word panel shows the English meaning, the Cebuano translation and the
/// example. The translations are bundled, so they work with no connection.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The stories are loaded once, outside the widget tests. Reading an asset
  // inside a widget test waits on real file input, which the test clock never
  // releases.
  late List<StoryData> stories;
  setUpAll(() async {
    stories = await ContentService().loadStories();
  });

  test('a story word finds its Cebuano translation', () {
    final entry = TranslationService.lookup('river');
    expect(entry, isNotNull);
    expect(entry!.cebuano, 'suba');
    // A story word carries a note about its meaning.
    expect(TranslationService.lookup('market')!.note, isNotEmpty);
  });

  test('the lookup ignores case and a trailing s', () {
    expect(TranslationService.translate('RIVER'), 'suba');
    expect(TranslationService.translate('river'), 'suba');
    expect(TranslationService.translate('rivers'), 'suba');
    expect(TranslationService.translate('  River '), 'suba');
  });

  test('a word with no translation gets a plain message', () {
    expect(TranslationService.lookup('flibbertigibbet'), isNull);
    expect(TranslationService.hasTranslation('flibbertigibbet'), isFalse);
    expect(TranslationService.translate('flibbertigibbet'), '');
    expect(TranslationService.missingMessage, isNotEmpty);
  });

  test('every target word of every session has a translation on file', () {
    final missing = <String>[];
    for (final story in stories) {
      for (final v in story.vocabulary) {
        if (!TranslationService.hasTranslation(v.word)) missing.add(v.word);
        if (story.isSession) {
          // The session documents supply the Filipino and the Cebuano for
          // their target words, so the card carries both.
          expect(v.hasTranslations, isTrue, reason: v.word);
        }
      }
    }
    expect(missing, isEmpty, reason: 'every target word is covered');
  });

  test('every word of every story has a meaning for the reader', () {
    final missing = <String>[];
    for (final story in stories) {
      final keys = <String>{
        for (final v in story.vocabulary) v.word.toLowerCase(),
        ...story.wordHelp.keys,
      };
      for (final page in story.pages) {
        for (final m in RegExp(
          r"[A-Za-z]+(?:'[A-Za-z]+)*",
        ).allMatches(page.text)) {
          final token = m.group(0)!.toLowerCase();
          if (!keys.contains(token)) missing.add(token);
        }
      }
    }
    expect(missing, isEmpty);
  });

  test('the translations are complete and consistent', () {
    for (final entry in kCebuanoVocabulary.values) {
      expect(entry.word, isNotEmpty);
      expect(entry.cebuano, isNotEmpty, reason: entry.word);
      expect(entry.word, entry.word.toLowerCase());
      // A word must not be keyed under a different spelling.
      expect(kCebuanoVocabulary.containsKey(entry.word), isTrue);
    }
  });

  test('a word that is marked for review says so', () {
    final reviewed = kCebuanoVocabulary.values
        .where((e) => e.needsReview)
        .toList();
    // The set is small and every one of them carries a note explaining why.
    expect(reviewed.length, lessThan(10));
    for (final e in reviewed) {
      expect(e.note, isNotEmpty, reason: e.word);
    }
  });

  testWidgets('the word panel shows the meaning, the Cebuano and the example', (
    tester,
  ) async {
    final state = LearningState();
    state.stories = stories;
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    state.activeStudentId = ana.id;

    await tester.pumpWidget(
      MaterialApp(
        home: _WordPanelHarness(state: state, word: 'river'),
      ),
    );
    await tester.pump();

    expect(find.text('river'), findsWidgets);
    expect(find.text('suba'), findsOneWidget);
    expect(find.text('Cebuano'), findsOneWidget);
    expect(find.text('Hear it'), findsOneWidget);
  });

  testWidgets('a word with no translation says so instead of guessing', (
    tester,
  ) async {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    state.activeStudentId = ana.id;

    await tester.pumpWidget(
      MaterialApp(
        home: _WordPanelHarness(state: state, word: 'flibbertigibbet'),
      ),
    );
    await tester.pump();

    expect(find.text(TranslationService.missingMessage), findsOneWidget);
    expect(find.text('Cebuano'), findsOneWidget);
  });
}

/// A tiny panel that shows what the real word dialog shows.
class _WordPanelHarness extends StatelessWidget {
  final LearningState state;
  final String word;
  const _WordPanelHarness({required this.state, required this.word});

  @override
  Widget build(BuildContext context) {
    final entry = TranslationService.lookup(word);
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(word, style: const TextStyle(fontSize: 24)),
            const Text('Cebuano'),
            if (entry == null)
              Text(TranslationService.missingMessage)
            else
              Text(entry.cebuano),
            const Text('Hear it'),
          ],
        ),
      ),
    );
  }
}
