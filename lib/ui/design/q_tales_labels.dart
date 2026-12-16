/// Human labels for the internal keys used by activities and games.
///
/// The save format and the analytics keep their machine keys; only the words a
/// child or a teacher sees change.
abstract final class QTalesLabels {
  static const _skills = <String, String>{
    'main_idea': 'Main idea',
    'mainidea': 'Main idea',
    'detail': 'Details',
    'details': 'Details',
    'ordering': 'Sequence',
    'order': 'Sequence',
    'sentence_meaning': 'Sentence meaning',
    'sentence': 'Sentence meaning',
    'inference': 'Inference',
    'detective': 'Inference',
    'vocabulary': 'Vocabulary',
    'word_meaning': 'Word meaning',
  };

  static String skill(String key) {
    final k = key.trim().toLowerCase().replaceAll(' ', '_');
    return _skills[k] ?? _skills[k.replaceAll('_', '')] ?? _pretty(key);
  }

  static String _pretty(String key) {
    if (key.trim().isEmpty) return 'Practice';
    final words = key
        .trim()
        .toLowerCase()
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'Practice';
    return words
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  static String gender(String value) =>
      value.trim().toLowerCase() == 'girl' ? 'Girl' : 'Boy';
}
