# Adventure Map Final Polish - Quezon, Tagbina, Philippines

## Result

The Adventure Map now reads as a beautifully illustrated tropical Philippine
countryside in the style of Quezon, Tagbina, Surigao del Sur: a small
winding river born in a spring at the foot of the ridge, bright turquoise
water with grassy banks and reeds, a low wooden bridge where the road
reaches the water, paddies and palms along the banks, and the familiar
barangay houses and seven other destinations of the official journey.

All changes are procedural (`CustomPainter`) or widget styling. No new
dependencies, no external artwork, no changes to official content, Session
order, the 80% threshold, progression, Partner Mode, or save format.

## What changed

### 1. The river
- **Source:** a small mountain spring in a reed-ringed pond, tucked at the
  foot of the ridge line. The water used to begin with a rounded cap floating
  in the sky; it is now born from the pond, which reads as an intentional
  countryside spring.
- **Course:** enters from the spring, descends diagonally down the west
  countryside, and leaves through the southwest corner. It is deliberately
  kept west of the eight destinations; every marker has at least 26 px of
  clear water (measured, see tests).
- **Water styling:** deep teal edges, a mid turquoise band, a sunlit lit core
  gradient, a sandy bank lip, a soft grassy bank, bank rocks, reed clumps,
  waterline glints, and three shallow stepping stones near the lower bend
  (decor only, never confused with a bridge).
- **Animated light:** nine slow glints and three drifting beads of light
  travel down the channel. They are driven by the same clock as the drifting
  clouds and stop entirely under reduced motion.

### 2. Bridges
- Crossing points are **computed from the real path geometry**
  (`findRiverRoadCrossings`), sampled at both the road and the river, and
  clustered into crossings. Bridges are rotated to the road's direction at
  the point where it meets the water, and their size is capped so they never
  swamp the deck line.
- Currently one crossing exists (Session 1 to Session 2), and it always lands
  exactly where the road meets the water, on every viewport. If the layout
  changes in future, the bridge follows automatically.

### 3. Environment
- The low green hills, three hazed tropical ridges, coconut palms, banana
  plants, bamboo, paddies, barangay houses, nipa huts and warm dirt road are
  unchanged in spirit and remain in place; the river is composed with them.

### 4. Destination positions (reviewed, unchanged)
- The eight destinations remain in Session 1-8 order with the current
  journey-band layout, which is verified by tests: ordering, in-bounds,
  minimum 60 px separation at every size, comfortable river clearance, and
  no overlaps. No position was changed in this pass.

### 5. Markers (reviewed, unchanged in behaviour)
- Completed = gold state ring + banner + stars; unlocked = warm plinth +
  gold-ring highlight; locked = dimmed palette + padlock; current stop
  keeps its breathing glow. All remain readable against the water.

### 6. Header
- Softer two-tone paper gradient, gently softened shadow, wider radius, a
  quiet 2 px gold seam along the bottom edge (zero added height), the flag
  row letter-spaced, and the progress rail raised to 8 px. All existing
  information, avatars and Partner Mode display are preserved. Touch targets
  remain 42 px+ and all controls keep their existing routes.

### 7. Next Up card
- Stronger border (`borderStrong`), deeper royal blue button with a soft
  shadow, compact 74 px thumbnail, identical information and behaviour.

### 8. Bottom navigation
- A quiet gold seam along the top edge (matching the header seam and the
  golden trail), a brighter selected pill border, and slightly wider label
  letter spacing. The bar remains visually distinct, above the fold, respects
  safe areas, and keeps 62 px of touch height.

### 9. Avatar travel
- Preserved exactly. The travel overlay still follows the golden trail
  through the new river/bridge area. Reopening the map does not replay a
  seen unlock. Verified by tests and by 09_travel_unlock_1_to_2_render.png.

### 10. Performance and offline
- The map stays fully procedural; no assets were added or removed. The new
  river and shimmer cost a few dozen draw calls inside an existing
  RepaintBoundary. The panel continues to pass the build-cost performance
  test.

