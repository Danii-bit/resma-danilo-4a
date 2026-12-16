import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'game_shell.dart';
import '../services/game_session.dart';
import '../ui/game_art.dart';

/// Story Maker - assemble the story's real beats back into the order they
/// happened. Sequencing and main idea.
class StoryMakerGame extends StatefulWidget {
  final List<Map<String, dynamic>> rounds;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const StoryMakerGame({
    super.key,
    required this.rounds,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  @override
  State<StoryMakerGame> createState() => _StoryMakerGameState();
}

class _StoryMakerGameState extends State<StoryMakerGame> {
  int _round = 0;
  int _hintsLeft = 3;
  late List<String> _beats;
  final List<String> _picked = [];
  bool _checked = false;

  Map<String, dynamic> get _r => widget.rounds[_round];
  List<String> get _answer =>
      ((_r['beats'] as List?) ?? []).map((e) => '$e').toList();

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _beats = [..._answer];
    // Shuffled afresh every round, so the order cannot be memorised.
    _beats.shuffle();
    _picked.clear();
    _checked = false;
  }

  void _tap(int i) {
    if (_checked) return;
    setState(() => _picked.add(_beats.removeAt(i)));
  }

  Future<void> _check() async {
    final ok =
        _picked.length == _answer.length &&
        List.generate(
          _answer.length,
          (i) => _picked[i] == _answer[i],
        ).every((e) => e);
    setState(() => _checked = true);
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
      title: ok ? 'That is the story!' : 'Not quite the order',
      explanation: ok
          ? '${_r['explain'] ?? ''}'
          : 'Start with the beat that sets everything up.',
    );
    if (!mounted) return;
    if (_round + 1 >= widget.rounds.length) {
      widget.onComplete();
    } else {
      setState(() => _round++);
      _reset();
    }
  }

  void _hint() {
    setState(() => _hintsLeft--);
    widget.session.useHint();
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation: _picked.isEmpty
          ? (_hintText.isNotEmpty
                ? _hintText
                : '${_r['hint'] ?? 'Start with the beat that sets everything up.'}')
          : 'Which moment comes straight after "${_picked.last}"?',
      buttonLabel: 'Keep building',
    );
  }

  String get _hintText => '${_r['hint'] ?? ''}';

  @override
  Widget build(BuildContext context) {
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
            '${_r['title'] ?? 'Build the story'}',
            style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.sm),
          StorybookCard(
            color: QTalesColors.cream,
            child: Text(
              _picked.isEmpty
                  ? 'Tap the beats in the order they happened.'
                  : _picked
                        .asMap()
                        .entries
                        .map((e) => '${e.key + 1}. ${e.value}')
                        .join('\n'),
              style: QTalesType.body.copyWith(color: QTalesColors.inkStrong),
            ),
          ),
          const SizedBox(height: QTalesSpace.md),
          ...List.generate(
            _beats.length,
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: _checked ? null : () => _tap(i),
                child: PaintedWordTile(word: _beats[i]),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (_picked.isNotEmpty && !_checked)
                TextButton(
                  onPressed: () =>
                      setState(() => _beats.insert(0, _picked.removeLast())),
                  child: const Text('Undo'),
                ),
              const Spacer(),
              ElevatedButton(
                onPressed: (!_checked && _picked.isNotEmpty) ? _check : null,
                child: const Text('Check Order'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
