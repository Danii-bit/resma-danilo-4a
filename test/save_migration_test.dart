import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/services/godot_import.dart';
import 'package:q_tales/services/save_service.dart';
import 'package:q_tales/state/learning_state.dart';

const godotV3 = '''
{
  "version": 3,
  "player_1": {"index":1,"name":"Andrei","gender":"boy","avatar":{"gender":"boy","skin":"s2","hair_style":"spiky","hair_color":"h1","outfit":"c1","accessory":"cap"},"customised":true},
  "player_2": {"index":2,"name":"Maria","gender":"girl","avatar":{"gender":"girl","skin":"s4","hair_style":"braids","hair_color":"h3","outfit":"c5","accessory":"star_pin"},"customised":true},
  "pair_ready": true,
  "team": {"unlocked_story":2,"best_scores":{"1":0.8},"activity_results":{"1":[]},"completed_stories":["1"],"attempts":{"1":2}},
  "rewards": {"stars":1,"coins":12,"badges":["story_1"]},
  "students": {
    "active_id":"s1","next":3,"slots":{"1":"s1","2":"s2"},
    "list":[
      {"id":"s1","name":"Andrei","grade":"Grade 4","gender":"boy","avatar":{"gender":"boy","skin":"s2","hair_style":"spiky","hair_color":"h1","outfit":"c1","accessory":"cap"},"customised":true,"created_at":1750000000},
      {"id":"s2","name":"Maria","grade":"Grade 4","gender":"girl","avatar":{"gender":"girl","skin":"s4","hair_style":"braids","hair_color":"h3","outfit":"c5","accessory":"star_pin"},"customised":true,"created_at":1750000001}
    ],
    "progress":{"s1":{"stories":{"1":{"attempts":2,"best":0.8,"latest":0.8,"completed":true}},"skills":{},"vocab":{},"history":[],"games":{}},"s2":{}}
  }
}
''';

const godotV1 = '''
{
  "version": 1,
  "player_1": {"index":1,"name":"Ana","gender":"girl","avatar":{"gender":"girl"},"customised":true},
  "player_2": {"index":2,"name":"Miguel","gender":"boy","avatar":{"gender":"boy"},"customised":false},
  "pair_ready": true,
  "team": {"unlocked_story":3,"best_scores":{"1":0.8,"2":0.6},"activity_results":{},"completed_stories":["1","2"],"attempts":{"1":1,"2":3}},
  "rewards": {"stars":1,"coins":12,"badges":[]}
}
''';

void main() {
  group('save validation', () {
    test('accepts a well-formed save', () {
      final r = SaveService.parse(godotV3);
      expect(r.ok, isTrue);
      expect(r.version, 3);
    });

    test('rejects damaged JSON without throwing', () {
      final r = SaveService.parse('{ this is not json');
      expect(r.ok, isFalse);
      expect(r.reason, isNotEmpty);
    });

    test('rejects a save from a newer version', () {
      final r = SaveService.parse('{"version":99}');
      expect(r.ok, isFalse);
      expect(r.reason, contains('newer'));
    });

    test('rejects a v2+ save whose learner block is missing', () {
      final r = SaveService.parse('{"version":2,"team":{}}');
      expect(r.ok, isFalse);
    });
  });

  group('Godot import adapter', () {
    test('previews a v3 save without changing anything', () {
      final p = GodotImport.preview(godotV3);
      expect(p.ok, isTrue);
      expect(p.version, 3);
      expect(p.learnerNames, ['Andrei', 'Maria']);
      expect(p.completedStories, 1);
      expect(p.stars, 1);
      expect(p.needsLearnerMigration, isFalse);
    });

    test(
      'a v1 save is upgraded into two learners, history credited to the first',
      () {
        final p = GodotImport.preview(godotV1);
        expect(p.ok, isTrue);
        expect(p.needsLearnerMigration, isTrue);

        final converted = GodotImport.convert(godotV1);
        final students = ((converted['students'] as Map)['list'] as List);
        expect(students.length, 2);
        expect(
          (converted['students'] as Map)['active_id'],
          (students.first as Map)['id'],
        );

        final progress = (converted['students'] as Map)['progress'] as Map;
        final firstProgress = progress[((students.first as Map)['id'])] as Map;
        final stories = firstProgress['stories'] as Map;
        expect(stories.containsKey('1'), isTrue);
        expect((stories['1'] as Map)['best'], 0.8);
        expect((stories['2'] as Map)['completed'], isTrue);
        // Nothing is deleted.
        expect((converted['team'] as Map)['completed_stories'], ['1', '2']);
      },
    );

    test('a corrupt file is refused rather than half-imported', () {
      expect(() => GodotImport.convert('not json'), throwsFormatException);
      final p = GodotImport.preview('not json');
      expect(p.ok, isFalse);
    });
  });

  group('save round trip', () {
    test('toDict/fromDict keeps scores, learners and rewards', () {
      final a = LearningState();
      a.applyImportedSave(GodotImport.convert(godotV3));
      expect(a.pairReady, isTrue);
      expect(a.player1.name, 'Andrei');
      expect(a.player2.name, 'Maria');
      expect(a.unlockedStory, 2);
      expect(a.completedStories, {1});
      expect(a.bestScore(1), 0.8);
      expect(a.stars, 1);
      expect(a.coins, 12);
      expect(a.students.length, 2);
      expect(a.studentSummary('s1')['completed'], 1);

      final json = jsonEncode(a.toDict());
      final b = LearningState();
      b.fromDict(jsonDecode(json));
      expect(b.bestScore(1), 0.8);
      expect(b.activeStudentId, 's1');
      expect(b.students.first.avatar.hairStyle, 'spiky');
    });

    test('settings persist through the save', () {
      final s = LearningState();
      s.setMusic(false);
      s.setSfx(false);
      final json = jsonEncode(s.toDict());
      final t = LearningState();
      t.fromDict(jsonDecode(json));
      expect(t.musicOn, isFalse);
      expect(t.sfxOn, isFalse);
    });
  });
}
