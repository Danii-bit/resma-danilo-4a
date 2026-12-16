# Phase 1 UI/UX Redesign Report

**Project:** Q-Tales AppDev_v3  
**Date:** 2026-11-03  
**Scope:** UI-only visual foundation and Home (Adventure Map) benchmark  
**Status:** Complete; Android/device acceptance has not been performed.

---

## 1. Design files inspected

### Core design system
- `lib/ui/design/q_tales_tokens.dart`
- `lib/theme/q_tales_theme.dart`
- `lib/ui/design/storybook_widgets.dart`
- `lib/ui/hub_nav.dart`

### Home and shared illustration surfaces
- `lib/screens/story_list_screen.dart`
- `lib/ui/adventure_map_view.dart`
- `lib/ui/storybook_background.dart`
- `lib/ui/illustration_view.dart`
- `lib/ui/opening_sequence.dart`
- `lib/ui/avatar_painter.dart`
- `lib/ui/reward_hero.dart`
- `lib/ui/journey_strip.dart`
- `lib/ui/learner_switch.dart`

### Screens used to check compatibility
- `lib/screens/welcome_screen.dart`
- `lib/screens/library_screen.dart`
- `lib/screens/story_intro_screen.dart`
- `lib/screens/progress_screen.dart`
- `lib/screens/story_reader_screen.dart`
- `lib/screens/story_result_screen.dart`
- `lib/screens/activity_host_screen.dart`
- `lib/games/*.dart`

### Read-only behaviour references
- `lib/state/learning_state.dart`
- `lib/services/content_service.dart`
- `lib/models/app_models.dart`
- `assets/sessions/session_01..08.json`
- `assets/stories/story_09_whispering_river.json`

### Test and audit references
- `test/readability_test.dart`
- `test/visual_round_test.dart`
- `test/visual_surfaces_test.dart`
- `test/hub_screens_test.dart`
- `test/performance_test.dart`
- `test/responsive_test.dart`
- `tools/audit_session_alignment.py`

---

## 2. Files modified

### Product code
| File | Change |
|---|---|
| `lib/ui/design/q_tales_tokens.dart` | Replaced the forest/cream system with the blue storybook palette; added complete colour, type, spacing, radius, shadow, elevation, motion and responsive tokens. Kept landscape greens and legacy aliases. |
| `lib/theme/q_tales_theme.dart` | Rebuilt `ColorScheme` and component colours from the new tokens; app bar, chips, inputs, switches, sliders, dialogs and buttons now use blue/navy/white/gold. |
| `lib/ui/design/storybook_widgets.dart` | Updated shared paper ornament, added `StorybookIconButton`, moved selected answer states to blue, updated section underline, empty state and dialog styling. |
| `lib/ui/hub_nav.dart` | White navigation surface, navy shadow, blue selected icon, gold selected pill with a restrained glow. |
| `lib/screens/story_list_screen.dart` | Rebuilt the Home header and Continue Learning card; session totals now count the eight sessions only; added a practice-story label fallback; fixed narrow/large-text overflow. |
| `lib/ui/adventure_map_view.dart` | Tinted the vignette shadow navy only; map terrain, trail, markers, avatars and animation left intact. |
| `lib/ui/storybook_background.dart` | Tinted the vignette and tree shadow navy only; painted landscape layers left intact. |
| `lib/ui/reward_hero.dart` | Medallion fill now uses the shared white surface token. |

### Tests and records
| File | Change |
|---|---|
| `test/hub_screens_test.dart` | Added a regression test that Home counts the eight sessions, not the ninth practice story. |
| `planning/DECISION_LOG.md` | Added decision D-100 to record the UI-only phase and its constraints. |
| `review/PHASE_1_UI_REDESIGN_REPORT.md` | This report. |

