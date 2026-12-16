import 'dart:math';

import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

import 'answer_shuffle.dart';
import 'game_shell.dart';
import '../services/game_session.dart';

/// One square of the Word Hunt letter grid.
class HuntCell {
  final int row;
  final int column;

  const HuntCell(this.row, this.column);

  @override
  bool operator ==(Object other) =>
      other is HuntCell && other.row == row && other.column == column;

  @override
  int get hashCode => row * 31 + column;
}

/// The letter grid used by Word Hunt.
///
/// Every target word is placed in a straight, contiguous line: across, down,
/// diagonally, or in the reverse of any of those directions. The grid is built
/// from a seed so a run can be reproduced exactly in a test.
class WordHuntGrid {
  final int size;
  final List<List<String>> letters;
  final Map<String, List<HuntCell>> placements;

  WordHuntGrid({
    required this.size,
    required this.letters,
    required this.placements,
  });

  static const List<(int, int)> _directions = [
    (0, 1),
    (1, 0),
    (1, 1),
    (1, -1),
    (0, -1),
    (-1, 0),
    (-1, 1),
    (-1, -1),
  ];

  /// Builds a grid that hides every word.
  ///
  /// The requested size is tried first, then slightly larger grids so that
  /// long words always have room. If a size cannot fit every word, the next
  /// size is attempted; the build only fails if even the larger grids cannot
  /// hold the supplied vocabulary.
  factory WordHuntGrid.build(
    List<String> words, {
    int? seed,
    int size = 12,
  }) {
    final cleaned = <String>[];
    for (final word in words) {
      final letters = word.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
      if (letters.isNotEmpty) cleaned.add(letters);
    }

    final baseSeed = seed ?? 20261109;
    for (var extra = 0; extra <= 2; extra++) {
      final candidateSize = size + extra;
      for (var attempt = 0; attempt < 80; attempt++) {
        final rnd = Random(baseSeed + attempt * 7919 + extra * 104729);
        final grid = List<List<String>>.generate(
          candidateSize,
          (_) => List<String>.filled(candidateSize, ''),
          growable: false,
        );
        final placements = <String, List<HuntCell>>{};

        // Long words first so they have the most room. Equal-length words are
        // ordered deterministically for reproducible puzzles.
        final ordered = [...cleaned]..sort((a, b) {
            final byLength = b.length.compareTo(a.length);
            return byLength != 0 ? byLength : a.compareTo(b);
          });

        var placedAll = true;
        for (final word in ordered) {
          final cells = _placeWord(grid, word, candidateSize, rnd);
          if (cells == null) {
            placedAll = false;
            break;
          }
          placements[word] = cells;
        }
        if (!placedAll) continue;

        const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
        for (var r = 0; r < candidateSize; r++) {
          for (var c = 0; c < candidateSize; c++) {
            if (grid[r][c].isEmpty) {
              grid[r][c] = alphabet[rnd.nextInt(alphabet.length)];
            }
          }
        }
        return WordHuntGrid(
          size: candidateSize,
          letters: grid,
          placements: placements,
        );
      }
    }
    throw StateError(
      'Could not build a Word Hunt grid for: ${cleaned.join(', ')}',
    );
  }

  static List<HuntCell>? _placeWord(
    List<List<String>> grid,
    String word,
    int size,
    Random rnd,
  ) {
    for (var attempt = 0; attempt < 500; attempt++) {
      final direction = _directions[rnd.nextInt(_directions.length)];
      final row = rnd.nextInt(size);
      final column = rnd.nextInt(size);
      final cells = <HuntCell>[];
      var fits = true;

      for (var i = 0; i < word.length; i++) {
        final r = row + direction.$1 * i;
        final c = column + direction.$2 * i;
        if (r < 0 || r >= size || c < 0 || c >= size) {
          fits = false;
          break;
        }
        final existing = grid[r][c];
        if (existing.isNotEmpty && existing != word[i]) {
          fits = false;
          break;
        }
        cells.add(HuntCell(r, c));
      }
      if (!fits) continue;

      for (var i = 0; i < word.length; i++) {
        grid[cells[i].row][cells[i].column] = word[i];
      }
      return cells;
    }
    return null;
  }

  String letterAt(int row, int column) => letters[row][column];
}

