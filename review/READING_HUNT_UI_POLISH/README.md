# Reading Hunt UI Polish - Verification Notes

## Scope (visual-only)
- Preserved: question flow, answer validation, scoring, hints, rounds, and existing gameplay functionality.
- No educational question content, game mechanics, or scoring changed.

## Changes
- `lib/ui/game_art.dart`: replaced Reading Hunt option rendering with polished 2D storybook illustrations (`PropIconPainter`/`PropCardPainter`) for Basket, Coins, Fish, House, Tree, Vegetables, Vendors, Sign, with consistent outlines, soft shading, highlights, depth, and readable fallbacks. `PaintedProp` now provides balanced icon-to-text layout, subtle borders/shadows, and comfortable touch targets.
- `lib/games/reading_hunt_game.dart`: uses polished `PaintedProp` option cards with compact spacing while preserving tap/answer behavior.
- `lib/ui/game_thumbnails.dart`: added a meaningful illustrated `reading_hunt` thumbnail (clue card + magnifying glass + answer tokens) consistent with Q-Tales style.
- `lib/games/choice_round_game.dart`: subtle clue-card visual polish (refined hierarchy/spacing/accent icon) without changing mechanics or counters.

## Progression isolation
- No changes to official Sessions 1-8, 80% threshold, scores/attempts, learner records, or Partner Mode attribution.
- Temporary Adventure Games unlock remains controlled by `kTemporaryUnlockAllAdventureGamesForTesting` in `lib/screens/games_screen.dart` (currently `true` for live testing).

## Disable temporary Adventure Games unlock
1. Open `lib/screens/games_screen.dart`.
2. Set `const bool kTemporaryUnlockAllAdventureGamesForTesting = false;`
3. Hot restart/rebuild. Adventure Games Practice Library will return to normal content-gated availability while keeping Story 9 practice access isolated to its existing rules.

## Validation
- `flutter analyze`: No issues found.
- `flutter test test/adventure_games_practice_library_test.dart --plain-name "Reading Hunt"`: All tests passed.
- `flutter test test/adventure_games_practice_library_test.dart`: 10/10 passed in isolation.
- Temporary debug test run confirmed Story 9 Reading Hunt completes all 4 rounds to results with current UI (debug file removed; not committed).

## Browser verification / screenshots
- Chrome debug run launched for inspection: `flutter run -d chrome --web-port=7357` (logs: `review/READING_HUNT_UI_POLISH/chrome_run.log`, `chrome_run_err.log`).
- Genuine before/after browser screenshots could not be auto-captured in this environment. Before-state reference is preserved in checkpoint `review/checkpoints/PRE_READING_HUNT_UI_POLISH_20261111-145131.zip`. After-state manual capture steps:
  1. Open the running app in Chrome.
  2. Navigate to Adventure Games Practice Library.
  3. Launch Reading Hunt (Story 9, "The Whispering River").
  4. Capture clue card + option cards (including Basket/Coins/Fish/House/Tree/Vegetables/Vendors/Sign as they appear), round indicator, and feedback/result states.
  5. Save as `review/READING_HUNT_UI_POLISH/reading_hunt_after_*.png` (and compare against pre-checkpoint UI if needed).
