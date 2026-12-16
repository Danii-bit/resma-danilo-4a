import 'dart:math';

import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'answer_shuffle.dart';
import 'game_shell.dart';
import '../services/game_session.dart';

/// Supported word-search placement directions (8-way).
enum WordSearchDirection {
  right(0, 1, 'horizontal-ltr'),
  left(0, -1, 'horizontal-rtl'),
  down(1, 0, 'vertical-ttb'),
  up(-1, 0, 'vertical-btt'),
  downRight(1, 1, 'diagonal-tl-br'),
  upLeft(-1, -1, 'diagonal-br-tl'),
  downLeft(1, -1, 'diagonal-tr-bl'),
  upRight(-1, 1, 'diagonal-bl-tr');

  final int dr;
  final int dc;
  final String label;
  const WordSearchDirection(this.dr, this.dc, this.label);
}

/// Placement metadata for a target word (useful for tests/reporting).
class WordSearchPlacement {
  final String word;
  final GridCell start;
  final GridCell end;
  final WordSearchDirection direction;
  final int intersections;

  const WordSearchPlacement({
    required this.word,
    required this.start,
    required this.end,
    required this.direction,
    required this.intersections,
  });
}

/// The letter grid of a word search.
///
/// The grid is built from the target words so every puzzle has a valid
/// solution. Placement is randomized (positions, directions, order, fillers)
/// and driven by a seed so a run can be reproduced in tests when needed.
class WordSearchGrid {
  /// The size of the square grid.
  final int size;

  /// The letters, row by row.
  final List<List<String>> letters;

  /// Where each word is hidden, so a found word can be marked.
  final Map<String, List<GridCell>> placements;

  /// Placement metadata per word.
  final Map<String, WordSearchPlacement> placementInfo;

  /// Generation diagnostics.
  final int generationAttempts;
  final bool generationSucceeded;

  WordSearchGrid({
    required this.size,
    required this.letters,
    required this.placements,
    Map<String, WordSearchPlacement>? placementInfo,
    this.generationAttempts = 1,
    this.generationSucceeded = true,
  }) : placementInfo = placementInfo ?? const {};

  /// Builds a grid that hides every target word.
  ///
  /// Uses randomized word order, 8-direction placement, valid intersections,
  /// bounded retries/backtracking-style retries, and quality checks to avoid
  /// degenerate all-same-direction puzzles when alternatives are feasible.
  factory WordSearchGrid.build(
    List<String> words, {
    int? seed,
    int size = 10,
    int maxGenerationAttempts = 120,
  }) {
    final rnd = Random(seed ?? DateTime.now().microsecondsSinceEpoch);
    final normalized = <String, String>{};
    for (final w in words) {
      final clean = w.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
      if (clean.isNotEmpty) normalized[w.toUpperCase()] = clean;
    }

    if (normalized.isEmpty) {
      final empty = List<List<String>>.generate(
        size,
        (_) => List<String>.filled(size, 'A'),
      );
      return WordSearchGrid(
        size: size,
        letters: empty,
        placements: const {},
        placementInfo: const {},
        generationAttempts: 1,
        generationSucceeded: true,
      );
    }

    WordSearchGrid? best;
    int bestScore = -1 << 30;
    var attempts = 0;
    for (; attempts < maxGenerationAttempts; attempts++) {
      final candidate = _tryGenerate(normalized, size, Random(rnd.nextInt(1 << 31)));
      if (candidate == null) continue;
      final score = _qualityScore(candidate, normalized.length);
      if (score > bestScore) {
        bestScore = score;
        best = candidate;
      }
      if (_meetsQuality(candidate, normalized.length)) {
        return WordSearchGrid(
          size: candidate.size,
          letters: candidate.letters,
          placements: candidate.placements,
          placementInfo: candidate.placementInfo,
          generationAttempts: attempts + 1,
          generationSucceeded: true,
        );
      }
    }

    // Fallback: keep retrying until all words are placed (bounded by attempts,
    // but strongly biased to succeed). Never silently omit a target word.
    if (best != null && best.placements.length == normalized.length) {
      return WordSearchGrid(
        size: best.size,
        letters: best.letters,
        placements: best.placements,
        placementInfo: best.placementInfo,
        generationAttempts: attempts,
        generationSucceeded: true,
      );
    }

    // Final guarantee pass with deterministic extra retries.
    for (var extra = 0; extra < 400; extra++) {
      attempts++;
      final candidate = _tryGenerate(normalized, size, Random(rnd.nextInt(1 << 31)));
      if (candidate != null && candidate.placements.length == normalized.length) {
        return WordSearchGrid(
          size: candidate.size,
          letters: candidate.letters,
          placements: candidate.placements,
          placementInfo: candidate.placementInfo,
          generationAttempts: attempts,
          generationSucceeded: true,
        );
      }
    }

    // As an absolute last resort, use a larger grid attempt to avoid omission.
    final larger = max(size + 2, 12);
    for (var extra = 0; extra < 200; extra++) {
      attempts++;
      final candidate = _tryGenerate(normalized, larger, Random(rnd.nextInt(1 << 31)));
      if (candidate != null && candidate.placements.length == normalized.length) {
        return WordSearchGrid(
          size: candidate.size,
          letters: candidate.letters,
          placements: candidate.placements,
          placementInfo: candidate.placementInfo,
          generationAttempts: attempts,
          generationSucceeded: true,
        );
      }
    }

    // Should be unreachable for valid inputs; return best available (may be incomplete only in pathological cases).
    best ??= _tryGenerate(normalized, larger, rnd) ??
        WordSearchGrid(size: size, letters: List.generate(size, (_) => List.filled(size, 'A')), placements: const {});
    return WordSearchGrid(
      size: best.size,
      letters: best.letters,
      placements: best.placements,
      placementInfo: best.placementInfo,
      generationAttempts: attempts,
      generationSucceeded: best.placements.length == normalized.length,
    );
  }

