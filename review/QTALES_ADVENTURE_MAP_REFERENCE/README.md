# Q-Tales Adventure Map — Reference Implementation Evidence

This folder records the final Adventure Map implementation and the browser
evidence captured on **17 November 2026** from the release web build.

The map is the supplied Philippine countryside artwork used exactly as
delivered. All interactive and progress elements are real Flutter widgets drawn
above it; none of the markers, locks, avatars, toast messages or highlights are
baked into the picture.

---

## 1. Reference artwork authenticity

| Property | Value |
| --- | --- |
| File | `assets/map/countryside_adventure_map.png` |
| Supplied original | `…/Downloads/Sunny Philippine Countryside Adventure Map.png` |
| Size | 941 × 1672 px (portrait) |
| Bytes | 2,854,531 |
| SHA-256 | `CCE200764EB2C7177190FE686D14856D2B67CDF14B6D3331F1E97B7C96431145` |

The bundled asset and the supplied image are byte-identical (same hash shown
above). The app renders this one image at a fixed `941 / 1672` aspect ratio and
never stretches or crops it on phones.

The artwork already contains the scenery the brief asks for: mountains and
palms, the continuous winding dirt road, the river down the left side, the
wooden bridge, Filipino houses, the chapel, the school with the Philippine flag,
gardens and tropical vegetation.

A blurred copy of the same scene
(`assets/map/countryside_adventure_map_ambient.jpg`) fills the page margins so the
portrait map sits inside the landscape instead of on a flat colour.

---

## 2. Flutter overlays

Everything below is real Flutter UI layered over the image, in
`lib/ui/adventure_map_view.dart` and `lib/screens/story_list_screen.dart`:

- Eight large circular destination markers in the two alternating columns.
- Locked, available, completed and current states per official session.
- Green completion disc with tick and best score (e.g. **100%** on Session 1).
- Gold pulsing ring and chevron on the current destination.
- Learner avatars (one or both in Partner Mode) standing on the current
  platform, drawn with the app's `AvatarPainter`.
- One-time travel animation along the painted road for a newly unlocked
  destination, with both readers shown in Partner Mode.
- Arrival celebration: sparkles and the “We made it!” / “Story 2 is ready to
  explore.” toast.
- Per-story lock dialog explaining the 80% rule.
- Progress line (“1 of 8 stories”), header with both reader portraits, the
  Next Up card and the fixed Home / Library / Games / Profile bottom navigation.
- Destination taps open the existing Session intro; all eight sessions,
  scoring, 80% threshold, learner records, Partner Mode, persistence and
  offline operation are unchanged.

On phones the map keeps the full artwork width and the page scrolls when the
screen is shorter than the artwork needs; the map height is
`max(560, availableHeight)`, so lower platforms are reachable instead of being
clipped. On screens ≥ 900 px wide the map and the Next Up card sit side by side.

### Marker calibration

Marker anchors are normalised to the artwork and were checked against the warm
platform discs in the source image. Measured pixel centres and the coordinates
used by the app:

| Session | Column | Normalised | Measured pixel centre |
| --- | --- | --- | --- |
| 1 | left | 0.217, 0.236 | 203.6, 395.0 |
| 2 | right | 0.774, 0.252 | 727.9, 420.7 |
| 3 | left | 0.264, 0.412 | 247.4, 689.0 |
| 4 | right | 0.731, 0.434 | 687.5, 725.3 |
| 5 | left | 0.243, 0.619 | 229.1, 1034.9 |
| 6 | right | 0.743, 0.633 | 698.6, 1058.9 |
| 7 | left | 0.266, 0.819 | 250.0, 1370.2 |
| 8 | right | 0.740, 0.827 | 695.1, 1381.5 |

All eight markers stay inside the painted platforms and remain separated at
every tested viewport.

### Avatar travel path

The journey spline is not a straight line between platform centres. The road
centreline was traced from the artwork itself:

1. Build a warm-dirt colour mask (red-dominant, low blue) over the 941 × 1672
   image.
2. Run a centre-weighted A* search between consecutive platform centres, with
   a distance transform that makes mid-road pixels much cheaper than road edges.
3. Resample the path and store it as `_roadWaypoints` in normalised artwork
   space.

Validating the exact committed waypoints with the app's Catmull-Rom formula
(tension 0.86, 48 samples/segment) against the artwork mask gives:

| Leg | Spline samples | On the painted road | Longest off-road run |
| --- | --- | --- | --- |
| 1 → 2 (over the bridge) | 577 | 97.2% | 4 samples (~8 px) |
| 2 → 3 | 625 | 99.0% | 6 samples (~12 px) |
| 3 → 4 | 481 | 99.2% | 4 samples (~8 px) |
| 4 → 5 | 673 | 99.6% | 3 samples (~6 px) |
| 5 → 6 | 529 | 100.0% | 0 |
| 6 → 7 | 673 | 100.0% | 0 |
| 7 → 8 | 481 | 100.0% | 0 |

