# AppDev_v3 Implementation Status

> **Current status (2026-11-04):** all eight client sessions are implemented
> from `Session-1-8.docx`, all eight designated games are playable, the content
> audit reports 0 issues, `flutter analyze` is clean and `flutter test` passes
> **239/239**. See `review/FINAL_ACCEPTANCE_REPORT_SESSIONS_1-8.md`. The dated
> sections below are historical progress records from earlier rounds and keep
> their original wording.

Status date: 2026-10-21 (latest session: avatar rendering round - new layered 2.5D character renderer and visual editor built, verified on the host, and handed to the client for the visual gate).

## Phase 3 - Flutter project foundation: COMPLETE (development build)

- Clean Flutter project created in `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3`
- Flutter 3.41.8 / Dart 3.11.5
- Package id root: `com.qtales.q_tales`
- Android target only
- Application shell, routes, theme, fonts, responsive widget tests
- Debug APK built successfully: `build/app/outputs/flutter-apk/app-debug.apk`
  - Size: 161,862,825 bytes (debug build, all ABIs; not a release baseline)
- `flutter analyze`: no issues
- `flutter test`: 94 tests passing (content, markup, 80% rule, anti-farming, learner separation, designated-game mapping, all eight game screens, hub screens, map tap targets, painted surfaces, journey strip, save validation/quarantine, Godot import adapter, settings flows, host performance guards, diagnostics, responsive 360/390/412/430 widths, text size, screen-reader labels, reduced motion, music wiring, reader progress, teacher dashboard, avatar rendering and editor)

## Phase 4 - Avatar and visual foundation: MOSTLY COMPLETE

- Avatar model with skin, hair style, hair color, outfit, accessory
- Learner/pair avatar storage and mirroring implemented
- Avatar selection UI implemented for both readers
- Layered procedural avatar renderer (`AvatarPainter`) with 5 skin tones, 5 hair styles, 6 hair colors, 6 outfits and 5 accessories
- Static storybook world painter (sky, sun, hills, meadow, path, trees) behind the shell
- Painted adventure map: static terrain layer (sky, three hazed ranges, river, dirt road, ~46 painter-sorted props with one shared light/shadow direction, vignette) plus a separate animated marker layer redrawn at ~12 fps
- 2.5D location markers: raised platform with a visible side wall, themed landmark, pulsing glow for the next story, gold stars once cleared, padlock when locked, and the reading pair at the start camp
- Per-environment illustrations (river, mountain, forest, old house, marketplace, big tree, village, landmark) used in the reader, library thumbnails and result screen
- Reward hero on the result screen: burst, five popping gold stars, confetti, fixed 1.5 s animation that then stops
- Storybook theme with bundled OFL fonts
- Procedurally painted game surfaces: storybook cards (face up/down, page edge, corner mark), tappable Reading Hunt objects drawn per object name, wooden word tiles for Build The Story and Story Maker, and a painted maze ground with a dashed route and checkpoints
- Journey strip (READ → CHALLENGES → GAME → RESULT) shown on the reader, activities, journey game and result screens; purely informative and never gates anything

## Phase 5 - Educational experience: MOSTLY COMPLETE

Implemented:
- Bundled story JSON (all 8 story files; story 1 complete)
- Story text markup cleanup (single pipeline)
- Story reader with pagination and tappable vocabulary
- Five activity types rendered by one host, ordering validated for real
- Correct/incorrect handling with centered feedback dialog
- 80% threshold, best-score retention, unlock rules, reward idempotency
- Per-learner analytics, learner switching and independent records
- All eight mini-games implemented with their own verified interaction:
  - Story Match (flip-card memory pairs)
  - Reading Hunt (clue + tappable painted objects)
  - Word Quest (clue + word options)
  - Build The Story (word-tile assembly, then the meaning question)
  - Adventure Maze (ordered route walking on painted ground)
  - Story Path (branching decision)
  - Clue Collector (open clue cards, then deduction)
  - Story Maker (order the beats)
