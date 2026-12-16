# Q-Tales — Final Functional & Gameplay Acceptance Report
**Sessions 1–8**

**Project root:** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3`

**Report scope:** Testing and verification only. No Android/APK build, no device connection, no deployment, no release operation, and no modification of `AppDev_v2`.

**Date:** 2026-11-05
**Prepared after:** Adventure Map redesign and Partner Greeting verification.

---

## 1. Pre-test checkpoint status

- **Adventure Map redesign:** completed and previously verified in Chrome at narrow phone and resized desktop widths. It is not being treated as proof of session completeness.
- **Partner greeting:** completed and previously verified with actual names (`Hi, Ana!`, `Hi, Ana & Ben!`).
- **Final functional checkpoint created:** `review/checkpoints/final_functional_start_20261105-131822.zip`
  - Includes `lib`, `assets`, `test`, `pubspec.yaml`, `pubspec.lock`, and `review/source_content`.
  - Existing earlier checkpoints were also present under `review/checkpoints/`.
- **Flutter Web launch status in this pass:** local profile build served at `http://localhost:5180`; HTTP 200 verified.
- **Authoritative source located and read:** `review/source_content/Session_1-8_readable.txt`
- **Session JSON state:** after Phase 6, session files are byte-identical to the canonical generator output. The app map layout no longer depends on (or overwrites) client `map_position` values.

---

## 2. Flutter Web launch status

**Status: PASS (local profile build observed); release-readiness not claimed.**

What was actually verified:
- `flutter build web --profile` completed successfully.
- The built app is served at `http://localhost:5180`.
- Chrome loaded the built app; screenshots show the welcome screen, setup, map, Session 1 intro, reader, and games hub.
- A fresh headless Chrome process took roughly **60–90 seconds** to reach the first frame. This is a browser/tooling startup cost, not an app crash.
- No application console page errors were observed in the automated Chrome driver.
- The only recurring console note was the expected Flutter Web `<meta name="viewport">` replacement warning, which is non-fatal.
- The earlier debug `flutter run -d chrome` path also had a Flutter DDC loader stall after repeated clients. The usable verification path was the **profile build** served locally, not public preview and not release testing.

**Residual risk:** a real release build still needs a normal release smoke test on a target browser/device before public use.

---

## 3. Verification method used

This report uses the following evidence hierarchy:

1. **Actual code and browser interactions** performed in Chrome or in Flutter widget tests.
2. **Automated Flutter tests**, content audit, and canonical session build.
3. **Direct inspection** of session content and screenshots.
4. **Not inferred** from previous summaries.

A session is not marked fully accepted unless the test evidence supports the claim. Where the full journey was not walked interactively in Chrome, the status remains `PARTIAL`.

---

## 4. Content audit and session data verification

Command run:

```text
python tools/audit_session_alignment.py
```

Result:

```text
TOTAL ISSUES: 0
```

The alignment audit confirms, for all eight sessions:
- story pages and vocabulary load from the source-derived session files;
- vocabulary alignment with the source list is clean;
- each session has the designated game block it should have;
- no content is reported missing or awaiting source;
- expected 5 / 10 / 9 / 5 / 5 / 5 / 5 scoring counts match the implementation counts.

Command run:

```text
python tools/build_sessions.py
python tools/audit_session_alignment.py
```

Important process note:

> `tools/build_sessions.py` regenerated the eight session JSON files from the client source. This correctly restored canonical client content, but it also exposed that the map redesign had been stored in client `map_position` fields. The final state now keeps the session files canonical/byte-identical and stores the eight authored map coordinates in `lib/ui/adventure_map_view.dart` instead.

Final hash comparison after rerunning the builder:

```text
No differences between pre-builder and post-builder SHA256 hashes
```

So the delivered session JSON is now consistent with the canonical source generator.

---

## 5. Session-by-session matrix

`PARTIAL` is used where some functionality is verified by code/tests but the **full user journey was not walked interactively in Chrome for that session**.

