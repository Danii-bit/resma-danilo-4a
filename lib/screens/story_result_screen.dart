import 'package:flutter/material.dart';

import '../ui/design/q_tales_labels.dart';
import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';
import '../games/session_game.dart';
import '../services/sound_service.dart';
import '../state/learning_state.dart';
import '../ui/illustration_view.dart';
import '../ui/journey_ticket.dart';
import '../ui/storybook_page.dart';
import '../ui/reward_hero.dart';

/// The result screen: what was achieved, what was practised and what opens
/// next. The scoring numbers are exactly the ones the save recorded.
class StoryResultScreen extends StatefulWidget {
  final LearningState state;
  const StoryResultScreen({super.key, required this.state});

  @override
  State<StoryResultScreen> createState() => _StoryResultScreenState();
}

class _StoryResultScreenState extends State<StoryResultScreen> {
  @override
  void initState() {
    super.initState();
    // Celebrate once, when the result appears - never from build().
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      final summary =
          (args is Map ? args['summary'] : null) as Map<String, dynamic>?;
      if ((summary?['passed'] as bool?) == true) SoundService.celebrate();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final args = ModalRoute.of(context)?.settings.arguments;
    final storyId = (args is Map && args['story_id'] is int)
        ? args['story_id'] as int
        : 1;
    final summary =
        (args is Map ? args['summary'] : null) as Map<String, dynamic>?;
    final passed = (summary?['passed'] as bool?) ?? false;
    final score = ((summary?['score'] as num?)?.toDouble() ?? 0.0);
    final best =
        ((summary?['best'] as num?)?.toDouble() ?? state.bestScore(storyId));
    final correct = (summary?['correct'] as int?) ?? 0;
    final total = (summary?['total'] as int?) ?? 0;
    final unlockedNext = (summary?['unlocked_next'] as bool?) ?? false;
    final story = state.story(storyId);
    final results = (summary?['results'] as List?) ?? const [];
    final compact = _compact(context);

    return Scaffold(
      backgroundColor: QTalesColors.canvas,
      appBar: const StorybookAppBar(
        title: 'Result',
        overline: 'JOURNEY RESULT',
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: QTalesMetrics.maxContentWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              QTalesSpace.lg,
              QTalesSpace.md,
              QTalesSpace.lg,
              QTalesSpace.xxl,
            ),
            children: [
              JourneyTicket(
                current: 3,
                gameLabel: SessionGame.fullTitle(storyId),
              ),
              const SizedBox(height: QTalesSpace.sm),
              if (story != null) ...[
                _ResultHero(
                  environment: story.illustration.isEmpty
                      ? story.environment
                      : story.illustration,
                  title: story.title,
                  location: story.location,
                  height: compact ? 102 : 120,
                ),
                const SizedBox(height: QTalesSpace.sm),
              ],
              Center(
                child: SizedBox(
                  height: compact ? 126 : 152,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: RewardHero(
                      score: passed ? 1 : (total > 0 ? score : 0),
                      celebrate: passed,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                passed ? 'Story Complete!' : 'Keep Practicing',
                textAlign: TextAlign.center,
                style: QTalesType.headline.copyWith(
                  color: QTalesColors.inkStrong,
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  total <= 0
                      ? 'This result does not have scored answer data to show.'
                      : passed
                      ? 'Amazing work! You reached the goal for this story.'
                      : score >= 0.5
                      ? 'Great effort! You finished the challenge and can try again to improve.'
                      : 'You finished the challenge. Every try helps you learn — ready for another try?',
                  textAlign: TextAlign.center,
                  style: QTalesType.body.copyWith(color: QTalesColors.inkSoft),
                ),
              ),
              const SizedBox(height: QTalesSpace.md),
              StorybookCard(
                ornament: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (total > 0) ...[
                      _ResultRow(
                        label: 'This attempt',
                        value: '${(score * 100).round()}%',
                        detail:
                            '$correct correct • ${total - correct} incorrect • $total answered',
                        icon: Icons.assignment_turned_in_rounded,
                        foreground: QTalesColors.primary,
                        background: QTalesColors.primarySoft,
                      ),
                      _ResultRow(
                        label: 'Score',
                        value: '$correct / $total',
                        icon: Icons.stars_rounded,
                        foreground: QTalesColors.goldInk,
                        background: QTalesColors.goldSoft,
                      ),
                    ] else
                      _ResultRow(
                        label: 'This attempt',
                        value: 'No scored data',
                        detail:
                            'Answer counts were not available for this result.',
                        icon: Icons.info_outline_rounded,
                        foreground: QTalesColors.inkSoft,
                        background: QTalesColors.surfaceMuted,
                      ),
                    _ResultRow(
                      label: 'Best score',
                      value: '${(best * 100).round()}%',
                      icon: Icons.star_rounded,
                      foreground: QTalesColors.goldInk,
                      background: QTalesColors.goldSoft,
                    ),
                    _ResultRow(
                      label: 'Required to pass',
                      value: '${(state.requiredScore(storyId) * 100).round()}%',
                      icon: Icons.flag_rounded,
                      foreground: QTalesColors.primaryDeep,
                      background: QTalesColors.primarySoft,
                    ),
                    _ResultRow(
                      label: 'Team stars',
                      value: '${state.stars}',
                      icon: Icons.auto_awesome_rounded,
                      foreground: QTalesColors.goldInk,
                      background: QTalesColors.goldSoft,
                    ),
                    _ResultRow(
                      label: 'Team coins',
                      value: '${state.coins}',
                      icon: Icons.monetization_on_rounded,
                      foreground: QTalesColors.goldInk,
                      background: QTalesColors.goldSoft,
                    ),
                  ],
                ),
              ),
              if (unlockedNext) ...[
                const SizedBox(height: QTalesSpace.md),
                StorybookCard(
                  color: QTalesColors.successSoft,
                  borderColor: QTalesColors.success.withValues(alpha: 0.4),
                  ornament: false,
                  child: Row(
                    children: [
                      const StorybookIconTile(
                        icon: Icons.lock_open_rounded,
                        foreground: QTalesColors.success,
                        background: QTalesColors.surface,
                      ),
                      const SizedBox(width: QTalesSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Next location unlocked',
                              style: QTalesType.titleSmall.copyWith(
                                color: QTalesColors.inkStrong,
                              ),
                            ),
                            Text(
                              'Your pair can now read the next story.',
                              style: QTalesType.caption.copyWith(
                                color: QTalesColors.inkSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (!passed) ...[
                const SizedBox(height: QTalesSpace.md),
                StorybookCard(
                  color: QTalesColors.surfaceMuted,
                  borderColor: QTalesColors.gold,
                  ornament: false,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StorybookIconTile(
                        icon: Icons.lightbulb_rounded,
                        foreground: QTalesColors.goldInk,
                        background: QTalesColors.goldSoft,
                      ),
                      const SizedBox(width: QTalesSpace.md),
                      Expanded(
                        child: Text(
                          'Nothing is ever permanently blocked. Try the story again '
                          'whenever you like - only a better score changes the result.',
                          style: QTalesType.bodySmall.copyWith(
                            color: QTalesColors.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (results.isNotEmpty) ...[
                const SizedBox(height: QTalesSpace.md),
                const StorybookSectionHeader(title: 'Skills practised'),
                const SizedBox(height: QTalesSpace.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: results.map((e) {
                    final ok = e is Map && e['correct'] == true;
                    final key = e is Map ? '${e['skill'] ?? ''}' : '';
                    return StorybookPill(
                      label: QTalesLabels.skill(key),
                      icon: ok
                          ? Icons.check_circle_rounded
                          : Icons.refresh_rounded,
                      color: ok ? QTalesColors.success : QTalesColors.goldInk,
                      background: ok
                          ? QTalesColors.successSoft
                          : QTalesColors.goldSoft,
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: QTalesSpace.md),
              StorybookCard(
                ornament: false,
                onTap: () => Navigator.pushNamed(
                  context,
                  '/game',
                  arguments: {
                    'game_id': SessionGame.designatedGame(storyId),
                    'story_id': storyId,
                  },
                ),
                child: Row(
                  children: [
                    const StorybookIconTile(
                      icon: Icons.sports_esports_rounded,
                      foreground: QTalesColors.goldInk,
                      background: QTalesColors.goldSoft,
                      size: 44,
                    ),
                    const SizedBox(width: QTalesSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Adventure game: ${SessionGame.fullTitle(storyId)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: QTalesType.titleSmall.copyWith(
                              color: QTalesColors.inkStrong,
                            ),
                          ),
                          Text(
                            'Practice only - games never decide the story result',
                            style: QTalesType.caption.copyWith(
                              color: QTalesColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: QTalesSpace.sm),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: QTalesColors.inkMuted,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: QTalesSpace.md),
              FilledButton.icon(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/stories',
                  (_) => false,
                ),
                icon: const Icon(Icons.map_rounded, size: 20),
                label: const Text('Back to the Map'),
              ),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/progress'),
                  child: const Text('View Progress'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _compact(BuildContext context) {
    final media = MediaQuery.of(context);
    return media.size.width < 380 || media.textScaler.scale(1) > 1.15;
  }
}

/// The framed diorama that sets the scene for the result.
class _ResultHero extends StatelessWidget {
  final String environment;
  final String title;
  final String location;
  final double height;

  const _ResultHero({
    required this.environment,
    required this.title,
    required this.location,
    required this.height,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: QTalesColors.surface,
      borderRadius: BorderRadius.circular(QTalesRadius.xl + 2),
      border: Border.all(
        color: QTalesColors.border,
        width: QTalesMetrics.borderWidth,
      ),
      boxShadow: QTalesShadow.raised,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(QTalesRadius.xl),
      child: Stack(
        children: [
          EnvironmentIllustration(
            environment: environment,
            height: height,
            radius: 0,
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.38, 1],
                  colors: [
                    QTalesColors.primaryInk.withValues(alpha: 0.22),
                    Colors.transparent,
                    QTalesColors.primaryInk.withValues(alpha: 0.88),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: QTalesSpace.md,
            top: QTalesSpace.md,
            child: StorybookPill(
              label: 'RESULT',
              icon: Icons.emoji_events_rounded,
              color: QTalesColors.primaryDeep,
              background: QTalesColors.surface,
            ),
          ),
          Positioned(
            left: QTalesSpace.md,
            right: QTalesSpace.md,
            bottom: QTalesSpace.md,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: QTalesType.headline.copyWith(
                    color: QTalesColors.inkOnDark,
                    fontSize: 25,
                    height: 1.12,
                    shadows: const [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 8,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
                if (location.isNotEmpty) ...[
                  const SizedBox(height: QTalesSpace.xs),
                  Row(
                    children: [
                      const Icon(
                        Icons.place_rounded,
                        size: 15,
                        color: QTalesColors.goldSoft,
                      ),
                      const SizedBox(width: QTalesSpace.xs),
                      Expanded(
                        child: Text(
                          location,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: QTalesType.caption.copyWith(
                            color: QTalesColors.inkOnDark,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// One row in the score summary: icon tile, label and value.
class _ResultRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color foreground;
  final Color background;
  final String? detail;

  const _ResultRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.foreground,
    required this.background,
    this.detail,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label, $value${detail == null ? '' : ', $detail'}',
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: QTalesSpace.xs + 2),
      child: Row(
        children: [
          StorybookIconTile(
            icon: icon,
            foreground: foreground,
            background: background,
            size: 38,
          ),
          const SizedBox(width: QTalesSpace.md),
          Expanded(
            child: Text(
              label,
              style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkSoft),
            ),
          ),
          Flexible(
            fit: FlexFit.loose,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: QTalesType.titleSmall.copyWith(
                    color: QTalesColors.inkStrong,
                  ),
                ),
                if (detail != null)
                  Text(
                    detail!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
  );
}