  static WordSearchGrid? _tryGenerate(
    Map<String, String> normalized,
    int size,
    Random rnd,
  ) {
    final grid = List<List<String>>.generate(
      size,
      (_) => List<String>.filled(size, ''),
      growable: false,
    );
    final placements = <String, List<GridCell>>{};
    final info = <String, WordSearchPlacement>{};

    // Randomized placement order, biased to longer words first for feasibility.
    final entries = normalized.entries.toList();
    entries.shuffle(rnd);
    entries.sort((a, b) => b.value.length.compareTo(a.value.length));
    // Light random perturbation among similar lengths to vary arrangements.
    for (var i = 0; i < entries.length - 1; i++) {
      if (entries[i].value.length == entries[i + 1].value.length && rnd.nextBool()) {
        final tmp = entries[i];
        entries[i] = entries[i + 1];
        entries[i + 1] = tmp;
      }
    }

    for (final e in entries) {
      final placed = _placeWord(grid, e.value, size, rnd);
      if (placed == null) return null;
      placements[e.key] = placed.$1;
      info[e.key] = placed.$2;
    }

    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (grid[r][c].isEmpty) {
          grid[r][c] = alphabet[rnd.nextInt(alphabet.length)];
        }
      }
    }

    return WordSearchGrid(
      size: size,
      letters: grid,
      placements: placements,
      placementInfo: info,
      generationSucceeded: true,
    );
  }

  static (List<GridCell>, WordSearchPlacement)? _placeWord(
    List<List<String>> grid,
    String word,
    int size,
    Random rnd,
  ) {
    final dirs = [...WordSearchDirection.values]..shuffle(rnd);
    // Try more attempts with randomized positions/directions.
    for (var attempt = 0; attempt < 500; attempt++) {
      final dir = dirs[attempt % dirs.length];
      if (attempt % dirs.length == 0 && attempt > 0) dirs.shuffle(rnd);
      final row = rnd.nextInt(size);
      final col = rnd.nextInt(size);
      final cells = <GridCell>[];
      var ok = true;
      var intersections = 0;
      for (var i = 0; i < word.length; i++) {
        final r = row + dir.dr * i;
        final c = col + dir.dc * i;
        if (r < 0 || r >= size || c < 0 || c >= size) {
          ok = false;
          break;
        }
        final existing = grid[r][c];
        if (existing.isNotEmpty && existing != word[i]) {
          ok = false;
          break;
        }
        if (existing == word[i]) intersections++;
        cells.add(GridCell(c, r));
      }
      if (!ok) continue;
      for (var i = 0; i < word.length; i++) {
        grid[cells[i].row][cells[i].column] = word[i];
      }
      return (
        cells,
        WordSearchPlacement(
          word: word,
          start: cells.first,
          end: cells.last,
          direction: dir,
          intersections: intersections,
        ),
      );
    }
    return null;
  }

  static bool _meetsQuality(WordSearchGrid g, int wordCount) {
    if (g.placements.length != wordCount) return false;
    final dirs = g.placementInfo.values.map((p) => p.direction).toSet();
    final distinct = dirs.length;
    // For 5-word puzzles, aim for >=3 distinct directions when feasible.
    if (wordCount >= 5) return distinct >= 3;
    if (wordCount >= 3) return distinct >= 2;
    return true;
  }

  static int _qualityScore(WordSearchGrid g, int wordCount) {
    var score = 0;
    score += g.placements.length * 1000;
    final infos = g.placementInfo.values.toList();
    final dirs = infos.map((p) => p.direction).toSet();
    score += dirs.length * 50;
    // Penalize all-same direction.
    if (dirs.length <= 1 && wordCount > 1) score -= 400;
    // Penalize overuse of vertical-only placements.
    final verticalCount = infos.where((p) => p.direction == WordSearchDirection.up || p.direction == WordSearchDirection.down).length;
    if (verticalCount == infos.length && infos.length > 1) score -= 500;
    score -= (verticalCount * 5);
    // Prefer some spread (intersections are fine but not required).
    final intersections = infos.fold<int>(0, (a, p) => a + p.intersections);
    score += min(intersections, 4) * 2;
    return score;
  }

  /// The letter at a cell.
  String letterAt(int row, int column) => letters[row][column];

  /// True when the cell belongs to a placed word.
  bool isWordCell(int row, int column) {
    for (final cells in placements.values) {
      for (final c in cells) {
        if (c.row == row && c.column == column) return true;
      }
    }
    return false;
  }
}

