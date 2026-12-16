# Q-Tales Living Adventure Map — Ambient Animation Evidence

This folder records the ambient-animation pass over the approved Adventure Map,
captured on **18 November 2026** from the release web build.

The painting is untouched. Every new movement is a transparent layer drawn
above the same `assets/map/countryside_adventure_map.png`, below the existing
markers. Scenery, platforms, road, river, bridge, marker positions, locks,
avatars and progression are byte-for-byte the ones already approved.

| Property | Value |
| --- | --- |
| Artwork | `assets/map/countryside_adventure_map.png` |
| Artwork SHA-256 before and after | `CCE200764EB2C7177190FE686D14856D2B67CDF14B6D3331F1E97B7C96431145` |
| Stage aspect at every viewport | `291.53 / 518.0 = 359.0 / 637.88 = 404.81 / 719.28 = 941 / 1672` |
| Pre-change checkpoint | `review/checkpoints/PRE_LIVING_MAP_ANIMATIONS_20261117-145740.zip` (173 entries) |
| Post-change checkpoint | `review/checkpoints/POST_LIVING_MAP_ANIMATIONS_20261118-160500.zip` |
| Tests | `flutter test` — **361 passed** |
| Analyzer | `flutter analyze` — **No issues found!** |
| Build | `flutter build web --release` — **√ Built build\web** |

The artwork hash is re-checked by the capture driver on every run, so the
evidence cannot silently come from a redrawn or regenerated map.

---

## 1. What genuinely animates

One `AnimationController` with a 120-second loop drives every ambient layer.
The table lists what is actually moving on screen, where it is implemented and
how it is constrained.

| Layer | Motion | Implementation |
| --- | --- | --- |
| River highlights | 26 soft streaks travel along the river centreline, 5 expanding ripples and 7 four-point sparkles fade in and out | `CustomPainter` in `lib/ui/adventure_map_life.dart`; clipped to a silhouette extracted from the painting |
| Palms (3) | Slow crown sway around the trunk base | Transparent crops `palm_left`, `palm_right`, `palm_church`; 0.7°–1.2°, 7.5–12 s |
| Banana plants (2) | Wider leaf sway | `banana_left` 1.3°/10 s; `banana_center` 1.4°/8 s |
| Hibiscus / flowering shrubs (2) | Gentle nodding | `hibiscus_right` 1.4°/6 s; `hibiscus_green_house` 1.5°/6 s |
| Garden shrub | Soft rustle | `garden_shrub` 2.0°/5 s |
| Grass bank | Quickest, smallest sway | `grass_bank` 2.2°/4 s |
| Top-right canopy | Very slow drift | `canopy_top_right` 0.7°/15 s |
| Clouds | Four translucent puffs drift horizontally over the painted sky and wrap around | `_paintClouds`, period 120 s |
| Sun glow | A warm halo breathes behind the painted sun | `_paintSunGlow`, drawn with `RadialGradient` |
| Birds | Three small silhouettes cross the sky with flapping wings | `_paintBirds`, 30 s crossing cycle, 5 s flap |
| Butterflies | Four pairs of wings flutter and wander near flowers | `_paintCritters`, 12–24 s paths, 3 s flap |
| Pollen / light motes | Fourteen faint golden specks rise and fade | `_paintCritters`, 20–40 s cycles |
| Current destination | The existing gold pulse and chevron | Unchanged `_pulse` (`ValueNotifier`, 2.6 s cycle) |
| Unlock travel | The existing one-time 1 → 2 (and later) avatar journey | Unchanged 3.2 s `Curves.easeInOutCubic` controller |

The ten swaying plants are feathered, colour-shaped crops of the original
painting. At rest each crop is pixel-identical to the painting beneath it, so
the houses, fences, platforms, trunks, rocks and sky behind them never move.

### River containment

