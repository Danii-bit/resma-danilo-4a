# PILOT_PERFORMANCE_BASELINE.md

## Project
- **Root:** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3`
- **Date:** 2026-11-07
- **Version:** 1.0.0+1 (from `pubspec.yaml`)
- **Flutter:** 3.41.8 (stable), Dart 3.11.5

## Test Environment (actual measurements)
- **Platform:** Flutter Web (profile build served locally; headless Chromium via Playwright harness)
- **Viewport:** 390x844 (mobile), deviceScaleFactor 2
- **Build mode for web benchmarks:** Profile (as used in prior automated runs)
- **Android hardware:** **NOT TESTED** (no APK installed, no device connected). Web measurements must not be treated as Android performance.

## Methodology
- Automated Playwright scripts navigated the full learner journey (Map → Session → Games tab → open game → interaction → result) across Sessions 1–8.
- **Game Launch latency (reported):** Time measured in the benchmark script from initiating game open flow to completion of the scripted wait after opening (includes navigation/waits in the harness; see limitations).
- **Interaction latency (reported):** Time from scripted click to completion of a short wait after interaction (includes harness timing and intentional UI feedback/animation windows).
- Measurements are **harness/script-based**; they approximate user-perceived flow but are not equivalent to frame-level input-to-photon profiling.
- Source logs: `review/performance_log.json`, `review/INTERACTION_LATENCY_DEEP_DIVE.md`.

## Baseline Measurements (Flutter Web, profile harness)

| Metric | Min (ms) | Median (ms) | Avg (ms) | P95 (ms) | Max (ms) | Trials |
|---|---:|---:|---:|---:|---:|---:|
| Game Launch (harness) | 3021 | 3037 | 3045 | 3149 | 3149 | 8 |
| Interaction (harness) | 511 | 516 | 517 | 547 | 547 | 8 |
| Session Total (harness) | 8577 | 8607 | 8639 | 9052 | 9052 | 8 |

### Per-session (from performance_log.json)
- **Launch:** 3149, 3039, 3037, 3021, 3046, 3035, 3028, 3045 ms (S1–S8)
- **Interaction:** 547, 516, 518, 511, 515, 514, 517, 518 ms (S1–S8)

## Interpretation (evidence-based)
- **~3.0s launch:** Consistent across sessions; attributed in prior analysis to engine/screen initialization, asset/JSON loading, and harness navigation waits. No session-specific spike observed.
- **~517ms interaction:** Consistent; prior code inspection noted intentional animation/transition timing (e.g., `QTalesType` slow duration ~400ms referenced in deep dive) contributing to perceived feedback window. This is not isolated as a rendering bottleneck from these measurements alone.
- **Stability:** No degradation across S1–S8 in the harness run.

## Limitations
- Web/profile harness timings ≠ Android release/device timings.
- Harness includes fixed waits (`waitForTimeout`) and scripted navigation; not a pure input-to-feedback micro-benchmark.
- No frame build/raster traces, no Android memory/CPU profiling, no physical device measurements.
- p95/median with 8 trials are indicative only.

## Recommendations for targeted optimization (pre-change)
- Investigate only with measurable evidence: unnecessary rebuilds in hot paths, redundant JSON/asset parsing on repeated opens, blocking synchronous work on UI thread.
- **Do not** remove meaningful animations/feedback to reduce numbers.
- Re-measure after any change; revert if no improvement or regressions occur.
