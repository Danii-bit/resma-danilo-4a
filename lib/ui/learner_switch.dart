import 'package:flutter/material.dart';

import '../state/learning_state.dart';
import 'design/q_tales_tokens.dart';
import 'design/storybook_widgets.dart';

/// A chip in the app bar that shows who is being credited right now.
///
/// Q-Tales is built for two learners sharing one device, so it must always be
/// obvious which child the answers are being saved for. Tapping the chip
/// opens the list of learners and switches to the one that was tapped.
class LearnerSwitch extends StatelessWidget {
  final LearningState state;
  final bool showLabel;

  const LearnerSwitch({super.key, required this.state, this.showLabel = true});

  @override
  Widget build(BuildContext context) {
    final id = state.activeStudentId;
    final learner = state.student(id);
    if (learner == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(right: QTalesSpace.sm),
      child: InkWell(
        onTap: () => _pick(context),
        borderRadius: BorderRadius.circular(QTalesRadius.pill),
        child: StorybookPill(
          label: showLabel ? learner.name : '',
          icon: Icons.person_rounded,
          color: QTalesColors.tealInk,
          background: QTalesColors.skyHaze,
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final learners = state.visibleStudents;
    if (learners.length < 2) return;
    await showStorybookDialog<void>(
      context: context,
      icon: Icons.people_alt_rounded,
      accent: QTalesColors.teal,
      title: 'Who is reading?',
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'The answers will be saved for the learner you choose. Finish the '
            'current question before passing the device.',
            style: QTalesType.body.copyWith(color: QTalesColors.inkSoft),
          ),
          const SizedBox(height: QTalesSpace.md),
          for (final s in learners)
            Padding(
              padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
              child: InkWell(
                onTap: () {
                  state.setActiveStudent(s.id);
                  Navigator.pop(ctx);
                },
                borderRadius: BorderRadius.circular(QTalesRadius.md),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: s.id == state.activeStudentId
                        ? QTalesColors.skyHaze
                        : QTalesColors.cream,
                    borderRadius: BorderRadius.circular(QTalesRadius.md),
                    border: Border.all(
                      color: s.id == state.activeStudentId
                          ? QTalesColors.teal
                          : QTalesColors.border,
                      width: 1.4,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.person_rounded,
                        color: QTalesColors.teal,
                      ),
                      const SizedBox(width: QTalesSpace.sm),
                      Expanded(
                        child: Text(
                          s.name,
                          style: QTalesType.titleSmall.copyWith(
                            color: QTalesColors.inkStrong,
                          ),
                        ),
                      ),
                      if (s.id == state.activeStudentId)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: QTalesColors.success,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      actions: [
        Builder(
          builder: (ctx) => FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ),
      ],
    );
  }
}
