import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../games/adventure_maze_game.dart';
import '../games/main_idea_board_game.dart';
import '../games/mission_board_game.dart';
import '../games/picture_order_game.dart';
import '../games/sentence_builder_game.dart';
import '../games/treasure_quest_game.dart';
import '../games/word_garden_game.dart';
import '../games/word_hunt_game.dart';
import '../games/word_search_game.dart';
import '../games/build_story_game.dart';
import '../games/clue_collector_game.dart';
import '../games/game_registry.dart';
import '../games/game_shell.dart';
import '../ui/design/q_tales_tokens.dart';
import '../ui/storybook_page.dart';
import '../ui/design/storybook_widgets.dart';
import '../ui/journey_ticket.dart';
import '../games/reading_hunt_game.dart';
import '../games/story_maker_game.dart';
import '../games/story_match_game.dart';
import '../games/story_path_game.dart';
import '../games/word_quest_game.dart';
import '../models/app_models.dart';
import '../services/game_session.dart';
import '../state/learning_state.dart';

class GameScreen extends StatefulWidget {
  final LearningState state;
  final String? initialGameId;
  final int? initialStoryId;
  const GameScreen({
    super.key,
    required this.state,
    this.initialGameId,
    this.initialStoryId,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  String gameId = '';
  int storyId = 1;
  List<Map<String, dynamic>> rounds = [];

  /// The game's own content block. The eight session games are driven by one
  /// block of session data rather than by a list of rounds.
  Map<String, dynamic> gameBlock = const {};
  GameSession? session;
  bool finished = false;
  bool invalid = false;
  Map<String, dynamic>? afterJourney;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    gameId =
        (args is Map ? args['game_id'] : null) as String? ??
        widget.initialGameId ??
        '';
    storyId =
        (args is Map ? args['story_id'] as int? : null) ??
        widget.initialStoryId ??
        1;
    if (args is Map && args['after_journey'] is Map) {
      afterJourney = Map<String, dynamic>.from(args['after_journey'] as Map);
    }
    if (GameRegistry.byId(gameId) == null) {
      invalid = true;
    }
    if (!invalid && session == null) _start();
  }

  void _start() {
    if (invalid) return;
    if (GameRegistry.byId(gameId) == null) {
      invalid = true;
      return;
    }
    final s = widget.state.story(storyId);
    final block = s?.gameContent[gameId];
    if (block is List) {
      rounds = block
          .map(
            (e) =>
                Map<String, dynamic>.from(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    } else if (block is Map) {
      gameBlock = Map<String, dynamic>.from(block);
    }
    // The learner identity is captured when play begins, so a result can never
    // be filed under whoever happens to be active when the child walks away.
    final sid = widget.state.resolveLearner();
    session = GameSession(
      definition: GameRegistry.byId(gameId)!,
      storyId: storyId,
      studentId: sid,
    );
  }

  /// The sentence builder reads its sentences from the block, but the block
  /// may also carry them under a different key, so the two are merged here.
  Map<String, dynamic> blockForSentenceBuilder() {
    if (gameBlock['sentences'] is List) return gameBlock;
    final s = widget.state.story(storyId);
    final block = s?.gameContent[gameId];
    if (block is Map) {
      return Map<String, dynamic>.from(block);
    }
    return gameBlock;
  }

  void _finish(bool completed) {
    final s = session;
    if (s == null) return;
    s.completed = completed;
    final result = GameResult(
      gameId: s.gameId,
      storyId: s.storyId,
      studentId: s.studentId,
      score: s.score(),
      attempts: s.answered,
      correct: s.correct,
      incorrect: s.incorrect,
      hints: s.hints,
      completed: completed,
      skillsTrained: s.skills,
    );
    widget.state.recordGameResult(result);
    setState(() => finished = true);
  }

  void _replay() {
    setState(() {
      finished = false;
      session = null;
      rounds = [];
      gameBlock = const {};
      _start();
    });
  }

  /// Dynamic, encouraging result copy from actual [GameSession] data.
  /// Completion is celebrated independently from correctness; no perfect-score
  /// celebration appears for low scores, and nothing implies official passing.
  _PracticeResultTone _practiceResultTone(GameSession s) {
    if (s.answered <= 0) {
      return const _PracticeResultTone(
        title: 'Adventure Complete!',
        subtitle: 'Great job! Keep discovering new stories!',
        message:
            'You finished this practice adventure. You explored, learned, and tried your best!',
        accent: QTalesColors.secondary,
        celebrate: false,
      );
    }
    final score = s.score();
    if (score >= 1.0) {
      return const _PracticeResultTone(
        title: 'Adventure Complete!',
        subtitle: 'Amazing work, Explorer!',
        message:
            'You answered every question correctly in this adventure. Wonderful reading!',
        accent: QTalesColors.goldDeep,
        celebrate: true,
      );
    }
    if (score >= 0.8) {
      return const _PracticeResultTone(
        title: 'Adventure Complete!',
        subtitle: 'Amazing work, Explorer!',
        message:
            'You showed great reading skills in this adventure. Keep shining!',
        accent: QTalesColors.goldDeep,
        celebrate: true,
      );
    }
    if (score >= 0.5) {
      return const _PracticeResultTone(
        title: 'Adventure Complete!',
        subtitle: 'You completed your adventure!',
        message:
            'Great effort! You\'re getting stronger with every try. Play again to keep growing!',
        accent: QTalesColors.primary,
        celebrate: true,
      );
    }
    return const _PracticeResultTone(
      title: 'Adventure Complete!',
      subtitle: 'Great job! Keep discovering new stories!',
      message:
          'You finished the challenge. Every try helps you learn and become a better reader!',
      accent: QTalesColors.teal,
      celebrate: true,
    );
  }

  Widget _buildResultScreen(BuildContext context, GameDefinition def) {
    final s = session!;
    final answered = s.answered;
    final correct = s.correct;
    final incorrect = s.incorrect;
    final hasScored = answered > 0;
    final pctValue = hasScored ? s.score().clamp(0.0, 1.0) : 0.0;
    final pct = hasScored ? (pctValue * 100).round() : 0;
    final partner = widget.state.playMode == PlayMode.partner
        ? widget.state.partnerOf(s.studentId)
        : null;
    final tone = _practiceResultTone(s);
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final compact = MediaQuery.of(context).size.width < 380;

    Widget statTile(String label, String value, IconData ic, Color c) =>
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(QTalesRadius.md),
            border: Border.all(color: c.withValues(alpha: 0.22)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(ic, color: c, size: 17),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                textAlign: TextAlign.center,
                style: QTalesType.titleSmall.copyWith(
                  color: QTalesColors.inkStrong,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: QTalesType.caption.copyWith(
                  fontSize: 10.5,
                  color: QTalesColors.inkMuted,
                ),
              ),
            ],
          ),
        );

    final hero = _AdventureCompletionHero(
      compact: compact,
      animate: !reduceMotion && tone.celebrate,
    );

    return Scaffold(
      backgroundColor: QTalesColors.canvas,
      appBar: StorybookAppBar(
        title: def.title,
        overline: 'PRACTISE',
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                QTalesSpace.md,
                QTalesSpace.xs,
                QTalesSpace.md,
                QTalesSpace.sm + MediaQuery.of(context).padding.bottom,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: reduceMotion ? 1.0 : 0.0, end: 1.0),
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 480),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, child) => Opacity(
                          opacity: v,
                          child: Transform.translate(
                            offset: Offset(0, (1 - v) * 12),
                            child: child,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              QTalesRadius.xl,
                            ),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFEAF6FF),
                                Color(0xFFFFFDF7),
                                Color(0xFFFFF4D8),
                              ],
                            ),
                            border: Border.all(color: const Color(0xFFD6E8F5)),
                            boxShadow: QTalesShadow.card,
                          ),
                          padding: const EdgeInsets.all(QTalesSpace.sm),
                          child: Column(
                            children: [
                              hero,
                              const SizedBox(height: 6),
                              Text(
                                tone.title,
                                textAlign: TextAlign.center,
                                style: QTalesType.headline.copyWith(
                                  color: QTalesColors.inkStrong,
                                  fontSize: compact ? 24 : 26,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tone.subtitle,
                                textAlign: TextAlign.center,
                                style: QTalesType.titleSmall.copyWith(
                                  color: tone.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                def.title,
                                textAlign: TextAlign.center,
                                style: QTalesType.bodySmall.copyWith(
                                  color: QTalesColors.inkSoft,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                tone.message,
                                textAlign: TextAlign.center,
                                style: QTalesType.body.copyWith(
                                  color: QTalesColors.inkSoft,
                                  height: 1.3,
                                ),
                              ),
                              if (s.completed) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    const _AchievementPill(
                                      icon: Icons.workspace_premium_rounded,
                                      label: 'Adventure Completed',
                                      color: QTalesColors.success,
                                      bg: QTalesColors.successSoft,
                                    ),
                                    if (hasScored && pctValue >= 1.0)
                                      const _AchievementPill(
                                        icon: Icons.star_rounded,
                                        label: 'Perfect Adventure',
                                        color: QTalesColors.goldDeep,
                                        bg: QTalesColors.goldSoft,
                                      ),
                                    if (hasScored &&
                                        pctValue >= 0.8 &&
                                        pctValue < 1.0)
                                      const _AchievementPill(
                                        icon: Icons.stars_rounded,
                                        label: 'Star Explorer',
                                        color: QTalesColors.goldDeep,
                                        bg: QTalesColors.goldSoft,
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: QTalesSpace.xs),
                      StorybookCard(
                        ornament: false,
                        padding: const EdgeInsets.all(QTalesSpace.sm),
                        child: hasScored
                            ? Column(
                                children: [
                                  Text(
                                    'Your Results',
                                    style: QTalesType.titleSmall.copyWith(
                                      color: QTalesColors.inkStrong,
                                    ),
                                  ),
                                  const SizedBox(height: QTalesSpace.sm),
                                  TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0.0, end: pctValue),
                                    duration: reduceMotion
                                        ? Duration.zero
                                        : const Duration(milliseconds: 900),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, progress, _) {
                                      final shownPct = (progress * 100).round();
                                      return SizedBox(
                                        height: compact ? 88 : 100,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            SizedBox(
                                              width: compact ? 80 : 92,
                                              height: compact ? 80 : 92,
                                              child: CircularProgressIndicator(
                                                value: progress,
                                                strokeWidth: 10,
                                                backgroundColor: QTalesColors
                                                    .border
                                                    .withValues(alpha: 0.45),
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(tone.accent),
                                              ),
                                            ),
                                            Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  '$shownPct%',
                                                  style: QTalesType.headline
                                                      .copyWith(
                                                        color: QTalesColors
                                                            .inkStrong,
                                                        fontSize: compact
                                                            ? 22
                                                            : 24,
                                                      ),
                                                ),
                                                Text(
                                                  'correct',
                                                  style: QTalesType.caption
                                                      .copyWith(
                                                        color: QTalesColors
                                                            .inkMuted,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$correct correct - $incorrect incorrect - $answered total',
                                    textAlign: TextAlign.center,
                                    style: QTalesType.bodySmall.copyWith(
                                      color: QTalesColors.inkSoft,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Total score: $correct / $answered ($pct%)',
                                    textAlign: TextAlign.center,
                                    style: QTalesType.caption.copyWith(
                                      color: QTalesColors.inkMuted,
                                    ),
                                  ),
                                  if (s.hints > 0)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        'Hints used: ${s.hints}',
                                        style: QTalesType.caption.copyWith(
                                          color: QTalesColors.inkMuted,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: QTalesSpace.sm),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: statTile(
                                          'Correct',
                                          '$correct',
                                          Icons.check_circle_rounded,
                                          QTalesColors.success,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: statTile(
                                          'Incorrect',
                                          '$incorrect',
                                          Icons.cancel_rounded,
                                          QTalesColors.danger,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: statTile(
                                          'Total',
                                          '$answered',
                                          Icons.quiz_rounded,
                                          QTalesColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEAF6FF),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFB9DDF3),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.explore_rounded,
                                      color: QTalesColors.primary,
                                      size: 30,
                                    ),
                                  ),
                                  const SizedBox(height: QTalesSpace.sm),
                                  Text(
                                    'Adventure completed!',
                                    textAlign: TextAlign.center,
                                    style: QTalesType.title.copyWith(
                                      color: QTalesColors.inkStrong,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'This activity focused on exploring and learning, rather than earning points.',
                                    textAlign: TextAlign.center,
                                    style: QTalesType.body.copyWith(
                                      color: QTalesColors.inkSoft,
                                      height: 1.35,
                                    ),
                                  ),
                                  if (s.hints > 0)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        'Hints used: ${s.hints}',
                                        style: QTalesType.caption.copyWith(
                                          color: QTalesColors.inkMuted,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                      ),
                      const SizedBox(height: QTalesSpace.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F8F3),
                          borderRadius: BorderRadius.circular(QTalesRadius.md),
                          border: Border.all(color: const Color(0xFFBFE3C8)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.shield_outlined,
                                color: QTalesColors.success,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Practice Adventure: Your official story progress stays safe!',
                                    style: QTalesType.bodySmall.copyWith(
                                      color: QTalesColors.greenInk,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'You can play again and keep learning.',
                                    style: QTalesType.caption.copyWith(
                                      color: QTalesColors.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: QTalesSpace.sm),
                      _ActionButton(
                        primary: true,
                        icon: Icons.replay_rounded,
                        label: 'Play Again',
                        onPressed: _replay,
                      ),
                      if (afterJourney != null) ...[
                        const SizedBox(height: 8),
                        if (partner != null) ...[
                          _ActionButton(
                            primary: false,
                            icon: Icons.people_alt_rounded,
                            label: 'Pass to ${partner.name}',
                            onPressed: () {
                              widget.state.setActiveStudent(partner.id);
                              _replay();
                            },
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'The next round is saved for ${partner.name}.',
                            textAlign: TextAlign.center,
                            style: QTalesType.caption.copyWith(
                              color: QTalesColors.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        // The official-session variant packs the two secondary
                        // actions onto one row so every action stays visible
                        // on one screen, even on a small phone.
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => Navigator.pushReplacementNamed(
                                  context,
                                  '/result',
                                  arguments: {
                                    'story_id': storyId,
                                    'summary': afterJourney,
                                  },
                                ),
                                icon: const Icon(
                                  Icons.emoji_events_outlined,
                                  size: 18,
                                ),
                                label: const Text(
                                  'See My Story Result',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12.5),
                                ),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(46),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(
                                  Icons.grid_view_rounded,
                                  size: 18,
                                ),
                                label: const Text(
                                  'Back to Games',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12.5),
                                ),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(46),
                                  side: const BorderSide(
                                    color: QTalesColors.borderStrong,
                                  ),
                                  foregroundColor: QTalesColors.inkStrong,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        if (partner != null) ...[
                          const SizedBox(height: 8),
                          _ActionButton(
                            primary: false,
                            icon: Icons.people_alt_rounded,
                            label: 'Pass to ${partner.name}',
                            onPressed: () {
                              widget.state.setActiveStudent(partner.id);
                              _replay();
                            },
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'The next round is saved for ${partner.name}.',
                            textAlign: TextAlign.center,
                            style: QTalesType.caption.copyWith(
                              color: QTalesColors.inkMuted,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.grid_view_rounded, size: 19),
                          label: const Text('Back to Games'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            side: const BorderSide(
                              color: QTalesColors.borderStrong,
                            ),
                            foregroundColor: QTalesColors.inkStrong,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (invalid) {
      return Scaffold(
        backgroundColor: QTalesColors.canvas,
        appBar: const StorybookAppBar(
          title: 'Game not available',
          overline: 'PRACTISE',
        ),
        body: StorybookEmptyState(
          icon: Icons.block_rounded,
          title: 'This game is not available',
          message:
              'No game matches this request, so nothing was started and '
              'no progress was recorded.',
          action: FilledButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.map_outlined, size: 20),
            label: const Text('Back'),
          ),
        ),
      );
    }
    final def = GameRegistry.byId(gameId)!;
    if (finished && session != null) {
      return _buildResultScreen(context, def);
    }

    if (session == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (rounds.isEmpty && gameBlock.isEmpty) {
      return Scaffold(
        backgroundColor: QTalesColors.canvas,
        appBar: StorybookAppBar(title: def.title, overline: 'PRACTISE'),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'This story has no ${def.title} content yet.\n\nThe location is still visible on the map, and the activity set remains available.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final Widget game;
    switch (gameId) {
      case GameRegistry.storyMatch:
        game = StoryMatchGame(
          rounds: rounds,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.readingHunt:
        game = ReadingHuntGame(
          rounds: rounds,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.wordQuest:
        game = WordQuestGame(
          rounds: rounds,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.buildStory:
        game = BuildStoryGame(
          rounds: rounds,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.adventureMaze:
        game = AdventureMazeGame(
          rounds: rounds,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.storyPath:
        game = StoryPathGame(
          rounds: rounds,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.clueCollector:
        game = ClueCollectorGame(
          rounds: rounds,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.storyMaker:
        game = StoryMakerGame(
          rounds: rounds,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.mainIdeaBoard:
        game = MainIdeaBoardGame(
          block: gameBlock,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.wordSearch:
        game = WordSearchGame(
          block: gameBlock,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.pictureOrder:
        game = PictureOrderGame(
          block: gameBlock,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.wordHunt:
        game = WordHuntGame(
          block: gameBlock,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.wordGarden:
        game = WordGardenGame(
          block: gameBlock,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.sentenceBuilder:
        game = SentenceBuilderGame(
          block: blockForSentenceBuilder(),
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.missionBoard:
        game = MissionBoardGame(
          block: gameBlock,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      case GameRegistry.treasureQuest:
        game = TreasureQuestGame(
          block: gameBlock,
          session: session!,
          onComplete: () => _finish(true),
          onExit: () => _finish(false),
        );
      default:
        game = StorybookEmptyState(
          icon: Icons.block_rounded,
          title: 'This game is not available',
          message:
              'No game matches this request, so nothing was started and '
              'no progress was recorded.',
          action: FilledButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.map_outlined, size: 20),
            label: const Text('Back'),
          ),
        );
    }
    return JourneyStripScope(
      strip: afterJourney != null
          ? JourneyTicket(current: 2, gameLabel: def.title)
          : null,
      child: game,
    );
  }
}

class _PracticeResultTone {
  final String title;
  final String subtitle;
  final String message;
  final Color accent;
  final bool celebrate;

  const _PracticeResultTone({
    required this.title,
    required this.subtitle,
    required this.message,
    required this.accent,
    required this.celebrate,
  });
}

class _AchievementPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  const _AchievementPill({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(QTalesRadius.pill),
      border: Border.all(color: color.withValues(alpha: 0.35)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: QTalesType.caption.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _ActionButton extends StatefulWidget {
  final bool primary;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  const _ActionButton({
    required this.primary,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final child = FilledButton.icon(
      onPressed: widget.onPressed,
      icon: Icon(widget.icon, size: 20),
      label: Text(widget.label),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        backgroundColor: widget.primary
            ? QTalesColors.primary
            : QTalesColors.surface,
        foregroundColor: widget.primary ? Colors.white : QTalesColors.inkStrong,
        side: widget.primary
            ? BorderSide.none
            : const BorderSide(color: QTalesColors.borderStrong, width: 1.4),
        textStyle: QTalesType.button,
        elevation: widget.primary ? 1 : 0,
      ),
    );
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedScale(
        scale: !reduce && _down ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: child,
      ),
    );
  }
}

class _AdventureCompletionHero extends StatelessWidget {
  final bool compact;
  final bool animate;
  const _AdventureCompletionHero({
    required this.compact,
    required this.animate,
  });

  @override
  Widget build(BuildContext context) {
    // Smaller than before so the illustration complements the message
    // instead of dominating the first screen.
    final h = compact ? 72.0 : 84.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: animate ? 0.0 : 1.0, end: 1.0),
      duration: animate ? const Duration(milliseconds: 700) : Duration.zero,
      curve: Curves.easeOutBack,
      builder: (context, t, _) => Transform.scale(
        scale: 0.96 + 0.04 * t,
        child: SizedBox(
          height: h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _AdventureCelebrationPainter(progress: t),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdventureCelebrationPainter extends CustomPainter {
  final double progress;
  const _AdventureCelebrationPainter({required this.progress});

  void _star(Canvas c, Offset o, double r, Color col, {double rot = 0}) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + rot + i * math.pi / 5;
      final rr = i.isEven ? r : r * 0.45;
      final p = Offset(o.dx + math.cos(a) * rr, o.dy + math.sin(a) * rr);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    c.drawPath(path, Paint()..color = col);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // The illustration was drawn for a 168px slot. Scale it uniformly to fit
    // the compact slot so nothing clips or distorts.
    final scale = size.height / 168.0;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-size.width / 2, -84.0);
    final cx = size.width / 2;
    final cy = 84.0;
    // soft glow
    canvas.drawCircle(
      Offset(cx, cy + 10),
      size.shortestSide * 0.42,
      Paint()..color = const Color(0xFFFFF3C4).withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      Offset(cx - 40, cy - 10),
      size.shortestSide * 0.22,
      Paint()..color = const Color(0xFFDFF3FF).withValues(alpha: 0.55),
    );
    // floating sparkles/confetti (subtle, progress-animated)
    final sparkles = [
      (Offset(cx - 78, 18 + (1 - progress) * 8), 6.0, const Color(0xFFFFD54F)),
      (Offset(cx + 74, 22 + (1 - progress) * 10), 5.0, const Color(0xFF81D4FA)),
      (Offset(cx - 92, 54), 4.0, const Color(0xFFA5D6A7)),
      (Offset(cx + 88, 58), 4.5, const Color(0xFFFFAB91)),
      (Offset(cx - 58, 8), 4.0, const Color(0xFFCE93D8)),
      (Offset(cx + 54, 10), 4.0, const Color(0xFFFFF176)),
    ];
    for (final s in sparkles) {
      _star(canvas, s.$1, s.$2, s.$3.withValues(alpha: 0.9));
    }
    // open storybook base
    final book = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy + 34), width: 150, height: 54),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      book.shift(const Offset(0, 3)),
      Paint()..color = Colors.black.withValues(alpha: 0.08),
    );
    canvas.drawRRect(
      book,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFFDF6), Color(0xFFF3E6BE)],
        ).createShader(book.outerRect),
    );
    canvas.drawRRect(
      book,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFFD8C08A),
    );
    canvas.drawLine(
      Offset(cx, cy + 8),
      Offset(cx, cy + 60),
      Paint()
        ..color = const Color(0xFFD8C08A)
        ..strokeWidth = 1.2,
    );
    for (var i = 0; i < 3; i++) {
      final y = cy + 18.0 + i * 10;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 58, y, 40, 3),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFC7DBEA),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx + 18, y, 40, 3),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFC7DBEA),
      );
    }
    // treasure/map accent
    final chestC = Offset(cx + 62, cy + 18);
    final chest = RRect.fromRectAndRadius(
      Rect.fromCenter(center: chestC, width: 34, height: 22),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      chest,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFC9894E), Color(0xFFA86832)],
        ).createShader(chest.outerRect),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: chestC.translate(0, -7), width: 34, height: 10),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFB77746),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: chestC.translate(0, -1), width: 6, height: 7),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFFFD54F),
    );
    // map ribbon
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx - 64, cy + 16),
          width: 30,
          height: 22,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFF6E7C1),
    );
    canvas.drawPath(
      Path()
        ..moveTo(cx - 74, cy + 22)
        ..quadraticBezierTo(cx - 64, cy + 14, cx - 56, cy + 18),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFD97A3A)
        ..strokeCap = StrokeCap.round,
    );
    // happy explorer children (simple 2D storybook figures)
    void kid(Offset k, Color shirt, bool wave) {
      canvas.drawCircle(
        k.translate(0, -2),
        12,
        Paint()..color = const Color(0xFFF2C9A0),
      );
      canvas.drawPath(
        Path()
          ..moveTo(k.dx - 12, k.dy - 8)
          ..quadraticBezierTo(k.dx, k.dy - 20, k.dx + 12, k.dy - 8)
          ..quadraticBezierTo(k.dx, k.dy - 12, k.dx - 12, k.dy - 8),
        Paint()..color = const Color(0xFF6D4C41),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: k.translate(0, 14), width: 20, height: 20),
          const Radius.circular(7),
        ),
        Paint()..color = shirt,
      );
      for (final dx in [-4.0, 4.0]) {
        canvas.drawCircle(
          k.translate(dx, -4),
          1.6,
          Paint()..color = const Color(0xFF35536B),
        );
      }
      canvas.drawArc(
        Rect.fromCenter(center: k.translate(0, 0), width: 8, height: 6),
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = const Color(0xFF35536B)
          ..strokeCap = StrokeCap.round,
      );
      final armY = wave ? -4.0 : 8.0;
      canvas.drawLine(
        k.translate(10, 8),
        k.translate(wave ? 20 : 18, armY),
        Paint()
          ..color = shirt
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        k.translate(-10, 8),
        k.translate(-18, 10),
        Paint()
          ..color = shirt
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );
    }

    kid(Offset(cx - 24, cy - 8), const Color(0xFF64B5F6), true);
    kid(Offset(cx + 18, cy - 6), const Color(0xFF81C784), false);
    // celebration ribbon/badge behind figures
    final ribbon = Path()
      ..moveTo(cx - 22, cy - 34)
      ..lineTo(cx + 22, cy - 34)
      ..lineTo(cx + 16, cy - 22)
      ..lineTo(cx - 16, cy - 22)
      ..close();
    canvas.drawPath(
      ribbon,
      Paint()..color = const Color(0xFFFFD54F).withValues(alpha: 0.95),
    );
    canvas.drawPath(
      ribbon,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFE0A800),
    );
    _star(
      canvas,
      Offset(cx, cy - 28),
      5.5,
      Colors.white.withValues(alpha: 0.9),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AdventureCelebrationPainter old) =>
      old.progress != progress;
}
