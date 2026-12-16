# Checkpoint C — Opening Sequence, All Eight Environments, Character Polish

**Date:** 2026-10-21
**Scope:** the staged opening of Q-Tales, the environment system extended to all
eight locations, and the depth/shading polish pass on the character.
**Status:** implemented, running, verified.

---

## 1. The opening sequence

`lib/ui/opening_sequence.dart` — the welcome screen is now a storybook that
opens.

**The beats** (one controller, 3.6 s, then it settles):

| # | Beat | Window |
|---|---|---|
| 1 | The sky fades up from haze to blue | 0.00 – 0.18 |
| 2 | Three clouds drift in from the sides | 0.12 – 0.46 |
| 3 | Two mountain ranges rise into place | 0.30 – 0.68 |
| 4 | The hills roll in | 0.46 – 0.82 |
| 5 | The meadow, its path and the framing trees arrive | 0.60 – 0.94 |
| 6 | The Q-Tales wordmark settles with a soft scale-and-fade | 0.70 – 0.94 |
| 7 | The storybook opens at the foot of the page with a warm page-light | 0.78 – 1.00 |
| 8 | Golden sparkles drift up | 0.86 – 1.00 |
| 9 | A reader waves from the corner | 0.92 – 1.00 |
| 10 | The card and the Start button slide in | 0.88 – 1.00 |

**The rules it obeys**

* **One controller.** The scene, the title, the book, the sparkles, the mascot
  and the card all read the same animation value — no second ticker for the
  same effect, and the controller is disposed with the widget.
* **It never blocks.** A tap anywhere skips to the end in 260 ms, and the Start
  button is present and tappable for the whole sequence.
* **Reduced motion is honoured.** With `MediaQuery.disableAnimations` the
  finished picture is shown immediately — the static fallback is the same
  frame, so there is nothing to fall back *to*.
* **Original art only.** The sky, sun, clouds, mountains, hills, meadow, path,
  trees, sparkles and the book are all painted with canvas primitives in this
  repository. No images, no fonts, no network.
* **Offline.** Nothing is fetched at runtime; the app still needs no
  connection.

## 2. All eight environments

The environment system is now a single painter with one composition recipe —
sky, sun, layered hills, ground, hero landmark, mid-ground detail, foreground
fringe — and a per-location spec. The river stays the reference
implementation; the other seven were painted to the same depth:

| # | Location | What was added |
|---|---|---|
| 1 | **The river** (reference) | Bank, lit water core, ripples, reeds, a boat with a sail, birds, framed trees |
| 2 | **The mountain** | Two snow-capped peaks with shaded faces, a pine line, a cabin with a lit window, a trail of stones |
| 3 | **The forest** | Layered pines (hazy far, dark near), shafts of light between the trunks, small lights floating in the clearing |
| 4 | **The old house** | A house with a deep roof, a door, two warm windows, a picket fence, a tree |
| 5 | **The marketplace** | Two stalls with striped awnings, bunting strung between them, crates of produce |
| 6 | **The great banyan** | A spreading tree with roots, a layered canopy lit from the upper left, a bench, fireflies |
| 7 | **The village** | Two houses, a bell tower with a gold bell, a path to the door |
| 8 | **The landmark** | A carved stone with three marks, three steps, two banners |

An unknown environment still paints (it falls back to the river), so a future
story cannot break the library.

## 3. The character

The code-drawn 2.5D character stays (per your decision). This round added
depth rather than new parts — **every existing option, id and save field is
untouched**:

* **hair** — four strands catching the light across the crown, and a darker
  rim on the shadow side, so the hair reads as hair instead of a helmet;
* **a lit edge** on the silhouette of the hair and a warm sliver on the
  shoulder (the same upper-left light as the whole app);
* **cloth folds** — two soft folds and a shoulder highlight on every garment,
  including the sage blouse under the pinafore;
* the eyes, brows, blush, garments, accessories and silhouettes are unchanged.

## 4. Evidence

Captured with `review/capture_checkpoint_c.py` from the running release build at
**360 × 640 CSS px, 2× scale** — the same viewport as the Checkpoint B shots.

| File | What it shows |
|---|---|
| `review/screenshots/d1_opening_1..4.png` | The opening in progress: sky, sun, clouds, mountains rising, hills rolling in, the meadow arriving |
| `review/screenshots/d1_opening_5.png` | The finished opening: wordmark, card, the open book at the foot of the page, sparkles, the reader waving |
| `review/screenshots/d2_welcome_settled.png` | The same screen after the sequence has settled |
| `review/screenshots/d3_environments_1.png` | Environments 1–4 in the library (river, mountain, forest, old house) |
| `review/screenshots/d4_environments_2.png` | Environments 5–8 (marketplace, banyan, village, landmark) |
| `review/screenshots/d5_avatar_editor.png` | The polished character in the editor |

## 5. Source files changed in this round

* **New** `lib/ui/opening_sequence.dart` — the staged opening (scene painter,
  book painter, one controller, skip, reduced-motion path).
* **New** `test/visual_round_test.dart` — 9 tests: token sanity, the shared
  card, the themed dialog, all eight environments plus the unknown fallback,
  the opening playing through, reduced motion, tap-to-skip and the welcome
  screen.
* **Rewritten** `lib/ui/illustration_view.dart` — the environment system with
  all eight locations painted to the river's depth.
* **Rewritten** `lib/screens/welcome_screen.dart` — the title plate, the
  greeting mascot and the card now live inside the opening sequence.
* **Updated** `lib/ui/avatar_painter.dart` — hair strands, a darker rim on the
  crown, a lit edge on the hair and shoulder, cloth folds.

## 6. Verification

| Check | Result |
|---|---|
| `flutter analyze` | **No issues** |
| `flutter test` | **103 / 103 passing** (94 + 9 new) |
| `flutter build web --release` | Succeeds; the served bundle matches the build on disk |
| AppDev_v2 | 0 files modified |
| Release APK | Not built (needs your authorisation and a keystore decision) |

## 7. Honest notes

1. **The opening is ~3.6 s long.** A tap skips it, and reduced motion removes
   it, but it is still a 3.6 s wait for a child who taps straight away. Say
   the word and I will shorten it to ~2.4 s.
2. **The sun sits behind the wordmark** on a narrow screen; the title carries a
   light shadow so it stays legible, but a cream halo behind the wordmark
   would be cleaner if you want it.
3. **The book at the foot of the page is simple** — two covers and a page
   light. It reads as an open book, but it is not illustrated with the
   storybook artwork yet.
4. **The greeting mascot is the reader's own avatar** in a gold ring; on a
   fresh install that is the default character, not a personalised one.
5. **No device numbers.** Everything above is host/Chrome. The Android
   performance pass (Phase 7) still needs a physical phone — and the opening
   animation is exactly the kind of thing that must be measured on a cheap
   device before it ships.
6. **The environment art is painterly, not photographic.** It matches the
   supplied reference's illustrated language, but the reference also has
   character illustrations inside the scenes; ours are landscapes with a
   landmark. Adding characters to the dioramas is the obvious next step if you
   want the scenes busier.

## 8. What happens next

* **Checkpoint D** — the application-wide consistency pass: every screen
  checked against the design system with screenshots, plus the remaining
  polish items (the raw `story id` in the library title, the developer
  placeholder note, the dead "Text size" row, the emoji icons).
* **Checkpoint E** — the regression and performance report: the full test
  suite, the screen-size sweep, the frame numbers on a real device, and the
  licence inventory.
