class GameDefinition {
  final String id;
  final String title;
  final String subtitle;
  final String icon;
  final int color;
  final int difficulty;
  final List<String> skills;
  final String primarySkill;
  final String how;

  const GameDefinition({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.difficulty,
    required this.skills,
    required this.primarySkill,
    required this.how,
  });
}

/// Stable ids. These are written into save files and analytics, so they must
/// never change once shipped.
class GameRegistry {
  static const storyMatch = 'story_match';
  static const readingHunt = 'reading_hunt';
  static const wordQuest = 'word_quest';
  static const buildStory = 'build_story';
  static const adventureMaze = 'adventure_maze';
  static const storyPath = 'story_path';
  static const clueCollector = 'clue_collector';
  static const storyMaker = 'story_maker';

  // The eight games the session-flow document designates, one per session.
  static const String mainIdeaBoard = 'main_idea_board';
  static const String wordSearch = 'word_search';
  static const String pictureOrder = 'picture_order';
  static const String wordHunt = 'word_hunt';
  static const String wordGarden = 'word_garden';
  static const String sentenceBuilder = 'sentence_builder';
  static const String missionBoard = 'mission_board';
  static const String treasureQuest = 'treasure_quest';

  /// The games the eight sessions designate, in session order.
  static const List<GameDefinition> sessionGames = [
    GameDefinition(
      id: mainIdeaBoard,
      title: 'Build the Main Idea',
      subtitle: 'Find the idea and the details that support it',
      icon: '\u{1F3E1}',
      color: 0xFF2A9D8F,
      difficulty: 1,
      skills: ['main_idea', 'detail'],
      primarySkill: 'main_idea',
      how:
          'Choose the main idea, attach the detail that supports it, and '
          'answer the story questions.',
    ),
    GameDefinition(
      id: wordSearch,
      title: 'Word Search',
      subtitle: 'Find the hidden words, then answer',
      icon: '\u{1F50E}',
      color: 0xFF6C5CE7,
      difficulty: 2,
      skills: ['vocabulary', 'detail'],
      primarySkill: 'vocabulary',
      how:
          'Find each target word in the letter grid, then answer the story '
          'questions.',
    ),
    GameDefinition(
      id: pictureOrder,
      title: 'Put the Pictures in Order',
      subtitle: 'Order the events from first to last',
      icon: '\u{1F5BC}',
      color: 0xFF4C9A6A,
      difficulty: 2,
      skills: ['ordering', 'detail'],
      primarySkill: 'ordering',
      how:
          'Place the story pictures in the order they happened, then answer '
          'the questions.',
    ),
    GameDefinition(
      id: wordHunt,
      title: 'Word Hunt',
      subtitle: 'Trace hidden words in the letter grid',
      icon: '\u{1F575}',
      color: 0xFFE76F51,
      difficulty: 3,
      skills: ['vocabulary', 'inference'],
      primarySkill: 'vocabulary',
      how:
          'Trace each hidden word with your finger, then answer the story '
          'questions.',
    ),
    GameDefinition(
      id: wordGarden,
      title: 'Grow the Word Garden',
      subtitle: 'Every right answer grows a plant',
      icon: '\u{1F331}',
      color: 0xFF2F6B3A,
      difficulty: 2,
      skills: ['vocabulary', 'ordering'],
      primarySkill: 'vocabulary',
      how: 'Answer each task to grow a plant in the school garden.',
    ),
    GameDefinition(
      id: sentenceBuilder,
      title: 'Tap to Make a Sentence',
      subtitle: 'Put the words in order',
      icon: '\u{1F9F1}',
      color: 0xFF1E5252,
      difficulty: 3,
      skills: ['sentence_meaning', 'ordering'],
      primarySkill: 'sentence_meaning',
      how: 'Tap the word tiles to build a sentence that makes sense.',
    ),
    GameDefinition(
      id: missionBoard,
      title: 'Barangay Mission Board',
      subtitle: 'Match each person to the right task',
      icon: '\u{1F9D1}',
      color: 0xFFB8862A,
      difficulty: 3,
      skills: ['detail', 'main_idea'],
      primarySkill: 'detail',
      how:
          'Tap the person on a task, then tap the action that belongs to them.',
    ),
    GameDefinition(
      id: treasureQuest,
      title: 'The Story Treasure Quest',
      subtitle: 'Open every chest on the trail',
      icon: '\u{1F48E}',
      color: 0xFF8C5A2B,
      difficulty: 3,
      skills: ['main_idea', 'inference'],
      primarySkill: 'main_idea',
      how: 'Answer each reading challenge to open the chest and move on.',
    ),
  ];