| Session | Story / Game | LEARN | EXPLORE | SIMULATE | PLAY | RESULTS/PROGRESS | Overall |
|---|---|---|---|---|---|---|---|
| 1 | A Loving Family / Build the Main Idea | PARTIAL | PARTIAL | PARTIAL | PASS by gameplay interaction tests; browser playthrough not fully completed | PARTIAL | **PARTIAL** |
| 2 | The Helpful Neighbors / Word Search | PARTIAL | PARTIAL | PARTIAL | PASS by gameplay interaction tests; browser playthrough not fully completed | PARTIAL | **PARTIAL** |
| 3 | A Sunday Visit / Picture Ordering | PARTIAL | PARTIAL | PARTIAL | PASS by gameplay interaction tests; browser playthrough not fully completed | PARTIAL | **PARTIAL** |
| 4 | The Helpful Classmates / Word Hunt | PARTIAL | PARTIAL | PARTIAL | PASS by gameplay interaction tests; browser playthrough not fully completed | PARTIAL | **PARTIAL** |
| 5 | Our School Garden / Grow the Word Garden | PARTIAL | PARTIAL | PARTIAL | PASS by gameplay interaction tests; browser playthrough not fully completed | PARTIAL | **PARTIAL** |
| 6 | The Safe Road / Sentence Builder | PARTIAL | PARTIAL | PARTIAL | PASS by gameplay interaction tests; browser playthrough not fully completed | PARTIAL | **PARTIAL** |
| 7 | Helping Our Barangay / Barangay Mission Board | PARTIAL | PARTIAL | PARTIAL | PASS by gameplay interaction tests; browser playthrough not fully completed | PARTIAL | **PARTIAL** |
| 8 | Learning About Our Place / Story Treasure Quest | PARTIAL | PARTIAL | PARTIAL | PASS by gameplay interaction tests; browser playthrough not fully completed | PARTIAL | **PARTIAL** |

### What is fully verified

- **Scoring counts and mechanics:** each designated game is covered by `test/game_mechanics_test.dart`, including wrong-answer, correct-answer, retry, hint, completion, and scoring behavior where relevant.
- **Session content presence and readiness:** all eight sessions are `content_ready: true`.
- **Content alignment audit:** zero issues.
- **Session order and designated games:** all eight verified against source/content.
- **Session content integrity after generator rerun:** byte-identical hashes confirmed.
- **Testing result:** all Flutter tests pass.

### What is not fully verified

- A **complete, uninterrupted Chrome walk-through for all eight sessions** from LEARN through PROGRESS was not completed in this pass.
- Therefore, no session is honestly marked as a full `PASS` for the entire end-to-end journey.

---

## 6. Phase-by-phase results

### Phase A — LEARN

**Status: PARTIAL.**

Verified:
- Session list, story titles, pages, vocabulary, and translations are present in session JSON.
- Browser verification confirmed Session 1 opens correctly.
- Earlier browser captures (still applicable to unchanged reader code) showed:
  - `review/web_shots/46_session1_intro.png` — Session 1 intro and story pages.
  - `review/web_shots/47_reader.png` — reader with tappable vocabulary.
  - `review/web_shots/49_word_help.png` — Word Help dialog with definition and translations.
  - `review/web_shots/101_session1_reader.png` — reader for current profile build.
  - `review/web_shots/102_reader_step4.png` — page 4 and story-check question visible.

Not fully verified:
- LEARN content for **Sessions 2–8** was not manually opened one-by-one in Chrome in this pass.
- Audio/TTS playback was not verified on the browser or a physical device.

### Phase B — EXPLORE

**Status: PARTIAL.**

Verified:
- Session content audit (`TOTAL ISSUES: 0`) confirms the story/vocabulary alignment for all eight.
- Session 1 browser capture shows the story-check flow opens correctly after page 4.
- `session_content_test.dart` and `session_flow_test.dart` verify the explore/SIMULATE activity structures and answer judging paths.

Not fully verified:
- A complete, repeated, interactive Chrome traversal of **every explore question across all eight sessions** was not completed.
- Individual EXPLORE interactions other than Session 1 were not visually inspected in-browser.

### Phase C — SIMULATE

**Status: PARTIAL.**

Verified:
- All required guided practice data is present in the session files.
- Automated tests cover the logical answer/rejection paths for the activity models.

Not fully verified:
- No complete browser walk-through of all SIMULATE tasks was completed.
- Retry/hint behavior is proven by game mechanics tests, but not by a full Chrome human journey for all sessions.

### Phase D — PLAY

**Status: PASS in automated interaction tests; browser E2E not fully completed.**

