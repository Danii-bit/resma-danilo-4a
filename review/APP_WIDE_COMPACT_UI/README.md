# Q-TALES - App-wide Compact UI and Unnecessary Scrolling Audit

Objective: one-screen-first design, starting with the Adventure Completion /
Results screens. This was a layout optimization pass, not a redesign. No game
mechanics, scoring, progression, Partner Mode, save format or educational
content were changed.

A verified pre-change checkpoint was created before any modification:

`review/checkpoints/PRE_APP_WIDE_COMPACT_UI_20261113-130642.zip` (166 entries)

A post-change checkpoint was created after validation:

`review/checkpoints/POST_APP_WIDE_COMPACT_UI_20261113-151102.zip` (166 entries)

## Screens reviewed

Adventure Completion / Results (practice and official flows), Story Result,
Adventure Games practice game introduction sheet, Adventure Games library,
Progress, Profile, Story Intro, Adventure Map (header and Next Up card),
How to Play, Pair Setup, Settings, Avatar, Reader and Adventure Map journey
strip.

## Screens with unnecessary scrolling, and their root causes

### Adventure Completion / Results (game_screen.dart) - FIXED
Root causes: the celebration illustration was sized 168 px (148 compact) and
dominated the first screen; cards and section gaps used the largest spacing
tokens; the results circle block was 132-146 px tall; outer scroll padding
used lg + xl with a 26 px heading; and on the official-session flow the third
action button pushed everything below the fold.
Changes:
- Celebration hero now 84 px (72 compact), with the painter scaled uniformly
  so nothing clips or distorts.
- Card paddings md -> sm; inter-card gaps md/lg -> xs/sm.
- Results circle 92 px stroke 10 (was 104-124 px, stroke 11); circle block
  100 px tall (was 112-146); percentage 26 px heading (was 30).
