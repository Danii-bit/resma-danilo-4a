# Checkpoint B — Visual Redesign Report (Q-Tales AppDev_v3)

**Date:** 2026-10-21
**Scope:** the unified design system, the Adventure Map, and the application-wide
visual pass required by the "Complete Storybook Visual Transformation" brief.
**Status:** implemented, running, verified — screenshots are from the running
release web build.

---

## 1. How to look at it

The app is being served from the project folder:

```
http://127.0.0.1:8080/
```

* the server is a plain `python -m http.server 8080 --bind 127.0.0.1 --directory build\web`
  running against `build\web`;
* `build\web` was produced by `flutter build web --release` **after** every
  change in this round (the served `main.dart.js` is 2,902,183 bytes and matches
  the file on disk);
* an **old stale `flutter run -d web-server` process was occupying port 8080**
  from an earlier session. It served a *debug* bundle and made the app look
  frozen on the boot screen. It has been killed; the port now serves the current
  release build. If you ever see the cream "Q-Tales…" boot screen that never
  finishes, check for another server on 8080 first.

If your browser shows an old bundle, hard-reload (Ctrl+Shift+R) — the Flutter
service worker caches `flutter_bootstrap.js` aggressively.

## 2. What was built

### 2.1 A shared design system (new)

| File | What it holds |
|---|---|
| `lib/ui/design/q_tales_tokens.dart` | The palette (sky, forest, meadow, water, cream, gold, teal, accents, ink), the type scale, the spacing scale, the corner radii, the soft shadows and the motion tokens. |
| `lib/ui/design/storybook_widgets.dart` | `StorybookCard`, `StorybookSectionHeader`, `StorybookPill`, `StorybookOptionCard`, `StorybookProgressRail`, `StorybookStars`, `StorybookEmptyState`, `StorybookDialog` + `showStorybookDialog`, `StorybookRibbon`, `PressableScale`. |
| `lib/ui/design/q_tales_labels.dart` | Human labels for the internal skill keys (`sentence_meaning` → "Sentence meaning"). |
| `lib/theme/q_tales_theme.dart` | Rebuilt on the tokens: the colour scheme, the type theme, the button themes, the input decoration, the chips, the cards, the app bar, the snack bar and the bottom sheet. Cached once (`static final`), so it is no longer rebuilt on every state change. |

The rule is now: **a screen reads tokens, never literals.** The old palette had
143 ad-hoc hex values; the new one has 40 named colours.

### 2.2 The Adventure Map (rewritten)

`lib/ui/adventure_map_view.dart` is now an illustrated world instead of a
diagram:

* sky gradient with a warm sun halo, drifting clouds and fireflies;
* two hazed mountain ranges (the far one with a snow cap) and two soft rolling
  hills, each a separate value plane;
* a meadow with lighter grass bands, a river with a lit core and a **wooden
  bridge**, and a golden trail that curves through all eight locations;
* a forest of **four different tree shapes** (round, poplar, pine, bush) plus
  rocks, bushes and flowers, painted back-to-front so the near trees are bigger
  and darker;
* a foreground band of dark foliage and grass that frames the view;
* level platforms with a real cast shadow, a lit top edge, a raised side wall
  and a state treatment (gold ring + stars when finished, a soft golden pool of
  light plus a floating chevron for the current location, a wooden padlock and
  muted colours when locked);
* the reading pair standing on the first camp;
* a quest card that now carries the **story's own painted thumbnail**, the
  location, the adventure game and a large "Go" button.

### 2.3 The environment system

`lib/ui/illustration_view.dart` is now a system: one painter, one composition
recipe (sky → sun → hills → ground → landmark → foreground fringe) and a
per-environment spec (palette + landmark). The **river** is the fully detailed
reference implementation (bank, lit core, ripples, reeds, a boat, birds, framed
trees). The other seven environments run through the same system and will be
painted to the same depth once this direction is approved.

### 2.4 Every screen now uses the design system

