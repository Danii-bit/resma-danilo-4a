# Avatar Rendering Audit (Phase 1)

**Project:** Q-Tales — `AppDev_v3` (Flutter)
**Date:** 2026-10-21
**Scope:** Audit the current avatar model, rendering, editor, persistence and animation before any visual change.
**Rules honoured:** AppDev_v2 is read-only (not opened for writing); no educational logic, stories, scoring, progression, rewards, offline behaviour or the READ → ACTIVITIES → GAME → RESULT flow is changed by this audit.

---

## 1. Executive summary

Q-Tales already has the *right data architecture* for avatar customization: a small, stable `Avatar` record (skin, hair style, hair colour, outfit, accessory) is persisted with the player and with every learner record. The weakness is entirely in **presentation**:

- Every avatar is drawn by one 147-line `CustomPainter` using flat ovals, rounded rectangles, arcs and circles.
- It has no neck, shoulders, arms, ears, eyebrows, nose, mouth, iris, highlights, fabric shapes, lighting or material variation.
- The only facial features are two 2 px dots. There is no expression, blink or idle animation.
- The editor shows a single 132 px static preview and raw option IDs (`s3`, `braids`, `c5`) as chips.
- There are **no avatar image or 3D assets** in the project; all avatar art is code-drawn. Total bundled assets are 1.65 MB (fonts, stories and one WAV), none of it avatar art.

The rendering technique is not the hard limit. Flutter's `CustomPainter` supports paths, gradients, clipping, transforms and layered painting well enough for a polished 2.5D storybook look. The limit is the **art system**: primitive geometry, no shading, no layering discipline and no animation.

**Verdict:** replace the primitive painter with a designed, modular 2.5D layered avatar renderer (original art, no new runtime dependency), keep the existing persisted IDs and educational flows, and add a modern visual editor with a live preview. A true 3D pipeline remains a later, asset-dependent option (see `AVATAR_RENDERING_TECHNOLOGY_REVIEW.md`).

---

## 2. Current implementation map

| Concern | Where it lives | Current state |
|---|---|---|
| Avatar data model | `lib/models/app_models.dart:1-56` | `gender`, `skin`, `hairStyle`, `hairColor`, `outfit`, `accessory` — all short stable strings. JSON keys `skin`, `hair_style`, `hair_color`, `outfit`, `accessory`. Missing keys fall back to defaults (`s3`, `short`, `h2`, `c1`, `none`). |
| Player persistence | `lib/models/app_models.dart:57-95` (`PlayerProfile`); `lib/state/learning_state.dart:598-680` (`toDict` / `fromDict`) | Avatar is serialized inside `player_1` / `player_2` and inside `students.list[]`. Versioned save (`version: 3`). |
| Learner separation | `lib/state/learning_state.dart:228-279` | Each `StudentRecord` owns its own `Avatar`; `setStudentAvatar()` updates the learner and mirrors the linked setup slot. Good foundation. |
| Avatar rendering | `lib/ui/avatar_painter.dart:10-135` | One painter. Uses flat fills only. Head is one oval; body one rounded rectangle; hair is 1–4 arcs/rectangles/circles; eyes are two circles; accessories are circles/arcs. |
| Avatar widget | `lib/ui/avatar_painter.dart:137-147` | `AvatarView` is a stateless `CustomPaint`, fixed square `size` (default 72), no animation, no background, no semantics of its own. |
| Editor | `lib/screens/avatar_screen.dart:15-117` | ListView; 132 px static preview; raw-ID `ChoiceChip`s; five option rows; save happens only when the flow button is pressed. |
| Setup flow | `lib/screens/avatar_screen.dart:82-93` | Reader 1 → `Next Reader` → reader 2 → `Finish Setup`; then `confirmPair()` and `/stories`. |
| Avatar surfaces | `lib/screens/welcome_screen.dart:55-57` (72 px), `lib/screens/profile_screen.dart:25` (56 px), `lib/screens/how_to_play_screen.dart:30` (64 px), `lib/ui/adventure_map_view.dart:383-397` (scale 0.5 inside map markers) | Same painter everywhere; no adaptation to size, background contrast or animation. |
| Option catalog | `lib/screens/avatar_screen.dart:24-28`, `lib/ui/avatar_painter.dart:16-38` | Five skins, five hair styles, six hair colours, six outfits (colours only), five accessories. IDs duplicated between UI and painter; no labels, swatches or compatibility rules. |
| State management | `ChangeNotifier` `LearningState` (`lib/state/learning_state.dart`) | Simple, working; avatar edits call `setPlayer` / `setStudentAvatar` and queue a persistence write after 350 ms. |
| Animation infrastructure | `lib/ui/reward_hero.dart:17-46`; `lib/ui/adventure_map_view.dart:39-66` | Only two animations exist: a one-shot reward burst and the map's ~12 fps marker glow. Both honour `MediaQuery.disableAnimations`. Avatars do not animate at all. |
| Backgrounds / depth | `lib/ui/storybook_background.dart:1-91`; `lib/ui/illustration_view.dart:1-190`; `lib/ui/adventure_map_view.dart:161-263` | Static painted scenes with sky gradient, hills, trees and a map terrain. Some depth via layered shapes, but no parallax and no consistent light model with the avatars. |
| Performance instrumentation | `lib/ui/perf_overlay.dart:1-45`; `lib/services/diagnostics_service.dart`; `test/performance_test.dart:12-16` | In-app frame-time overlay and host-measured regression guards exist. No avatar-specific benchmark. |
| Tests | `test/` (75 tests at baseline) | Avatar data is covered indirectly by save/migration and learner tests (`test/save_migration_test.dart:102-123`). There are **no renderer, editor, animation or fallback tests** for avatars. |
| Dependencies | `pubspec.yaml:30-42` | Flutter, cupertino_icons, path_provider, shared_preferences, audioplayers, flutter_tts. **No 3D, skeletal-animation or rendering package.** |
| Android constraints | `android/app/build.gradle.kts:22-28`; Flutter 3.41.8 default `FlutterExtension.kt:26` | `minSdk = flutter.minSdkVersion` → **24**. `targetSdk` = Flutter default. Java 17. |
| Art assets | `assets/` | Two OFL fonts, story JSON, one ambient WAV. **No avatars, no textures, no GLB/VRM.** |

