import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/reference_widgets.dart';
import '../ui/design/storybook_widgets.dart';
import '../ui/game_thumbnails.dart';
import '../games/game_registry.dart';
import '../games/session_game.dart';
import '../state/learning_state.dart';
import '../ui/hub_nav.dart';

/// Games hub: official session mini-games (Practice Mode), independent Adventure
/// Games Practice Library (Story 9 content), and reading challenges.
/// Practice flows do not modify official session completion, 80% progression
/// threshold, or story unlocking.
class GamesScreen extends StatefulWidget {
  final LearningState state;
  const GamesScreen({super.key, required this.state});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  int _storyId = 1;

  // ---------------------------------------------------------------------------
  // TEMPORARY TESTING UNLOCK (authorized, reversible)
  // Set to false after live inspection to restore content-gated practice listing
  // (existing hasGameContent architecture remains intact below).
  // ---------------------------------------------------------------------------
  static const bool kTemporaryUnlockAllAdventureGamesForTesting = true;

  /// Story 9 (The Whispering River) provides compatible, independent practice
  /// content for all 8 Adventure Games. It is extra practice, not an official
  /// ninth session.
  static const int _adventurePracticeStoryId = 9;

  static const List<String> _adventureGameIds = [
    GameRegistry.storyMatch,
    GameRegistry.readingHunt,
    GameRegistry.wordQuest,
    GameRegistry.buildStory,
    GameRegistry.adventureMaze,
    GameRegistry.storyPath,
    GameRegistry.clueCollector,
    GameRegistry.storyMaker,
  ];

  static const _challenges = <(String, String, IconData)>[
    ('main_idea', 'Main Idea', Icons.lightbulb_outline_rounded),
    ('detail', 'Detail Hunt', Icons.search_rounded),
    ('ordering', 'Put In Order', Icons.format_list_numbered_rounded),
    ('sentence_meaning', 'Sentence Meaning', Icons.short_text_rounded),
    ('inference', 'Reading Detective', Icons.psychology_alt_rounded),
  ];

  static const _sessionTitles = <int, String>{
    1: 'A Loving Family',
    2: 'The Helpful Neighbors',
    3: 'A Sunday Visit',
    4: 'The Helpful Classmates',
    5: 'Our School Garden',
    6: 'The Safe Road',
    7: 'Helping Our Barangay',
    8: 'Learning About Our Place',
  };

  void _playOfficialGame(int sessionStoryId, String gameId) {
    // Practice/library launch: uses session content; does not unlock/complete sessions.
    Navigator.pushNamed(
      context,
      '/game',
      arguments: {'game_id': gameId, 'story_id': sessionStoryId},
    );
  }

  void _playAdventurePractice(GameDefinition def) {
    Navigator.pushNamed(
      context,
      '/game',
      arguments: {'game_id': def.id, 'story_id': _adventurePracticeStoryId},
    );
  }

