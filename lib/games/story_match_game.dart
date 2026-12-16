import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'game_shell.dart';
import '../services/game_session.dart';

/// Story Match (open-card reading & matching).
///
/// Grade 4 learners see all story cards and meaning cards at once, read each
/// one, and match related story details/meanings. No hidden cards, no
/// flipping, no memory guessing.
///
/// Each matching decision is a single attempt: validate → record result →
/// show feedback → reveal correct relationship if wrong → continue.
class StoryMatchGame extends StatefulWidget {
  final List<Map<String, dynamic>> rounds;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const StoryMatchGame({
    super.key,
    required this.rounds,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  @override
  State<StoryMatchGame> createState() => _StoryMatchGameState();
}

enum _MatchState { unanswered, correct, incorrect }

class _StoryPair {
  _StoryPair({
    required this.id,
    required this.story,
    required this.meaning,
    required this.explain,
    required this.hint,
    required this.skill,
  });

  final int id;
  final String story;
  final String meaning;
  final String explain;
  final String hint;
  final String skill;
  _MatchState state = _MatchState.unanswered;
  int? chosenMeaningId; // meaning card id (pair id) chosen by learner
}

class _MeaningCard {
  _MeaningCard({required this.pairId, required this.text});
  final int pairId;
  final String text;
}

class _StoryMatchGameState extends State<StoryMatchGame> {
  late final List<_StoryPair> _pairs;
  late List<_MeaningCard> _meanings;

  /// Selected left story pair id (tap-to-select).
  int? _selectedStoryId;

  /// Selected right meaning pair id (alternative tap order).
  int? _selectedMeaningId;

  bool _busy = false;
  bool _draggingStory = false;

  @override
  void initState() {
    super.initState();
    _pairs = List<_StoryPair>.generate(widget.rounds.length, (i) {
      final r = widget.rounds[i];
      return _StoryPair(
        id: i,
        story: '${r['a'] ?? ''}',
        meaning: '${r['b'] ?? ''}',
        explain: '${r['explain'] ?? 'These two belong together.'}',
        hint: '${r['hint'] ?? 'Read both cards carefully.'}',
        skill: '${r['skill'] ?? 'sentence_meaning'}',
      );
    });
    _shuffleMeanings();
  }

  void _shuffleMeanings() {
    _meanings = _pairs
        .map((p) => _MeaningCard(pairId: p.id, text: p.meaning))
        .toList()
      ..shuffle(math.Random());
  }

  int get _correct => _pairs.where((p) => p.state == _MatchState.correct).length;
  int get _incorrect =>
      _pairs.where((p) => p.state == _MatchState.incorrect).length;
  int get _answered => _correct + _incorrect;
  int get _total => _pairs.length;
  bool get _allDone => _answered >= _total;

  _StoryPair? _pairById(int id) {
    for (final p in _pairs) {
      if (p.id == id) return p;
    }
    return null;
  }

  void _selectStory(int id) {
    final p = _pairById(id);
    if (_busy || p == null || p.state != _MatchState.unanswered) return;
    setState(() {
      _selectedStoryId = (_selectedStoryId == id) ? null : id;
      // If a meaning was already selected, resolve this match.
      if (_selectedStoryId != null && _selectedMeaningId != null) {
        final m = _selectedMeaningId!;
        _selectedStoryId = id;
        _selectedMeaningId = null;
        // schedule after frame to avoid setState-in-setState issues
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _attemptMatch(storyId: id, meaningId: m);
        });
      }
    });
  }

