# Visual Toolchain Review — Q-Tales (AppDev_v3)

**Project:** Q-Tales — `AppDev_v3` (Flutter 3.41.8 / Dart 3.11.5, Android minSdk 24, Flutter web for review)
**Date:** 2026-10-21
**Purpose:** Choose the smallest practical set of creation and animation tools that can deliver the requested storybook transformation across the whole application — map, opening sequence, characters, screens and motion — without breaking the offline, no-paid-tools, no-rebuild-from-scratch constraints.

**Relationship to the earlier review.** `planning/AVATAR_RENDERING_TECHNOLOGY_REVIEW.md` covered the *avatar* question in depth (2.5D vector vs Blender vs real-time 3D). This document covers the **whole application's** visual production and confirms the avatar conclusion still holds when the scope widens. Where the two overlap, the avatar review is the authority on the 3D runtimes; this document adds the animation runtimes, the illustration tools, the asset libraries and the licensing distinctions the mandate asks for.

All package facts were checked **2026-10-21** against the pub.dev API (`https://pub.dev/api/packages/<name>`) and the GitHub API (`https://api.github.com/repos/<owner>/<repo>`); tool and licence facts were read from the official sites listed in §9. Nothing here is inferred from memory.

---

## 1. Decision summary

**Selected combination — "code-first, one optional offline authoring step":**

| Layer | Choice | New runtime dependency? | Licence exposure |
|---|---|---|---|
| **Application UI, cards, buttons, modals, typography** | Flutter widgets + one new shared design-system layer | **No** | none |
| **Environment, map, story illustrations, UI art** | Original **procedural vector painting** in Flutter (`CustomPainter`), as the app already does | **No** | none (original work) |
| **Characters** | The existing original layered 2.5D vector renderer (`avatar_painter.dart`) | **No** | none (original work) |
| **Opening sequence** | The same procedural painter + Flutter animation primitives, composed into a staged timeline | **No** | none (original work) |
| **Motion system** | Flutter animation primitives with shared duration/curve tokens | **No** | none |
| **Optional (only if the client wants richer props/characters than code can deliver)** | **Blender** (GPL tool) authoring original art, pre-rendered offline to layered 2D PNG/WebP and composited in Flutter | **No** | GPL applies to the tool, **not** to the artwork — output is owned by the project |

**Net new dependencies in this round: zero.**

This is a deliberate, and the only, way to satisfy all of the mandate's hard constraints at once:

- *No paid services* — Rive's authoring tier that removes the forced export splash screen starts at a paid plan (§3.2); Lottie's realistic authoring path is After Effects (subscription); Blender is free and its output is ours.
- *No mandatory online asset downloads* — every pixel stays in the repository, so the app is offline by construction and the APK stays small.
- *Do not introduce an entire 3D engine* — the two credible Flutter 3D runtimes require **Flutter ≥ 3.47** (this project is on 3.41.8), need a GPU opt-in on Android, need an original 3D asset library, and would need device profiling before they could be claimed as fast.
- *Do not discard the existing implementation* — the painting engine already exists and is good; it is **under-used and un-designed**, not wrong. The transformation is a design-system + art-direction + composition job, not a rewrite.

### What this means, phase by phase

| Mandate phase | How it is delivered with this toolchain |
|---|---|
| 3 — design system | New `lib/ui/design/` layer: colour tokens, type scale, spacing, radii, elevation, motion tokens, and shared widgets (buttons, cards, modals, tiles, badges, progress). Pure Dart. |
| 4 — Adventure Map | Rework `adventure_map_view.dart`: layered depth planes, raised platforms with real cast shadows, foreground parallax, a redesigned quest card. Same painter technology. |
| 5 — Opening sequence | New `OpeningSequence` widget: a staged timeline over the existing procedural painters (sky → clouds → hills → foreground → title → book reveal → sparkles → avatar greeting → Start). One controller, disposed, reduced-motion aware, with a static fallback. |
| 6 — Avatars | Already delivered by the vector renderer + visual editor (2026-10-21), pending client approval. Blender remains the approved fallback if the client wants true dimensional art. |
| 7 — Screen consistency | Apply the design-system layer screen by screen; reuse `EnvironmentIllustration` (already built, used in 3 places) far more widely; replace stock `AlertDialog` with the shared modal. |
| 8 — Motion system | One `QTalesMotion` token set (durations + curves) consumed by every animated surface; fix the map ticker leak; scope the app-wide rebuild. |
| 9 — Asset production | If Blender (or any source) lands files, they go through a documented intake checklist and an `assets/` folder layout, with `ASSET_CREDITS.md` updated. Code-generated art stays code. |

