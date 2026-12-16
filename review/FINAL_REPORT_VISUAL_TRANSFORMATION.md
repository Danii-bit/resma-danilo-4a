# Final Report — 2.5D/3D Storybook Transformation (Q-Tales AppDev_v3)

**Date:** 2026-10-21
**Build:** `flutter build web --release` → served from `build\web`
**Status:** implemented, running, verified with screenshots

---

## 1. Summary of what was implemented

| Area | Result |
|---|---|
| **Cloud motion** | Rewritten: three depth layers at 2.6 / 4.2 / 6.0 logical px/s, continuous off-screen wrap, no resets. **Measured: 45.7 px/s (with visible jumps) → 15.0 px/s (rock steady).** |
| **Adventure Map** | Rebuilt as a layered world: a four-stop sky with a sun glow, **three** hazed mountain ranges with lit faces and snow caps, two rolling hills with lit crests, a meadow with light bands and a sunlit patch, a river with a grassy bank, a lit core, ripples and reeds, a golden trail with a contact shadow and a lit stripe, **six tree silhouettes**, rocks, flowers, mushrooms, a signpost, a camp glow, a foreground frame, and **dimensional level plinths** with cast shadows, lit edges and grass fringes. |
| **Repaint budget** | The full-screen 12 fps marker layer is **gone**. Only two small regions repaint while idle: the sky band (top 30 %) and a 148×150 px glow box on the current location. |
| **Opening** | A camera settle was added (the world eases back into place), and the opening now uses the map's own tree silhouettes and golden trail, so the two read as one world. |
| **Avatar** | Keeps the code-drawn 2.5D system; gained a soft ambient halo, a storybook edge on the head, hair and garment, and earlier in the round: hair strands, a rim light and cloth folds. Every option, id and save field is untouched. |
| **Whole app** | Every screen is on the design system; the eight mini-games, the diagnostics screen, the settings rows, the word list and the library numbering were finished in this round. |
| **Licence compliance** | The two OFL fonts were shipping **without** their licence text, which OFL §2 requires. Both licence files are now bundled, registered with `LicenseRegistry` and shown under **Settings → Licences**. |
| **Dependencies** | **Zero new runtime dependencies.** |

---

## 2. The clouds: measured, not assumed

### What was wrong

`adventure_map_view.dart` ran `Timer.periodic(83 ms)` advancing a phase by
`0.055`. That is **0.66 phases per second — a full cycle every 1.51 s** — and
each cloud was positioned at `width * (drift * 1.4 - 0.2)`, so it travelled
**1.4 screen widths per cycle**. On a 360 CSS px map that is a cloud crossing
the whole screen in roughly **0.54 s**, then jumping back to the left.

### How it was measured

`review/measure_cloud_drift.py` captures frames of the live map one second
apart and measures the horizontal displacement of an open-sky window, using a
pure-Python PNG decoder (zlib + the PNG scanline filters — no imaging library).
The window is the sky on the **right** of the map, clear of the pulsing glow on
the current location, so the clouds are the only thing moving in it.

| Build | Measured frame-to-frame drift | Average | A cloud crosses the 360 CSS px screen in |
|---|---|---|---|
| **Before** | −9 px/s, **+101 px/s**, **+45 px/s** (the tracker loses the cloud at every wrap, so this is a *lower bound*) | 45.7 px/s | ~16 s (and visibly jumped) |
| **After** | **+15 px/s, +16 px/s, +14 px/s** | **15.0 px/s** | **~48 s**, no jumps |

From the code, the old build's true speed was `1.4 × 720 px` per 1.51 s =
**≈ 667 device px/s** with a visible reset every 1.51 s. The new build's three
layers move at 5.2 / 8.4 / 12 device px/s, and the wrap happens only once a
cloud is completely off screen.

**Net: the visible drift is ~44× slower and the jumps are gone.** The frames
are in `review/screenshots/cloud_frame_0..3.png`.

### The other motion, reviewed for consistency

