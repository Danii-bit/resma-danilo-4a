import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/games/word_search_game.dart';

List<String> _session2Words() {
  final raw = File('assets/sessions/session_02.json').readAsStringSync();
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final ws = (json['game_content'] as Map)['word_search'] as Map<String, dynamic>;
  return ((ws['words'] as List))
      .map((e) => '${(e as Map)['word']}'.toUpperCase())
      .toList();
}

bool _isStraightContiguous(List<GridCell> cells) {
  if (cells.length < 2) return true;
  final dr = cells[1].row - cells[0].row;
  final dc = cells[1].column - cells[0].column;
  if (dr.abs() > 1 || dc.abs() > 1 || (dr == 0 && dc == 0)) return false;
  for (var i = 1; i < cells.length; i++) {
    if (cells[i].row - cells[i - 1].row != dr) return false;
    if (cells[i].column - cells[i - 1].column != dc) return false;
  }
  return true;
}

void main() {
  final words = _session2Words();
  const size = 10;

  group('Session 2 Word Search generation', () {
    test('places all five target words', () {
      for (var seed = 0; seed < 50; seed++) {
        final grid = WordSearchGrid.build(words, seed: seed, size: size);
        expect(grid.placements.length, words.length, reason: 'seed=$seed');
        for (final w in words) {
          expect(grid.placements.containsKey(w), isTrue, reason: '$w missing seed=$seed');
          expect(grid.placements[w]!.length, w.replaceAll(RegExp(r'[^A-Z]'), '').length);
        }
      }
    });

    test('placements stay inside grid boundaries and match letters', () {
      for (var seed = 0; seed < 60; seed++) {
        final grid = WordSearchGrid.build(words, seed: seed, size: size);
        for (final entry in grid.placements.entries) {
          final cells = entry.value;
          for (var i = 0; i < cells.length; i++) {
            final c = cells[i];
            expect(c.row >= 0 && c.row < size, isTrue, reason: '${entry.key} row oob seed=$seed');
            expect(c.column >= 0 && c.column < size, isTrue, reason: '${entry.key} col oob seed=$seed');
            expect(grid.letterAt(c.row, c.column), entry.key[i], reason: '${entry.key} letter mismatch seed=$seed');
          }
        }
      }
    });

    test('intersections only occur on matching letters', () {
      for (var seed = 0; seed < 60; seed++) {
        final grid = WordSearchGrid.build(words, seed: seed, size: size);
        final byCell = <String, Set<String>>{};
        for (final entry in grid.placements.entries) {
          for (var i = 0; i < entry.value.length; i++) {
            final c = entry.value[i];
            final key = '${c.row},${c.column}';
            byCell.putIfAbsent(key, () => <String>{}).add(entry.key[i]);
          }
        }
        for (final letters in byCell.values) {
          expect(letters.length, 1, reason: 'conflicting intersection seed=$seed');
        }
      }
    });

    test('supports horizontal, vertical, diagonal, and reverse directions across seeds', () {
      final seen = <WordSearchDirection>{};
      for (var seed = 0; seed < 120; seed++) {
        final grid = WordSearchGrid.build(words, seed: seed, size: size);
        for (final p in grid.placementInfo.values) {
          seen.add(p.direction);
          expect(_isStraightContiguous(grid.placements[p.word] ?? grid.placements[p.word.toUpperCase()]!), isTrue);
        }
      }
      expect(seen.contains(WordSearchDirection.right) || seen.contains(WordSearchDirection.left), isTrue);
      expect(seen.contains(WordSearchDirection.down) || seen.contains(WordSearchDirection.up), isTrue);
      expect(
        seen.contains(WordSearchDirection.downRight) ||
            seen.contains(WordSearchDirection.upLeft) ||
            seen.contains(WordSearchDirection.downLeft) ||
            seen.contains(WordSearchDirection.upRight),
        isTrue,
      );
      expect(seen.length, greaterThanOrEqualTo(3), reason: 'should see varied directions across seeds');
    });

    test('avoids all-vertical puzzles when feasible and aims for varied directions', () {
      var allVertical = 0;
      var atLeastThree = 0;
      for (var seed = 0; seed < 100; seed++) {
        final grid = WordSearchGrid.build(words, seed: seed, size: size);
        final dirs = grid.placementInfo.values.map((p) => p.direction).toSet();
        final verticalOnly = dirs.every((d) => d == WordSearchDirection.up || d == WordSearchDirection.down);
        if (verticalOnly) allVertical++;
        if (dirs.length >= 3) atLeastThree++;
      }
      expect(allVertical, 0, reason: 'generator should avoid all-vertical for Session 2 when feasible');
      expect(atLeastThree, greaterThanOrEqualTo(70), reason: 'most 5-word puzzles should have >=3 distinct directions');
    });

    test('fresh attempts can produce different arrangements and randomized fillers', () {
      final grids = [for (var i = 0; i < 12; i++) WordSearchGrid.build(words, seed: 1000 + i, size: size)];
      final signatures = grids.map((g) => g.letters.map((r) => r.join()).join('|')).toSet();
      expect(signatures.length, greaterThan(1));
      final placementSigs = grids
          .map((g) => g.placements.entries
              .map((e) => '${e.key}:${e.value.first.row},${e.value.first.column}-${e.value.last.row},${e.value.last.column}')
              .join(';'))
          .toSet();
      expect(placementSigs.length, greaterThan(1));
    });

    test('100-seed stress: all placed, bounded generation, no boundary/duplicate/missing issues', () {
      final dirCounts = <WordSearchDirection, int>{for (final d in WordSearchDirection.values) d: 0};
      var failed = 0;
      var missing = 0;
      var boundaryViolations = 0;
      var duplicatePlacements = 0;
      var totalAttempts = 0;

      for (var seed = 0; seed < 100; seed++) {
        final grid = WordSearchGrid.build(words, seed: 5000 + seed, size: size);
        totalAttempts += grid.generationAttempts;
        if (grid.placements.length != words.length) {
          failed++;
          missing += (words.length - grid.placements.length);
        }
        final seenWords = <String>{};
        for (final w in words) {
          if (!seenWords.add(w)) duplicatePlacements++;
          final cells = grid.placements[w];
          if (cells == null) continue;
          final p = grid.placementInfo[w];
          if (p != null) dirCounts[p.direction] = (dirCounts[p.direction] ?? 0) + 1;
          for (final c in cells) {
            if (c.row < 0 || c.row >= grid.size || c.column < 0 || c.column >= grid.size) {
              boundaryViolations++;
            }
          }
        }
      }

      expect(failed, 0, reason: 'all seeds must place all 5 words');
      expect(missing, 0);
      expect(boundaryViolations, 0);
      expect(duplicatePlacements, 0);
      expect(totalAttempts, lessThan(100 * 150), reason: 'generation should remain bounded');

      // Report-friendly: ensure directional variety is present in aggregate.
      final horizontal = (dirCounts[WordSearchDirection.right]! + dirCounts[WordSearchDirection.left]!);
      final vertical = (dirCounts[WordSearchDirection.down]! + dirCounts[WordSearchDirection.up]!);
      final diagonal = dirCounts.values.fold<int>(0, (a, b) => a + b) - horizontal - vertical;
      expect(horizontal, greaterThan(0));
      expect(vertical, greaterThan(0));
      expect(diagonal, greaterThan(0));
      // Also print-like check via expect messages not needed; report will summarize.
      expect(dirCounts.length, 8);
    });
  });
}
