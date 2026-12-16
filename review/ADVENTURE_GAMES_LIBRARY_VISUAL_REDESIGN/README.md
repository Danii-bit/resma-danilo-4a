# Adventure Games Library Visual Redesign

## Scope
- **Area:** `GamesScreen` → Adventure Games Practice Library (Practice Mode, Story 9 / "The Whispering River")
- **Type:** UI/UX redesign only. No gameplay mechanics, scoring, validation, hints, completion, progression, or content changes.
- **Checkpoint:** `review/checkpoints/PRE_ADVENTURE_GAMES_LIBRARY_VISUAL_REDESIGN_20261112-130037.zip`

## Implementation summary
- Replaced crowded adventure practice cards (descriptions, story/tips, Practice Mode badges, Play buttons) with a **responsive 2-column illustrated tile grid** (4 columns on wide layouts >= 600px).
- Each tile shows only: **large game illustration + game title**. The whole tile is tappable (`adventure-tile-<id>`). No Play buttons, descriptions, objectives, tips, or practice badges in the library.
- Tapping a tile opens a separate **game introduction sheet** (`_AdventureIntroSheet`) before gameplay:
  - Prominent game illustration (same artwork family as tile)
  - Game title (`adventure-intro-title-<id>`)
  - Grade 4-friendly **How to Play** steps (accurate to inspected mechanics, per-game)
  - Visual **Example** representing real gameplay
  - **Start Game** (`adventure-start-<id>`) launches the existing game via the existing practice route (`/game` with `story_id=9`)
  - **Back** (`adventure-intro-back`) returns to the library
- Opening intro / tapping Back does **not** create attempts, award points, or modify progress (navigation callbacks only; covered by tests).
- Preserved: all 8 Adventure Games, Story 9 practice mapping, validation/scoring/hints/completion, Practice Mode isolation, learner attribution, routing, and offline behavior; temporary testing unlock flag behavior unchanged.

## Game-specific instructions (based on inspected implementations)
1. **Story Match (`story_match`)** — Open-card two-column matching: read left story cards/right meaning cards, tap/drag-select to match pairs; each match is checked with feedback and correct reveal if wrong; match all pairs.
2. **Reading Hunt (`reading_hunt`)** — Read the clue, view picture choices, tap the object the clue describes; answer each clue.
3. **Word Quest (`word_quest`)** — Read the word clue/question, tap the word that best answers it.
4. **Build The Story (`build_story`)** — Tap mixed word tiles in order to build the sentence, check it, then answer the meaning question when one appears.
5. **Adventure Maze (`adventure_maze`)** — Read the written route, tap the next place in correct order step-by-step with feedback per step.
6. **Story Path (`story_path`)** — Read what happened, choose the branch/choice the story really took (inference decision).
7. **Clue Collector (`clue_collector`)** — Open scattered clue cards, think about evidence together, choose the answer that matches the evidence.
8. **Story Maker (`story_maker`)** — Read mixed-up story beats, tap them in the order they happened, check the sequence.

## Visuals
- Added procedural, offline 2D storybook-style painters in `lib/ui/game_thumbnails.dart` for all 8 adventure games (consistent, bundled/local rendering; no emoji/generic monochrome mix).
- Tile palette uses coordinated soft colors (sky blue, teal, lavender, soft green, warm yellow, light orange, coral/gold) with rounded cards, subtle borders/shadows, and tap scale feedback.

## Validation
- `flutter analyze`: **No issues found**
- `flutter test test/adventure_games_practice_library_test.dart`: **10/10 passed**
  - Includes: all 8 tiles present with titles/content, each opens correct intro, Start present, Back returns to library, opening intro does not change progression snapshot, Start launches correct game, and all 8 practice gameplay flows/results remain isolated from official Sessions 1–8.

## Manual browser verification & screenshots (genuine, required)
Capture in this folder (do not fabricate). Suggested filenames:
- `library_mobile_360.png`, `library_mobile_390.png`, `library_mobile_430.png`, `library_responsive.png`
- `intro_story_match.png`, `intro_reading_hunt.png`, `intro_word_quest.png`, `intro_build_story.png`
- `intro_adventure_maze.png`, `intro_story_path.png`, `intro_clue_collector.png`, `intro_story_maker.png`

Checklist:
- [ ] Library shows compact illustrated tiles (illustration + title only), 2-column on mobile, no descriptions/tips/Practice badges/Play buttons
- [ ] Whole tile tappable; tiles readable/not cropped/stretched; titles wrap; no overflow; bottom nav clear
- [ ] Each of 8 tiles opens correct intro with illustration, title, How to Play, visual example, Start Game, Back
- [ ] Back returns to library without starting/creating attempt or changing progress
- [ ] Start Game launches correct existing game; completing practice shows isolated practice result (no official S1–S8 change)
- [ ] Test small/standard/large mobile and browser responsive widths

## Temporary unlock (reversible)
- **File:** `lib/screens/games_screen.dart`
- **Flag:** `kTemporaryUnlockAllAdventureGamesForTesting` (currently `true` for live inspection)
- **To disable:** set to `false`, then hot-restart/rebuild the app. When `false` and practice content is unavailable, the library shows the existing unavailable state; official Sessions 1–8 progression, 80% threshold, scores/attempts, learner records, Partner Mode attribution, and story unlocking remain unchanged by this flag.

## Notes
- Story 9 remains non-session extra practice content; this redesign does not make it official.
- Genuine browser screenshots were not auto-captured in this environment and must be taken manually from a browser run (`flutter run -d chrome` or equivalent) and saved in this folder.
