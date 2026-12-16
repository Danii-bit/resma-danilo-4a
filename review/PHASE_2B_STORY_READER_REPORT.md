# Phase 2B — Story Reader UI Redesign Report

**Project:** Q-Tales AppDev_v3  
**Date:** 2026-11-03  
**Scope:** UI-only redesign of the Story Reader and its word-help surfaces  
**Status:** Implementation complete as a rendered widget-test benchmark; Android/device acceptance has not been performed.

---

## 1. Files inspected

### Reader and related screens
- `lib/screens/story_reader_screen.dart`
- `lib/ui/illustration_view.dart`
- `lib/ui/journey_strip.dart`
- `lib/ui/journey_ticket.dart`
- `lib/ui/learner_switch.dart`
- `lib/ui/storybook_background.dart`
- `lib/ui/design/q_tales_tokens.dart`
- `lib/ui/design/storybook_widgets.dart`
- `lib/screens/story_intro_screen.dart` — reused the Phase 2A benchmark and its shared components

### Read-only behaviour references
- `lib/games/answer_shuffle.dart`
- `lib/games/game_shell.dart`
- `lib/games/session_game.dart`
- `lib/services/translation_service.dart`
- `lib/services/sound_service.dart`
- `lib/services/word_audio_service.dart`
- `lib/state/learning_state.dart`
- `lib/models/app_models.dart`
- `assets/sessions/session_01.json`
- `assets/sessions/session_04.json`

### Test and audit references
- `test/accessibility_test.dart`
- `test/answer_judgement_test.dart`
- `test/cebuano_test.dart`
- `test/session_flow_test.dart`
- `test/session_content_test.dart`
- `test/hub_screens_test.dart`
- `tools/audit_session_alignment.py`

---

## 2. Files modified

### Product code
| File | Change |
|---|---|
| `lib/ui/journey_ticket.dart` | New shared widget: the journey strip in a white ticket frame. Story Intro and Reader now read as one book. |
| `lib/ui/design/storybook_widgets.dart` | Added `StorybookIconTile`, the shared rounded icon tile used by premium headers, status cards and sheets. |
| `lib/screens/story_intro_screen.dart` | Removed its private icon tile and journey ticket; now uses the shared components. No visible behaviour change. |
| `lib/screens/story_reader_screen.dart` | Recomposed the reader around a white app bar, shared journey ticket, slim framed diorama, page rail, full-height paper reading panel, adaptive word chips and a sticky Create the action bar. Rebuilt the word-list sheet and story check layout. |

### Tests and records
| File | Change |
|---|---|
| `test/hub_screens_test.dart` | Added a 320 px @1.3× reader regression test. |
| `test/accessibility_test.dart` | The page swipe now targets the scrollable page text itself; the journey ticket introduced in Phase 2A is also a `Card`, so `Card.first` no longer identified the page. |
| `planning/DECISION_LOG.md` | D-101 corrected to show Android/device acceptance separately; added D-102. |
| `review/PHASE_2B_STORY_READER_REPORT.md` | This report. |

### Temporary verification files removed after inspection
- `test/_reader_visual_test.dart`
- `test/goldens/reader_390.png`
- `test/goldens/reader_320_large.png`
- `test/goldens/reader_word_list_390.png`
- `test/goldens/reader_story_check_390.png`
- `test/goldens/reader_pending_320_large.png`

No story, question, answer, vocabulary, word_help, assessment, progress, persistence, scoring, unlock or release file was changed. `AppDev_v2` was not touched. No runtime dependency or online service was added.

---

## 3. Composition

### App bar
- White surface with a thin blue border.
- Title keeps the story title, with an ellipsis only when necessary. On narrow screens or enlarged text it uses a smaller title style, and the learner chip collapses to the avatar, so the title and both actions never overflow.
- Word list action uses the shared `StorybookIconButton` with tooltip `Word list`.

### Body
1. **Journey ticket** — the shared ticket shows `READ / TASKS / GAME / RESULT`; the child’s position is not gated.
2. **Slim framed diorama** — the current page’s environment sits in a raised white frame with a navy scrim and a white `READING` pill. Height is 106 px normally and 88 px on a compact phone or enlarged text.
3. **Page rail** — `Page X of N` in navy with the existing golden progress rail.
4. **Tap hint** — `Tap any word to see what it means and hear it.` with a primary-blue touch icon.
5. **Reading panel** — a full-width, full-height paper card with the shared raised shadow and paper ornament. It now fills the space between the hint and the key-word chips instead of floating as a small card in the middle. The text uses Nunito at 17 px with 1.6 line height, and every word remains tappable.
6. **Key-word chips** — each chip carries a small book icon, the word and the same press/semantics behaviour as before.
7. **Story check** — `STORY CHECK` overline, `Question N of M`, golden progress rail, the existing prompt and `StorybookOptionCard` options with letter badges. The answer shuffle and correct-position recompute are unchanged.
8. **Bottom bar** — quiet `Previous` action on the left; one primary action on the right. On a compact phone the quiet action becomes a chevron icon, and the primary action fills the remaining width.

