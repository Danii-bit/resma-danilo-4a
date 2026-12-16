# Application-Wide Assessment and Randomization Report
**Date:** 2026-11-09 (workspace)  
**Project:** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3` only. `AppDev_v2` not accessed/modified. **No APK generated. Physical-device testing not claimed.**  
**Checkpoint:** `review/checkpoints/APPWIDE_ASSESSMENT_20261109-012325.zip` (created before modifications in this pass).

## 1. Root cause of the remaining incorrect-answer progression problem
The “Have another look”/retry-until-correct behavior (Continue closed feedback but the learner still had to answer correctly to advance) existed in multiple layers, not only the previously fixed TASKS match handler:

1. **TASKS (fixed in prior pass, preserved):** match/choice/ordering flows and `story_reader_screen.dart` STORY CHECK were moved toward single-attempt; `_argsLoaded` preserved.
2. **PLAY mini-games (fixed in this pass):** question/answer and scored submission handlers in the 8 designated session games and `adventure_maze_game.dart` recorded hit/miss but, on wrong answers, showed feedback with **“Try again”** and executed **`if (!ok) return;`** (or reset and returned) after the dialog. Pressing the dialog button only dismissed the popup; the handler then bailed out without advancing state, leaving the learner on the same question/step until a correct answer was given. Examples: `mission_board_game.dart`, `main_idea_board_game.dart`, `treasure_quest_game.dart`, `word_hunt_game.dart`, `word_search_game.dart` question phases; `word_garden_game.dart` item+question phases; `sentence_builder_game.dart` build+question phases; `picture_order_game.dart` check+question phases; `adventure_maze_game.dart`.
3. **`picture_order_game.dart` (flow fix):** after changing to proceed-on-submit, ordering submission with no follow-up questions entered asking mode without completing; fixed to call `onComplete()` when `questions.isEmpty`.

**Trace (fixed):** USER TAP → answer validation (actual selection) → hit/miss recorded in `GameSession`/state → feedback popup shows selected/correct answer + explanation → **Continue** dismisses → handler **always advances/completes** (no `return` on wrong) → next question/item/step or `onComplete()` → game finish records `GameResult` via `GameScreen._finish`/`LearningState.recordGameResult` (progress/session flows preserved). TASKS path: `ActivityHostScreen` records `ResultAttempt`/`recordAnswer` per response and advances; `recordAttempt` computes score at end of TASKS walk.

## 2. Exact source files changed (this pass)
- `lib/games/mission_board_game.dart` — task pairing + question mode: single-attempt, correct answer shown, proceed on wrong/correct.
- `lib/games/main_idea_board_game.dart` — idea/detail selection + question mode: single-attempt, record outcome, reveal correct reference, proceed.
- `lib/games/treasure_quest_game.dart` — stop answers: single-attempt, correct answer shown, advance on wrong/correct.
- `lib/games/word_hunt_game.dart` — question phase: single-attempt, proceed.
- `lib/games/word_search_game.dart` — question phase: single-attempt, proceed.
- `lib/games/picture_order_game.dart` — ordering check (completed response) + question phase: single-attempt, record miss/hit, show correct order/answers, proceed; complete when no questions.
- `lib/games/word_garden_game.dart` — grow items + question phase: single-attempt, proceed (no plant on wrong, recorded).
- `lib/games/sentence_builder_game.dart` — sentence submission + question phase: single-attempt, proceed.
- `lib/games/adventure_maze_game.dart` — route steps: single-attempt, proceed.
- `lib/screens/activity_host_screen.dart` — attempt-seed support (`attempt_seed` arg, generated on fresh walk) for stable/fresh TASKS choice+ordering randomization; seed passed forward in navigation.
- `test/_repro_answer_validation_test.dart`, `test/answer_judgement_test.dart`, `test/game_mechanics_test.dart`, `test/critical_answer_validation_audit_test.dart`, `test/minigame_answer_validation_audit_test.dart` — updated to verify new required single-attempt/proceed behavior while preserving validation that wrong answers are **not** accepted/scored as correct (no test weakening of validation intent; superseded retry-until-correct flow expectations rewritten).
- `review/APPLICATION_WIDE_ASSESSMENT_AND_RANDOMIZATION_REPORT.md` (this report).

**Preserved (not reverted):** latest TASKS answer-validation fixes, single-attempt TASKS/story-check changes from prior pass, `_argsLoaded` result-persistence guard, 80% threshold, session content, no redesign.

## 3. Sessions and mini-games audited
| Session | Title | TASKS types (from JSON) | Designated PLAY game | Status |
|---:|---|---|---|---|
| 1 | A Loving Family | match, complete_sentence×3, match | `main_idea_board` | **Audited/fixed.** TASKS single-attempt (matches/choices). Main idea board: idea/detail/questions single-attempt, proceed. |
| 2 | The Helpful Neighbors | multiple_choice×5 | `word_search` | **Audited/fixed.** TASKS choices single-attempt. Word search question phase single-attempt/proceed; grid-find mechanic preserved. |
| 3 | A Sunday Visit | ordering, multiple_choice×4 | `picture_order` | **Audited/fixed.** TASKS ordering/choices single-attempt. Picture order: submitted order recorded (correct/incorrect) and proceeds; questions single-attempt. |
| 4 | The Helpful Classmates | multiple_choice, match×2 | `word_hunt` | **Audited/fixed.** TASKS/matches single-attempt. Word hunt question phase single-attempt; word-track practice mechanic preserved. |
| 5 | Our School Garden | ordering, match, multiple_choice | `word_garden` | **Audited/fixed.** TASKS single-attempt. Word garden grow items + questions single-attempt/proceed (no plant on wrong, recorded). |
| 6 | The Safe Road | sentence_order×2, complete_sentence, match, ordering | `sentence_builder` | **Audited/fixed.** TASKS single-attempt. Sentence builder submission + questions single-attempt/proceed. |
| 7 | Helping Our Barangay | match, multiple_choice×2 | `mission_board` | **Audited/fixed.** TASKS/match single-attempt. Mission board task pairing + questions single-attempt/proceed. |
| 8 | Learning About Our Place | multiple_choice×2, complete_sentence, multiple_choice | `treasure_quest` | **Audited/fixed.** TASKS choices single-attempt. Treasure quest stops single-attempt/proceed. |

Also fixed: `adventure_maze_game.dart` (non-S1-8 designated, applicable mini-game) single-attempt/proceed. `ChoiceRoundGame` already advanced after scored answers (verified); hint “Try again” is pre-answer hint UX, not a scored retry block. `story_match_game` memory-match mechanic (miss recorded, cards flip back; completion requires matching) preserved as game-specific mechanic; no auto-accept defect. Other non-designated games not exhaustively converted beyond identified blocking patterns; 8 official sessions/games covered.

## 4. Single-attempt behavior verification
- **Correct:** actual selection/response captured, validated, recorded correct, points/hits awarded where applicable, feedback shown, advances.
- **Incorrect:** actual selection/response captured, validated, recorded incorrect, zero points/miss (no correct credit), feedback shows **selected answer + correct answer + explanation** (where applicable), **Continue advances immediately** — no retry required, learner never forced to select correct answer to proceed.
- **Verified by tests:** TASKS single-attempt/match suites (`tasks_match_answer_validation_test.dart`, `tasks_match_all_sessions_test.dart`, `tasks_single_attempt_results_test.dart`, `tasks_sessions_238_verification_test.dart`), story reader/randomization check, and rewritten game mechanics/validation tests covering S1,3,5,6,7,8 flows under single-attempt.

## 5. Correct/incorrect result recording verification
- `ResultAttempt`/`recordAnswer` record per-response details (`itemId`, `selectedAnswer`, `correctAnswer`, `pointsEarned`, `timestamp`, `learnerId`) where used (TASKS/matches/story checks). Wrong = 0 points; correct = 1. Match activities record one `ResultAttempt` per pair with actual outcomes.
- PLAY games record outcomes via `GameSession` hit/miss and final `GameResult` (`score`, `attempts`, `correct`, `incorrect`, `completed`, `skillsTrained`, `studentId`). No automatic correction of learner answers.
- Verified: wrong not accepted as correct in targeted tests; mixed results produce accurate scores (e.g., 3/5 = 60% in TASKS summary test); incorrect answers not discarded.

## 6. Progression verification
- **Completion vs performance vs passing:** separated. Completing all required interactions records performance; `recordAttempt` sets `passed` only when best meets `required` (80% minus epsilon). Below 80%: learner can finish/view results, but story not marked completed/unlocked solely by failing score. 80% threshold unchanged.
- **No duplicate scoring/completion:** TASKS locks answered pairs/questions; `_argsLoaded` prevents arg reload overwriting; `_creditStory`/`_countedAnswers` dedup supports composite item keys. Navigation/result capture verified in existing + updated tests.

## 7. Partner Mode verification
- Individual learner attribution preserved: answers recorded against resolved/active learner; `ResultAttempt` includes `learnerId` where available. No cross-learner leakage found in code paths reviewed.
- **Tests:** `tasks_match_answer_validation_test.dart`, `tasks_single_attempt_results_test.dart` (Elaine/Danilo attribution/no leakage). `GameScreen` captures learner identity at play start and supports partner pass on replay. **Limitation:** full alternating Partner Mode UI flow across all screens on physical Android not executed.

## 8. Randomization implementation and lifecycle
- **TASKS multiple-choice (`ActivityHostScreen`):** options shuffled once per question screen via cached `_shuffled = shuffleAnswerOptions(..., random: Random(_attemptSeed ^ index * 131 ^ act.id.hashCode))`. Stable during active attempt/widget rebuilds (cached, args loaded once via `_argsLoaded`). `attempt_seed` generated on fresh walk when absent and passed forward across activity navigation — fresh per new TASKS attempt/walk, stable within that attempt.
- **TASKS ordering:** initial tile display shuffled with attempt+activity/index seed; authored correct order (`act.items`) preserved; checked against correct order.
- **Matches:** option lists are authored per pair; learner selection validated against `pair.answer`; correct mapping preserved. (Match option positions are content-defined; changing them requires care to preserve meaning — no unsafe reshuffle applied.)
- **Story reader explore checks:** options shuffled per question render with deterministic index seed (stable per question view). Correct mapping preserved by `shuffleAnswerOptions`. *Limitation:* not explicitly attempt-seeded from a stored attempt lifecycle value; fresh on new screen entry in typical flows.
- **PLAY games:** most use `shuffleAnswerOptions`/`shuffled` with index-based seeds (stable per round/question render). Correct answer compared against shuffled `correctIndex`/value. *Limitation:* seeds are largely deterministic per index, not globally tied to a stored new-attempt seed; “fresh on genuinely new session attempt” is strongest for TASKS and for games that reshuffle on fresh play instances, but not uniformly attempt-seeded everywhere. No uncontrolled shuffling inside `build()` was introduced by this pass.
- **Word Search/Picture Ordering/Sentence Builder:** preserve required words/valid solution and authored correct sequences; picture/sentence initial displays/tile mechanics preserved per game design.

## 9. Before-and-after behavior
| Scenario | Before (reported/old) | After |
|---|---|---|
| Wrong TASKS choice/match (some paths) | Feedback shown but learner forced to retry until correct / blocked | Actual wrong recorded (0 pts), correct answer+explanation shown, **Continue advances**; match pair locks, completes when all answered |
| Wrong PLAY question/stop/submission (8 designated games) | “Try again” + handler returned; stayed on same item until correct | Wrong recorded as miss/incorrect, correct answer shown, **Continue advances/completes** |
| “Have another look” screenshot path | Dialog implied retry; advancement blocked | “Have another look” text removed from `lib/`; equivalent flows now “Not quite”/recorded with Continue→advance (screenshot was from older build) |
| Results | Could over-credit retry behavior in old flows | Reflect actual correct/incorrect responses and points |
| Randomization | TASKS options cached but not attempt-seeded in all cases | TASKS attempt-seeded + stable during attempt; correct mapping preserved |

## 10. Test results
- `flutter analyze`: **No issues found** (2026-11-09).
- `flutter test`: **294 passed, 0 failed** (2026-11-09). Existing validation intent preserved; tests whose flow assertions depended on superseded retry-until-correct behavior were rewritten to the new required single-attempt/proceed behavior.

## 11. Remaining limitations
- **No APK generated. No install/publish/distribution/upload. Physical-device testing not performed/claimed.** The reported “Have another look” screenshot must be revalidated on a **new build from this source** (authorized separately).
- Some non-designated/legacy mini-games (e.g., `story_match` memory mechanic, and others not in the 8-session mapping) were not fully converted where mechanics are intrinsically different; no auto-accept defect identified. `ChoiceRoundGame` hint UX retained.
- Randomization freshness is **fully attempt-seeded for TASKS** (choices/ordering). Story-reader explore and several PLAY games use stable index-based seeds/cached shuffles; they avoid rebuild reshuffles and preserve correct mapping, but a unified stored-attempt-seed across every PLAY/reader surface was not implemented in this pass.
- Construction/puzzle “wrong submission proceeds” changes game feel (single attempt) as required for assessment accuracy; mechanics preserved as much as possible (no invented scoring rules), but on-device UX should be reviewed.
- Partner Mode alternating physical-Android flow not executed. Word Help `NEEDS_REVIEW` entries remain separate.