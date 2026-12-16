import 'dart:math' as math;

import '../ui/design/q_tales_labels.dart';

/// The learning skills Q-Tales actually measures.
///
/// Every key here is a `skill` value that appears in the story content or in
/// the game registry, so nothing on the dashboard is invented: a skill only
/// shows up with numbers when the app has real answers behind it.
class SkillDefinition {
  final String key;
  final String label;
  final String category;
  final String blurb;
  final String practice;
  final int practiceStoryId;

  const SkillDefinition({
    required this.key,
    required this.label,
    required this.category,
    required this.blurb,
    required this.practice,
    this.practiceStoryId = 1,
  });
}

/// The full skill map, in the order a teacher should read it.
const List<SkillDefinition> kSkillDefinitions = [
  SkillDefinition(
    key: 'vocabulary',
    label: 'Vocabulary',
    category: 'Vocabulary knowledge',
    blurb: 'Choosing the right word for the meaning.',
    practice: 'Practise word meanings in context.',
    practiceStoryId: 1,
  ),
  SkillDefinition(
    key: 'sentence_meaning',
    label: 'Sentence meaning',
    category: 'Sentence structure',
    blurb: 'Working out what a sentence is really saying.',
    practice: 'Try more sentence-meaning questions.',
    practiceStoryId: 1,
  ),
  SkillDefinition(
    key: 'main_idea',
    label: 'Main idea',
    category: 'Reading comprehension',
    blurb: 'Finding the heart of the story.',
    practice: 'Re-read and pick the main idea again.',
    practiceStoryId: 1,
  ),
  SkillDefinition(
    key: 'detail',
    label: 'Details',
    category: 'Reading comprehension',
    blurb: 'Remembering what actually happened.',
    practice: 'Look for the small details in the story.',
    practiceStoryId: 1,
  ),
  SkillDefinition(
    key: 'inference',
    label: 'Inference',
    category: 'Contextual understanding',
    blurb: 'Working out what the story does not say directly.',
    practice: 'Practise guessing from clues.',
    practiceStoryId: 1,
  ),
  SkillDefinition(
    key: 'ordering',
    label: 'Story order',
    category: 'Story sequencing',
    blurb: 'Putting events in the right order.',
    practice: 'Review the sequence of events.',
    practiceStoryId: 1,
  ),
];

/// A skill that needs more practice, with the evidence behind it.
class WeakItem {
  final String id;
  final int attempts;
  final int correct;

  const WeakItem({
    required this.id,
    required this.attempts,
    required this.correct,
  });

  double get accuracy => attempts == 0 ? 0 : correct / attempts;
}

/// The measured performance of one skill.
class SkillStat {
  final SkillDefinition definition;
  final int questions;
  final int correct;
  final int activities;
  final List<WeakItem> weakItems;

  /// Null when nothing has been attempted yet. Unattempted is never shown as
  /// a score of zero.
  final double? accuracy;

  /// The change between the earlier half and the later half of the answers.
  /// Null when there is not enough history to compare.
  final double? trend;

  /// The accuracy of the five most recent answers, or null with no history.
  final double? recentAccuracy;

  const SkillStat({
    required this.definition,
    required this.questions,
    required this.correct,
    required this.activities,
    required this.weakItems,
    required this.accuracy,
    required this.trend,
    required this.recentAccuracy,
  });

  bool get hasEvidence => questions > 0;
  int get wrong => math.max(0, questions - correct);
}

/// A next step a teacher can act on.
class Recommendation {
  final String skillKey;
  final String title;
  final String detail;
  final int storyId;
  final double priority;

  const Recommendation({
    required this.skillKey,
    required this.title,
    required this.detail,
    required this.storyId,
    required this.priority,
  });
}

/// Everything the progress dashboard needs for one learner.
class LearnerAnalytics {
  final String learnerId;
  final List<SkillStat> skills;
  final List<Recommendation> recommendations;
  final int totalQuestions;
  final int totalCorrect;
  final int activitiesCompleted;
  final int storiesAttempted;
  final int wordsOpened;

  const LearnerAnalytics({
    required this.learnerId,
    required this.skills,
    required this.recommendations,
    required this.totalQuestions,
    required this.totalCorrect,
    required this.activitiesCompleted,
    required this.storiesAttempted,
    required this.wordsOpened,
  });

  bool get hasEvidence => totalQuestions > 0;

  double? get overallAccuracy =>
      totalQuestions == 0 ? null : totalCorrect / totalQuestions;
}

/// Builds the dashboard numbers from the saved per-learner progress.
///
/// The progress map is the same shape that has always been saved, plus two
/// additive keys:
///
/// - `items`  : skill -> activity id -> {attempts, correct}
/// - `log`    : a short list of {skill, correct, at} answers
///
/// A learner saved before this version simply has neither key, and their
/// existing skill totals are still used - nothing is lost and nothing is
/// rewritten.
class SkillAnalyticsBuilder {
  static SkillDefinition? definitionFor(String key) {
    for (final d in kSkillDefinitions) {
      if (d.key == key) return d;
    }
    return null;
  }