The only short off-road runs occur where the road leaves a platform disc, so
the readers visibly walk the painted dirt road and cross the wooden bridge
instead of cutting across fields.

---

## 3. Browser screenshots (release web build)

Captured in headless Chrome against `flutter build web --release`, seeded with a
real save containing Sessions 1–8, MariaAlexandria Villanueva & Jose in Partner
Mode, Session 1 completed at 100%, Session 2 available and Sessions 3–8 locked.

| File | Viewport | What it shows |
| --- | --- | --- |
| `map_390x844.png` | 390 × 844 @2x | Full map: all eight platforms, river, bridge, road, completed/available/locked markers, current highlight, both avatars |
| `map_360x640.png` | 360 × 640 @2x | Small phone, top of the scrollable map |
| `map_360x640_scrolled.png` | 360 × 640 @2x | Scrolled to platforms 7–8; Next Up card appears; header and bottom nav stay fixed |
| `map_320x568.png` | 320 × 568 @2x | Smallest tested phone, uncompressed artwork width, no horizontal overflow |
| `map_320x568_scrolled.png` | 320 × 568 @2x | Lowest platforms reachable by scrolling on the smallest screen |
| `map_430x932.png` | 430 × 932 @2x | Large phone, full unclipped map |
| `map_1280x900.png` | 1280 × 900 @1x | Wide layout: map plus side “Next Up — The Helpful Neighbors” card |
| `map_travel_390x844.png` | 390 × 844 @2x | Both readers mid-journey on the dirt road at the wooden bridge (1 → 2 travel) |
| `map_arrival_390x844.png` | 390 × 844 @2x | Arrival sparkles and “We made it! Story 2 is ready to explore.” |
| `map_locked_dialog_390x844.png` | 390 × 844 @2x | Real tap on locked Story 3: “Story 3 is locked” + 80% explanation |
| `map_available_navigation_390x844.png` | 390 × 844 @2x | Real tap on Story 2: opens the existing Session 2 intro (“The Helpful Neighbors”) |

All captures were taken from the running build. No screenshot was edited or
composited.

### Interaction checks performed

- Tapped the actual locked marker (Story 3) on the canvas → lock dialog shown.
- Tapped the available marker (Story 2) → Session 2 intro opened.
- Loaded a save with `seen_map_travels` empty → the 1 → 2 travel played once,
  both readers followed the road over the bridge, the arrival toast appeared,
  and the save then contained `1->2` in `seen_map_travels` (no replay).
- No `overflow`, `exception` or page errors were logged by Chrome during any
  capture.
- Header, progress line and bottom navigation remained visible while the map
  scrolled on the 320 px and 360 px phones.

---

## 4. Automated checks

Run from the project root after the final road-path change:

- `dart format lib/ui/adventure_map_view.dart` — clean.
- `flutter analyze` — **No issues found!**
- `flutter test test/adventure_map_final_polish_test.dart test/adventure_map_travel_test.dart`
  — **11/11 passed**, covering:
  - river clearance from every marker and bridge placement/orientation;
  - marker ordering, separation and in-bounds geometry;
  - one-time travel, persistence of `seen_map_travels`, legacy saves not
    replaying, Partner Mode moving both avatars and reduced-motion safety;
  - short-phone scrolling instead of covering lower stops.
- `flutter build web --release` — succeeded; these screenshots come from that
  build.

Pre-change checkpoint for the road-path edit:
`review/checkpoints/PRE_ROAD_PATH_TRACING_20261117-141428.zip` (173 entries).
Post-change checkpoint (includes this folder):
`review/checkpoints/POST_ADVENTURE_MAP_REFERENCE_20261117-143936.zip` (185 entries).

---

## 5. Limitations and open questions

- No APK was built and no physical Android device was tested. The browser
  evidence is the release web build; platform storage behaviour is covered by
  the existing save/restore tests.
- Browser screenshots were seeded through
  `localStorage['flutter.qtales_save.raw']` with a valid app save so the
  evidence shows the intended Partner Mode progress state rather than a blank
  first-run map.
- Existing client questions are still open and do not affect this map:
  Session 4 hidden-tile reveal vs grid tracing; Session 4 SIMULATE
  “Reread and select” wording; Session 8 “community display” vs “in town”.

---

## 6. Files touched for this evidence pass

- `lib/ui/adventure_map_view.dart` — `_roadWaypoints` replaced with the traced
  road centreline; documentation comment updated. No other behaviour changed.
- `review/QTALES_ADVENTURE_MAP_REFERENCE/` — this report and the screenshots
  listed above.

Temporary probe images, road-mask debug renders and travel-frame bursts used
during inspection were deleted; only the evidence files remain.
