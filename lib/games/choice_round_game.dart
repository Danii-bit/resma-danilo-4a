import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'game_shell.dart';
import '../services/game_session.dart';

class _EnsureVisibleInScroll extends StatefulWidget {
  final Widget child;
  const _EnsureVisibleInScroll({required this.child});
  @override
  State<_EnsureVisibleInScroll> createState() => _EnsureVisibleInScrollState();
}

class _EnsureVisibleInScrollState extends State<_EnsureVisibleInScroll> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (Scrollable.maybeOf(context) != null) {
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          duration: Duration.zero,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class ChoiceRound {
  final String title;
  final String prompt;
  final List<String> options;
  final int correct;
  final String skill;
  final String explain;
  final String hint;

  /// Builds the tappable card for one option. The option's index is passed
  /// along so a game can label it A, B, C in the order the child actually
  /// sees.
  final Widget Function(BuildContext, String, int, bool, VoidCallback)?
  optionBuilder;

  const ChoiceRound({
    required this.title,
    required this.prompt,
    required this.options,
    required this.correct,
    required this.skill,
    required this.explain,
    required this.hint,
    this.optionBuilder,
  });
}

/// Shared engine for the choice-based games (Reading Hunt, Word Quest and
/// Story Path). Each round asks one question, records a hit or a miss, shows a
/// centered explanation, then moves on.
class ChoiceRoundGame extends StatefulWidget {
  final List<Map<String, dynamic>> rounds;
  final ChoiceRound Function(Map<String, dynamic>) build;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const ChoiceRoundGame({
    super.key,
    required this.rounds,
    required this.build,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  @override
  State<ChoiceRoundGame> createState() => _ChoiceRoundGameState();
}

class _ChoiceRoundGameState extends State<ChoiceRoundGame> {
  int _round = 0;
  int _hintsLeft = 3;
  bool _answered = false;
  bool _lastCorrect = false;

  /// The round is built once and kept.
  ///
  /// Some games shuffle their options while they build a round. Rebuilding the
  /// round on every access meant the option list the child saw was not the
  /// list the answer was judged against, so the options visibly reordered the
  /// moment they tapped and the right answer was often marked wrong.
  ChoiceRound? _cachedRound;

  ChoiceRound get _current =>
      _cachedRound ??= widget.build(widget.rounds[_round]);

  void _invalidateRound() => _cachedRound = null;

  @override
  void didUpdateWidget(covariant ChoiceRoundGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.rounds, widget.rounds)) _invalidateRound();
  }

  Future<void> _pick(int i) async {
    if (_answered) return;
    final r = _current;
    setState(() => _answered = true);
    final ok = i == r.correct;
    setState(() => _lastCorrect = ok);
    if (ok) {
      widget.session.hit();
    } else {
      widget.session.miss();
    }
    if (!widget.session.skills.contains(r.skill)) {
      widget.session.skills.add(r.skill);
    }

    await showGameFeedback(
      context,
      correct: ok,
      title: ok ? 'You found it!' : 'Not quite',
      explanation: r.explain,
    );
    if (!mounted) return;
    if (_round + 1 >= widget.rounds.length) {
      widget.onComplete();
    } else {
      setState(() {
        _round++;
        _answered = false;
        _invalidateRound();
      });
    }
  }

  void _hint() {
    final r = _current;
    setState(() => _hintsLeft--);
    widget.session.useHint();
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation: r.hint,
      buttonLabel: 'Try again',
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _current;
    return GameShell(
      def: widget.session.definition,
      session: widget.session,
      round: _round,
      totalRounds: widget.rounds.length,
      hintsLeft: _hintsLeft,
      hintLabel: 'Hint',
      onHintPressed: _hint,
      onExit: widget.onExit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            r.title,
            style: QTalesType.titleSmall.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: 6),
          StorybookCard(
            color: QTalesColors.cream,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: 18,
                    color: QTalesColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    r.prompt,
                    style: QTalesType.body.copyWith(
                      fontSize: 16,
                      height: 1.35,
                      color: QTalesColors.inkStrong,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(r.options.length, (i) {
            final builder = r.optionBuilder;
            final content = builder != null
                ? builder(
                    context,
                    r.options[i],
                    i,
                    _answered && i == r.correct,
                    _answered ? () {} : () => _pick(i),
                  )
                : optionCard(
                    r.options[i],
                    onTap: _answered ? null : () => _pick(i),
                    correct: _answered ? (i == r.correct ? true : null) : null,
                    enabled: !_answered,
                  );
            return _EnsureVisibleInScroll(child: content);
          }),
          if (_answered && !_lastCorrect)
            Padding(
              padding: const EdgeInsets.only(top: QTalesSpace.sm),
              child: StorybookPill(
                label: r.correct >= 0 && r.correct < r.options.length
                    ? 'The answer was "${r.options[r.correct]}"'
                    : 'Try that one again.',
                icon: Icons.lightbulb_outline_rounded,
                color: QTalesColors.goldDeep,
                background: QTalesColors.goldSoft,
              ),
            ),
        ],
      ),
    );
  }
}
