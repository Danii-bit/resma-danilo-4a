import 'dart:math';

import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'answer_shuffle.dart';
import 'game_shell.dart';
import '../services/game_session.dart';

/// The Story Treasure Quest - session 8's PLAY game.
///
/// A trail of treasure spots. At each spot the learner answers a reading
/// challenge from the story. A correct answer opens the chest there and the
/// path continues; a wrong answer keeps the learner at the same spot, so the
/// treasure at the end of the trail is earned by understanding the story and
/// never by tapping without thinking.
class TreasureQuestGame extends StatefulWidget {
  final Map<String, dynamic> block;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const TreasureQuestGame({
    super.key,
    required this.block,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  @override
  State<TreasureQuestGame> createState() => _TreasureQuestGameState();
}

class _TreasureQuestGameState extends State<TreasureQuestGame> {
  late final List<Map<String, dynamic>> stops;
  late final int _attemptSeed;

  int _stop = 0;
  int _hintsLeft = 3;
  int _hits = 0;
  bool _done = false;
  bool _asked = false;
  final Map<int, ShuffledOptions> _qOpts = {};

  @override
  void initState() {
    super.initState();
    stops = _list(widget.block['stops']);
    _attemptSeed = DateTime.now().microsecondsSinceEpoch ^ stops.length * 9973;
  }

  List<Map<String, dynamic>> _list(Object? value) {
    if (value is! List) return const [];
    return value
        .map(
          (e) => Map<String, dynamic>.from(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  void _hint() {
    if (_hintsLeft <= 0) return;
    setState(() => _hintsLeft--);
    widget.session.useHint();
    final stop = _stop < stops.length ? stops[_stop] : null;
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation: stop == null
          ? 'Think about the story.'
          : 'Reread the part of the story about ${stop['place'] ?? 'this place'}.',
      buttonLabel: 'Keep going',
    );
  }

  Future<void> _answer(int i) async {
    final stop = stops[_stop];
    final opts = _options(stop);
    final ok = i == opts.correctIndex;
    if (ok) {
      widget.session.hit();
      _hits++;
    } else {
      widget.session.miss();
    }
    final skill = '${stop['skill'] ?? 'main_idea'}';
    if (!widget.session.skills.contains(skill)) {
      widget.session.skills.add(skill);
    }
    setState(() => _asked = true);
    final selectedText = i >= 0 && i < opts.options.length ? opts.options[i] : '';
    final correctText = opts.correctIndex >= 0 && opts.correctIndex < opts.options.length ? opts.options[opts.correctIndex] : '';
    await showGameFeedback(
      context,
      correct: ok,
      title: ok ? 'The chest opens!' : 'The chest stays shut',
      explanation: ok
          ? '${stop['explanation'] ?? ''}'
          : [
              'Your answer: $selectedText',
              'Correct answer: $correctText',
              '${stop['explanation'] ?? ''}',
              'This spot is recorded. Continue on the trail.',
            ].where((s) => s.isNotEmpty).join('\n\n'),
      buttonLabel: 'Continue',
    );
    if (!mounted) return;
    // Single attempt: proceed after correct or incorrect (recorded).
    if (_stop + 1 >= stops.length) {
      setState(() => _done = true);
      widget.onComplete();
    } else {
      setState(() {
        _stop++;
        _asked = false;
      });
    }
  }

  ShuffledOptions _options(Map<String, dynamic> stop) {
    return _qOpts.putIfAbsent(_stop, () {
      final raw =
          (stop['choices'] as List?)?.map((e) => '$e').toList() ?? const <String>[];
      return shuffleAnswerOptions(
        options: raw,
        answerIndex: stop['answer'] as int? ?? 0,
        random: Random(_attemptSeed ^ (_stop + 1) * 10007 ^ stop.hashCode),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.session.definition;
    return GameShell(
      def: def,
      session: widget.session,
      round: _stop,
      totalRounds: stops.isEmpty ? 1 : stops.length,
      hintsLeft: _hintsLeft,
      hintLabel: 'Hint',
      onHintPressed: _hint,
      onExit: widget.onExit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.block['title'] ?? 'The Story Treasure Quest'}',
            style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.sm),
          Text(
            '${widget.block['intro'] ?? 'Answer each challenge to open the next chest.'}',
            style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkMuted),
          ),
          const SizedBox(height: QTalesSpace.md),
          _trail(),
          const SizedBox(height: QTalesSpace.md),
          if (_done)
            StorybookCard(
              color: QTalesColors.successSoft,
              child: Text(
                'You reached the end of the trail and opened $_hits chests. The '
                'treasure was earned by understanding the story.',
                style: QTalesType.body.copyWith(color: QTalesColors.greenInk),
              ),
            )
          else if (_stop < stops.length) ...[
            StorybookCard(
              color: QTalesColors.cream,
              child: Text(
                '${stops[_stop]['prompt'] ?? ''}',
                style: QTalesType.title.copyWith(
                  color: QTalesColors.inkStrong,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(height: QTalesSpace.md),
            for (var i = 0; i < _options(stops[_stop]).options.length; i++)
              optionCard(
                _options(stops[_stop]).options[i],
                onTap: _asked ? null : () => _answer(i),
                letter: i,
              ),
          ],
        ],
      ),
    );
  }

  Widget _trail() {
    return StorybookCard(
      color: QTalesColors.cream,
      padding: const EdgeInsets.all(QTalesSpace.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var i = 0; i < stops.length; i++)
            Column(
              children: [
                Icon(
                  i < _stop
                      ? Icons.lock_open_rounded
                      : i == _stop
                      ? Icons.inventory_2_rounded
                      : Icons.lock_rounded,
                  size: 24,
                  color: i <= _stop
                      ? QTalesColors.goldDeep
                      : QTalesColors.inkMuted,
                ),
                const SizedBox(height: 3),
                Text(
                  '${i + 1}',
                  style: QTalesType.caption.copyWith(
                    color: QTalesColors.inkMuted,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