  Future<void> _showAdventureIntro(
    BuildContext context,
    GameDefinition def,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AdventureIntroSheet(
        def: def,
        onStart: () {
          Navigator.of(ctx).pop();
          _playAdventurePractice(def);
        },
        onBack: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playable = widget.state.stories.where((s) => s.contentReady).toList();
    if (playable.isNotEmpty && !playable.any((s) => s.id == _storyId)) {
      _storyId = playable.first.id;
    }

    final official =
        <({int sessionId, String storyTitle, GameDefinition def})>[];
    for (var i = 1; i <= 8; i++) {
      final gid = SessionGame.designatedGame(i);
      final def = GameRegistry.byId(gid);
      if (def == null) continue;
      official.add((
        sessionId: i,
        storyTitle: _sessionTitles[i] ?? 'Session $i',
        def: def,
      ));
    }

    final practiceStory = widget.state.story(_adventurePracticeStoryId);
    final adventureGames = _adventureGameIds
        .map((id) => GameRegistry.byId(id))
        .whereType<GameDefinition>()
        .where(
          (g) => kTemporaryUnlockAllAdventureGamesForTesting
              ? true
              : (practiceStory?.hasGameContent(g.id) ?? false),
        )
        .toList();

    return QTalesPage(
      title: 'Games',
      subtitle: 'Practice Mode \u2022 progress stays safe',
      art: 'controller',
      tint: QTalesColors.skyBlueSoft,
      bottomNavigationBar: const HubNav(selected: 2),
      scroll: false,
      padding: EdgeInsets.zero,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
        children: [
          const StorybookSectionHeader(
            title: 'Mini-Game Library',
            subtitle: 'Tap a game tile to play it in Practice Mode.',
          ),
          const SizedBox(height: QTalesSpace.sm),
          LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              final cross = w >= 600 ? 4 : 2;
              final aspect = w < 360
                  ? 0.86
                  : (w < 420 ? 0.92 : (w < 600 ? 0.96 : 0.94));
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cross,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: aspect,
                ),
                itemCount: official.length,
                itemBuilder: (context, i) => _OfficialGameCard(
                  sessionId: official[i].sessionId,
                  storyTitle: official[i].storyTitle,
                  def: official[i].def,
                  onPlay: () => _playOfficialGame(
                    official[i].sessionId,
                    official[i].def.id,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: QTalesSpace.lg),
          const StorybookSectionHeader(
            title: 'Adventure Games Practice Library',
          ),
          const SizedBox(height: QTalesSpace.sm),
          // Temporary testing unlock active via kTemporaryUnlockAllAdventureGamesForTesting (see review docs).
          if (!kTemporaryUnlockAllAdventureGamesForTesting &&
              adventureGames.isEmpty)
            const StorybookEmptyState(
              icon: Icons.explore_outlined,
              title: 'Practice games unavailable',
              message:
                  'Adventure Games practice content could not be loaded right now. Official sessions and other practice activities are still available.',
            )
          else
            LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                final cross = w >= 600 ? 4 : 2;
                final aspect = w < 360 ? 0.88 : (w < 420 ? 0.92 : 0.96);
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cross,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: aspect,
                  ),
                  itemCount: adventureGames.length,
                  itemBuilder: (context, i) => _AdventureGameTile(
                    def: adventureGames[i],
                    onTap: () =>
                        _showAdventureIntro(context, adventureGames[i]),
                  ),
                );
              },
            ),
          const SizedBox(height: QTalesSpace.md),
          if (playable.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
              child: DropdownButtonFormField<int>(
                initialValue: _storyId,
                // Story titles are long, so the field must let the label
                // ellipsize instead of pushing the dropdown arrow off a 360 px
                // phone.
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Reading challenges story',
                ),
                items: playable
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(s.title, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _storyId = v ?? _storyId),
              ),
            ),
          const StorybookSectionHeader(
            title: 'Reading Challenges',
            subtitle:
                'Practice one skill. Practice never changes the story result.',
          ),
          const SizedBox(height: QTalesSpace.sm),
          for (final c in _challenges)
            Builder(
              builder: (context) {
                final st = widget.state.story(_storyId);
                final actIndex =
                    st?.activities.indexWhere((a) => a.skill == c.$1) ?? -1;
                final available =
                    st != null &&
                    st.contentReady &&
                    actIndex >= 0 &&
                    actIndex < st.activities.length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
                  child: StorybookCard(
                    padding: const EdgeInsets.all(QTalesSpace.md),
                    onTap: available
                        ? () => Navigator.pushNamed(
                            context,
                            '/activity',
                            arguments: {
                              'story_id': _storyId,
                              'index': actIndex,
                              'results': <Map<String, dynamic>>[],
                              'practice': true,
                            },
                          )
                        : null,
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: available
                                ? QTalesColors.goldSoft
                                : QTalesColors.locked.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(
                              QTalesRadius.md,
                            ),
                            border: Border.all(
                              color: available
                                  ? QTalesColors.gold.withValues(alpha: 0.6)
                                  : QTalesColors.locked,
                            ),
                          ),
                          child: Icon(
                            c.$3,
                            color: available
                                ? QTalesColors.goldDeep
                                : QTalesColors.locked,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: QTalesSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                c.$2,
                                style: QTalesType.titleSmall.copyWith(
                                  color: available
                                      ? QTalesColors.inkStrong
                                      : QTalesColors.inkMuted,
                                ),
                              ),
                              Text(
                                available
                                    ? 'Practice • does not change the story result'
                                    : 'Not available for this story yet',
                                style: QTalesType.caption.copyWith(
                                  color: QTalesColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          available
                              ? Icons.play_circle_fill_rounded
                              : Icons.lock_outline_rounded,
                          color: available
                              ? QTalesColors.primary
                              : QTalesColors.locked,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

}

class _OfficialGameCard extends StatefulWidget {
  final int sessionId;
  final String storyTitle;
  final GameDefinition def;
  final VoidCallback onPlay;
  const _OfficialGameCard({
    required this.sessionId,
    required this.storyTitle,
    required this.def,
    required this.onPlay,
  });
  @override
  State<_OfficialGameCard> createState() => _OfficialGameCardState();
}

class _OfficialGameCardState extends State<_OfficialGameCard> {
  bool _down = false;

  // Soft coordinated pastel accents per game tile (storybook palette).
  ({Color bg, Color panel, Color border}) _palette(String id) {
    switch (id) {
      case GameRegistry.mainIdeaBoard:
        return (
          bg: const Color(0xFFFFF8E8),
          panel: const Color(0xFFFFEFC2),
          border: const Color(0xFFE7C76A),
        );
      case GameRegistry.wordSearch:
        return (
          bg: const Color(0xFFF1F7FF),
          panel: const Color(0xFFDCEBFF),
          border: const Color(0xFF9EC5E8),
        );
      case GameRegistry.pictureOrder:
        return (
          bg: const Color(0xFFF6F2FF),
          panel: const Color(0xFFE7DDFB),
          border: const Color(0xFFBFA6E8),
        );
      case GameRegistry.wordHunt:
        return (
          bg: const Color(0xFFEFFBFB),
          panel: const Color(0xFFD4F1F1),
          border: const Color(0xFF8FD0CF),
        );
      case GameRegistry.wordGarden:
        return (
          bg: const Color(0xFFF1FBF1),
          panel: const Color(0xFFDDF3DD),
          border: const Color(0xFF9BCB9A),
        );
      case GameRegistry.sentenceBuilder:
        return (
          bg: const Color(0xFFFFF4EC),
          panel: const Color(0xFFFFE4CC),
          border: const Color(0xFFF0B47A),
        );
      case GameRegistry.missionBoard:
        return (
          bg: const Color(0xFFFFF6F2),
          panel: const Color(0xFFFFE3D8),
          border: const Color(0xFFE8A98A),
        );
      case GameRegistry.treasureQuest:
        return (
          bg: const Color(0xFFFFF9E9),
          panel: const Color(0xFFFFEAB8),
          border: const Color(0xFFDDB45C),
        );
      default:
        return (
          bg: QTalesColors.surface,
          panel: QTalesColors.primarySoft,
          border: QTalesColors.borderStrong,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.def;
    final accent = Color(def.color);
    final pal = _palette(def.id);
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Semantics(
      button: true,
      label: 'Play ${def.title}',
      child: GestureDetector(
        key: ValueKey('official-game-${widget.sessionId}'),
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onPlay,
        child: AnimatedScale(
          scale: !reduce && _down ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: pal.bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: pal.border.withValues(alpha: _down ? 0.95 : 0.75),
                width: 1.5,
              ),
              boxShadow: _down
                  ? QTalesShadow.pressed
                  : [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.10),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 10,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(8, 8, 8, 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(QTalesRadius.lg),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.75),
                          pal.panel.withValues(alpha: 0.95),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.contain,
                                child: GameThumbnail(gameId: def.id, size: 112),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(
                                QTalesRadius.pill,
                              ),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.35),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x14000000),
                                  blurRadius: 3,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Text(
                              'S${widget.sessionId}',
                              style: QTalesType.caption.copyWith(
                                fontSize: 10.5,
                                color: QTalesColors.inkStrong,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 9,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 2, 10, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          def.title,
                          key: ValueKey(
                            'official-game-title-${widget.sessionId}',
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: QTalesType.titleSmall.copyWith(
                            color: QTalesColors.inkStrong,
                            height: 1.1,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.storyTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: QTalesType.caption.copyWith(
                            color: accent.withValues(alpha: 0.95),
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdventureTilePalette {
  final Color bg;
  final Color panel;
  final Color border;
  const _AdventureTilePalette(this.bg, this.panel, this.border);
}

_AdventureTilePalette _adventurePalette(String id) {
  switch (id) {
    case GameRegistry.storyMatch:
      return const _AdventureTilePalette(
        Color(0xFFF6F2FF),
        Color(0xFFE7DDFB),
        Color(0xFFBFA6E8),
      );
    case GameRegistry.readingHunt:
      return const _AdventureTilePalette(
        Color(0xFFEFFBFB),
        Color(0xFFD4F1F1),
        Color(0xFF8FD0CF),
      );
    case GameRegistry.wordQuest:
      return const _AdventureTilePalette(
        Color(0xFFFFF8E8),
        Color(0xFFFFEFC2),
        Color(0xFFE7C76A),
      );
    case GameRegistry.buildStory:
      return const _AdventureTilePalette(
        Color(0xFFF1F7FF),
        Color(0xFFDCEBFF),
        Color(0xFF9EC5E8),
      );
    case GameRegistry.adventureMaze:
      return const _AdventureTilePalette(
        Color(0xFFF1FBF1),
        Color(0xFFDDF3DD),
        Color(0xFF9BCB9A),
      );
    case GameRegistry.storyPath:
      return const _AdventureTilePalette(
        Color(0xFFFFF4EC),
        Color(0xFFFFE4CC),
        Color(0xFFF0B47A),
      );
    case GameRegistry.clueCollector:
      return const _AdventureTilePalette(
        Color(0xFFFFF6F2),
        Color(0xFFFFE3D8),
        Color(0xFFE8A98A),
      );
    case GameRegistry.storyMaker:
      return const _AdventureTilePalette(
        Color(0xFFFFF9E9),
        Color(0xFFFFEAB8),
        Color(0xFFDDB45C),
      );
    default:
      return const _AdventureTilePalette(
        QTalesColors.surface,
        QTalesColors.primarySoft,
        QTalesColors.borderStrong,
      );
  }
}

class _AdventureGameTile extends StatefulWidget {
  final GameDefinition def;
  final VoidCallback onTap;
  const _AdventureGameTile({required this.def, required this.onTap});
  @override
  State<_AdventureGameTile> createState() => _AdventureGameTileState();
}

class _AdventureGameTileState extends State<_AdventureGameTile> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final def = widget.def;
    final pal = _adventurePalette(def.id);
    final accent = Color(def.color);
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Semantics(
      button: true,
      label: def.title,
      child: GestureDetector(
        key: ValueKey('adventure-tile-${def.id}'),
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: !reduce && _down ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            decoration: BoxDecoration(
              color: pal.bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: pal.border.withValues(alpha: _down ? 0.95 : 0.75),
                width: 1.5,
              ),
              boxShadow: _down
                  ? QTalesShadow.pressed
                  : [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.10),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 11,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(QTalesRadius.lg),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.75),
                          pal.panel.withValues(alpha: 0.95),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: GameThumbnail(gameId: def.id, size: 120),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                    child: Center(
                      child: Text(
                        def.title,
                        key: ValueKey('adventure-title-${def.id}'),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: QTalesType.titleSmall.copyWith(
                          color: QTalesColors.inkStrong,
                          height: 1.1,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdventureIntroSheet extends StatelessWidget {
  final GameDefinition def;
  final VoidCallback onStart;
  final VoidCallback onBack;
  const _AdventureIntroSheet({
    required this.def,
    required this.onStart,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final info = _adventureIntroInfo(def.id);
    final pal = _adventurePalette(def.id);
    final accent = Color(def.color);
    final bottom = MediaQuery.of(context).padding.bottom;
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, controller) => Container(
        decoration: BoxDecoration(
          color: QTalesColors.canvas,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(QTalesRadius.xl),
          ),
          border: Border.all(color: QTalesColors.border),
        ),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: QTalesColors.borderStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: ListView(
                controller: controller,
                padding: EdgeInsets.fromLTRB(
                  QTalesSpace.lg,
                  QTalesSpace.md,
                  QTalesSpace.lg,
                  QTalesSpace.lg + bottom,
                ),
                children: [
                  Container(
                    height: 140,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(QTalesRadius.xl),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white,
                          pal.panel.withValues(alpha: 0.95),
                        ],
                      ),
                      border: Border.all(
                        color: pal.border.withValues(alpha: 0.7),
                      ),
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: GameThumbnail(gameId: def.id, size: 120),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: QTalesSpace.sm),
                  Text(
                    def.title,
                    key: ValueKey('adventure-intro-title-${def.id}'),
                    textAlign: TextAlign.center,
                    style: QTalesType.headline.copyWith(
                      color: QTalesColors.inkStrong,
                      fontSize: 24,
                    ),
                  ),
                  const SizedBox(height: QTalesSpace.sm),
                  StorybookCard(
                    ornament: false,
                    padding: const EdgeInsets.all(QTalesSpace.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How to Play',
                          style: QTalesType.titleSmall.copyWith(color: accent),
                        ),
                        const SizedBox(height: 10),
                        for (var i = 0; i < info.steps.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    style: QTalesType.caption.copyWith(
                                      color: accent,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    info.steps[i],
                                    style: QTalesType.body.copyWith(
                                      color: QTalesColors.inkStrong,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: QTalesSpace.md),
                  StorybookCard(
                    ornament: false,
                    color: QTalesColors.cream,
                    padding: const EdgeInsets.all(QTalesSpace.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Example',
                          style: QTalesType.titleSmall.copyWith(
                            color: QTalesColors.inkStrong,
                          ),
                        ),
                        const SizedBox(height: 8),
                        info.example,
                      ],
                    ),
                  ),
                  const SizedBox(height: QTalesSpace.lg),
                  FilledButton.icon(
                    key: ValueKey('adventure-start-${def.id}'),
                    onPressed: onStart,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start Game'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      backgroundColor: QTalesColors.primary,
                      foregroundColor: Colors.white,
                      textStyle: QTalesType.button,
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    key: const ValueKey('adventure-intro-back'),
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdventureIntroInfo {
  final List<String> steps;
  final Widget example;
  const _AdventureIntroInfo({required this.steps, required this.example});
}

Widget _miniChip(String text, Color bg, Color border, {IconData? icon}) =>
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: border),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              text,
              style: QTalesType.caption.copyWith(
                color: QTalesColors.inkStrong,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

_AdventureIntroInfo _adventureIntroInfo(String id) {
  switch (id) {
    case GameRegistry.storyMatch:
      return _AdventureIntroInfo(
        steps: const [
          'Read the story cards on the left and the meaning cards on the right.',
          'Tap a story card, then tap the meaning that matches it (or drag to connect).',
          'Check your match. You get feedback and see the correct match if you are wrong.',
          'Match all the pairs to finish the adventure.',
        ],
        example: Row(
          children: [
            Expanded(
              child: _miniChip(
                'Story card',
                const Color(0xFFF6F2FF),
                const Color(0xFFBFA6E8),
                icon: Icons.menu_book_rounded,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                Icons.compare_arrows_rounded,
                color: QTalesColors.goldDeep,
              ),
            ),
            Expanded(
              child: _miniChip(
                'Matching meaning',
                const Color(0xFFEAF6FF),
                const Color(0xFF9EC5E8),
                icon: Icons.lightbulb_outline_rounded,
              ),
            ),
          ],
        ),
      );
    case GameRegistry.readingHunt:
      return _AdventureIntroInfo(
        steps: const [
          'Read the clue about the story scene.',
          'Look at the picture choices.',
          'Tap the object that the clue describes.',
          'Answer each clue to complete the hunt.',
        ],
        example: Row(
          children: [
            Expanded(
              child: _miniChip(
                'Clue: "It carries food."',
                const Color(0xFFFFF8E8),
                const Color(0xFFE7C76A),
                icon: Icons.search_rounded,
              ),
            ),
            const SizedBox(width: 8),
            _miniChip(
              'Basket',
              const Color(0xFFEFFBFB),
              const Color(0xFF8FD0CF),
              icon: Icons.check_circle_outline_rounded,
            ),
          ],
        ),
      );
    case GameRegistry.wordQuest:
      return _AdventureIntroInfo(
        steps: const [
          'Read the clue or question about a word.',
          'Look at the word choices.',
          'Tap the word that best answers the clue.',
          'Solve each word challenge to finish.',
        ],
        example: Row(
          children: [
            Expanded(
              child: _miniChip(
                'Clue: a place to buy things',
                const Color(0xFFFFF8E8),
                const Color(0xFFE7C76A),
              ),
            ),
            const SizedBox(width: 8),
            _miniChip(
              'market',
              const Color(0xFFEAF6FF),
              const Color(0xFF9EC5E8),
            ),
          ],
        ),
      );
    case GameRegistry.buildStory:
      return _AdventureIntroInfo(
        steps: const [
          'Look at the mixed-up word tiles.',
          'Tap tiles in order to build the sentence.',
          'Check your sentence, then answer the meaning question if one appears.',
          'Build all the sentences to complete the story.',
        ],
        example: Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _miniChip(
              'Maria',
              const Color(0xFFEAF6FF),
              const Color(0xFF9EC5E8),
            ),
            _miniChip('went', const Color(0xFFFFF4EC), const Color(0xFFF0B47A)),
            _miniChip('to', const Color(0xFFF1FBF1), const Color(0xFF9BCB9A)),
            _miniChip(
              'market',
              const Color(0xFFFFF8E8),
              const Color(0xFFE7C76A),
            ),
          ],
        ),
      );
    case GameRegistry.adventureMaze:
      return _AdventureIntroInfo(
        steps: const [
          'Read the route instruction carefully.',
          'Tap the next place on the route in the correct order.',
          'Each step is checked and you get feedback.',
          'Follow the whole route to finish the maze.',
        ],
        example: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _miniChip(
              'Route: Home → Market → River',
              const Color(0xFFF1FBF1),
              const Color(0xFF9BCB9A),
              icon: Icons.route_rounded,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _miniChip(
                  '1. Home',
                  const Color(0xFFFFF8E8),
                  const Color(0xFFE7C76A),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward_rounded, size: 16),
                const SizedBox(width: 6),
                _miniChip(
                  '2. Market',
                  const Color(0xFFEAF6FF),
                  const Color(0xFF9EC5E8),
                ),
              ],
            ),
          ],
        ),
      );
    case GameRegistry.storyPath:
      return _AdventureIntroInfo(
        steps: const [
          'Read what happened in the story.',
          'Look at the choices on the path.',
          'Tap the choice that really happened in the story.',
          'Choose the right path for each round.',
        ],
        example: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _miniChip(
              'What really happened?',
              const Color(0xFFFFF4EC),
              const Color(0xFFF0B47A),
              icon: Icons.alt_route_rounded,
            ),
            const SizedBox(height: 8),
            _miniChip(
              'Maria bought food at the market.',
              const Color(0xFFF1F7FF),
              const Color(0xFF9EC5E8),
            ),
          ],
        ),
      );
    case GameRegistry.clueCollector:
      return _AdventureIntroInfo(
        steps: const [
          'Tap each clue card to open it and read the clues.',
          'Think about what all the clues show together.',
          'Choose the answer that matches the evidence.',
          'Solve each set of clues to finish.',
        ],
        example: Row(
          children: [
            _miniChip(
              'Clue 1',
              const Color(0xFFFFF6F2),
              const Color(0xFFE8A98A),
              icon: Icons.lightbulb_outline_rounded,
            ),
            const SizedBox(width: 6),
            _miniChip(
              'Clue 2',
              const Color(0xFFFFF8E8),
              const Color(0xFFE7C76A),
              icon: Icons.lightbulb_outline_rounded,
            ),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward_rounded, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: _miniChip(
                'Answer',
                const Color(0xFFEFFBFB),
                const Color(0xFF8FD0CF),
              ),
            ),
          ],
        ),
      );
    case GameRegistry.storyMaker:
      return _AdventureIntroInfo(
        steps: const [
          'Read the story beats shown as mixed-up parts.',
          'Tap the beats in the order they happened.',
          'Check your story order.',
          'Arrange all the beats correctly to finish the story.',
        ],
        example: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _miniChip(
              '1. Beginning',
              const Color(0xFFFFF9E9),
              const Color(0xFFDDB45C),
            ),
            const SizedBox(height: 6),
            _miniChip(
              '2. Middle',
              const Color(0xFFEAF6FF),
              const Color(0xFF9EC5E8),
            ),
            const SizedBox(height: 6),
            _miniChip(
              '3. Ending',
              const Color(0xFFF1FBF1),
              const Color(0xFF9BCB9A),
            ),
          ],
        ),
      );
    default:
      return _AdventureIntroInfo(
        steps: const [
          'Read the instructions.',
          'Play the game.',
          'Finish the adventure.',
        ],
        example: const SizedBox.shrink(),
      );
  }
}