### Removed temporary verification files
- `test/_home_preview_golden_test.dart`
- `test/_home_visual_test.dart`
- `test/goldens/home_preview.png`
- `test/goldens/home_320_large.png`
- `test/goldens/final_home_390.png`
- `test/goldens/final_home_320_large.png`
- `test/_hang.log`
- `test/_overflow.log`

No story, question, answer, vocabulary, assessment, progress, persistence, scoring, unlock or release file was changed. `AppDev_v2` was not touched. No new runtime dependency was added.

---

## 3. New colour palette and design tokens

### Primary, secondary and surfaces
| Token | Value | Use |
|---|---|---|
| `primary` | `#15508A` | Primary buttons, active controls, selected answers |
| `primaryDeep` | `#0E3A66` | Pressed states, selected navigation |
| `primaryLight` | `#2F74B3` | Light accent |
| `primarySoft` | `#D8EBFA` | Selected answer fill, calm blue surface |
| `primaryInk` | `#0B2D4F` | Text on soft primary surfaces |
| `secondary` | `#236E9E` | Secondary emphasis |
| `secondaryDeep` | `#185577` | Secondary pressed state |
| `secondarySoft` | `#D6EEFB` | Secondary surface |
| `canvas` | `#EDF6FC` | Page background |
| `surface` | `#FFFFFF` | Cards, sheets, dialogs |
| `surfaceMuted` | `#F4FAFE` | Quiet headers and chips |
| `surfaceSunken` | `#DCEBF7` | Progress tracks and inset panels |
| `border` | `#C9E0F0` | Default border |
| `borderStrong` | `#A9CBE2` | Stronger border |

### Text hierarchy
| Token | Value | Use |
|---|---|---|
| `inkStrong` | `#0F2C47` | Headings and important labels |
| `ink` | `#1A3E5E` | Default body text |
| `inkSoft` | `#35597A` | Secondary body text |
| `inkMuted` | `#4E6E8A` | Captions and metadata |
| `inkOnDark` | `#F5FAFF` | Text on dark surfaces |
| `goldInk` | `#6E4A0C` | Text on gold surfaces |

### Gold, states and landscape
| Token | Value | Use |
|---|---|---|
| `gold` | `#E9C46A` | Trails, dividers, ornament |
| `goldBright` | `#F2C14E` | Progress fill, stars |
| `goldSoft` | `#FFE08A` | Selected navigation pill, pending pills |
| `goldDeep` | `#B8862A` | Gold icons and borders |
| `success` | `#2F6B3A` | Completed state |
| `successSoft` | `#DCF3E4` | Correct-answer surface |
| `danger` | `#B8442A` | Wrong-answer state |
| `dangerSoft` | `#F7DDD4` | Wrong-answer surface |
| `current` | `#2C7DB8` | Current location |
| `locked` | `#4F6174` | Locked label |
| `lockedSoft` | `#D7E2EC` | Locked surface |
| `forest`, `leaf`, `meadow`, `bark`, `soil`, `stone` | retained | Landscape art only |

Legacy names remain as aliases so older screens inherit the new system without a risky rename:
- `teal*` → `primary*`
- `cream` → `surfaceMuted`
- `card` → `surface`
- `parchment` → `surfaceSunken`

### Type, space, shape and motion
- **Type:** Baloo2 for display, headlines, titles and buttons; Nunito for body, reading text and captions. Added an explicit overline style for small all-caps labels.
- **Spacing:** 4 pt grid from `xxs` (2) to `huge` (56).
- **Radii:** `xs` 6, `sm` 10, `md` 14, `lg` 18, `xl` 24, `pill` 999.
- **Shadows:** one upper-left light direction; `card`, `raised`, `pressed` and a soft `glow`. No screen invents its own shadow.
- **Motion:** `instant` 120 ms, `quick` 180, `standard` 240, `page` 280, `slow` 400, `reveal` 900; shared curves.
- **Touch and reading:** 48 px minimum touch target, 640 px maximum reading width, 760 px maximum content width.
- **Breakpoints:** compact < 600, medium 600–899, expanded ≥ 900.