## Validation

| Check | Result |
| --- | --- |
| `flutter analyze` | No issues found |
| `flutter test test/adventure_map_final_polish_test.dart` | 3 of 3 passed |
| `flutter test test/adventure_map_travel_test.dart` | 8 of 8 passed |
| `flutter test test/hub_screens_test.dart --plain-name "adventure map renders"` | 1 of 1 passed |
| `flutter test test/accessibility_test.dart` | 9 of 9 passed |
| `flutter test test/performance_test.dart` | 6 of 6 passed |

The new test file covers the river staying clear of every destination,
bridges crossing the trail on the water within map bounds and clear of every
marker, and bridge decks following the road's orientation. The full map test
suite (ordering, separation, travel, short-phone layout, reduced motion)
also passes unchanged.

## Evidence (genuine captures)

Browser captures were taken on 13 November 2026 with Google Chrome
156.0.8078.48 on Windows via Playwright against
`flutter build web --release`, served from `build/web` on
`http://localhost:8765/`. Viewports are CSS pixels at scale factor 1 (or 2x
where marked). Progress was injected through the app's normal browser save
key with two sessions completed and Session 3 unlocked; every capture is a
genuine browser render of the real app.

| File | Shows |
| --- | --- |
| `01_full_map_1440x900.png` | Full Adventure Map in a wide browser: entire route, river, bridge, side Next Up card |
| `06_browser_1200x800.png` | Wide browser: map and side card, all eight destinations visible |
| `02_phone_390x844_full.png` | Standard phone: header, whole map, destinations and Next Up card together |
| `07_river_bridge_detail@2x.png` | 2x detail: header, destinations, spring pond, bridge, water and banks |
| `05_phone_430x932_full.png` | Larger phone: whole map and card |
| `03_phone_360x640_top.png` | Small phone: compact canvas, all eight destinations above the bottom nav |
| `04_phone_360x640_scrolled.png` | Small phone scrolled: lower stops and the Next Up card, nothing overlapped |
| `08_phone_360x640_top@2x.png` | Small phone at 2x: header, river, bridge, all eight destinations |
| `09_travel_unlock_1_to_2_render.png` | Flutter render (not a browser capture): a genuine frame of the preserved avatar travel animation with the new river |

No screenshot in this folder was drawn or edited by hand.

## How to verify manually

1. `flutter build web --release`
2. From `build/web`: `python -m http.server 8765`
3. Open `http://localhost:8765/` in Chrome. Press Play and finish reader
   setup (or keep existing progress).
4. Check the river: it begins in the pond at the ridge foot, descends
   westward, passes under the bridge on the Session 1 to Session 2 road, and
   exits the southwest corner. Check the destinations in Session 1-8 order.
5. Test device frames 360x640, 390x844, 430x932, 1200x800, 1440x900 in
   Chrome DevTools device mode. All eight destinations must remain readable.
6. On the 360x640 frame, confirm all eight destinations are visible above
   the bottom navigation and the Next Up card can be scrolled to without
   covering a lower destination.
7. Stop the local server when done.

## Checkpoints and process

- **A verified pre-change checkpoint was created before any modification:**
  `review/checkpoints/PRE_ADVENTURE_MAP_FINAL_POLISH_20261113-115556.zip`
  (165 entries, source tree only). This corrects the process gap from the
  previous task.
- **A post-change checkpoint was created after validation:**
  `review/checkpoints/POST_ADVENTURE_MAP_FINAL_POLISH_20261113-125239.zip`
  (166 entries; the extra entry is the new river test).
- The temporary browser capture script was removed after capture; all
  screenshots in this folder are from the final build.

## Not claimed

- No APK was built and no physical Android/iOS device testing was performed.
  Evidence is Flutter tests plus desktop Chrome responsive testing.
- The Session 4 and Session 8 client confirmations from earlier work remain
  open and untouched in this task.
- The river does not represent any named river and makes no claim to real
  geography; it is an illustrated backdrop for the story.
