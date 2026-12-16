# TASKS Single-Attempt Answering and Accurate Results Audit
**Date:** 2026-11-09 (workspace)  
**Project:** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3` only. `AppDev_v2` not accessed/modified. **No APK generated. Physical Android testing not claimed.**

## 1. Files modified
| File | Change |
|---|---|
| `lib/models/app_models.dart` | Extended `ResultAttempt` (backward-compatible): optional `itemId`, `selectedAnswer`, `correctAnswer`, `pointsEarned` (default 1/0 from `correct`), `timestamp`, `learnerId`. `toJson/fromJson` preserve these fields. |
| `lib/state/learning_state.dart` | `recordAnswer`/`_countAnswer` accept optional detail fields and record `points_earned`, selected/correct answers, per-item log entries. Per-item progress key supports `activityId::itemId` when `itemId` provided (backward-compatible). `_countedAnswers`/`_creditStory` made aware of `ResultAttempt.itemId`/composite keys to avoid duplicate counting and to preserve dedup. 80%/progression logic unchanged. |
| `lib/screens/activity_host_screen.dart` | **Single-attempt TASKS behavior.** Choice/ordering: records actual selection + correct answer, awards points only for correct (0 for incorrect), shows incorrect feedback with correct answer + explanation, proceeds after both correct/incorrect (no retry-to-score), submission guard. **Match (S1,4,5,6,7 and any match):** single attempt per pair; locks pair after any answer; records actual selection (0 pts if wrong); shows learner selection as wrong and reveals correct as feedback; **no retry**; proceeds to next unanswered pair; **completes when all pairs answered regardless of correctness**; adds **one `ResultAttempt` per pair** with accurate fields (no duplicates). Completion/correctness separated (summary shows “X out of N correct”). |
| `lib/screens/story_reader_screen.dart` | STORY CHECK/explore comprehension: proceeds after incorrect (records actual selection/correct answer, shows correct answer + explanation). Single attempt per question in flow; no forced retry. |
| `test/tasks_match_answer_validation_test.dart` | **Rewritten** (superseded retry-until-correct behavior) to verify single-attempt, lock/no-retry/0 pts, correct answer shown, mixed completion, per-pair accurate `ResultAttempt`s, learner attribution, completion!=passing and 80% unchanged. |
| `test/tasks_match_all_sessions_test.dart` | **Rewritten** (superseded retry-until-correct behavior) to verify every match activity in S1,4,5,6,7 (actual JSON): single attempt per pair, mixed completion, accurate per-pair results/no duplicates/proceeds, learner recorded, 80% unchanged. |
| `test/tasks_sessions_238_verification_test.dart` | Updated expectations for single-attempt feedback/proceeding and accurate recording (S2/S3/S8 choice interactions, actual JSON). |
| `test/tasks_single_attempt_results_test.dart` | **Added:** choice single-attempt (correct answer shown, proceeds, 0 pts, accurate recording), Partner Mode attribution/no leakage, final results mixed score accuracy + completion!=passing + 80% unchanged. |
| `test/randomization_test.dart` | Updated wrong-answer feedback expectation to single-attempt behavior (“Not quite”/correct answer shown) while preserving shuffle/answer-identity validation. |

No unnecessary redesign/refactoring. Original session content/scoring values preserved. 80% threshold preserved.

## 2. Final answering behavior (TASKS / applicable)
- **Correct:** selected answer recorded, marked correct, point awarded (`points_earned` 1), positive feedback + explanation, proceeds to next question.
- **Incorrect:** actual incorrect answer recorded, marked incorrect, **0 points**, shows incorrect feedback + **correct answer** + explanation, learner’s selection **not replaced**, **no retry required**, proceeds.
- **Single attempt:** once answered, question/pair not re-answerable to increase score (choices/ordering navigate after answer; match pairs lock on first answer; submission guards added).
- **Match (per pair):** validate actual selection; record correct/incorrect with details; show feedback; lock answered pair; move to next unanswered pair; incorrect pair does **not** block completion; activity completes when **all pairs answered** regardless of correctness. Mechanics/content preserved.

## 3. Scoring changes
- Incorrect responses earn **0 points** (`pointsEarned`/`points_earned` 0). Correct responses earn 1 point (existing unit).
- Match activities now contribute **one `ResultAttempt` per pair** (instead of one activity-level “all correct” result), so story attempt score reflects actual per-pair performance (e.g., 2/3 correct pairs count as 2 correct responses in that segment). This makes scores accurate per actual responses.
- `recordAttempt` score remains `correct/total` over `ResultAttempt`s; 80% `requiredScore` unchanged. Passing/unlocking logic unchanged.

## 4. Results/recording behavior
Per response (where supported) now preserved: session/story context via state, `activity_id`, `item_id` (question/pair) for granular cases, `learner_id`, `selected_answer`, `correct_answer`, `correct`, `points_earned`, `timestamp`. `recordAnswer` logs detailed entries and updates per-item progress; `ResultAttempt` records carry details into task results/`recordAttempt`.
- Final results accurately summarize performance (verified: mixed 3/5 = 60%). Both correct and incorrect responses present.
- **No duplicate `ResultAttempt`/scoring:** answered pairs lock (no retry records for score); activity completion adds per-pair results once; `ActivityHostScreen` guarded against arg reload overwriting in-progress results (`_argsLoaded` retained). `_creditStory`/`_countedAnswers` dedup updated for composite item keys.

## 5. Progression behavior
- **Completion** = required questions/pairs answered. **Correctness/performance** = actual correct answers. Separate states.
- Learners can finish and view results below 80%; below 80% does **not** unlock/complete story/next session (`passed` false, `completedStories` unchanged). 80% threshold **not lowered**.

## 6. Partner Mode verification
- Preserved existing design: `ActivityHostScreen` resolves learner at screen open and records answers against that learner; `PartnerTurnBar` indicates current question stays with learner and pass affects next context. No cross-learner leakage found.
- **Tests:** `tasks_match_answer_validation_test.dart` (single-attempt wrong tap attributed to active learner, incorrect), `tasks_single_attempt_results_test.dart` (Elaine’s wrong answer recorded under Elaine, no leakage to Danilo). Full two-learner alternating physical-Android flow **not** executed.

## 7. Other mini-games (8 official PLAY) — inspected
Official mapping (`SessionGame`): S1 `main_idea_board`, S2 `word_search`, S3 `picture_order`, S4 `word_hunt`, S5 `word_garden`, S6 `sentence_builder`, S7 `mission_board`, S8 `treasure_quest`. `ChoiceRoundGame` (shared) proceeds after each answered round (records hit/miss), aligning with single-attempt per choice round.
- Inspected 8 designated game files for “Try again”/retry/`if (!ok) return` patterns. Several construction/puzzle mechanics (e.g., `word_search`, `picture_order`, `word_garden`, `sentence_builder`, `mission_board`, `word_hunt`, `treasure_quest`, `main_idea_board` show mechanic-specific feedback/retry labels/guards in places) — **not blindly changed**. These are game-specific completion/interaction mechanics, not TASKS assessment auto-accept defects; forcing “proceed on wrong construction” would alter gameplay and invent scoring rules (prohibited). `GameResult` records completed outcomes per existing mechanics. No confirmed auto-accept/false-positive validation defect introduced or found requiring a mechanics change. **No invented scoring rules.**

## 8. Tests added/updated (spec section 8 coverage)
| Spec item | Coverage |
|---|---|
| 1. Correct answers receive points | `tasks_match_answer_validation_test.dart`, `tasks_match_all_sessions_test.dart`, `tasks_sessions_238_verification_test.dart`, `tasks_single_attempt_results_test.dart` |
| 2. Incorrect answers receive zero points | same + log/result assertions (`points_earned` 0) |
| 3. Incorrect answers do not require retries | match lock/no-retry assertions; choice proceeds after wrong |
| 4. Learners can proceed after wrong answers | all match tests complete mixed; choice/story check proceed |
| 5. Mixed correct/incorrect completion | every match test uses mixed (pair 0 wrong, rest correct); result summary test |
| 6. Final results contain both correct and incorrect | per-pair `ResultAttempt`s and `recordAttempt` summary |
| 7. Scores reflect actual correct answers | per-pair counts; 3/5=60% verified |
| 8. Completion does not automatically mean passing | `tasks_match_answer_validation_test.dart`, `tasks_single_attempt_results_test.dart` |
| 9. 80% threshold remains unchanged | multiple tests assert `requiredScore` 0.8 and no unlock below 80% |
| 10. Partner Mode attribution remains correct | `tasks_match_answer_validation_test.dart`, `tasks_single_attempt_results_test.dart` |
| 11. No duplicate results or scoring | per-pair `ResultAttempt` count == pairs; no retry records on locked pairs; dedup logic updated |

## 9. Test results (exact)
- `flutter analyze`: **No issues found** (2026-11-09).
- `flutter test` (full suite): **294 passed, 0 failed** (2026-11-09). No existing tests weakened or deleted; tests tied to superseded retry-until-correct TASKS match behavior were rewritten to match the new required single-attempt behavior.

Key targeted suites (included in full run): `tasks_match_answer_validation_test.dart` (3 passed), `tasks_match_all_sessions_test.dart` (7 passed, S1/4/5/6/7 actual JSON), `tasks_sessions_238_verification_test.dart` (4 passed, S2/3/8 actual interactions), `tasks_single_attempt_results_test.dart` (3 passed).

## 10. Remaining limitations
- **No APK generated.** **No device install/publish/distribution/upload.** **Physical Android testing not performed/claimed.**
- Full Elaine/Danilo alternating Partner Mode across all TASKS screens on physical Android not executed (mechanism/unit+widget coverage added).
- STORY CHECK in `story_reader_screen.dart` now proceeds on wrong (single-attempt) with accurate recording; this aligns with the “proceed after incorrect” requirement but should be reviewed on-device for child UX.
- 8 PLAY mini-games retain game-specific mechanics per spec; only TASKS/assessment flows were changed for single-attempt. Construction/puzzle mechanics were not converted to “proceed on wrong” to avoid invented rules/redesign.
- Per-pair match results increase `ResultAttempt` granularity for match activities (intentional for accuracy); UI that assumed 1 result per activity should display per-response results if it surfaces them (core scoring/progression preserved).
- 257 `NEEDS_REVIEW` Word Help entries remain a separate content-validation task (not modified).