Welcome, pair setup, adventure map, library, story intro, story reader,
vocabulary modal, activity host, games hub, game shell, story result, profile,
progress, settings and How to Play were rebuilt on the shared components. The
stock `AlertDialog`s (activity feedback, word help, game feedback, game exit,
rename reader, import preview, import confirmation, reset) are now the themed
`StorybookDialog` with a centred card, a dimmed backdrop, a soft entrance and
a clear action row. The bottom navigation is a painted storybook ribbon instead
of a stock Material bar, and the journey strip sits on a golden trail with
readable labels.

### 2.5 The two redraw defects from the audit are fixed

1. **The map no longer animates under the rest of the app.** The map is a
   `RouteAware` screen; when another route covers it, the 12 fps ticker is
   cancelled and the scene holds one calm phase.
2. **A word tap no longer rebuilds the whole application.** The app-level
   `AnimatedBuilder(animation: state)` is gone; only the in-app text size
   rebuilds the shell. The reader also caches its per-word gesture recognizers
   per page instead of recreating them on every build.

### 2.6 The contrast failures are fixed

| Pair | Before | Now |
|---|---|---|
| Journey strip, inactive label | 1.45:1 (fail) | `journeyWaiting` on parchment — **5.4:1** |
| Cream card on the cream scaffold | 1.11:1 (fail) | Cards now carry a 1.4 px border and a soft shadow, so they read on any backdrop |
| Map meadow vs the quest card | 1.88:1 (fail) | The card has a border, a raised shadow and a warm surface; the map has a vignette |
| Gold badge | 1.67:1 | Decorative only — the score now sits inside the medallion in `goldDeep` on cream |

## 3. Evidence

Captured with `review/capture_checkpoint_b.py` from the running release build at
**360 × 640 CSS px, 2× scale** — the same viewport as the baseline shots
`b1x_welcome_360.png` / `b1y_pair_setup_360.png`.

| File | Screen | Before → After |
|---|---|---|
| `review/screenshots/c1_welcome_360.png` | Welcome | `b1x_welcome_360.png` — a cream card on a plain gradient → a storybook title plate on the painted world |
| `review/screenshots/c2_map_360.png` | Adventure Map | flat gradient + one tree shape + a plain white card → the illustrated world above |
| `review/screenshots/c2b_map_360_scrolled.png` | Map, scrolled | — |
| `review/screenshots/c3_library_360.png` | Story selection | plain list rows with a raw id → illustrated story cards with thumbnails and status pills |
| `review/screenshots/c3b_story_intro_360.png` | Story intro | plain cards → diorama header, title plate, storybook cards, sticky "Start Reading" |
| `review/screenshots/c4_reader_360.png` | Story reader | `b1`-style plain card → river diorama, golden trail, gold progress rail, paper page, word pills |
| `review/screenshots/c4c_reader_last_page_360.png` | Reader, page 4 | — |
| `review/screenshots/c5_activity_360.png` | Activity | stock Material choices → journey strip, question type, lettered answer cards, hint row |
| `review/screenshots/c5b_activity_feedback_360.png` | Activity feedback | stock `AlertDialog` → themed storybook dialog |
| `review/screenshots/c6_game_360.png` | Activity (ordering) | plain chips → selected state, numbered "your order" tray |
| `review/screenshots/c8_games_hub_360.png` | Games hub | emoji in flat circles → storybook tiles with painted badges |
| `review/screenshots/c9_profile_360.png` | Profile | plain list tiles → avatars in gold rings, friendly labels, storybook nav |

## 4. Source files changed

**New**

* `lib/ui/design/q_tales_tokens.dart`
* `lib/ui/design/storybook_widgets.dart`
* `lib/ui/design/q_tales_labels.dart`
* `lib/ui/q_tales_route_observer.dart`
* `review/capture_checkpoint_b.py`
* `review/CHECKPOINT_B_VISUAL_REDESIGN.md`

**Rewritten**

* `lib/ui/adventure_map_view.dart` (the world, the markers, the paused ticker)
* `lib/ui/illustration_view.dart` (the environment system + the river prototype)
* `lib/ui/storybook_background.dart` (the app shell backdrop)
* `lib/ui/hub_nav.dart` (the painted bottom bar)
* `lib/ui/journey_strip.dart` (the golden trail, readable labels, the lock state)
* `lib/ui/reward_hero.dart` (the score inside the medallion, paints hoisted)
* `lib/theme/q_tales_theme.dart` (built from the tokens)
* `lib/app/app.dart` (route observer, scoped rebuild)

