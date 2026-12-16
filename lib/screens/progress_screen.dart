import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';
import '../models/app_models.dart';
import '../state/learning_state.dart';
import '../state/skill_analytics.dart';
import '../ui/hub_nav.dart';
import '../ui/illustration_view.dart';
import '../ui/storybook_page.dart';

/// One learner, in detail - and the pair beside them.
///
/// The team keeps a shared save, so this screen deliberately shows a single
/// child at a time - the same separation the reading pair depends on. Every
/// number comes straight from that learner's own record: nothing is
/// estimated, and a skill with no answers shows "Not enough attempts yet"
/// rather than a zero.
class ProgressScreen extends StatefulWidget {
  final LearningState state;
  const ProgressScreen({super.key, required this.state});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  /// false = this learner, true = the pair.
  bool _showPair = false;

  LearningState get state => widget.state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => _build(context),
  );

  String get _selectedId {
    final sid = state.activeStudentId;
    if (sid.isNotEmpty && state.student(sid) != null) return sid;
    if (state.students.isNotEmpty) return state.students.first.id;
    return '';
  }

  Widget _build(BuildContext context) {
    final sid = _selectedId;
    if (sid.isEmpty) {
      return StorybookPageScaffold(
        title: 'Progress',
        overline: 'HOW I AM DOING',
        bottomNavigationBar: const HubNav(selected: -1),
        child: StorybookEmptyState(
          icon: Icons.insights_rounded,
          title: 'No learner yet',
          message: state.playMode == PlayMode.individual
              ? 'Set up a reader first, then the progress dashboard fills up.'
              : 'Set up a pair first, then the progress dashboard fills up.',
        ),
      );
    }

    final learner = state.student(sid);
    final analytics = state.learnerAnalytics(sid);
    final name = learner?.name ?? 'Reader';
    final showPair = _showPair && state.playMode == PlayMode.partner;

    return StorybookPageScaffold(
      title: 'Progress',
      overline: 'HOW I AM DOING',
      bottomNavigationBar: const HubNav(selected: -1),
      child: ListView(
        padding: const EdgeInsets.all(QTalesSpace.md),
        children: [
          _whoCard(context, sid, name),
          const SizedBox(height: QTalesSpace.md),
          _viewSwitch(context),
          const SizedBox(height: QTalesSpace.md),
          if (showPair)
            ..._pairView(context)
          else ...[
            _summaryCard(context, sid, analytics),
            const SizedBox(height: QTalesSpace.lg),
            _recommendationCard(context, analytics),
            const SizedBox(height: QTalesSpace.lg),
            _skillSection(context, analytics),
            const SizedBox(height: QTalesSpace.lg),
            const StorybookSectionHeader(title: 'Stories'),
            const SizedBox(height: QTalesSpace.md),
            StorybookCard(
              padding: const EdgeInsets.symmetric(
                horizontal: QTalesSpace.md,
                vertical: QTalesSpace.xs,
              ),
              child: Column(children: _storyTiles(sid)),
            ),
          ],
          const SizedBox(height: QTalesSpace.lg),
          Text(
            showPair
                ? 'The pair shares its story progress, rewards and unlocks.'
                : state.playMode == PlayMode.individual
                ? 'This dashboard shows this reader\'s own work.'
                : 'This dashboard shows one learner only. The pair\'s shared progress is on the other tab.',
            textAlign: TextAlign.center,
            style: QTalesType.caption.copyWith(color: QTalesColors.inkMuted),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- header

  Widget _whoCard(BuildContext context, String sid, String name) {
    return StorybookCard(
      color: QTalesColors.cream,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Showing',
                      style: QTalesType.caption.copyWith(
                        color: QTalesColors.inkMuted,
                        letterSpacing: 0.6,
                      ),
                    ),
                    Text(
                      name,
                      style: QTalesType.headline.copyWith(
                        fontSize: 23,
                        color: QTalesColors.inkStrong,
                      ),
                    ),
                    Text(
                      'Only this learner\'s answers are counted below.',
                      style: QTalesType.caption.copyWith(
                        color: QTalesColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.person_pin_circle_rounded,
                size: 40,
                color: QTalesColors.primary,
              ),
            ],
          ),
          if (state.visibleStudents.length > 1) ...[
            const SizedBox(height: QTalesSpace.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: state.visibleStudents
                  .map(
                    (s) => ChoiceChip(
                      label: Text(s.name),
                      selected: s.id == sid,
                      onSelected: (_) => state.setActiveStudent(s.id),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _viewSwitch(BuildContext context) {
    // Individual Mode has no pair to compare, so the switch would only offer
    // an empty second view.
    if (state.playMode == PlayMode.individual) {
      return const SizedBox.shrink();
    }

    Widget tab(String label, IconData icon, bool selected, VoidCallback onTap) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(QTalesRadius.md),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: selected ? QTalesColors.sunnySoft : Colors.white,
              borderRadius: BorderRadius.circular(QTalesRadius.md),
              border: Border.all(
                color: selected
                    ? const Color(0xFFEBCB74)
                    : QTalesColors.warmBorder,
                width: 1.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected
                      ? QTalesColors.sunnyInk
                      : QTalesColors.inkSoft,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: QTalesType.label.copyWith(
                      color: selected
                          ? QTalesColors.sunnyInk
                          : QTalesColors.inkStrong,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        tab(
          'This learner',
          Icons.person_rounded,
          !_showPair,
          () => setState(() => _showPair = false),
        ),
        const SizedBox(width: QTalesSpace.sm),
        tab(
          'The pair',
          Icons.groups_rounded,
          _showPair,
          () => setState(() => _showPair = true),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- summary

  Widget _summaryCard(
    BuildContext context,
    String sid,
    LearnerAnalytics analytics,
  ) {
    final summary = state.studentSummary(sid);
    return StorybookCard(
      child: Column(
        children: [
          _row(
            'Stories attempted',
            '${summary['attempted']}',
            icon: Icons.menu_book_rounded,
          ),
          _row(
            'Stories completed',
            '${summary['completed']}',
            icon: Icons.task_alt_rounded,
            accent: QTalesColors.success,
          ),
          _row(
            'Questions answered',
            '${analytics.totalQuestions}',
            icon: Icons.help_outline_rounded,
          ),
          _row(
            'Correct answers',
            '${analytics.totalCorrect}',
            icon: Icons.check_circle_outline_rounded,
            accent: QTalesColors.success,
          ),
          _row(
            'Accuracy',
            _percent(analytics.overallAccuracy),
            icon: Icons.track_changes_rounded,
            accent: QTalesColors.goldInk,
          ),
          _row(
            'Words opened',
            '${analytics.wordsOpened}',
            icon: Icons.auto_stories_rounded,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------- recommendations

  Widget _recommendationCard(BuildContext context, LearnerAnalytics analytics) {
    final recs = analytics.recommendations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StorybookSectionHeader(
          title: 'What to practise next',
          subtitle: 'Based on this learner\'s own answers.',
        ),
        const SizedBox(height: QTalesSpace.md),
        if (recs.isEmpty)
          StorybookCard(
            color: QTalesColors.successSoft,
            child: Row(
              children: [
                const Icon(
                  Icons.celebration_rounded,
                  color: QTalesColors.greenInk,
                ),
                const SizedBox(width: QTalesSpace.md),
                Expanded(
                  child: Text(
                    analytics.hasEvidence
                        ? 'Every skill practised so far is above 80%. Keep going!'
                        : 'Not enough attempts yet. Read a story and answer its activities to see suggestions here.',
                    style: QTalesType.body.copyWith(
                      color: QTalesColors.greenInk,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          for (final rec in recs)
            Padding(
              padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
              child: _RecommendationTile(
                recommendation: rec,
                onTap: () => _openPractice(rec.storyId),
              ),
            ),
      ],
    );
  }

  void _openPractice(int storyId) {
    final story = state.story(storyId);
    if (story == null || !story.contentReady) return;
    Navigator.pushNamed(context, '/reader', arguments: {'story_id': storyId});
  }

  // ---------------------------------------------------------------- skills

  Widget _skillSection(BuildContext context, LearnerAnalytics analytics) {
    if (analytics.skills.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StorybookSectionHeader(title: 'Skills'),
          const SizedBox(height: QTalesSpace.md),
          const StorybookCard(
            child: Text(
              'No practice recorded yet. Read a story and answer its activities together.',
              style: QTalesType.bodySmall,
            ),
          ),
        ],
      );
    }

    // Group the skills by their learning area.
    final byCategory = <String, List<SkillStat>>{};
    for (final s in analytics.skills) {
      byCategory.putIfAbsent(s.definition.category, () => []).add(s);
    }

    final widgets = <Widget>[];
    for (final entry in byCategory.entries) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
          child: Text(
            entry.key,
            style: QTalesType.label.copyWith(
              color: QTalesColors.primaryDeep,
              letterSpacing: 0.7,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
      for (final stat in entry.value) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
            child: _SkillCard(stat: stat),
          ),
        );
      }
      widgets.add(const SizedBox(height: QTalesSpace.sm));
    }
    widgets.removeLast();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StorybookSectionHeader(
          title: 'Skills',
          subtitle:
              'Accuracy is correct answers divided by questions actually '
              'answered. Unattempted questions are not counted.',
        ),
        const SizedBox(height: QTalesSpace.md),
        ...widgets,
      ],
    );
  }

  // ------------------------------------------------------------------ pair

  List<Widget> _pairView(BuildContext context) {
    final team = state.storyState(1);
    return [
      StorybookCard(
        child: Column(
          children: [
            _row(
              'Stories completed together',
              '${state.completedCount()}',
              icon: Icons.task_alt_rounded,
              accent: QTalesColors.success,
            ),
            _row(
              'Stories unlocked',
              '${state.unlockedStory}',
              icon: Icons.lock_open_rounded,
            ),
            _row(
              'Stars earned',
              '${state.stars}',
              icon: Icons.star_rounded,
              accent: QTalesColors.goldInk,
            ),
            _row(
              'Coins earned',
              '${state.coins}',
              icon: Icons.monetization_on_rounded,
              accent: QTalesColors.goldInk,
            ),
            _row(
              'Badges',
              '${state.badges.length}',
              icon: Icons.military_tech_rounded,
            ),
          ],
        ),
      ),
      const SizedBox(height: QTalesSpace.xl),
      const StorybookSectionHeader(
        title: 'Each learner',
        subtitle: 'The pair shares its rewards, but the work stays separate.',
      ),
      const SizedBox(height: QTalesSpace.md),
      for (final s in state.visibleStudents)
        Padding(
          padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
          child: _LearnerComparison(
            name: s.name,
            summary: state.studentSummary(s.id),
            accuracy: state.learnerAnalytics(s.id).overallAccuracy,
            isActive: s.id == _selectedId,
            onTap: () => state.setActiveStudent(s.id),
          ),
        ),
      if (team == 'locked')
        const Padding(
          padding: EdgeInsets.only(top: QTalesSpace.md),
          child: Text(
            'The first story is still locked for the pair.',
            style: QTalesType.caption,
          ),
        ),
    ];
  }

  // ------------------------------------------------------------- story tiles

  List<Widget> _storyTiles(String sid) {
    final prog = state.studentProgress[sid] ?? const <String, dynamic>{};
    final stories =
        (prog['stories'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final tiles = <Widget>[];
    final ordered = List<StoryData>.from(state.stories)
      ..sort((a, b) => a.id.compareTo(b.id));
    for (var i = 0; i < ordered.length; i++) {
      final s = ordered[i];
      final st = stories['${s.id}'] as Map?;
      final attempts = (st?['attempts'] as num?)?.toInt() ?? 0;
      final best = (st?['best'] as num?)?.toDouble() ?? 0.0;
      final completed = st?['completed'] == true;
      final bestText = attempts == 0
          ? (s.contentReady ? 'Not attempted yet' : 'Coming soon')
          : 'Best ${(best * 100).round()}% - '
                '${attempts == 1 ? '1 attempt' : '$attempts attempts'}';
      tiles.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: QTalesSpace.sm),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(QTalesRadius.sm),
                child: SizedBox(
                  width: 38,
                  height: 38,
                  child: ColorFiltered(
                    colorFilter: completed
                        ? const ColorFilter.mode(
                            Colors.white,
                            BlendMode.modulate,
                          )
                        : const ColorFilter.mode(
                            QTalesColors.locked,
                            BlendMode.saturation,
                          ),
                    child: EnvironmentIllustration(
                      environment: s.illustration.isEmpty
                          ? s.environment
                          : s.illustration,
                      height: 38,
                      radius: 0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: QTalesSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: QTalesType.titleSmall.copyWith(
                        color: QTalesColors.inkStrong,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      bestText,
                      style: QTalesType.caption.copyWith(
                        color: QTalesColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (completed)
                const Icon(Icons.verified_rounded, color: QTalesColors.success)
              else if (attempts > 0)
                StorybookStars(
                  filled: (best * 5).round().clamp(0, 5),
                  size: 15,
                ),
            ],
          ),
        ),
      );
      if (i != ordered.length - 1) {
        tiles.add(const Divider(height: 1, indent: 50, endIndent: 12));
      }
    }
    return tiles;
  }

  Widget _row(String label, String value, {IconData? icon, Color? accent}) {
    final style = QTalesType.label.copyWith(
      color: accent ?? QTalesColors.inkStrong,
    );
    // A placeholder such as "Not enough attempts yet" is longer than any
    // number. On a phone it drops to its own right-aligned line instead of
    // squeezing the label into two lines or being cut into an ellipsis.
    final long = value.length > 16;
    final labelRow = Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 17, color: accent ?? QTalesColors.inkMuted),
          const SizedBox(width: QTalesSpace.sm),
        ],
        Expanded(
          child: Text(
            label,
            style: QTalesType.bodySmall.copyWith(
              color: QTalesColors.inkSoft,
            ),
          ),
        ),
        if (!long) ...[
          const SizedBox(width: QTalesSpace.sm),
          Flexible(
            child: Text(value, textAlign: TextAlign.right, style: style),
          ),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: long
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                labelRow,
                Padding(
                  padding: const EdgeInsets.only(top: 2, left: 25),
                  child: Text(value, textAlign: TextAlign.right, style: style),
                ),
              ],
            )
          : labelRow,
    );
  }

  static String _percent(Object? value) {
    if (value == null) return 'Not enough attempts yet';
    final v = (value as num).toDouble();
    return '${(v * 100).round()}%';
  }
}

/// One skill, with the evidence behind it.
class _SkillCard extends StatelessWidget {
  final SkillStat stat;
  const _SkillCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    final d = stat.definition;
    final hasEvidence = stat.hasEvidence;
    final accuracy = stat.accuracy ?? 0.0;

    return StorybookCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.label,
                      style: QTalesType.titleSmall.copyWith(
                        color: QTalesColors.inkStrong,
                      ),
                    ),
                    Text(
                      d.blurb,
                      style: QTalesType.caption.copyWith(
                        color: QTalesColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: QTalesSpace.sm),
              Text(
                hasEvidence
                    ? '${(accuracy * 100).round()}%'
                    : 'Not enough attempts yet',
                style: QTalesType.label.copyWith(
                  color: hasEvidence
                      ? QTalesColors.inkStrong
                      : QTalesColors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: QTalesSpace.sm),
          StorybookProgressRail(
            value: accuracy,
            height: 9,
            color: hasEvidence && accuracy >= 0.8
                ? QTalesColors.success
                : QTalesColors.primary,
          ),
          const SizedBox(height: QTalesSpace.sm),
          // Three separate pieces of evidence do not always fit on one 360 px
          // line, so they wrap instead of pushing the row past its edge.
          Wrap(
            spacing: QTalesSpace.md,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.quiz_outlined,
                    size: 15,
                    color: QTalesColors.inkMuted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    hasEvidence
                        ? '${stat.correct} of ${stat.questions} correct'
                        : 'No questions answered yet',
                    style: QTalesType.caption.copyWith(
                      color: QTalesColors.inkSoft,
                    ),
                  ),
                ],
              ),
              if (stat.recentAccuracy != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 15,
                      color: QTalesColors.inkMuted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Last answers ${(stat.recentAccuracy! * 100).round()}%',
                      style: QTalesType.caption.copyWith(
                        color: QTalesColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              if (stat.trend != null) _TrendBadge(trend: stat.trend!),
            ],
          ),
          if (stat.weakItems.isNotEmpty) ...[
            const SizedBox(height: QTalesSpace.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final item in stat.weakItems)
                  StorybookPill(
                    label:
                        '${_pretty(item.id)} - ${item.correct} of ${item.attempts}',
                    icon: Icons.replay_rounded,
                    color: QTalesColors.goldInk,
                    background: QTalesColors.goldSoft,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _pretty(String id) {
    if (id.isEmpty) return 'practice';
    return id.replaceAll('_', ' ');
  }
}

/// A small arrow showing whether the learner is improving.
class _TrendBadge extends StatelessWidget {
  final double trend;
  const _TrendBadge({required this.trend});

  @override
  Widget build(BuildContext context) {
    final up = trend > 0.02;
    final down = trend < -0.02;
    final label = up
        ? 'improving'
        : down
        ? 'needs a revisit'
        : 'steady';
    final color = up
        ? QTalesColors.greenInk
        : down
        ? QTalesColors.goldInk
        : QTalesColors.inkMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          up
              ? Icons.trending_up_rounded
              : down
              ? Icons.trending_down_rounded
              : Icons.trending_flat_rounded,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(label, style: QTalesType.caption.copyWith(color: color)),
      ],
    );
  }
}

/// A tap-able next step.
class _RecommendationTile extends StatelessWidget {
  final Recommendation recommendation;
  final VoidCallback onTap;
  const _RecommendationTile({
    required this.recommendation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(QTalesRadius.md),
      child: StorybookCard(
        color: QTalesColors.successSoft,
        child: Row(
          children: [
            const Icon(
              Icons.explore_rounded,
              color: QTalesColors.greenInk,
              size: 26,
            ),
            const SizedBox(width: QTalesSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recommendation.title,
                    style: QTalesType.titleSmall.copyWith(
                      color: QTalesColors.greenInk,
                    ),
                  ),
                  Text(
                    recommendation.detail,
                    style: QTalesType.caption.copyWith(
                      color: QTalesColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              color: QTalesColors.greenInk,
            ),
          ],
        ),
      ),
    );
  }
}

/// One learner inside the pair view.
class _LearnerComparison extends StatelessWidget {
  final String name;
  final Map<String, dynamic> summary;
  final double? accuracy;
  final bool isActive;
  final VoidCallback onTap;

  const _LearnerComparison({
    required this.name,
    required this.summary,
    required this.accuracy,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final questions = (summary['questions'] as int?) ?? 0;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(QTalesRadius.md),
      child: StorybookCard(
        color: isActive ? QTalesColors.cream : QTalesColors.card,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          overflow: TextOverflow.ellipsis,
                          style: QTalesType.titleSmall.copyWith(
                            color: QTalesColors.inkStrong,
                          ),
                        ),
                      ),
                      if (isActive) ...[
                        const SizedBox(width: 6),
                        const StorybookPill(
                          label: 'showing',
                          color: QTalesColors.primaryDeep,
                          background: QTalesColors.primarySoft,
                        ),
                      ],
                    ],
                  ),
                  Text(
                    questions == 0
                        ? 'Not enough attempts yet'
                        : '$questions questions answered',
                    style: QTalesType.caption.copyWith(
                      color: QTalesColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: QTalesSpace.md),
            Text(
              accuracy == null ? '-' : '${(accuracy! * 100).round()}%',
              style: QTalesType.title.copyWith(
                color: accuracy == null
                    ? QTalesColors.inkMuted
                    : QTalesColors.inkStrong,
                fontSize: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