Important text combinations were checked in the palette before use; the existing `test/readability_test.dart` suite remains green. Examples: `inkStrong` on `canvas` 12.81:1, `primary` on `canvas` 7.40:1, `inkMuted` on `canvas` 4.81:1, `goldInk` on `goldSoft` 6.15:1.

---

## 4. Components updated

### Shared storybook layer
- **Paper ornament:** cool blue-white wash and a restrained gold compass spark replace the warm cream/leaf ornament.
- **`StorybookIconButton`:** new 42 px painted circle inside a 48 px touch target, with tooltip, semantics, pressed scale and disabled state.
- **`StorybookOptionCard`:** selected state now uses `primary` / `primarySoft`; correct and wrong states stay green/red; added `Semantics(button, selected, enabled)`.
- **`StorybookSectionHeader`:** underline is now a blue-to-gold rule.
- **`StorybookEmptyState`:** blue icon circle and primary icon.
- **`StorybookDialog`:** barrier now uses navy at 58% opacity.
- **Cards, pills and progress rails:** all read the blue-white surfaces, navy text and gold fill from tokens.

### Navigation and chrome
- **`HubNav`:** white surface, navy shadow, blue selected icon/label, gold selected pill with a soft gold glow. Selected state remains readable and the pill stays within the 48 px target.
- **App bar and theme:** white app bar, navy title, themed chips, inputs, switches, sliders, dialogs and buttons.
- **Learner switch:** inherits the blue alias system; no behaviour change.

### Home benchmark
- **Header:** 46 px avatar medallion with a pale-blue ring, “Adventure Map” overline, “Hi, <learner>!”, Library and How to Play icon buttons, and a session progress row with a gold flag and gold rail.
- **Quest card:** “NEXT UP”, session number (“STORY X OF 8”), environment thumbnail, story title, location plus activity name, optional “Story coming soon” pill, and a full-width “Continue Learning” / “See story status” button.
- **Journey complete state:** when there is no unfinished unlocked session, the card shows “JOURNEY COMPLETE” and “All stories done”, with no misleading continue action.
- **Practice story:** the ninth story is excluded from the eight-session total. If it ever becomes the card target, the card labels it “PRACTICE STORY” rather than “STORY 9 OF 8”. No unlock rule was changed.

### Reward and atmosphere
- **`RewardHero`:** medallion fill now uses the shared white surface; stars, burst and motion are unchanged.
- **Map and background vignettes:** tinted navy instead of forest brown/black. The painted world itself is untouched.

---

## 5. Existing 2.5D components retained or improved

### Retained without replacement
- `AdventureMapView`: layered sky, mountains, hills, meadow, river, bridge, golden trail, forest, plinths and marker layer.
- All eight `EnvironmentIllustration` environments.
- `AvatarPainter` and every avatar option.
- `OpeningSequence` storybook opening.
- Map cloud drift and current-location glow.
- Avatar idle animation (opt-in; off under reduced motion).
- Reward burst and star animation.
- Journey strip structure and semantics.
- Landscape greens inside the art.

### Improved only at the interface edge
- Map/background vignette shadows now read as navy atmosphere rather than brown.
- Reward medallion now uses the same white surface as the rest of the card system.
- Home chrome now frames the existing map instead of competing with it.

No bitmap asset was added or replaced. The 2.5D world remains code-drawn and offline.

---

## 6. UX rules established

- **Hierarchy:** one primary action per composition; secondary actions are quiet circular buttons or text.
- **Density:** Home keeps one “next action” card over the map instead of a list of controls.
- **Composition:** illustrated world first, chrome second; cards float above the world with one soft shadow.
- **Navigation:** bottom navigation is always white with a gold selected pill; selected labels stay visible.
- **Reading comfort:** Nunito reading style keeps 1.6 line height; long-form content is capped for width.
- **Interaction feedback:** every raised control has a pressed scale and a pressed shadow; selected states are explicit.
- **Touch targets:** 48 px minimum, including the 42 px visual circles.
- **Responsive behaviour:** Home was checked at 390×844 and 320×640 with 1.3× text. The narrow card overline was shortened to “NEXT UP” and the CTA lost its decorative icon so nothing overflows.
- **Accessibility:** tooltips and semantic labels on icon actions, selected-state semantics on options, reduced-motion behaviour preserved.

