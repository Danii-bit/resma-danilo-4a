import 'dart:math';

import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'answer_shuffle.dart';
import 'game_shell.dart';
import '../services/game_session.dart';

/// Grow the Word Garden - session 5's PLAY game.
///
/// Every correct answer grows one more plant in the garden, so the garden at
/// the end of the game is a picture of how the learner actually did. A wrong
/// answer grows nothing: the learner is encouraged and the plant waits.
class WordGardenGame extends StatefulWidget {
  final Map<String, dynamic> block;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const WordGardenGame({
    super.key,
    required this.block,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  @override
  State<WordGardenGame> createState() => _WordGardenGameState();
}

class _WordGardenGameState extends State<WordGardenGame> {
  late final List<Map<String, dynamic>> items;
  late final List<Map<String, dynamic>> questions;
  late final int _attemptSeed;

  /// How many plants have grown, and what is growing in each plot.
  final List<String> _grown = [];

  int _index = 0;
  int _hintsLeft = 3;
  int _hits = 0;
  bool _done = false;

  bool _questionMode = false;
  final Map<String, ShuffledOptions> _qOpts = {};

  @override
  void initState() {
    super.initState();
    items = _list(widget.block['items']);
    questions = _list(widget.block['questions']);
    _attemptSeed = DateTime.now().microsecondsSinceEpoch ^ items.length * 7919;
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
    final item = items.isEmpty
        ? null
        : items[_index.clamp(0, items.length - 1)];
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation: item == null
          ? 'Think about the word in the sentence.'
          : 'Look for the word in the sentence: ${item['clue'] ?? item['word']}',
      buttonLabel: 'Keep growing',
    );
  }

  Future<void> _answer(int i) async {
    final item = items[_index];
    final opts = _options(item);
    final ok = i == opts.correctIndex;
    if (ok) {
      widget.session.hit();
      _hits++;
    } else {
      widget.session.miss();
    }
    final skill = '${item['skill'] ?? 'vocabulary'}';
    if (!widget.session.skills.contains(skill)) {
      widget.session.skills.add(skill);
    }

    setState(() {
      if (ok) _grown.add('${item['plant'] ?? item['word']}');
    });

    final selectedText = i >= 0 && i < opts.options.length ? opts.options[i] : '';
    final correctText = opts.correctIndex >= 0 && opts.correctIndex < opts.options.length ? opts.options[opts.correctIndex] : '';
    await showGameFeedback(
      context,
      correct: ok,
      title: ok ? 'Your plant grew!' : 'Answer recorded',
      explanation: ok
          ? '${item['explanation'] ?? ''}'
          : [
              'Your answer: $selectedText',
              'Correct answer: $correctText',
              '${item['explanation'] ?? ''}',
              'Nothing grew for this answer, but you can continue.',
            ].where((s) => s.isNotEmpty).join('\n\n'),
      buttonLabel: 'Continue',
    );
    if (!mounted) return;
    // Single attempt: proceed after correct or incorrect.
    if (_index + 1 >= items.length) {
      setState(() {
        _questionMode = questions.isNotEmpty;
        _index = 0;
      });
      if (questions.isEmpty) {
        setState(() => _done = true);
        widget.onComplete();
      }
      return;
    }
    setState(() => _index++);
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
    final selectedText = i >= 0 && i < opts.options.length ? opts.options[i] : '';
    final correctText = opts.correctIndex >= 0 && opts.correctIndex < opts.options.length ? opts.options[opts.correctIndex] : '';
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
    final key = '${_questionMode ? 'q' : 'i'}:$_index';
    return _qOpts.putIfAbsent(key, () {
      final raw =
          (q['choices'] as List?)?.map((e) => '$e').toList() ?? const <String>[];
      return shuffleAnswerOptions(
        options: raw,
        answerIndex: q['answer'] as int? ?? 0,
        random: Random(_attemptSeed ^ key.hashCode ^ (_index + 1) * 10007),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.session.definition;
    final plots = items.isEmpty ? 4 : items.length;
    return GameShell(
      def: def,
      session: widget.session,
      round: _index,
      totalRounds: _questionMode ? questions.length : plots,
      hintsLeft: _hintsLeft,
      hintLabel: 'Hint',
      onHintPressed: _hint,
      onExit: widget.onExit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.block['title'] ?? 'Grow the Word Garden'}',
            style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.sm),
          Text(
            '${widget.block['intro'] ?? ''}',
            style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkMuted),
          ),
          const SizedBox(height: QTalesSpace.md),
          _garden(plots),
          const SizedBox(height: QTalesSpace.md),
          StorybookProgressRail(
            value: plots == 0 ? 0 : _grown.length / plots,
            height: 9,
            color: QTalesColors.leaf,
          ),
          const SizedBox(height: QTalesSpace.md),
          if (_done)
            StorybookCard(
              color: QTalesColors.successSoft,
              child: Text(
                'Your garden grew ${_grown.length} plants and you answered '
                '$_hits questions well. Every plant grew because you earned '
                'it.',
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
          ] else if (!_questionMode && _index < items.length) ...[
            Text(
              '${items[_index]['prompt'] ?? ''}',
              style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
            ),
            if ('${items[_index]['clue'] ?? ''}'.isNotEmpty) ...[
              const SizedBox(height: QTalesSpace.sm),
              Text(
                '${items[_index]['clue']}',
                style: QTalesType.body.copyWith(
                  color: QTalesColors.inkSoft,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: QTalesSpace.md),
            for (var i = 0; i < _options(items[_index]).options.length; i++)
              optionCard(
                _options(items[_index]).options[i],
                onTap: () => _answer(i),
                letter: i,
              ),
          ],
        ],
      ),
    );
  }

  Widget _garden(int plots) {
    return StorybookCard(
      color: QTalesColors.successSoft,
      padding: const EdgeInsets.all(QTalesSpace.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [for (var i = 0; i < plots; i++) _plot(i)],
      ),
    );
  }

  Widget _plot(int index) {
    final grown = index < _grown.length;
    return Column(
      children: [
        SizedBox(
          height: 58,
          child: grown
              ? _Plant(label: _grown[index])
              : const Icon(
                  Icons.spa_outlined,
                  color: QTalesColors.inkMuted,
                  size: 28,
                ),
        ),
        const SizedBox(height: 4),
        Text(
          grown ? 'grown' : 'seed',
          style: QTalesType.caption.copyWith(color: QTalesColors.inkMuted),
        ),
      ],
    );
  }
}

/// A small painted plant, so the garden grows something the child can see.
class _Plant extends StatelessWidget {
  final String label;
  const _Plant({required this.label});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Container(
        width: 16,
        height: 12,
        decoration: BoxDecoration(
          color: QTalesColors.soil,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      Container(width: 3, height: 16, color: QTalesColors.leaf),
      Container(
        width: 26,
        height: 20,
        decoration: const BoxDecoration(
          color: QTalesColors.leaf,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.eco_rounded,
          size: 14,
          color: QTalesColors.successSoft,
        ),
      ),
    ],
  );
}
