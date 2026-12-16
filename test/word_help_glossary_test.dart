import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/data/word_help_glossary.dart';
import 'package:q_tales/services/content_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<dynamic> stories;

  setUpAll(() async {
    stories = await ContentService().loadStories();
  });

  test('every tappable story word has a complete multilingual gloss', () async {
    final missing = <String>[];
    for (final story in stories) {
      for (final word in story.wordHelp.keys) {
        final gloss = lookupWordHelp(word);
        if (gloss == null) {
          missing.add('${story.id}:$word');
          continue;
        }
        expect(gloss.english, isNotEmpty, reason: word);
        expect(gloss.filipino, isNotEmpty, reason: word);
        expect(gloss.cebuano, isNotEmpty, reason: word);
        expect(gloss.source, isNotEmpty, reason: word);
      }
    }
    expect(missing, isEmpty);
  });

  test('the glossary is internally complete', () {
    for (final entry in kWordHelpGlossary.values) {
      expect(entry.english, isNotEmpty);
      expect(entry.filipino, isNotEmpty);
      expect(entry.cebuano, isNotEmpty);
      expect(entry.source, isNotEmpty);
    }
  });

  test('the lookup handles case and simple plural endings', () {
    expect(lookupWordHelp('River')?.english, isNotEmpty);
    expect(
      lookupWordHelp('rivers')?.cebuano,
      kWordHelpGlossary['river']!.cebuano,
    );
  });

  test('an unknown word returns null', () {
    expect(lookupWordHelp('flibbertigibbet'), isNull);
  });
}