### Bottom bar states
| State | Primary action |
|---|---|
| Not the last page | `Next` |
| Last page, content not ready | `Back` |
| Last page, story check pending | `Story Check` |
| Last page, story check in progress | `Pick an answer` (disabled prompt) |
| Last page, check finished | `Take Activities` |

The disabled `Pick an answer` state is deliberate: the child must tap an option, and the old bar showed a dead `Story Check` button during the check. No answer, shuffle or progression logic changed.

### Word list sheet
- White sheet, drag handle, blue icon tile and `Word list` title.
- Shows `N key words from "<story title>"` and the existing supporting sentence: `Key words from "<title>". Open a word to see what it means and hear it.`
- Each row is a raised word card with a book icon, the word, its meaning, its Cebuano line when available, and a chevron.
- Tapping a row pops the sheet and then opens the word panel, automatically counting the word as before.
- The empty state keeps its exact message and the `Back` action.

### Word panel
- Same information and order as before: meaning, Filipino, Cebuano, example, `Hear it`, `Got it`.
- Accent and labels now read from the blue/navy palette instead of the legacy teal aliases.
- Translation lookup order is unchanged: session vocabulary first, shared Cebuano table second, explicit “not ready yet” otherwise.

---

## 4. Responsive and accessibility checks

- **390×844, 1.0×** — full title and named learner switch; two-action bar holds the expanded `Next` button; reading panel fills the space; key-word chips scroll horizontally without clipping the controls.
- **320×640, 1.3×** — hero height reduces, the title uses a compact size, the learner chip collapses to the avatar, the reading panel clips nothing unexpectedly, the compact bottom bar shows an icon for `Previous` and a full-width `Next` button, and the tap hint wraps to two lines without overflow.
- **Word list** — white sheet is legible at 0.72 screen height; every row shows word, meaning and Cebuano without overlapping.
- **Story check** — the 320 px layout shows the whole option list without a broken flex; the disabled `Pick an answer` prompt prevents a no-op tap.
- **Pending story** — the compact title and avatar-only chip keep the app bar clear; the empty state remains readable and returns to the map.
- New regression coverage checks the reader at 320 px @1.3× and page navigation from `Page 1 of 4` to `Page 2 of 4`.

---

## 5. Automated validation

| Check | Command | Result |
|---|---|---|
| Format | `dart format --set-exit-if-changed lib test tools` | 101 files checked, 0 changed |
| Static analysis | `flutter analyze` | No issues found |
| Full test suite | `flutter test` | **227/227 passed** |
| Session alignment | `python tools/audit_session_alignment.py` | **TOTAL ISSUES: 0** |

The suite remains 227 tests. The new reader regression test is balanced by no removed coverage; the only test edit was to the page-swipe finder target because the journey ticket is now another `Card`.

### Visual inspection method
A temporary widget-test harness loaded the real Baloo2, Nunito and Material Icons fonts and rendered:

- 390×844, 1.0× ready story
- 320×640, 1.3× ready story
- 390×844 with the word list sheet open
- 390×844 on the story check
- 320×640, 1.3× pending story

The harness and all generated screenshots were deleted after inspection. This is **rendered widget-test verification**, not Android-device verification. No APK was built, no device was connected, and no release or deployment operation was performed.

---

## 6. Remaining items

1. **Sessions 4–8 content** — still `awaiting_source`; the reader says so plainly. Content readiness is a dependency, not a UI defect.
2. **Very large system text** — the app can reach 2.0×. The 1.3× target is covered; the 1.6×–2.0× app bar, sheet rows and option cards should be inspected next.
3. **Tablet** — the reader caps at the reading width and remains phone-first. A tablet layout could move the page rail and word chips into a side column.
4. **Persistent visual baselines** — the render harness was intentionally temporary. A few small committed goldens would protect Reader and Intro during Phase 2C.
5. **Practice story reachability** — unchanged from D-100; it needs a product decision about entering story 9.

---

## 7. Recommended next screen

**Phase 2C: Activity / answer surfaces.**

The activity host uses the same option card, prompt language and answer states. It is the next step in READ → TASKS → GAME → RESULT, and redesigning it will reuse the journey ticket, option cards and feedback dialogs.

After that, the natural order is the game shell and result screen, then Library, Progress and secondary settings.

---

## 8. Constraints honoured

- Worked only inside `AppDev_v3`.
- Did not modify `AppDev_v2`.
- Did not modify stories, questions, answers, vocabulary, word_help or assessment logic.
- Did not modify learner progress, persistence, scoring, unlock or progression rules.
- Did not build an APK, connect an Android device, deploy, or perform release operations.
- Added no runtime dependency and no mandatory online service.
- Retained the existing 2.5D illustrations and animations.
- Kept natural greens inside landscape art.
