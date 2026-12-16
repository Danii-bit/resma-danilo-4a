import 'dart:convert';

import 'save_service.dart';

/// Reads a Q-Tales (Godot) save file and converts it into the shape AppDev_v3
/// stores.
///
/// The two schemas were deliberately kept field-compatible, but this adapter is
/// still mandatory: it validates, migrates and summarises before anything is
/// applied, and it never writes to the original file.
class GodotImport {
  /// Step 1 - inspect. Nothing is changed.
  static GodotImportPreview preview(String raw) {
    final parsed = SaveService.parse(raw);
    if (!parsed.ok) {
      return GodotImportPreview(error: parsed.reason);
    }
    final d = parsed.data!;
    final version = parsed.version ?? 1;
    final team = (d['team'] as Map?) ?? const {};
    final students = (d['students'] as Map?)?['list'] as List? ?? const [];
    final completed = (team['completed_stories'] as List?) ?? const [];
    final rewards = (d['rewards'] as Map?) ?? const {};
    final p1 = (d['player_1'] as Map?)?['name'];
    final p2 = (d['player_2'] as Map?)?['name'];

    return GodotImportPreview(
      version: version,
      learnerNames: [
        for (final s in students)
          if ((s is Map) && '${s['name']}'.trim().isNotEmpty) '${s['name']}',
      ],
      completedStories: completed.length,
      stars: (rewards['stars'] as num?)?.toInt() ?? 0,
      coins: (rewards['coins'] as num?)?.toInt() ?? 0,
      pairNames: [
        if (p1 != null && '$p1'.isNotEmpty) '$p1',
        if (p2 != null && '$p2'.isNotEmpty) '$p2',
      ],
      needsLearnerMigration: version < 2 || students.isEmpty,
    );
  }

  /// Step 2 - convert. Returns the dictionary AppDev_v3 can load.
  ///
  /// A v1 save has a pair but no learners, exactly as the Godot migration did:
  /// a learner is created for each named pair member and the existing team
  /// history is credited to the first reader. Nothing is deleted.
  static Map<String, dynamic> convert(String raw) {
    final parsed = SaveService.parse(raw);
    if (!parsed.ok) throw FormatException(parsed.reason);
    final d = Map<String, dynamic>.from(parsed.data!);

    final studentsBlock = (d['students'] as Map?)?.cast<String, dynamic>();
    final list = (studentsBlock?['list'] as List?) ?? const [];

    if (list.isEmpty) {
      final made = <Map<String, dynamic>>[];
      final progress = <String, dynamic>{};
      var next = 1;
      for (final key in ['player_1', 'player_2']) {
        final p = d[key];
        if (p is! Map) continue;
        final name = '${p['name'] ?? ''}'.trim();
        if (name.isEmpty) continue;
        final id = 's$next';
        next++;
        made.add({
          'id': id,
          'name': name,
          'grade': 'Grade 4',
          'gender': '${p['gender'] ?? 'boy'}',
          'avatar': p['avatar'] is Map
              ? Map<String, dynamic>.from(p['avatar'] as Map)
              : const {},
          'customised': p['customised'] == true,
          'created_at': 0,
        });
      }
      if (made.isEmpty) {
        throw const FormatException(
          'This save has no named readers to import.',
        );
      }
      // Credit the existing team history to the first reader, as the original did.
      final team = (d['team'] as Map?)?.cast<String, dynamic>() ?? const {};
      final first = made.first['id'] as String;
      final stories = <String, dynamic>{};
      final scores =
          (team['best_scores'] as Map?)?.cast<String, dynamic>() ?? const {};
      final attempts =
          (team['attempts'] as Map?)?.cast<String, dynamic>() ?? const {};
      final activityResults =
          (team['activity_results'] as Map?)?.cast<String, dynamic>() ??
          const {};
      for (final e in scores.entries) {
        final sid = e.key;
        final score = (e.value as num).toDouble();
        final done = ((team['completed_stories'] as List?) ?? [])
            .map((x) => '$x')
            .contains(sid);
        stories[sid] = {
          'attempts': (attempts[sid] as num?)?.toInt() ?? 1,
          'best': score,
          'latest': score,
          'completed': done,
          'at': 0,
        };
      }
      progress[first] = {
        'stories': stories,
        'skills': <String, dynamic>{},
        'vocab': <String, dynamic>{},
        'history': <Map<String, dynamic>>[],
        'games': <String, dynamic>{},
        'games_by_story': <String, dynamic>{},
        '_pending_activity_results': activityResults,
      };
      d['students'] = {
        'active_id': first,
        'next': next,
        'slots': made.isEmpty ? const {} : {'1': made.first['id']},
        'list': made,
        'progress': progress,
      };
      d['version'] = 2;
    }

    d['version'] = 3;
    d.putIfAbsent('settings', () => {'music': true, 'sfx': true});
    return d;
  }

  /// Normalises the JSON text of a save file (useful after hand-editing).
  static String pretty(String raw) {
    final parsed = SaveService.parse(raw);
    if (!parsed.ok) throw FormatException(parsed.reason);
    return const JsonEncoder.withIndent('  ').convert(parsed.data);
  }
}

class GodotImportPreview {
  final int version;
  final List<String> learnerNames;
  final int completedStories;
  final int stars;
  final int coins;
  final List<String> pairNames;
  final bool needsLearnerMigration;
  final String error;

  GodotImportPreview({
    this.version = 0,
    this.learnerNames = const [],
    this.completedStories = 0,
    this.stars = 0,
    this.coins = 0,
    this.pairNames = const [],
    this.needsLearnerMigration = false,
    this.error = '',
  });

  bool get ok => error.isEmpty;
}