- Shared game shell: progress, three-rung hint ladder, centered feedback modal, confirmed exit path, completion card with replay
- One designated game per story (`SessionGame`), difficulty rising 1..8, no fallback substitution
- Journey order implemented as verified: READ -> ACTIVITIES -> GAME -> RESULT
- Journey strip on every step of the flow
- Story intro screen announcing the session's adventure
- Library with painted thumbnails and state filters
- How To Play screen
- Hub bottom navigation (Map, Games, Progress, Profile)
- Profile screen (rename, change avatar, active learner picker)
- Settings screen (music/sfx toggles, Godot import, confirmed reset)
- Feedback sound/haptics via platform primitives (0 KB of audio assets)
- Background music: a 16-second looping ambient piece composed and synthesised
  in-project (`tools/make_music.py`, 689 KB WAV, no licensing questions). Starts
  with the child's first tap, fades in, pauses when the app leaves the
  foreground, and is controlled by the Music switch

Not yet implemented:
- On-device performance profiling (Phase 7)

## Enhancement round - usability and accessibility

Implemented:
- Text size setting (Small / Normal / Large / XL) that multiplies with the
  phone's own accessibility scaling, persisted in the save, with a live preview
- Reader: story progress bar, swipe-to-turn pages, animated page change that
  respects reduced motion, a Word List sheet for every story, and a bigger
  "Got it" vocabulary dialog with a labelled example
- Screen-reader support: map markers announce their story, lock state and best
  score; the journey strip announces the current step; vocabulary chips announce
  word and meaning; the whole flow is reachable without sight of the paint
- Reduced-motion support: the adventure map stops its animation ticker and holds
  one calm glow phase; the reward hero shows its finished picture instead of
  animating (this also removes the only always-running timer on that screen)
- Progress screen for teachers: learner picker chips, a per-story breakdown
  (best score, attempts, pass mark) and reading-skill bars. This surfaced and
  fixed a real bug: the screen previously did not rebuild when the learner was
  switched

## Client round - word help for every word (2026-10-18): COMPLETE

Implemented on user instruction (Option B from the visual acceptance review):

- Story 1 ships `word_help` in its JSON: simple child-friendly meanings for all
  104 words used across its pages (93 everyday words plus the 11 key words,
  which keep their example sentences). A test fails if any word in the story
  text has no meaning.
- The reader makes every word tappable and no longer underlines story words;
  a tip line explains the interaction.
- The word-help modal gains a "Hear it" button that speaks the word through the
  device's own TTS engine (`flutter_tts`; 0 KB of audio assets, offline with
  installed voices, silent when no engine exists). Android manifest carries the
  Android 11+ TTS service query.
- Copy updates (word list sheet, How to Play "Read" line) match the new
  behaviour; this resolves P2-5 of the visual review.
- Learner-facing key-word accounting is unchanged: only the 11 key words count
  into "Words opened".
- `flutter analyze` clean; `flutter test` 75/75 passing (four new tests).
- Evidence: review/screenshots b1-b7 + b2b (reader without highlights,
  "the"/"water"/"whispering" word help, word list, How to Play, page 4,
  tablet reader).

Still open for the client: Filipino/Cebuano meanings and a UI language setting
(need supplied translations), a device listen for the TTS voice, and the P1
polish list from the visual review.

## Avatar rendering round (2026-10-21): POC COMPLETE, CLIENT REVIEW PENDING

Built on the audit (`planning/AVATAR_RENDERING_AUDIT.md`) and the technology
review (`planning/AVATAR_RENDERING_TECHNOLOGY_REVIEW.md`):

- `lib/ui/avatar_catalog.dart`: one catalogue with the option ids, child-facing
  labels, swatch colours and the safe fallbacks used for hand-edited saves.
- `lib/ui/avatar_painter.dart`: the character is redrawn as an original layered
  2.5D vector figure - ground shadow, back hair, neck, garment with shoulders
  and sleeves, expressive face, front hair, accessory - all painted in code
  with one shared light direction. No image assets, no new dependency, offline.
- `lib/screens/avatar_screen.dart`: the avatar editor is now visual - a live
  animated preview card with a storybook backdrop, named option tiles (mini
  avatars or colour swatches), a "Surprise me" button, accessible semantics on
  every tile and a sticky bottom bar that saves on continue.
- `AvatarView(animate: true)`: a calm idle loop (5.2 s breathing, a periodic
  blink, a tiny sway). Static by default everywhere else and disabled under
  `MediaQuery.disableAnimations`.
- `lib/screens/profile_screen.dart`: the learner list shows friendly labels
  ("Braids hair - Star Pin") instead of raw ids.
