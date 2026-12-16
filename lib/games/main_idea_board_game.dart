import 'dart:math';

import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'answer_shuffle.dart';
import 'game_shell.dart';
import '../services/game_session.dart';

/// Build the Main Idea - session 1's PLAY game.
///
/// The learner builds the main idea on a board: first the central idea is
/// chosen and placed on the board, then the detail that supports it is
/// attached, and the rest of the story questions are answered. The board
/// keeps what has been built, so the pupil can see the idea and its support
/// side by side at the end.
///
/// The five scored steps are the five questions of the session document: the
/// main idea, the supporting detail, and then the three checks.
class MainIdeaBoardGame extends StatefulWidget {
  final Map<String, dynamic> block;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const MainIdeaBoardGame({
    super.key,
    required this.block,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  @override
  State<MainIdeaBoardGame> createState() => _MainIdeaBoardGameState();
}

class _MainIdeaBoardGameState extends State<MainIdeaBoardGame> {
  late final List<Map<String, dynamic>> ideas;
  late final List<Map<String, dynamic>> details;
  late final List<Map<String, dynamic>> questions;
  late final int _attemptSeed;

  String? _ideaOnBoard;
  String? _detailOnBoard;
  final Set<String> _wrong = {};

  int _step = 0; // 0 = ideas, 1 = details, 2+ = questions
  int _hintsLeft = 3;
  int _questionIndex = 0;
  bool _asking = false;
  bool _done = false;
  final Map<int, ShuffledOptions> _qOpts = {};

  @override
  void initState() {
    super.initState();
    ideas = _list(widget.block['ideas']);
    details = _list(widget.block['details']);
    questions = _list(widget.block['questions']);
    _attemptSeed = widget.session.definition.id.hashCode ^
        DateTime.now().microsecondsSinceEpoch ^
        questions.length * 1009;
  }

  List<Map<String, dynamic>> _list(Object? value) {
    if (value is! List) return const [];
    return value
        .map(
          (e) => Map<String, dynamic>.from(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  int get _totalSteps => 2 + questions.length;

  void _hint() {
    if (_hintsLeft <= 0) return;
    setState(() => _hintsLeft--);
    widget.session.useHint();
    String text;
    if (_step == 0) {
      text =
          'The main idea is what the whole story is mostly about. Reread the '
          'last paragraph.';
    } else if (_step == 1) {
      text =
          'A supporting detail is one of the tasks in the story. Read the '
          'middle paragraph again.';
    } else {
      final q = questions[_questionIndex];
      text =
          '${q['prompt'] ?? ''} Reread the story and look for the words in '
          'the question.';
    }
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation: text,
      buttonLabel: 'Keep trying',
    );
  }

  Future<void> _chooseIdea(Map<String, dynamic> idea) async {
    final ok = idea['correct'] == true;
    if (ok) {
      widget.session.hit();
    } else {
      widget.session.miss();
    }
    if (!widget.session.skills.contains('main_idea')) {
      widget.session.skills.add('main_idea');
    }
    final correctIdea = ideas.where((e) => e['correct'] == true).map((e) => '${e['text']}').firstOrNull;
    // Single attempt: record outcome and proceed. On wrong, reveal correct idea on board as feedback reference.
    setState(() {
      _ideaOnBoard = ok ? '${idea['text']}' : (correctIdea ?? '${idea['text']}');
      _step = 1;
      _wrong.add('${idea['id']}');
    });
    await showGameFeedback(
      context,
      correct: ok,
      title: ok ? 'That is the main idea!' : 'Not the main idea',
      explanation: ok
          ? 'The main idea goes on the board. Now find the detail that supports it.'
          : [
              'Your answer: ${idea['text']}',
              if (correctIdea != null) 'Correct main idea: $correctIdea',
              'The correct main idea is shown on the board. Continue to the next step.',
            ].join('\n\n'),
      buttonLabel: 'Continue',
    );
  }

  Future<void> _chooseDetail(Map<String, dynamic> detail) async {
    final ok = detail['correct'] == true;
    if (ok) {
      widget.session.hit();
    } else {
      widget.session.miss();
    }
    if (!widget.session.skills.contains('detail')) {
      widget.session.skills.add('detail');
    }
    final correctDetail = details.where((e) => e['correct'] == true).map((e) => '${e['text']}').firstOrNull;
    // Single attempt: record outcome and proceed. On wrong, reveal correct detail as feedback reference.
    setState(() {
      _detailOnBoard = ok ? '${detail['text']}' : (correctDetail ?? '${detail['text']}');
      _step = 2;
      _asking = true;
      _wrong.add('${detail['id']}');
    });
    await showGameFeedback(
      context,
      correct: ok,
      title: ok ? 'The detail fits!' : 'That detail does not fit',
      explanation: ok
          ? 'The supporting detail is now on the board with the main idea.'
          : [
              'Your answer: ${detail['text']}',
              if (correctDetail != null) 'Correct detail: $correctDetail',
              'The correct detail is shown on the board. Continue to the questions.',
            ].join('\n\n'),
      buttonLabel: 'Continue',
    );
  }

  Future<void> _answerQuestion(int i) async {
    final q = questions[_questionIndex];
    final opts = _options(q);
    final ok = i == opts.correctIndex;
    if (ok) {
      widget.session.hit();
    } else {
      widget.session.miss();
    }
    final skill = '${q['skill'] ?? 'main_idea'}';
    if (!widget.session.skills.contains(skill)) {
      widget.session.skills.add(skill);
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
    if (_questionIndex + 1 >= questions.length) {
      setState(() {
        _done = true;
        _asking = false;
      });
      widget.onComplete();
    } else {
      setState(() {
        _questionIndex++;
        _asking = true;
      });
    }
  }

  ShuffledOptions _options(Map<String, dynamic> q) {
    return _qOpts.putIfAbsent(_questionIndex, () {
      final raw =
          (q['choices'] as List?)?.map((e) => '$e').toList() ?? const <String>[];
      return shuffleAnswerOptions(
        options: raw,
        answerIndex: q['answer'] as int? ?? 0,
        random: Random(_attemptSeed ^ (_questionIndex + 1) * 10007 ^ q.hashCode),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.session.definition;
    return GameShell(
      def: def,
      session: widget.session,
      round: _step.clamp(0, _totalSteps - 1),
      totalRounds: _totalSteps,
      hintsLeft: _hintsLeft,
      hintLabel: 'Hint',
      onHintPressed: _hint,
      onExit: widget.onExit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.block['title'] ?? 'Build the Main Idea'}',
            style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.sm),
          Text(
            '${widget.block['intro'] ?? ''}',
            style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkMuted),
          ),
          const SizedBox(height: QTalesSpace.md),
          _board(),
          const SizedBox(height: QTalesSpace.md),
          if (_step == 0) _ideaChoices(),
          if (_step == 1) _detailChoices(),
          if (_step >= 2 && _asking && _questionIndex < questions.length) ...[
            const Divider(),
            const SizedBox(height: QTalesSpace.md),
            Text(
              '${questions[_questionIndex]['prompt'] ?? ''}',
              style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
            ),
            const SizedBox(height: QTalesSpace.md),
            for (
              var i = 0;
              i < _options(questions[_questionIndex]).options.length;
              i++
            )
              optionCard(
                _options(questions[_questionIndex]).options[i],
                onTap: () => _answerQuestion(i),
                letter: i,
              ),
          ],
          if (_done) ...[
            const SizedBox(height: QTalesSpace.md),
            StorybookCard(
              color: QTalesColors.successSoft,
              child: Text(
                'Your main idea board is finished. The main idea and the '
                'detail that supports it are on the board together.',
                style: QTalesType.body.copyWith(color: QTalesColors.greenInk),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _board() {
    return StorybookCard(
      color: QTalesColors.cream,
      padding: const EdgeInsets.all(QTalesSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.block['board_label'] ?? 'Build the Main Idea'}',
            style: QTalesType.label.copyWith(
              color: QTalesColors.tealDeep,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: QTalesSpace.sm),
          if (_ideaOnBoard == null)
            Text(
              'The central idea will go here.',
              style: QTalesType.body.copyWith(color: QTalesColors.inkMuted),
            )
          else
            _boardPiece(_ideaOnBoard!, Icons.lightbulb_rounded, true),
          if (_detailOnBoard != null) ...[
            const SizedBox(height: QTalesSpace.sm),
            _boardPiece(_detailOnBoard!, Icons.notes_rounded, false),
          ],
        ],
      ),
    );
  }

  Widget _boardPiece(String text, IconData icon, bool isIdea) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: QTalesColors.card,
        borderRadius: BorderRadius.circular(QTalesRadius.md),
        border: Border.all(
          color: isIdea ? QTalesColors.goldDeep : QTalesColors.teal,
          width: 1.6,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: QTalesColors.tealDeep),
          const SizedBox(width: QTalesSpace.sm),
          Expanded(
            child: Text(
              text,
              style: QTalesType.body.copyWith(
                color: QTalesColors.inkStrong,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ideaChoices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose the best main idea.',
          style: QTalesType.body.copyWith(
            color: QTalesColors.inkStrong,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: QTalesSpace.sm),
        for (final idea in ideas)
          optionCard(
            '${idea['text']}',
            onTap: _wrong.contains('${idea['id']}')
                ? null
                : () => _chooseIdea(idea),
            letter: ideas.indexOf(idea),
          ),
      ],
    );
  }

  Widget _detailChoices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Which detail supports the main idea?',
          style: QTalesType.body.copyWith(
            color: QTalesColors.inkStrong,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: QTalesSpace.sm),
        for (final detail in details)
          optionCard(
            '${detail['text']}',
            onTap: _wrong.contains('${detail['id']}')
                ? null
                : () => _chooseDetail(detail),
            letter: details.indexOf(detail),
          ),
      ],
    );
  }
}