---

## 2. Constraints used for the evaluation

| Constraint | Value | Source |
|---|---|---|
| Flutter / Dart | 3.41.8 stable / 3.11.5 | `flutter --version` on this host |
| Android minimum | 24 | Flutter 3.41.8 `FlutterExtension.kt:26` |
| Platforms | Android (primary), Flutter web (review) | `pubspec.yaml`, `RELEASE_CHECKLIST.md` |
| Offline | Everything must work with no network | project requirement; app currently has no network permission usage |
| Cost | No paid services/subscriptions/cloud | project requirement |
| Skills available | One engineer; no 3D artist or animator confirmed; **Blender is not installed** | host inspection |
| Existing assets | 0 image assets; 1.65 MiB total (`assets/` = fonts + stories + one WAV) | filesystem inspection |
| Existing art engine | `avatar_painter.dart` (46 KB), `game_art.dart` (10.5 KB), `illustration_view.dart` (7.5 KB), `adventure_map_view.dart` (13.9 KB), `storybook_background.dart` (3.3 KB), `reward_hero.dart` (3.8 KB) | filesystem inspection |
| Audience / layout | Grade 4, portrait-first, small phones | project requirement |
| Release constraint | No release APK without explicit authorisation | project requirement |

---

## 3. Verified candidate data

### 3.1 Flutter animation and vector runtimes

