# Q-Tales Welcome Screen Redesign

Reference: `Screenshot 2026-11-09 133723.png` (supplied by the client).
Checkpoint before the change:
`review/checkpoints/PRE_WELCOME_REDESIGN_20261114-144926.zip`.

## What was built

The front page is now a full-bleed illustrated tropical countryside with the
Q-Tales lockup, the reading tagline and one golden Start action:

- **Logo lockup** — painted as a sticker in `_LogoPainter`: an open book emblem
  (cream pages, gold cover, sparkles) above a chunky `Q` in gold and `-Tales`
  in ice blue, each with a navy outer outline, a white keyline and a drop
  shadow. The lockup is measured and scaled to 86% of its column, so it never
  clips on a narrow phone.
- **Tagline** — `Read • Explore • Understand` in Baloo2, navy, with a soft
  white halo so it stays readable over sky and clouds.
- **Landscape** — one `CustomPainter`, layered back to front: sky gradient,
  warm light, drifting clouds, three green mountain ridges, sunlit field
  strips, the village, the winding river, palms/banana plants/round trees,
  riverbank reeds, rocks and flowers, then foreground foliage.
- **River** — an S-curved channel that widens toward the Start button, with a
  clipped rim shadow, reflected greenery, ripples and an island.
- **Start** — full-width-in-column golden pill (`min(w * 0.82, 340)`), warm
  gradient, dark navy label, gloss, drop shadow and a press animation.
- **Set Up Readers** — kept as a compact secondary pill. It was in the existing
  flow and its route (`/pair`) is the same; removing it would have dropped the
  only direct learner-setup entry from the front page.

Navigation is unchanged: Start goes to `/stories` when readers are configured
and to `/pair` otherwise.

The old mascot, the secondary "Play" branding and the storybook background are
gone from this screen only. No other screen, learner record, session, game or
progress behaviour was touched.

## Responsiveness

Layout is built from the available height:

- logo width is capped by both screen width (86–92%) and height (0.62 × h);
- short screens (< 680 px) tighten the top/bottom margins and button height;
- the Start button is capped at 340 px wide and centred;
- the scene is painted in proportions, not stretched: tree and village sizes
  scale with height, the river follows the same curve at every size.

## Screenshots (real browser captures)

Captured from `flutter build web --release` in Chrome headless. Because Chrome
enforces a 500 px minimum window width, the app was rendered inside a
390/320/430-px iframe (so the app itself received the true viewport) and the
frame was cropped to that size.

| File | Viewport |
| --- | --- |
| `welcome_320x568.png` | small phone |
| `welcome_390x844.png` | standard phone |
| `welcome_430x932.png` | large phone |

All three show the complete lockup, tagline, village, river and Start button
with no clipping and no overflow.

## Verification

- `flutter analyze` — **No issues found.**
- Welcome-related tests — `play_mode_test`, `visual_round_test`,
  `hub_screens_test`, `settings_flow_test`, `responsive_test`,
  `accessibility_test` — **all pass**.
- Full suite — **350 passing, 3 failing**. The failures are the three that
  already existed before this change and are unrelated to the welcome screen:
  the timing-sensitive Reading Hunt/Build Story practice tests (they pass with
  the machine idle), the 0.4 px bottom-nav overflow at 360 px, and the stale
  `visual_surfaces_test` that expects an item below a lazy ListView's viewport.

## Test updates

The primary action is now labelled `Start`, and the wordmark is painted rather
than a `Text` widget. Four assertions were updated accordingly, without
removing coverage:

- `play_mode_test`, `visual_round_test`, `hub_screens_test` — expect and tap
  `Start` instead of `Play`;
- `visual_round_test`, `responsive_test` — assert the wordmark through its
  image semantics (`Semantics(label: 'Q-Tales')`);
- `accessibility_test` — reads the text scaler from the tagline element.

## Known limits

The scene is drawn with Flutter primitives: it is fully offline, resolution
independent and asset-free, but it is a stylised vector rendition rather than
hand-painted art. The closest remaining gaps to the reference are the density
of the village and the painterly texture of the foliage. If hand-drawn art is
commissioned later, the painter can be replaced with a set of layered images
without touching the layout or navigation.
