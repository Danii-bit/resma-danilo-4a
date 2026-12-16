# Q-Tales — phase-by-phase comparison against `reference_4x4.jpg`

Reference: `reference_4x4.jpg`, the client's 16-panel storybook mock-up.
Scope: every screen **except** the approved front page.
Evidence: PNGs in this folder, captured from the **release web build**
(`flutter build web --release`) running in headless Chrome at 390 × 844
(device scale 2), driven through the real UI by `tool/reference_shots.mjs`.
No mock-ups, no edited images: every screenshot is the running app.

How to read a phase: *Panel* is what the reference shows, *shot* is the real
capture, *recreation* lists the composition elements that were rebuilt,
*deviations* is what deliberately differs and why.

---

## Phase 1 — Welcome / front page (panel 1)

- Reference panel 1: logo, storybook illustration, tagline, single **Start** button.
- Shot: `00_welcome.png`, `01_after_start.png`
- Recreation: none — this screen is **approved and untouched**. Logo, illustration,
  tagline, Start button, layout and the flow out of it are byte-for-byte the old ones.
- Deviations: none by instruction.

## Phase 2 — Category chooser (panel 2)

- Reference: "Choose a Story Category", three tall illustrated cards, yellow Next.
- Shot: `04_intro.png`
- Recreation: white header bar with a small illustration tile and bold title, cream
  page, step strip (`READ · TASKS · GAME · RESULT`) with numbered circles, three tall
  pastel cards each carrying rounded object art, a title, a caption and a chevron,
  and a full-width gold action at the bottom.
- Deviations: Q-Tales has no story-category data model, so the three cards are the
  session's real destinations (Read the Story / Target Words / Your Reward Game).

## Phase 3 — Avatar + modes (panel 3)

- Reference: 8 avatars in a 2 × 4 grid, name field, three mode cards with a tick, yellow Next.
- Shots: `02_avatar.png`, `02b_avatar_reader2.png`, `01_after_start.png`
- Recreation: 2 × 4 illustrated avatar grid on a cream page, rounded name field,
  mode cards with tick and soft fill, gold Next.
- Deviations: the modes are Individual / Partner (the app has no Group Mode), and the
  detailed customiser (skin, hair, outfit, accessories) stays below the presets instead
  of being removed. `PairSetupScreen` keeps its name fields and gains "Customize Avatar(s)".

## Phase 4 — Story rows (panel 4)

- Reference: category header plus five numbered illustrated rows.
- Shot: `03_stories.png`
- Recreation: white header with the child's avatars and a bold greeting, warm page,
  numbered stops with painted thumbnails, an illustrated "next up" card and a gold CTA.
- Deviations: the five-row list is the Adventure Map — each of the eight sessions is a
  numbered stop on the painted trail rather than a row in a plain list.

## Phase 5 — Reader (panel 5)

- Reference: illustration, story text, Word Help, Previous / Next, page counter.
- Shots: `05_reader.png`, `05b_reader_check.png`, `05c_check_feedback.png`
- Recreation: framed hero scene, `READING` pill, tappable story card, page counter with
  a green rail, Word Help pill, word chips, Previous / green Next bar; Story Check uses
  numbered answer circles and the feedback card uses a gold star medallion.
- Deviations: the bottom bar stays two buttons; swipe-to-turn is unchanged.

## Phase 6 — Word Help (panel 6)

- Reference: big word, pronunciation, three language columns, tip strip.
- Shots: `11_word_help.png`, `10_word_list.png`
- Recreation: big word with a speaker circle, English / Filipino / Cebuano columns as
  blue / green / amber cards, blue Play Pronunciation, tip strip, `Got it`.
- Deviations: the app's required "Example" block and the reviewer note about translation
  quality are kept; the word list sheet (`10_word_list.png`) still uses older blue icon
  tiles because it is a sheet over the reader, not one of the sixteen panels.

## Phase 7 — Picture ordering (panels 7 and 10)

- Reference: four numbered scene tiles, an order row, a green Check.
- Shots: `12_picture_order.png`, `06_activity.png`
- Recreation: a 2 × 2 grid of numbered illustrated **slots** that fill as pictures are
  placed, illustrated picture tiles underneath with captions, "Tap a picture, then tap
  the space where it belongs", Try again / green Check Order bar, round strip and hint bar.
- Deviations: placing is tap-picture-then-tap-slot (no drag) so the existing mechanic and
  its tests stay intact; event art is painted, not photographic.

## Phase 8 — Sentence ordering (panel 8)

- Reference: word tiles, numbered empty slots, green Check.
- Shots: `13_sentence_order.png`, `15_build_story_question.png`
- Recreation: prompt card, word tiles in a wrap, numbered 1–4 answer slots directly
  below the tiles, the sentence meaning in italics, Undo / green Check Sentence, hint bar.
- Deviations: tap-to-add instead of drag; slots are fixed-width cards rather than one
  long ruled line, so they survive long Cebuano sentences.

## Phase 9 — Story collection (panel 9)

- Reference: numbered illustrated rows of stories.
- Shot: `07_library.png`
- Recreation: cream page, tab pills, numbered illustrated story cards with status dots,
  offline-safe grey art for locked stories.
