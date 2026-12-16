# Phase 2A — Story Intro UI Redesign Report

**Project:** Q-Tales AppDev_v3  
**Date:** 2026-11-03  
**Scope:** UI-only redesign of the LEARN / Story Intro screen, plus the shared journey strip  
**Status:** Complete as a rendered widget-test benchmark; Android/device acceptance has not been performed.

---

## 1. Files inspected

### Screen and shared components
- `lib/screens/story_intro_screen.dart`
- `lib/ui/journey_strip.dart`
- `lib/ui/design/q_tales_tokens.dart`
- `lib/ui/design/storybook_widgets.dart`
- `lib/ui/illustration_view.dart`
- `lib/ui/storybook_background.dart`
- `lib/theme/q_tales_theme.dart`
- `lib/screens/story_list_screen.dart` — used as the Phase 1 visual benchmark
- `lib/ui/hub_nav.dart`
- `lib/ui/learner_switch.dart`

### Read-only behaviour references
- `lib/games/session_game.dart`
- `lib/models/app_models.dart`
- `lib/state/learning_state.dart`
- `lib/services/content_service.dart`
- `assets/sessions/session_01.json`
- `assets/sessions/session_04.json`
- `assets/stories/story_09_whispering_river.json`

### Test and audit references
- `test/hub_screens_test.dart`
- `test/visual_surfaces_test.dart`
- `test/accessibility_test.dart`
- `test/session_flow_test.dart`
- `tools/audit_session_alignment.py`

---

## 2. Files modified

### Product code
| File | Change |
|---|---|
| `lib/screens/story_intro_screen.dart` | Recomposed the screen around a framed journey ticket, raised environment hero, pending notice, competency card, Learn card, adaptive target-word tiles, reward-game card and a sticky reading bar. All existing copy, dialogs, scores and navigation were preserved. |
| `lib/ui/journey_strip.dart` | Visible labels shortened to `READ / TASKS / GAME / RESULT`; the full reward-game title remains in the step-3 screen-reader label. The strip now grows past its 54 px minimum when text is enlarged instead of clipping. |

### Tests and records
| File | Change |
|---|---|
| `test/hub_screens_test.dart` | Added five Story Intro regression tests: 320 px @1.3× layout, pending-session status and disabled action, pending session at 320 px @1.3×, vocabulary panel, and Start Reading navigation. |
| `test/visual_surfaces_test.dart` | Updated the journey-strip label assertions and added a 320 px @1.3× no-overflow test. |
| `planning/DECISION_LOG.md` | Added decision D-101 to record the completed Phase 2A scope. |
| `review/PHASE_2A_STORY_INTRO_REPORT.md` | This report. |

### Temporary verification files removed after inspection
- `test/_intro_visual_test.dart`
- `test/goldens/intro_ready_390.png`
- `test/goldens/intro_pending_390.png`
- `test/goldens/intro_ready_320_large.png`
- `test/goldens/intro_ready_390_scrolled.png`
- `test/goldens/intro_ready_320_scroll.png`
- `test/goldens/intro_practice_390.png`

No story, question, answer, vocabulary, assessment, progress, persistence, scoring, unlock or release file was changed. `AppDev_v2` was not touched. No runtime dependency or online service was added.

---

## 3. Screen composition

### Before
The screen was a stack of generic cards: a bare journey strip, an unframed 190 px illustration with a shadowed title, competency and lesson cards, word chips, a reward card, and a pending card below the reward card. At 320 px @1.3× the journey labels truncated (`CHALLE...`, `BUILD T...`), and the fixed bottom action partly obscured the pending notice.

### After
1. **App bar** — white surface, navy title, thin blue border. It keeps the exact wording `Session X of 8` or `Practice story`.
2. **Journey ticket** — the shared strip sits inside a white storybook card, with the short labels `READ`, `TASKS`, `GAME`, `RESULT`.
3. **Raised environment hero** — a 3 px white frame, rounded corners and raised shadow hold the existing animated environment. A navy scrim protects the white title; a white session pill (`STORY X OF 8` / `PRACTICE STORY`) sits above a two-line title and a gold pin plus location. Height is 224 px for ready stories and 190 px for pending stories.
4. **Pending notice** — moved directly below the hero, above all learning content. It uses a gold-bordered card, an hourglass badge, the existing title and the full existing `contentNote`.
5. **Competency card** — blue flag badge, `What you will learn` overline and the existing competency text on a pale-blue surface.
6. **Learn card** — `LEARN` overline, the existing `learnTitle`, `learnIntro` and every `learnBody` line in reading order.
7. **Target words** — a white card of tappable tiles. Each tile shows the word, its Cebuano hint and a chevron. Tiles switch from three columns to two, then to one column on narrow screens or enlarged text, so long translations such as “May kalabotan sa panimalay” never overflow. Tapping still calls `noteVocabulary` and opens the same meaning / Filipino / Cebuano / example dialog.
8. **Reward game** — gold gamepad badge, `Your reward game`, the full game title, and a `Best NN%` gold pill only when a best score exists.
9. **Start Reading bar** — anchored white surface with a top border and soft shadow. The button is enabled only when `contentReady`; it pushes `/reader` with the same story id. Pending sessions keep the honest disabled label `Story not ready yet`.

