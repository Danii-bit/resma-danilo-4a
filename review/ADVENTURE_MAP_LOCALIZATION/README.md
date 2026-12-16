# Adventure Map Localization and Destination Layout

## Result

The Adventure Map now reads as a warm, rural Quezon barangay in Tagbina,
Surigao del Sur instead of a cold or alpine landscape.

- Low green hills and small tropical ridges replace snow, ice and alpine peaks.
- Coconut palms, banana plants, bamboo, rice paddies and lush ground cover fill
  the foreground and sides of the route.
- Rural barangay houses, nipa huts and small farm details sit among the fields.
- The trail is a warm dirt road, drawn with one consistent width and a
  continuous curve through all eight destinations.
- The sky is a soft tropical daytime blue with slow-moving clouds and a warm
  low sun.
- No snow, glaciers, pine forest, desert or oversized mountain range remains.

All eight official destinations are visible and remain in Session 1-8 order.
The route starts at Session 1 and ends at Session 8. It uses a Catmull-Rom
style spline rather than independent per-segment kinks, so the road keeps one
continuous direction through each marker.

## Layout

The authored session positions are stored as shares of a safe journey band.
They are not raw screen fractions, so the four rows do not collapse into each
other when the map is short.

| Session | x (share of width) | y (share of journey band) |
| --- | --- | --- |
| 1 | 0.20 | 0.00 |
| 2 | 0.72 | 0.07 |
| 3 | 0.30 | 0.32 |
| 4 | 0.80 | 0.39 |
| 5 | 0.18 | 0.64 |
| 6 | 0.68 | 0.71 |
| 7 | 0.30 | 0.97 |
| 8 | 0.78 | 1.00 |

The journey band starts at 23.5% of the map height. Its lower edge depends on
the layout:

- 78% on a compact scrolling canvas below 680 px (small phones);
- 66% on a 680-719 px overlay map;
- 70% on a taller overlay map;
- 82% on a map at least 900 px wide, where the Next Up card sits beside the map.

At the smallest tested map canvas (360 x 560) every marker is inside the safe
area, no two markers are closer than 60 px, and the road stays at least 36 px
away from unrelated markers. These limits are enforced by tests rather than
checked by eye only.

## Responsive behaviour

- **360 x 640 phone:** the map is a 560 px-high scrolling canvas. All eight
  stops are visible above the bottom navigation before scrolling. The Next Up
  card flows below the map, so it cannot cover a lower stop; scrolling reveals
  the card and the lower foreground.
- **390 x 844 and 430 x 932 phones:** the whole map, all eight markers and the
  Next Up card are visible together. The card sits on the lower foreground,
  below Session 8.
- **1200 x 800 and 1440 x 900 browsers:** the Next Up card moves into a side
  column, and the full route remains visible in the map column.
- Practice and non-authored stories still use their own `mapPosition`, clamped
  to the map, rather than the official session layout.

## Preserved behaviour

- Official Sessions 1-8 content, mechanics, clues, scoring and results are
  unchanged.
- The 80% completion threshold, unlocking order, learner progress and Partner
  Mode attribution are unchanged.
- Story 9 practice mapping and Practice Mode isolation are unchanged.
- Tapping a destination still opens its story intro; locked destinations still
  explain that an earlier session must be finished.
- The one-time avatar travel animation still runs only for a genuine new
  unlock. Reopening the map does not replay a travel already seen.
- Reduced-motion handling, marker semantics and the offline-first procedural
  artwork are unchanged.
- The map remains fully procedural (`CustomPainter`); no online artwork or new
  runtime asset is required.

## Evidence

All screenshots in this folder are genuine captures. None were drawn,
composited or edited by hand.

### Chrome browser captures

Captured on 13 November 2026 with Google Chrome 156.0.8078.48 on Windows,
using Playwright (system Chrome channel, headless) against
`flutter build web --release`, served from `build/web` on
`http://localhost:8765/`. The viewport is in CSS pixels and the device scale
factor is 1, so each PNG is the exact viewport size. Progress was seeded
through the app's normal browser save key, `flutter.qtales_save.raw`, with two
sessions completed and Session 3 unlocked.