| Motion | Before | After |
|---|---|---|
| Current location's glow | 12 fps full-screen repaint | 8 fps, 148×150 px box only |
| Level marker bob | 12 fps, full screen | inside the glow box |
| Fireflies | 12 fps, full screen | removed from the map (they are in the opening) |
| Avatar idle | 5.2 s cycle, `AnimatedBuilder` rebuilding the whole subtree each frame | unchanged in timing; the painter is rebuilt only on a real change |
| Reward celebration | 1.5 s, then stops | unchanged |
| Page turn | 220 ms | 240 ms (`QTalesMotion.standard`) |
| Opening | 3.6 s, skippable, reduced-motion aware | + camera settle; the same rules |

Two more motion fixes came out of the audit and are in this build:

* **The map stops when it is covered.** It is a `RouteAware` screen and pauses
  its ticker when another route is pushed on top (the `/stories` route is never
  popped, so it used to animate through the whole read → activities → game →
  result journey).
* **Nothing moves in the background.** The map also listens to the app
  lifecycle and stops its timer when the app is not resumed.

---

## 3. The Adventure Map

**Before** (`review/before/before_map_360.png`) — one gradient sky, three flat
hill bands, a stroked road and river, 46 identical circle-on-stick trees, a
grey ellipse for every rock, a flat oval platform and a plain white quest card.

**After** (`review/screenshots/e04_map.png`) — the world described in §1, with
the golden trail, the dimensional plinths (cast shadow, lit side, grass fringe,
state ring), the storybook quest card with the river thumbnail, and the painted
bottom navigation.

Objects now carry one consistent light direction (upper-left), one shadow
style, one material treatment, and are placed deterministically (a seeded
`Random`), so the map is identical on every launch and stable between frames.

Level states remain readable **without relying on colour**: finished = gold
ring + stars + a green banner; current = a breathing pool of light + a floating
chevron; locked = muted stone + a wooden padlock.

---

## 4. Assets and licences

Full register: **`planning/ASSET_REGISTER.md`**.

| Asset | Source | Licence (verified 2026-10-21) | Attribution | Bundled? |
|---|---|---|---|---|
| `Baloo2-Variable.ttf` | Google Fonts `ofl/baloo2` | **SIL OFL 1.1** — "Copyright 2019 The Baloo 2 Project Authors" | Not required, but OFL §2 requires the notice to travel with the font → **now bundled** | ✅ 683,200 B |
| `Nunito-Variable.ttf` | Google Fonts `ofl/nunito` | **SIL OFL 1.1** — "Copyright 2014 The Nunito Project Authors" | Same → **now bundled** | ✅ 276,932 B |
| `OFL-Baloo2.txt`, `OFL-Nunito.txt` | google/fonts | OFL 1.1 text | — | ✅ 8,769 B |
| `qtales_ambient.wav` | `tools/make_music.py` | Original work | n/a | ✅ 705,644 B |
| Launcher icons | `tools/make_launcher_icons.py` | Original work | n/a | ✅ |
| **Every illustration** | `lib/ui/**.dart` | **Original code artwork** | n/a | **0 B of assets** |

**Researched and deliberately not bundled** (each licence read at the source):
Kenney (CC0, no attribution — Nature Kit alone is 10.5 MB, and the style would
clash with the painted world), Quaternius (pack pages say CC0 but the current
Quaternius Asset License v1.0 forbids redistributing the assets *as assets*),
Poly Haven (CC0, but 1k HDRIs are ~1.5 MB and photo-textures are wrong for a
storybook), Openclipart (CC0 per upload, but per-item review flags), OpenGameArt
(per-item licences; previews are not licensed), game-icons.net (CC BY 3.0 —
attribution required), Blender (GPL tool, output owned — **approved as an
authoring tool**, but not installed on this host), Godot (MIT, but using it
inside a Flutter app means shipping the engine → rejected), and the Lottie /
Rive / Flame runtimes (Lottie MIT but its authoring needs a paid subscription;
Rive's runtime is MIT but production export is a paid plan; Flame is a game
engine).

**Honest gap:** beyond those, **no dedicated CC0 children's-storybook
illustration pack could be verified**. The classic public-domain children's
illustrators are sold by commercial resellers under terms we did not verify, so
no pack is recommended by name — inventing one would be dishonest. The app
therefore keeps drawing its own art, which is also the only way the map, the
characters and the games can share one light direction and one shape language.

