# FINAL VISIBLE END-TO-END PLAYTEST REPORT
**Project (ONLY):** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3`  
**Date:** 2026-11-09 (inspection performed). `AppDev_v2` not accessed/modified. No source modified during this evaluation. No APK generated/installed/published. No progress bypass/faking. No physical device testing.

## 1. Browser and test environment
- **Visible app (inspected, not interactively automated):** Chrome window **"Q-Tales - Google Chrome"** (PID 37172) launched by Flutter with `--remote-debugging-port=62123`, `--user-data-dir=C:\Users\Teacher\AppData\Local\Temp\flutter_tools.7d8ba343\flutter_tools_chrome_device.a080c5c0`.
- **App URL:** `http://localhost:61795/` (CDP page target `0A498016881ED41BE248E7BF3B6094DB`, title `Q-Tales`). Web server listening on 61795 (dartvm PID 94608).
- **Dev server:** `flutter run -d chrome` (dart PID 15996) started **2026-11-08 23:23:55**. **Critical:** this predates the **2026-11-09** application-wide single-attempt/randomization fixes committed in source during this session. The running visible build is therefore likely **STALE** relative to current `AppDev_v3` source (the same class of issue as the earlier "Have another look" screenshot from an older build). A valid final acceptance of *current* code requires running the current source (e.g., restart `flutter run -d chrome` from `AppDev_v3` with user awareness; reuse was preferred but correctness takes priority).
- **Evidence captured (legitimate, non-fabricated):** `review/final_visible_playtest/ENVIRONMENT_SNAPSHOT.txt`. No gameplay screenshots fabricated. Per-session/game screenshots from actual visible interaction: **NOT CAPTURED** (see Limitations).
- **Current source validation (automated, not a substitute for visible play):** `flutter analyze` **No issues found**; `flutter test` **294 passed, 0 failed** (2026-11-09). See `review/APPLICATION_WIDE_ASSESSMENT_AND_RANDOMIZATION_REPORT.md`.

## 2. Dedicated learner used
**NOT VERIFIED / NOT EXECUTED.** I did not create or reset a dedicated test learner/profile because I could not safely perform visible UI interaction without browser automation tooling and because the running build is stale. Before any visible playtest, create/use a **dedicated test learner** in the app, preserve existing real learner records, and reset **only** that dedicated profile if needed.

## 3. Starting progress state
**NOT VERIFIED.** Must be inspected in the visible app on a current-source build and recorded (screenshots + notes) before starting S1.

## 4–5. Session-by-session journey & actual mini-game interaction results
Full legitimate journey S1→S8 (READ→EXPLORE→TASKS→GAME→RESULT→PROGRESS, earn ≥80% to unlock, mixed correct/incorrect) was **NOT EXECUTED** via visible automated interaction.

| Session | Story | Official mini-game | Max | Visible play status | Notes |
|---|---|---:|---:|---|---|
| 1 | A Loving Family | Build the Main Idea | 5 | **NOT VERIFIED** | Interact via idea/detail/questions UI; verify single-attempt/proceed on wrong. |
| 2 | The Helpful Neighbors | Word Search | 10 | **NOT VERIFIED** | Actually locate/select words in grid; complete questions. |
| 3 | A Sunday Visit | Picture Ordering | 9 | **NOT VERIFIED** | Actually arrange picture cards/tiles; submit order; complete questions. |
| 4 | The Helpful Classmates | Word Hunt | 5 | **NOT VERIFIED** | Locate required words and answer questions via UI. |
| 5 | Our School Garden | Grow the Word Garden | 5 | **NOT VERIFIED** | Perform grow/interactions; verify no plant on wrong but proceeds/recorded. |
| 6 | The Safe Road | Sentence Builder | 5 | **NOT VERIFIED** | Construct sentence by tapping/arranging tiles; submit; questions. |
| 7 | Helping Our Barangay | Barangay Mission Board | 5 | **NOT VERIFIED** | Complete missions/pairings/questions via UI. |
| 8 | Learning About Our Place | Story Treasure Quest | 5 | **NOT VERIFIED** | Navigate/complete quest stops via UI. |