Baseline toolchain: **Flutter 3.41.8 stable / Dart 3.11.5**, Windows host.

---

## 3. What the avatars actually look like

Existing acceptance captures (unchanged, pre-enhancement):

- `review/screenshots/04a_avatar_reader1_default.png` — default setup avatar.
- `review/screenshots/04b_avatar_reader1_styled.png` — reader 1 with `s4`, `braids`, `h3`, `c5`, `star_pin`.
- `review/screenshots/05_avatar_reader2.png` — reader 2 with `s3`, `spiky`, `h2`, `c2`, `cap`.

Observed problems (from the actual captures):

1. The character reads as a **symbol**, not a person: an egg-shaped head over a rounded rectangular torso.
2. Eyes are two dark dots with no sclera, iris, highlights, lids, lashes or brows.
3. There is no nose, mouth, ears or neck visible in normal use.
4. Braids are two small circles at jaw height. The "cap" is a purple band with a floating purple slab; in reader 2 it reads like a crown rather than a cap.
5. The outfit is a single coloured shape with a lighter dot at the collar. There are no sleeves, seams, folds or pockets.
6. All fills are flat; only a translucent ground oval hints at lighting. There is no facial or hair shading, rim light, ambient occlusion or cast shadow.
7. The 132 px editor preview is static, and the only description is the raw ID string `boy • s4 • braids • c5 • star_pin`.
8. Profile cards repeat raw IDs (`s2 • spiky • cap`) instead of human names.

The scene art around the avatars (layered hills, warm cream/teal palette, painted map) is noticeably richer than the avatars, so the avatars break the art direction rather than anchor it.

---

## 4. Root-cause classification

| Cause | Evidence | Severity |
|---|---|---|
| **Flat or geometrically simplistic artwork** | Body is one `RRect` (`avatar_painter.dart:54-57`); head is one `drawOval` (`:63-66`); no limbs, neck, hands or garment silhouette. | High |
| **Insufficient facial detail** | Two 2 px circles for eyes (`:97-100`); no brows, nose, mouth, ears, iris or highlights. | High |
| **Inconsistent proportions** | Head height is 34% of the canvas while the body starts at 57% (collar) / 74% (body centre) — there is no neck transition; hair arcs are not derived from the skull shape. | High |
| **Poorly layered hair, face, clothing and accessories** | Hair is painted *after* the head as a single mass (`:68-95`); long hair is two rectangles in front of the shoulders (`:72-74`); cap band sits above the hair with no occlusion (`:104-107`); no front/back hair separation. | High |
| **Missing lighting and material definition** | Flat `Paint()..color` everywhere except one ground shadow (`:50-52`); no gradients, highlights, rim light, fabric shading or hair sheen. | High |
| **No expressive idle animation** | `AvatarView` is stateless (`:137-147`); no controller anywhere for the avatar; map marker glow is unrelated (`adventure_map_view.dart:39-66`). | High |
| **Weak silhouette and clothing design** | Six outfits differ only by fill colour; no garment construction, sleeves, collars or pockets. | High |
| **Inconsistent art direction** | Painted scenes use layered, warm, illustrated depth (`storybook_background.dart`, `illustration_view.dart`); avatars use primitives with a different visual language. | Medium |
| **Rendering technique limitation (as used)** | The painter uses only circles/ovals/arcs/rects; no paths, Bézier silhouettes, gradients, clipping or transforms. The technique itself is capable of much more. | Medium |
| **Editor UX does not communicate customization** | Raw IDs, no visual option previews, single static preview, no names (`avatar_screen.dart:69-115`). | Medium |
| **State reset risk in editor** | `didChangeDependencies()` re-reads the player and overwrites local selections on any inherited-widget change (`avatar_screen.dart:31-44`). | Low/Medium |
| **Changes lost when leaving early** | Only `_save()` on the flow button persists (`avatar_screen.dart:55-62, 82-93`). | Low |

