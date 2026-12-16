import 'dart:math';

import 'package:flutter/material.dart';

import '../games/answer_shuffle.dart';
import '../games/game_shell.dart';
import '../games/session_game.dart';
import '../ui/art/storybook_scenes.dart';
import '../ui/art/story_art.dart';
import '../ui/design/q_tales_tokens.dart';
import '../ui/design/reference_widgets.dart';
import '../ui/design/storybook_widgets.dart';
import '../models/app_models.dart';
import '../services/sound_service.dart';
import '../state/learning_state.dart';
import '../ui/learner_switch.dart';
import '../ui/partner_turn_bar.dart';
import '../ui/storybook_page.dart';

/// The challenge step of the journey.
///
/// One question at a time, with tactile answer cards and an immediate, kind
/// piece of feedback. The scoring rules are untouched.
class ActivityHostScreen extends StatefulWidget {
  final LearningState state;
  const ActivityHostScreen({super.key, required this.state});

  @override
  State<ActivityHostScreen> createState() => _ActivityHostScreenState();
}

class _ActivityHostScreenState extends State<ActivityHostScreen> {
  late int storyId;
  int index = 0;
  List<ResultAttempt> results = [];
  final List<String> _order = [];

  /// The display order of the ordering tiles. The authored [ActivityData.items]
  /// list stays the correct answer order; this list only decides what the
  /// learner sees, so an ordering task is not already solved on screen.
  String? _tileKey;
  List<String> _tiles = const [];
  bool practice = false;

  /// The answer chosen for each match, by the statement it belongs to.
  final Map<String, int> _matchAnswers = {};
  /// Shuffled option orders for each match pair in the current attempt.
  final Map<String, ShuffledOptions> _matchOptionShuffles = {};

  /// The learner who is doing this activity. It is captured when the screen
  /// opens, so switching learners halfway through cannot send the work to
  /// the wrong child.
  String _learnerId = '';

  /// The answer options for this question, shuffled once.
  ShuffledOptions? _shuffled;