| Package | Latest / published | Licence | Flutter constraint | Maintenance | Notes for Q-Tales |
|---|---|---|---|---|---|
| **lottie** | **3.6.1**, 2026-09-18 | MIT (repo `xvrh/lottie-flutter`) | `>=3.41.0` — **compatible with 3.41.8** | 1,302 stars, pushed 2026-10-19 | Renders After Effects JSON animations. Adds `archive`, `http`, `vector_math`. Would need a `.json`/`.lottie` asset per animation and an authoring pipeline. |
| **rive** | **0.14.11**, 2026-08-03 | **MIT runtime** (repo `rive-app/rive-flutter`) | `>=3.28.0` — compatible | 1,529 stars, pushed 2026-10-19 (GitHub *release tags* are stale — Rive ships via pub.dev) | Excellent runtime, **but see §3.2 for the authoring terms**. ⚠️ `rive_native` (its native dependency, 0.1.11) **downloads prebuilt artifacts at build/setup time** from `rive-flutter-artifacts.rive.app` (SHA-256 verified); the `.riv` files themselves are plain local assets and load offline at runtime. |
| **flame** | **1.38.2**, 2026-08-27 | MIT (repo `flame-engine/flame`) | `>=3.41.0` — compatible (the 2.0.0-dev.1 line needs Flutter ≥ 3.47) | 10,791 stars, pushed 2026-10-19 | A **2D game engine** (game loop, FCS, camera, collision, sprite system). Q-Tales is an educational reading app with eight small card games, not a game engine host; adopting it for two screens of sprites would add an engine, a game loop and a lifecycle model to maintain. Its sprite classes *can* be used standalone, but that is still a worse deal than a `CustomPainter`. |
| **flutter_svg** | **2.3.0**, 2026-05-08 | BSD-3-Clause (flutter/packages) | `>=3.35.0` — compatible | pushed 2026-10-21 | Renders SVG files. Would only matter if we shipped SVG artwork files — we draw vectors in code instead. |
| **vector_graphics** | **1.2.4**, 2026-10-19 | BSD-3-Clause (official flutter/packages) | `>=3.41.0` — compatible | pushed 2026-10-21 | The official vector package (compiles SVG to a compact vector format, `AnimatedVector` for playback). Same "only if we ship SVG files" condition as above. |
| **google_fonts** | **9.0.0**, 2026-09-28 | BSD-3-Clause (package code); the **font files are OFL** | **`>=3.47.0` — will not resolve on Flutter 3.41.8.** The newest compatible release is **8.2.1** (2026-07-31, `sdk ^3.10.0`, `flutter >=3.38.0`) | pushed 2026-10-21 | Would fetch fonts over HTTP by default; an offline app must bundle the `.ttf` files as assets and set `GoogleFonts.config.allowRuntimeFetching = false`, shipping the `OFL.txt` through `LicenseRegistry`. The project already bundles its OFL fonts, so the package adds nothing here. |
| **flutter_spritesheet_animation** | 1.2.0, 2026-10-15 | MIT | `sdk ^3.11.4` — compatible | **4 stars**, pushed 2026-10-15 | Grid sprite sheet + JSON atlas (TexturePacker/Aseprite). Offline, but too young to be load-bearing without pinning and our own tests. Not needed unless frames are ever shipped. |
| **flutter_lottie** | 0.2.0, **2019-02-27** | — | `>=2.1.0 <3.0.0` — dead | abandoned | The package was renamed to `lottie`; the old name is a trap. |
| *(from the avatar review)* **flutter_scene** | 0.24.3, 2026-10-09 | MIT | **`>=3.47.0` — blocked** | active, pre-1.0 | Real-time 3D. Blocked by the Flutter version, needs a GPU flag, needs original 3D assets, needs device profiling. |
| *(from the avatar review)* **three_js** | 0.3.0, 2026-05-02 | MIT | `>=3.3.2` | 91 stars | Large Dart 3D engine with no asset pipeline; no advantage here. |
| *(from the avatar review)* **flutter_gl** | 0.0.21, **2022** | MIT | **Dart `<3.0.0`** — incompatible | stale | Rejected. |
| *(from the avatar review)* **flutter_vrm** | 0.1.0-dev.1 | MIT | `>=3.47.0` | dev prerelease | Depends on `flutter_scene`. |
| *(from the avatar review)* **model_viewer_plus** | 1.10.0 | Apache-2.0 | `>=3.38.0` | active | Android path depends on the Google app / Scene Viewer / ARCore; display-only, not a customization system. |
| *(from the avatar review)* **Spine** | — | **runtime licence requires each end user of the product to hold an editor licence** | — | proprietary | Conflicts with the no-paid-tool rule. |
| *(from the avatar review)* **DragonBones Flutter** | 0.4.0, 2026-10-15 | MIT | — | **1 star**; editor maintenance uncertain | Bus-factor risk for a multi-year school deployment. |

### 3.2 The runtime-vs-authoring-vs-assets distinction (this is the part that matters)