`lib/ui/adventure_map_life_geometry.dart` stores the river silhouette as
**10 closed contours / 353 points**, generated from strict blue water pixels,
plus a **21-point centreline**. The painter fills the contours with the
even-odd rule (which preserves painted rocks and islands) and clips every
highlight to that path. Highlights therefore cannot spill onto the banks, the
bridge or the road.

### Pausing and reduced motion

Motion stops and resumes automatically when:

- the map is not the active route (`AdventureMapLife.active == false`);
- the app goes to the background (`AppLifecycleState`);
- a `TickerMode` ancestor disables tickers;
- the platform asks for reduced motion.

The app opens on Welcome, so the map's clock only starts after Start is tapped.

Reduced motion combines Flutter's `MediaQuery.disableAnimations` with a direct
browser `(prefers-reduced-motion: reduce)` query in
`lib/ui/platform_motion_web.dart`. Flutter web's
`computeAccessibilityFeatures()` currently forwards only high contrast, so the
direct query is required for the browser setting to work. The same preference
now also stills the marker pulse and skips the travel animation.

### Why it stays lightweight

- **One clock for the whole scene** — no per-layer controllers or timers.
- **`CustomPainter` with `repaint: clock`** — the overlay repaints without
  rebuilding the widget tree.
- **`RepaintBoundary`** around the stage and round the overlay, so marker,
  header and scroll repaints do not drag the whole scene with them.
- **`IgnorePointer`** — the overlay never competes with destination taps.
- **Cached geometry and paints** — the river path, flow axis and gradient
  paints are built once per size change.
- **Images loaded once**, listeners removed after decode, `dispose()` stops the
  controller.
- **No new packages** — only `dart:ui`, `dart:math` and the Flutter SDK. The web
  query uses `dart:js_interop` behind a conditional import.
- **Fully offline** — local PNGs only; no network calls, paid APIs or external
  animation services.

---

## 2. What is deliberately not animated

These were considered and left out, so the report does not overstate the result:

- **The painted scenery itself does not move.** Houses, chapel, school, road,
  bridge, rocks, mountains and the painted river bed are static.
- **No displaced or reflected water.** The river gets travelling highlights and
  sparkles over the painting, but the water texture is not refracted,
  re-rendered or mirrored, and there are no simulated waves.
- **No day/night cycle, weather or moving sun.** The sun halo brightens and
  fades in place; it does not cross the sky, and there is no rain or cloud
  shadow.
- **No parallax or camera movement.** The stage is a fixed painting.
- **No animal or water sounds.** This pass adds no audio; the existing music
  and SFX are unchanged.
- **No idle character animation.** The learner avatars still stand still; only
  the existing one-time travel animation moves them.
- **Only the ten listed crops sway.** Other grass, plants and trees in the
  painting remain still so no invented motion can drift out of register.
- **Birds, butterflies, pollen, clouds and sparkles are vector shapes**, not new
  raster art. They are intentionally small and low-contrast.
- **No APK was built and no physical Android device was tested.** Evidence is
  the release web build; save/restore behaviour remains covered by the existing
  test suite.

---

## 3. Viewport results

Measured in headless Chrome at device scale factor 2. “Motion” is the share of
artwork pixels that changed between two stills taken 3.2 s apart (threshold 6/255
per channel), which shows real animation rather than JPEG noise.

| Viewport | Stage (CSS px) | Stage position | Artwork aspect | Changed pixels | Motion |
| --- | --- | --- | --- | --- | --- |
| 320 × 568 | 291.53 × 518.0 | 14.24, 114.2 | 0.5628 | 26,171 / 727,040 | **3.600 %** |
| 320 × 568, scrolled | 291.53 × 518.0 | 14.24, −35.8 | 0.5628 | 30,884 / 727,040 | **4.248 %** |
| 360 × 640 | 291.53 × 518.0 | 34.24, 114.2 | 0.5628 | 27,111 / 921,600 | **2.942 %** |
| 360 × 640, scrolled | 291.53 × 518.0 | 34.24, −35.8 | 0.5628 | 31,945 / 921,600 | **3.466 %** |
| 390 × 844 | 359.0 × 637.88 | 15.5, 119.06 | 0.5628 | 54,185 / 1,316,640 | **4.115 %** |
| 430 × 932 | 404.81 × 719.28 | 12.59, 122.36 | 0.5628 | 68,068 / 1,603,040 | **4.246 %** |