  void _selectMeaning(int meaningId) {
    final meaningPair = _pairById(meaningId);
    final meaningUnavailable =
        meaningPair != null && meaningPair.state != _MatchState.unanswered;
    if (_busy || meaningUnavailable) return;
    setState(() {
      if (_selectedStoryId != null) {
        final s = _selectedStoryId!;
        _selectedStoryId = null;
        _selectedMeaningId = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _attemptMatch(storyId: s, meaningId: meaningId);
        });
      } else {
        _selectedMeaningId = (_selectedMeaningId == meaningId) ? null : meaningId;
      }
    });
  }

  Future<void> _attemptMatch({
    required int storyId,
    required int meaningId,
  }) async {
    if (_busy) return;
    final pair = _pairById(storyId);
    if (pair == null || pair.state != _MatchState.unanswered) return;
    // Meaning unavailable only when its own story pair has been resolved
    // (correctly matched or revealed as correct after a wrong attempt).
    final meaningPair = _pairById(meaningId);
    if (meaningPair != null && meaningPair.state != _MatchState.unanswered) {
      return;
    }

    setState(() {
      _busy = true;
      _selectedStoryId = null;
      _selectedMeaningId = null;
    });

    final correct = storyId == meaningId;
    // Record learner's actual choice (single attempt). On wrong answers the
    // chosen meaning card remains available for its own correct pair.
    pair.chosenMeaningId = meaningId;

    if (correct) {
      widget.session.hit();
      if (!widget.session.skills.contains(pair.skill)) {
        widget.session.skills.add(pair.skill);
      }
      setState(() => pair.state = _MatchState.correct);
      await showGameFeedback(
        context,
        correct: true,
        title: 'Correct match!',
        explanation: pair.explain,
      );
    } else {
      widget.session.miss();
      final chosenText = _pairById(meaningId)?.meaning ?? '';
      setState(() => pair.state = _MatchState.incorrect);
      await showGameFeedback(
        context,
        correct: false,
        title: 'Not quite',
        explanation:
            'Your choice: "$chosenText"\n\n'
            'Correct meaning: "${pair.meaning}"\n\n${pair.explain}',
      );
    }

    if (!mounted) return;
    setState(() => _busy = false);

    if (_allDone) {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final progressText = '$_answered of $_total matched';
    return GameShell(
      def: widget.session.definition,
      session: widget.session,
      round: _answered.clamp(0, _total == 0 ? 0 : _total - 1),
      totalRounds: _total,
      hintsLeft: 0,
      hintLabel: 'Hint',
      onHintPressed: () {},
      onExit: widget.onExit,
      child: LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth >= 700;
        final narrow = constraints.maxWidth < 430;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Read the story cards. Find the meaning that matches each one!',
              style: QTalesType.titleSmall.copyWith(
                color: QTalesColors.inkStrong,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: QTalesSpace.sm),
            _ProgressPanel(
              correct: _correct,
              incorrect: _incorrect,
              answered: _answered,
              total: _total,
              label: progressText,
            ),
            const SizedBox(height: QTalesSpace.md),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _storyColumn(narrow: narrow)),
                  const SizedBox(width: QTalesSpace.md),
                  Expanded(child: _meaningColumn(narrow: narrow)),
                ],
              )
            else ...[
              _storyColumn(narrow: narrow),
              const SizedBox(height: QTalesSpace.md),
              _meaningColumn(narrow: narrow),
            ],
            const SizedBox(height: QTalesSpace.sm),
            Text(
              'Tip: Tap a story card, then tap its meaning. You can also drag a story card onto a meaning.',
              style: QTalesType.caption.copyWith(color: QTalesColors.inkMuted),
            ),
          ],
        );
      }),
    );
  }

  Widget _storyColumn({required bool narrow}) {
    return _ColumnPanel(
      title: 'Story Cards',
      icon: Icons.menu_book_rounded,
      accent: QTalesColors.primary,
      child: Column(
        children: [
          for (final p in _pairs) ...[
            _StoryCardTile(
              key: ValueKey('story-card-${p.id}'),
              pair: p,
              allPairs: _pairs,
              selected: _selectedStoryId == p.id,
              compact: narrow,
              onTap: () => _selectStory(p.id),
              onDragStarted: () {
                if (p.state == _MatchState.unanswered && !_busy) {
                  setState(() {
                    _draggingStory = true;
                    _selectedStoryId = p.id;
                    _selectedMeaningId = null;
                  });
                }
              },
              onDragEnd: () => setState(() => _draggingStory = false),
            ),
            const SizedBox(height: QTalesSpace.sm),
          ],
        ],
      ),
    );
  }

  Widget _meaningColumn({required bool narrow}) {
    return _ColumnPanel(
      title: 'Meaning Cards',
      icon: Icons.lightbulb_outline_rounded,
      accent: QTalesColors.teal,
      child: Column(
        children: [
          for (final m in _meanings) ...[
            _MeaningCardTile(
              key: ValueKey('meaning-card-${m.pairId}'),
              meaning: m,
              pairs: _pairs,
              selected: _selectedMeaningId == m.pairId,
              dragHighlight: _draggingStory,
              compact: narrow,
              onTap: () => _selectMeaning(m.pairId),
              onAcceptStory: (storyId) =>
                  _attemptMatch(storyId: storyId, meaningId: m.pairId),
            ),
            const SizedBox(height: QTalesSpace.sm),
          ],
        ],
      ),
    );
  }
}



