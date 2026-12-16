import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';
import '../games/session_game.dart';
import '../models/app_models.dart';
import '../state/learning_state.dart';
import '../ui/adventure_map_view.dart';
import '../ui/art/story_art.dart';
import '../ui/design/reference_widgets.dart';
import '../ui/avatar_painter.dart';
import '../ui/q_tales_route_observer.dart';
import '../ui/hub_nav.dart';

/// The adventure map: the home screen of Q-Tales.
class StoryListScreen extends StatefulWidget {
  final LearningState state;
  const StoryListScreen({super.key, required this.state});

  @override
  State<StoryListScreen> createState() => _StoryListScreenState();
}

class _StoryListScreenState extends State<StoryListScreen> with RouteAware {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      qTalesRouteObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    qTalesRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPushNext() => setState(() {});

  @override
  void didPopNext() => setState(() {});

  String? _startedTravelKey;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    // The journey is the eight learning sessions. The extra practice story
    // sits outside it, so it must never inflate the session count.
    final sessions = state.stories.where((s) => s.isSession).toList();
    final sessionIds = {for (final s in sessions) s.id};
    final next = _nextSession(state);
    final route = ModalRoute.of(context);
    final mapIsVisible = route?.isCurrent ?? true;
    final total = sessions.length;
    final completed = state.completedStories.where(sessionIds.contains).length;

    AdventureMapTravel? travel;
    if (mapIsVisible && state.unlockedStory >= 2) {
      final from = state.unlockedStory - 1;
      final to = state.unlockedStory;
      final key = '$from->$to';
      final fromDone = state.completedStories.contains(from);
      if (fromDone &&
          !state.seenMapTravels.contains(key) &&
          _startedTravelKey != key) {
        final avatars = <Avatar>[];
        if (state.playMode == PlayMode.partner) {
          avatars.add(state.player1.avatar);
          avatars.add(state.player2.avatar);
        } else {
          // Individual Mode: animate the active learner's actual avatar.
          final active = state.visibleStudents.isNotEmpty
              ? state.visibleStudents.first.avatar
              : state.player1.avatar;
          avatars.add(active);
        }
        travel = AdventureMapTravel(
          fromStoryId: from,
          toStoryId: to,
          avatars: avatars,
          onCompleted: () {
            _startedTravelKey = key;
            state.markMapTravelSeen(from, to);
          },
        );
        _startedTravelKey = key;
      }
    }