**Not a cause:** persistence, learner separation or option storage. Those are sound and should be preserved unchanged.

---

## 5. Constraints the solution must respect

- **Flutter 3.41.8 / Dart 3.11.5** — do not introduce a package that requires a newer SDK (this rules out current `flutter_scene` 0.24.x and `flutter_vrm`, both requiring Flutter ≥ 3.47; see Phase 2 review).
- **Android minSdk 24**, portrait-first, offline-first; no cloud or paid service.
- **Web build is part of the acceptance workflow** (`flutter build web` + Chrome), so the solution must render identically on CanvasKit/Skwasm and Android.
- **Existing saved profiles must keep working.** IDs `s1..s5`, `short/spiky/long/braids/curly`, `h1..h6`, `c1..c6`, `none/cap/star_pin/glasses/bow` are part of the save format. Unknown IDs must fall back safely.
- **Reduced motion** must be honoured (`MediaQuery.disableAnimations`), as the map and reward animations already do.
- **No blocking animation**; avatar animation must live behind a repaint boundary and never gate taps or reading.
- **AppDev_v2 untouched.**
- **No release APK** without explicit approval and a release-keystore decision.

---

## 6. Opportunity: what a better avatar system can reuse

- The `Avatar` model and save format are sufficient to express **thousands of combinations** (5 skins × 5 hairstyles × 6 hair colours × 6 outfits × 5 accessories = 4,500 combinations) with zero assets and zero server dependency.
- `CustomPainter` can draw Bézier silhouettes, gradients, clip paths, layered hair/fringe locks, soft ambient shading, eye highlights, fabric folds and rim light — all at vector crispness with a tiny memory footprint.
- A `StatefulWidget` wrapper can drive **breathing and blinking** with a single controller, disabling motion for reduced-motion users and for static list surfaces.
- A typed catalog can remove duplicated IDs, provide human-readable labels, selected states and accessible semantics.
- The editor can render **real mini-previews per option** using the same painter, so pupils see the result before choosing.

**Design requirements for the Phase 3 proof of concept**

1. Replace primitive geometry with a coherent, stylized storybook bust with appealing proportions.
2. Add expressive face: sclera/iris/pupil/highlights/lids/lashes, eyebrows, nose, smile, ears, blush and soft shading.
3. Layer hair in back/front passes with correct fringe, side locks and accessory occlusion for all five styles.
4. Give the six outfits real garment silhouettes (tee, hoodie, collared shirt, pinafore, jacket, polo) with collars, sleeves, trims and folds.
5. Keep all existing IDs and add safe fallbacks for unknown values.
6. Add subtle idle breathing, blink and hair sway; static when reduced motion is requested; animated only where explicitly enabled.
7. Replace the editor with named, visual option cards, a large live preview and a persistent save path.
8. Add tests for rendering all option IDs, unknown-ID fallback, save round-trip and learner separation.
9. Capture fresh before/after screenshots from the real app; do not claim device performance.
10. Document any asset/licence impact (none expected: original vector code, no third-party art).

---

## 7. Baseline measurements and limits

- Host test baseline: **75/75 passing**, `flutter analyze` clean (last full run before this round).
- Avatar renderer: 147 lines, ~20–30 canvas draw operations per avatar, no images, no shaders, no animation.
- Bundled assets: **1.65 MB total**; avatar-specific assets: **0 bytes**.
- No avatar-specific performance benchmark exists; the in-app overlay and host performance guards cover whole screens.
- No physical Android device is available in this environment. Phase 7 device profiling (cold start, frame times, memory, TTS listen) remains **pending** and must not be inferred from desktop/web results.

---

## 8. Conclusion

The avatar problem is a **visual-art and presentation problem**, not a data-model problem. The persisted customization system is worth keeping; the painter and editor are not. The next phase should prove a designed 2.5D vector avatar with genuine layering, lighting and idle life, then let the client judge the actual rendered result before the catalog and environments are expanded.

Technology options, verified licences, package maintenance and the recommended primary/fallback approaches are documented in `planning/AVATAR_RENDERING_TECHNOLOGY_REVIEW.md`.