| Tool | **Runtime / package licence** | **Authoring tool licence & commercial terms** | **Third-party asset terms** | Verdict for Q-Tales |
|---|---|---|---|---|
| **Rive** | MIT, free, no runtime fees, no royalties (stated on rive.app/pricing) | The **free tier forces a "Rive splash screen" on exports**; removing it requires the paid Cadet plan ($9/seat/mo). Rive's own docs state "**Exporting for runtime is available on paid plans**" — so a production `.riv` needs a paid plan either way. Free tier also caps: 1 project, 3 collaborative files, 10 MB imported asset size, CLI limits. Editor is proprietary and cloud-hosted. | Marketplace/imported assets carry their own terms (imported asset size limit differs by tier). Separately, `rive_native` **downloads its native artifacts at build time** — a build-time network dependency that would need caching in CI. | **Runtime is free; production authoring is paid.** A shipped school app cannot carry a forced splash screen, so authoring requires a paid plan → conflicts with the no-paid-services rule. **Not selected.** |
| **Lottie** | MIT, free, offline-capable once the JSON is bundled | Realistic authoring path is **Adobe After Effects** (subscription — single-app US$22.99/mo, Creative Cloud Pro US$69.99/mo; no perpetual licence). LottieFiles' browser editor is free to use but its own output terms are unverified, and the LottieFiles library's downloads carry the "Lottie Simple License" (commercial use allowed, attribution optional, **derivative works must be distributed under the same terms**). | Any Lottie JSON is only as safe as its source file | **Selected only as a *possible* future decoration format if the client already has After Effects**; otherwise the animation is cheaper to author in code. Not needed for this round. |
| **Flame (Flutter engine)** | MIT, free | n/a (it is a runtime, not an authoring tool) | Sprite assets would be third-party (CC0 etc.) | Wrong shape: a game engine for a reading app. **Not selected.** |
| **Flame (standalone 2D animation tool)** | — | The `flame-engine` GitHub organisation now hosts the **Flutter 2D game engine**; `www.flame-engine.org` does not resolve and no standalone 2D animation tool exists in the organisation's repository list. **Licence, status and export formats could not be verified.** | — | **Could not verify a maintained standalone tool; treated as unavailable.** Verified open-source substitutes for the same job: **Pencil2D** (GPL-2.0, 1,814★, pushed 2026-10-19, frame-by-frame bitmap+vector, exports image sequences/sprite sheets) and **Synfig Studio** (GPL-3.0, 2,316★, pushed 2026-10-18). |
| **Blender** | n/a (authoring tool) | **GNU GPL v2 or later** for the tool (the Cycles renderer is Apache-2.0); **artwork you create is owned by you** — "What you create with Blender is your sole property… free for you to use as you like". Official binaries are free and work offline. Headless rendering is supported: `blender -b file.blend -f 10`, `-a` for animation, `-F OPEN_EXR`. Current release **5.2.2 LTS (2026-09-15)**; exports glTF (`.glb` / `.gltf`+`.bin`) and PNG sequences. | Only if third-party models/textures are imported — each needs its own licence | **Approved as the optional art source** for characters/props/environments pre-rendered to layered 2D. Output is ours, no GPL obligation on the app. |
| **Inkscape** | n/a | **GPL v2** (software); **"All files either saved or exported from Inkscape (svg, png, pdf etc) are owned by the creators of the work (that's you)"**. Current stable **1.4.4**; SVG is the native format; the CLI supports `--export-type`, `--export-area`, `--export-dpi`, `--export-text-to-path`, `--export-plain-svg`, `--actions` and `--batch-process` for scripted batch export. | Only for imported stock art | Available as a **free offline authoring tool** for anyone who wants to hand-author an asset that is then pre-rendered/composited. **The best free fit for Q-Tales book art.** Not required by the chosen path. |
| **Krita** | n/a | **GNU GPLv3** (github.com/KDE/krita, 10,601★, pushed 2026-10-21); current release **5.3.4.1 (2026-10-07)**; artwork remains the creator's property. ⚠️ **SVG export could not be verified** (the manual host returned HTTP 503 on 2026-10-21). | Only for imported stock art | **Available** for raster book illustrations and frame-by-frame work; use Inkscape for vector. |
| **Pencil2D / Synfig Studio** | n/a | **GPL-2.0** / **GPL-3.0**; both open source, offline, actively pushed (2026-10-19 / 2026-10-18) | Only for imported stock art | **Verified substitutes** for the unavailable standalone Flame tool, if frame-by-frame animation is ever needed. |
| **Original code art** | Part of this repository | n/a | **None — nothing to license** | **The default.** Already proven in this app (6 painter files, 0 image assets). |

### 3.3 Illustration and authoring tools (non-runtime)

| Tool | Licence | Offline? | What it is good for here | Verdict |
|---|---|---|---|---|
| **Blender** | GPL (tool); output owned by creator | Yes | Original characters, props, environments; render to layered 2D or sprite sequences; reproducible headless pipeline | **Approved (optional)** — only if code-drawn art is judged insufficient. |
| **Inkscape** | **GPL** ("Free and Open Source Software licensed under the GPL", inkscape.org/about); current stable **1.4.4**; SVG is its main format; exports PNG/PDF/EPS; cross-platform; canonical repository is on GitLab (the GitHub mirror has not been pushed since 2022-03-03) | Yes | Hand-authoring vector props, a wordmark, ribbons or badges that are exported and composited | **Available**, not required |
| **Krita** | **GPL-3.0** (github.com/KDE/krita, 10,601 stars, pushed 2026-10-21) | Yes | Painted backdrops and story illustrations | **Available**, not required |
| **The app's own `tools/` scripts** | Project code | Yes | `tools/make_music.py` and `tools/make_launcher_icons.py` already generate the audio loop and the launcher icons from code with no third-party libraries | **Precedent — extend this pattern** |