- The artwork is never stretched at any viewport: every stage keeps the
  painting's `941 / 1672` aspect ratio.
- At 320 px and 360 px the approved layout scales the map and scrolls it inside
  the page; the header, progress line and bottom navigation stay fixed. The
  scrolled captures prove platforms 7–8 remain visible, aligned and animated.
- All eight markers are present at all four viewports (`marker_count: 8`).
- No horizontal overflow, clipping, distorted markers or scroll jank was
  observed.

### Reduced motion

With `Emulation.setEmulatedMedia` set to `prefers-reduced-motion: reduce`, two
captures 3.2 s apart are **identical**:

| Check | Result |
| --- | --- |
| `prefers_reduced_motion` | true |
| Changed pixels | **0 / 1,316,640** |
| Max channel delta | 0 |
| SHA-256 of both frames | `9E283125CCD6CF6C2E548EED93641DBC6EDFDCA0AA86AD654FE2CECC84055078` |

`reduced_motion_390x844_diff.png` is therefore all black; it is included as
proof that the difference image really is empty.

---

## 4. Interaction and progression checks

Captured against the same seeded Partner Mode save (Maria & Jose, Session 1
completed at 100 %, Session 2 available, Sessions 3–8 locked):

| Check | Result |
| --- | --- |
| Tapping available Story 2 opens “The Helpful Neighbors” intro | true |
| Session 2 intro shows “Session 2 of 8” | true |
| Tapping locked Story 3 shows “Story 3 is locked” | true |
| Lock dialog mentions the 80 % threshold | true |
| Lock dialog mentions that nothing is permanently blocked | true |
| Markers tappable through the animation overlay | true (widget test) |
| 1 → 2 travel plays once; markers still present mid-travel | true |
| Arrival toast “We made it!” | true |
| Arrival text “Story 2 is ready to explore.” | true |
| Markers after travel | 8 |
| Browser console/page errors | **0** (`browser_errors.json` = `[]`) |

Sessions 1–8, scoring, the 80 % threshold, learner records, Partner Mode,
persistence, offline operation and navigation were not modified by this pass.

---

## 5. Evidence files

All captures are genuine screenshots/recordings of `flutter build web --release`.
None were edited or composited.

### Stills and motion pairs

| File | Viewport | What it shows |
| --- | --- | --- |
| `map_320x568.png` / `_plus3s.png` | 320 × 568 @2x | Smallest phone, top of the map, 3.6 % motion |
| `map_320x568_scrolled.png` / `_plus3s.png` | 320 × 568 @2x | Platforms 7–8 reachable and animated, 4.248 % motion |
| `map_360x640.png` / `_plus3s.png` | 360 × 640 @2x | Small phone, 2.942 % motion |
| `map_360x640_scrolled.png` / `_plus3s.png` | 360 × 640 @2x | Lower platforms, 3.466 % motion |
| `map_390x844.png` / `_plus3s.png` | 390 × 844 @2x | Standard phone, whole map visible, 4.115 % motion |
| `map_430x932.png` / `_plus3s.png` | 430 × 932 @2x | Large phone, whole map visible, 4.246 % motion |
| `motion_diff_390x844.png` | crop | Amplified difference: river, palms, sky, critters and specks only; static architecture is black |
| `motion_stats.json` | — | Stage rectangles, marker centres, diffs and hashes for all viewports |
| `reduced_motion_390x844_a.png` / `_b.png` | 390 × 844 @2x | Two reduced-motion frames, byte-identical |
| `reduced_motion_390x844_diff.png` | crop | All-black difference image |
| `reduced_motion_stats.json` | — | Zero-change proof and matching SHA-256 hashes |