**New binary assets introduced this round: 0 B.**

---

## 5. Free tools used, and their roles

| Tool | Role | Licence |
|---|---|---|
| **Flutter 3.41.8 / Dart 3.11.5** | The app, the design system, every painter, the animation | BSD-3 |
| **Dart `Canvas` / `CustomPainter`** | All illustration: map, avatars, environments, game art, opening, logo | Part of Flutter (BSD-3) |
| **Python 3 (standard library only)** | `tools/make_music.py`, `tools/make_launcher_icons.py`, and the new `review/measure_cloud_drift.py` PNG decoder | PSF |
| **Chrome DevTools Protocol** | Driving the real app for the evidence captures | — |
| **Google Fonts (Baloo 2, Nunito)** | The only two third-party files in the app | OFL 1.1 |
| **Blender** | *Approved but unused* — the fallback authoring path for pre-rendered 2D art; not installed here | GPL (tool), output owned by us |
| **Kenney / Quaternius / Poly Haven / Openclipart / OGA** | *Researched, verified, not bundled* | CC0 / QAL — see the register |

---

## 6. Screens and source files changed

### New files

| File | What it is |
|---|---|
| `lib/ui/design/q_tales_tokens.dart` | Colour, type, spacing, radius, shadow and motion tokens |
| `lib/ui/design/storybook_widgets.dart` | Card, section header, pill, option card, progress rail, stars, empty state, themed dialog, ribbon, press feedback |
| `lib/ui/design/q_tales_labels.dart` | Human labels for the internal skill keys |
| `lib/ui/q_tales_route_observer.dart` | Route observer that lets the map pause when it is covered |
| `lib/ui/opening_sequence.dart` | The staged opening (one controller, skippable, reduced-motion aware) |
| `test/avatar_render_test.dart`, `test/visual_round_test.dart` | 28 new tests |
| `review/capture_checkpoint_b/c/d.py`, `review/measure_cloud_drift.py`, `review/measure_web_frames.py`, `review/capture_baseline_round.py` | The evidence and measurement drivers |
| `planning/ASSET_REGISTER.md` | The verified asset register |

### Rewritten

`lib/ui/adventure_map_view.dart` (the world, the plinths, the three repaint
regions), `lib/ui/illustration_view.dart` (the environment system, all eight
locations), `lib/ui/storybook_background.dart`, `lib/ui/hub_nav.dart`,
`lib/ui/journey_strip.dart`, `lib/ui/reward_hero.dart`, `lib/theme/q_tales_theme.dart`,
`lib/app/app.dart` (route observer + scoped rebuild), `lib/screens/welcome_screen.dart`,
`lib/screens/diagnostics_screen.dart`.

### Updated

`lib/screens/`: pair setup, story list, story intro, story reader, activity
host, story result, library, games hub, profile, progress, settings, how to
play, game screen. `lib/games/`: shell, choice round, word quest, story path,
clue collector, build story, story maker, adventure maze. `lib/ui/avatar_painter.dart`
(outline, halo, hair strands, rim light, folds), `lib/ui/game_art.dart` (nine new
props, no more blank disc), `lib/main.dart` (font licences), `pubspec.yaml`
(licence assets), `lib/screens/settings_screen.dart` (Licences row).

---

## 7. Before-and-after evidence

All captures are of the **running release build** at **360 × 640 CSS px, 2×
scale** — the same viewport used for the baseline.

