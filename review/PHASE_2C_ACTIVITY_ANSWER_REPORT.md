# Phase 2C — Activity / Answer Surfaces UI Redesign Report

**Project:** Q-Tales AppDev_v3  
**Date:** 2026-11-03  
**Scope:** UI-only redesign of the challenge / activity host  
**Status:** Implementation complete as a rendered widget-test benchmark; Android/device acceptance has not been performed.

---

## 1. Files inspected

### Screen and shared components
- `lib/screens/activity_host_screen.dart`
- `lib/ui/design/storybook_widgets.dart`
- `lib/ui/design/q_tales_tokens.dart`
- `lib/ui/journey_ticket.dart`
- `lib/ui/journey_strip.dart`
- `lib/ui/storybook_background.dart`
- `lib/ui/learner_switch.dart`
- `lib/games/game_shell.dart`
- `lib/games/answer_shuffle.dart`
- `lib/games/session_game.dart`

### Read-only behaviour references
- `lib/models/app_models.dart`
- `lib/state/learning_state.dart`
- `assets/sessions/session_01.json`
- `assets/sessions/session_03.json`

### Test and audit references
- `test/session_flow_test.dart`
- `test/session_content_test.dart`
- `test/answer_judgement_test.dart`
- `test/randomization_test.dart`
- `test/assessment_integrity_test.dart`
- `test/hub_screens_test.dart`
- `tools/audit_session_alignment.py`

---

## 2. Files modified

### Product code
| File | Change |
|---|---|
| `lib/screens/activity_host_screen.dart` | Recomposed the challenge screen around a white app bar, shared journey ticket, task header card, raised prompt/sentence card, adaptive answer surfaces, and a scrollable ordering layout. Removed the duplicated letter badge in favour of the shared `GameLetterBadge`. |

### Tests and records
| File | Change |
|---|---|
| `test/hub_screens_test.dart` | Added `openActivity()` and two 320 px @1.3× regression tests: a multiple-choice activity and the ordering activity. Suite 227 → 229. |
| `planning/DECISION_LOG.md` | Added decision D-103 for the completed phase. |
| `review/PHASE_2C_ACTIVITY_ANSWER_REPORT.md` | This report. |

### Temporary verification files removed after inspection
- `test/_activity_visual_test.dart`
- `test/goldens/activity_match_390.png`
- `test/goldens/activity_complete_390.png`
- `test/goldens/activity_ordering_320_large.png`
- `test/goldens/activity_pending_320_large.png`

No story, question, answer key, vocabulary, word_help, assessment, progress, persistence, scoring, unlock or release file was changed. `AppDev_v2` was not touched. No runtime dependency or online service was added.

---

## 3. Composition

### App bar and pending state
- White surface with a thin blue border.
- At normal widths the title keeps the story and challenge position; at narrow widths or enlarged text it collapses to `Challenge N of M` or `Practice walk`. The story title and the count are both still present in the header card below.
- Pending stories use a plain `Challenge` title and keep the exact empty-state copy.
- Learner switch collapses to the avatar on compact screens, preserving attribution.

### Body
1. **Journey ticket** — the shared `READ / TASKS / GAME / RESULT` ticket with `TASKS` active.
2. **Task header** — icon tile, overline `TASKS` (or `PRACTICE`), and `Challenge N of M` / `Extra practice walk`.
3. **Prompt card** — a raised white card containing the question. When the activity carries a `sentence`, the quote is set apart in an inset pale-blue block with a gold quotation mark.
4. **Answer area** — unchanged answer cards, now with the shared A/B/C `GameLetterBadge`. Matching options use the existing `optionCard()` state styling; ordering events remain tap-to-place chips.
5. **Hint** — unchanged caption with a gold lightbulb.
6. **Ordering** — the whole layout is now a single scroll surface so nothing overflows at narrow sizes. Items that are already placed stop accepting taps; the bottom action row uses a full-width `Check Order` CTA and an icon-only `Clear` on compact screens.

---

## 4. Practice mode preserved

