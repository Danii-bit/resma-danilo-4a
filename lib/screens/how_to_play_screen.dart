import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';
import '../models/app_models.dart';
import '../ui/avatar_painter.dart';
import '../ui/journey_strip.dart';
import '../ui/storybook_page.dart';

/// How to play: the four steps of the journey, in plain words.
class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  static const _steps = <(IconData, String, String)>[
    (
      Icons.auto_stories_rounded,
      'Read',
      'Tap any word in the story to see what it means and hear how to say it.',
    ),
    (
      Icons.psychology_alt_rounded,
      'Answer',
      'Five short challenges: main idea, detail, order, sentence meaning and '
          'reading detective.',
    ),
    (
      Icons.sports_esports_rounded,
      'Play',
      "After the challenges, play this story's own adventure game. It is "
          'practice - it never decides your score.',
    ),
    (
      Icons.emoji_events_rounded,
      'Result',
      '80% or more completes the story and opens the next location. Below that, '
          'you can always try again.',
    ),
  ];

  @override
  Widget build(BuildContext context) => StorybookPageScaffold(
    title: 'How to Play',
    overline: 'THE Q-TALES WAY',
    child: ColoredBox(
      color: QTalesColors.paper,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(QTalesSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const JourneyStrip(current: 0, gameLabel: 'GAME'),
            const SizedBox(height: QTalesSpace.md),
            StorybookCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: QTalesColors.cream,
                      shape: BoxShape.circle,
                      border: Border.all(color: QTalesColors.gold, width: 2),
                    ),
                    child: const ClipOval(
                      child: AvatarView(
                        avatar: Avatar(gender: 'girl'),
                        size: 62,
                      ),
                    ),
                  ),
                  const SizedBox(width: QTalesSpace.md),
                  Expanded(
                    child: Text(
                      'Two readers share one journey. Your names, avatars and '
                      'progress belong to each of you; the stars and unlocked '
                      'places belong to the pair.',
                      style: QTalesType.bodySmall.copyWith(
                        color: QTalesColors.inkSoft,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: QTalesSpace.lg),
            const StorybookSectionHeader(title: 'The four steps'),
            const SizedBox(height: QTalesSpace.md),
            for (var i = 0; i < _steps.length; i++) ...[
              StorybookCard(
                padding: const EdgeInsets.all(QTalesSpace.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: QTalesColors.goldSoft,
                        borderRadius: BorderRadius.circular(QTalesRadius.md),
                        border: Border.all(
                          color: QTalesColors.gold.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            _steps[i].$1,
                            color: QTalesColors.goldDeep,
                            size: 24,
                          ),
                          Positioned(
                            right: 2,
                            bottom: 1,
                            child: Container(
                              width: 17,
                              height: 17,
                              decoration: const BoxDecoration(
                                color: QTalesColors.teal,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${i + 1}',
                                style: QTalesType.caption.copyWith(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: QTalesSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _steps[i].$2,
                            style: QTalesType.titleSmall.copyWith(
                              color: QTalesColors.inkStrong,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _steps[i].$3,
                            style: QTalesType.bodySmall.copyWith(
                              color: QTalesColors.inkSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: QTalesSpace.sm),
            ],
            const SizedBox(height: QTalesSpace.md),
            StorybookCard(
              color: QTalesColors.cream,
              ornament: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.wifi_off_rounded,
                    size: 18,
                    color: QTalesColors.teal,
                  ),
                  const SizedBox(width: QTalesSpace.sm),
                  Expanded(
                    child: Text(
                      'Every game works offline. Nothing you do in the app needs '
                      'an internet connection, and your progress is saved on '
                      'this device only.',
                      style: QTalesType.caption.copyWith(
                        color: QTalesColors.inkSoft,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
