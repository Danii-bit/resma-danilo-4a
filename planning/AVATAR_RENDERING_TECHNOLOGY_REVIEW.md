# Avatar Rendering Technology Review (Phase 2)

**Project:** Q-Tales — `AppDev_v3` (Flutter)
**Date:** 2026-10-21
**Purpose:** Select a technically suitable, legally usable, offline-capable avatar rendering approach for Grade 4 pupils, with documented primary and fallback options.

All package facts below were checked on **2026-10-21** against the pub.dev API (latest version, publication date, SDK constraints, platform and licence tags), GitHub repository metadata (last push, archive status, licence, stars), and the official Blender/VRM/Spine licence pages listed in §10. Nothing in this document is based on an assumed package capability.

---

## 1. Decision summary

**Primary recommendation — original layered 2.5D vector avatars rendered in Flutter.**
A designed, modular vector avatar system drawn with Flutter `CustomPainter` (Bézier silhouettes, gradients, layered hair/garments, soft ambient shading, blinking/breathing). No new runtime dependency, no binary assets, no network, crisp at every size, works on Android 24+ and both Flutter web renderers, and preserves all existing avatar IDs and saves.

**Fallback recommendation — Blender-authored modular character, pre-rendered to layered 2D artwork.**
If the vector POC is rejected or true dimensional rotation becomes a hard requirement, build one original character in Blender (GPL tool, artwork owned by the project), rig it, and render front/three-quarter part layers and a small set of animation frames with a reproducible headless script. Composite the layers in Flutter. This keeps runtime cost low and avoids a 3D engine, but requires an artist and a Blender asset pipeline.

**Conditional future option — real-time glTF via `flutter_scene`.**
Technically strong (glTF, skinned animation, PBR, web support, MIT) but **not compatible with this project's Flutter 3.41.8** (current release requires Flutter ≥ 3.47), is still pre-1.0 with documented breaking changes, needs Flutter GPU opt-in on Android, and the project owns **zero 3D character assets** (Blender is not installed on this host). It becomes viable only after a planned Flutter upgrade, an original/licensed character asset budget, and physical-device profiling.

**Not recommended now:** WebView glTF viewers (display-only, Android depends on Google Scene Viewer/ARCore, not a customization system), VRM runtimes (no production-ready Flutter VRM renderer; the only package is a dev prerelease requiring Flutter 3.47 + `flutter_scene`), Spine (runtime licence requires a paid editor licence per user), DragonBones (third-party Flutter runtime with one GitHub star; editor maintenance uncertain), `flutter_gl` (2022 release, Dart SDK `<3.0.0`, incompatible), and `three_js` (active but a large Dart 3D engine with no asset pipeline and no demonstrated advantage over `flutter_scene` here).

**Why 2.5D is not a cop-out:** the target is a *stylized storybook look*, not photorealism. Perceived dimensionality comes from silhouette, layered occlusion, consistent light direction, ambient shadows, material highlights and parallax — all of which a vector renderer can deliver, while avoiding a 3D engine, GPU feature flags, a new asset pipeline and an unmeasured performance risk on low-end Android. The design deliberately uses a **fixed front view** and will not rotate a flat image and call it 3D. Rotation requires the Blender/3D path.

---

## 2. Project constraints used for the evaluation

| Constraint | Value |
|---|---|
| Flutter / Dart | 3.41.8 stable / 3.11.5 |
| Android minimum | **24** (`flutter.minSdkVersion`, Flutter 3.41.8 `FlutterExtension.kt:26`) |
| Platforms in active use | Android (primary), Flutter web (acceptance/review) |
| Offline requirement | Full avatar customization and all educational flows must work with no network |
| Cost constraint | No paid services, subscriptions, cloud dependencies, or tools that require payment to export production assets |
| Avatar assets today | **None** (all avatar art is procedural); total `assets/` = 1.65 MB (fonts, stories, one WAV) |
| 3D content pipeline today | **None**; Blender is **not installed**; no rigger/animator confirmed |
| Existing persisted IDs | `s1..s5`, `short/spiky/long/braids/curly`, `h1..h6`, `c1..c6`, `none/cap/star_pin/glasses/bow` |
| Orientation / audience | Portrait-first, Grade 4 (approx. ages 9–10) |
| Accessibility | Reduced-motion support; screen-reader labels; 48 px touch targets; scalable text |
| Save compatibility | Existing profiles and learner progress must load unchanged |