### 3.4 Asset libraries with clear licences (fallbacks only, if original art is insufficient)

| Library | Licence (verified) | Commercial use | Attribution | Fit for a children's reading app |
|---|---|---|---|---|
| **Kenney** (kenney.nl) | **CC0 / public domain** (stated on kenney.nl/support) | Yes | **Not required** | Strong fit for UI/game props if needed; the licence is the cleanest available. |
| **unDraw** (undraw.co) | Free licence: commercial use allowed, no attribution — **but** it prohibits redistribution in packs, prohibits using the illustrations as the centre of a product, and prohibits AI training | Yes, with conditions | Not required | **Conditional** — the "centre of what you are doing" clause makes it a poor fit for an app whose identity *is* its illustration. |
| **Openclipart** | Site FAQ states the collection is **CC0 / 100 % public domain** ("we use the Creative Commons Zero license… there is no need to cite Openclipart"), **but** it is a 2004-era archive with a mixed history and **each clipart's own detail page still shows its licence** (some legacy uploads are CC BY / CC BY-SA / PD) | Usually yes | Usually not | Usable for small decorative pieces only, and only after checking the item's own licence page. |
| **game-icons.net** | **CC BY 3.0** (game-icons.net/about.html): "you can use them freely as long as you credit the original author"; suggested credit "Icons made by {author}. Available on https://game-icons.net". Icons are individually authored (Delapouite, Lorc, Skoll, …), so the specific author must be named. | Yes | **Required** | Usable for small glyph-like icons; the per-icon attribution must ship in `ASSET_CREDITS.md`. |
| **ManyPixels** | Same licence family as unDraw: free, no attribution, commercial use, **with the same three limits** (no repackaging, no competing service, no AI/ML use) | Yes, with conditions | Not required | **Conditional** — same caution as unDraw. |
| **African Storybook** | **CC BY 4.0** (attribution required) | Yes | **Required** | Real illustrated children's storybooks — genuinely useful as **content prototyping reference**, not as shipped art (CC BY and a different cultural context). |

**Standing rule for this project:** original art first; third-party only when it is CC0/CC-BY with a recorded attribution, is small enough to matter, and does not carry a "no use as the centre of a product" clause. Every asset that lands must be entered in `ASSET_CREDITS.md` with source, creator, licence, attribution requirement, modification, format, texture size and memory cost (the intake checklist from the avatar review, §7).

### 3.5 The rendering backends our art will actually run on

Two platform facts constrain how the new art must be painted, and both were verified on 2026-10-21.

**Android: `minSdk 24` means two different 2D engines.**
Impeller has been the default renderer on Android since Flutter 3.27, but only on **API 29+**. On **API 24–28** Impeller falls back to the legacy OpenGL/Skia path. Q-Tales ships with `minSdk 24`, so the same illustration code will be rasterised by **two different engines** on the school fleet. Flutter publishes no enumerated "known low-end caveats" list — the official guidance is to file an issue — so this is not a blocker, but it is a real constraint: gradients, blurs, alpha and anti-aliasing can differ subtly between the two paths. **Action for this project:** the visual regression pass must cover one API 24/25 device *and* one API 29+ device, and the art should prefer simple, flat fills and hard edges over shader-heavy effects wherever the design allows.

**Web: CanvasKit is the default, and the old renderer flag is gone.**
In Flutter 3.41.8 `flutter build web --help` no longer exposes `--web-renderer`; the tool now defines exactly two modes — `canvaskit` (the default for JS builds, ≈ +1.5 MB of wasm) and `skwasm` (`--wasm` builds, ≈ +1.1 MB, renders on a worker thread when the server satisfies SharedArrayBuffer). The HTML renderer was removed. Practical consequences for us: `flutter build web` stays the default review build (broadest plugin compatibility, no WasmGC browser-support cliff), and because the app is `CustomPainter`-heavy we should treat "identical drawing semantics across CanvasKit and skwasm" as a working assumption and verify it empirically rather than assert it.

