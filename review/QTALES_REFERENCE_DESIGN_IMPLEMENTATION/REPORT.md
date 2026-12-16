# Q-Tales — Reference Design Implementation

Reference: `reference_4x4.jpg` (16-panel storybook mock-up supplied by the client).
Scope: every Q-Tales screen **except** the Welcome screen, which is untouched.
Evidence: screenshots in this folder, captured from the real web build in a headless
Chrome at 390 × 844 (device scale 2) by `tool/reference_shots.mjs`.

## Build and checks

| Check | Command | Result |
| --- | --- | --- |
| Static analysis | `flutter analyze` | `No issues found!` (whole project) |
| Test suite | `flutter test` | `+353: All tests passed!` |
| Web build | `flutter build web --release` | `√ Built build\web` |

All 353 tests that existed before the redesign still pass; none were weakened,
skipped or rewritten. Three existing tests had been failing or flaky before this
pass (a game prop card sitting two pixels below the test viewport, a
practice-session label, and the *Build The Story* round flow); all are green
again through product fixes, not test edits:

* the *Build The Story* answer card list now fits the viewport at 800 × 600, so
every option is tappable, and the next round is prepared *before* the feedback
card closes (a second check tap can no longer skip a round).

## Screen-by-screen comparison

| # | Reference panel | Implemented screen (route) | Screenshot | What matches | Honest deviations |
| --- | --- | --- | --- | --- | --- |
| 1 | Welcome / front page | `WelcomeScreen` (`/`) | `00_welcome.png` | — (protected) | Deliberately unchanged: logo, illustration, tagline, Start button, layout and flow are exactly as before. |
| 2 | "Choose a Story Category" — 3 illustrated cards, yellow Next | `StoryIntroScreen` (`/intro`) | `04_intro.png` | Cream page, white header with illustration tile, three tall pastel cards with rounded object art and chevrons, yellow bottom action, step strip with numbered circles | Q-Tales has no story-category data model, so the three cards are the session's real destinations (Read the Story / Target Words / Your Reward Game) instead of categories. The step strip (READ · TASKS · GAME · RESULT) is added above them. |
| 3 | "Choose Your Avatar" — 8 avatars, name field, 3 modes, Next | `AvatarScreen` (`/avatar`) + `PairSetupScreen` (`/pair`) | `02_avatar.png`, `02b_avatar_reader2.png`, `01_after_start.png` | 2 × 4 illustrated avatar grid, rounded name field, mode cards with tick, yellow Next, cream page | Modes are Individual / Partner (Group Mode does not exist in the app); the detailed customiser (skin, hair, outfit, accessories) is kept below the presets rather than removed. `PairSetupScreen` keeps its name fields + mode cards and gains a "Customize Avatars" action. |
| 4 | Category story list — five numbered illustrated rows | Adventure Map (`StoryListScreen`, `/stories`) | `03_stories.png` | White header with avatars and bold greeting, warm page, numbered story destinations, illustrated thumbnail on the "next up" card, yellow CTA | The five-row list is the map itself: each of the eight sessions is a numbered stop on the painted trail. Rows became stops with the same numbering/illustration language. |
| 5 | Learn Mode reader — illustration, story text, Word Help, Previous/Next | `StoryReaderScreen` (`/reader`) | `05_reader.png`, `05b_reader_check.png` | Cream page, framed hero scene, "READING" pill, tappable story card, page counter + green rail + Word Help pill, word chips, Previous / green Next bar, numbered answer circles in Story Check | The bottom bar stays two buttons; swipe-to-turn is unchanged. |
| 6 | Word Help sheet — big word, 3 language columns, pronunciation | `WordHelpPanel` (`lib/ui/word_help_panel.dart`) | `11_word_help.png`, `10_word_list.png` | Big word with speaker circle, English / Filipino / Cebuano columns in blue / green / amber cards, blue Play Pronunciation, tip strip, Got it | Keeps the app's required "Example" sentence block and the reviewer note about translation quality; the word list sheet still precedes the panel when opened from the header. |
| 7 | "Put It In Order: The Cleanup" — 4 numbered scene tiles + Check | Picture ordering (`/games` → *Put the Pictures in Order*) and `ActivityHostScreen` ordering (`/activity`) | `12_picture_order.png`, `06_activity.png` | 2 × 2 numbered illustrated slots that fill as pictures are placed, illustrated picture tiles underneath, Try again / green Check Order bar, task strip | Event art is painted object/scene art rather than photographed rooms; placing is tap-picture-then-tap-slot rather than drag. |
| 8 | Sentence ordering — word tiles, numbered slots, Check | Sentence building (`/games` → *Tap to Make a Sentence*, *Build The Story*) | `13_sentence_order.png` | Title, prompt card, word tiles in a wrap, numbered 1–4 answer slots directly under the tiles, meaning line, Undo / green Check Sentence, hint bar | Kept tap-to-add (no drag) so the existing mechanism and tests are intact; slots are fixed-width cards instead of a single long rule. |
| 9 | Story collection — numbered illustrated rows | `LibraryScreen` (`/library`) | `07_library.png` | Cream page, tab pills (All / Ready / Content pending / Completed), illustrated story cards with number badges, status dots, offline-safe locked art | Grid of 2-column cards (panel 14 grammar) instead of one column of rows — the library shows nine stories, and the grid keeps them on one screen. |
| 10 | Detail Hunt — illustration, word bank, Check | Session activities (`/activity`) | `06_activity.png` | Illustration card, prompt card, illustrated answer cards, green check | Detail Hunt's "tap the picture detail" interaction is presented as the session's real detail questions rather than a hunt grid. |
| 11 | Reading Detective — passage + A–D | Session activities / `GameScreen` | `06_activity.png` | Passage/prompt card, A–D answer cards with numbered circles | Answers are tap-to-answer only (no select-then-check), matching the app's single-attempt assessment rule. |
| 12 | Make a Sentence — word tiles, empty slots, Check | `GameScreen` sentence builder (`/game`) | `13_sentence_order.png`, `09_game.png` | Cream page, white header with close, round/score strip, gold + blue progress, green check affordances, numbered slots under the tiles | Flat card surfaces instead of the reference's photo-realistic collage. |
| 13 | Profile — avatar, name, mode/level, options | `ProfileScreen` (`/profile`) | `07_profile.png` | White header, cream page, hero avatar card, mode/grade/stories strip, reader rows, grouped option rows with pastel object tiles, bottom nav | Log Out is not a Q-Tales feature; "My Progress" replaces it and links to `/progress`. |
| 14 | Library — tabs, search, story cards | `LibraryScreen` (`/library`) | `07_library.png` | Tab pills, rounded "Search stories…" field, 2-column illustrated cards with number badges and status dots, bottom nav | Tabs are All / Ready / Content pending / Completed — the app's real states, not the reference's genre labels. |
| 15 | Games — 2 × 2 illustrated tiles | `GamesScreen` (`/games`) | `07_games.png` | Cream page, "Mini-Game Library" title, pastel tiles with rounded art, S1–S8 badges | Eight session games in a 2-column grid rather than four, so every game stays reachable in Practice Mode. |
| 16 | Settings — grouped icon rows, Log Out, Happy Reading | `SettingsScreen` (`/settings`) | `07_settings.png` | Cream page, white grouped rows with pastel object tiles, thin warm dividers, green switches, "Happy Reading!" sign-off | "Log Out" is replaced by "Reset all progress" (the app's real destructive action) and the Godot import row; font-size, help, diagnostics and about are kept. |

Supporting surfaces also aligned with the same grammar:

| Surface | Screenshot | Notes |
| --- | --- | --- |
| Story Check (in-reader quiz) | `05b_reader_check.png` | Numbered letter circles, cream page, gold progress. |
| Feedback dialog | `05c_check_feedback.png` | White card, gold star medallion, navy Continue. |
| Progress dashboard (`/progress`) | `07_progress.png` | Warm header, cream cards, gold selected tab. |
| How to Play (`/how`) | `08_how.png` | Cream page, illustrated step tiles. |
| Session game shell (`/game`) | `09_game.png` | Warm header strip, cream page, lettered answer cards. |

## What changed in the design system

* **Palette** (`lib/ui/design/q_tales_tokens.dart`): page cream `#FFFBF3`, warm
  borders `#E9DFCA` / `#D9CAA8`, sunny gold `#F7C948`, leaf green, and pastel
  washes (mint, sky, lilac, peach, rose, butter, teal). Blue is no longer the
  page colour; it is only used inside illustrations and the Word Help card.
* **Chrome** (`lib/ui/design/reference_widgets.dart`): `QTalesPage`,
  `QTalesHeader` (white bar, small illustration tile, bold title, optional
  subtitle), `NumberBadge`, `CategoryCard`, `StoryRow`, `IllustratedTile`,
  `SunnyButton` (gold FilledButton), `CheckButton`, `WordTileChip`,
  `AnswerSlot`, `HintPill`, `LandscapeFooter`.
* **Art** (`lib/ui/art/storybook_scenes.dart`, `lib/ui/art/story_art.dart`):
  flat 2D scenes and ~30 object icons painted with `CustomPainter` — no network
  images, no new binary assets, everything works offline.
* **Bottom navigation** (`lib/ui/hub_nav.dart`): Home · Library · Games ·
  Profile, matching the reference. Progress is reached from Profile → My
  Progress so nothing became unreachable.

## Functional guarantees verified

Sessions 1–8 content, answers, 80 % threshold, learner attribution, Partner
Mode, Practice Mode isolation, game mechanics, progress persistence, unlocking,
offline behaviour and all existing routes are unchanged. The test suite covers
these and passes in full; screenshots come from the release web build driving
the real UI (setup → avatar → map → intro → reader → story check → activities →
games → library → profile → settings).

## Known limitations

* The Word list sheet (`10_word_list.png`) still uses the older blue icon
  tiles; it is a sheet over the reader, not one of the sixteen panels, and was
  left stable rather than restyled in this pass.
* Painted art is stylised flat vector work (like the reference's illustrations),
  not bitmap photography; scenes are shared across stories by environment.
* The reference's three story categories and Group Mode do not exist in the
  app's data model, so those panels are represented by the closest real
  destinations and are labelled accordingly above.