| File | Viewport | What it shows |
| --- | --- | --- |
| `browser_390x844_full_map.png` | 390 x 844 | Full phone map, all eight stops and the Next Up card |
| `browser_430x932_full_map.png` | 430 x 932 | Larger phone, full map and card |
| `browser_360x640_top.png` | 360 x 640 | Small phone, compact canvas, all eight stops above the bottom nav |
| `browser_360x640_scrolled.png` | 360 x 640 | Scrolled to the Next Up card, lower stops still visible |
| `browser_1200x800.png` | 1200 x 800 | Responsive browser layout with the card beside the map |
| `browser_1440x900_full_map.png` | 1440 x 900 | Wide browser, entire route and side card |

### Flutter render captures

These two captures are supplementary, not browser captures:

| File | Render | Why it is included |
| --- | --- | --- |
| `render_full_map_360x560.png` | 720 x 1120 at 2x | Entire map at the minimum compact canvas height, without header or card |
| `render_travel_unlock_1_to_2.png` | 780 x 1376 at 2x | A genuine frame from the one-time travel animation between Sessions 1 and 2 |

The browser set is the required visual evidence. The render captures make the
compact canvas and the transient travel frame easy to inspect at high
resolution.

Earlier browser captures showed a grey wash over the lower map. The only
full-canvas translucent layer in that band was the map vignette. It was
softened from a 15% shade beginning at 55% to an 8% shade beginning at 72%,
the web build was rebuilt, and the final Chrome captures above are clean. No
DOM overlay was involved; `elementsFromPoint` at the affected area returned
only the Flutter view, body and html elements.

## Validation

| Check | Result |
| --- | --- |
| `flutter analyze` | No issues found |
| `flutter test test/adventure_map_travel_test.dart` | 8 of 8 passed |
| `flutter test test/hub_screens_test.dart --plain-name "adventure map renders"` | 1 of 1 passed |
| `flutter test test/accessibility_test.dart` | 9 of 9 passed |
| `flutter test test/performance_test.dart` | 6 of 6 passed |

The travel test file covers persistence of seen travels, the one-time travel
animation, Partner Mode avatars, reduced motion, marker ordering and bounds,
minimum separation, road clearance, reopening the map without replay, and the
short-phone scroll layout.

## Manual browser check

1. Build and serve the release web app:
   - `flutter build web --release`
   - from `build/web`: `python -m http.server 8765`
2. Open `http://localhost:8765/` in Chrome.
3. Press Play and finish reader setup.
4. Check the map at 360 x 640, 390 x 844, 430 x 932, 1200 x 800 and
   1440 x 900 with Chrome DevTools device mode.
5. Confirm all eight destinations are visible in order and none is hidden by
   the Next Up card.
6. Finish a session and return to the map to see the one-time travel animation.
   Leave and reopen the map and confirm it does not replay.
7. Stop the local server when finished.

The local server used for these captures was stopped after capture.

## Checkpoint note

The intended pre-change checkpoint was not created. The initial archive command
pointed at `review` while also writing its output inside `review`, and it
produced no file. A filesystem search confirms that no pre-change Adventure Map
checkpoint exists. This is a process gap and is recorded here rather than
hidden or reconstructed after the fact.

A post-change source checkpoint was created at:

`review/checkpoints/POST_ADVENTURE_MAP_LOCALIZATION_20261113-111713.zip`

It contains `lib`, `test`, `assets`, `web`, `pubspec.yaml`, `pubspec.lock`,
`analysis_options.yaml`, `README.md`, `RELEASE_CHECKLIST.md`,
`ASSET_CREDITS.md` and `serve_web.cmd`. Build output and the `review` tree are
excluded.

## Not claimed

- No APK was built for this change.
- No physical Android or iOS device testing was performed. Visual evidence is
  from Flutter widget/render tests plus desktop Chrome responsive testing.
- The client confirmations still pending from earlier work are unchanged:
  Session 4 hidden-tile reveal versus grid tracing, the Session 4 SIMULATE
  "Reread and select" flow, and the Session 8 "community display" versus "in
  town" wording. They were not changed in this task.