class _ProgressPanel extends StatelessWidget {
  final int correct;
  final int incorrect;
  final int answered;
  final int total;
  final String label;

  const _ProgressPanel({
    required this.correct,
    required this.incorrect,
    required this.answered,
    required this.total,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total <= 0 ? 0.0 : answered / total;
    return StorybookCard(
      ornament: false,
      padding: const EdgeInsets.all(QTalesSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: QTalesType.label.copyWith(color: QTalesColors.inkStrong),
                ),
              ),
              Text(
                '$answered/$total',
                style: QTalesType.label.copyWith(color: QTalesColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(QTalesRadius.pill),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: QTalesColors.surfaceSunken,
              color: QTalesColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatChip(label: 'Correct', value: '$correct', color: QTalesColors.success, icon: Icons.check_circle_rounded),
              _StatChip(label: 'Incorrect', value: '$incorrect', color: QTalesColors.danger, icon: Icons.cancel_rounded),
              _StatChip(label: 'Total', value: '$total', color: QTalesColors.secondary, icon: Icons.list_alt_rounded),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _StatChip({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(QTalesRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text('$label: $value', style: QTalesType.caption.copyWith(color: QTalesColors.inkStrong, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class _ColumnPanel extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final Widget child;
  const _ColumnPanel({required this.title, required this.icon, required this.accent, required this.child});

  @override
  Widget build(BuildContext context) {
    return StorybookCard(
      ornament: false,
      padding: const EdgeInsets.all(QTalesSpace.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: accent, size: 20),
          const SizedBox(width: 8),
          Text(title, style: QTalesType.titleSmall.copyWith(color: QTalesColors.inkStrong)),
        ]),
        const SizedBox(height: QTalesSpace.sm),
        child,
      ]),
    );
  }
}

class _StoryCardTile extends StatelessWidget {
  final _StoryPair pair;
  final List<_StoryPair> allPairs;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback onDragStarted;
  final VoidCallback onDragEnd;

  const _StoryCardTile({
    super.key,
    required this.pair,
    required this.allPairs,
    required this.selected,
    required this.compact,
    required this.onTap,
    required this.onDragStarted,
    required this.onDragEnd,
  });

  String _lookupMeaning(int id) {
    for (final p in allPairs) {
      if (p.id == id) return p.meaning;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final resolved = pair.state != _MatchState.unanswered;
    Color border = QTalesColors.border;
    Color bg = QTalesColors.surface;
    IconData? statusIcon;
    Color? statusColor;
    if (pair.state == _MatchState.correct) {
      border = QTalesColors.success;
      bg = QTalesColors.successSoft;
      statusIcon = Icons.check_circle_rounded;
      statusColor = QTalesColors.success;
    } else if (pair.state == _MatchState.incorrect) {
      border = QTalesColors.goldDeep;
      bg = QTalesColors.goldSoft;
      statusIcon = Icons.info_rounded;
      statusColor = QTalesColors.goldDeep;
    } else if (selected) {
      border = QTalesColors.primary;
      bg = QTalesColors.primarySoft;
    }

    final card = Semantics(
      button: !resolved,
      selected: selected,
      label: 'Story card: ${pair.story}',
      child: AnimatedContainer(
        duration: QTalesMotion.instant,
        padding: EdgeInsets.all(compact ? 10 : 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(QTalesRadius.lg),
          border: Border.all(color: border, width: selected ? 2.2 : 1.4),
          boxShadow: selected || pair.state == _MatchState.correct ? QTalesShadow.card : null,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: QTalesColors.skySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.auto_stories_rounded, size: 16, color: QTalesColors.primary),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                pair.story,
                style: QTalesType.bodySmall.copyWith(
                  color: QTalesColors.inkStrong,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ),
            if (statusIcon != null)
              Icon(statusIcon, color: statusColor, size: 20),
          ]),
          if (pair.state == _MatchState.incorrect) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(QTalesRadius.md),
                border: Border.all(color: QTalesColors.gold.withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (pair.chosenMeaningId != null && pair.chosenMeaningId != pair.id)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        'Your choice: ${_lookupMeaning(pair.chosenMeaningId!)}',
                        style: QTalesType.caption.copyWith(color: QTalesColors.danger, fontWeight: FontWeight.w700),
                      ),
                    ),
                  Text(
                    'Correct meaning: ${pair.meaning}',
                    style: QTalesType.caption.copyWith(color: QTalesColors.inkStrong, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ] else if (pair.state == _MatchState.correct) ...[
            const SizedBox(height: 6),
            Text('Matched', style: QTalesType.caption.copyWith(color: QTalesColors.success, fontWeight: FontWeight.w700)),
          ],
        ]),
      ),
    );

    final tappable = InkWell(
      key: ValueKey('story-tap-${pair.id}'),
      onTap: resolved ? null : onTap,
      borderRadius: BorderRadius.circular(QTalesRadius.lg),
      child: card,
    );

    if (resolved) return tappable;
    return LongPressDraggable<int>(
      data: pair.id,
      delay: const Duration(milliseconds: 150),
      onDragStarted: onDragStarted,
      onDraggableCanceled: (_, _) => onDragEnd(),
      onDragEnd: (_) => onDragEnd(),
      feedback: Material(
        color: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Opacity(opacity: 0.95, child: card),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.45, child: tappable),
      child: tappable,
    );
  }
}

class _MeaningCardTile extends StatelessWidget {
  final _MeaningCard meaning;
  final List<_StoryPair> pairs;
  final bool selected;
  final bool dragHighlight;
  final bool compact;
  final VoidCallback onTap;
  final void Function(int storyId) onAcceptStory;

  const _MeaningCardTile({
    super.key,
    required this.meaning,
    required this.pairs,
    required this.selected,
    required this.dragHighlight,
    required this.compact,
    required this.onTap,
    required this.onAcceptStory,
  });

  @override
  Widget build(BuildContext context) {
    _StoryPair? resolvedFor;
    for (final p in pairs) {
      if (p.id == meaning.pairId && p.state != _MatchState.unanswered) {
        resolvedFor = p;
        break;
      }
    }
    final unavailable = resolvedFor != null;
    Color border = QTalesColors.border;
    Color bg = QTalesColors.surface;
    IconData statusIcon = Icons.lightbulb_outline_rounded;
    Color statusColor = QTalesColors.teal;
    String? connection;
    if (resolvedFor?.state == _MatchState.correct) {
      border = QTalesColors.success;
      bg = QTalesColors.successSoft;
      statusIcon = Icons.check_circle_rounded;
      statusColor = QTalesColors.success;
      connection = 'Matched correctly';
    } else if (resolvedFor?.state == _MatchState.incorrect) {
      border = QTalesColors.goldDeep;
      bg = QTalesColors.goldSoft;
      statusIcon = Icons.info_rounded;
      statusColor = QTalesColors.goldDeep;
      connection = 'Correct meaning revealed';
    } else if (selected) {
      border = QTalesColors.teal;
      bg = QTalesColors.secondarySoft;
    }

    final content = Semantics(
      button: !unavailable,
      selected: selected,
      label: 'Meaning card: ${meaning.text}',
      child: AnimatedContainer(
        key: ValueKey('meaning-tap-${meaning.pairId}'),
        duration: QTalesMotion.instant,
        padding: EdgeInsets.all(compact ? 10 : 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(QTalesRadius.lg),
          border: Border.all(color: border, width: selected ? 2.2 : 1.4),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(statusIcon, color: statusColor, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                meaning.text,
                style: QTalesType.bodySmall.copyWith(
                  color: QTalesColors.inkStrong,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
          ]),
          if (connection != null) ...[
            const SizedBox(height: 6),
            Text(
              connection,
              style: QTalesType.caption.copyWith(color: statusColor, fontWeight: FontWeight.w700),
            ),
          ],
        ]),
      ),
    );

    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => !unavailable,
      onAcceptWithDetails: (details) => onAcceptStory(details.data),
      builder: (context, candidate, rejected) {
        final hovering = candidate.isNotEmpty;
        return AnimatedContainer(
          duration: QTalesMotion.instant,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(QTalesRadius.lg),
            boxShadow: hovering && !unavailable
                ? [BoxShadow(color: QTalesColors.teal.withValues(alpha: 0.25), blurRadius: 10, spreadRadius: 1)]
                : null,
          ),
          child: InkWell(
            onTap: unavailable ? null : onTap,
            borderRadius: BorderRadius.circular(QTalesRadius.lg),
            child: Stack(children: [
              content,
              if (dragHighlight && !unavailable && !hovering)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(QTalesRadius.lg),
                        border: Border.all(color: QTalesColors.teal.withValues(alpha: 0.25), width: 1),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        );
      },
    );
  }
}