---

## 4. Comparison

Scores are **1–5, where 5 is best for Q-Tales**. For complexity/effort/size, **5 = easiest / lowest effort / smallest**. These are engineering judgements against §2, not marketing claims.

| Criterion | A. Rive | B. Lottie | C. Flame engine | D. SVG/vector_graphics packages | **E. Flutter-native procedural + design system** | F. Blender → pre-rendered 2D |
|---|---|---|---|---|---|---|
| Can deliver the requested storybook look | 4 — beautiful, but a new art language | 3 — good for UI motion, weak for illustrations | 2 — engine, not art | 3 — only as good as the SVG we author | **5 — the painter can produce anything the brief describes; it already does** | **5 — highest ceiling, needs an artist** |
| No paid authoring tool | **1 — free tier forces an export splash** | 2 — needs After Effects | 5 — n/a | 5 — n/a | **5** | **5 — Blender is free** |
| Offline at runtime | 5 | 5 | 5 | 5 | **5** | **5** |
| No new runtime dependency | 1 | 1 | 1 | 1 | **5** | **5** |
| Works on Flutter 3.41.8 / minSdk 24 | 5 | 5 | 5 | 5 | **5** | **5** |
| Combinatorial customisation (avatar parts) | 2 — one artboard set, no part swapping | 2 | 3 | 3 | **5 — every id combination composited at runtime** | 3 — parts must be pre-rendered per combination |
| Runtime cost on low-end Android | 3 | 3 | 2 — engine loop | 3 | **5 — static paints; one bounded animation** | **5** |
| APK / download size | 3 | 3 | 4 | 3 | **5 — 0 KB of art** | 3 — images add MBs |
| Development effort (5 = lowest) | 2 | 2 | 2 | 3 | **4 — code + design, in our own hands** | 2 — artist + pipeline |
| Licensing simplicity | 2 — runtime MIT, authoring paid | 3 — MIT runtime, AE subscription | 5 | 5 | **5 — original work only** | **5 — GPL tool, output owned** |
| Long-term maintainability | 3 | 3 | 3 | 4 | **5 — first-party code, no external runtime** | 4 — static assets + reproducible script |
| **Total /60** | **35** | **33** | **37** | **39** | **55** | **46** |

### Reading the table

- **E** wins because it is the only option that is free, offline, dependency-free, combinatorial, and already 80 % built. Its weakness is *art direction*, not technology — and art direction is exactly what the next phases supply.
- **F (Blender)** is the quality ceiling and is kept as the approved escape hatch: if the client rejects code-drawn characters or wants true dimensional art, the same `Avatar` ids and the same renderer-adapter boundary absorb a Blender pipeline without touching persistence or the education logic.
- **A (Rive)** is the closest competitor on motion quality and is rejected on **licence/terms**, not on capability: shipping without the forced splash screen requires a paid plan.
- **C (Flame)** is rejected on fit: it is a game engine, and the mandate explicitly says not to introduce one.
- **B (Lottie)** stays available as a *format* if the client already owns After Effects; it is not needed now because our decorative motion is simple enough to author in code.
- **D (SVG packages)** are the right answer only if we start shipping SVG files. We are not: the art stays in code, so these packages would add a dependency and a build step for no gain.

---

## 5. What the selection means for the risky parts of the mandate

### 5.1 "Prefer original 3D models created in Blender … or pre-render suitable views and animation frames"

**Honest position.** We do **not** claim the delivered avatar is rotatable 3D: the shipped character is a fixed-front 2.5D vector figure. That is stated in the avatar POC review and repeated here.

The Blender path remains available and is specified in enough detail to be executed later without re-deciding:

1. Author **one** original stylized child character in Blender (GPL tool; output owned by the project).
2. Keep a neutral body with separate hair / outfit / accessory meshes on a shared armature.
3. Bake lighting and AO; use one fixed camera and one light rig matching the app's upper-left light direction.
4. Render each modular part as transparent layers at defined sizes (front and three-quarter; optional short idle loops as sprite sequences).
5. Composite the layers in Flutter behind the existing renderer-adapter boundary, keeping the current `Avatar` ids.
6. Record source, licence, texture dimensions, memory cost and modifications in `ASSET_CREDITS.md` and a reproducible render script.