### Practice story
The same composition uses a `PRACTICE STORY` hero pill. The old location/description card was refined into an `EXTRA READING` / `About this story` panel; the location remains visible on the hero. The reward card shows `Story Match`, and the reading action is enabled.

---

## 4. Journey strip change

The strip is shared by Story Intro, Reader, Activity, Game, Result and How to Play, so the label change was deliberately limited to display text:

- Visible: `READ` → `TASKS` → `GAME` → `RESULT`.
- Screen-reader step 3 still announces the full game title, for example `Reading journey, step 3 of 4: story match (not available yet)`.
- The unavailable lock state and the gold trail are unchanged.
- The strip uses a minimum height instead of a fixed height, so large text expands the readout rather than clipping it.

This removes the narrow-screen truncation without weakening the meaning of the final game step.

---

## 5. Behaviour preserved

- Route argument handling and the `story_id` fallback are unchanged.
- The unknown-story guard still returns `Session not found`.
- Every vocabulary word still opens the full dialog and is still recorded through `noteVocabulary`.
- The Filipino, Cebuano and example sections, including their conditional display, are unchanged.
- The best-score calculation and the `Best NN%` wording are unchanged.
- The pending title and the complete `contentNote` are both still shown.
- Start Reading still uses `pushReplacementNamed('/reader', arguments: {'story_id': ...})`, and remains disabled when `contentReady` is false.
- Session and practice labels, the practice description fallback and the reward-game lookup are unchanged.
- The existing animated environment, painted landscape, colours and reduced-motion behaviour were not replaced.

---

## 6. Responsive and accessibility checks

- **390×844, 1.0×** — hero title, session pill, competency text, two-column word tiles, reward card and best-score pill all fit.
- **320×640, 1.3×** — journey labels fit without ellipsis; the hero title wraps to two lines; the competency and lesson text wrap cleanly; word tiles become one column; the reward title and `Best 90%` pill fit; the anchored button remains usable.
- **Scrolled states** — target-word tiles and the reward card were inspected at both sizes; no RenderFlex overflow or clipping was reported.
- **Practice story** — the `PRACTICE STORY` pill, `About this story` panel and `Story Match` reward card render correctly.
- New tests use `tester.takeException()` to fail on overflow and assert the pending card appears above the competency/lesson content.
- The journey strip still exposes its step through `Semantics`, and the step-3 label keeps the full game title.

---

## 7. Automated validation

| Check | Command | Result |
|---|---|---|
| Format | `dart format --set-exit-if-changed lib test tools` | 100 files checked, 0 changed |
| Static analysis | `flutter analyze` | No issues found |
| Full test suite | `flutter test` | **226/226 passed** |
| Session alignment | `python tools/audit_session_alignment.py` | **TOTAL ISSUES: 0** |

The suite increased from 220 to 226 tests with the new Story Intro and journey-strip coverage. Existing tests were updated only where the visible strip labels intentionally changed; none were weakened or removed.

### Visual inspection method
A temporary widget-test harness loaded the real Baloo2, Nunito and Material Icons fonts and rendered real session content at:

- 390×844 at 1.0×, top and scrolled
- 320×640 at 1.3×, top and scrolled
- 320×640 at 1.3× pending session, top and scrolled
- 390×844 practice story at 1.0×

The harness and all generated screenshots were deleted after inspection. This is **rendered widget-test verification**, not Android-device verification. No APK was built, no device was connected, and no release or deployment operation was performed.

---

## 8. Remaining items

1. **Sessions 4–8 content** — still `awaiting_source`. The Story Intro now presents that status honestly and above the learning content, but the missing passages, questions, answer keys and vocabulary remain a content dependency.
2. **Very large system text** — the app can combine its in-app scale with the system scale up to 2.0×. The 1.3× target is covered; a later accessibility pass should inspect 1.6×–2.0× on the hero pill and app-bar title.
3. **Tablet composition** — the screen is phone-first. The cards already stretch cleanly, but a tablet pass should decide whether the hero and lesson become a two-column layout.
4. **Persistent visual baselines** — the inspection harness was intentionally temporary. A small committed set of Story Intro goldens at one or two canonical sizes would protect this benchmark in Phase 2B.
5. **Practice-story reachability** — the ninth story remains outside the eight-session progression rule. Its intro renders correctly, but opening it from the map still needs a product decision.

---

## 9. Recommended next screen

**Story Reader (Phase 2B).**

It is the next screen in the official READ → TASKS → GAME → RESULT path and the real test of the reading system:

- Keep the existing page text, word-help data, page order, swipe/tap behaviour and progress semantics.
- Use the blue reading frame around the existing illustrated environment.
- Treat the word-help sheet as a first-class benchmark, because a child opens it repeatedly while reading.
- Validate normal phone and 320 px @1.3× layouts before touching the activity or game screens.

After the reader, the natural order remains activity/answer surfaces, game shell and result, then Library, Progress and secondary settings.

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
