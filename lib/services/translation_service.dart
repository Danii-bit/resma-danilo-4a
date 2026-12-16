import '../data/cebuano_vocabulary.dart';

/// Looks up the Cebuano translation of a word.
///
/// The data is bundled with the app, so a lookup always works offline and
/// never touches the network. A word that has no verified translation gets a
/// friendly message instead of a guess.
class TranslationService {
  TranslationService._();
  static final TranslationService instance = TranslationService._();

  /// Shown when a word has no translation on file.
  static const String missingMessage =
      'No Cebuano translation for this word yet.';

  /// The number of words with a translation on file.
  static int get size => kCebuanoVocabulary.length;

  /// Finds the translation for [word].
  ///
  /// The lookup ignores case and a trailing "s", so "river" and "rivers" both
  /// find the same entry.
  static CebuanoEntry? lookup(String word) {
    final key = _normalise(word);
    if (key.isEmpty) return null;
    final direct = kCebuanoVocabulary[key];
    if (direct != null) return direct;
    if (key.endsWith('s')) {
      return kCebuanoVocabulary[key.substring(0, key.length - 1)];
    }
    if (key.endsWith('es')) {
      return kCebuanoVocabulary[key.substring(0, key.length - 2)];
    }
    return null;
  }

  /// True when a translation is on file for [word].
  static bool hasTranslation(String word) => lookup(word) != null;

  /// The Cebuano word for [word], or an empty string when there is none.
  static String translate(String word) => lookup(word)?.cebuano ?? '';

  static String _normalise(String word) =>
      word.trim().toLowerCase().replaceAll(RegExp(r"[^a-z']"), '');
}