/// Word Hunt - session 4's PLAY game.
///
/// The learner traces a straight, contiguous path across the letter grid with
/// a hold-and-slide gesture (or a mouse drag on the web). Releasing submits the
/// traced word. Every one of the five story words must be found before the
/// five single-attempt story questions open. Finding words does not add scored
/// items; only the comprehension questions are scored, exactly as before.
class WordHuntGame extends StatefulWidget {
  final Map<String, dynamic> block;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;
  final int? seed;

  /// Test hook for a hand-built grid, mirroring Word Search.
  @visibleForTesting
  final WordHuntGrid? grid;

  const WordHuntGame({
    super.key,
    required this.block,
    required this.session,
    required this.onComplete,
    required this.onExit,
    this.seed,
    this.grid,
  });

  @override
  State<WordHuntGame> createState() => _WordHuntGameState();
}

class _WordHuntGameState extends State<WordHuntGame> {
  late final List<Map<String, dynamic>> words;
  late final List<Map<String, dynamic>> questions;
  late final WordHuntGrid grid;
  late final int _attemptSeed;

  /// The words already found, keyed by the upper-case word text.
  final Set<String> _found = {};

  /// The exact path the learner traced for each found word, so the highlight
  /// stays on the path they actually selected (even if filler letters happen
  /// to spell the same word elsewhere).
  final Map<String, List<HuntCell>> _foundPaths = {};

  List<HuntCell> _selection = [];
  Map<String, dynamic>? _lastFound;
  String _status = '';
  Color _statusColor = QTalesColors.inkSoft;
  IconData _statusIcon = Icons.info_outline_rounded;

  int _questionIndex = 0;
  int _hintsLeft = 3;
  bool _asking = false;
  bool _done = false;
  bool _answering = false;
  final Map<int, ShuffledOptions> _qOpts = {};

  // Continuous drag-to-select. A tap with no movement is an accessible
  // fallback that extends the path one letter at a time.
  double _cellSize = 26;
  int? _dragPointer;
  bool _dragMoved = false;
  HuntCell? _dragStartCell;

  @override
  void initState() {
    super.initState();
    words = _list(widget.block['words']);
    questions = _list(widget.block['questions']);
    _attemptSeed = widget.seed ?? (DateTime.now().microsecondsSinceEpoch ^ words.length * 9973);
    final size = (widget.block['grid_size'] as num?)?.toInt() ?? 12;
    grid =
        widget.grid ??
        WordHuntGrid.build(
          words.map((w) => '${w['word'] ?? ''}').toList(),
          seed: _attemptSeed,
          size: size,
        );
  }