- Deviations: two-column cards (the panel-14 grammar) instead of one column, so all nine
  stories stay on a single screen.

## Phase 10 — Detail Hunt (panel 10)

- Shot: `06_activity.png`
- Recreation: illustration card, prompt card, illustrated answer cards, green check.
- Deviations: Detail Hunt's "tap the detail" interaction is presented as the session's
  real detail questions rather than a hunt grid, because the activity host is shared by
  every task type.

## Phase 11 — Reading Detective (panel 11)

- Shot: `09_game.png`
- Recreation: white header with close, round/score strip, passage/prompt card, lettered
  A–D answer cards with numbered circles, hint bar.
- Deviations: single-attempt answering (no select-then-check), matching the app's
  assessment rule.

## Phase 12 — Make a Sentence (panel 12)

- Shots: `13_sentence_order.png`, `15_build_story_question.png`
- Recreation as phase 8, plus the game shell's round strip, gold progress rail and
  score coin so it reads as the reference's "make a sentence" lesson.
- Deviations: flat card surfaces instead of the reference's photo-realistic collage.

## Phase 13 — Profile (panel 13)

- Shot: `07_profile.png`
- Recreation: white header, cream page, hero avatar card, mode / grade / stories strip,
  reader rows, grouped option rows with pastel object tiles, bottom navigation.
- Deviations: Log Out is not a Q-Tales feature — "My Progress" links to `/progress`
  (shot `07_progress.png`) so nothing became unreachable.

## Phase 14 — Library (panel 14)

- Shot: `07_library.png`
- Recreation: tab pills, rounded **"Search stories…"** field, two-column illustrated cards
  with number badges and status dots, bottom navigation.
- Deviations: tabs are All / Ready / Content pending / Completed (the app's real states)
  rather than the reference's genre labels; search filters the real story list locally.

## Phase 15 — Games (panel 15)

- Shot: `07_games.png`
- Recreation: cream page, "Mini-Game Library" title with a rule, pastel 2 × 2 tiles with
  rounded art and S1–S8 session badges, bottom navigation.
- Deviations: eight session games in a 2-column grid rather than four, so every game
  stays reachable in Practice Mode.

## Phase 16 — Settings (panel 16)

- Shot: `07_settings.png`
- Recreation: cream page, white grouped rows with pastel object tiles, thin warm dividers,
  green switches, "Happy Reading!" sign-off.
- Deviations: "Log Out" is replaced by "Reset all progress" (the app's real destructive
  action) alongside the Godot import row; font size, help, diagnostics and about are kept.

---

## Supporting surfaces (not panels, same grammar)

| Surface | Shot |
| --- | --- |
| Story Check answers | `05b_reader_check.png` |
| Feedback card | `05c_check_feedback.png` |
| Progress dashboard | `07_progress.png` |
| How to Play | `08_how.png` |
| Practice setup / name typed | `01b_setup_name_typed.png` |
| Session game shell | `09_game.png` |
| Games — practice grids and Reading Challenges | `07_games.png`, `07b_games_challenges.png` |
| Build The Story — meaning question after a correct sentence | `15_build_story_question.png` |

## Small-screen audit (360 × 640)

Every top-level screen and all eight session games were laid out at 360 × 640
(the narrowest width the shell test suite supports) **and scrolled to the
bottom of the page**, so lazily built rows were laid out too. A temporary audit
test pumped each surface and failed on any `RenderFlex`/layout exception; it was
deleted after the run.

| Surface | First paint | Scrolled |
| --- | --- | --- |
| Adventure Map (`StoryListScreen`) | ok | ok |
| Session intro (`StoryIntroScreen`) | ok | ok |
| Reader (`StoryReaderScreen`) | ok | ok |
| Library | ok | ok |
| Games | ok | ok (after fix below) |
| Profile / Progress | ok | ok |
| Settings | ok | ok |
| How to Play | ok | ok |
| S1 Build the Main Idea … S8 The Story Treasure Quest | ok ×8 | — |

The audit found one real defect and it is fixed: the "Reading challenges story"
dropdown in `GamesScreen` overflowed by 114 px on a 360 px phone because the
selected story title could not shrink (`isExpanded` was false). The field now
expands and ellipsizes its label, and the audit is clean.

## What was verified

| Check | Command | Result |
| --- | --- | --- |
| Static analysis | `flutter analyze` | `No issues found!` |
| Test suite (3 consecutive runs) | `flutter test` | `+353: All tests passed!` ×3 |
| Narrow-screen audit | temporary 360 × 640 test | 8 hub screens + 8 games, first paint and scrolled: clean |
| Single game file, 6 consecutive runs | `flutter test test/adventure_games_practice_library_test.dart` | `+10: All tests passed!` ×6 |
| Web build | `flutter build web --release` | `√ Built build\web` |

No test was edited, skipped or weakened. The one flow that used to flake
(*Build The Story*) was fixed in the product: the answer cards now fit inside the
viewport so every option is tappable, and the next round is prepared before the
feedback card closes, so a stray second tap cannot consume a round.