Practice walks are still clearly labelled. They keep the accidental entry rule: opening activity > 0 with no prior results, or passing `practice: true`, is always treated as practice. Practice walks never call `recordAttempt`, never affect the best score or unlock, and end at the existing `Practice complete` dialog.

---

## 5. Behaviour preserved

- The answer shuffle and its correct-position recompute are unchanged.
- `recordAnswer()` still runs on every answer; `recordAttempt()` still runs only on the official final step.
- The `results` list still travels through the route arguments, and the practice/official separation logic is untouched.
- Matching activities still advance when every pair is correct, with the shared `showGameFeedback` dialog.
- Ordering still checks the full sequence before calling the common `_answer()` path.
- The pending branch keeps `This session is not ready yet`, the full `contentNote`, and the `Back` action.

---

## 6. Responsive and accessibility checks

- **390×844, 1.0×** — activity headers, prompt cards and answer rows fit; matching pairs remain readable; no clipped controls.
- **320×640, 1.3×** — title collapses to `Challenge N of M`, the bottom action row stays reachable, and the ordering activity now scrolls instead of overflowing by 26 px on the right and 248 px on the bottom (the defect the narrow large-text test exposed).
- **Practice walk** — at 390×844 the practice entry shows `PRACTICE / Extra practice walk`; grammar and sentence display remain legible.
- **Pending host** — title `Challenge`, avatar-only learner chip at large text, unchanged honest copy.
- New tests verify the 320 px @1.3× layout for both multiple choice and ordering.

---

## 7. Automated validation

| Check | Command | Result |
|---|---|---|
| Format | `dart format --set-exit-if-changed lib test tools` | 101 files checked, 0 changed |
| Static analysis | `flutter analyze` | No issues found |
| Full test suite | `flutter test` | **229/229 passed** |
| Session alignment | `python tools/audit_session_alignment.py` | **TOTAL ISSUES: 0** |

The suite increased from 227 to 229 tests with the two new activity regressions. No existing coverage was removed or weakened.

### Visual inspection method
A temporary widget-test harness loaded the real Baloo2, Nunito and Material Icons fonts and rendered:

- 390×844, 1.0× match activity
- 390×844, 1.0× complete-sentence practice activity
- 320×640, 1.3× ordering activity
- 320×640, 1.3× pending session

The harness and all generated screenshots were deleted after inspection. This is **rendered widget-test verification**, not Android-device verification. No APK was built, no device was connected, and no release or deployment operation was performed.

---

## 8. Remaining items

1. **The answer dialog** — `Great Job!` / `Almost!` currently use the same `showStorybookDialog` treatment as every other feedback surface. A dedicated feedback card with a focused reward animation would be the natural Phase 2D benchmark together with the game shell.
2. **Sessions 4–8 content** — still `awaiting_source`; the host says so plainly. This is a content dependency, not a visual defect.
3. **Very large system text** — the 1.3× target is covered; 1.6×–2.0× should be checked on the ordering scroll path and the bottom action row.
4. **Tablet** — the host caps at the reading width and remains phone-first; matching pairs could become two-column on tablets.
5. **Practice-story reachability** — unchanged from D-100/D-102; needs a product decision.

---

## 9. Recommended next screen

**Phase 2D: Game shell and result screen.**

The game shell already owns the shared exit dialog, progress rail, hint ladder and `showGameFeedback`. Redesigning it will complete the READ → TASKS → GAME → RESULT path and give the whole journey one consistent visual frame before the secondary screens.

After the game shell, the result screen needs the same treatment, followed by Library, Progress and secondary settings.

---

## 10. Constraints honoured

- Worked only inside `AppDev_v3`.
- Did not modify `AppDev_v2`.
- Did not modify stories, questions, answers, vocabulary or assessment logic.
- Did not modify learner progress, persistence, scoring, unlock or progression rules.
- Did not build an APK, connect an Android device, deploy, or perform release operations.
- Added no runtime dependency and no mandatory online service.
- Retained the existing 2.5D illustrations and animations.
- Kept natural greens inside landscape art.
