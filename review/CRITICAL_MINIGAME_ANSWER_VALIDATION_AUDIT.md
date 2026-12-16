# CRITICAL MINI-GAME ANSWER VALIDATION AUDIT
**Date:** 2026-11-08 (local workspace run)  
**Scope:** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3` only. **AppDev_v2 was not accessed or modified.**  
**Requested symptom (installed pilot APK):** app appears to automatically select/accept the correct answer even when the learner selects an incorrect answer; may block progression.

## 1. Investigation approach (no immediate source edits)
Inspected before modifying code (regression tests added only; **no `lib/` source logic changes** made for this audit):
- Shared: `lib/games/answer_shuffle.dart` (`shuffleOptions`/`ShuffledOptions` — correct answer identified by **value**, correct index recomputed from shuffled list; duplicates removed preserving first occurrence), `lib/games/choice_round_game.dart` (hit/miss gated by `ok = _selected == r.correct`), `lib/games/game_shell.dart`/`lib/ui/design/storybook_widgets.dart` (`StorybookOptionCard`), `lib/services/game_session.dart` (`hit()`/`miss()`/`score()` = `correct/answered`).
- All 8 official games: `main_idea_board_game.dart`, `word_search_game.dart`, `picture_order_game.dart`, `word_hunt_game.dart`, `word_garden_game.dart`, `sentence_builder_game.dart`, `mission_board_game.dart`, `treasure_quest_game.dart`.
- Routing/progression: `lib/screens/game_screen.dart` (maps designated games to implementations), `lib/games/session_game.dart`/`game_registry.dart`, `lib/state/learning_state.dart` (`requiredScore` defaults `0.8`, `passed = ratio >= required`, unlock next only when passed), `lib/screens/story_reader_screen.dart` explore checks (`correct = i == shuffledChoices.correctIndex`).
- Session JSON: `assets/sessions/session_01.json`–`session_08.json` (`required_score: 0.8`, designated games, answer indices/choices).

### Patterns checked (all clear in current source)
- No `answer == answer` / self-comparison; no `session.hit()` without a correct-condition guard.
- Choice games compare **learner tap index `i`** (or derived pick) to **`correctIndex` from the same shuffled options shown**: e.g. MainIdeaBoard questions `ok = i == _options(q).correctIndex`; MissionBoard question mode `ok = i == _options(q).correctIndex`; TreasureQuest `ok = i == _options(stop).correctIndex`; WordGarden `ok = i == _options(item).correctIndex`; WordSearch questions `correct = i == _options(q).correctIndex`; WordHunt questions `ok = i == _questionOptions(q).correctIndex`; ChoiceRound engine `ok = _selected == r.correct` with `r.correct` set from `shuffleOptions(...).correctIndex`.
- `StorybookOptionCard` feedback (post-response): passes `correct: _pick == null ? null : i == correctIndex` to options — this **reveals** the correct option (green) and marks the picked wrong option as incorrect (red) by design. It does **not** change the evaluated selection or award points; scoring uses the learner’s evaluated result (`hit` only when `ok/correct`).
- WordHunt word-meaning dialog: tap returns `i == answerIndex` (learner’s actual tap evaluated). Correct => word caught; incorrect/close path shows “Not that one” feedback without awarding a catch (no `hit()`; also no scored `miss()` recorded for that dialog path — see limitations).
- PictureOrder: whole-sequence check awards 4 picture hits only when `_isCorrect()` is true; wrong order shows retry feedback, clears placements, records **no** hits/misses for that order attempt (retry mechanic). Questions scored normally.
- `GameSession.score()` is `correct/answered` only (no speed penalty). Progression requires 80% (`required_score` 0.8).

## 2. Reproduction attempt (actual learner interface)
- **Flutter Web (best-effort):** server observed listening on `http://localhost:5180` (process 64488). `build/web/main.dart.js` last modified 2026-11-05 16:04:23; pilot APK `build/app/outputs/flutter-apk/app-release.apk` last modified 2026-11-07 13:33:09. The web build may not match the pilot APK build state; **web build was not regenerated** (no APK/build requested).
- **Limitation (critical):** this Flutter web build renders canvas content without an exposed DOM semantics tree in the inspected run (`flt-semantics-placeholder`/host not found; `flt-semantics` count 0). I cannot visually inspect rendered canvas screenshots in this environment (image input not supported by the running model) and coordinate automation to reach specific shuffled answer options inside each game is brittle/unreliable. Therefore, **I cannot conclusively reproduce the pilot-APK-reported symptom via interactive visual automation end-to-end for all 8 games.** This is reported honestly per instructions.
- Evidence artifacts captured (paths): `review/answer_audit_20261108/web_home_5180.png`, `review/answer_audit_20261108/web_after_individual.png`, probe scripts `review/_probe_answer_bug.js`, `review/answer_audit_repro.js`. Prior audit screenshots exist under `review/final_audit/` (from earlier runs; not re-verified visually here).

## 3. Widget-level validation (real game widgets, user interactions)
Executed against actual game widget implementations (tapping option cards/buttons/dialog choices; not calling internal validation functions directly). **All passed.**