- Save format, ids, `Avatar` model, learner separation and the
  READ -> ACTIVITIES -> GAME -> RESULT journey are unchanged.

Verification:

- `flutter analyze` clean; `flutter test` 94/94 (19 new tests in
  `test/avatar_render_test.dart`: catalogue integrity, fallback ids, painting
  every option combination, repaint rules, animation and reduced motion, editor
  behaviour and semantics, per-learner persistence and a save/reload round
  trip).
- `flutter build web --release` succeeds; the real app was captured in Chrome
  (`review/capture_avatar_run.py`, screenshots `review/screenshots/a01`-`a09`).
- The rendered result was reviewed as an image and ten art defects were found
  and fixed (hair ribbons, a veil over the cheek, a necklace-like collar,
  balloon sleeves, a background gap between arm and body, a headband cap,
  faceted hair highlights, beady braids, and more) - see
  `review/AVATAR_POC_REVIEW.md`.

Waiting on the client:

- Visual approval of the rendered characters. The catalogue and the story
  environments are not expanded until that approval (D-057).

## Visual transformation round (2026-10-21): Checkpoint B delivered, client review pending

Implemented against the "Complete Storybook Visual Transformation" brief
(`planning/COMPLETE_VISUAL_AUDIT.md`, `planning/VISUAL_TOOLCHAIN_REVIEW.md`):

- **Shared design system** (`lib/ui/design/`): colour tokens (sky, forest,
  meadow, water, cream, gold, teal, accents, ink), a type scale, spacing,
  radii, soft shadows and motion tokens, plus the shared widgets - card,
  section header, pill, option card, progress rail, stars, empty state and a
  themed centred dialog that replaces every stock `AlertDialog`. The theme is
  built from the tokens and cached once.
- **Adventure Map repainted** as a layered world: sky with a sun, two hazed
  mountain ranges, rolling hills, a meadow, a river with a lit core and a
  wooden bridge, a golden trail through all eight locations, four kinds of
  tree with back-to-front depth, rocks, flowers, a foreground frame, raised
  level platforms with cast shadows and per-state treatment, and a quest card
  carrying the story's own painted thumbnail.
- **Environment system** with the river as the fully detailed reference
  implementation; the other seven environments share the same composition
  recipe and are extended after approval.
- **Every screen rebuilt on the design system**: welcome, pair setup, map,
  library, story intro, reader, vocabulary modal, activity host, games hub,
  game shell, result, profile, progress, settings and How to Play. The bottom
  navigation and the journey strip are painted storybook pieces.
- **The two redraw defects from the audit are fixed**: the map's idle ticker
  pauses when another route covers it, and a word tap no longer rebuilds the
  whole application (only the in-app text size rebuilds the shell).
- **The four WCAG failures are fixed** (the journey-strip label, the card
  edge, the map/card separation and the reward medallion).
- `flutter analyze` clean; `flutter test` 94/94; `flutter build web --release`
  succeeds and the app was captured in Chrome at 360x640
  (`review/screenshots/c1`..`c9`). Evidence and the honest defect list:
  `review/CHECKPOINT_B_VISUAL_REDESIGN.md`.

Waiting on the client:

- Approval of the art direction (palette, depth, map, cards) before the
  environment system is extended to all eight stories and the staged opening
  sequence is built (Checkpoint C).

## Opening sequence and environments (2026-10-21): Checkpoint C delivered, client review pending

- **The opening of Q-Tales** (`lib/ui/opening_sequence.dart`): the welcome
  screen is now a storybook that opens - the sky fades up, clouds drift in,
  two mountain ranges rise, the hills roll, the meadow and its path arrive, the
  wordmark settles, the book opens at the foot of the page with a warm page
  light, sparkles drift up, a reader waves and the card slides in. One
  controller (3.6 s), skippable with a tap, replaced by the finished picture
  under reduced motion, original art only, fully offline.
- **All eight environments** are now painted to the river's reference depth
  (river, mountain, forest, old house, marketplace, great banyan, village,
  landmark) through one shared composition recipe and one painter.
- **The character** keeps the code-drawn 2.5D renderer and gained depth, not
  new parts: hair strands, a darker rim on the crown, a lit edge on the hair
  and shoulder, and cloth folds on every garment. No option, id or save field
  changed.
