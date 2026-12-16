import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/services/content_service.dart';
import 'package:q_tales/games/game_registry.dart';
import 'package:q_tales/games/session_game.dart';
import 'package:q_tales/games/word_search_game.dart';
import 'package:q_tales/state/learning_state.dart';

/// The eight sessions have to be complete, honest and correctly wired.
///
/// These tests check the session registry, the question counts the
/// session-flow document asks for, the designated games, every session's
/// source content, the game scoring shapes, and the migration that keeps an
/// older save meaning the same thing.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<StoryData> stories;
  setUpAll(() async {
    stories = await ContentService().loadStories();
  });

  List<StoryData> sessions() =>
      stories.where((s) => s.isSession).toList()
        ..sort((a, b) => a.session.compareTo(b.session));

  Map<String, dynamic> gameBlock(StoryData s) => Map<String, dynamic>.from(
    s.gameContent[SessionGame.designatedGame(s.id)] as Map,
  );

  List<Map<String, dynamic>> questionCards(
    String gid,
    Map<String, dynamic> block,
  ) {
    final raw = switch (gid) {
      GameRegistry.wordGarden => block['items'],
      GameRegistry.treasureQuest => block['stops'],
      _ => block['questions'],
    };
    return ((raw as List?) ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  /// The number of points a perfect game can score, following the mechanics
  /// the games actually implement.
  int maxScore(String gid, Map<String, dynamic> block) {
    List<dynamic> list(String key) => (block[key] as List?) ?? const [];
    int correct(String key) =>
        list(key).where((e) => (e as Map)['correct'] == true).length;

    if (gid == GameRegistry.mainIdeaBoard) {
      return correct('ideas') + correct('details') + list('questions').length;
    }
    if (gid == GameRegistry.wordSearch) {
      return list('words').length + list('questions').length;
    }
    if (gid == GameRegistry.pictureOrder) {
      return list('cards').length + list('questions').length;
    }
    if (gid == GameRegistry.wordHunt) {
      // Word tracks are practice; the comprehension questions are scored.
      return list('questions').length;
    }
    if (gid == GameRegistry.wordGarden) return list('items').length;
    if (gid == GameRegistry.sentenceBuilder) {
      return list('sentences').length + list('questions').length;
    }
    if (gid == GameRegistry.missionBoard) return list('questions').length;
    if (gid == GameRegistry.treasureQuest) return list('stops').length;
    return 0;
  }

  test('all eight sessions are registered, in order', () {
    final list = sessions();
    expect(list.length, 8);
    for (var i = 0; i < 8; i++) {
      expect(list[i].session, i + 1);
    }
  });

  test('every session carries the competency of the session-flow document', () {
    final expected = {
      1: 'Identify the main idea and key details',
      2: 'Identify word meanings, recognize important details',
      3: 'arrange events in sequence',
      4: 'context clues',
      5: 'sequence actions',
      6: 'problem and solution',
      7: 'community cooperation',
      8: 'local community',
    };
    for (final s in sessions()) {
      final text = s.competency.toLowerCase();
      expect(
        text,
        contains(expected[s.session]!.toLowerCase()),
        reason: 'session ${s.session}: ${s.competency}',
      );
    }
  });

  test('every session names the story of the session-flow document', () {
    final expected = {
      1: 'A Loving Family',
      2: 'The Helpful Neighbors',
      3: 'A Sunday Visit',
      4: 'The Helpful Classmates',
      5: 'Our School Garden',
      6: 'The Safe Road',
      7: 'Helping Our Barangay',
      8: 'Learning About Our Place',
    };
    for (final s in sessions()) {
      expect(s.title, expected[s.session], reason: 'session ${s.session}');
    }
  });

  test('every session has the game the session-flow document names', () {
    final expected = {
      1: 'Build the Main Idea',
      2: 'Word Search',
      3: 'Put the Pictures in Order',
      4: 'Word Hunt',
      5: 'Grow the Word Garden',
      6: 'Tap to Make a Sentence',
      7: 'Barangay Mission Board',
      8: 'The Story Treasure Quest',
    };
    for (final s in sessions()) {
      final gid = SessionGame.designatedGame(s.id);
      expect(gid, isNotEmpty, reason: 'session ${s.session}');
      expect(
        GameRegistry.byId(gid)!.title,
        expected[s.session],
        reason: 'session ${s.session}',
      );
    }
    expect(SessionGame.audit(), isEmpty);
  });

  test('no session falls back to a generic game', () {
    for (final s in sessions()) {
      final gid = SessionGame.designatedGame(s.id);
      expect(
        GameRegistry.sessionGames.any((g) => g.id == gid),
        isTrue,
        reason: 'session ${s.session} uses $gid',
      );
    }
  });

  test('the question counts match the session-flow document', () {
    // The document asks for a story plus 5, 6, 6, 5, 5, 5, 5 and 5
    // comprehension questions. Those are the Explore questions; the game has
    // its own separate content and scoring.
    final expected = {1: 5, 2: 6, 3: 6, 4: 5, 5: 5, 6: 5, 7: 5, 8: 5};
    for (final s in sessions()) {
      expect(
        s.exploreQuestions.length,
        expected[s.session],
        reason: 'session ${s.session} question count',
      );
    }
  });

  test('every session is complete and ready to read', () {
    for (final s in sessions()) {
      expect(s.contentReady, isTrue, reason: 'session ${s.session}');
      expect(s.contentStatus, 'ready', reason: 'session ${s.session}');
      expect(s.isAwaitingSource, isFalse, reason: 'session ${s.session}');
      expect(s.contentNote, isEmpty, reason: 'session ${s.session}');
      expect(s.pages, isNotEmpty, reason: 'session ${s.session} has no story');
      expect(s.activities, isNotEmpty, reason: 'session ${s.session}');
      expect(s.vocabulary, isNotEmpty, reason: 'session ${s.session}');
      expect(s.exploreQuestions, isNotEmpty, reason: 'session ${s.session}');
      expect(s.learnTitle, isNotEmpty, reason: 'session ${s.session}');
      expect(s.learnIntro, isNotEmpty, reason: 'session ${s.session}');
      expect(s.learnBody, isNotEmpty, reason: 'session ${s.session}');
      expect(s.gameContent, isNotEmpty, reason: 'session ${s.session}');
    }
  });

  test('the vocabulary of every session carries its translations', () {
    for (final s in sessions()) {
      for (final v in s.vocabulary) {
        expect(v.filipino, isNotEmpty, reason: '${v.word} Filipino');
        expect(v.cebuano, isNotEmpty, reason: '${v.word} Cebuano');
        expect(v.meaning, isNotEmpty, reason: '${v.word} meaning');
        expect(v.example, isNotEmpty, reason: '${v.word} example');
      }
    }
  });

  test('every session answers its own questions', () {
    for (final s in sessions()) {
      for (final q in s.exploreQuestions) {
        expect(
          q.choices.length,
          greaterThanOrEqualTo(2),
          reason: '${q.id} needs answer options',
        );
        expect(
          q.answer,
          inInclusiveRange(0, q.choices.length - 1),
          reason: '${q.id} answer must point at one of its options',
        );
        expect(q.choices[q.answer], isNotEmpty, reason: '${q.id} answer');
      }
    }
  });

  test('every tappable story word has a Word Help meaning', () {
    final token = RegExp(r"[A-Za-z]+(?:'[A-Za-z]+)*");
    for (final s in sessions()) {
      final text = s.pages.map((p) => p.text).join(' ');
      final words = token
          .allMatches(text)
          .map((m) => m[0]!.toLowerCase())
          .toSet();
      final missing = words.where((w) => !s.wordHelp.containsKey(w)).toList()
        ..sort();
      expect(
        missing,
        isEmpty,
        reason: 'session ${s.session} is missing Word Help for $missing',
      );
    }
  });

  test('every game carries the scored steps of its session', () {
    // The session document asks for these maximum scores. Session 1 scores the
    // board idea, the supporting detail and three questions; session 2 scores
    // five found words and five questions; session 3 scores four pictures and
    // five questions; session 4's word tracks are practice and only its five
    // questions score; the remaining sessions score their five authored steps.
    final expected = {1: 5, 2: 10, 3: 9, 4: 5, 5: 5, 6: 5, 7: 5, 8: 5};
    for (final s in sessions()) {
      final gid = SessionGame.designatedGame(s.id);
      final block = gameBlock(s);
      expect(
        maxScore(gid, block),
        expected[s.session],
        reason: 'session ${s.session} ($gid) maximum score',
      );
      for (final q in questionCards(gid, block)) {
        final choices = (q['choices'] as List?) ?? const [];
        expect(
          choices.length,
          greaterThanOrEqualTo(2),
          reason: '${q['id']} needs answer options',
        );
        expect(q['answer'], isA<int>(), reason: '${q['id']} needs an answer');
        expect(
          q['answer'] as int,
          inInclusiveRange(0, choices.length - 1),
          reason: '${q['id']} answer must point at one of its options',
        );
      }
    }
  });

  test('the main idea board has one correct idea and one correct detail', () {
    final s = sessions().first;
    final block = gameBlock(s);
    List<Map<String, dynamic>> cards(String key) =>
        ((block[key] as List?) ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
    expect(cards('ideas').where((e) => e['correct'] == true).length, 1);
    expect(cards('details').where((e) => e['correct'] == true).length, 1);
    expect((block['questions'] as List).length, 3);
  });

  test('sentence builder sentences use only their own word tiles', () {
    final s = sessions().firstWhere((e) => e.session == 6);
    final block = gameBlock(s);
    final sentences = (block['sentences'] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    expect(sentences.length, 2);
    for (final sentence in sentences) {
      final words = (sentence['words'] as List).map((e) => '$e').toSet();
      final answer = (sentence['answer'] as List).map((e) => '$e').toList();
      expect(answer, isNotEmpty, reason: '${sentence['id']}');
      expect(words.containsAll(answer), isTrue, reason: '${sentence['id']}');
    }
  });

  test('a learner keeps their work when the curriculum changes', () {
    // A save written before the eight sessions: its story 1 record belongs to
    // the old story, which now lives in slot 9.
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    final legacy = {
      'version': 3,
      'students': {
        'active_id': ana.id,
        'next': 2,
        'slots': {'1': ana.id, '2': ''},
        'list': [ana.toJson()],
        'progress': {
          ana.id: {
            'stories': {
              '1': {
                'attempts': 2,
                'best': 0.9,
                'latest': 0.9,
                'completed': true,
              },
            },
            'skills': {
              'main_idea': {'attempts': 2, 'questions': 2, 'correct': 2},
            },
            'vocab': {
              'river': {'opens': 1},
            },
            'history': <Object>[],
            'games': <String, Object>{},
            'games_by_story': {
              '1': {
                'story_match': {
                  'plays': 1,
                  'best': 1.0,
                  'latest': 1.0,
                  'correct': 2,
                  'incorrect': 0,
                  'hints': 0,
                  'completed': true,
                },
              },
            },
          },
        },
      },
    };

    final loaded = LearningState();
    loaded.fromDict(legacy);

    final progress = loaded.studentProgress[ana.id]!;
    final storyRecords = progress['stories'] as Map;
    expect(storyRecords.containsKey('9'), isTrue, reason: 'the record moved');
    expect(storyRecords.containsKey('1'), isFalse);
    expect(
      (storyRecords['9']! as Map)['best'],
      0.9,
      reason: 'the score is kept',
    );
    // The learner record itself is untouched.
    expect(loaded.student(ana.id)?.name, 'Ana');
    expect(loaded.studentSummary(ana.id)['questions'], 2);
  });

  test('a game result is filed against the learner who played it', () {
    final state = LearningState();
    final ana = state.createStudent(
      'Ana',
      'girl',
      const Avatar(gender: 'girl'),
    )!;
    final ben = state.createStudent('Ben', 'boy', const Avatar(gender: 'boy'))!;

    state.recordGameResult(
      GameResult(
        gameId: GameRegistry.wordSearch,
        storyId: 2,
        studentId: ben.id,
        score: 0.6,
        attempts: 5,
        correct: 3,
        incorrect: 2,
        hints: 1,
        completed: true,
        skillsTrained: const ['vocabulary'],
      ),
    );

    expect(state.studentSummary(ben.id)['questions'], greaterThan(0));
    expect(state.studentSummary(ana.id)['questions'], 0);
  });

  test('the word search grid always hides every target word', () {
    const words = ['KINDNESS', 'ELDERLY', 'COMMUNITY', 'ASSISTED', 'CARRIED'];
    for (var seed = 0; seed < 5; seed++) {
      final grid = WordSearchGrid.build(words, seed: seed, size: 12);
      expect(grid.placements.length, words.length, reason: 'seed $seed');
      for (final word in words) {
        final cells = grid.placements[word]!;
        final spelled = cells.map((c) => grid.letterAt(c.row, c.column)).join();
        expect(spelled, word, reason: 'seed $seed');
      }
    }
  });
}
