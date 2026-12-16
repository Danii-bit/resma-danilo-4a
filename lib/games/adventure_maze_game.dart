import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'answer_shuffle.dart';
import 'game_shell.dart';
import '../services/game_session.dart';
import '../ui/game_art.dart';

/// Adventure Maze - read a written route and walk it in the right order.
/// Each correct step scores a hit; a wrong turn scores a miss.
class AdventureMazeGame extends StatefulWidget {
  final List<Map<String, dynamic>> rounds;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const AdventureMazeGame({
    super.key,
    required this.rounds,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  @override
  State<AdventureMazeGame> createState() => _AdventureMazeGameState();
}

class _AdventureMazeGameState extends State<AdventureMazeGame> {
  int _round = 0;
  int _step = 0;
  int _hintsLeft = 3;

  Map<String, dynamic> get _r => widget.rounds[_round];
  List<String> get _route =>
      ((_r['route'] as List?) ?? []).map((e) => '$e').toList();

  /// The places to choose from. They are shuffled once per step and then kept,
  /// so the list does not jump around while the child is looking at it, and
  /// the order genuinely changes between rounds and between launches.
  List<String>? _optionsCache;

  List<String> _options() {
    final cached = _optionsCache;
    if (cached != null) return cached;
    final remaining = _route.skip(_step).toList();
    final distract = ((_r['distractors'] as List?) ?? [])
        .map((e) => '$e')
        .where((e) => !_route.contains(e))
        .toList();
    final out = shuffled<String>([...remaining, ...distract]);
    return _optionsCache = out;
  }

  Future<void> _tap(String destination) async {
    final want = _route[_step];
    final ok = destination == want;
    if (ok) {
      widget.session.hit();
    } else {
      widget.session.miss();
    }
    final skill = '${_r['skill'] ?? 'ordering'}';
    if (!widget.session.skills.contains(skill)) {
      widget.session.skills.add(skill);
    }

    await showGameFeedback(
      context,
      correct: ok,
      title: ok ? 'Right way!' : 'Wrong turn',
      explanation: ok
          ? (_step == 1
                ? 'Good - the instruction names this place first.'
                : 'That is where the instruction takes you next.')
          : 'Your answer: $destination\n\nCorrect answer: $want\n\n${_r['explain'] ?? 'This step is recorded. Continue on the route.'}',
      buttonLabel: 'Continue',
    );
    if (!mounted) return;
    // Single attempt: record outcome and proceed.
    setState(() {
      _step++;
      _optionsCache = null;
    });
    if (_step >= _route.length) {
      await showGameFeedback(
        context,
        correct: true,
        title: 'Route finished',
        explanation:
            '${_r['explain'] ?? 'That is the order the instruction gives.'}',
      );
      if (!mounted) return;
      if (_round + 1 >= widget.rounds.length) {
        widget.onComplete();
      } else {
        setState(() {
          _round++;
          _step = 0;
          _optionsCache = null;
        });
      }
    }
  }

  void _hint() {
    setState(() => _hintsLeft--);
    widget.session.useHint();
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation: _step < _route.length
          ? 'The next place on the route is "${_route[_step]}".'
          : '${_r['hint'] ?? 'Read the instruction again.'}',
      buttonLabel: 'Continue',
    );
  }

  @override
  Widget build(BuildContext context) {
    final done = _route.take(_step).toList();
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
          StorybookCard(
            color: QTalesColors.cream,
            child: Text(
              '${_r['instruction'] ?? ''}',
              style: QTalesType.body.copyWith(
                fontSize: 17,
                color: QTalesColors.inkStrong,
              ),
            ),
          ),
          const SizedBox(height: QTalesSpace.md),
          Text(
            'Your path',
            style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.sm),
          SizedBox(
            height: 64,
            width: double.infinity,
            child: CustomPaint(
              painter: MazeGroundPainter(walked: done, route: _route),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (done.isEmpty)
                Text(
                  'Not started yet',
                  style: QTalesType.bodySmall.copyWith(
                    color: QTalesColors.inkMuted,
                  ),
                )
              else
                ...done.asMap().entries.map(
                  (e) => StorybookPill(
                    label: '${e.key + 1}. ${e.value}',
                    icon: Icons.check_rounded,
                    color: QTalesColors.success,
                    background: QTalesColors.successSoft,
                  ),
                ),
            ],
          ),
          const SizedBox(height: QTalesSpace.md),
          Text(
            'Where do you go next?',
            style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.sm),
          ..._options().map(
            (o) => Padding(
              padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
              child: StorybookOptionCard(
                label: o,
                onTap: _step >= _route.length ? null : () => _tap(o),
                enabled: _step < _route.length,
                leading: const Icon(
                  Icons.place_outlined,
                  color: QTalesColors.teal,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