**Cost to activate:** an artist, a Blender install (not present on this host), a render script, and a re-render whenever the catalogue grows. **Not activated in this round** because the code-drawn character was accepted as the direction and the client has not yet approved the rendered result.

### 5.2 "Do not fabricate illustrations … performance measurements"

The transformation uses the app's own painters, so every screenshot in the final report is a frame of the running app. Device performance claims remain pending Phase 7 hardware measurements; the visual round does not change that.

### 5.3 "Keep the application responsive on smaller Android phones"

The selected path adds **no** runtime cost by default: the new art is static painting, and the only new animation is a bounded, disposed opening timeline. The two real redraw defects found in the audit (the map ticker running under the whole journey, and the app-wide rebuild on every word tap) are fixed in the motion phase regardless of toolchain.

---

## 6. The asset pipeline (only if files are ever added)

Today `assets/` holds fonts, story JSON and one generated WAV. If any binary art lands, it follows this structure and this intake record:

```
assets/
  art/
    characters/      # original character renders (PNG/WebP layers)
    avatar_parts/    # modular avatar layers per part id
    environments/    # pre-rendered environment plates per story
    ui/              # wordmark, badge plates, ribbon art
    opening/         # opening-sequence frames
  audio/
    sfx/             # short effects, generated like the music loop
  fonts/
  stories/
```

| Intake field | Required | Note |
|---|---|---|
| Source URL / creator | Yes | |
| Licence + exact version | Yes | e.g. "CC0 1.0", "SIL OFL 1.1" |
| Attribution required | Yes/No + exact text | |
| Commercial use / redistribution | Yes | must be yes |
| Original format → shipped format | Yes | e.g. `.blend` → `.webp` |
| Pixel dimensions + estimated decoded memory | Yes | budget: ≤ 2048 px on the long edge, ≤ 4× on screen |
| Modifications made | Yes | |
| Offline bundling permitted | Yes | must be yes |
| Recorded in `ASSET_CREDITS.md` | Yes | before merge |

Export rules: PNG for anything with alpha, WebP (lossy q80 / lossless) for photographic plates; no PNG larger than 512 KB; no transparent PNG that could be a smaller indexed image; one atlas per screen family rather than many loose files; and **no runtime decode of the same asset more than once** — the current app has zero decoded images, and any file added should be cached by Flutter's `ImageCache` and reused.

Generated-by-code assets keep the existing precedent: `tools/make_music.py` and `tools/make_launcher_icons.py` write files with no third-party libraries, and every generated file is reproducible from a committed script.

---

## 7. Risks

| Risk | Likelihood | Mitigation |
|---|---|---|
| Code-drawn art is judged "not premium" against the mockup | Medium | Real screenshots at each checkpoint; the mockup's *composition, depth and layering* is the target, not its exact hue; Blender path documented and ready |
| The design system is adopted on one screen and drifts on another | Medium | One `lib/ui/design/` module; screens import tokens, never literals; a lint-style review checklist per screen |
| New motion causes frame drops on small phones | Low | Opening timeline is bounded and disposed; map ticker paused when the route is covered; everything static by default; device numbers in Phase 7 |
| The app-wide rebuild (every word tap) becomes a visible hitch once art is richer | Medium | Scope the `LearningState` listener per screen before adding animation |
| A third-party asset arrives with an unclear licence | Low | Intake checklist + `ASSET_CREDITS.md` gate before merge; original art is the default |
| The client wants the mockup's exact yellow/green palette | Medium | Tokens make a palette swap a one-file change; ask at Checkpoint A (audit question 1) |
| Blender path gets started without an artist | Medium | Documented as conditional on an artist being available; not started in this round |

---

## 8. What is **not** being introduced

Explicitly rejected for this round, with the reason:

