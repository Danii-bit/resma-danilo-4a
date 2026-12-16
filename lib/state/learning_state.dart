import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/app_models.dart';
import '../services/music_service.dart';
import '../services/save_service.dart';
import '../services/sound_service.dart';
import 'skill_analytics.dart';

/// The empty shape of a learner's saved progress.
///
/// `items` and `log` are additive: a learner saved by an older version of the
/// app simply does not have them, and their existing skill totals still work.
Map<String, dynamic> emptyLearnerProgress() => {
  'stories': <String, dynamic>{},
  'skills': <String, dynamic>{},
  'vocab': <String, dynamic>{},
  'history': <dynamic>[],
  'games': <String, dynamic>{},
  'games_by_story': <String, dynamic>{},
  'items': <String, dynamic>{},
  'log': <dynamic>[],
};

/// The version of the content set a save was written against.
///
/// A save written before the eight-session curriculum is migrated when it is
/// read, so no learner's work is lost or reinterpreted.
class ContentVersion {
  ContentVersion._();

  /// 1 = the prototype story set, 2 = the eight sessions.
  static const int current = 2;
}

/// How the reader (or readers) share the device.
///
/// The curriculum says the main game may be completed in Individual or
/// Partner Mode. Both modes use the same learner records and the same
/// progression; only the number of readers at setup and the turn-taking
/// prompts differ.
enum PlayMode {
  individual,
  partner;

  static PlayMode fromName(Object? name) {
    for (final mode in PlayMode.values) {
      if (mode.name == name) return mode;
    }
    // Saves written before the mode existed were pair-based.
    return PlayMode.partner;
  }
}

class StudentRecord {
  final String id;
  String name;
  String gender;
  Avatar avatar;
  bool customised;
  int createdAt;
  Map<String, dynamic> progress;

  StudentRecord({
    required this.id,
    this.name = '',
    this.gender = 'boy',
    Avatar? avatar,
    this.customised = false,
    int? createdAt,
    Map<String, dynamic>? progress,
  }) : avatar = avatar ?? Avatar(gender: gender),
       createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
       progress = progress ?? emptyLearnerProgress();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'grade': 'Grade 4',
    'gender': gender,
    'avatar': avatar.toJson(),
    'customised': customised,
    'created_at': createdAt,
  };
  factory StudentRecord.fromJson(Map<String, dynamic> j) => StudentRecord(
    id: (j['id'] as String?) ?? '',
    name: (j['name'] as String?) ?? '',
    gender: (j['gender'] as String?) ?? 'boy',
    avatar: j['avatar'] is Map
        ? Avatar.fromJson(Map<String, dynamic>.from(j['avatar'] as Map))
        : Avatar(gender: (j['gender'] as String?) ?? 'boy'),
    customised: (j['customised'] as bool?) ?? false,
    createdAt:
        (j['created_at'] as num?)?.toInt() ??
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
  );
}

class LearningState extends ChangeNotifier {
  final SaveService _save = SaveService();

  List<StoryData> stories = [];
  PlayerProfile player1 = PlayerProfile(index: 1, gender: 'boy');
  PlayerProfile player2 = PlayerProfile(index: 2, gender: 'girl');
  bool pairReady = false;
  PlayMode playMode = PlayMode.partner;

  int unlockedStory = 1;
  Map<int, double> bestScores = {};
  Map<int, List<ResultAttempt>> activityResults = {};
  Set<int> completedStories = {};
  Map<int, int> attempts = {};
  int stars = 0;
  int coins = 0;
  List<String> badges = [];

  List<StudentRecord> students = [];
  String activeStudentId = '';
  Map<String, Map<String, dynamic>> studentProgress = {};
  Map<String, String> slotStudent = {'1': '', '2': ''};
  int nextStudent = 1;

  List<ResultAttempt> sessionResults = [];

  // Settings that belong to the device rather than to a learner.
  bool musicOn = true;
  bool sfxOn = true;

  /// Story text size, picked by a teacher or parent. 1.0 is the designed size;
  /// the range is deliberately narrow so no tested layout can be broken by it.
  double textScale = 1.0;
  static const double minTextScale = 0.9;
  static const double maxTextScale = 1.3;

  /// Adventure Map travel animations that have already been shown.
  ///
  /// Each entry is a transition key such as `1->2`. The animation is a
  /// one-time celebration of a genuine unlock; remembering it here prevents
  /// the journey from replaying on every revisit while keeping progression
  /// under the existing unlock rules.
  Set<String> seenMapTravels = {};

  // Save recovery reporting. Surfaced in the UI instead of failing silently.
  String? saveProblem;
  bool recoveredFromBackup = false;
  String? quarantinedPath;

  bool _dirty = false;
  bool loading = true;

  Future<void> init(List<StoryData> loaded) async {
    stories = loaded;
    player1 = PlayerProfile(index: 1, gender: 'boy');
    player2 = PlayerProfile(index: 2, gender: 'girl');

    final raw = await _save.readPrimary();
    if (raw != null) {
      final parsed = SaveService.parse(raw);
      if (parsed.ok) {
        try {
          fromDict(parsed.data!);
          _settingsFrom(parsed.data!);
        } catch (e) {
          await _recoverFrom(raw, 'The save could not be read: $e');
        }
      } else {
        await _recoverFrom(raw, parsed.reason);
      }
    }
    // The audio engine has to be told what to do on every launch. Without a
    // save file the settings were never applied, so the music service stayed
    // disabled even though the switch in Settings showed it as on.
    _applySoundSettings();
    loading = false;
    notifyListeners();
  }

