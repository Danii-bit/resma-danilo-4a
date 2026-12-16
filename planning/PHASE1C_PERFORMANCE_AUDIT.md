# Phase 1C — Performance Audit: Q-Tales AppDev_v2

This audit did not modify AppDev_v2 and did not generate an APK. It records verified source and artifact observations plus a baseline plan. Runtime profiling results are not fabricated.

## 1. Measured artifacts and configuration

### 1.1 Verified APK size

Measured from the existing build directory:

| Artifact | Bytes | Approx MiB |
|---|---:|---:|
| `build/Q-Tales-Client-Universal.apk` | 79,414,097 | 75.74 |
| `build/Q-Tales-Client-Universal.BASELINE.apk` | 79,414,097 | 75.74 |
| `build/Q-Tales-Universal.apk` | 79,389,326 | 75.72 |
| `build/Q-Tales-Client-ARM64.apk` | 27,664,925 | 26.38 |

Conclusion: the reported 75.74 MB universal baseline is reproduced by the existing Universal artifact. This figure should be treated as the Godot/GL-compatibility baseline in Universal form. A single-architecture update will use the ARM64 artifact or a new measurement.

### 1.2 Export configuration observations

From `export_presets.cfg`:
- Renderer remains `gl_compatibility` (project and mobile method).
- Universal preset includes armeabi-v7a, arm64-v8a, and x86_64.
- `export_filter=all_resources`.
- Exclude filter removes `tools/*`, `docs/*`, `build/*`, `*.md`.
- `compress_native_libraries=false`.
- `use_gradle_build=false`.
- No internet or storage permissions.
- User data backup is disabled.
- Splash/boot icon slots are currently blank.

Source observation: because `exclude_filter` incorrectly excludes `*.md`, all markdown under `data/` would also be removed if present; in this project markdown is only docs/credits, so functional impact appears limited. It must be rechecked in Flutter release configuration.

## 2. Source-level observations

### 2.1 Frame loop usage

Measured static counts across 59 GDScript files:
- `_process`: 39 occurrences
- `_physics_process`: 0 occurrences
- `_draw`: 64 occurrences
- `queue_redraw`: 47 occurrences
- `instantiate()`: 0 direct calls listed
- source line total: 20,952 lines

High-risk redraw surfaces:
- `scripts/ui/visuals/map_terrain.gd`: map canvas painter.
- `scripts/ui/visuals/map_markers.gd`: animated layer.
- `scripts/ui/avatar/avatar_view.gd`: procedural avatars with idle breathing.
- `scripts/ui/illustration_view.gd`, `world_backdrop.gd`, `page_frame.gd`, `rq_widgets.gd`.
- `scripts/games/game_art.gd`: procedural game art and diorama downsample.

Observed mitigations:
- README and source indicate `_draw` throttling in the range of 12–30 fps for custom controls.
- Map terrain is static and never repainted per frame.
- Map markers use a separate animated layer.
- World backdrop is painted once and does not animate.
- Visual_check documents backdrops and layers.

Potential risk:
- On weak Android devices, many simultaneous procedural draws, card shadows, and the map canvas can still create frame-time spikes. This is an inference, not a measured result.

### 2.2 Transition and scene management

`SceneRouter.go()`:
- Uses `change_scene_to_file()` for every route.
- Uses frame-stepped fade (`lerpf` over 0.16 and 0.20 seconds).
- Queues pending navigation requests when busy.
- Plays music mood on every navigation.

Observation: scene swaps instantiate the new scene and leave it to Godot to clean up the prior one. This can produce allocation spikes and transient memory growth on map-heavy screens.

Potential risk:
- Repeated navigation through the full flow can accumulate scene resources if any script caches autoload/resource pools.
- Transition requests while busy are deferred rather than dropped, reducing dropped taps but potentially increasing queue latency.

### 2.3 Rendering / 2.5D

