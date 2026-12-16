import 'game_registry.dart';

/// SessionGame - WHICH GAME each learning session is about.
///
/// One game per session, taken straight from the client's session-flow
/// document, and there is deliberately no fallback: a session with no
/// playable game reports the gap rather than silently substituting another
/// game, because silent substitution is what made sessions feel identical.
class SessionGame {
  /// The designated game of each session, in session order.
  ///
  /// Index 0 is unused. Session 9 is the extra practice story that sits
  /// outside the eight-session sequence.
  static const List<String> designated = [
    '', // index 0 unused
    GameRegistry.mainIdeaBoard, // session 1
    GameRegistry.wordSearch, // session 2
    GameRegistry.pictureOrder, // session 3
    GameRegistry.wordHunt, // session 4
    GameRegistry.wordGarden, // session 5
    GameRegistry.sentenceBuilder, // session 6
    GameRegistry.missionBoard, // session 7
    GameRegistry.treasureQuest, // session 8
    GameRegistry.storyMatch, // the extra practice story
  ];

  static String designatedGame(int storyId) {
    if (storyId <= 0 || storyId >= designated.length) return '';
    return designated[storyId];
  }

  static bool isDesignatedFor(int storyId, String gameId) =>
      designatedGame(storyId) == gameId && gameId.isNotEmpty;

  /// Session 1 is named outright so a first-time reader knows the format.
  /// Sessions 2-8 stay hidden until the story intro.
  static String teaserTitle(int storyId) {
    final gid = designatedGame(storyId);
    if (gid.isEmpty) return '';
    if (storyId <= 1) return GameRegistry.byId(gid)?.title ?? '';
    return '???';
  }

  static String fullTitle(int storyId) {
    final gid = designatedGame(storyId);
    return gid.isEmpty ? '' : GameRegistry.byId(gid)?.title ?? '';
  }

  /// The eight sessions and the game each one designates.
  static const Map<int, String> sessionGames = {
    1: GameRegistry.mainIdeaBoard,
    2: GameRegistry.wordSearch,
    3: GameRegistry.pictureOrder,
    4: GameRegistry.wordHunt,
    5: GameRegistry.wordGarden,
    6: GameRegistry.sentenceBuilder,
    7: GameRegistry.missionBoard,
    8: GameRegistry.treasureQuest,
  };

  /// Human readable configuration faults; empty means the mapping is healthy.
  static List<String> audit() {
    final out = <String>[];
    final seen = <String, int>{};
    for (var i = 1; i < designated.length; i++) {
      final gid = designated[i];
      if (gid.isEmpty) {
        out.add('session $i has NO designated game');
        continue;
      }
      if (!GameRegistry.ids.contains(gid)) {
        out.add("session $i -> '$gid' is not in GameRegistry");
        continue;
      }
      if (seen.containsKey(gid)) {
        out.add("sessions ${seen[gid]} and $i both use '$gid'");
      } else {
        seen[gid] = i;
      }
    }
    return out;
  }

  static bool get isComplete => audit().isEmpty;
}