---

## 3. Verified candidate data

### 3.1 Flutter 3D runtimes

| Candidate | Latest / published | Licence | Platforms | SDK requirement | Maintenance signal | Key notes |
|---|---|---|---|---|---|---|
| **flutter_scene** | 0.24.3 / 2026-10-09 | MIT | Android, iOS, Windows, Linux, macOS, **web** | **Flutter ≥ 3.47.0**, Dart ^3.10.0 | Active: repo pushed 2026-10-15, 966 stars, 160/160 pub points | Real-time engine on Flutter GPU/Impeller; glTF import, skinned/morph animation, PBR/IBL, shadows, post-processing; WebGL2 backend on web; **pre-1.0, breaking changes between minor releases**; Android needs `EnableFlutterGPU` meta-data/flag. **Blocked by this project's Flutter 3.41.8.** |
| **three_js** | 0.3.0 / 2026-05-02 | MIT | Android, iOS, Windows, Linux, macOS, web | Dart ≥ 3.3.2 (Flutter ≥ 1.17 declared) | Active: repo pushed 2026-09-15, 91 stars | Dart port of three.js with glTF loaders, controls and animation modules. Large integration surface; renderer/ANGLE specifics need device validation; no asset pipeline or editor. |
| **flutter_gl** | 0.0.21 / **2022-10-04** | MIT | — (no valid current platform tags) | **Dart `<3.0.0`** | Stale: repo last push 2023-04-16 | **Incompatible with Dart 3 / Flutter 3.41.** Rejected. |
| **flutter_vrm** | 0.1.0-dev.1 / 2026-09-29 | MIT | Android, iOS, Windows, Linux, macOS, web | **Flutter ≥ 3.47.0** | Dev prerelease; depends on `flutter_scene` | Demonstrates VRM loading on top of flutter_scene, but is not production-ready and inherits the Flutter 3.47 requirement. |
| **model_viewer_plus** | 1.10.0 / 2025-11-26 | Apache-2.0 | Android, iOS, web | Flutter ≥ 3.38.0 | Active: repo pushed 2025-12-04, 110 stars | Embeds Google `<model-viewer>` in a WebView. **Android uses the Google app / Scene Viewer and ARCore**, with 3D fallback; web needs the bundled JS script tag. Display-only: no API for swapping hair/clothes/materials. Offline behaviour is not self-contained on Android. |
| **flutter_3d_controller** | 2.3.0 / 2025-09-13 | MIT | Android, iOS, macOS, web | Flutter ≥ 3.27.0 | Active: repo, 140/160 pub points | InAppWebView + `<model-viewer>`; playback/zoom/orbit of a model URL. Display-only for customization; adds a WebView and `http` dependency. |

### 3.2 3D content tools and formats