Verified by `test/game_mechanics_test.dart`:
- Main Idea Board — wrong option rejected; correct idea/detail accepted; completion tracked.
- Word Search — grid opens questions after final word; scattered selection rejected.
- Picture Order — correct/incorrect ordering handled; completion flow works.
- Word Hunt — context questions scored; track-catching alone does not inflate score.
- Word Garden — correct plants grow; wrong answers remain; completion flow works.
- Sentence Builder — bad ordering rejected; correct sentence accepted; completion flow works.
- Barangay Mission Board — question mode works with 5 supplied questions; wrong choice rejected; retry/completion works.
- Story Treasure Quest — chest stays shut on wrong answer; opens on correct answer; retry/completion works.

Session-by-session expected vs actual:

| Session | Game | Expected | Automated result |
|---|---|---:|---|
| 1 | Build the Main Idea | 5 | Trigger paths and scoring verified |
| 2 | Word Search | 10 | 5 word tracks + 5 questions; mechanics verified |
| 3 | Put the Pictures in Order | 9 | 4 ordering items + 5 questions; mechanics verified |
| 4 | Word Hunt | 5 | Question scoring verified; tracks are practice-only |
| 5 | Grow the Word Garden | 5 | Only correct answers grow plants; mechanics verified |
| 6 | Tap to Make a Sentence | 5 | 2 sentences + 3 questions; mechanics verified |
| 7 | Barangay Mission Board | 5 | 5 mission questions; question fallback is intentional |
| 8 | The Story Treasure Quest | 5 | 5 treasure stops; chest opens only on correct answer |

Browser captures exist for individual game screens/hubs:
- `review/web_shots/50_games_hub.png`
- `review/web_shots/52_main_idea_game.png`
- `review/web_shots/53_main_idea_correct.png`

But a complete browser playthrough for all eight games was not completed in this pass.

### Phase E — RESULTS and PROGRESS

**Status: PARTIAL.**

Verified:
- Unit/widget tests cover scoring, pass/fail, unlocking, save/load, and learner attribution.
- Session 1 completion opens the intro and `Continue Learning` is functional.
- Scoring and 80% style threshold logic is covered by tests (`learning_logic_test.dart`, `session_flow_test.dart`).
- Practice story unlock bug fixed and verified by regression test.
- `Progress` count is verified as **2 of 8** even if the practice story is present, so the eight-session count is not inflated.

Not fully verified:
- Browser E2E from game completion → RESULTS → PROGRESS for all eight sessions was not completed.
- Refresh-persistence in the browser after completing a session was not re-tested in this pass.
- Full browser reporting of unlock transition from Session N to Session N+1 was not completed for all sessions.

---

## 7. Individual and Partner Mode results

### Individual Mode

**Status: PARTIAL (greeting and setup verified; full end-to-end journey not fully browser-tested).**

Verified:
- `Individual` setup hides second reader and completes profile with one learner.
- Adventure Map displays `Hi, Ana!` when only one reader is active.
- Attribution logic and Individual-only progression are covered by widget tests.
- Screenshot: `review/web_shots/93_individual_map.png`

Not fully verified:
- Full browser run of Session 1 in Individual Mode from map → final result → progress.

### Partner Mode

**Status: PARTIAL (greeting and setup verified; full end-to-end journey not fully browser-tested).**

Verified:
- Partner setup accepts two readers and displays `Hi, Ana & Ben!`.
- Both names are shown on the Adventure Map when Partner Mode has one learner per slot.
- Learner attribution and Partner turn handling are covered by widget tests.
- Adventure Map displays correct two-name greeting in browser.
- Session 1 intro opens from the map with Continue Learning.
- Screenshot: `review/web_shots/92_partner_map.png`

Not fully verified:
- A full Partner interaction journey (alternating learners through a complete session) was not completed in browser.
- Browser refresh persistence with two learners was not re-tested.

### Mode switching

**Status: PASS at widget level; visual switch not manually re-verified this pass.**

A test now confirms that when Partner Mode is switched to Individual while the home screen is mounted, the greeting updates from `Hi, Ana & Miguel!` to `Hi, Ana!` and no stale paired greeting remains.

---

## 8. Content comparison against client source

**Status: PASS for the compared source/content scope.**

Compared from:
`review/source_content/Session_1-8_readable.txt`

