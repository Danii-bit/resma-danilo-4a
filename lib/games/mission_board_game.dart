import 'dart:math';

import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'answer_shuffle.dart';
import 'game_shell.dart';
import '../services/game_session.dart';

/// Barangay Mission Board - session 7's PLAY game.
///
/// A board of community tasks. The learner taps the person on a task card and
/// then the action that belongs to them. A correct pairing is stamped on the
/// card and the task is finished; a wrong one is sent back with an
/// explanation.
class MissionBoardGame extends StatefulWidget {
  final Map<String, dynamic> block;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const MissionBoardGame({
    super.key,
    required this.block,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  @override
  State<MissionBoardGame> createState() => _MissionBoardGameState();
}

class _MissionBoardGameState extends State<MissionBoardGame> {
  late final List<Map<String, dynamic>> missions;
  late final List<Map<String, dynamic>> questions;
  late final int _attemptSeed;

  final Set<String> _done = {};
  String? _person;
  int _index = 0;
  int _hintsLeft = 3;
  int _hits = 0;
  bool _doneAll = false;
  bool _questionMode = false;
  final Map<int, ShuffledOptions> _qOpts = {};

  @override
  void initState() {
    super.initState();
    missions = _list(widget.block['missions']);
    questions = _list(widget.block['questions']);
    _attemptSeed = DateTime.now().microsecondsSinceEpoch ^ questions.length * 9973;
    // A session whose mission board is made of questions (session 7 in the
    // client's document) opens directly on the first mission question. The
    // person-and-action board remains available for content that supplies
    // missions, so older and synthetic decks keep working.
    _questionMode = missions.isEmpty && questions.isNotEmpty;
  }

  List<Map<String, dynamic>> _list(Object? value) {
    if (value is! List) return const [];
    return value
        .map(
          (e) => Map<String, dynamic>.from(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  void _tapPerson(Map<String, dynamic> mission) {
    final id = '${mission['id']}';
    if (_done.contains(id)) return;
    setState(() => _person = _person == id ? null : id);
  }

  Future<void> _tapAction(Map<String, dynamic> mission, int actionIndex) async {
    final id = '${mission['id']}';
    if (_done.contains(id)) return;
    final answer = mission['answer'] as int? ?? 0;
    final actions = (mission['actions'] as List?)?.map((e) => '$e').toList() ?? const <String>[];
    final ok = actionIndex == answer;
    if (ok) {
      widget.session.hit();
      _hits++;
    } else {
      widget.session.miss();
    }
    final skill = '${mission['skill'] ?? 'detail'}';
    if (!widget.session.skills.contains(skill)) {
      widget.session.skills.add(skill);
    }
    // Single attempt: record outcome and mark task answered (proceed), do not require retry.
    setState(() {
      _done.add(id);
      _person = null;
    });
    final selectedText = actionIndex >= 0 && actionIndex < actions.length ? actions[actionIndex] : '';
    final correctText = answer >= 0 && answer < actions.length ? actions[answer] : '';
    await showGameFeedback(
      context,
      correct: ok,
      title: ok ? 'Task complete!' : 'Task recorded',
      explanation: ok
          ? '${mission['explanation'] ?? ''}'
          : [
              if (selectedText.isNotEmpty) 'Your answer: $selectedText',
              if (correctText.isNotEmpty) 'Correct answer: $correctText',
              '${mission['explanation'] ?? ''}',
            ].where((s) => s.isNotEmpty).join('\n\n'),
      buttonLabel: 'Continue',
    );
    if (!mounted) return;
    if (_done.length >= missions.length) {
      setState(() {
        _questionMode = questions.isNotEmpty;
        _index = 0;
      });
      if (questions.isEmpty) {
        setState(() => _doneAll = true);
        widget.onComplete();
      }
    }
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
            '${q['prompt'] ?? 'Read the story again.'} Look for the words in '
            'the question and reread that part of the story.',
        buttonLabel: 'Keep working',
      );
      return;
    }
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation:
          'Read the story again. Who is the one doing the helping in that '
          'part?',
      buttonLabel: 'Keep working',
    );
  }

  Future<void> _answerQuestion(int i) async {
    final q = questions[_index];
    // The options are shuffled before display, so the tapped position is
    // compared with the correct position in that same shuffled list.
    final opts = _options(q);
    final ok = i == opts.correctIndex;
    if (ok) {
      widget.session.hit();
      _hits++;
    } else {
      widget.session.miss();
    }
    final skill = '${q['skill'] ?? 'detail'}';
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
    // Single attempt: proceed after both correct and incorrect.
    if (_index + 1 >= questions.length) {
      setState(() => _doneAll = true);
      widget.onComplete();
    } else {
      setState(() => _index++);
    }
  }

  ShuffledOptions _options(Map<String, dynamic> q) {
    return _qOpts.putIfAbsent(_index, () {
      final raw =
          (q['choices'] as List?)?.map((e) => '$e').toList() ?? const <String>[];
      return shuffleAnswerOptions(
        options: raw,
        answerIndex: q['answer'] as int? ?? 0,
        random: Random(_attemptSeed ^ (_index + 1) * 10007 ^ q.hashCode),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.session.definition;
    return GameShell(
      def: def,
      session: widget.session,
      subtitle: _questionMode
          ? 'Answer each mission question from the story'
          : null,
      round: _questionMode ? _index : 0,
      totalRounds: _questionMode
          ? (questions.isEmpty ? 1 : questions.length)
          : (missions.isEmpty ? 1 : missions.length),
      hintsLeft: _hintsLeft,
      hintLabel: 'Hint',
      onHintPressed: _hint,
      onExit: widget.onExit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.block['title'] ?? 'Barangay Mission Board'}',
            style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.sm),
          Text(
            '${widget.block['intro'] ?? 'Tap a person, then tap the action that belongs to them.'}',
            style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkMuted),
          ),
          const SizedBox(height: QTalesSpace.md),
          if (_doneAll)
            StorybookCard(
              color: QTalesColors.successSoft,
              child: Text(
                'Every task on the board is complete. That is $_hits correct '
                'answers.',
                style: QTalesType.body.copyWith(color: QTalesColors.greenInk),
              ),
            )
          else if (_questionMode && _index < questions.length) ...[
            if ('${questions[_index]['mission'] ?? ''}'.isNotEmpty) ...[
              Text(
                '${questions[_index]['mission']}',
                style: QTalesType.overline.copyWith(
                  color: QTalesColors.primary,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: QTalesSpace.sm),
            ],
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
          ] else ...[
            Text(
              'Tasks finished: ${_done.length} of ${missions.length}',
              style: QTalesType.body.copyWith(
                color: QTalesColors.inkStrong,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: QTalesSpace.sm),
            StorybookProgressRail(
              value: missions.isEmpty ? 0 : _done.length / missions.length,
              height: 9,
              color: QTalesColors.leaf,
            ),
            const SizedBox(height: QTalesSpace.md),
            for (final mission in missions) _task(mission),
          ],
        ],
      ),
    );
  }

  Widget _task(Map<String, dynamic> mission) {
    final id = '${mission['id']}';
    final finished = _done.contains(id);
    final selected = _person == id;
    final actions =
        (mission['actions'] as List?)?.map((e) => '$e').toList() ??
        const <String>[];
    return Padding(
      padding: const EdgeInsets.only(bottom: QTalesSpace.md),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: finished
              ? QTalesColors.successSoft
              : selected
              ? QTalesColors.goldSoft
              : QTalesColors.card,
          borderRadius: BorderRadius.circular(QTalesRadius.md),
          border: Border.all(
            color: finished
                ? QTalesColors.success
                : selected
                ? QTalesColors.goldDeep
                : QTalesColors.border,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  finished ? Icons.verified_rounded : Icons.groups_rounded,
                  size: 20,
                  color: finished ? QTalesColors.greenInk : QTalesColors.teal,
                ),
                const SizedBox(width: QTalesSpace.sm),
                Expanded(
                  child: Text(
                    '${mission['task'] ?? mission['person']}',
                    style: QTalesType.bodySmall.copyWith(
                      color: QTalesColors.inkStrong,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: QTalesSpace.sm),
            InkWell(
              onTap: finished ? null : () => _tapPerson(mission),
              borderRadius: BorderRadius.circular(QTalesRadius.sm),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: QTalesColors.cream,
                  borderRadius: BorderRadius.circular(QTalesRadius.sm),
                  border: Border.all(color: QTalesColors.border, width: 1.2),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: QTalesColors.tealDeep,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${mission['person']}',
                        style: QTalesType.bodySmall.copyWith(
                          color: QTalesColors.inkStrong,
                        ),
                      ),
                    ),
                    Text(
                      selected ? 'chosen' : 'tap',
                      style: QTalesType.caption.copyWith(
                        color: QTalesColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: QTalesSpace.sm),
            for (var i = 0; i < actions.length; i++)
              optionCard(
                actions[i],
                onTap: finished || !selected
                    ? null
                    : () => _tapAction(mission, i),
                letter: i,
              ),
            if (finished && '${mission['detail'] ?? ''}'.isNotEmpty)
              Text(
                '${mission['detail']}',
                style: QTalesType.caption.copyWith(
                  color: QTalesColors.greenInk,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