| Tool / format | Licence (verified) | Maintenance | Relevance |
|---|---|---|---|
| **Blender** | GNU GPL v2 or later; **artwork created with Blender is owned by the creator**; official binaries free; offline | Active (Blender 4.x/5.x era; blender.org) | Can model, rig, texture, animate and export glTF/GLB or render sprite/depth-layer sequences. Requires an artist; **not installed on this machine**. |
| **glTF 2.0 / GLB** | Open Khronos standard, royalty-free | Active standard | Interchange format for real-time 3D. Preserves meshes, materials, rigs, skinning and animations when authored correctly; feature support varies by runtime. |
| **VRM 1.0** | Open humanoid avatar format built on glTF; **each model carries its own licence/permission metadata** | VRM Consortium active; **VRM Add-on for Blender** is MIT, repo pushed 2026-10-19, supports Blender 2.93–5.2 | Humanoid avatars with expression/spring-bone conventions. MToon materials, spring bones and expression metadata are extensions; a general glTF viewer does **not** automatically support them. Requires conversion/baking. Per-model licences must be checked individually. |
| **Spine** | Runtime licence: each user of the product must obtain a Spine Editor licence; redistribution requires the notice | Active, proprietary | High-quality 2D skeletal animation, but **violates the no-paid-tool requirement**. Rejected. |
| **Rive** | Flutter runtime MIT (0.14.11, 2026-08-03, Flutter ≥3.28, all platforms, active); **editor is a proprietary hosted tool** | Active runtime | Excellent for hand-authored animation/state machines. A combinatorial avatar catalog (skin × hair × outfit × accessory) would require manual artboards/properties; not an open-source asset pipeline. Not primary. |
| **DragonBones** | Flutter runtime 0.4.0 (2026-10-15) MIT; repo has **1 star**; original DragonBones editor repo not available at its expected GitHub location during this review | Uncertain editor maintenance; tiny runtime community | Open-source 2D skeletal option, but the maintenance/bus-factor risk is too high for a multi-year school deployment. Not primary. |
| **MakeHuman** | GitHub licence metadata: NOASSERTION; MakeHuman project describes code/assets under separate terms | Last push 2024-08-19 | Realistic human base meshes; not stylized Grade 4 characters, weak modular clothing workflow; would still need Blender and an artist. Screened out. |
| **VRoid Studio** | Proprietary freeware (not open source); exports VRM | Active | Anime-style avatar authoring, but proprietary tool and VRM runtime support is missing (see above). Not selected. |

### 3.3 Current in-app renderer

The existing `AvatarPainter` is code-only: no binary assets, no network, no dependencies, and all option combinations are drawn from IDs. It is the architectural seed of the recommended approach; the issue is art quality, not the mechanism (see `AVATAR_RENDERING_AUDIT.md`).

---

## 4. Comparison

Scores are **1–5, where 5 is best for Q-Tales**. For integration complexity, effort and asset size, **5 means easiest / lowest effort / smallest**. Scores are engineering judgements against the constraints in §2, not marketing claims.

| Criterion | A. Real-time 3D (`flutter_scene`) | B. WebView glTF viewer | C. Blender → pre-rendered 2D layers | D. 2D skeletal (Rive / DragonBones) | **E. Original layered 2.5D vector (Flutter)** |
|---|---|---|---|---|---|
| Visual quality | **5** — true 3D, PBR, real lighting | 4 — good model rendering, WebView chrome/limits | **5** — depends on artist, baked lighting/AO | 4 — strong 2D animation, flat by nature | **4** — designed vector depth (POC target; gate decides) |
| Customization flexibility | **5** — material variants, node toggles, blendshapes | 1 — display-only; no part catalog | 4 — modular part renders; combinations pre-authored | 3 — artboards/state inputs; manual per combination | **5** — every ID combination composited at runtime |
| Flutter integration complexity (5 = simple) | 1 — engine, Flutter GPU flag, build hooks, assets | 3 — drop-in widget, but WebView + platform setup | 4 — just images/layers; asset loader | 3 — runtime package + authored `.riv`/skeletons | **5** — one `CustomPainter` + widget, already integrated |
| Android compatibility | 3 — Impeller/Flutter GPU, unverified on target hardware | 3 — needs Google app/Scene Viewer + ARCore for best path | **5** — ordinary 2D rendering | 4 — Flutter 2D rendering | **5** — ordinary 2D rendering, minSdk 24 |
| Runtime performance | 2 — unmeasured on low-end devices; GPU/thermals | 2 — WebView startup/memory; external app on Android | **5** — static layers/frames, predictable | 4 — lightweight but animation tick cost | **5** — vector draw; one animated preview; static elsewhere |
| Offline operation | 4 — works offline with bundled cooked assets, but needs GPU support | 2 — Android path depends on Google app; web needs bundled JS | **5** — bundled images | **5** — bundled runtime assets | **5** — no assets/network |
| Asset size (5 = smallest) | 3 — GLB + textures typically MBs | 3 — model + JS/WebView overhead | 2 — frames × parts can grow; needs compression/atlas budget | **5** — compact vector/atlas | **5** — ~0 KB assets, code only |
| Development effort (5 = lowest) | 1 — SDK upgrade, engine setup, asset pipeline, profiling | 3 — quick viewer only; not customizable | 2 — Blender artist, rig, render pipeline | 2 — editor authoring per asset | **4** — code + art direction; this round |
| Licensing | 4 — MIT engine; asset licences separate | 4 — Apache-2.0/MIT; Google component terms | **5** — GPL tool, output owned; glTF optional | 3 — Rive editor proprietary; DragonBones uncertain | **5** — original code/art, no third-party assets |
| Long-term maintainability | 3 — pre-1.0, breaking changes, young ecosystem | 2 — platform WebView/Google-app dependency | 4 — static assets, reproducible script | 3 — Rive evolving; DragonBones bus factor | **5** — first-party code, no external runtime |
| **Total /50** | **31** | **27** | **41** | **36** | **48** |

