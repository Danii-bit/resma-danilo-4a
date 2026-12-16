import 'package:flutter/material.dart';

import '../state/learning_state.dart';
import 'design/q_tales_tokens.dart';

/// A small ribbon that makes turn-taking explicit in Partner Mode.
///
/// The learner shown is the one whose answers are being saved right now. The
/// pass button only changes who is active for the *next* question or game;
/// it never reassigns work that has already been answered.
class PartnerTurnBar extends StatelessWidget {
  final LearningState state;
  final String learnerId;

  const PartnerTurnBar({
    super.key,
    required this.state,
    required this.learnerId,
  });

  @override
  Widget build(BuildContext context) {
    if (state.playMode != PlayMode.partner) return const SizedBox.shrink();
    final learner =
        state.student(learnerId) ?? state.student(state.activeStudentId);
    if (learner == null) return const SizedBox.shrink();
    final other = state.partnerOf(learner.id);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        QTalesSpace.sm,
        QTalesSpace.xs,
        QTalesSpace.xs,
        QTalesSpace.xs,
      ),
      decoration: BoxDecoration(
        color: QTalesColors.goldSoft.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(QTalesRadius.md),
        border: Border.all(color: QTalesColors.gold, width: 1.2),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.swap_horiz_rounded,
            size: 18,
            color: QTalesColors.goldInk,
          ),
          const SizedBox(width: QTalesSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'PARTNER MODE',
                  style: QTalesType.overline.copyWith(
                    color: QTalesColors.goldInk,
                    letterSpacing: 0.8,
                    fontSize: 10,
                  ),
                ),
                Text(
                  other == null
                      ? "${learner.name}'s turn"
                      : "${learner.name}'s turn - discuss together",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: QTalesType.caption.copyWith(
                    color: QTalesColors.inkStrong,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          if (other != null)
            TextButton.icon(
              onPressed: () {
                state.setActiveStudent(other.id);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        "${other.name}'s turn next. This question stays with "
                        "${learner.name}.",
                      ),
                    ),
                  );
              },
              icon: const Icon(Icons.person_rounded, size: 16),
              label: Text(other.name, overflow: TextOverflow.ellipsis),
              style: TextButton.styleFrom(
                foregroundColor: QTalesColors.tealDeep,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                visualDensity: VisualDensity.compact,
              ),
            ),
        ],
      ),
    );
  }
}