## 6. Screenshots and evidence paths
- `review/final_visible_playtest/ENVIRONMENT_SNAPSHOT.txt` — environment/URL/CDP/build-staleness evidence.
- **Required gameplay screenshots (not captured):** home/learner entry, S01 READ/TASKS/incorrect+correct feedback, every mini-game initial+completed, each results/progress/unlock, S08 final results. Naming convention to use when executed: `S01_build_main_idea_initial.png`, `S01_build_main_idea_completed.png`, ..., `S08_treasure_quest_initial.png`, `S08_treasure_quest_completed.png`, plus `S0X_results.png`, `S0X_progress.png`, `S0X_incorrect_feedback.png`, `S0X_correct_feedback.png`.

## 7. Correct and incorrect answer behavior
**Source/test-backed (current code):** single-attempt implemented for TASKS and the 8 designated PLAY games + adventure maze: correct records points/hit and proceeds; incorrect records actual wrong/0 points/miss, shows feedback with correct answer/explanation, **Continue advances** (no retry-until-correct). `flutter test` 294 pass. **Visible browser verification on current build:** **NOT VERIFIED** (running app stale; no UI automation performed). Must be rechecked on current-source build, especially that "Have another look"/retry-block does not appear.

## 8. Randomization observations
**Source/test-backed:** TASKS choices/ordering attempt-seeded and stable during active attempt (cached, no `build()` reshuffle); correct mapping preserved. PLAY/reader use stable index/cached shuffles in places (see limitations in app-wide report). **Visible verification:** **NOT VERIFIED** — inspect initial arrangements, confirm no reshuffle on Continue/rebuild, restart dedicated session for fresh arrangement, verify correct mapping after shuffle.

## 9. Game UI/UX observations
**NOT VERIFIED** in visible browser by this agent. Evaluate on current-source build: completeness, understandable instructions, visible controls/assets, Grade 4 appropriateness, responsiveness, feedback clarity, animations, accidental taps/blocked controls, mobile-sized and desktop viewports (clipping/overflow/scroll/overlap). Record defects separately without redesigning.

## 10. Actual scores and percentages
**NOT VERIFIED.** For each session record: correct, incorrect, total answered, final score, percentage, max score (S1=5,S2=10,S3=9,S4=5,S5=5,S6=5,S7=5,S8=5), and confirm Results/Progress match.

## 11. Progression and unlocking results
**Source/test-backed:** completion ≠ passing ≠ unlocking; 80% threshold unchanged; <80% can finish/view results but does not unlock; legitimate ≥80% unlocks; no duplicate scoring; persistence guarded (`_argsLoaded` etc.). **Visible verification:** **NOT VERIFIED** — do not bypass locks; confirm legitimate unlocks only after meeting requirement.

## 12. Partner Mode findings
**NOT EXECUTED** (and should follow primary Individual journey). Source preserves learner attribution in recorded answers; full alternating UI flow on real device/browser not verified here.

## 13. Bugs and reproduction steps
**No new bugs reproduced via visible interaction in this pass** (none executed). **Known risk to revalidate:** visible "Have another look"/retry-until-correct behavior on **old/stale builds**; confirm absent on **current** build. Any defects found during manual playtest must be documented with: session, screen, exact steps, expected vs actual, screenshot.

## 14. PASS/FAIL per session and mini-game
| Item | Status |
|---|---|
| S1 A Loving Family / Build the Main Idea | **NOT VERIFIED** |
| S2 The Helpful Neighbors / Word Search | **NOT VERIFIED** |
| S3 A Sunday Visit / Picture Ordering | **NOT VERIFIED** |
| S4 The Helpful Classmates / Word Hunt | **NOT VERIFIED** |
| S5 Our School Garden / Grow the Word Garden | **NOT VERIFIED** |
| S6 The Safe Road / Sentence Builder | **NOT VERIFIED** |
| S7 Helping Our Barangay / Barangay Mission Board | **NOT VERIFIED** |
| S8 Learning About Our Place / Story Treasure Quest | **NOT VERIFIED** |
| Single-attempt (current source/tests) | **PASS (code/tests)** / **NOT VERIFIED (visible current build)** |
| Randomization (current source/tests) | **PASS (code/tests, with noted limits)** / **NOT VERIFIED (visible)** |
| 80% progression integrity (source/tests) | **PASS (code/tests)** / **NOT VERIFIED (visible)** |