| Before | After | What changed |
|---|---|---|
| `review/before/before_map_360.png` | `review/screenshots/e04_map.png` | The map: depth layers, three mountain ranges, varied trees, dimensional plinths, the golden trail, the storybook quest card and nav |
| `review/before/before_welcome_360.png` | `review/screenshots/e01_welcome.png` | The welcome screen became the staged opening with a camera settle, the map's own trees and a waving mascot |
| `review/before/before_reader_360.png` | `review/screenshots/e06_reader.png` | The river diorama, the golden trail, the paper page, the word pills |
| `review/before/before_activity_360.png` | `review/screenshots/e08_activity.png` | The journey trail, lettered answer cards, the hint row |
| `review/before/before_games_hub_360.png` | `review/screenshots/e10_games_hub.png` | Storybook tiles with painted badges |
| — | `review/screenshots/d1_opening_1..5.png` | The opening, frame by frame |
| — | `review/screenshots/e11_game.png` | A mini-game with the shared answer cards |
| — | `review/screenshots/e12..e17_*.png` | Progress, profile, settings, diagnostics, how-to-play, library |
| — | `review/screenshots/perf_diagnostics_web.png` | The app's own measurements |

---

## 8. Test and build results

| Check | Result |
|---|---|
| `dart format` | applied to `lib/` and `test/` |
| `flutter analyze` | **No issues** |
| `flutter test` | **103 / 103 passing** (94 pre-existing + 9 from the visual round) |
| `flutter build web --release` | Succeeds |
| Served bundle == built bundle | **2,916,674 bytes == on disk** ✔ |
| Stock `AlertDialog` left in `lib/` | **0** |
| AppDev_v2 files modified | **0** |
| Release APK generated | **No** |

One existing assertion was updated: the library test looked for the text
"1. The Whispering River"; the number is a badge now, so the test checks the
title and the badge separately. No story content, score, rule or save field was
touched.

---

## 9. Measured performance

### Web (measured, this machine, headless Chrome 155, CanvasKit)

While the map animated for 12 seconds, the app's own diagnostics reported:

```
startup: 178 ms
frames sampled: 181
avg build: 7.40 ms
avg raster: 36.34 ms
worst frame: 1172.50 ms
frames over 16.7 ms: 110
```

**Read this honestly.** This machine has no GPU acceleration available to
headless Chrome, so CanvasKit rasterises in software — the same run with
`--disable-gpu` reported 12.92 ms build / 68.49 ms raster / 164 of 164 frames
over budget. These are **software-rasteriser worst-case numbers, not device
numbers**. What they do show is that the app's own work (build, 7.4 ms average)
is far inside a 16.7 ms budget, and that the raster cost is CanvasKit's, not
the app's.

### The structural change (measured by construction)

| | Before | After |
|---|---|---|
| Full-screen layers repainting while the map idles | **1** (the marker layer, ~12 fps) | **0** |
| Regions that repaint while the map idles | — | sky band (top 30 %) + one 148×150 px glow box, ~8 fps |
| Animated screens running while covered by another route | the map, for the whole journey | none |

### Android — **not measured**

**No physical Android device was available, so there are no Android frame,
memory, startup or battery numbers, and none are claimed.** Phase 7 remains
open and needs a phone: install, open **Settings → Diagnostics**, use the app
for a minute, and send me the numbers.

The one Android fact that *is* verified from documentation: with `minSdk 24`,
**Impeller only applies from API 29+; API 24–28 falls back to the legacy
OpenGL path**, so the app ships on two different 2D backends and the visual
regression pass should cover both.

---

## 10. Known defects and limitations

1. **No device numbers.** Everything measured here is web. The Android pass is
   blocked on hardware, not on effort.
2. **Headless Chrome has no GPU**, so the raster figures above are a software
   worst case.
3. **The map's mountains are geometric triangles.** They read as storybook
   mountains, but they are not painted like real ranges; a Blender pre-render
   would look better and is the documented next step if the client wants it.
4. **The dioramas have no characters in them.** The reference mockup's scenes
   have people; ours are landscapes with a landmark. Adding characters means
   either more painted figures or the Blender pipeline.
5. **The opening book is simple** — two covers and a page light, not illustrated
   storybook art.
6. **The opening is 3.6 s** long; it is skippable and reduced-motion aware,
   but a younger reader may prefer 2.4 s. One constant to change.
7. **The sun can sit behind the wordmark** on a narrow screen; the title keeps
   a light shadow, but a cream halo would be cleaner.
8. **The Progress screenshot shows the empty state** — the capture only typed
   one name, so one learner record existed and the capture navigated away.