Findings:
- Eight designated games all match the source content and the client mission.
- Scores match the source: 5 / 10 / 9 / 5 / 5 / 5 / 5 / 5.
- No missing vocabulary, missing source pages, or awaiting-source sessions were found.
- No app text was invented beyond the navigation/game shell copy and distractor options needed to play the games; the story, vocabulary, translations and questions come from the source.
- Cebuano/Filipino translations are present per audit.

Known intentional content handling:

- Session 7 uses **five mission questions**, matching the client document’s mission-board description. The optional person/action board is not used because the source does not require it.
- The extra practice story (`story_09_whispering_river.json`) is intentionally outside the eight-session journey and does not appear on the Adventure Map. Its content remains in the app and it remains unlockable.

### Client-review items, if any

None were found by the automated alignment audit. If the client wants pixel-perfect screen titles, the source document contains screen-title phrasing (for example, “Learn About …”) while the app presents session headings using its visual design system. That is a visual presentation difference, not a missing or altered story.

---

## 9. Browser screenshots used as evidence

Key files under `review/web_shots/`:

| File | What it shows |
|---|---|
| `00_home_390.png` | Home/start state in narrow phone |
| `46_session1_intro.png` | Session 1 intro and lesson |
| `47_reader.png` | Reader page 1 with vocabulary bar |
| `49_word_help.png` | Word Help translations dialog |
| `50_games_hub.png` | Games hub with eight session games |
| `52_main_idea_game.png` | Main idea game shell |
| `53_main_idea_correct.png` | Correct answer feedback |
| `64_boot_ready.png` | Profile build boot completed |
| `92_partner_map.png` | Partner greeting `Hi, Ana & Ben!` |
| `93_individual_map.png` | Individual greeting `Hi, Ana!` |
| `94_session1_intro.png` | Continue Learning opens Session 1 |
| `90_resized_desktop_map.png` | Desktop layout; quest card moves to side panel |
| `101_session1_reader.png` | Current build reader |
| `102_reader_step4.png` | Reader page 4 / story check visible |
| `103_after_q1_tap.png` | Test harness tap missed option; selector/coordinates need correction before browser E2E |

`103_after_q1_tap.png` is included as evidence that the browser harness remained on Question 1 after a tap at incorrect coordinates; it is not an application failure.

---

## 10. Browser console status

**Status: PASS for console/page errors in tested flows.**

Observed:
- No application page errors in Chrome sessions that rendered the map, setup, or Session 1.
- Flutter Web logged the expected `<meta name="viewport">` replacement warning.
- Headless Chrome startup is slow; `waitForFunction(() => !document.getElementById('boot'))` sometimes completed after **60–80+ seconds**.
- No crash in profile build.
- Previous debug-mode DDC stall is a Flutter tooling issue, not an application defect.

Not verified:
- Full interactive console across all eight sessions because the full E2E path was not manually traversed.

---

## 11. Automated verification results

### `dart format --set-exit-if-changed lib test`

```text
Formatted 103 files (0 changed)
```

### `flutter analyze`

```text
No issues found!
```

### `flutter test`

```text
All tests passed! (+258)
```

### `python tools/audit_session_alignment.py`

```text
TOTAL ISSUES: 0
```

### `python tools/build_sessions.py`

```text
All eight sessions now carry the client's full content.
```

And the post-builder vs pre-builder hash comparison reported:

```text
No differences
```

Therefore the session generation remains canonical/byte-identical after the map-layout correction.

---

## 12. Files modified in this pass

**App/source files changed:**
- `lib/ui/adventure_map_view.dart`
  - session destinations render only the eight sessions;
  - eight authored map positions moved into code;
  - terrain/path/bridge/stream redesign;
  - small-screen clamp added;
  - practice story removed from map visibility.
- `lib/screens/story_list_screen.dart`
  - Individual/Partner greeting built from actual learner state;
  - mode changes rebuild greeting;
  - wide/desktop layout uses side panel for quest card.
- `lib/state/learning_state.dart`
  - `storyState()` now honours `always_unlocked` for the practice story.
- `lib/ui/opening_sequence.dart`
  - previous fix: clamp opacity path to valid [0,1] range so Chrome does not crash on first frame.
- `lib/ui/adventure_map_view.dart` (final QA layout fix)
  - small-screen map clamp protects the eight destinations from the bottom card.

**Tests changed/added:**
- `test/hub_screens_test.dart` — updated Adventure Map tap coordinate; added Individual and Partner greeting tests; mode-switch greeting test.
- `test/learning_logic_test.dart` — added practice-story unlock regression.