## 15. Overall application acceptance verdict
**NOT VERIFIED — BLOCKED for final visible end-to-end acceptance in this automated pass.** Current source quality gates are strong (`flutter analyze` clean, **294/294 tests pass**, app-wide single-attempt/randomization fixes implemented), but the user-requested **visible browser playthrough of all 8 sessions and every official mini-game** was not completed because: (1) no browser automation tooling (Playwright/Selenium/CDP WebSocket client) is available to this agent for reliable Flutter UI interaction; (2) Flutter web interaction (especially CanvasKit-rendered games like Word Search drag/select, Picture Ordering, Sentence Builder, etc.) cannot be safely/correctly automated without appropriate tooling; (3) the already-running app at `http://localhost:61795` was started **before** the 2026-11-09 fixes and is likely stale. **The app is NOT accepted or rejected by this report** — it requires a real visible playtest on a **current-source build**.

## 16. Limitations where actual interaction was not possible
1. **No visible UI automation capability:** agent has no Playwright/Selenium/MCP browser tool and cannot perform mouse/keyboard/touch interactions in the user's visible Chrome. Chrome CDP port (62123) was identified, but without an installed WebSocket CDP client and given Flutter canvas rendering, reliable game interaction/screenshot capture of gameplay states was not feasible within constraints.
2. **Stale running build:** `flutter run -d chrome` started 2026-11-08 23:23:55; source fixes made 2026-11-09. Testing stale build would not validate latest behavior.
3. **Flutter web rendering:** mini-games may render via CanvasKit/canvas; DOM selectors alone are insufficient for true gameplay validation.
4. **No progress/learner manipulation performed** (as required). Dedicated test learner not created.

## Required manual visible playtest script (execute on current-source build)
1. **Prep (current source):** stop old server if needed and run `flutter run -d chrome` from `AppDev_v3` (confirm `http://localhost:61795` shows new behavior). Keep browser visible. Record viewport.
2. **Dedicated learner:** create/select a test learner; preserve real records; reset only this profile if clean state needed. Screenshot home/entry.
3. **For Sessions 1–8 in order (legitimate unlocks only):** READ story → EXPLORE checks → TASKS (answer some wrong: confirm **actual wrong recorded, 0 pts, shows correct answer+explanation, Continue advances — never forced to pick correct**; answer enough correct to reach **≥80%**). → GAME: play the **actual mechanic** (S1 Build the Main Idea 5; S2 Word Search 10 — find/select words; S3 Picture Ordering 9 — arrange cards; S4 Word Hunt 5 — locate/answer; S5 Grow the Word Garden 5 — grow interactions; S6 Sentence Builder 5 — build sentence; S7 Barangay Mission Board 5 — missions; S8 Story Treasure Quest 5 — quest). → RESULT (verify correct/incorrect/total/score/%). → PROGRESS (verify persistence/unlock; <80% would show results but not unlock — do not fail intentionally). Capture initial+completed screenshots per mini-game and feedback/results/progress.
4. **Randomization:** observe answer/choice/tile arrangements; confirm stable during active attempt and after Continue; restart dedicated session to compare fresh arrangement; verify correct mapping remains valid.
5. **UI/UX:** check instructions, assets, responsiveness, mobile+desktop viewports, feedback clarity, no blocked controls.
6. **Partner Mode (separate, optional after Individual):** verify two identities, turn indicators, correct attribution, no score transfer, consistent correct/wrong handling.
7. **Save evidence** to `review/final_visible_playtest/` with meaningful names and update statuses in this report.

**Status key:** PASS = visibly played and verified; FAIL = reproducible defect; BLOCKED = genuine blocker; NOT VERIFIED = insufficient actual interaction evidence.