New/updated regression tests added:
- `test/_repro_answer_validation_test.dart`
- `test/minigame_answer_validation_audit_test.dart` (includes S7 MissionBoard question mode, S8 TreasureQuest, S5 WordGarden item, S3 PictureOrder structure)
- `test/critical_answer_validation_audit_test.dart` (core audit: wrong answer rejected + score/session integrity for S1 idea/detail/question, S2 structural, S3 structural, S4 WordHunt dialog wrong meaning, S5 item retry/correct, S6 wrong sentence order rejected, S7 question, S8 retry stays/correct advances; confirms `required_score` 0.8 for S1–S8; `GameSession` scoring integrity)

| Session | Mini-game | Max score (per brief) | Incorrect answer rejected (widget/logic evidence) | Correct/flow evidence | Result |
|---:|---|---:|---|---|---|
| 1 | Build the Main Idea | 5 | Wrong idea/detail/question => incorrect feedback, `correct` unchanged, `incorrect` +1; retry works | Correct idea/detail/question award hits | **PASS (current source, widget tests)** |
| 2 | Word Search | 10 | Question path uses `i == _options(q).correctIndex`; structural/load verified | Existing word-search/question logic reviewed; hit/miss on words+questions | **PASS (code + targeted tests; full grid automation limited)** |
| 3 | Picture Ordering | 9 | Wrong order not accepted (retry, no auto-correct); questions use `i == _options(q).correctIndex` | Correct order awards 4 picture hits then questions | **PASS (code + structural tests)** |
| 4 | Word Hunt | 5 | Wrong meaning in dialog shows “Not that one”, no catch/hit awarded; questions use `i == _questionOptions(q).correctIndex` | Meaning/question validation paths reviewed | **PASS (widget dialog test + code)** |
| 5 | Grow the Word Garden | 5 | Wrong item => incorrect feedback, no correct/hit, retry stays; `i == _options(item).correctIndex` | Correct grows/awards hit | **PASS (widget tests)** |
| 6 | Sentence Builder | 5 | Wrong sentence order rejected (`incorrect >= 1`, `correct == 0` in test path); questions use correctIndex | Sentence/meaning mechanics preserved | **PASS (widget test + code)** |
| 7 | Barangay Mission Board | 5 | Question mode: wrong => miss, retry; `i == _options(q).correctIndex` | Correct => hit | **PASS (widget tests)** |
| 8 | Story Treasure Quest | 5 | Wrong => miss, stays at same stop; `i == _options(stop).correctIndex` | Correct => hit, advances | **PASS (widget tests)** |

> **Overall (current source):** no confirmed auto-accept/false-positive answer validation defect found in the 8 official mini-game implementations or shared shuffle/scoring logic. The installed pilot-APK symptom was **not reproduced** in this environment against the current source/web constraints; if it occurs only on the installed APK, that indicates a build/runtime/device-specific or stale-build discrepancy requiring on-device/native investigation with the exact APK and steps (not performed).

## 4. Progression (80%)
- `assets/sessions/session_01.json`–`session_08.json`: `required_score` = `0.8` (verified by test).
- `learning_state.dart`: `requiredScore` returns `story.requiredScore ?? 0.8`; attempt `passed = ratio >= required`; next session unlocked only when passed and within sequence. **Threshold not lowered.**

## 5. Files modified (this audit)
**Source (`lib/`) modified:** none.  
**Tests added/updated:** `test/_repro_answer_validation_test.dart`, `test/minigame_answer_validation_audit_test.dart`, `test/critical_answer_validation_audit_test.dart` (and removed broken scratch `test/minigame_answer_validation_audit2_test.dart`).  
**Review artifacts:** `review/CRITICAL_MINIGAME_ANSWER_VALIDATION_AUDIT.md`, `review/answer_audit_20261108/*`, `review/_check_game_data.py`, `review/_probe_answer_bug.js`, `review/answer_audit_repro.js`, checkpoint `review/checkpoints/ANSWER_VALIDATION_AUDIT_20261108-152105.zip`.

## 6. Verification results
- `flutter analyze`: **No issues found** (2026-11-08).
- `flutter test` (full suite): **277 passed, 0 failed** (2026-11-08). Includes 15 audit-focused tests above plus all existing tests.

## 7. Remaining limitations / follow-ups
- **Native Android / installed pilot APK behavior not tested here** (no install/device access; per constraints). Cannot claim physical Android verification.
- **Interactive canvas UI** on `localhost:5180` not fully automatable without semantics/image inspection in this environment; screenshots captured as artifacts but not visually verified by the agent.
- **WordHunt dialog** (vocabulary catch) shows incorrect feedback but does not record a `GameSession` miss for a wrong meaning selection (by design in current code path) — it does not auto-accept correct.
- If the pilot APK still exhibits the reported symptom, obtain exact repro steps (session, phase, option tapped, observed highlight/score) and compare APK build provenance to current source; consider rebuilding from verified source and retesting on device. **No new APK generated.**
