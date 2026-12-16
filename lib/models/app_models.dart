class Avatar {
  final String gender;
  final String skin;
  final String hairStyle;
  final String hairColor;
  final String outfit;
  final String accessory;

  const Avatar({
    this.gender = 'boy',
    this.skin = 's3',
    this.hairStyle = 'short',
    this.hairColor = 'h2',
    this.outfit = 'c1',
    this.accessory = 'none',
  });

  factory Avatar.fromJson(Map<String, dynamic> json) => Avatar(
    gender: (json['gender'] as String?) ?? 'boy',
    skin: (json['skin'] as String?) ?? 's3',
    hairStyle: (json['hair_style'] as String?) ?? 'short',
    hairColor: (json['hair_color'] as String?) ?? 'h2',
    outfit: (json['outfit'] as String?) ?? 'c1',
    accessory: (json['accessory'] as String?) ?? 'none',
  );

  Map<String, dynamic> toJson() => {
    'gender': gender,
    'skin': skin,
    'hair_style': hairStyle,
    'hair_color': hairColor,
    'outfit': outfit,
    'accessory': accessory,
  };

  Avatar copyWith({
    String? gender,
    String? skin,
    String? hairStyle,
    String? hairColor,
    String? outfit,
    String? accessory,
  }) => Avatar(
    gender: gender ?? this.gender,
    skin: skin ?? this.skin,
    hairStyle: hairStyle ?? this.hairStyle,
    hairColor: hairColor ?? this.hairColor,
    outfit: outfit ?? this.outfit,
    accessory: accessory ?? this.accessory,
  );
}

class PlayerProfile {
  final int index;
  String name;
  String gender;
  Avatar avatar;
  bool customised;

  PlayerProfile({
    required this.index,
    this.name = '',
    this.gender = 'boy',
    Avatar? avatar,
    this.customised = false,
  }) : avatar = avatar ?? Avatar(gender: gender);

  Map<String, dynamic> toJson() => {
    'index': index,
    'name': name,
    'gender': gender,
    'avatar': avatar.toJson(),
    'customised': customised,
  };

  factory PlayerProfile.fromJson(Map<String, dynamic> json, int idx) {
    final p = PlayerProfile(
      index: idx,
      name: (json['name'] as String?) ?? '',
      gender: (json['gender'] as String?) ?? 'boy',
      customised: (json['customised'] as bool?) ?? false,
    );
    final av = json['avatar'];
    if (av is Map<String, dynamic>) {
      p.avatar = Avatar.fromJson(av);
    }
    p.gender = p.avatar.gender;
    return p;
  }
}

class VocabularyItem {
  final String word;
  final String meaning;
  final String example;

  /// The Filipino translation from the session document, when it supplied one.
  final String filipino;

  /// The Cebuano translation from the session document, when it supplied one.
  final String cebuano;

  VocabularyItem({
    required this.word,
    required this.meaning,
    required this.example,
    this.filipino = '',
    this.cebuano = '',
  });

  factory VocabularyItem.fromJson(Map<String, dynamic> json) => VocabularyItem(
    word: StoryText.plain((json['word'] as String?) ?? ''),
    meaning: StoryText.plain((json['meaning'] as String?) ?? ''),
    example: StoryText.plain((json['example'] as String?) ?? ''),
    filipino: StoryText.plain((json['filipino'] as String?) ?? ''),
    cebuano: StoryText.plain((json['cebuano'] as String?) ?? ''),
  );
  Map<String, dynamic> toJson() => {
    'word': word,
    'meaning': meaning,
    'example': example,
    'filipino': filipino,
    'cebuano': cebuano,
  };

  /// True when the word carries the multilingual support the session
  /// documents call for.
  bool get hasTranslations => filipino.isNotEmpty || cebuano.isNotEmpty;
}

class PageData {
  final String text;
  final String illustration;
  PageData({required this.text, required this.illustration});
  factory PageData.fromJson(Map<String, dynamic> json) => PageData(
    text: StoryText.plain((json['text'] as String?) ?? ''),
    illustration: (json['illustration'] as String?) ?? '',
  );
  Map<String, dynamic> toJson() => {'text': text, 'illustration': illustration};
}

/// One matching pair inside a SIMULATE activity.
///
/// The left side is shown first and the learner picks the right side from the
/// options. It covers the "main idea or supporting detail", "match the word"
/// and "match an action with its purpose" activities.
class MatchPair {
  final String prompt;
  final List<String> options;
  final int answer;
  final String explanation;