- `flutter analyze` clean; `flutter test` **103/103** (9 new tests in
  `test/visual_round_test.dart`); `flutter build web --release` succeeds and
  the app was captured in Chrome at 360x640
  (`review/screenshots/d1`-`d5`). Report:
  `review/CHECKPOINT_C_OPENING_AND_CHARACTER.md`.

## Application-wide consistency (2026-10-21): Checkpoint D delivered, client review pending

- **The eight mini-games** now use the shared storybook answer card (with the
  A/B/C badge), the shared prompt card and the shared gold actions; the game
  shell shows a painted badge, the golden progress rail and "Round x of y".
- **The Diagnostics screen** (the last stock-Material screen) was rebuilt on
  the design system, with a monospace measurement panel.
- **Settings rows and the reader's word list** are storybook rows.
- **The library** shows the story number as a gold badge beside the title
  instead of a raw id in the text.
- The **text-size selector** highlights in the storybook gold rather than a
  Material mint tone.
- A **full photographic sweep** of every screen at 360x640
  (`review/capture_checkpoint_d.py`, shots e01-e17) was used to judge the
  result: one paper colour, one gold, one teal, one type scale, one shadow
  language, and **no stock dialog, stock answer button or raw id left** in a
  child-facing surface.
- `flutter analyze` clean; `flutter test` **103/103**; `flutter build web
  --release` succeeds. Report: `review/CHECKPOINT_D_CONSISTENCY.md`.

## 2.5D storybook transformation (2026-10-21): IMPLEMENTED, client review pending

- **The clouds were the headline defect and are fixed.** The old timer
  advanced a phase 0.055 every 83 ms (a full cycle every 1.51 s) and moved
  each cloud 1.4 screen widths per cycle — about 667 device px/s with a visible
  jump every 1.5 s. The new drift is three depth layers at 2.6 / 4.2 / 6.0
  logical px/s that wrap only off screen. **Measured: 45.7 px/s (with jumps) →
  15.0 px/s (three steady readings, no jumps)**; a cloud now crosses the
  screen in ~48 s.
- **The map was rebuilt as a layered world**: a four-stop sky with a sun glow,
  three hazed mountain ranges with lit faces and snow caps, two rolling hills
  with lit crests, a meadow with light bands, a river with a grassy bank, a lit
  core, ripples and reeds, a golden trail with a contact shadow and a lit
  stripe, six tree silhouettes, rocks, flowers, mushrooms, a signpost, a camp
  glow, a foreground frame, and dimensional level plinths with cast shadows,
  lit edges, grass fringes and four colour-independent states.
- **The map no longer repaints the whole screen while idle.** The terrain,
  trail, forest and plinths are painted once; only the sky band and one
  148x150 px glow box repaint. The map also stops when another route covers it
  and when the app is backgrounded.
- **The opening** gained a camera settle and now uses the map's own trees and
  trail; one controller, skippable, reduced-motion aware, 0 B of assets.
- **The avatar** keeps the code-drawn 2.5D system and gained a storybook edge,
  an ambient halo, hair strands, a rim light and cloth folds. No option, id or
  save field changed.
- **The whole app** is on the design system (0 stock dialogs left).
- **Licence compliance fixed**: the two OFL fonts now ship with their licence
  text and are readable in Settings → Licences.
- **Asset register** written: `planning/ASSET_REGISTER.md` (every source read
  at its origin on 2026-10-21; no third-party art is bundled).
- `flutter analyze` clean; `flutter test` **103/103**; `flutter build web
  --release` succeeds. Report: `review/FINAL_REPORT_VISUAL_TRANSFORMATION.md`.

## Phase 6 - Offline content and persistence: MOSTLY COMPLETE

Implemented:
- Bundled content, no network permissions used
- Versioned JSON save (schema version 3 shape) with persisted audio settings
- Debounced autosave
- Temporary-file write plus rolling backup
- Save validation before anything is trusted (shape, version, learner block)
- Recovery: a damaged save is quarantined under a new name, the rolling backup is tried, and only then does the app start fresh
- Recovery surfaced in the UI (welcome banner + settings card) instead of failing silently
- Godot import adapter: preview -> confirm -> convert; v1 upgraded into learners with team history credited to the first reader; the original is never modified
- Explicit user confirmation before wiping

