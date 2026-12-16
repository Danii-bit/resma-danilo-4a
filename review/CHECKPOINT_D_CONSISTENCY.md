# Checkpoint D — Application-wide Visual Consistency

**Date:** 2026-10-21
**Scope:** every screen brought onto the design system, and a full photographic
sweep to prove it.
**Status:** implemented, running, verified.

---

## 1. What was still inconsistent, and what I did

A grep for stock Material across `lib/` found the remainder of the problem
**after** Checkpoint C:

| Left over | Fix |
|---|---|
| **Eight mini-games used stock buttons and cards** — `optionCard` was an `ElevatedButton`, the prompts were tinted `Card`s, and three games had their own answer rows | Every answer row now uses the shared `StorybookOptionCard`; every prompt uses `StorybookCard`; the games share a new `GameLetterBadge` (the A/B/C badge the activities already had) |
| **The Diagnostics screen was the last 100 % stock screen** | Rebuilt on storybook cards, with a monospace measurement panel so the columns line up |
| **Settings rows and the reader's word list were stock `ListTile`s** | Storybook rows with the same ink, dividers and spacing as everything else |
| **The library title carried the raw story id** (`"1. The Whispering River"`) | A gold number badge beside the title, exactly like the reference mockup's numbered story rows; the title itself is now clean |
| **The text-size selector highlighted in mint** (a Material `secondaryContainer` tone, off-palette) | The theme now sets the segmented button's selected state to the storybook gold |

### The games, in detail

| Game | Before | After |
|---|---|---|
| Word Quest | `OutlinedButton` rows | Lettered storybook cards, correct state turns green |
| Story Path | `ElevatedButton` rows | Lettered storybook cards |
| Clue Collector | `ElevatedButton` answers + a stock divider | Storybook cards + a themed question |
| Build The Story | Tinted `Card` sentence box + stock buttons | Storybook sentence card + a gold "Check Sentence" action |
| Story Maker | Tinted `Card` + a stock button | Storybook card + a gold "Check Order" action |
| Adventure Maze | Tinted `Card` + stock `Chip`s | Storybook card + success pills for the walked path |
| Choice rounds (Reading Hunt, Story Path, Word Quest) | A tinted prompt `Card` | Storybook prompt card, lettered answers, and the correct answer shown as a pill |
| Every game | A loose emoji glyph and a plain progress bar | A gold badge with the game mark, the golden progress rail and "Round 1 of 4" |

## 2. The sweep

Every screen was walked in the running release build and photographed at
**360 × 640 CSS px, 2× scale** — the same viewport used since the baseline.

| File | Screen |
|---|---|
| `review/screenshots/e01_welcome.png` | Welcome, after the opening has settled |
| `review/screenshots/e02_pair_setup.png` | Pair setup with the reader cards |
| `review/screenshots/e03_avatar_editor.png` | The avatar editor |
| `review/screenshots/e04_map.png` | The adventure map |
| `review/screenshots/e05_story_intro.png` | Story selection / intro |
| `review/screenshots/e06_reader.png` | The story reader |
| `review/screenshots/e07_word_help.png` | The word-help modal |
| `review/screenshots/e08_activity.png` | A challenge |
| `review/screenshots/e09_feedback.png` | The challenge feedback modal |
| `review/screenshots/e10_games_hub.png` | The games hub |
| `review/screenshots/e11_game.png` | A mini-game (Word Quest) with the new answer cards |
| `review/screenshots/e12_progress.png` | The progress dashboard (empty state) |
| `review/screenshots/e13_profile.png` | The profile |
| `review/screenshots/e14_settings.png` | Settings |
| `review/screenshots/e15_diagnostics.png` | Diagnostics |
| `review/screenshots/e16_how_to_play.png` | How to Play |
| `review/screenshots/e17_library.png` | The library with the number badges |

**What the sweep proves:** one paper colour, one gold, one teal, one type
scale, one set of radii and one shadow language across the map, the reader, a
challenge, a mini-game, the result and the settings — and no stock dialog, no
stock answer button and no raw id left in a child-facing surface.

## 3. Source files changed

* `lib/games/game_shell.dart` — the header badge, "Round x of y", the themed
  subtitle, the new `optionCard` and the shared `GameLetterBadge`.
* `lib/games/choice_round_game.dart`, `word_quest_game.dart`,
  `story_path_game.dart`, `clue_collector_game.dart`, `build_story_game.dart`,
  `story_maker_game.dart`, `adventure_maze_game.dart` — storybook prompts,
  answers and actions.
* `lib/screens/diagnostics_screen.dart` — rebuilt on the design system.
* `lib/screens/settings_screen.dart` — storybook rows.
* `lib/screens/story_reader_screen.dart` — storybook rows in the word list.
* `lib/screens/library_screen.dart` — the gold number badge.
* `lib/theme/q_tales_theme.dart` — the segmented-button theme.
* `test/hub_screens_test.dart` — one assertion updated: the library title no
  longer contains the number, because the number is a badge now.
* `review/capture_checkpoint_d.py` — the sweep driver.

## 4. Verification

| Check | Result |
|---|---|
| `flutter analyze` | **No issues** |
| `flutter test` | **103 / 103 passing** |
| `flutter build web --release` | Succeeds; the served bundle matches the build on disk |
| Stock `AlertDialog` left in `lib/` | **0** |
| AppDev_v2 | 0 files modified |
| Release APK | Not built |

## 5. Honest notes

1. **`dart format test/` re-wrapped 14 test files** (Dart 3.11's tall style),
   the same cosmetic pass as `lib/`. No behaviour changed and the suite proves
   it.
2. **One test assertion changed.** The library test looked for the text
   "1. The Whispering River"; the number is a badge now, so the test looks for
   the title and the badge separately. The test's intent — "the library lists
   all eight stories" — is unchanged, and the story content itself was not
   touched.
3. **Two screenshots show a floating "Back" tooltip** (e14, e16, e17). That
   is the headless mouse resting on the app bar's back button, not a defect.
4. **The Progress screenshot shows the empty state** because the capture
   finished the pair setup with only one name typed, so one learner record was
   created and the capture navigated away from it. The populated dashboard was
   photographed in the previous round.
5. **Story Match and Reading Hunt keep their painted card and prop surfaces**
   — those were already illustrated; only their chrome was restyled.
6. **The games still show their own painted props** (cards, tiles, the maze
   ground) which now sit inside storybook frames.
7. **Still no device numbers.** The game screens and the opening animation are
   exactly what has to be measured on a cheap Android phone.

## 6. What is left

**Checkpoint E** is the last one:

1. the full suite plus a screen-size sweep (360 / 390 / 412 / 430) with
   screenshots;
2. the licence and asset inventory;
3. the final report: files changed, tools, assets and their licences,
   measurements, limitations, the AppDev_v2 confirmation and the no-APK
   confirmation — plus the device numbers, **which only you can produce** by
   running the app on a physical phone and sending the Diagnostics screenshot.