### Reading the table

- **A** would win on raw visual ceiling, but the project cannot use it today without upgrading Flutter (3.41.8 → ≥3.47), enabling Flutter GPU, buying/creating 3D characters, and profiling on real hardware. It also adds a second rendering stack to an offline educational app whose priority is reading content.
- **B** is a *viewer*, not a customization system. Putting the avatar editor inside a WebView that depends on the Google app/Scene Viewer is not acceptable for a school device that may lack ARCore or updated Chrome.
- **C** is the best-looking fallback and has the lowest runtime risk, but it shifts the hard work to an artist/Blender pipeline that does not exist on this project yet.
- **D** is animation-first; combinatorial clothing/hair swapping is manual and the tool licensing/maintenance is a poor fit.
- **E** is the only option that satisfies every hard constraint **today**, keeps the app dependency-free and offline, and can be delivered as a real, reviewable avatar in the application in this round.

---

## 5. Recommendation in detail

### 5.1 Primary — layered 2.5D vector avatar system (current round)

**What changes**

- A designed bust-style character (head, neck, shoulders, chest), not a full-body symbol.
- Modular layers: back hair → garment → neck/head → face → front hair → accessory.
- Six real garment silhouettes (tee, hoodie, collared shirt, pinafore, jacket, polo), not six colours of the same rectangle.
- Five hair constructions (short, spiky, long, braids, curly) with back/front separation, fringe, highlights and correct accessory occlusion.
- Face with expressive eyes (sclera, iris, pupil, two highlights, lids/lashes), brows, nose, smile, ears and blush.
- One consistent light direction (upper-left), soft ambient shading, cast shadows, rim light and fabric/hair highlights.
- Idle animation: breathing, blink and gentle hair sway from a single controller; reduced-motion aware; opt-in so lists and tests stay static.
- A visual editor with named options, mini previews, selected states, large live preview and accessible semantics.
- A typed catalog + renderer adapter so a future Blender/GLB renderer can replace the painter without touching persistence or education logic.

**Why it satisfies the brief**

- Genuine visual change for every option, with consistent proportions and layering.
- Thousands of combinations without hand-authoring each one.
- No paid tools, no cloud, no new dependency, offline by construction.
- True asset/licence simplicity: original code artwork; nothing third-party bundled.
- The POC is reviewable *inside the real app* before catalog/environment expansion (Phase 3 gate).

**Honest limitations**

- It is 2.5D, not a rotatable 3D model. No fake 360° rotation will be offered.
- The quality ceiling is the quality of the vector art code; the client must judge the POC.
- Multiple viewing angles require the Blender fallback.
- Device performance must still be confirmed in Phase 7; web/desktop results are not device proof.