  const MatchPair({
    required this.prompt,
    required this.options,
    this.answer = 0,
    this.explanation = '',
  });

  factory MatchPair.fromJson(Map<String, dynamic> json) => MatchPair(
    prompt: StoryText.plain((json['prompt'] as String?) ?? ''),
    options:
        (json['options'] as List?)
            ?.map((e) => StoryText.plain(e.toString()))
            .toList() ??
        const <String>[],
    answer: (json['answer'] as int?) ?? 0,
    explanation: StoryText.plain((json['explanation'] as String?) ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'prompt': prompt,
    'options': options,
    'answer': answer,
    'explanation': explanation,
  };
}

class ActivityData {
  final String id;
  final String type;
  final String skill;
  final String prompt;
  final String explanation;
  final String hint;
  final List<String> choices;
  final int answer;
  final List<String> items;
  final String sentence;

  /// The matching pairs of a "match" activity.
  final List<MatchPair> matchPairs;

  ActivityData({
    required this.id,
    required this.type,
    this.skill = '',
    this.prompt = '',
    this.explanation = '',
    this.hint = '',
    this.choices = const [],
    this.answer = 0,
    this.items = const [],
    this.sentence = '',
    this.matchPairs = const [],
  });

  factory ActivityData.fromJson(Map<String, dynamic> json) {
    final choices =
        (json['choices'] as List?)
            ?.map((e) => StoryText.plain(e.toString()))
            .toList() ??
        <String>[];
    final items =
        (json['items'] as List?)
            ?.map((e) => StoryText.plain(e.toString()))
            .toList() ??
        <String>[];
    final matchPairs =
        (json['match_pairs'] as List?)
            ?.map(
              (e) => MatchPair.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList() ??
        <MatchPair>[];
    return ActivityData(
      id: (json['id'] as String?) ?? 'act',
      type: (json['type'] as String?) ?? 'main_idea',
      skill:
          (json['skill'] as String?) ??
          (json['type'] as String?) ??
          'main_idea',
      prompt: StoryText.plain((json['prompt'] as String?) ?? ''),
      explanation: StoryText.plain((json['explanation'] as String?) ?? ''),
      hint: StoryText.plain((json['hint'] as String?) ?? ''),
      choices: choices,
      answer: (json['answer'] as int?) ?? 0,
      items: items,
      sentence: StoryText.plain((json['sentence'] as String?) ?? ''),
      matchPairs: matchPairs,
    );
  }
  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'skill': skill,
    'prompt': prompt,
    'explanation': explanation,
    'hint': hint,
    'choices': choices,
    'answer': answer,
    'items': items,
    'sentence': sentence,
    'match_pairs': matchPairs.map((e) => e.toJson()).toList(),
  };

  /// True when this activity is answered by matching two sides.
  bool get isMatch => type == 'match' || matchPairs.isNotEmpty;
}

class StoryData {
  final int id;
  final String title;
  final String location;
  final String environment;
  final String description;
  final String mapNote;
  final Map<String, dynamic> mapPosition;
  final String illustration;
  final bool isPlaceholder;
  final String placeholderNote;
  final double requiredScore;
  final bool contentReady;
  final List<PageData> pages;
  final List<VocabularyItem> vocabulary;

  /// Simple, child-friendly meanings for the everyday words in the story
  /// pages, keyed by lower-case word. The reader makes every word tappable,
  /// so this map plus [vocabulary] covers the whole text.
  final Map<String, String> wordHelp;
  final List<ActivityData> activities;

  /// The comprehension questions the learner answers after reading the story.
  ///
  /// They are the EXPLORE step of the session document, and they are kept
  /// apart from the practice activities so the two steps stay distinct in the
  /// progress record.
  final List<ActivityData> exploreQuestions;

  final Map<String, dynamic> gameContent;

  // --- The learning session this story carries -----------------------------
  //
  // The eight sessions come from the client's session-flow document. A story
  // that is a session has a number, a learning competency, a LEARN step and
  // a designated PLAY game.

  /// The session number, 1 to 8. Zero for a story that is not a session.
  final int session;

  /// The learning competency, in the wording of the session document.
  final String competency;

  /// The title of the LEARN step.
  final String learnTitle;

  /// The short introduction of the LEARN step.
  final String learnIntro;

  /// The LEARN body, one paragraph per line.
  final List<String> learnBody;

  /// The PLAY game this session designates.
  final String designatedGame;

  /// `ready` when the session's own content is in place, `awaiting_source`
  /// when the story text and answer key have not been supplied yet.
  final String contentStatus;