**Session assets:**
- Net change: **none** relative to canonical client generator.
- Local pre-generator backup was preserved, but final delivered JSON matches canonical source.

**Client content:**
- No client story, vocabulary, question, answer, or translation content was rewritten.
- No new dependency added.

**Other:**
- `review/FINAL_FUNCTIONAL_ACCEPTANCE_REPORT.md` created.
- Browser automation written under `review/web_*.js`.
- Browser screenshots written under `review/web_shots/`.

---

## 13. Remaining defects and recommended fixes

### Defect class 1 — Functional test gap

**Remaining gap:** the full Chrome human journey for all eight sessions was not completed in this pass.

**Recommended fix:** run a scripted integration journey for Sessions 1–8 using known answer keys, with explicit pauses for screenshots and human verification. Alternatively, add a Flutter integration test that completes each session with correct inputs and asserts result/unlock state.

### Defect class 2 — Web startup performance

**Remaining issue:** fresh browser load takes roughly **60–90 seconds** before first interactive frame in this environment.

**Impact:** pilot evaluators and automated checks may perceive the app as slow, even though it does render.

**Recommended fix:** use a normal optimized release build for field testing and/or ensure the app is rebuilt and served with warm assets; confirm real-device startup on the intended deployment target.

### Defect class 3 — Browser audio/TTS unverified

**Remaining issue:** voice playback and reading audio have not been proven in Chrome on this pass.

**Recommended fix:** test audio/TTS on the actual target browser and on physical Android hardware, including permissions and installed voices.

### Defect class 4 — Small-phone overlay trade-off remains

**Remaining issue:** the bottom Next Up card still occupies screen space on narrow phones and may visually cover decorative terrain lines at the very bottom.

**Current status:** destinations remain visible; this is not blocking session completion.
**Recommended fix (optional):** make the card collapsible on short screens, or move it to a scrolling panel below the map on very short viewports.

### Defect class 5 — Visual quality ceiling

**Remaining issue:** the map is now coherent and grounded, but still code-drawn storybook art rather than rich production artwork.

**Recommended fix (optional, scope-dependent):** commission additional painted assets for the eight locales/terrains, or use a consistent hand-drawn art pass over the existing 2.5D layout; this should increase perceived quality without changing navigation or content.

### Defect class 6 — Practice story visibility

**Remaining issue:** the extra practice story is no longer mapped as a ninth destination. This is intentional, but users may wonder where it went.

**Current status:** practice story remains available via Library and is always unlocked.

**Recommended fix:** add a short note in the Library grouping or Teacher/Help copy that the practice story is outside the eight-session journey.

### Defect class 7 — Harness fragility

**Remaining issue:** manual browser coordinate clicks are fragile; one Session 1 question tap missed the option because coordinates were above the card.

**Recommended fix:** use semantic targeting or a Flutter integration test suite for future acceptance passes.

---

## 14. Final acceptance verdict

**Overall status: PARTIAL — functionally usable in tested paths, but not yet fully accepted for all eight sessions end-to-end in Chrome.**

What is acceptable **now**:
- Content integrity of all eight sessions.
- Scoring/mechanics of all eight designated games.
- Individual/Partner greeting and mode attribution logic.
- Navigation from Adventure Map to Session 1.
- Test suite, content audit, and canonical generator all pass.
- No application console errors in tested Chrome flows.

What is **not** yet accepted:
- Full browser end-to-end completion of LEARN → EXPLORE → SIMULATE → PLAY → RESULTS → PROGRESS for all eight sessions.
- Physical/browser audio verification.
- Real release-target startup/install verification on Android hardware.
- A final content-signoff by the client for the exact presentation copy.

### Practical next step

Run one full scripted/manual journey per session with the known answer keys and capture evidence, then promote the individual `PARTIAL` rows to `PASS` or convert real failures into defects. If that step reveals nothing, Q-Tales will be functionally accepted for the eight sessions. If even one fails, it must be fixed before release.

---

## 15. Recommendation for immediate release decision

**Do not declare final release acceptance yet.**

The application is materially better and the automated evidence is strong, but release acceptance should not be claimed until the eight-session Chrome journey is completed and audio/playback is verified on the intended target. The app remains a **local verified build**, not a deployed product.