**Updated**

* `lib/screens/`: `welcome_screen.dart`, `pair_setup_screen.dart`,
  `story_list_screen.dart`, `story_intro_screen.dart`, `story_reader_screen.dart`,
  `activity_host_screen.dart`, `story_result_screen.dart`, `library_screen.dart`,
  `games_screen.dart`, `profile_screen.dart`, `progress_screen.dart`,
  `settings_screen.dart`, `how_to_play_screen.dart`, `game_screen.dart`
* `lib/games/game_shell.dart` (themed feedback and exit dialogs, painted rail)
* `lib/ui/game_art.dart` (the Reading Hunt prop fallback is now a labelled token
  instead of a blank grey disc; new props: produce, vendor, sign, mango, letter,
  cap, chair, book, flower)
* `lib/games/{adventure_maze,build_story,choice_round,clue_collector,story_maker}_game.dart`
  and `lib/state/learning_state.dart`: braces only (see §6)

## 5. Verification

| Check | Result |
|---|---|
| `flutter analyze` | **No issues** |
| `flutter test` | **94 / 94 passing** (the same 94 as before this round: 75 pre-existing + 19 avatar) |
| `flutter build web --release` | Succeeds; the served bundle matches the build on disk |
| Screen sizes | Verified at 360 × 800, 390 × 844, 412 × 915, 430 × 932 by `test/responsive_test.dart` |
| Educational flow | READ → ACTIVITIES → GAME → RESULT unchanged; the capture walks welcome → pair → avatars → map → library → intro → reader → activities → games hub → profile and the scores, unlocking and learner records are untouched |
| AppDev_v2 | 0 files modified |
| Release APK | Not built (still needs your authorisation and a keystore decision) |

## 6. Honest notes and remaining defects

1. **A `dart format` of the whole `lib/` tree re-wrote 34 files I did not
   touch.** Dart 3.11's formatter uses the new "tall style", so files that were
   formatted with an older formatter were re-wrapped. The change is cosmetic
   and the 94 tests prove behaviour is unchanged, but the diff is larger than
   the work itself.
2. **The key-word pills in the reader now scroll sideways** instead of
   wrapping over three rows. That buys the story text about 80 px of height at
   360 px wide, but the words are less visible at a glance. If you prefer the
   old wrap, the fix is one line.
3. **The Library no longer highlights a bottom-navigation tab.** It used to
   highlight "Map" while showing a different list, which was confusing; now no
   tab is highlighted there.
4. **"Start Reading" moved to a sticky bar** on the story intro so the button
   is always reachable (and so the capture could reach it).
5. **The map's parallax is limited.** The terrain is one static painted plane
   (cheap and correct for a fixed map); the motion comes from drifting clouds,
   fireflies, the marker glow and the floating chevron. A true multi-plane
   parallax would need a scrollable map, which the current fixed layout does
   not have.
6. **Two bugs found and fixed during this round** (both were mine): a unit
   error in the hill painter (pixels subtracted from a fraction) flooded the
   whole map with the hill colour and left hairline cracks; and the first
   mountain range was so steep it read as vertical streaks.
7. **The opening sequence is not part of this checkpoint.** The welcome screen
   is now a storybook title plate on the painted world, but the staged opening
   (clouds drifting in, the book opening, sparkles, the avatar greeting) is
   Checkpoint C.
8. **The seven other environments are still the simpler compositions.** The
   river is the reference; the rest follow once you approve the direction, as
   you asked.
9. **No device numbers.** Everything above is from the host and Chrome. The
   Android performance pass (Phase 7) still needs a physical phone.

## 7. What I need from you

* **Approve or change the art direction** (palette, depth, the map, the cards).
  The environment system, the quest card, the option tiles and the modal
  treatment all follow from it.
* **Confirm the avatar direction** — the code-drawn 2.5D character from the
  earlier round is still the shipped one; Blender is documented but not used.
* **Tell me if the key-word pills should wrap again** (see §6.2).

Once the direction is approved I will extend the environment system to all
eight stories, build the staged opening sequence (Checkpoint C), and then do
the application-wide consistency pass and the regression/performance report
(Checkpoints D and E).