    return Scaffold(
      backgroundColor: QTalesColors.canvas,
      bottomNavigationBar: const HubNav(selected: 0),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ListenableBuilder(
              listenable: state,
              builder: (context, _) =>
                  _HomeHeader(state: state, completed: completed, total: total),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 900;
                  final map = AdventureMapView(
                    stories: state.stories,
                    unlockedStory: state.unlockedStory,
                    completed: state.completedStories,
                    bestScores: state.bestScores,
                    player1: state.player1.avatar,
                    player2: state.player2.avatar,
                    active: mapIsVisible,
                    travel: travel,
                    partnerMode: state.playMode == PlayMode.partner,
                    onOpen: (story) {
                      final locked = state.storyState(story.id) == 'locked';
                      if (locked) {
                        _showLocked(context, story.id);
                      } else {
                        Navigator.pushNamed(
                          context,
                          '/intro',
                          arguments: {'story_id': story.id},
                        );
                      }
                    },
                  );
                  final card = _QuestCard(
                    title: next?.title ?? 'All stories done',
                    subtitle: next == null
                        ? 'You finished the whole journey.'
                        : '${next.location} · ${SessionGame.fullTitle(next.id)}',
                    environment: next?.environment ?? 'river',
                    storyId: next?.id,
                    sessionNumber: next?.session,
                    total: total,
                    contentReady: next?.contentReady ?? false,
                    onGo: next == null
                        ? null
                        : () => Navigator.pushNamed(
                            context,
                            '/intro',
                            arguments: {'story_id': next.id},
                          ),
                  );

                  if (wide) {
                    // Wide screens get a real layout: the map keeps the full
                    // height and the next-up card sits beside it rather than
                    // covering the lower destinations.
                    // The pair is capped and centred so the portrait map and
                    // its Next Up card read as one scene instead of drifting to
                    // opposite edges of a wide monitor.
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Row(
                          children: [
                            Expanded(child: map),
                            Container(
                              width: 380,
                              color: QTalesColors.canvas,
                              padding: const EdgeInsets.all(QTalesSpace.md),
                              child: Center(
                                child: SingleChildScrollView(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 340,
                                    ),
                                    child: card,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // On phones the map keeps a comfortable portrait canvas and
                  // the Next Up card flows below the journey. The fixed header
                  // and bottom navigation stay usable while the page scrolls,
                  // and no destination is ever hidden under the card.
                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      children: [
                        SizedBox(
                          height: math.max(560, constraints.maxHeight),
                          child: map,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(QTalesSpace.md),
                          child: card,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The session the child should open next.
  ///
  /// [LearningState.unlockedStory] is the progression rule and is left alone
  /// here. This only decides what the Home card advertises: an unlocked
  /// session that has not been finished yet, or nothing when the eight-step
  /// journey is complete.
  StoryData? _nextSession(LearningState state) {
    final unlocked = state.story(state.unlockedStory);
    if (unlocked != null &&
        unlocked.isSession &&
        !state.completedStories.contains(unlocked.id)) {
      return unlocked;
    }
    return null;
  }

  void _showLocked(BuildContext context, int storyId) {
    showStorybookDialog<void>(
      context: context,
      icon: Icons.lock_outline_rounded,
      accent: QTalesColors.locked,
      title: 'Story $storyId is locked',
      builder: (ctx) => Text(
        'Reach 80% on the story before it to open this location. '
        'Nothing is ever permanently blocked - you can always go back and practise.',
        style: QTalesType.body.copyWith(color: QTalesColors.inkSoft),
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
}

/// The learner header above the world.
///
/// It is deliberately a paper strip rather than a Material app bar: the map
/// is the hero, and the header only needs to answer three questions at a
/// glance - who is reading, where they are, and how much of the journey is
/// already finished.
class _HomeHeader extends StatelessWidget {
  final LearningState state;
  final int completed;
  final int total;

  const _HomeHeader({
    required this.state,
    required this.completed,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final readers = state.visibleStudents;
    final names = readers
        .map((learner) => learner.name.trim())
        .where((name) => name.isNotEmpty)
        .toList(growable: false);
    final fallback = (state.player1.name).trim();
    final greetingNames = names.isEmpty
        ? <String>[fallback.isEmpty ? 'Reader' : fallback]
        : state.playMode == PlayMode.partner && names.length >= 2
        ? <String>[names.first, names[1]]
        : <String>[names.first];
    final name = greetingNames.join(' & ');
    final greeting = 'Hi, $name!';
    final longGreeting = greeting.length > 20;
    final avatars = _readerAvatars(state, readers);
    final progress = total == 0 ? 0.0 : completed / total;

    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(
            QTalesSpace.md,
            QTalesSpace.sm,
            QTalesSpace.sm,
            QTalesSpace.md,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: QTalesColors.warmBorder, width: 1.2),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _AvatarCluster(avatars: avatars),
                  const SizedBox(width: QTalesSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Adventure Map',
                          style: QTalesType.overline.copyWith(
                            color: const Color(0xFF2F8F4E),
                            letterSpacing: 0.9,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          greeting,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: QTalesType.headline.copyWith(
                            fontSize: longGreeting ? 17.5 : 22,
                            color: QTalesColors.inkStrong,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StorybookIconButton(
                    icon: Icons.auto_stories_outlined,
                    tooltip: 'Library',
                    onPressed: () => Navigator.pushNamed(context, '/library'),
                  ),
                  const SizedBox(width: QTalesSpace.xxs),
                  StorybookIconButton(
                    icon: Icons.help_outline_rounded,
                    tooltip: 'How to play',
                    onPressed: () => Navigator.pushNamed(context, '/how'),
                  ),
                ],
              ),
              const SizedBox(height: QTalesSpace.sm),
              Row(
                children: [
                  const Icon(
                    Icons.flag_rounded,
                    size: 15,
                    color: QTalesColors.goldDeep,
                  ),
                  const SizedBox(width: QTalesSpace.xs + 2),
                  Text(
                    '$completed of $total stories',
                    style: QTalesType.caption.copyWith(
                      color: QTalesColors.inkSoft,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(width: QTalesSpace.md),
                  Expanded(
                    child: StorybookProgressRail(value: progress, height: 8),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The readers represented in the header.
///
/// The list always follows slot order (reader 1, then reader 2), keeping the
/// visuals and the greeting aligned. Individual Mode has one entry.
List<Avatar> _readerAvatars(LearningState state, List<StudentRecord> readers) {
  if (state.playMode == PlayMode.partner) {
    if (readers.length >= 2) {
      return readers.take(2).map((learner) => learner.avatar).toList();
    }
    return [state.player1.avatar, state.player2.avatar];
  }
  return [readers.isNotEmpty ? readers.first.avatar : state.player1.avatar];
}

/// The little painted portraits beside the greeting.
///
/// Partner Mode shows exactly two circles, one per reader, using the avatars
/// chosen by those learners. If the second reader is missing the header
/// falls back to one portrait rather than inventing a reader.
class _AvatarCluster extends StatelessWidget {
  final List<Avatar> avatars;

  const _AvatarCluster({required this.avatars});

  @override
  Widget build(BuildContext context) {
    final shown = avatars.length > 2 ? avatars.take(2).toList() : avatars;
    final circle = shown.length > 1 ? 34.0 : 46.0;
    return Semantics(
      container: true,
      label:
          'Portraits of ${shown.length == 1 ? 'the reader' : 'both readers'}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0) const SizedBox(width: QTalesSpace.xxs),
            Container(
              key: ValueKey('learner-avatar-${i + 1}'),
              width: circle,
              height: circle,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFF6E6),
                border: Border.all(
                  color: QTalesColors.warmBorderStrong,
                  width: 1.8,
                ),
                boxShadow: QTalesShadow.pressed,
              ),
              child: Padding(
                padding: EdgeInsets.all(circle > 40 ? 4 : 2),
                child: ClipOval(
                  child: AvatarView(avatar: shown[i], size: circle),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The "next up" card that sits over the map.
class _QuestCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String environment;
  final int? storyId;
  final int? sessionNumber;
  final int total;
  final bool contentReady;
  final VoidCallback? onGo;

  const _QuestCard({
    required this.title,
    required this.subtitle,
    required this.environment,
    required this.total,
    required this.contentReady,
    this.storyId,
    this.sessionNumber,
    this.onGo,
  });

  @override
  Widget build(BuildContext context) {
    final storyLabel = sessionNumber != null
        ? 'STORY $sessionNumber OF $total'
        : (storyId != null ? 'PRACTICE STORY' : null);

    return StorybookCard(
      radius: QTalesRadius.xl,
      shadows: QTalesShadow.raised,
      borderColor: QTalesColors.warmBorderStrong,
      padding: const EdgeInsets.all(QTalesSpace.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.explore_rounded,
                size: 15,
                color: Color(0xFFB4801A),
              ),
              const SizedBox(width: QTalesSpace.xs + 1),
              Expanded(
                child: Text(
                  storyId == null ? 'JOURNEY COMPLETE' : 'NEXT UP',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: QTalesType.overline.copyWith(
                    color: const Color(0xFFB4801A),
                  ),
                ),
              ),
              if (storyLabel != null) ...[
                const SizedBox(width: QTalesSpace.sm),
                Flexible(
                  child: Text(
                    storyLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: QTalesType.overline.copyWith(
                      color: QTalesColors.inkMuted,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: QTalesSpace.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: QTalesColors.surface,
                  borderRadius: BorderRadius.circular(QTalesRadius.md + 2),
                  border: Border.all(color: QTalesColors.warmBorder, width: 1.2),
                  boxShadow: QTalesShadow.card,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(QTalesRadius.md),
                  child: SizedBox(
                    width: 74,
                    height: 74,
                    child: StoryArtView(
                      environment: environment,
                      height: 74,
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
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: QTalesType.title.copyWith(
                        fontSize: 18,
                        color: QTalesColors.inkStrong,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: QTalesType.caption.copyWith(
                        color: QTalesColors.inkMuted,
                      ),
                    ),
                    if (storyId != null && !contentReady) ...[
                      const SizedBox(height: QTalesSpace.xs + 2),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: StorybookPill(
                          label: 'Story coming soon',
                          icon: Icons.schedule_rounded,
                          color: QTalesColors.goldInk,
                          background: QTalesColors.goldSoft,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (onGo != null) ...[
            const SizedBox(height: QTalesSpace.md),
            SunnyButton(
              label: contentReady ? 'Continue Learning' : 'See story status',
              icon: Icons.play_arrow_rounded,
              onPressed: onGo,
              height: 50,
            ),
          ],
        ],
      ),
    );
  }
}