- **Rive** — free tier forces an export splash screen; splash-free production authoring is a paid plan.
- **After Effects / Lottie authoring** — subscription; and our decorative motion is simple enough to author in code.
- **Flame engine** — a game engine; the mandate forbids introducing one for its own sake.
- **flutter_svg / vector_graphics** — only useful if we ship SVG files; we ship code.
- **google_fonts** — latest requires Flutter ≥ 3.47; and we bundle OFL fonts already.
- **flutter_scene / three_js / flutter_vrm / model_viewer_plus** — Flutter version, GPU flags, asset pipeline or platform dependencies (see the avatar review for the full table).
- **Spine** — per-user paid editor licence.
- **A paid stock-asset subscription** — not permitted.

---

## 9. Sources checked (2026-10-21)

- pub.dev API (version, publish date, SDK constraints, dependencies, platforms):
  `lottie`, `rive`, `rive_native`, `flame`, `flutter_svg`, `vector_graphics`, `google_fonts`, `flutter_lottie`.
  - https://pub.dev/api/packages/lottie · /rive · /rive_native · /flame · /flutter_svg · /vector_graphics · /google_fonts · /flutter_lottie
- GitHub API (licence, stars, last push, archived):
  - https://api.github.com/repos/xvrh/lottie-flutter
  - https://api.github.com/repos/rive-app/rive-flutter
  - https://api.github.com/repos/flame-engine/flame
  - https://api.github.com/repos/flutter/packages
  - https://github.com/flame-engine (organisation repository list — confirms the organisation now hosts the Flutter game engine)
- Rive pricing and plan terms (export splash screen, seat limits, imported-asset caps): https://rive.app/pricing
- Rive export-for-runtime terms (paid plans): https://rive.app/docs/editor/exporting/exporting-for-runtime.md
- Rive runtime asset loading (offline `.riv`): https://rive.app/docs/runtimes/flutter/loading-assets
- Kenney licence and attribution terms: https://kenney.nl/support
- unDraw licence conditions: https://undraw.co/license
- ManyPixels licence: https://manypixels.co/gallery
- game-icons.net licence and attribution form: https://game-icons.net/about.html
- Openclipart licence FAQ: https://openclipart.org/share
- African Storybook licence: https://africanstorybook.org/
- Inkscape licence and output ownership: https://inkscape.org/about/license/ · version and CLI: https://inkscape.org/ · https://inkscape.org/doc/inkscape-man.html
- Krita licence (GPL-3.0) and release: https://github.com/KDE/krita · https://krita.org/en/download/
- Pencil2D (GPL-2.0): https://github.com/pencil2d/pencil · Synfig (GPL-3.0): https://github.com/synfig/synfig
- Blender licence, artwork ownership, release and headless rendering:
  https://www.blender.org/about/license/ · https://www.blender.org/download/ · https://docs.blender.org/manual/en/latest/advanced/command_line/render.html
- Lottie runtime licences: https://pub.dev/packages/lottie/license · LottieFiles licence: https://lottiefiles.com/license · After Effects pricing: https://www.adobe.com/products/aftereffects.html
- Impeller on Android and the API 29+ threshold: https://docs.flutter.dev/perf/impeller
- Web renderers (CanvasKit / skwasm; removal of `--web-renderer`): https://groups.google.com/g/flutter-announce/c/JqkMe7cPkQo · https://github.com/flutter/flutter/issues/145954
- Project baseline: `planning/COMPLETE_VISUAL_AUDIT.md`, `planning/AVATAR_RENDERING_TECHNOLOGY_REVIEW.md`, `pubspec.yaml`, `flutter --version`, `flutter pub outdated`, `flutter build web --help` (verified locally: no `--web-renderer` flag in 3.41.8).

---

## 10. Recommendation

Proceed with **E — Flutter-native procedural illustration plus a new shared design-system layer**, with **F (Blender → pre-rendered 2D)** held as the approved, fully specified fallback for characters and any hero prop the client wants rendered rather than drawn, and with **A/B/C/D rejected for the reasons in §8**.

This keeps the mandate's core promise intact: the transformation is delivered **without discarding the existing implementation**, **without a paid tool**, **without a new runtime dependency**, **without a 3D engine**, and **fully offline** — and it puts the effort where the audit shows the visual debt actually is: a missing design system, eight flat screens, a flat map, and an opening sequence that does not exist yet.