  /// What is still missing, when [contentStatus] is `awaiting_source`.
  final String contentNote;

  /// True for a story that is always open, such as the extra practice story
  /// that sits outside the eight-session sequence.
  final bool alwaysUnlocked;

  StoryData({
    required this.id,
    required this.title,
    this.location = 'Unknown place',
    this.environment = 'village',
    this.description = '',
    this.mapNote = '',
    this.mapPosition = const {'x': 0.5, 'y': 0.1},
    this.illustration = '',
    this.isPlaceholder = true,
    this.placeholderNote = '',
    this.requiredScore = 0.8,
    this.contentReady = true,
    this.pages = const [],
    this.vocabulary = const [],
    this.wordHelp = const {},
    this.activities = const [],
    this.exploreQuestions = const [],
    this.gameContent = const {},
    this.session = 0,
    this.competency = '',
    this.learnTitle = '',
    this.learnIntro = '',
    this.learnBody = const [],
    this.designatedGame = '',
    this.contentStatus = 'ready',
    this.contentNote = '',
    this.alwaysUnlocked = false,
  });

  factory StoryData.fromJson(Map<String, dynamic> json) {
    final pages =
        (json['pages'] as List?)
            ?.map((e) => PageData.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        <PageData>[];
    final vocab =
        (json['vocabulary'] as List?)
            ?.map(
              (e) =>
                  VocabularyItem.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList() ??
        <VocabularyItem>[];
    final wordHelp = <String, String>{};
    final rawHelp = json['word_help'];
    if (rawHelp is Map) {
      rawHelp.forEach((key, value) {
        final word = '$key'.trim().toLowerCase();
        if (word.isNotEmpty) wordHelp[word] = StoryText.plain('$value');
      });
    }
    final acts =
        (json['activities'] as List?)
            ?.map(
              (e) => ActivityData.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList() ??
        <ActivityData>[];
    final exploreQuestions =
        (json['explore_questions'] as List?)
            ?.map(
              (e) => ActivityData.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList() ??
        <ActivityData>[];
    return StoryData(
      id: (json['id'] as num).toInt(),
      title: StoryText.plain((json['title'] as String?) ?? ''),
      location: StoryText.plain(
        (json['location'] as String?) ?? 'Unknown place',
      ),
      environment: (json['environment'] as String?) ?? 'village',
      description: StoryText.plain((json['description'] as String?) ?? ''),
      mapNote: StoryText.plain(
        (json['map_note'] as String?) ?? (json['location'] as String?) ?? '',
      ),
      mapPosition: Map<String, dynamic>.from(
        (json['map_position'] as Map?) ?? const {'x': 0.5, 'y': 0.1},
      ),
      illustration:
          (json['illustration'] as String?) ??
          (json['environment'] as String?) ??
          'village',
      isPlaceholder: (json['is_placeholder'] as bool?) ?? true,
      placeholderNote: StoryText.plain(
        (json['placeholder_note'] as String?) ?? '',
      ),
      requiredScore: (json['required_score'] as num?)?.toDouble() ?? 0.8,
      contentReady: (json['content_ready'] as bool?) ?? true,
      pages: pages,
      vocabulary: vocab,
      wordHelp: wordHelp,
      activities: acts,
      exploreQuestions: exploreQuestions,
      gameContent: Map<String, dynamic>.from(
        (json['game_content'] as Map?) ?? const {},
      ),
      session: (json['session'] as num?)?.toInt() ?? 0,
      competency: StoryText.plain((json['competency'] as String?) ?? ''),
      learnTitle: StoryText.plain((json['learn_title'] as String?) ?? ''),
      learnIntro: StoryText.plain((json['learn_intro'] as String?) ?? ''),
      learnBody:
          (json['learn_body'] as List?)
              ?.map((e) => StoryText.plain(e.toString()))
              .toList() ??
          const <String>[],
      designatedGame: (json['designated_game'] as String?) ?? '',
      contentStatus: (json['content_status'] as String?) ?? 'ready',
      contentNote: StoryText.plain((json['content_note'] as String?) ?? ''),
      alwaysUnlocked: (json['always_unlocked'] as bool?) ?? false,
    );
  }

  /// True when the session's own content is in place.
  bool get isSession => session > 0;

  /// True when the session is waiting for the story text and answer key.
  bool get isAwaitingSource => contentStatus == 'awaiting_source';

  /// True when a game has content the game screen can actually read.
  ///
  /// The older games use a list of rounds; the eight session games use one
  /// content map. Both count as playable, and an empty block does not.
  bool hasGameContent(String gameId) {
    final block = gameContent[gameId];
    if (block is List) return block.isNotEmpty;
    if (block is Map) return block.isNotEmpty;
    return false;
  }
}

class ResultAttempt {
  final String activityId;
  final String skill;
  final String type;
  final bool correct;
  /// Question or pair identifier within the activity (optional).
  final String? itemId;
  /// The answer the learner actually selected (optional, for audit/results).
  final String? selectedAnswer;
  /// The correct answer (optional, for feedback/results).
  final String? correctAnswer;
  /// Points earned for this response (0 or 1).
  final int pointsEarned;
  /// Unix timestamp in seconds (optional).
  final int? timestamp;
  /// Learner who gave the response (optional).
  final String? learnerId;

  ResultAttempt({
    required this.activityId,
    required this.skill,
    required this.type,
    required this.correct,
    this.itemId,
    this.selectedAnswer,
    this.correctAnswer,
    int? pointsEarned,
    this.timestamp,
    this.learnerId,
  }) : pointsEarned = pointsEarned ?? (correct ? 1 : 0);

  Map<String, dynamic> toJson() => {
    'activity_id': activityId,
    'skill': skill,
    'type': type,
    'correct': correct,
    'points_earned': pointsEarned,
    if (itemId != null) 'item_id': itemId,
    if (selectedAnswer != null) 'selected_answer': selectedAnswer,
    if (correctAnswer != null) 'correct_answer': correctAnswer,
    if (timestamp != null) 'timestamp': timestamp,
    if (learnerId != null) 'learner_id': learnerId,
  };

  factory ResultAttempt.fromJson(Map<String, dynamic> j) => ResultAttempt(
    activityId: (j['activity_id'] as String?) ?? '',
    skill: (j['skill'] as String?) ?? '',
    type: (j['type'] as String?) ?? '',
    correct: (j['correct'] as bool?) ?? false,
    itemId: j['item_id'] as String?,
    selectedAnswer: j['selected_answer'] as String?,
    correctAnswer: j['correct_answer'] as String?,
    pointsEarned: (j['points_earned'] as num?)?.toInt(),
    timestamp: (j['timestamp'] as num?)?.toInt(),
    learnerId: j['learner_id'] as String?,
  );
}

class GameResult {
  final String gameId;
  final int storyId;
  final String studentId;
  final double score;
  final int attempts;
  final int correct;
  final int incorrect;
  final int hints;
  final bool completed;
  final List<String> skillsTrained;
  GameResult({
    required this.gameId,
    required this.storyId,
    required this.studentId,
    required this.score,
    required this.attempts,
    required this.correct,
    required this.incorrect,
    required this.hints,
    required this.completed,
    required this.skillsTrained,
  });
  Map<String, dynamic> toJson() => {
    'game_id': gameId,
    'story_id': storyId,
    'student_id': studentId,
    'score': score,
    'attempts': attempts,
    'correct': correct,
    'incorrect': incorrect,
    'hints_used': hints,
    'completed': completed,
    'skills_trained': skillsTrained,
  };
}

// Lightweight constants.
const kSkillLabels = {
  'main_idea': 'Main Idea',
  'detail': 'Detail Hunt',
  'ordering': 'Put In Order',
  'sentence_meaning': 'Sentence Meaning',
  'inference': 'Reading Detective',
};

class StoryText {
  static const _tags = [
    'url',
    'b',
    'i',
    'u',
    's',
    'color',
    'fgcolor',
    'bgcolor',
    'outline',
    'font',
    'font_size',
    'img',
    'code',
    'kb',
    'center',
    'left',
    'right',
    'indent',
    'p',
    'br',
    'hr',
    'ol',
    'ul',
    'li',
    'table',
    'cell',
    'spoiler',
    'wave',
    'fade',
    'shake',
  ];
  static final _tagRe = RegExp(r'\[(\/?)([a-zA-Z_]+)(=[^\]]*)?\]');

  static String plain(String input) {
    final out = StringBuffer();
    var cursor = 0;
    for (final m in _tagRe.allMatches(input)) {
      final name = (m.group(2) ?? '').toLowerCase();
      if (_tags.contains(name)) {
        out.write(input.substring(cursor, m.start));
        cursor = m.end;
      }
    }
    out.write(input.substring(cursor));
    return out.toString();
  }

  static String rich(String input, List<VocabularyItem> vocab) {
    return plain(input);
  }
}
