import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'answer_shuffle.dart';
import 'game_shell.dart';
import '../services/game_session.dart';
import '../ui/game_art.dart';

/// Clue Collector - open the scattered clue cards first, then deduce what the
/// evidence proves. The collecting is the game; the deduction is the payoff.
class ClueCollectorGame extends StatefulWidget {
  final List<Map<String, dynamic>> rounds;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const ClueCollectorGame({
    super.key,
    required this.rounds,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  @override
  State<ClueCollectorGame> createState() => _ClueCollectorGameState();
}

class _ClueCollectorGameState extends State<ClueCollectorGame> {
  int _round = 0;
  int _hintsLeft = 3;
  final Set<int> _opened = {};
  bool _answered = false;

  Map<String, dynamic> get _r => widget.rounds[_round];
  List<String> get _clues =>
      ((_r['clues'] as List?) ?? []).map((e) => '$e').toList();

  /// The answer options are shuffled once per round and then kept, so the
  /// list the child sees is the list the answer is judged against.
  ShuffledOptions? _shuffled;

  ShuffledOptions get _options {
    final cached = _shuffled;
    if (cached != null) return cached;
    final choices = ((_r['choices'] as List?) ?? []).map((e) => '$e').toList();
    return _shuffled = shuffleAnswerOptions(
      options: choices,
      answerIndex: (_r['correct'] as int?) ?? 0,
    );
  }

  Future<void> _answer(int i) async {
    if (_answered) return;
    setState(() => _answered = true);
    final ok = i == _options.correctIndex;
    if (ok) {
      widget.session.hit();
    } else {
      widget.session.miss();
    }
    final skill = '${_r['skill'] ?? 'detail'}';
    if (!widget.session.skills.contains(skill)) {
      widget.session.skills.add(skill);
    }
    await showGameFeedback(
      context,
      correct: ok,
      title: ok ? 'Case solved!' : 'Not quite solved',
      explanation: '${_r['explain'] ?? 'That is what the clues add up to.'}',
    );
    if (!mounted) return;
    if (_round + 1 >= widget.rounds.length) {
      widget.onComplete();
    } else {
      setState(() {
        _round++;
        _opened.clear();
        _answered = false;
        _shuffled = null;
      });
    }
  }

  void _hint() {
    setState(() => _hintsLeft--);
    widget.session.useHint();
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation: _opened.length < _clues.length
          ? 'There are ${_clues.length - _opened.length} clue cards you have not opened yet.'
          : '${_r['hint'] ?? 'Read every clue before you decide.'}',
      buttonLabel: 'Keep looking',
    );
  }

  @override
  Widget build(BuildContext context) {
    final allOpen = _opened.length >= _clues.length;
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
            'Open every clue before you decide',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          ...List.generate(_clues.length, (i) {
            final open = _opened.contains(i);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: open ? null : () => setState(() => _opened.add(i)),
                child: StoryCard(
                  faceUp: open,
                  child: Row(
                    children: [
                      Icon(
                        open ? Icons.lightbulb_outline : Icons.auto_stories,
                        color: open
                            ? const Color(0xFF3A6B8A)
                            : const Color(0xFF2E5266),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          open ? _clues[i] : 'Clue ${i + 1} - tap to open',
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            color: Color(0xFF3A3A32),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          if (!allOpen)
            Text(
              '${_opened.length} of ${_clues.length} clues collected',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else ...[
            const Divider(),
            Text(
              '${_r['question'] ?? ''}',
              style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
            ),
            const SizedBox(height: QTalesSpace.sm),
            ...List.generate(
              _options.options.length,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
                child: StorybookOptionCard(
                  label: _options.options[i],
                  onTap: _answered ? null : () => _answer(i),
                  correct: _answered && i == _options.correctIndex
                      ? true
                      : null,
                  enabled: !_answered,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