  /// Never destroys data: the damaged file is quarantined, the rolling backup is
  /// tried next, and only if that fails too does the app start fresh.
  Future<void> _recoverFrom(String raw, String reason) async {
    quarantinedPath = await _save.quarantine(raw, reason);
    recoveredFromBackup = false;

    final backup = await _save.readBackup();
    if (backup != null) {
      final parsed = SaveService.parse(backup);
      if (parsed.ok) {
        try {
          fromDict(parsed.data!);
          _settingsFrom(parsed.data!);
          recoveredFromBackup = true;
          saveProblem =
              'Your last save could not be read, so the backup was restored. The damaged file was kept as "$quarantinedPath".';
          return;
        } catch (e) {
          await _save.quarantine(backup, 'Backup could not be read: $e');
        }
      } else {
        await _save.quarantine(backup, parsed.reason);
      }
    }

    // Nothing usable. Start clean, but say so.
    player1 = PlayerProfile(index: 1, gender: 'boy');
    player2 = PlayerProfile(index: 2, gender: 'girl');
    pairReady = false;
    playMode = PlayMode.partner;
    unlockedStory = 1;
    bestScores = {};
    activityResults = {};
    completedStories = {};
    attempts = {};
    stars = 0;
    coins = 0;
    badges = [];
    students = [];
    studentProgress = {};
    slotStudent = {'1': '', '2': ''};
    activeStudentId = '';
    nextStudent = 1;
    saveProblem =
        'The saved progress could not be read, so Q-Tales started fresh. The damaged file was kept as "$quarantinedPath".';
  }

  void dismissSaveProblem() {
    saveProblem = null;
    notifyListeners();
  }

  Future<List<String>> quarantinedFiles() => _save.quarantinedFiles();