Not yet implemented:
- Automatic migration from the Godot app's private storage (impossible without an export step; see PHASE1E)

## Phase 7 - Performance measurement: INSTRUMENTED, DEVICE RUN PENDING

Implemented:
- `DiagnosticsService`: startup timing (launch to first frame), frame build/raster
  timings from `FrameTiming`, frames over the 16.7 ms budget, and named screen
  transitions - all local, opt-in, rolling counters with no per-frame allocation
- Settings → Diagnostics: live readings, copy to clipboard, export to a file, and a
  plain-language explanation of how to read them
- Opt-in frame overlay (`Settings → Diagnostics → Show frame overlay`)
- Host-measured regression tests guarding the map, a mini-game and the reader
- A check that the reward animation stops instead of running forever

Pending (needs a physical Android device):
- Actual device numbers for startup, frame pacing, transitions and memory
- Comparison against the agreed thresholds in `RELEASE_CHECKLIST.md`

## Phase 8 - Release preparation: PREPARED, NOT BUILT

- App icon generated procedurally for every density, plus an adaptive icon (API 26+)
- Launch screen repainted with the app's cream paper and mark
- Release build type configured: R8 minification, resource shrinking, ProGuard rules
- `RELEASE_CHECKLIST.md` written, including the release signing key step
- No release APK has been generated: that still needs explicit authorization

## Web preview build: WORKING

- `flutter create --platforms web` added the web target
- Storage refactored behind a `KeyValueStore` interface:
  - Android/desktop: file store (temp-file write, rolling backup, quarantine on disk)
  - Web: browser storage with the same read/write/backup/quarantine semantics
- Web shell: Q-Tales title, theme colour, cream boot screen, PWA manifest, generated
  icons (including maskable variants)
- `flutter build web` succeeds; `build/web` is ~38.8 MB on disk, of which ~36 MB is the
  CanvasKit engine payload
- Verified in a real browser on 2026-10-17: served over HTTP the app boots and renders
  (Chrome headless screenshots at phone and desktop widths). Opened directly as a
  `file://` URL it stays on the boot screen - browsers block Flutter's asset loading
  (CORS, origin null). This is a browser rule, not an app defect, and it is now called
  out in the README; `serve_web.cmd` starts a local server in one double-click.

## Next recommended work

1. Open the app in a browser (serve it - see README) and walk the flow, including
   Settings → Diagnostics for numbers.
2. Put it on a phone for the real Phase 7 numbers.
3. Decide on a release signing key, then give the go-ahead for a release build.

---

## 2026-10-22 - readability, data, audio and analytics round

**Delivered**

- Every text colour is an explicit token; the gold-on-gold selected states
  were the real contrast failure (2.51 : 1) and now use `goldInk` (6.15 : 1).
- The word panel shows the English meaning, the bundled Cebuano translation
  with a note, the example and the pronunciation button. 104 words covered.
- Every multiple-choice surface shuffles its options with one shared helper;
  the correct answer is found by value and its position recomputed. The
  Reading Hunt / Word Quest double-shuffle bug is gone.
- Each answer is saved the moment it is given and filed against the learner
  who gave it. Two learners keep separate, persistent records; the pair's
  shared progress stays separate.
- The progress dashboard shows skill-level analytics, honest empty states,
  derived recommendations and a separate pair view.
- The music is enabled on every launch, the four sound effects are real
  synthesised sounds, and the ambient loop was re-normalised to -14 dBFS RMS.
- The story page's environment animates in two small bands only.
- The reader, the activities and the map show which learner is credited.

**Verification**

- `dart format --set-exit-if-changed lib test` - exit 0 (86 files)
- `flutter analyze` - no issues
- `flutter test` - 163 tests, all passed (was 103)
- `flutter build apk --release` - 54,011,199 B, release mode, debug-signed
- Screenshots: `review/screenshots/g01..g17` and the two performance captures
- Report: `review/FINAL_REPORT_UPGRADE_ROUND.md`

**Still open**

- Nothing has been run on the physical Android phone yet.
- Five Cebuano entries are flagged for a native speaker's review.
- The eight-session curriculum is fully populated from the client's `Session-1-8.docx`; no session is a placeholder. The extra practice story in slot 9 remains prototype content.
- No release keystore, so the APK is for device testing only.