### Detail pairs

Each image is a labelled before/after crop from the same 390 × 844 pair:

- `detail_river_390x844.png` — travelling highlights stay inside the banks.
- `detail_sky_390x844.png` — drifting clouds, birds and sun halo.
- `detail_palm_left_390x844.png` — palm crown sway with static trunk and house.
- `detail_banana_left_390x844.png` — banana leaf sway.
- `detail_garden_390x844.png` — garden shrub rustle.

### Interactions and travel

- `map_session2_intro_390x844.png` — real tap on Story 2 opens its intro.
- `map_locked_story3_390x844.png` — real tap on Story 3 shows the lock dialog.
- `map_travel_390x844.png` — both readers mid-journey on the painted road.
- `map_arrival_390x844.png` — arrival sparkles and the toast.
- `map_travel_complete_390x844.png` — map settled with all eight markers.
- `interaction_checks.json`, `travel_checks.json` — machine-readable results.

### Recording

- `living_map_390x844.gif` — 80 frames, 390 × 692, 100 ms per frame, looping
  (the map area only, for easy viewing).
- `living_map_390x844.webm` — 96 frames at 12 fps, VP8.
- `recording_sample_frames.png` — four-panel contact sheet at 0.0 s, 3.3 s,
  6.6 s and 9.9 s of the recording.
- `recording_metadata.json` — 288 genuine CDP screencast frames over 7.947 s,
  resampled into the GIF/WebM above.

The recording is real screencast data, not a scripted reconstruction. Motion
was verified inside the files: sampled GIF frames differ by 32,000–51,000
pixels from frame 0, and sampled WebM frames differ by 24,000–30,000 pixels.

---

## 6. Automated checks

- `flutter analyze` — **No issues found!**
- `flutter test` — **361 passed**, including the 8 dedicated tests in
  `test/adventure_map_life_test.dart`:
  - every foliage crop is a transparent, undistorted PNG whose rectangle
    matches the artwork and whose pivot stays on the plant;
  - river silhouette and flow axis stay on the painting;
  - the ambient clock runs only while the map is active and never takes a tap;
  - it pauses when another route covers the map, then resumes;
  - it stays still under reduced motion;
  - it stays still when a `TickerMode` ancestor disables tickers;
  - it pauses while the app is in the background;
  - markers stay tappable above the animated overlay.
- `flutter build web --release` — succeeded; all evidence comes from that build.

---

## 7. How to reproduce

```powershell
# from the AppDev_v3 root
flutter build web --release
python -m http.server 8765 --bind 127.0.0.1 --directory build\web

# in another shell, with headless Chrome on port 9334
python review\living_map_evidence.py all
```

`review/living_map_evidence.py` seeds a real Partner Mode save through
`localStorage['flutter.qtales_save.raw']`, clicks the real Start button, and
then captures stills, scrolled stills, detail pairs, reduced-motion frames,
interactions, travel and the screencast. Individual phases are available as
`stills`, `reduced`, `interactions`, `travel` and `motion`.

Two environment details are baked into the driver because they affect capture
honesty:

- Flutter web's `shared_preferences` JSON-encodes values, so the save is
  written as `JSON.stringify(saveJsonText)`.
- Headless Chrome defaults to `prefers-reduced-motion: reduce`; normal captures
  explicitly emulate `no-preference`, and the reduced-motion phase sets
  `reduce`.

---

## 8. Open items

These are pre-existing client questions and were not touched by this pass:

- Session 4: hidden-tile reveal vs grid tracing.
- Session 4 SIMULATE: “Reread and select” wording.
- Session 8: “community display” vs “in town” wording.

The first is the only one that could be affected by animation if it were
approached as a timed reveal; this pass did not change any game-screen timing.