  bool _argsLoaded = false;
  bool _submitting = false;
  int _attemptSeed = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsLoaded) return;
    _argsLoaded = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      storyId = (args['story_id'] as int?) ?? 1;
      index = (args['index'] as int?) ?? 0;
      final raw = args['results'];
      if (raw is List) {
        results = raw
            .map(
              (e) =>
                  ResultAttempt.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
      }
      // A practice walk never becomes an official assessment, even if it was
      // opened from a stale or crafted route. A mid-walk entry that carries no
      // prior results can never be the official walk, which always begins at
      // the first activity.
      practice = args['practice'] == true || (index > 0 && results.isEmpty);
      _attemptSeed = (args['attempt_seed'] as int?) ?? 0;
    }
    if (_attemptSeed == 0) {
      _attemptSeed = DateTime.now().microsecondsSinceEpoch ^ (storyId * 1009) ^ (index * 9176);
    }
    _learnerId = widget.state.resolveLearner();
    _shuffled = null;
  }

  bool _compact(BuildContext context) {
    final media = MediaQuery.of(context);
    return media.size.width < 380 || media.textScaler.scale(1) > 1.15;
  }

  /// The options for the current question, shuffled so the right answer is
  /// not always in the same place.
  ShuffledOptions get _options {
    final cached = _shuffled;
    if (cached != null) return cached;
    final act = _activity;
    if (act == null) {
      return _shuffled = const ShuffledOptions(options: [], correctIndex: -1);
    }
    return _shuffled = shuffleAnswerOptions(
      options: act.choices,
      answerIndex: act.answer,
      random: Random(_attemptSeed ^ index * 131 ^ act.id.hashCode),
    );
  }

  ActivityData? get _activity {
    final s = widget.state.story(storyId);
    if (s == null) return null;
    if (index >= s.activities.length) return null;
    return s.activities[index];
  }

  bool _isCorrectOrder(ActivityData act) {
    if (_order.length != act.items.length) return false;
    for (var i = 0; i < act.items.length; i++) {
      if (_order[i] != act.items[i]) return false;
    }
    return true;
  }

  void _nextActivity() {
    // Practice never affects the official assessment: it does not record a
    // story attempt, change the best score, mark the story complete, or unlock
    // the next story. It simply finishes and returns to the games hub.
    if (practice) {
      _finishPractice();
      return;
    }
    final s = widget.state.story(storyId);
    if (s == null) return;
    if (index + 1 < s.activities.length) {
      setState(() => index++);
      _matchAnswers.clear();
      _matchOptionShuffles.clear();
      _order.clear();
      Navigator.pushReplacementNamed(
        context,
        '/activity',
        arguments: {
          'story_id': storyId,
          'index': index,
          'results': results.map((e) => e.toJson()).toList(),
          'attempt_seed': _attemptSeed,
        },
      );
    } else {
      final summary = widget.state.recordAttempt(storyId, results, _learnerId);
      if (!mounted) return;
      final gid = SessionGame.designatedGame(storyId);
      final playable = s.contentReady && s.hasGameContent(gid);
      if (playable) {
        Navigator.pushReplacementNamed(
          context,
          '/game',
          arguments: {
            'game_id': gid,
            'story_id': storyId,
            'after_journey': summary,
          },
        );
      } else {
        Navigator.pushReplacementNamed(
          context,
          '/result',
          arguments: {'story_id': storyId, 'summary': summary},
        );
      }
    }
  }

  void _finishPractice() {
    if (!mounted) return;
    showStorybookDialog<void>(
      context: context,
      icon: Icons.celebration_rounded,
      accent: QTalesColors.teal,
      title: 'Practice complete',
      builder: (ctx) => Text(
        'Practice answers are saved for practice and do not change your story '
        'result or unlock the next story.',
        style: QTalesType.body.copyWith(color: QTalesColors.inkSoft),
      ),
      actions: [
        Builder(
          builder: (ctx) => FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Back to games'),
          ),
        ),
      ],
    ).then((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  void _answer(
    bool correct,
    ActivityData act, {
    String? selectedAnswer,
    String? correctAnswer,
    String? itemId,
  }) {
    if (_submitting) return;
    _submitting = true;
    if (correct) {
      SoundService.correct();
    } else {
      SoundService.incorrect();
    }
    final skill = act.skill.isEmpty ? act.type : act.skill;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final r = ResultAttempt(
      activityId: act.id,
      skill: skill,
      type: act.type,
      correct: correct,
      itemId: itemId,
      selectedAnswer: selectedAnswer,
      correctAnswer: correctAnswer,
      pointsEarned: correct ? 1 : 0,
      timestamp: now,
      learnerId: _learnerId,
    );
    final updated = [...results, r];

    // Saved on answer. Single attempt: recorded once, no score-increasing retry.
    widget.state.recordAnswer(
      storyId: storyId,
      activityId: act.id,
      skill: skill,
      type: act.type,
      correct: correct,
      studentId: _learnerId,
      itemId: itemId,
      selectedAnswer: selectedAnswer,
      correctAnswer: correctAnswer,
      pointsEarned: correct ? 1 : 0,
    );

    final explanation = act.explanation.isEmpty ? '' : act.explanation;
    final body = !correct && correctAnswer != null
        ? [
            if (selectedAnswer != null) 'Your answer: $selectedAnswer',
            'Correct answer: $correctAnswer',
            if (explanation.isNotEmpty) explanation,
          ].join('\n\n')
        : (explanation.isNotEmpty
              ? explanation
              : (correct ? 'That is the right answer.' : (correctAnswer != null ? 'Correct answer: $correctAnswer' : '')));

    showStorybookDialog<void>(
      context: context,
      icon: correct ? Icons.celebration_rounded : Icons.lightbulb_rounded,
      accent: correct ? QTalesColors.success : QTalesColors.goldDeep,
      title: correct ? 'Great Job!' : 'Not quite',
      builder: (ctx) => Text(
        body.isEmpty ? 'Continue to the next question.' : body,
        style: QTalesType.body.copyWith(color: QTalesColors.inkSoft),
      ),
      actions: [
        Builder(
          builder: (ctx) => FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Continue'),
          ),
        ),
      ],
    ).then((_) {
      if (!mounted) return;
      results = updated;
      _nextActivity();
    });
  }

  @override
  Widget build(BuildContext context) {
    final act = _activity;
    if (act == null) {
      final story = widget.state.story(storyId);
      final pending = story?.isAwaitingSource ?? false;
      final compactPending = _compact(context);
      return Scaffold(
        backgroundColor: QTalesColors.canvas,
        appBar: StorybookAppBar(
          title: 'Challenge',
          overline: 'TASKS',
          actions: [
            LearnerSwitch(state: widget.state, showLabel: !compactPending),
          ],
        ),
        body: ColoredBox(
          color: QTalesColors.paper,
          child: Center(
            child: StorybookEmptyState(
              icon: pending
                  ? Icons.hourglass_top_rounded
                  : Icons.task_alt_rounded,
              title: pending
                  ? 'This session is not ready yet'
                  : 'No challenges here',
              message: pending
                  ? (story!.contentNote.isEmpty
                        ? 'The practice activities have not been supplied yet.'
                        : story.contentNote)
                  : 'This story has no activities yet.',
              action: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.map_outlined, size: 20),
                label: const Text('Back'),
              ),
            ),
          ),
        ),
      );
    }
    final s = widget.state.story(storyId)!;
    final compact = _compact(context);
    final count = s.activities.length;
    final narrow = MediaQuery.sizeOf(context).width < 460;
    final storyScene = s.illustration.isEmpty ? s.environment : s.illustration;
    final isOrdering = act.type == 'ordering';
    final headerTitle = practice
        ? 'Practice walk'
        : 'Challenge ${index + 1} of $count';

    return Scaffold(
      backgroundColor: QTalesColors.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            QTalesHeader(
              title: headerTitle,
              subtitle: practice
                  ? 'Practice - ${s.title}'
                  : '${s.title} \u2022 TASKS',
              artWidget: Container(
                width: 40,
                height: 36,
                decoration: BoxDecoration(
                  color: isOrdering
                      ? const Color(0xFFF3ECFB)
                      : const Color(0xFFE8F2FC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: QTalesColors.warmBorder,
                    width: 1.1,
                  ),
                ),
                padding: const EdgeInsets.all(4),
                child: ObjectArt(
                  name: isOrdering ? 'puzzle' : 'magnifier',
                  size: 28,
                ),
              ),
              trailing: LearnerSwitch(
                state: widget.state,
                showLabel: !compact && !narrow,
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: QTalesMetrics.maxContentWidth,
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
                    children: [
                      if (widget.state.playMode == PlayMode.partner) ...[
                        PartnerTurnBar(
                          state: widget.state,
                          learnerId: _learnerId,
                        ),
                        const SizedBox(height: 8),
                      ],
                      _taskStrip(act, practice, count),
                      const SizedBox(height: 8),
                      _promptCard(act, storyScene, isOrdering: isOrdering),
                      const SizedBox(height: 10),
                      if (isOrdering)
                        _ordering(act)
                      else if (act.isMatch)
                        ..._matching(act)
                      else
                        ..._choices(act),
                      if (act.hint.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        HintPill(text: 'Hint: ${act.hint}'),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The compact task chip: what this challenge is and where the learner is.
  Widget _taskStrip(ActivityData act, bool practice, int count) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: QTalesColors.warmBorder, width: 1.2),
    ),
    child: Row(
      children: [
        ArtTile(
          art: act.type == 'ordering' ? 'puzzle' : 'books',
          size: 32,
          background: practice
              ? QTalesColors.lilacSoft
              : QTalesColors.skyBlueSoft,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                practice ? 'PRACTICE' : 'TASKS',
                style: QTalesType.overline.copyWith(
                  color: QTalesColors.primary,
                  letterSpacing: 0.9,
                  fontSize: 9.5,
                ),
              ),
              Text(
                practice
                    ? 'Extra practice walk'
                    : 'Challenge ${index + 1} of $count',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: QTalesType.titleSmall.copyWith(
                  fontSize: 13.5,
                  color: QTalesColors.inkStrong,
                ),
              ),
            ],
          ),
        ),
        NumberBadge(
          label: '${index + 1}',
          color: const Color(0xFF3C86C6),
          soft: const Color(0xFFE6F1FC),
          size: 24,
        ),
      ],
    ),
  );

  /// The instruction and, where it helps, the story scene.
  Widget _promptCard(
    ActivityData act,
    String storyScene, {
    required bool isOrdering,
  }) => Container(
    padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: QTalesColors.warmBorder, width: 1.3),
      boxShadow: QTalesShadow.card,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          act.prompt,
          style: QTalesType.titleSmall.copyWith(
            fontSize: 15,
            height: 1.3,
            color: QTalesColors.inkStrong,
          ),
        ),
        if (act.sentence.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF0),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: QTalesColors.warmBorder, width: 1.1),
            ),
            child: Text(
              act.sentence,
              style: QTalesType.body.copyWith(
                fontSize: 14.5,
                height: 1.5,
                color: QTalesColors.inkStrong,
              ),
            ),
          ),
        ],
        if (!isOrdering) ...[
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: StoryArtView(
              environment: storyScene,
              height: 96,
              radius: 0,
            ),
          ),
        ],
      ],
    ),
  );

  /// One illustrated answer choice.
  List<Widget> _choices(ActivityData act) => [
    for (var i = 0; i < _options.options.length; i++)
      Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: _ChoiceCard(
          label: _options.options[i],
          index: i,
          onTap: () => _answer(
            i == _options.correctIndex,
            act,
            selectedAnswer: _options.options[i],
            correctAnswer: _options.options[_options.correctIndex],
          ),
        ),
      ),
  ];

  /// A matching activity: the learner matches each statement with the right
  /// label. Every pair is judged on its own, and a wrong pair can be tried
  /// again.
  List<Widget> _matching(ActivityData act) => [
    for (final pair in act.matchPairs) _matchCard(act, pair),
  ];

  ShuffledOptions _matchOptions(ActivityData act, MatchPair pair) {
    return _matchOptionShuffles.putIfAbsent(
      pair.prompt,
      () => shuffleAnswerOptions(
        options: pair.options,
        answerIndex: pair.answer,
        random: Random(
          _attemptSeed ^ act.id.hashCode ^ pair.prompt.hashCode ^ index * 7919,
        ),
      ),
    );
  }

  Widget _matchCard(ActivityData act, MatchPair pair) {
    final opts = _matchOptions(act, pair);
    final chosen = _matchAnswers[pair.prompt];
    final answered = chosen != null;
    final correct = answered && chosen == opts.correctIndex;
    final correctText = pair.options[pair.answer];
    return Padding(
      padding: const EdgeInsets.only(bottom: QTalesSpace.md),
      child: StorybookCard(
        color: QTalesColors.surfaceMuted,
        ornament: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              pair.prompt,
              style: QTalesType.body.copyWith(
                color: QTalesColors.inkStrong,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: QTalesSpace.sm),
            for (var i = 0; i < opts.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: optionCard(
                  opts.options[i],
                  onTap: () => _chooseMatch(act, pair, i),
                  // Single attempt: lock after any answer. Show learner's actual
                  // selection; on wrong, mark it wrong and reveal correct as feedback.
                  correct: !answered
                      ? null
                      : (chosen == i
                          ? (i == opts.correctIndex)
                          : (i == opts.correctIndex ? true : null)),
                  enabled: !answered,
                  letter: i,
                ),
              ),
            if (answered)
              Text(
                correct
                    ? (pair.explanation.isEmpty ? 'Correct.' : pair.explanation)
                    : [
                        'Your answer: ${opts.options[chosen]}',
                        'Correct answer: $correctText',
                        if (pair.explanation.isNotEmpty) pair.explanation,
                      ].join('\n'),
                style: QTalesType.caption.copyWith(color: correct ? QTalesColors.success : QTalesColors.inkSoft),
              ),
          ],
        ),
      ),
    );
  }

  void _chooseMatch(ActivityData act, MatchPair pair, int index) {
    // Single attempt per pair: ignore if already answered.
    if (_matchAnswers.containsKey(pair.prompt)) return;
    final opts = _matchOptions(act, pair);
    final correct = index == opts.correctIndex;
    final skill = act.skill.isEmpty ? act.type : act.skill;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final correctText = pair.options[pair.answer];
    final selectedText = index >= 0 && index < opts.options.length ? opts.options[index] : '';
    setState(() {
      _matchAnswers[pair.prompt] = index;
    });
    if (correct) {
      SoundService.correct();
    } else {
      SoundService.incorrect();
    }
    // Record the actual response once (correct or incorrect). No retry/score increase.
    widget.state.recordAnswer(
      storyId: storyId,
      activityId: act.id,
      skill: skill,
      type: act.type,
      correct: correct,
      studentId: _learnerId,
      itemId: pair.prompt,
      selectedAnswer: selectedText,
      correctAnswer: correctText,
      pointsEarned: correct ? 1 : 0,
    );

    final allAnswered = act.matchPairs.every((p) => _matchAnswers.containsKey(p.prompt));
    if (!allAnswered) return;

    // Complete when all pairs answered, regardless of correctness.
    // Record one ResultAttempt per pair so scores reflect actual performance.
    final pairResults = <ResultAttempt>[];
    var correctCount = 0;
    for (final p in act.matchPairs) {
      final pOpts = _matchOptions(act, p);
      final sel = _matchAnswers[p.prompt];
      final ok = sel == pOpts.correctIndex;
      final pCorrect = p.options[p.answer];
      if (ok) correctCount++;
      pairResults.add(ResultAttempt(
        activityId: act.id,
        skill: skill,
        type: act.type,
        correct: ok,
        itemId: p.prompt,
        selectedAnswer: sel != null && sel >= 0 && sel < pOpts.options.length ? pOpts.options[sel] : null,
        correctAnswer: pCorrect,
        pointsEarned: ok ? 1 : 0,
        timestamp: now,
        learnerId: _learnerId,
      ));
    }
    results = [...results, ...pairResults];
    final totalPairs = act.matchPairs.length;
    showStorybookDialog<void>(
      context: context,
      icon: correctCount == totalPairs ? Icons.celebration_rounded : Icons.info_rounded,
      accent: correctCount == totalPairs ? QTalesColors.success : QTalesColors.goldDeep,
      title: correctCount == totalPairs ? 'All matched!' : 'Answers recorded',
      builder: (ctx) => Text(
        'You got $correctCount out of $totalPairs correct.\n\n${act.explanation.isNotEmpty ? act.explanation : (correctCount == totalPairs ? 'Every statement found its match.' : 'Review the feedback for each pair, then continue.')}',
        style: QTalesType.body.copyWith(color: QTalesColors.inkSoft),
      ),
      actions: [
        Builder(
          builder: (ctx) => FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Continue'),
          ),
        ),
      ],
    ).then((_) {
      if (!mounted) return;
      _nextActivity();
    });
  }

  Widget _ordering(ActivityData act) {
    if (_tileKey != act.id) {
      _tileKey = act.id;
      var display = shuffled(
        act.items,
        random: Random(_attemptSeed ^ act.id.hashCode ^ index * 97),
      );
      var same = display.length == act.items.length;
      for (var i = 0; same && i < display.length; i++) {
        same = display[i] == act.items[i];
      }
      if (same && display.length > 1) {
        display = [...display.skip(1), display.first];
      }
      _tiles = display;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Your order',
              style: QTalesType.label.copyWith(
                color: QTalesColors.primary,
                letterSpacing: 0.4,
                fontSize: 12.5,
              ),
            ),
            const Spacer(),
            if (_order.isNotEmpty)
              TextButton.icon(
                onPressed: () => setState(_order.clear),
                icon: const Icon(Icons.undo_rounded, size: 16),
                label: const Text('Clear'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: QTalesColors.inkMuted,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        _orderSlots(act),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 520 ? 3 : 2;
            return Column(
              children: [
                for (var row = 0; row * columns < _tiles.length; row++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var col = 0; col < columns; col++) ...[
                          if (col > 0) const SizedBox(width: 8),
                          Expanded(
                            child: row * columns + col < _tiles.length
                                ? _eventTile(
                                    _tiles[row * columns + col],
                                    row * columns + col,
                                  )
                                : const SizedBox(),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 4),
        CheckButton(
          label: 'Check Order',
          onPressed: _order.length == act.items.length
              ? () => _answer(
                  _isCorrectOrder(act),
                  act,
                  selectedAnswer: _order.join(' \u2192 '),
                  correctAnswer: act.items.join(' \u2192 '),
                )
              : null,
        ),
      ],
    );
  }

  /// The four numbered slots the learner fills.
  Widget _orderSlots(ActivityData act) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(
      color: const Color(0xFFF9F5EA),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: QTalesColors.warmBorder, width: 1.2),
    ),
    child: _order.isEmpty
        ? Text(
            'Tap the events in the order they happened.',
            style: QTalesType.bodySmall.copyWith(
              fontSize: 12,
              color: QTalesColors.inkMuted,
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < act.items.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == act.items.length - 1 ? 0 : 4,
                  ),
                  child: Row(
                    children: [
                      NumberBadge(
                        label: '${i + 1}',
                        size: 20,
                        color: const Color(0xFF3C86C6),
                        soft: const Color(0xFFE6F1FC),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          i < _order.length ? _order[i] : '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: QTalesType.bodySmall.copyWith(
                            fontSize: 12,
                            height: 1.25,
                            color: QTalesColors.inkStrong,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
  );

  /// One illustrated event card in the ordering grid.
  Widget _eventTile(String item, int i) {
    final used = _order.contains(item);
    return Semantics(
      button: !used,
      label: item,
      child: PressableScale(
        onTap: used ? null : () => setState(() => _order.add(item)),
        pressedScale: 0.97,
        child: Opacity(
          opacity: used ? 0.45 : 1,
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: used
                    ? QTalesColors.warmBorder
                    : const Color(0xFFBFD8EE),
                width: 1.4,
              ),
              boxShadow: QTalesShadow.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: StorybookScene(
                        scene: eventSceneFor(item, i),
                        height: 62,
                        radius: 0,
                      ),
                    ),
                    Positioned(
                      left: 4,
                      top: 4,
                      child: NumberBadge(
                        label: '${i + 1}',
                        size: 20,
                        color: const Color(0xFF3C86C6),
                        soft: const Color(0xFFFFFFFF),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  item,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: QTalesType.caption.copyWith(
                    fontSize: 11,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: QTalesColors.inkStrong,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


/// A compact illustrated answer choice: object art on the left, the answer on
/// the right, and a clear tap target.
class _ChoiceCard extends StatelessWidget {
  final String label;
  final int index;
  final VoidCallback onTap;

  const _ChoiceCard({
    required this.label,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => StorybookOptionCard(
    label: label,
    onTap: onTap,
    leading: ArtTile(
      art: objectForText(label),
      size: 36,
      background: index.isEven
          ? QTalesColors.skyBlueSoft
          : QTalesColors.butterSoft,
    ),
  );
}