/// One square of the letter grid.
class GridCell {
  final int column;
  final int row;

  const GridCell(this.column, this.row);

  @override
  bool operator ==(Object other) =>
      other is GridCell && other.column == column && other.row == row;

  @override
  int get hashCode => Object.hash(row, column);

  @override
  String toString() => '($row,$column)';
}

/// Word Search - find the helpful words, then answer the story questions.
///
/// The learner selects letters in the grid. A selection that spells a target
/// word marks that word as found; anything else is gently corrected.
class WordSearchGame extends StatefulWidget {
  final Map<String, dynamic> block;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;
  final int? seed;
  @visibleForTesting
  final WordSearchGrid? grid;

  const WordSearchGame({
    super.key,
    required this.block,
    required this.session,
    required this.onComplete,
    required this.onExit,
    this.seed,
    this.grid,
  });

  @override
  State<WordSearchGame> createState() => _WordSearchGameState();
}

class _WordSearchGameState extends State<WordSearchGame> {
  late final List<Map<String, dynamic>> words;
  late final List<Map<String, dynamic>> questions;
  late final WordSearchGrid grid;
  late final int _attemptSeed;

  final Set<String> _found = {};
  final List<GridCell> _selection = [];
  String _status = '';
  bool _statusCorrect = true;

  int _questionIndex = 0;
  int _hits = 0;
  int _hintsLeft = 3;
  bool _asking = false;
  bool _done = false;
  final Map<int, ShuffledOptions> _qOpts = {};

  /// One wrong selection is one miss, even if the child keeps adding letters.
  bool _missCounted = false;

  // Continuous drag-to-select (primary). Accessible/tap fallback on release with no drag.
  final GlobalKey _gridKey = GlobalKey();
  double _cellSize = 28;
  int? _dragPointer;
  bool _dragMoved = false;
  GridCell? _dragStartCell;

  @override
  void initState() {
    super.initState();
    words = _list(widget.block['words']);
    questions = _list(widget.block['questions']);
    _attemptSeed = widget.seed ?? (DateTime.now().microsecondsSinceEpoch ^ words.length * 9973);
    final size = (widget.block['grid_size'] as num?)?.toInt() ?? 10;
    grid = widget.grid ??
        WordSearchGrid.build(
          words.map((w) => '${w['word'] ?? ''}').toList(),
          seed: _attemptSeed,
          size: size,
        );
  }

  Map<String, dynamic> block(String key) =>
      Map<String, dynamic>.from(widget.block[key] as Map);

