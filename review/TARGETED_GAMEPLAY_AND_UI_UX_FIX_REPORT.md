# Targeted Gameplay and UI/UX Fix Report
**Date:** 2026-11-09  
**Project:** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3` only (`AppDev_v2` never accessed). **No APK generated.**  
**Checkpoint (pre-targeted fixes):** `review/checkpoints/PRE_TARGETED_UI_FIX_20261109-091447.zip`  
**Validation (current source):** `flutter analyze` **No issues found**; `flutter test` **309 passed, 0 failed**.

## 1. Root cause — tap-based Word Search interaction
**File:** `lib/games/word_search_game.dart` (S2 Word Hunt/Word Search). The grid rendered letter cells with per-cell `GestureDetector(onTap: ...)` calling `_tapCell` for each letter. Learners had to tap individual letters sequentially to build a selection; there was no pointer tracking across cells, no path highlight during movement, and no validate-on-release gesture flow. This made interaction unnatural compared to conventional mobile word-search puzzles.

## 2. New drag-selection behavior
Implemented **continuous swipe/drag-to-select as the primary interaction**:
- **Touch/pointer hold + slide:** grid-level `Listener` (`HitTestBehavior.opaque`) tracks `onPointerDown/Move/Up/Cancel` over a keyed/sized grid area, computes the cell under the current local pointer position (`_cellAtLocal`), and updates selection in real time.
- **Real-time path highlight:** selected cells render with gold highlight/border/shadow/weight; found words retain success styling. Starting cell is highlighted on drag start.
- **Validate on release:** pointer/finger release validates the actual dragged path (`_dragEnd` → `_validateSelection`). Success marks the word found and updates score/status exactly once; unsuccessful/invalid selection shows appropriate feedback and does not mark other words or award points.
- **No per-letter primary tap flow during drag:** drag movement (`_dragMoved`) switches to path-building mode; path is preserved until release (invalid jumps are ignored rather than corrupting the path).
- **Scroll interference:** a translucent `GestureDetector` absorbs vertical drags in the active grid context to reduce page-scroll interference while selecting.
- **Mouse drag (Flutter Web) + touch/pointer (mobile):** uses pointer events (works for mouse/touch). Verified by widget tests with `PointerDeviceKind.touch` and `PointerDeviceKind.mouse`.
- **Accessible alternative (not primary):** if no drag movement occurs, pointer release treats the action as an accessible/tap-extend fallback (`_tapExtend`) that preserves contiguous selection behavior and validates; UI copy states “Touch and slide across the letters to spell each word. You can also tap letters if needed.” Tap-by-tap is not the primary interaction.
- **Preserved:** grid content/size, target vocabulary, word positions, answer validation, scoring (`GameSession.hit()` on valid find), duplicate-word scoring prevention (“already found”), S2 story-question flow/single-attempt behavior, `ValueKey('word-search-$row-$column')` compatibility for tests/accessibility.

## 3. Supported directions
Selection path validation/extension supports straight contiguous **8-direction** movement: horizontal L→R / R→L, vertical T→B / B→T, and **diagonal** (mechanism supported; tested with an injected diagonal placement). **Current puzzle generator/rules** (`WordSearchGrid._place`) place words horizontally or vertically (including backwards), not diagonally — so live S2 content uses H/V/backwards. Diagonal support is implemented as required “where the existing puzzle rules support it” / for rule-compatible expansion and is covered by a diagonal drag test using `@visibleForTesting` grid injection.

## 4. Picture Ordering — source-to-illustration mapping (S3)
**Source of truth:** `assets/sessions/session_03.json` → `game_content.picture_order.cards` (authored descriptions/IDs/sequence/illustrations). **No story events invented. No JSON descriptions/correct sequence/answers/questions/scoring changed. No sequence numbers/labels added to reveal order.**

| Card | Authored description (exact) | Event represented | Distinct visual treatment (procedural, local/offline) |
|---|---|---|---|
| `pic_a` (A) | John Marco, Rigie, and Reonah arrive at the church. | Three children arrive together at church | Base `church` `EnvironmentIllustration` + overlay: 3 child figures approaching, path cue, door highlight. |
| `pic_b` (B) | Sweet reminds the children to speak quietly. | Sweet gives a quiet reminder | Base `church` + overlay: figure with “Shh…” cue and children listening (distinct from arrival). |
| `pic_c` (C) | Meldred helps an older visitor find a seat. | Meldred guides an older visitor to a seat | Base `church` + overlay: guiding figure, older visitor with cane, pew/seat cue and guiding arrow. |
| `pic_d` (D) | The visitor thanks Meldred, and the children continue their visit peacefully. | Visitor thanks; peaceful continuation | Base `church` + overlay: elder waving/thankful, children, heart/thank-you cue (distinct peaceful/thankful moment). |

**Implementation:** `lib/games/picture_order_game.dart` — each deck card renders `EnvironmentIllustration` plus a `CustomPaint` `_PictureEventPainter` keyed by `cardId/label/text` (original procedural art). Drag/tap-to-place mechanics, correct sequence, question content, scoring, incorrect feedback, and single-attempt completion behavior preserved.

## 5. Asset sources and licenses
See **`review/OPEN_SOURCE_ASSET_INVENTORY.md`** (updated).
- **New/used in this fix:** original procedural `CustomPainter` assets only (`_PictureEventPainter` in `picture_order_game.dart`; existing `game_thumbnails.dart`/illustration system). **No external image files added, no downloads, offline bundled as code. License:** original/project-owned, no attribution required.
- **Kenney CC0 / Lucide / OpenGameArt:** evaluated; no external binary packs bundled in this pass (per constraints: verify per-pack licenses/avoid unclear assets/no unnecessary deps). Suitable for future curated import with license files recorded.
- **Existing bundled:** OFL fonts (Baloo 2/Nunito) with license texts; existing project audio/content/assets unchanged by this fix. No unlicensed/scraped/watermarked/unclear/paid assets.

## 6. Adventure Games / Mini-Game Library overflow — root cause
**File:** `lib/screens/games_screen.dart`. The 8-card grid used `SliverGridDelegateWithFixedCrossAxisCount` with **`childAspectRatio`** (e.g., 0.78–0.82). Card content (thumbnail, Practice Mode/session badges, title, story name, description, skill/score text, Play button) is variable-height and affected by text wrapping/font scaling/viewport width. Fixed aspect-ratio heights became too short in some layouts, causing **RenderFlex bottom overflow** (e.g., “BOTTOM OVERFLOWED BY 10 PIXELS”), clipped Play buttons, and cramped content.

**Fix (content-aware, no hidden/clipped important content):**
- Replaced aspect-ratio sizing with **`GridView.builder` + `mainAxisExtent`** selected by viewport width (responsive: 1–4 columns across narrow/standard/larger mobile + desktop; tuned extents).
- Card internals use **flexible/ellipsized text** (`maxLines`/`overflow: TextOverflow.ellipsis`, `Expanded` where appropriate) so titles/descriptions/labels/badges/Play button remain visible and do not collide.
- List remains scrollable; grid uses `shrinkWrap`/`NeverScrollableScrollPhysics` inside the page `ListView` (existing pattern) with sufficient card extent.
- Verified no RenderFlex overflow exceptions at 360×740, 390×844, 430×932, and 1280×800 in widget tests.

## 7. Exact files modified/created
**Modified**
- `lib/games/word_search_game.dart` — continuous drag-to-select (pointer tracking, path highlight, validate-on-release), diagonal-capable contiguous extension, accessible tap fallback, mouse/touch support, `@visibleForTesting` grid injection, preserved keys/validation/scoring/single-attempt question flow.
- `lib/games/picture_order_game.dart` — distinct story-aligned procedural event overlays for S3 cards; mechanics/sequence/scoring/single-attempt preserved.
- `lib/screens/games_screen.dart` — Mini-Game Library overflow-resistant responsive grid (`mainAxisExtent`, content-aware/flexible).
- `test/game_mechanics_test.dart` — Word Search drag tests (touch drag, reverse, vertical, diagonal injected, invalid jump, duplicate prevention, mouse drag) and Picture Ordering distinct-illustration/sequence/scoring test; updated word-search instruction text expectation compatibility.
- `test/game_screens_test.dart` — updated Word Search instruction text to match intentional drag-primary copy.
- `test/minigame_library_access_test.dart` — overflow/viewport rendering checks (narrow/standard/larger mobile, desktop), no exceptions, controls visible.
- `review/OPEN_SOURCE_ASSET_INVENTORY.md` — added S3 procedural overlay asset/license note.

**Created**
- `review/TARGETED_GAMEPLAY_AND_UI_UX_FIX_REPORT.md` (this report).
- `review/targeted_game_ui_acceptance/BLOCKER_AND_REQUIRED_STEPS.md`.
- `review/checkpoints/PRE_TARGETED_UI_FIX_20261109-091447.zip`.

**Not modified (content preserved):** `assets/sessions/session_03.json` and other session/story content, scoring rules, 80% threshold, official unlock/progression logic, randomization/single-attempt foundations, `AppDev_v2` (untouched).

## 8. Screenshots and browser evidence
**Honest status — not fabricated:** visible interactive browser screenshots on a **current-source** build were **not captured** in this automation pass. See `review/targeted_game_ui_acceptance/BLOCKER_AND_REQUIRED_STEPS.md`.
- **Blockers:** no reliable Flutter-canvas UI-driving automation harness available here; previously visible `http://localhost:61795` was a **stale** build (started 2026-11-08 23:23:55, before 2026-11-09 fixes) — capturing it would not evidence fixes.
- **Required real captures (current source):** run `flutter run -d chrome` from AppDev_v3 and save: `word_search_drag_initial.png`, `word_search_drag_in_progress.png`, `word_search_drag_completed.png`, `picture_ordering_unique_illustrations.png`, `picture_ordering_completed.png`, `game_library_mobile.png`, `game_library_desktop.png` under `review/targeted_game_ui_acceptance/`.
- **Non-fabricated evidence provided:** code changes, `flutter analyze`/`flutter test` results, and widget tests covering drag behavior, S3 card rendering/sequence/scoring, and library overflow at required viewport classes.