  StoryData? story(int id) {
    try {
      return stories.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  PlayerProfile player(int idx) => idx == 1 ? player1 : player2;
  void setPlayer(int idx, PlayerProfile p) {
    if (idx == 1) {
      player1 = p;
    } else {
      player2 = p;
    }
    _queue();
  }

  void resetPair() {
    player1 = PlayerProfile(index: 1, gender: 'boy');
    player2 = PlayerProfile(index: 2, gender: 'girl');
    pairReady = false;
    playMode = PlayMode.partner;
    notifyListeners();
    _queue();
  }

  /// Switches between Individual and Partner Mode.
  ///
  /// Existing learner records are never deleted. In Individual Mode the
  /// second reader is simply not part of the current setup, and the active
  /// learner is kept on reader 1 so a score cannot be filed against the
  /// hidden reader by accident.
  void setPlayMode(PlayMode mode) {
    if (playMode == mode) return;
    playMode = mode;
    _ensureActiveForMode();
    _queue();
    notifyListeners();
  }

  /// True when the readers needed by the current mode have names and looks.
  bool isPairConfigured() {
    final firstReady = player1.name.trim().isNotEmpty && player1.customised;
    if (playMode == PlayMode.individual) return firstReady;
    return firstReady && player2.name.trim().isNotEmpty && player2.customised;
  }

  void confirmPair() {
    pairReady = isPairConfigured();
    _ensureStudentsForPair();
    _ensureActiveForMode();
    _queue();
    notifyListeners();
  }

  /// The setup slots that belong to the current mode.
  List<int> get _modeSlots =>
      playMode == PlayMode.partner ? const [1, 2] : const [1];

  /// The learners taking part in the current mode, in slot order.
  ///
  /// Once a setup has been confirmed this is the linked slot learners only,
  /// so a hidden second reader (or a learner left over from an older setup)
  /// cannot be selected and have work mixed into their record. Before setup
  /// - and in saves written by older versions - it falls back to every
  /// registered learner so the existing dashboards keep working.
  List<StudentRecord> get visibleStudents {
    if (!pairReady) return students;
    final linked = <StudentRecord>[];
    for (final idx in _modeSlots) {
      final learner = student(slotStudent['$idx'] ?? '');
      if (learner != null && !linked.any((s) => s.id == learner.id)) {
        linked.add(learner);
      }
    }
    return linked.isEmpty ? students : linked;
  }

  /// The other partner, or null in Individual Mode.
  StudentRecord? partnerOf(String learnerId) {
    if (playMode != PlayMode.partner) return null;
    for (final s in visibleStudents) {
      if (s.id != learnerId) return s;
    }
    return null;
  }

  void _ensureActiveForMode() {
    if (playMode != PlayMode.individual) return;
    final first = student(slotStudent['1'] ?? '');
    if (first != null) activeStudentId = first.id;
  }

  void _ensureStudentsForPair() {
    for (final idx in _modeSlots) {
      final p = player(idx);
      final nm = p.name.trim();
      if (nm.isEmpty) {
        // No name yet. The slot keeps no learner so a result can never be
        // filed against a learner that does not exist.
        slotStudent['$idx'] = '';
        continue;
      }

      // Keep the learner this slot is already linked to. Matching by name
      // first used to mint a brand new, empty learner whenever a name was
      // typed slightly differently - which threw the history away.
      StudentRecord? existing = student(slotStudent['$idx'] ?? '');
      // Then a learner with the same name, who may have been registered
      // without a slot.
      if (existing == null) {
        for (final s in students) {
          if (_sameName(s.name, nm)) {
            existing = s;
            break;
          }
        }
      }
      existing ??= createStudent(nm, p.gender, p.avatar);
      if (existing == null) continue;
      final linked = existing;

      if (!_sameName(linked.name, nm)) {
        // A rename in the pair setup renames the learner in place, so the
        // progress they already earned travels with them.
        final clash = students.any(
          (o) => o.id != linked.id && _sameName(o.name, nm),
        );
        if (!clash) linked.name = nm;
      }
      linked.customised = p.customised;
      slotStudent['$idx'] = linked.id;

      // Only fill in the active learner when there is not one. This used to
      // snap back to reader 1 every time an avatar was saved, which sent the
      // second learner's work to the first learner.
      if (activeStudentId.isEmpty || student(activeStudentId) == null) {
        activeStudentId = linked.id;
      }
    }
  }

  /// Names are compared without spaces and case so "Maya" and "maya" are the
  /// same child.
  static bool _sameName(String a, String b) =>
      a.trim().toLowerCase().replaceAll(' ', '') ==
      b.trim().toLowerCase().replaceAll(' ', '');

  /// The learner an attempt should be filed against.
  ///
  /// [preferred] wins when it is a real learner. Otherwise the active learner
  /// is used, and failing that the first learner. It returns an empty string
  /// only when the app genuinely has no learner yet.
  String resolveLearner([String? preferred]) {
    if (preferred != null &&
        preferred.isNotEmpty &&
        student(preferred) != null) {
      return preferred;
    }
    if (activeStudentId.isNotEmpty && student(activeStudentId) != null) {
      return activeStudentId;
    }
    if (students.isNotEmpty) return students.first.id;
    return '';
  }

  StudentRecord? createStudent(String name, String gender, Avatar av) {
    final clean = name.trim();
    if (clean.isEmpty) return null;
    final s = StudentRecord(
      id: 's${nextStudent++}',
      name: clean,
      gender: gender,
      avatar: av,
      customised: true,
    );
    students.add(s);
    studentProgress.putIfAbsent(s.id, emptyLearnerProgress);
    if (activeStudentId.isEmpty) activeStudentId = s.id;
    return s;
  }

  StudentRecord? student(String id) {
    try {
      return students.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  void setActiveStudent(String id) {
    if (student(id) == null) return;
    if (activeStudentId == id) return;
    activeStudentId = id;
    _queue();
    notifyListeners();
  }

  void setStudentAvatar(String id, Avatar av) {
    final s = student(id);
    if (s == null) return;
    s.avatar = av;
    s.gender = av.gender;
    s.customised = true;
    // mirror to slot
    for (final slot in slotStudent.keys) {
      if (slotStudent[slot] == id) {
        final idx = int.parse(slot);
        final p = player(idx);
        p.avatar = av;
        p.gender = av.gender;
        p.customised = true;
        setPlayer(idx, p);
      }
    }
    _queue();
    notifyListeners();
  }

  void renameStudent(String id, String newName) {
    final s = student(id);
    if (s == null) return;
    final clean = newName.trim();
    if (clean.isEmpty) return;
    final exists = students.any(
      (other) =>
          other.id != id &&
          other.name.trim().toLowerCase().replaceAll(' ', '') ==
              clean.toLowerCase().replaceAll(' ', ''),
    );
    if (exists) return;
    s.name = clean;
    for (final slot in slotStudent.keys) {
      if (slotStudent[slot] == id) {
        final idx = int.parse(slot);
        final p = player(idx);
        p.name = clean;
        setPlayer(idx, p);
      }
    }
    _queue();
    notifyListeners();
  }

  String storyState(int id) {
    if (completedStories.contains(id)) return 'completed';
    // The extra practice story sits outside the eight-session sequence and is
    // always open; the eight-session unlock chain is unchanged.
    if (story(id)?.alwaysUnlocked == true) return 'unlocked';
    if (id <= unlockedStory) return 'unlocked';
    return 'locked';
  }

  double bestScore(int id) => bestScores[id] ?? 0.0;

  int completedCount() => completedStories.length;

  double requiredScore(int id) => (story(id)?.requiredScore ?? 0.8);

  /// Records a completed set of story activities.
  ///
  /// [studentId] is the learner who did the work. It is captured when the
  /// story starts, not when it ends, so switching learners mid-story cannot
  /// send the work to the wrong child. When it is not given the active
  /// learner is used, which is what the older callers relied on.
  Map<String, dynamic> recordAttempt(
    int storyId,
    List<ResultAttempt> results, [
    String? studentId,
  ]) {
    final total = results.length;
    if (total == 0) {
      // A missing or empty assessment can never become a perfect score, and
      // must not overwrite a legitimate best score, completion, or unlock.
      return {
        'story_id': storyId,
        'total': 0,
        'correct': 0,
        'score': 0.0,
        'best': bestScore(storyId),
        'is_new_best': false,
        'required': requiredScore(storyId),
        'passed': false,
        'attempts': attempts[storyId] ?? 0,
        'results': <ResultAttempt>[],
        'rewards': <String, dynamic>{},
        'unlocked_next': false,
      };
    }
    final correct = results.where((r) => r.correct).length;
    final score = total == 0 ? 0.0 : correct / total;

    final isNewBest = score > bestScore(storyId);
    if (isNewBest) {
      bestScores[storyId] = score;
      activityResults[storyId] = List<ResultAttempt>.from(results);
    }
    attempts[storyId] = (attempts[storyId] ?? 0) + 1;

    final required = requiredScore(storyId);
    final bestNow = bestScore(storyId);
    final passed = bestNow >= required - 0.0001;

    Map<String, dynamic> rewardSummary = {};
    if (passed) {
      if (!completedStories.contains(storyId)) {
        completedStories.add(storyId);
      }
      if (isNewBest) {
        rewardSummary = {
          'coins': 12,
          'badges': ['story_$storyId'],
        };
        stars += 1;
        coins += 12;
        if (!badges.contains('story_$storyId')) badges.add('story_$storyId');
      }
      if (storyId + 1 <= 8 && unlockedStory < storyId + 1) {
        unlockedStory = storyId + 1;
      }
    }

    sessionResults = List<ResultAttempt>.from(results);
    _creditStory(storyId, results, score, studentId);
    notifyListeners();
    _queue();
    return {
      'story_id': storyId,
      'total': total,
      'correct': correct,
      'score': score,
      'best': bestNow,
      'is_new_best': isNewBest,
      'required': required,
      'passed': passed,
      'attempts': attempts[storyId]!,
      'results': results,
      'rewards': rewardSummary,
      'unlocked_next': passed && storyId < 8,
    };
  }

  /// Records one answer the moment the child gives it.
  ///
  /// The answer is filed against the learner who gave it, so the work is
  /// never lost when a child stops before the end of the story. The story's
  /// own score is still worked out at the end, so the rewards and the pass
  /// mark are unchanged.
  void recordAnswer({
    required int storyId,
    required String activityId,
    required String skill,
    required String type,
    required bool correct,
    String? studentId,
    String? itemId,
    String? selectedAnswer,
    String? correctAnswer,
    int? pointsEarned,
  }) {
    final learnerId = resolveLearner(studentId);
    if (learnerId.isEmpty) return;
    final a = studentProgress.putIfAbsent(learnerId, emptyLearnerProgress);
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    _countAnswer(
      a,
      activityId,
      skill,
      correct,
      now,
      itemId: itemId,
      selectedAnswer: selectedAnswer,
      correctAnswer: correctAnswer,
      pointsEarned: pointsEarned,
    );

    // The story keeps a count of the questions that were answered, even if
    // the story was never finished.
    final storiesMap = (a['stories'] as Map).cast<String, dynamic>();
    final sid = '$storyId';
    final st = Map<String, dynamic>.from(
      storiesMap[sid] ??
          {'attempts': 0, 'best': 0.0, 'latest': 0.0, 'completed': false},
    );
    st['questions'] = ((st['questions'] as int?) ?? 0) + 1;
    storiesMap[sid] = st;
    a['stories'] = storiesMap;

    studentProgress[learnerId] = a;
    _queue();
    notifyListeners();
  }

  /// Adds one answer to the skill totals, the per-item totals and the short
  /// answer log.
  void _countAnswer(
    Map<String, dynamic> a,
    String activityId,
    String skill,
    bool correct,
    int now, {
    String? itemId,
    String? selectedAnswer,
    String? correctAnswer,
    int? pointsEarned,
  }) {
    final skills = (a['skills'] as Map).cast<String, dynamic>();
    final items = (a['items'] as Map?)?.cast<String, dynamic>() ?? {};
    final log = (a['log'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    final slot = Map<String, dynamic>.from(
      skills[skill] ?? {'attempts': 0, 'questions': 0, 'correct': 0},
    );
    slot['attempts'] = (slot['attempts'] as int) + 1;
    slot['questions'] = (slot['questions'] as int) + 1;
    if (correct) slot['correct'] = (slot['correct'] as int) + 1;
    skills[skill] = slot;

    // Which specific question this learner keeps getting wrong.
    final perSkill = Map<String, dynamic>.from(
      (items[skill] as Map?)?.cast<String, dynamic>() ?? {},
    );
    final baseId = activityId.isEmpty ? 'practice' : activityId;
    final perItemId = (itemId != null && itemId.isNotEmpty) ? '$baseId::$itemId' : baseId;
    final item = Map<String, dynamic>.from(
      perSkill[perItemId] as Map? ?? {'attempts': 0, 'correct': 0},
    );
    item['attempts'] = (item['attempts'] as int) + 1;
    if (correct) item['correct'] = (item['correct'] as int) + 1;
    if (selectedAnswer != null) item['selected_answer'] = selectedAnswer;
    if (correctAnswer != null) item['correct_answer'] = correctAnswer;
    perSkill[perItemId] = item;
    items[skill] = perSkill;

    final entry = <String, dynamic>{'skill': skill, 'correct': correct, 'at': now};
    if (itemId != null) entry['item_id'] = itemId;
    if (selectedAnswer != null) entry['selected_answer'] = selectedAnswer;
    if (correctAnswer != null) entry['correct_answer'] = correctAnswer;
    entry['points_earned'] = pointsEarned ?? (correct ? 1 : 0);
    log.add(entry);
    if (log.length > 120) {
      log.removeRange(0, log.length - 120);
    }

    a['skills'] = skills;
    a['items'] = items;
    a['log'] = log;
  }

  /// How many times an activity/item has already been counted for a learner.
  /// When [itemId] is provided (per-question/pair), checks the composite key.
  int _countedAnswers(Map<String, dynamic> a, String skill, String activityId, [String? itemId]) {
    final items = (a['items'] as Map?)?.cast<String, dynamic>() ?? {};
    final perSkill = (items[skill] as Map?)?.cast<String, dynamic>() ?? {};
    final key = (itemId != null && itemId.isNotEmpty) ? '$activityId::$itemId' : activityId;
    var count = (perSkill[key] as Map?)?['attempts'] as int? ?? 0;
    // Backward compat: if looking up a specific item but nothing stored there,
    // don't fall through to activity-level in a way that blocks; activity-level
    // aggregate (no ::) is separate.
    if (count == 0 && itemId == null) {
      // also check nothing extra needed
    }
    return count;
  }

  void _creditStory(
    int storyId,
    List<ResultAttempt> results,
    double score,
    String? studentId,
  ) {
    final learnerId = resolveLearner(studentId);
    if (learnerId.isEmpty) return;
    final a = studentProgress.putIfAbsent(learnerId, emptyLearnerProgress);
    final storiesMap = (a['stories'] as Map).cast<String, dynamic>();
    final sid = '$storyId';
    final st = Map<String, dynamic>.from(
      storiesMap[sid] ??
          {'attempts': 0, 'best': 0.0, 'latest': 0.0, 'completed': false},
    );
    st['attempts'] = (st['attempts'] as int) + 1;
    st['latest'] = score;
    st['best'] = score > ((st['best'] as num).toDouble())
        ? score
        : (st['best'] as num).toDouble();
    if ((st['best'] as num).toDouble() >= requiredScore(storyId) - 0.0001) {
      st['completed'] = true;
    }
    storiesMap[sid] = st;
    a['stories'] = storiesMap;
    // Answers that were already counted the moment they were given are not
    // counted twice. An answer that was never recorded - a save from an older
    // version, or a caller that does not use recordAnswer - is counted here.
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final seen = <String, int>{};
    for (final r in results) {
      final skill = r.skill;
      final baseId = r.activityId.isEmpty ? r.type : r.activityId;
      final dedupKey = (r.itemId != null && r.itemId!.isNotEmpty) ? '$baseId::${r.itemId}' : baseId;
      final occurrence = (seen[dedupKey] ?? 0) + 1;
      seen[dedupKey] = occurrence;
      if (_countedAnswers(a, skill, baseId, r.itemId) >= occurrence) continue;
      _countAnswer(
        a,
        baseId,
        skill,
        r.correct,
        now,
        itemId: r.itemId,
        selectedAnswer: r.selectedAnswer,
        correctAnswer: r.correctAnswer,
        pointsEarned: r.pointsEarned,
      );
    }
    final hist = (a['history'] as List).cast<Map<String, dynamic>>();
    hist.insert(0, {
      'kind': 'story',
      'text': 'Story $storyId - ${(score * 100).round()}%',
      'score': score,
      'at': DateTime.now().millisecondsSinceEpoch ~/ 1000,
    });
    if (hist.length > 40) hist.removeLast();
    a['history'] = hist;
    studentProgress[learnerId] = a;
  }

  /// Notes that a learner opened the help for a word.
  ///
  /// [studentId] is the learner the word was read by, so a teacher can see
  /// which child is exploring which words.
  void noteVocabulary(String word, [String? studentId]) {
    final w = word.trim().toLowerCase();
    if (w.isEmpty) return;
    final learnerId = resolveLearner(studentId);
    if (learnerId.isEmpty) return;
    final a = studentProgress.putIfAbsent(learnerId, emptyLearnerProgress);
    final vocab = (a['vocab'] as Map).cast<String, dynamic>();
    if (vocab.containsKey(w)) {
      final v = Map<String, dynamic>.from(vocab[w] as Map);
      v['opens'] = (v['opens'] as int) + 1;
      v['at'] = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      vocab[w] = v;
    } else {
      vocab[w] = {
        'opens': 1,
        'at': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      };
    }
    a['vocab'] = vocab;
    studentProgress[learnerId] = a;
    _queue();
    notifyListeners();
  }

  void recordGameResult(GameResult res) {
    // A result is never thrown away. If the learner id is missing or points at
    // a learner that no longer exists, the work is filed against the active
    // learner instead of being lost.
    final learnerId = resolveLearner(res.studentId);
    if (learnerId.isEmpty) return;
    final a = studentProgress.putIfAbsent(learnerId, emptyLearnerProgress);

    final games = (a['games'] as Map).cast<String, dynamic>();
    final g = Map<String, dynamic>.from(
      games[res.gameId] ??
          {
            'plays': 0,
            'best': 0.0,
            'latest': 0.0,
            'correct': 0,
            'incorrect': 0,
            'hints': 0,
            'completed': false,
            'at': 0,
          },
    );
    final firstPlay = (g['plays'] as int) == 0;
    g['plays'] = (g['plays'] as int) + 1;
    g['latest'] = res.score;
    g['best'] = res.score > (g['best'] as num).toDouble()
        ? res.score
        : (g['best'] as num).toDouble();
    g['correct'] = (g['correct'] as int) + res.correct;
    g['incorrect'] = (g['incorrect'] as int) + res.incorrect;
    g['hints'] = (g['hints'] as int) + res.hints;
    g['at'] = res.completed
        ? DateTime.now().millisecondsSinceEpoch ~/ 1000
        : (g['at'] ?? 0);
    if (res.completed) g['completed'] = true;
    games[res.gameId] = g;
    a['games'] = games;

    if (res.storyId > 0) {
      final byStory = (a['games_by_story'] as Map).cast<String, dynamic>();
      final key = '${res.storyId}';
      final inStory = Map<String, dynamic>.from((byStory[key] as Map?) ?? {});
      final rec = Map<String, dynamic>.from(
        inStory[res.gameId] ??
            {
              'plays': 0,
              'best': 0.0,
              'latest': 0.0,
              'correct': 0,
              'incorrect': 0,
              'hints': 0,
              'completed': false,
            },
      );
      rec['plays'] = (rec['plays'] as int) + 1;
      rec['latest'] = res.score;
      rec['best'] = res.score > (rec['best'] as num).toDouble()
          ? res.score
          : (rec['best'] as num).toDouble();
      rec['correct'] = (rec['correct'] as int) + res.correct;
      rec['incorrect'] = (rec['incorrect'] as int) + res.incorrect;
      rec['hints'] = (rec['hints'] as int) + res.hints;
      rec['student_id'] = res.studentId;
      rec['story_id'] = res.storyId;
      if (res.completed) rec['completed'] = true;
      inStory[res.gameId] = rec;
      byStory[key] = inStory;
      a['games_by_story'] = byStory;
    }

    final skills = (a['skills'] as Map).cast<String, dynamic>();
    final items = (a['items'] as Map?)?.cast<String, dynamic>() ?? {};
    final log = (a['log'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    for (final skill in res.skillsTrained) {
      final slot = Map<String, dynamic>.from(
        skills[skill] ?? {'attempts': 0, 'questions': 0, 'correct': 0},
      );
      slot['attempts'] = (slot['attempts'] as int) + 1;
      slot['questions'] = (slot['questions'] as int) + 1;
      slot['correct'] = (slot['correct'] as int) + (res.correct > 0 ? 1 : 0);
      skills[skill] = slot;

      // Which mini-game this learner finds tricky.
      final perSkill = Map<String, dynamic>.from(
        (items[skill] as Map?)?.cast<String, dynamic>() ?? {},
      );
      final item = Map<String, dynamic>.from(
        perSkill[res.gameId] as Map? ?? {'attempts': 0, 'correct': 0},
      );
      item['attempts'] = (item['attempts'] as int) + 1;
      if (res.correct > 0) item['correct'] = (item['correct'] as int) + 1;
      perSkill[res.gameId] = item;
      items[skill] = perSkill;

      log.add({
        'skill': skill,
        'correct': res.correct > 0,
        'at': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      });
    }
    a['skills'] = skills;
    a['items'] = items;
    if (log.length > 120) {
      log.removeRange(0, log.length - 120);
    }
    a['log'] = log;

    final hist = (a['history'] as List).cast<Map<String, dynamic>>();
    hist.insert(0, {
      'kind': 'game',
      'text': '${res.gameId} - ${(res.score * 100).round()}%',
      'score': res.score,
      'at': DateTime.now().millisecondsSinceEpoch ~/ 1000,
    });
    if (hist.length > 40) hist.removeLast();
    a['history'] = hist;

    studentProgress[learnerId] = a;

    if (res.completed && firstPlay) {
      if (!badges.contains(res.gameId)) badges.add(res.gameId);
    }
    notifyListeners();
    _queue();
  }

  /// The skill-level dashboard numbers for one learner.
  LearnerAnalytics learnerAnalytics(String id) {
    final progress = studentProgress[id] ?? emptyLearnerProgress();
    return SkillAnalyticsBuilder.build(
      id,
      progress,
      totalStories: stories.length,
    );
  }

  /// Moves a legacy story 1 record to the slot the old story now lives in.
  ///
  /// Nothing is deleted: the record is moved, so the learner keeps the work
  /// they had already done and it still means the same thing.
  void _migrateLegacyStorySlot(Map<String, Map<String, dynamic>> progress) {
    for (final learner in progress.values) {
      final stories = learner['stories'];
      if (stories is Map &&
          stories.containsKey('1') &&
          !stories.containsKey('9')) {
        stories['9'] = stories['1'];
        stories.remove('1');
      }
      final byStory = learner['games_by_story'];
      if (byStory is Map &&
          byStory.containsKey('1') &&
          !byStory.containsKey('9')) {
        byStory['9'] = byStory['1'];
        byStory.remove('1');
      }
    }
  }

  Map<String, dynamic> studentSummary(String id) {
    final a = studentProgress[id] ?? {'stories': {}, 'skills': {}, 'vocab': {}};
    final stories = (a['stories'] as Map).cast<String, dynamic>();
    int completed = 0;
    int attempted = 0;
    double bestSum = 0;
    int scored = 0;
    for (final key in stories.keys) {
      final st = Map<String, dynamic>.from(stories[key] as Map);
      if ((st['attempts'] as int) > 0) attempted++;
      if (st['completed'] == true) completed++;
      if ((st['best'] as num).toDouble() > 0) {
        bestSum += (st['best'] as num).toDouble();
        scored++;
      }
    }
    final skills = (a['skills'] as Map).cast<String, dynamic>();
    int questions = 0, correct = 0;
    for (final key in skills.keys) {
      final slot = Map<String, dynamic>.from(skills[key] as Map);
      questions += (slot['questions'] as int?) ?? 0;
      correct += (slot['correct'] as int?) ?? 0;
    }
    return {
      'attempted': attempted,
      'completed': completed,
      'questions': questions,
      'correct': correct,
      'accuracy': questions == 0 ? 0.0 : correct / questions,
      'avg_best': scored == 0 ? 0.0 : bestSum / scored,
      'words': ((a['vocab'] as Map?) ?? {}).length,
    };
  }

  /// Marks a map travel transition as shown so it is not replayed.
  void markMapTravelSeen(int fromStoryId, int toStoryId) {
    final key = '$fromStoryId->$toStoryId';
    if (seenMapTravels.contains(key)) return;
    seenMapTravels = {...seenMapTravels, key};
    _queue();
    notifyListeners();
  }

  void hardReset() {
    player1 = PlayerProfile(index: 1, gender: 'boy');
    player2 = PlayerProfile(index: 2, gender: 'girl');
    pairReady = false;
    playMode = PlayMode.partner;
    unlockedStory = 1;
    bestScores = {};
    activityResults = {};
    completedStories = {};
    attempts = {};
    stars = 0;
    coins = 0;
    badges = [];
    sessionResults = [];
    seenMapTravels = {};
    students = [];
    activeStudentId = '';
    studentProgress = {};
    slotStudent = {'1': '', '2': ''};
    nextStudent = 1;
    notifyListeners();
    _save.wipe();
  }

  /// Applies a converted save (for example one imported from the Godot build).
  ///
  /// The previous Flutter save is copied to the rolling backup by `SaveService`
  /// before this is persisted, so an import can always be undone.
  bool applyImportedSave(Map<String, dynamic> dict) {
    try {
      fromDict(dict);
      saveProblem = null;
      notifyListeners();
      _queue();
      return true;
    } catch (_) {
      return false;
    }
  }

  void setMusic(bool value) {
    musicOn = value;
    unawaited(MusicService.instance.configure(enabled: value));
    _queue();
    notifyListeners();
  }

  void setSfx(bool value) {
    sfxOn = value;
    SoundService.sfxEnabled = value;
    _queue();
    notifyListeners();
  }

  void setTextScale(double value) {
    final clamped = value.clamp(minTextScale, maxTextScale);
    if (clamped == textScale) return;
    textScale = clamped;
    _queue();
    notifyListeners();
  }

  /// Pushes the current music and sound-effect settings into the audio
  /// engine. Called on every launch, with or without a save file.
  void _applySoundSettings() {
    SoundService.sfxEnabled = sfxOn;
    unawaited(
      MusicService.instance.configure(enabled: musicOn, startNow: false),
    );
  }

  void _settingsFrom(Map<String, dynamic> d) {
    final s = d['settings'];
    if (s is Map) {
      musicOn = (s['music'] as bool?) ?? true;
      sfxOn = (s['sfx'] as bool?) ?? true;
      textScale = ((s['text_scale'] as num?)?.toDouble() ?? 1.0).clamp(
        minTextScale,
        maxTextScale,
      );
    }
    // A save can arrive at launch or through an import. When it says music is
    // off, stop; when it says on, playback begins with the next interaction.
    _applySoundSettings();
  }

  void _queue() {
    _dirty = true;
    Future.delayed(const Duration(milliseconds: 350), () {
      if (!_dirty) return;
      _dirty = false;
      _persist();
    });
  }

  Future<void> _persist() async {
    try {
      await _save.write(jsonEncode(toDict()));
    } catch (_) {}
  }

  Map<String, dynamic> toDict() => {
    'version': 3,
    'content_version': ContentVersion.current,
    'player_1': player1.toJson(),
    'player_2': player2.toJson(),
    'pair_ready': pairReady,
    'play_mode': playMode.name,
    'team': {
      'unlocked_story': unlockedStory,
      'best_scores': bestScores.map((k, v) => MapEntry('$k', v)),
      'activity_results': activityResults.map(
        (k, v) => MapEntry('$k', v.map((e) => e.toJson()).toList()),
      ),
      'completed_stories': completedStories.map((e) => '$e').toList(),
      'attempts': attempts.map((k, v) => MapEntry('$k', v)),
      'seen_map_travels': seenMapTravels.toList()..sort(),
    },
    'rewards': {'stars': stars, 'coins': coins, 'badges': badges},
    'settings': {'music': musicOn, 'sfx': sfxOn, 'text_scale': textScale},
    'students': {
      'active_id': activeStudentId,
      'next': nextStudent,
      'slots': slotStudent,
      'list': students.map((s) => s.toJson()).toList(),
      'progress': studentProgress,
    },
  };

  void fromDict(Map<String, dynamic> d) {
    _settingsFrom(d);
    final p1 = d['player_1'];
    if (p1 is Map<String, dynamic>) player1 = PlayerProfile.fromJson(p1, 1);
    final p2 = d['player_2'];
    if (p2 is Map<String, dynamic>) player2 = PlayerProfile.fromJson(p2, 2);
    pairReady = (d['pair_ready'] as bool?) ?? false;
    // Saves from before the selector existed are pair saves.
    playMode = PlayMode.fromName(d['play_mode']);
    final team = (d['team'] as Map?) ?? {};
    final rawSeenTravels = team['seen_map_travels'];
    seenMapTravels = ((rawSeenTravels as List?) ?? [])
        .map((e) => '$e')
        .where((e) => e.contains('->'))
        .toSet();
    unlockedStory = ((team['unlocked_story'] as num?)?.toInt() ?? 1).clamp(
      1,
      8,
    );
    bestScores = {};
    final bs = team['best_scores'];
    if (bs is Map) {
      bs.forEach(
        (k, v) => bestScores[int.tryParse('$k') ?? 0] = (v as num).toDouble(),
      );
    }
    activityResults = {};
    final ar = team['activity_results'];
    if (ar is Map) {
      ar.forEach((k, v) {
        if (v is List) {
          activityResults[int.tryParse('$k') ?? 0] = v
              .map(
                (e) =>
                    ResultAttempt.fromJson(Map<String, dynamic>.from(e as Map)),
              )
              .toList();
        }
      });
    }
    completedStories = ((team['completed_stories'] as List?) ?? [])
        .map((e) => int.tryParse('$e') ?? 0)
        .where((e) => e > 0)
        .toSet();
    if (completedStories.isNotEmpty) {
      unlockedStory = unlockedStory.clamp(1, 8);
      unlockedStory = (completedStories.reduce((a, b) => a > b ? a : b) + 1)
          .clamp(1, 8);
    }
    // Saves from before travel animations existed must not replay historical
    // unlock journeys. Treat all transitions already reached as seen unless the
    // save explicitly recorded travel state.
    if (rawSeenTravels == null && unlockedStory > 1) {
      seenMapTravels = {
        for (var i = 1; i < unlockedStory; i++) '$i->${i + 1}',
      };
    }
    final at = team['attempts'];
    if (at is Map) {
      at.forEach(
        (k, v) => attempts[int.tryParse('$k') ?? 0] = (v as num).toInt(),
      );
    }
    final rw = (d['rewards'] as Map?) ?? {};
    stars = (rw['stars'] as num?)?.toInt() ?? 0;
    coins = (rw['coins'] as num?)?.toInt() ?? 0;
    badges = ((rw['badges'] as List?) ?? []).map((e) => '$e').toList();
    final contentVersion = (d['content_version'] as num?)?.toInt() ?? 1;
    final studentsRaw = (d['students'] as Map?) ?? {};

    // Everything is built into local variables first. If one learner entry is
    // damaged, the exception happens before anything live has been replaced,
    // so a broken save can never leave the app with an empty progress map.
    final parsedStudents = <StudentRecord>[];
    final parsedProgress = <String, Map<String, dynamic>>{};
    final parsedSlots = <String, String>{'1': '', '2': ''};
    var parsedNext = (studentsRaw['next'] as num?)?.toInt() ?? 1;
    final slots = (studentsRaw['slots'] as Map?) ?? {};
    parsedSlots['1'] = '${slots['1'] ?? ''}';
    parsedSlots['2'] = '${slots['2'] ?? ''}';
    final list = (studentsRaw['list'] as List?) ?? [];
    final prog =
        (studentsRaw['progress'] as Map?)?.cast<String, dynamic>() ?? {};
    for (final s in list) {
      final sr = StudentRecord.fromJson(Map<String, dynamic>.from(s as Map));
      final saved = prog[sr.id];
      sr.progress = saved is Map
          ? Map<String, dynamic>.from(saved)
          : sr.progress;
      parsedStudents.add(sr);
      parsedProgress[sr.id] = sr.progress;
    }

    // A save written before the eight-session curriculum keeps its story 1
    // record, but story 1 is now the first session and the old story has
    // moved to slot 9. The record follows the story it belongs to, so a
    // learner's best score never silently changes meaning.
    if (contentVersion < ContentVersion.current) {
      _migrateLegacyStorySlot(parsedProgress);
    }

    students = parsedStudents;
    studentProgress = parsedProgress;
    slotStudent = parsedSlots;
    nextStudent = parsedNext;

    activeStudentId = (studentsRaw['active_id'] as String?) ?? '';
    if (activeStudentId.isEmpty || student(activeStudentId) == null) {
      activeStudentId = students.isNotEmpty ? students.first.id : '';
    }
    if (nextStudent < 1) nextStudent = 1;
    _ensureActiveForMode();
  }
}
