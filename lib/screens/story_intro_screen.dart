import 'package:flutter/material.dart';

import '../ui/art/story_art.dart';
import '../ui/design/q_tales_tokens.dart';
import '../ui/design/reference_widgets.dart';
import '../ui/design/storybook_widgets.dart';
import '../games/session_game.dart';
import '../models/app_models.dart';
import '../state/learning_state.dart';

/// The entry screen for one session.
///
/// The composition follows the reference's category screen: the story's own
/// artwork at the top, then three big illustrated choices (read, words, game),
/// then the lesson itself, the target vocabulary and the reward game.
///
/// When the session's own source material has not arrived yet, the screen says
/// so plainly and names what is missing instead of showing a story that was
/// never written.
class StoryIntroScreen extends StatefulWidget {
  final LearningState state;
  const StoryIntroScreen({super.key, required this.state});

  @override
  State<StoryIntroScreen> createState() => _StoryIntroScreenState();
}

class _StoryIntroScreenState extends State<StoryIntroScreen> {
  late int storyId;
  final _wordsKey = GlobalKey();
  final _rewardKey = GlobalKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    storyId = (args is Map && args['story_id'] is int)
        ? args['story_id'] as int
        : 1;
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      alignment: 0.05,
    );
  }

  void _openWord(VocabularyItem item) {
    widget.state.noteVocabulary(item.word);
    showStorybookDialog<void>(
      context: context,
      icon: Icons.auto_stories_rounded,
      accent: QTalesColors.primary,
      title: item.word,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.meaning,
            style: QTalesType.body.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.md),
          if (item.filipino.isNotEmpty) ...[
            Text(
              'Filipino',
              style: QTalesType.caption.copyWith(
                color: QTalesColors.primaryDeep,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              item.filipino,
              style: QTalesType.title.copyWith(
                color: QTalesColors.inkStrong,
                fontSize: 19,
              ),
            ),
            const SizedBox(height: QTalesSpace.md),
          ],
          if (item.cebuano.isNotEmpty) ...[
            Text(
              'Cebuano',
              style: QTalesType.caption.copyWith(
                color: QTalesColors.primaryDeep,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              item.cebuano,
              style: QTalesType.title.copyWith(
                color: QTalesColors.inkStrong,
                fontSize: 19,
              ),
            ),
            const SizedBox(height: QTalesSpace.md),
          ],
          if (item.example.isNotEmpty) ...[
            Text(
              'Example',
              style: QTalesType.caption.copyWith(
                color: QTalesColors.inkMuted,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.example,
              style: QTalesType.body.copyWith(
                fontStyle: FontStyle.italic,
                color: QTalesColors.inkSoft,
              ),
            ),
          ],
        ],
      ),
      actions: [
        Builder(
          builder: (ctx) => FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.state.story(storyId);
    if (story == null) {
      return const Scaffold(body: Center(child: Text('Session not found')));
    }
    final best = widget.state.bestScore(storyId);
    final gameLabel = SessionGame.fullTitle(storyId);
    final isSession = story.isSession;

    return Scaffold(
      backgroundColor: QTalesColors.paper,
      bottomNavigationBar: _StartReadingBar(story: story),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            QTalesHeader(
              title: story.title,
              subtitle: isSession
                  ? 'Session ${story.session} of 8 • ${story.location}'
                  : 'Practice story • ${story.location}',
              art: 'books',
              tint: const Color(0xFFE8F8EC),
            ),
            Expanded(
              child: ColoredBox(
                color: QTalesColors.paper,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  children: [
                    const _StepStrip(),
                    const SizedBox(height: 10),
                    _IntroHero(
                      story: story,
                      isSession: isSession,
                      height: story.isAwaitingSource ? 140 : 164,
                    ),
                    const SizedBox(height: 10),
                    CategoryCard(
                      title: 'Read the Story',
                      art: 'books',
                      height: 66,
                      background: const Color(0xFFE8F8EC),
                      border: const Color(0xFFB8E3C2),
                      titleColor: const Color(0xFF1F6B38),
                      onTap: story.contentReady
                          ? () => Navigator.pushReplacementNamed(
                              context,
                              '/reader',
                              arguments: {'story_id': story.id},
                            )
                          : null,
                    ),
                    const SizedBox(height: 7),
                    CategoryCard(
                      title: story.vocabulary.isEmpty
                          ? 'Target Words'
                          : 'Target Words (${story.vocabulary.length})',
                      art: 'pencil',
                      height: 66,
                      background: const Color(0xFFE8F2FC),
                      border: const Color(0xFFBBD6EE),
                      titleColor: const Color(0xFF1D4F7A),
                      trailing: const Icon(
                        Icons.south_rounded,
                        size: 20,
                        color: Color(0xFF1D4F7A),
                      ),
                      onTap: () => _scrollTo(_wordsKey),
                    ),
                    const SizedBox(height: 7),
                    CategoryCard(
                      title: 'Your Reward Game',
                      art: 'controller',
                      height: 66,
                      background: const Color(0xFFF3ECFB),
                      border: const Color(0xFFD9C9EE),
                      titleColor: const Color(0xFF4B3575),
                      trailing: const Icon(
                        Icons.south_rounded,
                        size: 20,
                        color: Color(0xFF4B3575),
                      ),
                      onTap: () => _scrollTo(_rewardKey),
                    ),
                    const SizedBox(height: 12),
                    if (story.isAwaitingSource) ...[
                      _PendingCard(story: story),
                      const SizedBox(height: 10),
                    ],
                    if (isSession && story.competency.isNotEmpty) ...[
                      _CompetencyCard(competency: story.competency),
                      const SizedBox(height: 10),
                    ],
                    if (isSession)
                      _LearnCard(story: story)
                    else
                      _PracticeCard(story: story),
                    if (story.vocabulary.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      KeyedSubtree(
                        key: _wordsKey,
                        child: _VocabularyCard(
                          items: story.vocabulary,
                          onOpen: _openWord,
                        ),
                      ),
                    ],
                    if (gameLabel.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      KeyedSubtree(
                        key: _rewardKey,
                        child: _RewardCard(gameLabel: gameLabel, best: best),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// READ → TASKS → GAME → RESULT, drawn as a little trail of beads.
class _StepStrip extends StatelessWidget {
  const _StepStrip();

  @override
  Widget build(BuildContext context) {
    const steps = ['READ', 'TASKS', 'GAME', 'RESULT'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: QTalesColors.warmBorder, width: 1.2),
      ),
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Container(
                    height: 2,
                    color: const Color(0xFFE9D9A8),
                  ),
                ),
              ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == 0
                        ? const Color(0xFF2F8F4E)
                        : const Color(0xFFF4F1E8),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: i == 0
                          ? const Color(0xFF2F8F4E)
                          : const Color(0xFFDDD3BC),
                      width: 1.4,
                    ),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: QTalesType.label.copyWith(
                      fontSize: 10,
                      color: i == 0 ? Colors.white : QTalesColors.inkMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  steps[i],
                  style: QTalesType.caption.copyWith(
                    fontSize: 8.5,
                    letterSpacing: 0.4,
                    fontWeight: FontWeight.w800,
                    color: i == 0
                        ? const Color(0xFF2F8F4E)
                        : QTalesColors.inkMuted,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The illustrated hero: a framed diorama with the session and its title.
class _IntroHero extends StatelessWidget {
  final StoryData story;
  final bool isSession;
  final double height;

  const _IntroHero({
    required this.story,
    required this.isSession,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final environment = story.illustration.isEmpty
        ? story.environment
        : story.illustration;
    final label = isSession ? 'STORY ${story.session} OF 8' : 'PRACTICE STORY';

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(QTalesRadius.lg),
        border: Border.all(
          color: QTalesColors.warmBorder,
          width: QTalesMetrics.borderWidth,
        ),
        boxShadow: QTalesShadow.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(QTalesRadius.md + 1),
        child: Stack(
          children: [
            StoryArtView(environment: environment, height: height, radius: 0),
            Positioned(
              left: 10,
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
                  style: QTalesType.caption.copyWith(
                    fontSize: 10,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w800,
                    color: QTalesColors.inkStrong,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 8,
              child: Row(
                children: [
                  const Icon(
                    Icons.place_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      story.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: QTalesType.caption.copyWith(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        shadows: const [
                          Shadow(color: Color(0x99000000), blurRadius: 4),
                        ],
                      ),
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

/// What the session is teaching, in the child's own words.
class _CompetencyCard extends StatelessWidget {
  final String competency;

  const _CompetencyCard({required this.competency});

  @override
  Widget build(BuildContext context) => StorybookCard(
    color: const Color(0xFFFFFBF0),
    borderColor: QTalesColors.warmBorder,
    ornament: false,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StorybookIconTile(
          icon: Icons.flag_rounded,
          foreground: QTalesColors.primary,
          background: QTalesColors.primarySoft,
        ),
        const SizedBox(width: QTalesSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What you will learn',
                style: QTalesType.overline.copyWith(
                  color: QTalesColors.primary,
                  letterSpacing: 0.9,
                ),
              ),
              const SizedBox(height: QTalesSpace.xs + 1),
              Text(
                competency,
                style: QTalesType.body.copyWith(color: QTalesColors.inkStrong),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// The lesson itself: the title, the short introduction and the body lines.
class _LearnCard extends StatelessWidget {
  final StoryData story;

  const _LearnCard({required this.story});

  @override
  Widget build(BuildContext context) => StorybookCard(
    ornament: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StorybookIconTile(
              icon: Icons.school_rounded,
              foreground: QTalesColors.secondaryDeep,
              background: QTalesColors.secondarySoft,
            ),
            const SizedBox(width: QTalesSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LEARN',
                    style: QTalesType.overline.copyWith(
                      color: QTalesColors.primary,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: QTalesSpace.xxs),
                  Text(
                    story.learnTitle.isEmpty
                        ? 'What you will learn'
                        : story.learnTitle,
                    style: QTalesType.title.copyWith(
                      color: QTalesColors.inkStrong,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (story.learnIntro.isNotEmpty) ... [
          const SizedBox(height: QTalesSpace.md),
          Text(
            story.learnIntro,
            style: QTalesType.body.copyWith(color: QTalesColors.inkSoft),
          ),
        ],
        for (final line in story.learnBody) ...[
          const SizedBox(height: QTalesSpace.sm),
          Text(
            line,
            style: QTalesType.body.copyWith(color: QTalesColors.inkSoft),
          ),
        ],
      ],
    ),
  );
}

/// The practice story keeps its simple place-and-description card.
class _PracticeCard extends StatelessWidget {
  final StoryData story;

  const _PracticeCard({required this.story});

  @override
  Widget build(BuildContext context) => StorybookCard(
    color: const Color(0xFFFFFBF0),
    ornament: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StorybookIconTile(
              icon: Icons.menu_book_rounded,
              foreground: QTalesColors.primary,
              background: QTalesColors.primarySoft,
            ),
            const SizedBox(width: QTalesSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EXTRA READING',
                    style: QTalesType.overline.copyWith(
                      color: QTalesColors.primary,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: QTalesSpace.xxs),
                  Text(
                    'About this story',
                    style: QTalesType.titleSmall.copyWith(
                      color: QTalesColors.inkStrong,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: QTalesSpace.md),
        Text(
          story.description.isEmpty
              ? 'An extra story for more reading practice.'
              : story.description,
          style: QTalesType.body.copyWith(color: QTalesColors.inkSoft),
        ),
      ],
    ),
  );
}

/// The target words, laid out as tiles that open the full word panel.
class _VocabularyCard extends StatelessWidget {
  final List<VocabularyItem> items;
  final ValueChanged<VocabularyItem> onOpen;

  const _VocabularyCard({required this.items, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return StorybookCard(
      ornament: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const StorybookIconTile(
                icon: Icons.auto_stories_rounded,
                foreground: QTalesColors.primary,
                background: QTalesColors.primarySoft,
                size: 38,
              ),
              const SizedBox(width: QTalesSpace.md),
              Expanded(
                child: Text(
                  'Target words',
                  style: QTalesType.title.copyWith(
                    color: QTalesColors.inkStrong,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: QTalesSpace.md),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = QTalesSpace.sm;
              final columns = constraints.maxWidth >= 520 && scale <= 1.15
                  ? 3
                  : (constraints.maxWidth >= 300 && scale <= 1.15 ? 2 : 1);
              final tileWidth =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final item in items)
                    SizedBox(
                      width: tileWidth,
                      child: _WordTile(item: item, onTap: () => onOpen(item)),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// One target word. The Cebuano hint stays visible; the panel has the rest.
class _WordTile extends StatelessWidget {
  final VocabularyItem item;
  final VoidCallback onTap;

  const _WordTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: StorybookCard(
      onTap: onTap,
      color: const Color(0xFFFFFBF0),
      radius: QTalesRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: QTalesSpace.sm + 2,
        vertical: 9,
      ),
      ornament: false,
      shadows: const [],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 30),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.word,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: QTalesType.titleSmall.copyWith(
                      color: QTalesColors.inkStrong,
                      fontSize: 15,
                      height: 1.15,
                    ),
                  ),
                  if (item.cebuano.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.cebuano,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: QTalesType.caption.copyWith(
                        color: QTalesColors.inkMuted,
                        height: 1.25,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: QTalesSpace.xs),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: QTalesColors.inkMuted,
            ),
          ],
        ),
      ),
    ),
  );
}

/// The reward game that follows the reading and the challenges.
class _RewardCard extends StatelessWidget {
  final String gameLabel;
  final double best;

  const _RewardCard({required this.gameLabel, required this.best});

  @override
  Widget build(BuildContext context) => StorybookCard(
    ornament: false,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StorybookIconTile(
          icon: Icons.sports_esports_rounded,
          foreground: QTalesColors.goldInk,
          background: QTalesColors.goldSoft,
          size: 46,
        ),
        const SizedBox(width: QTalesSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your reward game',
                style: QTalesType.caption.copyWith(
                  color: QTalesColors.inkMuted,
                ),
              ),
              const SizedBox(height: QTalesSpace.xxs),
              Text(
                gameLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: QTalesType.titleSmall.copyWith(
                  color: QTalesColors.inkStrong,
                ),
              ),
              if (best > 0) ...[
                const SizedBox(height: QTalesSpace.sm),
                StorybookPill(
                  label: 'Best ${(best * 100).round()}%',
                  color: QTalesColors.goldInk,
                  background: QTalesColors.goldSoft,
                  icon: Icons.star_rounded,
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

/// The honest notice for a session whose own source has not arrived.
class _PendingCard extends StatelessWidget {
  final StoryData story;

  const _PendingCard({required this.story});

  @override
  Widget build(BuildContext context) => StorybookCard(
    color: const Color(0xFFFFF8E4),
    borderColor: QTalesColors.gold,
    ornament: false,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StorybookIconTile(
          icon: Icons.hourglass_top_rounded,
          foreground: QTalesColors.goldInk,
          background: QTalesColors.goldSoft,
        ),
        const SizedBox(width: QTalesSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This session is still waiting for its story',
                style: QTalesType.titleSmall.copyWith(
                  color: QTalesColors.inkStrong,
                ),
              ),
              const SizedBox(height: QTalesSpace.sm),
              Text(
                story.contentNote,
                style: QTalesType.bodySmall.copyWith(
                  color: QTalesColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// The anchored action: start reading, or say plainly that the story is not
/// ready yet. The bar stays at the bottom so the next step is always visible.
class _StartReadingBar extends StatelessWidget {
  final StoryData story;

  const _StartReadingBar({required this.story});

  @override
  Widget build(BuildContext context) {
    final ready = story.contentReady;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SizedBox(
            height: 50,
            width: double.infinity,
            child: SunnyButton(
              label: ready ? 'Start Reading' : 'Story not ready yet',
              icon: ready
                  ? Icons.auto_stories_rounded
                  : Icons.hourglass_top_rounded,
              onPressed: ready
                  ? () => Navigator.pushReplacementNamed(
                      context,
                      '/reader',
                      arguments: {'story_id': story.id},
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