  List<Map<String, dynamic>> _list(Object? value) {
    if (value is! List) return const [];
    return value
        .map(
          (e) => Map<String, dynamic>.from(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  bool _inBounds(HuntCell cell) =>
      cell.row >= 0 &&
      cell.row < grid.size &&
      cell.column >= 0 &&
      cell.column < grid.size;

  /// Appends every intermediate cell between the current path and [target].
  ///
  /// The direction is fixed by the first two cells. A target that is not on
  /// the same straight ray is ignored, so a fast or accidental jump can never
  /// add a disconnected letter.
  void _extendTo(HuntCell target) {
    if (_selection.isEmpty) {
      if (_inBounds(target)) _selection.add(target);
      return;
    }
    if (_selection.last == target || _selection.contains(target)) return;

    final start = _selection.first;
    if (_selection.length == 1) {
      final deltaRow = target.row - start.row;
      final deltaColumn = target.column - start.column;
      final straight =
          deltaRow == 0 ||
          deltaColumn == 0 ||
          deltaRow.abs() == deltaColumn.abs();
      if (!straight) return;
      final stepRow = deltaRow.sign;
      final stepColumn = deltaColumn.sign;
      final steps = max(deltaRow.abs(), deltaColumn.abs());
      final additions = <HuntCell>[];
      for (var i = 1; i <= steps; i++) {
        final cell = HuntCell(
          start.row + stepRow * i,
          start.column + stepColumn * i,
        );
        if (!_inBounds(cell) || _selection.contains(cell)) return;
        additions.add(cell);
      }
      _selection.addAll(additions);
      return;
    }

    final first = _selection[0];
    final second = _selection[1];
    final stepRow = second.row - first.row;
    final stepColumn = second.column - first.column;
    final last = _selection.last;
    final deltaRow = target.row - last.row;
    final deltaColumn = target.column - last.column;

    int steps;
    if (stepRow == 0) {
      if (deltaRow != 0 || stepColumn == 0 || deltaColumn % stepColumn != 0) {
        return;
      }
      steps = deltaColumn ~/ stepColumn;
    } else if (stepColumn == 0) {
      if (deltaColumn != 0 || deltaRow % stepRow != 0) return;
      steps = deltaRow ~/ stepRow;
    } else {
      if (deltaRow % stepRow != 0 || deltaColumn % stepColumn != 0) return;
      final rowSteps = deltaRow ~/ stepRow;
      final columnSteps = deltaColumn ~/ stepColumn;
      if (rowSteps != columnSteps) return;
      steps = rowSteps;
    }
    if (steps <= 0) return;

    final additions = <HuntCell>[];
    for (var i = 1; i <= steps; i++) {
      final cell = HuntCell(
        last.row + stepRow * i,
        last.column + stepColumn * i,
      );
      if (!_inBounds(cell) || _selection.contains(cell)) return;
      additions.add(cell);
    }
    _selection.addAll(additions);
  }

  HuntCell? _cellAtLocal(Offset local) {
    // Matches _gridView: each cell is (cell x cell) with a 1.2 px margin on
    // every side, so the stride between cell origins is cellSize + 2.4.
    const margin = 1.2;
    final stride = _cellSize + margin * 2;
    final column = (local.dx / stride).floor();
    final row = (local.dy / stride).floor();
    if (row < 0 || row >= grid.size || column < 0 || column >= grid.size) {
      return null;
    }
    final inX = local.dx - column * stride;
    final inY = local.dy - row * stride;
    if (inX < margin ||
        inX > margin + _cellSize ||
        inY < margin ||
        inY > margin + _cellSize) {
      return null;
    }
    return HuntCell(row, column);
  }

  void _dragStart(Offset local) {
    if (_asking || _done) return;
    _dragMoved = false;
    _dragStartCell = _cellAtLocal(local);
  }

  void _beginDragPath(HuntCell cell) {
    final start = _dragStartCell;
    if (start == null) return;
    setState(() {
      _selection = [start];
      _status = '';
      _extendTo(cell);
    });
  }

  void _dragUpdate(Offset local) {
    if (_asking || _done) return;
    final cell = _cellAtLocal(local);
    if (cell == null) return;

    if (_dragStartCell != null && !_dragMoved) {
      if (cell == _dragStartCell) return;
      _dragMoved = true;
      _beginDragPath(cell);
      return;
    }
    if (!_dragMoved) return;
    if (_selection.isNotEmpty && _selection.last == cell) return;
    setState(() {
      _status = '';
      _extendTo(cell);
    });
  }

  void _dragEnd() {
    if (_asking || _done) return;
    final start = _dragStartCell;
    final moved = _dragMoved;
    _dragStartCell = null;
    _dragMoved = false;

    if (!moved) {
      // A tap with no movement is the accessible fallback: add one letter and
      // check it. A single letter is not treated as a completed wrong word.
      if (start != null) _tapExtend(start);
      return;
    }
    _validateSelection();
  }

  /// Accessible/tap fallback. Tapping a letter extends the current straight
  /// path by one cell; tapping elsewhere starts a fresh path.
  void _tapExtend(HuntCell cell) {
    if (_asking || _done) return;
    if (_selection.contains(cell)) {
      if (_selection.isNotEmpty && _selection.last == cell) {
        _validateSelection(fromTap: true);
      }
      return;
    }
    setState(() {
      _status = '';
      if (_selection.isEmpty) {
        _selection.add(cell);
      } else {
        final before = _selection.length;
        _extendTo(cell);
        if (_selection.length == before) {
          _selection = [cell];
        }
      }
    });
    _validateSelection(fromTap: true);
  }

  void _validateSelection({bool fromTap = false}) {
    if (_selection.isEmpty || _asking || _done) return;

    final spelled = _selection
        .map((cell) => grid.letterAt(cell.row, cell.column))
        .join()
        .toUpperCase();
    final reversed = spelled.split('').reversed.join();

    Map<String, dynamic>? matched;
    for (final word in words) {
      final target = '${word['word']}'.toUpperCase();
      if (target == spelled || target == reversed) {
        matched = word;
        break;
      }
    }

    if (matched != null) {
      final key = '${matched['word']}'.toUpperCase();
      if (_found.contains(key)) {
        setState(() {
          _selection = [];
          _statusColor = QTalesColors.primary;
          _statusIcon = Icons.info_outline_rounded;
          _status = 'You already found $key.';
        });
        return;
      }

      final path = List<HuntCell>.from(_selection);
      setState(() {
        _found.add(key);
        _foundPaths[key] = path;
        _lastFound = matched;
        _selection = [];
        _statusColor = QTalesColors.success;
        _statusIcon = Icons.check_circle_rounded;
        if (_found.length >= words.length) {
          _status = questions.isEmpty
              ? 'You found every word in the hunt!'
              : 'You found every word! Now answer the story questions.';
        } else {
          _status = 'You found $key!';
        }
      });

      if (!widget.session.skills.contains('vocabulary')) {
        widget.session.skills.add('vocabulary');
      }

      if (_found.length >= words.length) {
        if (questions.isEmpty) {
          setState(() => _done = true);
          widget.onComplete();
        } else {
          setState(() {
            _asking = true;
            _questionIndex = 0;
          });
        }
      }
      return;
    }

    final isPrefix = words.any((word) {
      final target = '${word['word']}'.toUpperCase();
      if (_found.contains(target)) return false;
      final backwards = target.split('').reversed.join();
      return target.startsWith(spelled) || backwards.startsWith(spelled);
    });

    if (fromTap && (spelled.length == 1 || isPrefix)) {
      if (isPrefix && spelled.length >= 2) {
        setState(() {
          _statusColor = QTalesColors.goldDeep;
          _statusIcon = Icons.touch_app_rounded;
          _status = 'Keep going — the word is not complete yet.';
        });
      }
      return;
    }

    if (!fromTap && isPrefix) {
      setState(() {
        _selection = [];
        _statusColor = QTalesColors.goldDeep;
        _statusIcon = Icons.touch_app_rounded;
        _status =
            'That is not the whole word yet. Trace the full word and release.';
      });
      return;
    }

    if (_selection.length < 2) {
      if (fromTap) return;
      setState(() => _selection = []);
      return;
    }

    setState(() {
      _selection = [];
      _statusColor = QTalesColors.danger;
      _statusIcon = Icons.error_outline_rounded;
      _status = 'That path does not spell one of the target words. Try again.';
    });
  }

  void _clearSelection() {
    if (_asking || _done) return;
    setState(() {
      _selection = [];
      _status = '';
    });
  }

  String _describeDirection(List<HuntCell> cells) {
    final deltaRow = cells.last.row - cells.first.row;
    final deltaColumn = cells.last.column - cells.first.column;
    if (deltaRow == 0) {
      return deltaColumn > 0 ? 'across to the right' : 'across to the left';
    }
    if (deltaColumn == 0) {
      return deltaRow > 0 ? 'down the grid' : 'up the grid';
    }
    if (deltaRow > 0 && deltaColumn > 0) {
      return 'diagonally down and right';
    }
    if (deltaRow > 0 && deltaColumn < 0) {
      return 'diagonally down and left';
    }
    if (deltaRow < 0 && deltaColumn > 0) {
      return 'diagonally up and right';
    }
    return 'diagonally up and left';
  }

  void _hint() {
    if (_hintsLeft <= 0 || _done) return;
    setState(() => _hintsLeft--);
    widget.session.useHint();

    if (_asking) {
      showGameFeedback(
        context,
        correct: false,
        title: 'Hint',
        explanation:
            'Read the question again and think about what happened in the '
            'story. Choose the answer that fits the whole story.',
        buttonLabel: 'Keep going',
      );
      return;
    }

    final remaining = words.where((word) {
      final key = '${word['word']}'.toUpperCase();
      return !_found.contains(key);
    }).toList();
    if (remaining.isEmpty) return;

    final word = remaining.first;
    final key = '${word['word']}'.toUpperCase();
    final cells = grid.placements[key];
    final clue = '${word['clue'] ?? ''}';
    final direction = cells == null || cells.length < 2
        ? ''
        : ' and runs ${_describeDirection(cells)}';
    final location = cells == null
        ? 'Look for $key in the grid.'
        : 'Look for $key. It starts at row ${cells.first.row + 1}, '
              'column ${cells.first.column + 1}$direction.';
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation: clue.isEmpty
          ? location
          : '$location\n\nStory clue: $clue',
      buttonLabel: 'Keep hunting',
    );
  }

  Future<void> _answerQuestion(int index) async {
    if (_answering || _done) return;
    final q = questions[_questionIndex];
    final options = _questionOptions(q);
    final correct = index == options.correctIndex;
    _answering = true;

    try {
      if (correct) {
        widget.session.hit();
      } else {
        widget.session.miss();
      }
      final skill = '${q['skill'] ?? 'inference'}';
      if (!widget.session.skills.contains(skill)) {
        widget.session.skills.add(skill);
      }

      final selectedText = index >= 0 && index < options.options.length
          ? options.options[index]
          : '';
      final correctText =
          options.correctIndex >= 0 &&
              options.correctIndex < options.options.length
          ? options.options[options.correctIndex]
          : '';
      await showGameFeedback(
        context,
        correct: correct,
        title: correct ? 'Correct!' : 'Not quite',
        explanation: correct
            ? '${q['explanation'] ?? ''}'
            : [
                if (selectedText.isNotEmpty) 'Your answer: $selectedText',
                if (correctText.isNotEmpty) 'Correct answer: $correctText',
                '${q['explanation'] ?? ''}',
              ].where((s) => s.isNotEmpty).join('\n\n'),
        buttonLabel: 'Continue',
      );
    } finally {
      _answering = false;
    }
    if (!mounted) return;

    // Single attempt: whether correct or incorrect, the learner continues.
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

  ShuffledOptions _questionOptions(Map<String, dynamic> q) {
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

  bool _isFoundCell(int row, int column) {
    for (final path in _foundPaths.values) {
      for (final cell in path) {
        if (cell.row == row && cell.column == column) return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.session.definition;
    final totalRounds = questions.isEmpty ? 1 : questions.length + 1;
    final round = _asking ? 1 + _questionIndex : 0;

    return GameShell(
      def: def,
      session: widget.session,
      round: round,
      totalRounds: totalRounds,
      hintsLeft: _hintsLeft,
      hintLabel: 'Hint',
      onHintPressed: _hint,
      onExit: widget.onExit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.block['title'] ?? 'Word Hunt'}',
            style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.xs),
          Text(
            'Trace each hidden word with your finger or mouse. '
            'Hold and slide across the letters, then release to check it.',
            style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkMuted),
          ),
          const SizedBox(height: QTalesSpace.md),
          if (_asking && _questionIndex < questions.length)
            _questionView()
          else if (_done)
            _doneView()
          else
            _huntView(),
        ],
      ),
    );
  }

  Widget _huntView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Find ${words.length} hidden words',
                style: QTalesType.titleSmall.copyWith(
                  color: QTalesColors.inkStrong,
                ),
              ),
            ),
            Text(
              'Found ${_found.length} of ${words.length} words.',
              style: QTalesType.caption.copyWith(
                color: QTalesColors.inkSoft,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: QTalesSpace.sm),
        StorybookProgressRail(
          value: words.isEmpty ? 0 : _found.length / words.length,
          height: 9,
        ),
        const SizedBox(height: QTalesSpace.sm),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (final word in words) _wordChip(word)],
        ),
        const SizedBox(height: QTalesSpace.md),
        _gridView(),
        if (_status.isNotEmpty) ...[
          const SizedBox(height: QTalesSpace.sm),
          _statusView(),
        ],
        if (_lastFound != null) ...[
          const SizedBox(height: QTalesSpace.sm),
          _meaningCard(_lastFound!),
        ],
        const SizedBox(height: QTalesSpace.sm),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _selection.isEmpty ? null : _clearSelection,
                icon: const Icon(Icons.backspace_outlined, size: 18),
                label: const Text('Clear path'),
              ),
            ),
          ],
        ),
        if (_found.length < words.length) ...[
          const SizedBox(height: QTalesSpace.xs),
          Text(
            'Find all ${words.length} words to open the story questions.',
            style: QTalesType.caption.copyWith(color: QTalesColors.inkMuted),
          ),
        ],
      ],
    );
  }

  Widget _wordChip(Map<String, dynamic> word) {
    final key = '${word['word']}'.toUpperCase();
    final found = _found.contains(key);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: found ? QTalesColors.successSoft : QTalesColors.cream,
        borderRadius: BorderRadius.circular(QTalesRadius.pill),
        border: Border.all(
          color: found ? QTalesColors.success : QTalesColors.border,
          width: 1.3,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            found ? Icons.check_circle_rounded : Icons.search_rounded,
            size: 14,
            color: found ? QTalesColors.greenInk : QTalesColors.inkMuted,
          ),
          const SizedBox(width: 4),
          Text(
            key,
            style: QTalesType.caption.copyWith(
              fontSize: 12.5,
              color: found ? QTalesColors.greenInk : QTalesColors.inkStrong,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _gridView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const margin = 1.2;
        const framePadding = 8.0;
        const frameBorder = 1.3;
        // The card has 8 px of padding and a 1.3 px border on each side; the
        // cell grid must fit inside that inner width, or the last column
        // overflows by the border width. Clamp keeps letters readable on
        // phones and caps the grid on wide desktop windows.
        _cellSize =
            ((constraints.maxWidth - (framePadding + frameBorder) * 2) /
                    grid.size -
                margin * 2)
            .clamp(14.0, 40.0);
        final gridWidth = grid.size * (_cellSize + margin * 2);

        return Center(
          child: Container(
            padding: const EdgeInsets.all(framePadding),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [QTalesColors.surface, QTalesColors.skyHaze],
              ),
              borderRadius: BorderRadius.circular(QTalesRadius.lg),
              border: Border.all(
                color: QTalesColors.borderStrong,
                width: 1.3,
              ),
              boxShadow: QTalesShadow.card,
            ),
            child: SizedBox(
              width: gridWidth,
              height: gridWidth,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (event) {
                  if (_asking || _done) return;
                  if (_dragPointer != null) return;
                  _dragPointer = event.pointer;
                  _dragStart(event.localPosition);
                },
                onPointerMove: (event) {
                  if (event.pointer != _dragPointer) return;
                  _dragUpdate(event.localPosition);
                },
                onPointerUp: (event) {
                  if (event.pointer != _dragPointer) return;
                  _dragPointer = null;
                  _dragEnd();
                },
                onPointerCancel: (event) {
                  if (event.pointer != _dragPointer) return;
                  _dragPointer = null;
                  _dragStartCell = null;
                  _dragMoved = false;
                  setState(() => _selection = []);
                },
                child: GestureDetector(
                  // Absorb vertical drags while tracing so the page does not
                  // scroll away under the learner's finger.
                  onVerticalDragStart: _asking || _done ? null : (_) {},
                  onVerticalDragUpdate: _asking || _done ? null : (_) {},
                  onVerticalDragEnd: _asking || _done ? null : (_) {},
                  behavior: HitTestBehavior.translucent,
                  child: Stack(
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var row = 0; row < grid.size; row++)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var column = 0; column < grid.size; column++)
                                  _cell(row, column, _cellSize, margin),
                              ],
                            ),
                        ],
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _HuntPathPainter(
                              cells: List<HuntCell>.from(_selection),
                              cellSize: _cellSize,
                              margin: margin,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _cell(int row, int column, double size, double margin) {
    final cell = HuntCell(row, column);
    final selected = _selection.contains(cell);
    final found = _isFoundCell(row, column);
    final background = selected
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
      label:
          'Letter ${grid.letterAt(row, column)}'
          '${found ? ', found' : selected ? ', selected' : ''}',
      child: Container(
        key: ValueKey('word-hunt-$row-$column'),
        width: size,
        height: size,
        margin: EdgeInsets.all(margin),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(background, Colors.white, 0.28)!, background],
          ),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: border,
            width: selected || found ? 2.0 : 1.0,
          ),
          boxShadow: selected || found
              ? [
                  BoxShadow(
                    color: (selected
                            ? QTalesColors.gold
                            : QTalesColors.success)
                        .withValues(alpha: 0.24),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          grid.letterAt(row, column),
          style: QTalesType.label.copyWith(
            color: found
                ? QTalesColors.greenInk
                : selected
                ? QTalesColors.goldInk
                : QTalesColors.inkStrong,
            fontSize: (size * 0.48).clamp(11.0, 16.0),
            fontWeight: selected || found ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _statusView() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: _statusColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(QTalesRadius.sm),
        border: Border.all(color: _statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_statusIcon, size: 18, color: _statusColor),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              _status,
              style: QTalesType.bodySmall.copyWith(
                color: _statusColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _meaningCard(Map<String, dynamic> word) {
    final clue = '${word['clue'] ?? ''}';
    return StorybookCard(
      ornament: false,
      color: QTalesColors.successSoft,
      borderColor: QTalesColors.success,
      padding: const EdgeInsets.all(QTalesSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: QTalesColors.success,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: QTalesColors.inkOnDark,
              size: 21,
            ),
          ),
          const SizedBox(width: QTalesSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${word['word']}'.toUpperCase(),
                  style: QTalesType.titleSmall.copyWith(
                    color: QTalesColors.greenInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${word['meaning'] ?? ''}',
                  style: QTalesType.bodySmall.copyWith(
                    color: QTalesColors.greenInk,
                  ),
                ),
                if (clue.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    'In the story: $clue',
                    style: QTalesType.caption.copyWith(
                      color: QTalesColors.greenInk.withValues(alpha: 0.82),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _questionView() {
    final question = questions[_questionIndex];
    final options = _questionOptions(question);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StorybookCard(
          ornament: false,
          padding: const EdgeInsets.all(QTalesSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'STORY QUESTION ${_questionIndex + 1} OF ${questions.length}',
                style: QTalesType.overline.copyWith(
                  color: QTalesColors.primary,
                ),
              ),
              const SizedBox(height: QTalesSpace.xs),
              Text(
                '${question['prompt'] ?? ''}',
                style: QTalesType.title.copyWith(
                  color: QTalesColors.inkStrong,
                ),
              ),
              const SizedBox(height: QTalesSpace.sm),
              Text(
                'Choose one answer. You will see the correct answer after you '
                'choose.',
                style: QTalesType.caption.copyWith(
                  color: QTalesColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: QTalesSpace.md),
        for (var i = 0; i < options.options.length; i++)
          optionCard(
            options.options[i],
            onTap: _done ? null : () => _answerQuestion(i),
            letter: i,
          ),
      ],
    );
  }

  Widget _doneView() {
    return StorybookCard(
      ornament: false,
      color: QTalesColors.successSoft,
      borderColor: QTalesColors.success,
      padding: const EdgeInsets.all(QTalesSpace.lg),
      child: Column(
        children: [
          const Icon(
            Icons.celebration_rounded,
            color: QTalesColors.greenInk,
            size: 42,
          ),
          const SizedBox(height: QTalesSpace.sm),
          Text(
            'You found every word in the hunt!',
            textAlign: TextAlign.center,
            style: QTalesType.title.copyWith(color: QTalesColors.greenInk),
          ),
          const SizedBox(height: QTalesSpace.xs),
          Text(
            'Great work reading the story clues and tracing each word.',
            textAlign: TextAlign.center,
            style: QTalesType.bodySmall.copyWith(
              color: QTalesColors.greenInk,
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws the live gold trail behind/over the selected letters.
class _HuntPathPainter extends CustomPainter {
  final List<HuntCell> cells;
  final double cellSize;
  final double margin;

  const _HuntPathPainter({
    required this.cells,
    required this.cellSize,
    required this.margin,
  });

  Offset _center(HuntCell cell) {
    final stride = cellSize + margin * 2;
    return Offset(
      margin + cellSize / 2 + cell.column * stride,
      margin + cellSize / 2 + cell.row * stride,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (cells.length < 2) return;
    final path = Path();
    final first = _center(cells.first);
    path.moveTo(first.dx, first.dy);
    for (var i = 1; i < cells.length; i++) {
      final point = _center(cells[i]);
      path.lineTo(point.dx, point.dy);
    }

    final glow = Paint()
      ..color = QTalesColors.gold.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = cellSize * 0.34
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final line = Paint()
      ..color = QTalesColors.goldDeep.withValues(alpha: 0.58)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(2.0, cellSize * 0.10)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, glow);
    canvas.drawPath(path, line);
    canvas.drawCircle(
      _center(cells.first),
      cellSize * 0.17,
      Paint()..color = QTalesColors.goldDeep.withValues(alpha: 0.82),
    );
    canvas.drawCircle(
      _center(cells.last),
      cellSize * 0.23,
      Paint()..color = QTalesColors.goldDeep.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant _HuntPathPainter oldDelegate) {
    if (oldDelegate.cellSize != cellSize ||
        oldDelegate.margin != margin ||
        oldDelegate.cells.length != cells.length) {
      return true;
    }
    for (var i = 0; i < cells.length; i++) {
      if (oldDelegate.cells[i] != cells[i]) return true;
    }
    return false;
  }
}