---

## 7. Automated validation

| Check | Command | Result |
|---|---|---|
| Format | `dart format --set-exit-if-changed lib test tools` | 100 files checked, 0 changed |
| Static analysis | `flutter analyze` | No issues found |
| Full test suite | `flutter test` | **220/220 passed** |
| Session alignment | `python tools/audit_session_alignment.py` | **TOTAL ISSUES: 0** |

The suite increased from 219 to 220 tests because of the new Home session-count regression test. No existing test was weakened or removed.

### Visual inspection performed
A temporary widget-test harness loaded Baloo2, Nunito and the real Material Icons font, then rendered Home with the real eight-session content and a sample learner at:

- **390×844**, 1.0× text
- **320×640**, 1.3× text

Both renders were inspected. The narrow render shows:
- “NEXT UP” and “STORY 3 OF 8” fit without ellipsis.
- “2 of 8 stories” and the gold progress rail fit.
- “A Sunday Visit” and “The church · Put the Pictures in Order” fit in the card.
- The full-width “Continue Learning” button fits.
- No RenderFlex overflow is reported.

The harness and all generated screenshots were deleted after inspection. This is **rendered widget-test verification**, not Android-device verification. No APK was built, no device was connected, and no release or deployment operation was performed.

---

## 8. Remaining Home-screen improvements

1. **Practice story reachability.** `story_09_whispering_river.json` is outside the eight-session `unlockedStory` clamp and therefore remains unreachable from the map under the existing progression rules. The Home total and label now handle it honestly, but making it playable needs a product decision about practice-story access; it was not changed in this UI-only phase.
2. **Sessions 4–8 content.** They remain `awaiting_source`; Home correctly shows “Story coming soon” and “See story status”. This is content readiness, not visual debt.
3. **Ultra-narrow header.** At 320 px and 1.3× text the two header actions are tight but usable. A future refinement could collapse secondary actions into a menu below roughly 340 px or at very large text scales.
4. **Journey-complete card.** When all eight sessions are finished, the card shows “JOURNEY COMPLETE” but still reuses the generic river thumbnail. A later pass can give that state its own celebratory landscape or the final story’s environment.
5. **Tablet composition.** Tokens define breakpoints and maximum content widths, but Home is still phone-first. A tablet pass should decide whether the quest card becomes a side panel and how much map remains visible.
6. **Persistent visual baselines.** The golden harness was intentionally temporary. A committed, small set of Home goldens at one or two canonical sizes would protect the benchmark in future phases.
7. **Practice-story labelling elsewhere.** The Library and Progress screens still use the legacy all-story wording. They are scheduled for later phases; changing only Home now keeps this phase coherent.

---

## 9. Recommended next screen

**Learn / story-reader flow, beginning with Story Intro.**

Reasons:
- It is the largest reading surface and the best test of the new type scale, line height, surface contrast and reading width.
- It already contains the 2.5D environment animation, learner switch and journey strip, so the redesign can prove that the blue interface frame works around the existing green landscape.
- It is the entry point to the official READ → ACTIVITIES → GAME → RESULT path, so approving it establishes the visual language for every screen that follows.

After Story Intro, the natural order is:
1. Story reader and word-help sheet.
2. Activity/answer surfaces.
3. Game shell and result screen.
4. Library, Progress and secondary settings screens.

The mini-games should not be restyled individually until the reader benchmark is approved; they depend on the same option cards, journey strip and feedback dialogs.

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