No 3D nodes are involved. The 2.5D impression comes from procedural painting. Main cost vectors are:
- Adventure map: distant vista, ground, biome tints, river, human traces, winding roads, hundreds of painter-sorted props, vignette, leaf frame.
- Illustrations: vignette diorama per location card.
- Page/world backdrops across all hubs.
- Avatars: procedural gender/hair/skin/outfit/accessory and animation.
- Particles-like effects: feedback bursts, confetti, sparkles, drifting bits.

These are likely manageable on modern devices if throttled, but no FPS evidence is available from this audit.

### 2.4 Audio synthesis

Audio is generated at runtime:
- `music_kit.gd` renders PCM AudioStreamWAV loops on demand.
- SFX are synthesized tones.

Potential risk:
- Runtime audio generation may consume CPU at screen transitions or when moods change.
- Flutter should consider pre-rendered audio assets if performance targets are missed, but preserve license/cost tradeoff.

### 2.5 Save and autosave

- `SaveManager._process` runs every frame (only returns early when not dirty).
- Debounced autosave delay is 0.35 seconds.
- Flush serializes the whole state to JSON and writes it twice.
- No async background I/O in Godot (file writes on the main thread).

Potential risk is functional as well (F-B-002).

### 2.6 Asset load / export

- All non-excluded resources bundled in the export.
- Font files are the only non-code assets (Baloo2 ~683 KB, Nunito ~277 KB).
- No imported textures or audio assets.
- The procedural approach explains the absence of large bitmaps, though engine binaries and native libraries dominate APK size.

Likely APK-size breakdown was not measured; only the whole artifact size is known.

## 3. What was not measured

The audit did not launch Godot, so the following are not measured:
- Cold startup or warm startup.
- Frame time / FPS on portrait or landscape.
- Memory consumption during five or more screens.
- Scene-transition latency.
- Extended gameplay frame-time spikes.
- Memory leak confirmation after repeated transitions.
- Release-vs-debug renderer behavior.
- Exact native library breakdown.
- Deferred audio synthesis cost.

The repository includes a reverse-engineered profiling entry point, `tools/perf_probe.gd`, which is designed to measure map, activity, and three mini-game screens for 240 frames. It is evidence of the intended measurement method but was not run here to avoid project/cache side effects.

## 4. Baseline and acceptance plan

For every phase from here forward:
- Record the exact device model, Android version, Godot version (for the legacy reference only), and engine details.
- Measure at least:
  - cold startup to first usable screen
  - warm startup from recent background
  - median frame time and 95th percentile during map, activity, and one game
  - memory at idle, after one complete story, and after six transitions
  - transition latency from button tap to interactive screen
  - APK size by ABI
- Test the same scenarios on equivalent builds.
- For Flutter, profile in release/profile mode, not debug.
- Do not declare improvement without a reproducible comparison.

Suggested starter thresholds to refine after device profiling:
- Median frame time no worse than legacy on the same device/scenario.
- 95th percentile frame time reduction or at least no regressions on repeated scene transitions.
- No unbounded memory growth across six transitions and one complete story.
- Cold startup under a defined user-approved target after preliminary measurements.
- Universal or single-arch APK size below the relevant Godot artifact where feasible, but not at the expense of dropping content or fonts.

## 5. Performance-related risks to carry into Flutter

- Porting every procedural `_draw` routine verbatim as a CustomPainter could reproduce the same frame cost. Rendering should be profiled component by component.
- Procedural scenery should remain throttled. Static surfaces should cache (e.g., `PictureRecorder` or Canvas layers) rather than redraw per frame.
- Game canvases should pause when off-screen or when the app loses focus.
- Scene transition instancing must be bounded and profiled.
- Save serialization should be backgrounded.
- The initial content bundle includes 8 placeholder stories; adding client legends later must not reintroduce oversized textures without a size review.
- Flutter's Raster thread must not be overloaded by avatar customization combinations.

No conclusive explanation of the reported Godot lag is being claimed in this audit. The source-level risks are hypotheses requiring measurement.