  List<Map<String, dynamic>> _list(Object? value) {
    if (value is! List) return const [];
    return value
        .map(
          (e) => Map<String, dynamic>.from(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  /// Whether [row], [column] continues the current straight contiguous selection.
  ///
  /// Supports horizontal, vertical, and diagonal straight lines (8 directions)
  /// where puzzle rules/content support them. A second letter fixes direction;
  /// later letters must keep the same step and remain contiguous.
  bool _canExtend(int row, int column) {
    if (_selection.isEmpty) return true;
    final last = _selection.last;
    final dr = row - last.row;
    final dc = column - last.column;
    final contiguous = dr.abs() <= 1 && dc.abs() <= 1 && (dr != 0 || dc != 0);
    if (!contiguous) return false;
    if (_selection.length < 2) return true;
    final first = _selection.first;
    final second = _selection[1];
    return (second.row - first.row) == dr && (second.column - first.column) == dc;
  }

  /// Accessible/tap fallback: extend selection one cell and validate.
  void _tapExtend(int row, int column) {
    if (_asking || _done) return;
    // Tapping an already-selected cell: validate current selection.
    if (_selection.any((c) => c.row == row && c.column == column)) {
      _validateSelection();
      return;
    }
    setState(() {
      // Straight contiguous run only. Starting a new direction/cell resets.
      if (!_canExtend(row, column)) {
        _selection.clear();
        _missCounted = false;
      }
      _selection.add(GridCell(column, row));
      _status = '';
    });
    _validateSelection();
  }

  void _validateSelection() {
    if (_selection.isEmpty) return;
    final spelled = _selection.map((c) => grid.letterAt(c.row, c.column)).join();
    final upper = spelled.toUpperCase();
    final reversed = upper.split('').reversed.join();
    final target = words.where((w) {
      final word = '${w['word']}'.toUpperCase();
      return word == upper || word == reversed;
    });

    if (target.isNotEmpty) {
      final word = '${target.first['word']}'.toUpperCase();
      if (_found.contains(word)) {
        setState(() {
          _selection.clear();
          _missCounted = false;
          _statusCorrect = true;
          _status = 'You already found $word.';
        });
        return;
      }
      setState(() {
        _found.add(word);
        _selection.clear();
        _missCounted = false;
        _statusCorrect = true;
        if (_found.length >= words.length && questions.isNotEmpty) {
          _asking = true;
          _questionIndex = 0;
          _status =
              'You found $word! All the words are found. Answer the story questions.';
        } else {
          _status = 'You found $word!';
        }
      });
      widget.session.hit();
      if (!widget.session.skills.contains('vocabulary')) {
        widget.session.skills.add('vocabulary');
      }
      return;
    }

    final isPrefix = words.any((w) {
      final word = '${w['word']}'.toUpperCase();
      if (_found.contains(word)) return false;
      final backwards = word.split('').reversed.join();
      return word.startsWith(upper) || backwards.startsWith(upper);
    });

    if (_selection.length >= 3 && !_missCounted && !isPrefix) {
      setState(() {
        _missCounted = true;
        _statusCorrect = false;
        _status = 'That does not spell one of the words yet. Keep trying.';
      });
      widget.session.miss();
    }
  }

  GridCell? _cellAtLocal(Offset local) {
    // Matches _gridView: cell width = clamp(maxWidth/grid.size - 2.4, 18, 40),
    // each cell is (cell x cell) with margin 1.2 all sides => stride = cell+2.4.
    final stride = _cellSize + 2.4;
    final c = (local.dx / stride).floor();
    final r = (local.dy / stride).floor();
    if (r < 0 || r >= grid.size || c < 0 || c >= grid.size) return null;
    // Ignore taps in the margin gap
    final inX = local.dx - c * stride;
    final inY = local.dy - r * stride;
    if (inX < 1.2 || inX > 1.2 + _cellSize || inY < 1.2 || inY > 1.2 + _cellSize) return null;
    return GridCell(c, r);
  }

  void _dragStart(Offset local) {
    if (_asking || _done) return;
    _dragMoved = false;
    _dragStartCell = _cellAtLocal(local);
    // Do not clear selection yet: a tap (no move) should extend via fallback.
  }

  void _beginDragPath(GridCell cell) {
    setState(() {
      _selection
        ..clear()
        ..add(_dragStartCell ?? cell);
      _missCounted = false;
      _status = '';
      if (_dragStartCell == null || (_dragStartCell!.row != cell.row || _dragStartCell!.column != cell.column)) {
        if (!_selection.any((c) => c.row == cell.row && c.column == cell.column) && _canExtend(cell.row, cell.column)) {
          _selection.add(cell);
        }
      }
    });
  }

  void _dragUpdate(Offset local) {
    if (_asking || _done) return;
    final cell = _cellAtLocal(local);
    if (cell == null) return;
    if (_dragStartCell != null && !_dragMoved) {
      if (cell.row == _dragStartCell!.row && cell.column == _dragStartCell!.column) return;
      _dragMoved = true;
      _beginDragPath(cell);
      return;
    }
    if (!_dragMoved) return;
    final last = _selection.isNotEmpty ? _selection.last : null;
    if (last != null && last.row == cell.row && last.column == cell.column) return;
    setState(() {
      // Prevent duplicates in the same selection
      if (_selection.any((c) => c.row == cell.row && c.column == cell.column)) return;
      if (!_canExtend(cell.row, cell.column)) {
        // Invalid jump/non-contiguous for current direction: keep existing path
        // (do not accept jump). This preserves path until release.
        return;
      }
      _selection.add(cell);
      _status = '';
    });
  }

  void _dragEnd() {
    if (_asking || _done) return;
    final start = _dragStartCell;
    final moved = _dragMoved;
    _dragStartCell = null;
    _dragMoved = false;
    if (!moved) {
      // Tap fallback (no drag): extend selection for accessibility / test compat.
      if (start != null) _tapExtend(start.row, start.column);
      return;
    }
    // Primary: validate the dragged path on release.
    _validateSelection();
  }

  void _clearSelection() {
    if (_asking || _done) return;
    setState(() {
      _selection.clear();
      _missCounted = false;
      _status = '';
    });
  }

  void _hint() {
    if (_hintsLeft <= 0) return;
    setState(() => _hintsLeft--);
    widget.session.useHint();
    final remaining = words
        .map((w) => '${w['word']}'.toUpperCase())
        .where((w) => !_found.contains(w))
        .toList();
    if (remaining.isEmpty) return;
    final word = remaining.first;
    final cells = grid.placements[word];
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation: cells == null
          ? 'Look for $word.'
          : 'Look for $word. It starts at row ${cells.first.row + 1}, '
                'column ${cells.first.column + 1}.',
      buttonLabel: 'Keep looking',
    );
  }

  Future<void> _answerQuestion(int i) async {
    final q = questions[_questionIndex];
    final opts = _options(q);
    final correct = i == opts.correctIndex;
    if (correct) {
      widget.session.hit();
      _hits++;
    } else {
      widget.session.miss();
    }
    final skill = '${q['skill'] ?? 'vocabulary'}';
    if (!widget.session.skills.contains(skill)) {
      widget.session.skills.add(skill);
    }
    final selectedText = i >= 0 && i < opts.options.length ? opts.options[i] : '';
    final correctText = opts.correctIndex >= 0 && opts.correctIndex < opts.options.length ? opts.options[opts.correctIndex] : '';
    await showGameFeedback(
      context,
      correct: correct,
      title: correct ? 'Well spotted!' : 'Not quite',
      explanation: correct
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
    setState(() => _asking = false);
    if (_questionIndex + 1 >= questions.length) {
      setState(() => _done = true);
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
    final allFound = _found.length >= words.length;
    final total = words.length + questions.length;
    final progress = (_found.length + _hits) / (total == 0 ? 1 : total);

    return GameShell(
      def: def,
      session: widget.session,
      round: _questionIndex,
      totalRounds: questions.isEmpty ? 1 : questions.length,
      hintsLeft: _hintsLeft,
      hintLabel: 'Hint',
      onHintPressed: _hint,
      onExit: widget.onExit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.block['title'] ?? 'Word Search'}',
            style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.sm),
          Text(
            'Touch and slide across the letters to spell each word. You can also tap letters if needed.',
            style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkMuted),
          ),
          const SizedBox(height: QTalesSpace.md),
          _wordList(),
          const SizedBox(height: QTalesSpace.md),
          _gridView(),
          if (_status.isNotEmpty) ...[
            const SizedBox(height: QTalesSpace.sm),
            Text(
              _status,
              style: QTalesType.bodySmall.copyWith(
                color: _statusCorrect
                    ? QTalesColors.greenInk
                    : QTalesColors.inkSoft,
              ),
            ),
          ],
          const SizedBox(height: QTalesSpace.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _selection.isEmpty ? null : _clearSelection,
                  icon: const Icon(Icons.backspace_outlined, size: 18),
                  label: const Text('Clear letters'),
                ),
              ),
            ],
          ),
          const SizedBox(height: QTalesSpace.md),
          StorybookProgressRail(value: progress, height: 9),
          if (_asking && _questionIndex < questions.length) ...[
            const SizedBox(height: QTalesSpace.lg),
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
          ] else if (!allFound) ...[
            const SizedBox(height: QTalesSpace.sm),
            Text(
              'Find all ${words.length} words to open the questions.',
              style: QTalesType.caption.copyWith(color: QTalesColors.inkMuted),
            ),
          ],
        ],
      ),
    );
  }

  Widget _wordList() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final w in words)
          Builder(
            builder: (context) {
              final word = '${w['word']}'.toUpperCase();
              final done = _found.contains(word);
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: done ? QTalesColors.successSoft : QTalesColors.cream,
                  borderRadius: BorderRadius.circular(QTalesRadius.pill),
                  border: Border.all(
                    color: done ? QTalesColors.success : QTalesColors.border,
                    width: 1.4,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      done ? Icons.check_circle_rounded : Icons.circle_outlined,
                      size: 15,
                      color: done
                          ? QTalesColors.greenInk
                          : QTalesColors.inkMuted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      word,
                      style: QTalesType.label.copyWith(
                        color: done
                            ? QTalesColors.greenInk
                            : QTalesColors.inkStrong,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _gridView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Every tile carries a 1.2 px margin on each side, so the cell size
        // must leave room for those margins; otherwise the row is always
        // 2.4 * grid.size wider than the space it was given.
        _cellSize = (constraints.maxWidth / grid.size - 2.4).clamp(18.0, 40.0);
        final gridWidth = grid.size * (_cellSize + 2.4);
        final gridHeight = gridWidth;
        // Primary: continuous drag/swipe selection (touch hold+slide, mouse drag).
        // Listener receives pointer events over the grid; we prevent scroll/arena
        // issues by handling hit-testing ourselves. Tap (no movement) is treated as
        // a single-cell selection attempt on release for accessibility fallback,
        // but drag is the primary interaction.
        return Center(
          child: SizedBox(
            key: _gridKey,
            width: gridWidth,
            height: gridHeight,
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) {
                if (_asking || _done) return;
                // Claim for drag in active selection? We track by pointer.
                if (_dragPointer != null) return;
                _dragPointer = e.pointer;
                final local = e.localPosition;
                _dragStart(local);
              },
              onPointerMove: (e) {
                if (e.pointer != _dragPointer) return;
                _dragUpdate(e.localPosition);
              },
              onPointerUp: (e) {
                if (e.pointer != _dragPointer) return;
                _dragPointer = null;
                // Validate on release (drag or tap-up).
                _dragEnd();
              },
              onPointerCancel: (e) {
                if (e.pointer != _dragPointer) return;
                _dragPointer = null;
                setState(() {
                  _selection.clear();
                  _missCounted = false;
                });
              },
              child: GestureDetector(
                // Absorb vertical drags during selection to reduce scroll interference.
                onVerticalDragStart: _asking || _done ? null : (_) {},
                onVerticalDragUpdate: _asking || _done ? null : (_) {},
                onVerticalDragEnd: _asking || _done ? null : (_) {},
                behavior: HitTestBehavior.translucent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var r = 0; r < grid.size; r++)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var c = 0; c < grid.size; c++) _cell(r, c, _cellSize),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _cell(int row, int column, double size) {
    final selected = _selection.any((c) => c.row == row && c.column == column);
    final found = _isFoundCell(row, column);
    final bg = selected
        ? QTalesColors.goldSoft
        : found
            ? QTalesColors.successSoft
            : QTalesColors.surface;
    final border = selected
        ? QTalesColors.goldDeep
        : found
            ? QTalesColors.success
            : QTalesColors.border;
    return Semantics(
      button: true,
      label: 'Letter ${grid.letterAt(row, column)}${found ? ", found" : selected ? ", selected" : ""}',
      child: Container(
        key: ValueKey('word-search-$row-$column'),
        width: size,
        height: size,
        margin: const EdgeInsets.all(1.2),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(bg, Colors.white, 0.35)!, bg],
          ),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: border, width: selected || found ? 2.0 : 1.1),
          boxShadow: selected || found
              ? [BoxShadow(color: (selected ? QTalesColors.gold : QTalesColors.success).withValues(alpha: 0.22), blurRadius: 4, offset: const Offset(0, 1))]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          grid.letterAt(row, column),
          style: QTalesType.label.copyWith(
            color: found ? QTalesColors.greenInk : QTalesColors.inkStrong,
            fontSize: (size * 0.42).clamp(11.0, 15.0),
            fontWeight: selected || found ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ),
    );
  }

  bool _isFoundCell(int row, int column) {
    for (final word in _found) {
      final cells = grid.placements[word];
      if (cells == null) continue;
      for (final c in cells) {
        if (c.row == row && c.column == column) return true;
      }
    }
    return false;
  }
}