  static const List<GameDefinition> all = [
    GameDefinition(
      id: storyMatch,
      title: 'Story Match',
      subtitle: 'Match each part of the story',
      icon: '🧩',
      color: 0xFF2A9D8F,
      difficulty: 1,
      skills: ['sentence_meaning', 'main_idea'],
      primarySkill: 'sentence_meaning',
      how: 'Match the sentence with what it means.',
    ),
    GameDefinition(
      id: readingHunt,
      title: 'Reading Hunt',
      subtitle: 'Read the clue, find the thing',
      icon: '🔍',
      color: 0xFFE76F51,
      difficulty: 2,
      skills: ['detail', 'inference'],
      primarySkill: 'detail',
      how: 'Read the clue and find the right object.',
    ),
    GameDefinition(
      id: wordQuest,
      title: 'Word Quest',
      subtitle: 'Hunt for the right word',
      icon: '💡',
      color: 0xFF6C5CE7,
      difficulty: 2,
      skills: ['vocabulary', 'sentence_meaning'],
      primarySkill: 'vocabulary',
      how: 'Find the word that matches the clue.',
    ),
    GameDefinition(
      id: buildStory,
      title: 'Build The Story',
      subtitle: 'Put the words in order',
      icon: '✏️',
      color: 0xFF4C9A6A,
      difficulty: 3,
      skills: ['sentence_meaning', 'ordering'],
      primarySkill: 'sentence_meaning',
      how: 'Put the words together to make the sentence.',
    ),
    GameDefinition(
      id: adventureMaze,
      title: 'Adventure Maze',
      subtitle: 'Follow the instructions',
      icon: '🗺️',
      color: 0xFF3A7CA5,
      difficulty: 3,
      skills: ['ordering', 'inference'],
      primarySkill: 'inference',
      how: 'Read the instruction and find the correct path.',
    ),
    GameDefinition(
      id: storyPath,
      title: 'Story Path',
      subtitle: 'Choose what happens next',
      icon: '➡️',
      color: 0xFF2A9D8F,
      difficulty: 2,
      skills: ['inference', 'main_idea'],
      primarySkill: 'inference',
      how: 'Read what happened, then choose the path the story really took.',
    ),
    GameDefinition(
      id: clueCollector,
      title: 'Clue Collector',
      subtitle: 'Gather clues, solve the case',
      icon: '🕵️',
      color: 0xFF6C5CE7,
      difficulty: 3,
      skills: ['detail', 'inference'],
      primarySkill: 'detail',
      how: 'Find the clues in the scene and work out what they prove.',
    ),
    GameDefinition(
      id: storyMaker,
      title: 'Story Maker',
      subtitle: 'Build the ending yourself',
      icon: '📖',
      color: 0xFF4C9A6A,
      difficulty: 3,
      skills: ['ordering', 'main_idea'],
      primarySkill: 'main_idea',
      how: 'Pick the events that make the ending the story really had.',
    ),
    ...sessionGames,
  ];

  static GameDefinition? byId(String id) {
    for (final g in all) {
      if (g.id == id) return g;
    }
    return null;
  }

  static List<String> get ids => all.map((g) => g.id).toList();
}