### 5.2 Fallback — Blender → pre-rendered layered 2D

**Trigger:** client rejects the POC's visual quality, or requires true 3D rotation/lighting views.

**Pipeline (reproducible):**

1. Model one original stylized child character in Blender (GPL tool; output owned by the project).
2. Keep a neutral base body and separate hair/outfit/accessory meshes on a shared armature.
3. Bake lighting/AO into textures; use a consistent camera/light rig.
4. Render each modular part as transparent WebP/PNG layers at defined sizes (front and 3/4 views; optional short idle loops as sprite sequences).
5. Composite layers in Flutter using the same `Avatar` IDs and a new renderer adapter.
6. Record source, licence, textures, memory and modification history in the asset manifest.

**Costs/risks:** artist time, Blender install/CI, render script maintenance, frame/part atlas size, and the need to re-render when outfits change. No runtime 3D engine or GPU feature flag.

### 5.3 Conditional — real-time glTF (`flutter_scene`)

Revisit only when **all** of these are true:

- Flutter has been deliberately upgraded to ≥3.47 (with a full regression + device pass).
- Original or properly licensed 3D avatars exist (Blender pipeline + rigged animation clips).
- Flutter GPU is verified on the target Android fleet (not just a flagship/emulator).
- The visual gain justifies the APK/engine size, startup cost and maintenance of a pre-1.0 dependency.

Keep the avatar renderer behind an adapter so this remains a contained swap, not an education-engine rewrite.

---

## 6. Architecture implications (renderer-independent)

```
Avatar model + stable IDs            (existing app_models.dart)
        │
        ▼
Avatar catalog + labels/fallbacks    (new, typed)
        │
        ▼
Avatar renderer adapter ─────────────┬── VectorAvatarRenderer (this round)
        │                            ├── (future) BlenderSpriteRenderer
        │                            └── (future) SceneAvatarRenderer
        ▼
AvatarView widget + animation layer  (blink/breath; reduced-motion aware)
        │
        ▼
Editor UI ──► LearningState ──► save (versioned, per-learner)
```

Rules:

- The renderer never owns scoring, progression, rewards or save logic.
- Unknown IDs fall back deterministically; a renderer failure must not block reading or corrupt data.
- Animation is opt-in, bounded and disposable; static surfaces do not create controllers.
- Asset loading/caching (if the Blender path is adopted) lives behind the renderer adapter, not in the editor.

---

## 7. Licensing and asset intake

**This round:** all new avatar artwork is original vector code written for Q-Tales. No third-party avatars, textures, models or animation data are added. The app's existing fonts remain under the SIL Open Font License (see `ASSET_CREDITS.md`).

**For any future asset (required before merge):**

| Field | Required |
|---|---|
| Source URL / creator | Yes |
| Licence + licence text/version | Yes |
| Attribution required? | Yes/No + exact text |
| Commercial/redistribution allowed? | Yes/No (must be yes) |
| Original format / export format | e.g. `.blend` → `.glb` / `.webp` |
| Texture dimensions + estimated memory | Yes |
| Modifications made | Yes |
| Offline bundling permitted? | Yes |

Specific cautions verified in this review:

- **Blender:** GPL applies to the tool/source, not to the artwork you create; `.blend` files you author are yours. Bundling Blender itself is not required.
- **glTF:** open, royalty-free specification; individual models/textures still need their own licence.
- **VRM:** open format, but **per-model licences differ**; MToon/spring-bone/expression extensions need baking/conversion for general glTF renderers.
- **Rive:** runtime is MIT; the editor is proprietary and not an open-source asset pipeline.
- **Spine:** runtime licence requires each user to obtain a Spine Editor licence — incompatible with the project's no-paid-tool rule.
- **`model_viewer_plus`:** Apache-2.0 package, but on Android it hands rendering to the Google app/Scene Viewer; the overall experience is not fully self-contained.
- Do not assume a free download is redistributable; record the licence of every model, texture, font and sound.