- Outer scroll padding reduced (top sm -> xs, bottom md -> sm).
- Official-session variant (`after_journey` present, i.e. "See My Story
  Result") lays its two secondary actions on one row; Partner Mode's "Pass
  to ..." is preserved in both variants.
- Touch targets remain >= 46 px; no text removed; no information removed;
  percentage, correct/incorrect/total, score, hints and badges are unchanged.
Result: the whole screen - compact Adventure Complete section, results
summary, practice-mode notice and every action button - is visible at once at
390 x 844 with no scrolling. At 360 x 640 the content no longer clips and
scrolls naturally (a 640 px viewport cannot hold this much content at this
text size; forcing it would make Grade 4 text unreadable).

### Story Result (story_result_screen.dart) - TIGHTENED
Root causes: the scene hero was 138 px (120 compact); the reward medal was a
fixed 190 x 220; section gaps used lg/xl spacing; the bottom ListView kept
28 px of trailing padding.
Changes: hero 102-120 px; reward medal scaled with FittedBox to 126-152 px
high; inter-section gaps lg/xl -> md and xl -> md; trailing padding retained
(it exists to keep the last card above the system navigation area).
Result: meaningfully less scrolling; generic story rows, pills, teams and
skills information are unchanged. The list remains scrollable because the
content genuinely exceeds one screen.

### Adventure Games practice intro sheet (games_screen.dart) - TIGHTENED
Root causes: 170 px illustration with 16 px inner padding and a 26 px title.
Changes: illustration 140 px with 12 px inner padding and a 120 px thumbnail;
title 24 px; step rows spaced 8 px (was 10).
Result: with the sheet at 88 % of the screen, the Start Game primary action
sits above the fold without scrolling.

### Progress (progress_screen.dart) - TIGHTENED
Root causes: lg (16 px) outer padding and xl (20 px) gaps between sections.
Changes: outer padding md; inter-section gaps xl -> lg; trailing area
unchanged.
Result: less vertical whitespace; content and meaning unchanged. The screen
still scrolls because the dashboard is genuinely long.

### Profile (profile_screen.dart) - TIGHTENED
Outer padding lg -> md and section gaps lg -> md. Content unchanged.

### Story Intro (story_intro_screen.dart) - TIGHTENED
Hero height 224 px -> 200 px (176 px while awaiting source content).
Content unchanged; the LEARN step, word cards and actions are preserved.

### Adventure Games library, Map, Avatar, Pair Setup, Settings, Reader, How
to Play - REVIEWED, unchanged
- Games library already uses a compact 2/4-column tile grid with tight gaps
  from the earlier grid work; the hero banner is compact and required.
- The Adventure Map header and Next Up card were compacted and polished in
  the prior Adventure Map passes; they are dense but delightful and were not
  regressed.
- Avatar, Pair Setup, Settings are forms/lists that genuinely scroll; only
  reviewed.
- How to Play is a manual; it keeps natural scrolling.

## Screens where scrolling remains necessary

Story Result (6 score rows, skills pills, next-step cards, actions),
Library, Settings, Profile on small phones, How to Play, Pair Setup, the
Reader, the LEARN/vocabulary step, and all forms. None were force-fitted with
ClipRect, ClipRRect, tiny type, tiny targets or removed content.

## Responsive behaviour verified

390 x 844 (standard) - Adventure Complete, intro sheet, library and progress
fit their important content together. 360 x 640 (smallest) - the completion
screen scrolls naturally without clipping; the library and progress remain
accessible. 430 x 932 - no clipping; more headroom. Browser 1200 x 800 and
1440 x 900 - unchanged side-by-side layouts.

## Validation

- flutter analyze: No issues found.
- flutter test test/adventure_games_practice_library_test.dart: 10 of 10
  passed (one batch run showed the known intermittent Reading Hunt timing
  failure, which passes in isolation; no code change was needed for it).
- flutter test test/story_match_open_card_test.dart: 5 of 5 passed - one
  assertion in this file was STALE before this task and is now repaired.
  It expected the exact old text "Practice Mode: this game does not unlock
  official stories.", which does not exist anywhere in the current
  codebase (the app says "Practice Adventure: Your official story progress
  stays safe!" - both confirmed against the pre-change checkpoint taken at
  the start of this task). The assertion was updated to the app's current
  copy with the same intent (the practice-mode isolation notice is shown
  on the result screen). Nothing was weakened or removed.
- flutter test test/hub_screens_test.dart: 20 of 20 passed (includes the
  Story Result screen test and map rendering).
- flutter test test/adventure_map_travel_test.dart: 8 of 8 passed.
- flutter test test/accessibility_test.dart: 9 of 9 passed.
- flutter test test/performance_test.dart: 6 of 6 passed.

No RenderFlex overflow warnings were observed in any captured frame; the
completion screen fits the 390 x 844 viewport with ~40 px to spare.

## Evidence (genuine captures)

Browser captures were taken on 13 November 2026 with Google Chrome
156.0.8078.48 on Windows via Playwright against `flutter build web --release`,
served from `build/web` on `http://localhost:8765/`. The Story Match practice
game was completed for real in the browser (4 story/meaning pairs plus
feedback dialogs) to reach the Adventure Complete screen; no save seeding
was used for that flow. Viewports are CSS pixels at scale factor 1.

| File | Shows |
| --- | --- |
| `01_adventure_complete_390x844.png` | The whole Adventure Complete screen: compact illustration, heading, badges, 100 % results, notice, Play Again and Back to Games - all visible at once |
| `02_adventure_complete_360x640.png` | The same screen on the smallest phone; natural scroll, no clipping |
| `03_game_intro_390x844.png` | Game introduction sheet: illustration (140 px), How to Play, Example, Start Game and Back above the fold |
| `04_game_library_390x844.png` | Adventure Games / Mini-Game Library (top) |
| `04b_game_library_scrolled_390x844.png` | Adventure Games Practice Library tiles below the fold |
| `05_progress_360x640.png` | Progress screen on the smallest phone, tighter spacing |
| `05b_progress_390x844.png` | Progress screen: header, summary rows, practice-next tip, skills section |
| `06_story_result_render.png` | Story Result screen (Flutter render, not a browser capture): compact hero, scaled reward medal, tighter rows |
| `07_story_intro_390x844.png` | Story Intro with the reduced hero and Start Reading action |

No screenshot in this folder was drawn or edited by hand. Icons and type in
`06_story_result_render.png` are the genuine widget tree rendered offscreen.

## Not claimed

- No APK was built; no physical Android/iOS device testing was performed.
- The official-session "See My Story Result" three-button variant is covered
  by the new side-by-side layout and by analysis (it replaces a taller layout
  that definitely overflowed), but it has not been captured in this folder -
  the browser capture above used the real Adventure Games practice flow,
  which shows Play Again and Back to Games.
- The 360 x 640 phone scrolls on the completion screen; that is a physical
  height constraint, not a layout defect.
- Adventure Games tiles below the library fold were not re-verified one by
  one in this pass.
