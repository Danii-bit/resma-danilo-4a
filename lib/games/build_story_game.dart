import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'answer_shuffle.dart';
import 'game_shell.dart';
import '../services/game_session.dart';
import '../ui/game_art.dart';

/// Build The Story - lay the word tiles into the sentence, then explain what it
/// means. Construction is never the whole task: an authored meaning question
/// follows when the story supplies one.
class BuildStoryGame extends StatefulWidget {
  final List<Map<String, dynamic>> rounds;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const BuildStoryGame({
    super.key,
    required this.rounds,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  @override
  State<BuildStoryGame> createState() => _BuildStoryGameState();
}

class _BuildStoryGameState extends State<BuildStoryGame> {
  int _round = 0;
  int _hintsLeft = 3;
  late List<String> _tiles;
  final List<String> _picked = [];
  bool _checked = false;
  bool _asking = false;

  Map<String, dynamic> get _r => widget.rounds[_round];

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    _tiles = ((_r['words'] as List?) ?? ('${_r['sentence'] ?? ''}'.split(' ')))
        .map((e) => '$e')
        .toList();
    // The tiles are shuffled afresh every time, so the sentence cannot be
    // solved by remembering where the words were.
    _tiles.shuffle();
    _picked.clear();
    _checked = false;
    _asking = false;
    _questionOptionsCache = null;
  }

  void _tapTile(String word, int i) {
    if (_checked) return;
    setState(() {
      _tiles.removeAt(i);
      _picked.add(word);
    });
  }

  void _undo() {
    if (_checked || _picked.isEmpty) return;
    setState(() {
      _tiles.insert(0, _picked.removeLast());
    });
  }

  Future<void> _check() async {
    // One check per round: a second tap while the feedback card is closing
    // must not skip the next round.
    if (_checked) return;
    final expected =
        ((_r['words'] as List?) ?? '${_r['sentence'] ?? ''}'.split(' '))
            .map((e) => '$e')
            .toList();
    var ok = _picked.length == expected.length;
    if (ok) {
      for (var i = 0; i < expected.length; i++) {
        if (_picked[i] != expected[i]) {
          ok = false;
          break;
        }
      }
    }
    setState(() => _checked = true);
    if (ok) {
      widget.session.hit();
    } else {
      widget.session.miss();
    }
    final skill = '${_r['skill'] ?? 'sentence_meaning'}';
    if (!widget.session.skills.contains(skill)) {
      widget.session.skills.add(skill);
    }
    // Show the follow-up question underneath the feedback card so it is ready
    // the moment the learner dismisses it.
    final askNext =
        ok &&
        _r['question'] != null &&
        ((_r['choices'] as List?) ?? []).isNotEmpty;
    final title = ok ? 'That is the sentence!' : 'Try another order';
    final explanation = ok
        ? '${_r['explain'] ?? 'That sentence comes straight from the story.'}'
        : 'The sentence is: "${_r['sentence'] ?? expected.join(' ')}"';
    if (askNext) setState(() => _asking = true);
    // Prepare the next round before the feedback card so it is ready the moment
    // the learner dismisses it.
    final lastRound = !askNext && !_hasAnotherRound;
    if (!askNext && !lastRound) _nextRound();
    await showGameFeedback(
      context,
      correct: ok,
      title: title,
      explanation: explanation,
    );
    if (!mounted) return;
    if (lastRound) widget.onComplete();
  }

  Future<void> _answerQuestion(int i) async {
    final ok = i == _questionOptions.correctIndex;
    if (ok) {
      widget.session.hit();
    } else {
      widget.session.miss();
    }
    final explanation = '${_r['explain'] ?? ''}';
    final lastRound = !_hasAnotherRound;
    if (!lastRound) _nextRound();
    await showGameFeedback(
      context,
      correct: ok,
      title: ok ? 'Exactly right' : 'Read it again',
      explanation: explanation,
    );
    if (!mounted) return;
    if (lastRound) widget.onComplete();
  }

  bool get _hasAnotherRound => _round + 1 < widget.rounds.length;

  void _nextRound() {
    setState(() => _round++);
    _newRound();
  }

  /// The follow-up question's options, shuffled once and then kept.
  ShuffledOptions? _questionOptionsCache;

  ShuffledOptions get _questionOptions {
    final cached = _questionOptionsCache;
    if (cached != null) return cached;
    final choices = ((_r['choices'] as List?) ?? []).map((e) => '$e').toList();
    return _questionOptionsCache = shuffleAnswerOptions(
      options: choices,
      answerIndex: (_r['correct'] as int?) ?? 0,
    );
  }

  void _hint() {
    setState(() => _hintsLeft--);
    widget.session.useHint();
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation:
          '${_r['hint'] ?? 'Who is doing the action? Put that person first.'}',
      buttonLabel: 'Try again',
    );
  }

  @override
  Widget build(BuildContext context) {
    final choices = _questionOptions.options;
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
          if (!_asking) ...[
            Text(
              'Put the word tiles in order',
              style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
            ),
            const SizedBox(height: QTalesSpace.sm),
          ],
          StorybookCard(
            color: QTalesColors.cream,
            padding: const EdgeInsets.symmetric(
              horizontal: QTalesSpace.md,
              vertical: QTalesSpace.sm,
            ),
            child: _asking
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _picked.isEmpty
                            ? 'Tap the tiles below to build the sentence.'
                            : _picked.join(' '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: QTalesType.bodySmall.copyWith(
                          color: QTalesColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: QTalesSpace.xs),
                      Text(
                        '${_r['question'] ?? ''}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: QTalesType.title.copyWith(
                          color: QTalesColors.inkStrong,
                        ),
                      ),
                    ],
                  )
                : Text(
                    _picked.isEmpty
                        ? 'Tap the tiles below to build the sentence.'
                        : _picked.join(' '),
                    style: QTalesType.title.copyWith(
                      color: QTalesColors.inkStrong,
                    ),
                  ),
          ),
          const SizedBox(height: QTalesSpace.sm),
          if (!_asking) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                _tiles.length,
                (i) => GestureDetector(
                  onTap: _checked ? null : () => _tapTile(_tiles[i], i),
                  child: PaintedWordTile(word: _tiles[i]),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: _checked ? null : _undo,
                  child: const Text('Undo'),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: (!_checked && _picked.isNotEmpty) ? _check : null,
                  icon: const Icon(Icons.check_rounded, size: 20),
                  label: const Text('Check Sentence'),
                ),
              ],
            ),
          ] else ...[
            ...List.generate(
              choices.length,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
                child: StorybookOptionCard(
                  label: choices[i],
                  onTap: () => _answerQuestion(i),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