---

## 8. Risks and mitigations

| Risk | Likelihood | Mitigation |
|---|---|---|
| Vector art still looks flat / not premium | Medium | Phase 3 gate with real screenshots; iterate on lighting/layers before expanding the catalog; Blender fallback ready |
| Client expects true 3D rotation | Medium | Document the 2.5D limitation up front; do not fake rotation; offer Blender fallback with cost/time |
| Animation costs frames / battery | Low | One controller, only on the editor preview; static by default everywhere else; reduced-motion support |
| Editor layout breaks with large text/tablet | Medium | Responsive layout, horizontal/wrapped option groups, test at phone + tablet + 1.5× text scale |
| Saved IDs/custom combos break | Low | Keep IDs, fallbacks for unknown values, save round-trip tests, migration untouched |
| Future 3D swap leaks into education logic | Low | Renderer adapter boundary; no scoring/save code in renderers |
| Third-party licence violation | Low (no assets now) | Asset intake checklist + `ASSET_CREDITS.md` updates before any asset lands |

---

## 9. Phase 3 proof-of-concept gate

**Deliverable:** the new renderer running in the actual app, with a live animated preview and a redesigned editor, captured from the built web app.

**POC must demonstrate:**

- One complete character with appealing proportions and expressive face.
- All 5 skin tones, 5 hairstyles, 6 outfits and 5 accessories selectable with correct layering.
- Idle breathing + blinking (+ subtle hair movement), non-blocking.
- Customization persists and remains separate per learner.
- Existing educational flows/tests unaffected.
- Fresh before/after screenshots and a written limitations note.

**Gate:** the client reviews the actual rendered result and approves the visual direction before Phase 4/5 expansion (more outfits/hair, environments, reaction animations).

---

## 10. Sources checked

- pub.dev API (latest versions, publish dates, SDK constraints, platform/licence tags):
  `flutter_scene`, `three_js`, `flutter_gl`, `flutter_vrm`, `model_viewer_plus`, `flutter_3d_controller`, `rive`, `dragonbones_flutter`.
  - https://pub.dev/api/packages/flutter_scene
  - https://pub.dev/api/packages/three_js
  - https://pub.dev/api/packages/flutter_gl
  - https://pub.dev/api/packages/flutter_vrm
  - https://pub.dev/api/packages/model_viewer_plus
  - https://pub.dev/api/packages/flutter_3d_controller
  - https://pub.dev/api/packages/rive
  - https://pub.dev/api/packages/dragonbones_flutter
- GitHub repositories (last push, archive status, licence, stars):
  - https://github.com/bdero/flutter_scene
  - https://github.com/Knightro63/three_js
  - https://github.com/wasabia/flutter_gl
  - https://github.com/omchiii/model_viewer_plus.dart
  - https://github.com/rive-app/rive-flutter
  - https://github.com/RafaelBarbosatec/dragonbones_flutter
  - https://github.com/saturday06/VRM-Addon-for-Blender
- Blender licence and artwork ownership: https://www.blender.org/about/license/
- VRM format/consortium: https://vrm.dev/en/
- Spine runtime licence: https://esotericsoftware.com/spine-runtimes-license
- glTF 2.0 specification: https://registry.khronos.org/glTF/specs/2.0/glTF-2.0.html
- Project baseline: `planning/AVATAR_RENDERING_AUDIT.md`; Flutter 3.41.8 `FlutterExtension.kt:26` (minSdk 24); `pubspec.yaml`.

---

## 11. Final recommendation

Proceed with **E — the original layered 2.5D vector avatar system** for the Phase 3 proof of concept, because it is the only approach that satisfies the project's SDK, offline, web, cost, licensing and performance constraints today while still delivering a substantial visual upgrade. Keep **C — Blender pre-rendered layers** as the approved fallback for true dimensional art, and treat **A — `flutter_scene` real-time 3D** as a future option gated on a Flutter upgrade, original 3D assets and physical-device verification.