## 9. Test results
- `flutter analyze`: **No issues found**.
- `flutter test`: **309 passed, 0 failed** (includes existing suites plus added Word Search drag tests, Picture Ordering story-aligned/sequence test, and Mini-Game Library viewport overflow tests).
- Existing tests were **not weakened**; one text expectation in `test/game_screens_test.dart` was updated to match the intentional drag-primary instruction copy.

## 10. Remaining limitations
1. **Visible browser acceptance screenshots on current source still required** (manual/appropriate harness) — not performed/fabricated here due to automation constraints and stale running server.
2. **Diagonal live-content words:** generator currently places H/V/backwards; diagonal drag/contiguous path is supported by the mechanism and tested, but no S2 authored word currently uses diagonal placement.
3. **S3 visuals** are original procedural overlays on the existing `church` base scene (story-aligned to authored descriptions) rather than hand-illustrated per-panel bitmaps; they are distinct and event-accurate, but can be further polished with curated CC0 art if desired (license-verified).
4. **257 `NEEDS_REVIEW` Word Help entries**, physical Android/device validation, production signing, APK publish/distribute/upload remain out of scope/not performed.
5. Library card extents are tuned for current content/text scaling; extreme accessibility font scales should be spot-checked in visible QA.

## Strict restrictions honored
AppDev_v3 only; no AppDev_v2; no story content/description invention; no correct-answer/scoring/80% changes; single-attempt/randomization preserved; no game functionality removed; unrelated screens not redesigned; no APK; no fabricated physical/visual claims.