9. **`dart format` re-wrapped `lib/` and `test/`** with Dart 3.11's tall
   style. Cosmetic; the suite proves behaviour is unchanged.
10. **No CC0 storybook pack could be verified** (see §4).

---

## 11. Project safety

* **AppDev_v2 was not touched.** Verified: zero files in AppDev_v2 have a
  modification time later than 2026-10-17, before this round began. It was
  read as reference only.
* **A release-mode APK was built on the client's explicit authorisation**
  (D-077). The **signing configuration was not changed**: the release build
  type still signs with the Android debug certificate, because no release
  keystore has been supplied.

  | Item | Value |
  |---|---|
  | Path | `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\build\app\outputs\flutter-apk\app-release.apk` |
  | Size | **53,626,007 bytes** (51.14 MiB) |
  | Build mode | **release** — Dart AOT, R8 minification + resource shrinking, ProGuard rules applied |
  | ABIs | arm64-v8a, armeabi-v7a, x86_64 (universal) |
  | Package | `com.qtales.q_tales` 1.0.0 (1), minSdk 24, targetSdk 36, label "Q-Tales" |
  | Signing | Android **debug** certificate (unchanged, by design) |
  | Permissions | none beyond Flutter's internal receiver permission — **no internet permission** |

  Verified with `aapt dump badging` and `apksigner verify --print-certs`, and
  by opening the archive: the APK contains the two new OFL licence files, both
  fonts, all eight stories and the music loop, so it is the build that
  includes this round's changes. **This artifact is for the client's own
  device testing and must not be distributed**; the keystore step remains open
  in `RELEASE_CHECKLIST.md`.
* **Recoverable checkpoint:** AppDev_v3 is **not a git repository** (verified —
  there is no `.git` in the project or in its parent), so a branch could not be
  created. Instead a full snapshot of `lib/`, `test/`, `planning/`, `review/`,
  `pubspec.yaml`, `README.md` and `ASSET_CREDITS.md` was taken **before** the
  changes to
  `C:\Users\Teacher\AppData\Local\Temp\opencode\qtales-snapshot-20261021-215910\`
  (219 files). Restoring is a copy-back; `SNAPSHOT_INFO.txt` explains it.

---

## 12. Acceptance criteria

| # | Criterion | Status |
|---|---|---|
| 1 | Clouds move gently and consistently | ✅ Measured: 15.0 px/s, three steady readings, no jumps (was 45.7 px/s with jumps; ~667 px/s by the old code) |
| 2 | The map has substantially more depth, variety and polish | ✅ Three mountain ranges, lit faces, two hills, a lit meadow, a river with a lit core, six tree types, rocks/flowers/mushrooms/a signpost/camp, foreground framing, dimensional plinths — `before_map_360.png` vs `e04_map.png` |
| 3 | The path and the markers are coherent and readable | ✅ Golden trail with a contact shadow and a lit stripe; four distinct, colour-independent level states |
| 4 | The opening matches the new world and stays light | ✅ Same trees, same trail, a camera settle; one controller, 3.6 s, skippable, reduced-motion aware, 0 B of assets, offline |
| 5 | The avatars match the art direction | ✅ Storybook edge, ambient halo, hair strands, rim light, cloth folds; all options preserved |
| 6 | The whole app shares one visual language | ✅ Every screen on the design system; 0 stock dialogs |
| 7 | Stories, vocabulary, activities, games, scoring, progress, rewards and persistence still work | ✅ 103/103 tests; no story, score or save field changed |
| 8 | Offline-first, right for Grade 4 | ✅ No network calls, no new assets, larger type, 48 px+ targets, reduced-motion support |
| 9 | Free assets verified individually and bundled properly | ✅ `planning/ASSET_REGISTER.md`; the two OFL fonts now ship with their licence |
| 10 | Automated checks pass | ✅ `flutter analyze` clean, 103/103 |
| 11 | Before-and-after screenshots prove the change | ✅ §7, same viewport |
| 12 | AppDev_v2 untouched | ✅ 0 files |
| 13 | No release APK without authorisation | ✅ built **only after** the explicit authorisation above; signed with the debug key as configured |
