import 'dart:math';

import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'answer_shuffle.dart';
import 'game_shell.dart';
import '../services/game_session.dart';

/// Tap to Make a Sentence - session 6's PLAY game.
///
/// The words of a sentence are dealt out as tiles, some of them extra words
/// that do not belong. The learner taps the tiles in the order that makes a
/// correct sentence, checks it, and can fix a mistake.
///
/// The sentence and its meaning come from the session's own content, so the
/// answer is never a guess: the tiles are taken from the sentence itself.
class SentenceBuilderGame extends StatefulWidget {
  final Map<String, dynamic> block;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const SentenceBuilderGame({
    super.key,
    required this.block,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  @override
  State<SentenceBuilderGame> createState() => _SentenceBuilderGameState();
}

class _SentenceBuilderGameState extends State<SentenceBuilderGame> {
  late final List<Map<String, dynamic>> sentences;
  late final List<Map<String, dynamic>> questions;
  late final int _attemptSeed;

  List<String> _tiles = [];

  /// The tile indices chosen so far, in order. Indices rather than words, so
  /// a sentence that uses the same word twice can be built correctly.
  final List<int> _built = [];
  int _index = 0;
  int _hintsLeft = 3;
  int _hits = 0;
  bool _checked = false;
  bool _done = false;
  bool _questionMode = false;
  final Map<int, ShuffledOptions> _qOpts = {};

  @override
  void initState() {
    super.initState();
    sentences = _list(widget.block['sentences']);
    questions = _list(widget.block['questions']);
    _attemptSeed =
        DateTime.now().microsecondsSinceEpoch ^ sentences.length * 9973;
    _deal();
  }

  List<Map<String, dynamic>> _list(Object? value) {
    if (value is! List) return const [];
    return value
        .map(
          (e) => Map<String, dynamic>.from(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  void _deal() {
    if (_index >= sentences.length) {
      _tiles = [];
      return;
    }
    final s = sentences[_index];
    final words = (s['words'] as List?)?.map((e) => '$e').toList() ?? const [];
    final extras =
        (s['extra_words'] as List?)?.map((e) => '$e').toList() ??
        const <String>[];
    _tiles = shuffled([
      ...words,
      ...extras,
    ], random: Random(_attemptSeed ^ (_index + 1) * 10007));
    _built.clear();
    _checked = false;
  }

  void _tapTile(int index) {
    if (_checked) return;
    setState(() {
      if (_built.contains(index)) {
        _built.remove(index);
      } else {
        _built.add(index);
      }
    });
  }

  void _undo() {
    if (_checked || _built.isEmpty) return;
    setState(() => _built.removeLast());
  }

  Future<void> _check() async {
    // Guard against a second tap while the feedback sheet is closing; without
    // it a stray tap could consume the next round before it is dealt.
    if (_checked) return;
    final s = sentences[_index];
    final answer =
        (s['answer'] as List?)?.map((e) => '$e').toList() ??
        (s['words'] as List?)?.map((e) => '$e').toList() ??
        const <String>[];
    final built = _built.map((i) => _tiles[i]).join(' ');
    final wanted = answer.join(' ');
    final ok = built.trim().toLowerCase() == wanted.trim().toLowerCase();

    if (ok) {
      widget.session.hit();
      _hits++;
    } else {
      widget.session.miss();
    }
    final skill = '${s['skill'] ?? 'sentence_meaning'}';
    if (!widget.session.skills.contains(skill)) {
      widget.session.skills.add(skill);
    }

    setState(() => _checked = true);
    await showGameFeedback(
      context,
      correct: ok,
      title: ok ? 'A perfect sentence!' : 'Sentence recorded',
      explanation: ok
          ? '${s['explanation'] ?? s['meaning'] ?? ''}'
          : [
              'Your sentence: $built',
              'Correct sentence: $wanted',
              '${s['explanation'] ?? s['meaning'] ?? ''}',
            ].where((s) => s.isNotEmpty).join('\n\n'),
      buttonLabel: 'Continue',
    );
    if (!mounted) return;
    // Single attempt: record outcome and proceed (no retry to rebuild for score).
    if (_index + 1 >= sentences.length) {
      setState(() {
        _questionMode = questions.isNotEmpty;
        _index = 0;
      });
      if (questions.isEmpty) {
        setState(() => _done = true);
        widget.onComplete();
      } else {
        _deal();
      }
      return;
    }
    setState(() => _index++);
    _deal();
  }

  void _hint() {
    if (_hintsLeft <= 0) return;
    setState(() => _hintsLeft--);
    widget.session.useHint();
    if (_questionMode && questions.isNotEmpty && _index < questions.length) {
      final q = questions[_index];
      showGameFeedback(
        context,
        correct: false,
        title: 'Hint',
        explanation:
            '${q['prompt'] ?? 'Reread the story.'} Look for the words in the '
            'question and reread that part.',
        buttonLabel: 'Keep trying',
      );
      return;
    }
    final s = _index < sentences.length ? sentences[_index] : null;
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation: s == null
          ? 'Think about the order of the words.'
          : 'The sentence means: ${s['meaning'] ?? ''}',
      buttonLabel: 'Keep trying',
    );
  }

  Future<void> _answerQuestion(int i) async {
    final q = questions[_index];
    final opts = _options(q);
    final ok = i == opts.correctIndex;
    if (ok) {
      widget.session.hit();
    } else {
      widget.session.miss();
    }
    final selectedText = i >= 0 && i < opts.options.length
        ? opts.options[i]
        : '';
    final correctText =
        opts.correctIndex >= 0 && opts.correctIndex < opts.options.length
        ? opts.options[opts.correctIndex]
        : '';
    await showGameFeedback(
      context,
      correct: ok,
      title: ok ? 'Correct!' : 'Not quite',
      explanation: ok
          ? '${q['explanation'] ?? ''}'
          : [
              if (selectedText.isNotEmpty) 'Your answer: $selectedText',
              if (correctText.isNotEmpty) 'Correct answer: $correctText',
              '${q['explanation'] ?? ''}',
            ].where((s) => s.isNotEmpty).join('\n\n'),
      buttonLabel: 'Continue',
    );
    if (!mounted) return;
    // Single attempt: proceed after correct or incorrect.
    if (_index + 1 >= questions.length) {
      setState(() => _done = true);
      widget.onComplete();
    } else {
      setState(() => _index++);
    }
  }

  ShuffledOptions _options(Map<String, dynamic> q) {
    return _qOpts.putIfAbsent(_index, () {
      final raw =
          (q['choices'] as List?)?.map((e) => '$e').toList() ??
          const <String>[];
      return shuffleAnswerOptions(
        options: raw,
        answerIndex: q['answer'] as int? ?? 0,
        random: Random(_attemptSeed ^ (_index + 1) * 12007 ^ q.hashCode),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.session.definition;
    return GameShell(
      def: def,
      session: widget.session,
      round: _index,
      totalRounds: _questionMode ? questions.length : sentences.length,
      hintsLeft: _hintsLeft,
      hintLabel: 'Hint',
      onHintPressed: _hint,
      onExit: widget.onExit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.block['title'] ?? 'Tap to Make a Sentence'}',
            style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.sm),
          Text(
            '${widget.block['intro'] ?? 'Tap the word tiles in order to make the sentence.'}',
            style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkMuted),
          ),
          const SizedBox(height: QTalesSpace.md),
          if (_done)
            StorybookCard(
              color: QTalesColors.successSoft,
              child: Text(
                'You made $_hits correct sentences.',
                style: QTalesType.body.copyWith(color: QTalesColors.greenInk),
              ),
            )
          else if (_questionMode && _index < questions.length) ...[
            Text(
              '${questions[_index]['prompt'] ?? ''}',
              style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
            ),
            const SizedBox(height: QTalesSpace.md),
            for (var i = 0; i < _options(questions[_index]).options.length; i++)
              optionCard(
                _options(questions[_index]).options[i],
                onTap: () => _answerQuestion(i),
                letter: i,
              ),
          ] else if (_index < sentences.length) ...[
            Text(
              _built.isEmpty
                  ? 'Tap the word tiles to build the sentence.'
                  : 'Your sentence',
              style: QTalesType.bodySmall.copyWith(
                color: QTalesColors.inkMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: QTalesSpace.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _tiles.length; i++)
                  _tile(_tiles[i], i, _built.contains(i)),
              ],
            ),
            const SizedBox(height: QTalesSpace.md),
            _slots(),
            const SizedBox(height: QTalesSpace.sm),
            Text(
              '${sentences[_index]['meaning'] ?? ''}',
              style: QTalesType.body.copyWith(
                color: QTalesColors.inkSoft,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: QTalesSpace.md),
            Row(
              children: [
                TextButton(
                  onPressed: _built.isEmpty ? null : _undo,
                  child: const Text('Undo'),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _built.isEmpty ? null : _check,
                  icon: const Icon(Icons.check_rounded, size: 20),
                  label: const Text('Check Sentence'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Numbered answer slots, as in the reference: one box per word in the
  /// sentence, under the word tiles, filled left to right as they are tapped.
  Widget _slots() {
    final s = sentences[_index];
    final answer =
        (s['answer'] as List?) ?? (s['words'] as List?) ?? const <Object?>[];
    final count = answer.isEmpty ? _built.length : answer.length;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [for (var i = 0; i < count; i++) _slot(i)],
    );
  }

  Widget _slot(int index) {
    final filled = index < _built.length;
    final word = filled ? _tiles[_built[index]] : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 62,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? QTalesColors.goldSoft : Colors.white,
            borderRadius: BorderRadius.circular(QTalesRadius.sm),
            border: Border.all(
              color: filled ? QTalesColors.goldDeep : QTalesColors.warmBorder,
              width: 1.4,
            ),
          ),
          child: Text(
            word ?? '',
            style: QTalesType.label.copyWith(
              fontSize: 13,
              color: QTalesColors.inkStrong,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '${index + 1}',
          style: QTalesType.caption.copyWith(
            fontSize: 10.5,
            color: QTalesColors.inkMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _tile(String word, int index, bool used) {
    return InkWell(
      onTap: () => _tapTile(index),
      borderRadius: BorderRadius.circular(QTalesRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: used ? QTalesColors.parchment : QTalesColors.card,
          borderRadius: BorderRadius.circular(QTalesRadius.md),
          border: Border.all(
            color: used ? QTalesColors.border : QTalesColors.teal,
            width: 1.4,
          ),
        ),
        child: Text(
          word,
          style: QTalesType.body.copyWith(
            color: used ? QTalesColors.inkMuted : QTalesColors.inkStrong,
          ),
        ),
      ),
    );
  }
}