  /// Any skill the app recorded that is not in the curated list still shows up,
  /// using the raw key as its label, so no recorded work disappears.
  static SkillDefinition definitionOrFallback(String key) =>
      definitionFor(key) ??
      SkillDefinition(
        key: key,
        label: _humanise(key),
        category: 'Other skills',
        blurb: 'Extra practice recorded by the mini-games.',
        practice: 'Try another activity for this skill.',
      );

  /// The label for a skill that is not in the curated list. The app's own
  /// label helper is used so a word is spelled the same way everywhere.
  static String _humanise(String key) => QTalesLabels.skill(key);

  static LearnerAnalytics build(
    String learnerId,
    Map<String, dynamic> progress, {
    required int totalStories,
  }) {
    final skillsRaw = (progress['skills'] as Map?) ?? {};
    final itemsRaw = (progress['items'] as Map?) ?? {};
    final logRaw = (progress['log'] as List?) ?? [];
    final storiesRaw = (progress['stories'] as Map?) ?? {};
    final vocabRaw = (progress['vocab'] as Map?) ?? {};

    // Order the skills by the curated list first, then anything else.
    final keys = <String>[];
    for (final d in kSkillDefinitions) {
      if (skillsRaw.containsKey(d.key) || itemsRaw.containsKey(d.key)) {
        keys.add(d.key);
      }
    }
    for (final k in skillsRaw.keys) {
      if (!keys.contains('$k')) keys.add('$k');
    }
    for (final k in itemsRaw.keys) {
      if (!keys.contains('$k')) keys.add('$k');
    }

    final stats = <SkillStat>[];
    for (final key in keys) {
      final slot = _asMap(skillsRaw[key]);
      final questions = _asInt(slot['questions']);
      final correct = _asInt(slot['correct']);
      final activities = _asInt(slot['attempts']);

      final perItem = _asMap(itemsRaw[key]);
      final weak = <WeakItem>[];
      for (final entry in perItem.entries) {
        final m = _asMap(entry.value);
        final a = _asInt(m['attempts']);
        final c = _asInt(m['correct']);
        if (a <= 0) continue;
        if (c < a) {
          weak.add(WeakItem(id: entry.key, attempts: a, correct: c));
        }
      }
      weak.sort((a, b) {
        final byAccuracy = a.accuracy.compareTo(b.accuracy);
        if (byAccuracy != 0) return byAccuracy;
        return b.attempts.compareTo(a.attempts);
      });

      // The recent answers for this skill, newest last.
      final recent = <bool>[];
      for (final entry in logRaw) {
        final m = _asMap(entry);
        if ('${m['skill']}' != key) continue;
        recent.add(m['correct'] == true);
      }

      double? accuracy = questions == 0 ? null : correct / questions;
      double? recentAccuracy;
      if (recent.isNotEmpty) {
        final take = recent.length <= 5 ? recent.length : 5;
        final slice = recent.sublist(recent.length - take);
        recentAccuracy = slice.where((e) => e).length / slice.length;
      }

      double? trend;
      if (recent.length >= 4) {
        final half = recent.length ~/ 2;
        final older = recent.sublist(0, half);
        final newer = recent.sublist(half);
        final oa = older.where((e) => e).length / older.length;
        final na = newer.where((e) => e).length / newer.length;
        trend = na - oa;
      }

      stats.add(
        SkillStat(
          definition: definitionOrFallback(key),
          questions: questions,
          correct: correct,
          activities: activities,
          weakItems: weak.take(3).toList(),
          accuracy: accuracy,
          trend: trend,
          recentAccuracy: recentAccuracy,
        ),
      );
    }

    int completed = 0;
    int attempted = 0;
    for (final entry in storiesRaw.entries) {
      final m = _asMap(entry.value);
      if (_asInt(m['attempts']) > 0) attempted++;
      if (m['completed'] == true) completed++;
    }

    final recommendations = _recommendations(stats);

    return LearnerAnalytics(
      learnerId: learnerId,
      skills: stats,
      recommendations: recommendations,
      totalQuestions: stats.fold(0, (sum, s) => sum + s.questions),
      totalCorrect: stats.fold(0, (sum, s) => sum + s.correct),
      activitiesCompleted: completed,
      storiesAttempted: attempted,
      wordsOpened: vocabRaw.length,
    );
  }

  /// The next steps, derived only from measured results.
  static List<Recommendation> _recommendations(List<SkillStat> stats) {
    final out = <Recommendation>[];
    for (final s in stats) {
      if (!s.hasEvidence) continue;
      final accuracy = s.accuracy ?? 0;
      if (accuracy >= 0.8) continue;
      final priority = (0.8 - accuracy) * (1 + s.questions / 20);
      final detail = s.wrong > 0
          ? '${s.correct} of ${s.questions} correct so far.'
          : 'Not enough answers yet.';
      out.add(
        Recommendation(
          skillKey: s.definition.key,
          title: s.definition.practice,
          detail: detail,
          storyId: s.definition.practiceStoryId,
          priority: priority,
        ),
      );
    }
    out.sort((a, b) => b.priority.compareTo(a.priority));
    return out.take(3).toList();
  }

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map) return value.cast<String, dynamic>();
    return const {};
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return 0;
  }
}
