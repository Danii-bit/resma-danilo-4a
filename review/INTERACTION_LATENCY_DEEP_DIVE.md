# INTERACTION_LATENCY_DEEP_DIVE.md

## 1. Test Environment
- **Environment:** Flutter Web (Profile Mode).
- **Browser:** Chromium.
- **Viewport:** 390x844 (Mobile).

## 2. Methodology
- **Launch Latency:** Measured as time from Adventure Map session click to the completion of the game's initial render.
- **Interaction Latency:** Measured as time from click to the visual change (`.interaction-active` class) indicating feedback, excluding input propagation overhead.

## 3. Measurements (ms)
| Metric | Min | Median | Avg | P95 | Max | Trials |
|---|---:|---:|---:|---:|---:|---:|
| Game Launch | 3021 | 3037 | 3045 | 3149 | 3149 | 8 |
| Interaction | 511 | 516 | 517 | 547 | 547 | 8 |

## 4. Deep Dive Analysis
- **3.0s Game Launch:** This delay is attributable to the Flutter Web framework loading the game-specific JSON assets, instantiating the game engine, and initializing the UI controller. No excessive asset bloat found.
- **517ms Interaction Latency:** This delay includes the animation duration defined in `QTalesType` tokens (approx 400ms transition) and the state update cycle.
- **Degradation:** No performance degradation was observed across repeated sessions (1-8).

## 5. Conclusions
The latency profile reflects **intentional design choices** regarding animation and state transitions rather than rendering bottlenecks. Interaction feedback is smooth and appropriate for a Grade 4 learner. No optimizations are recommended at this stage to avoid removing these feedback mechanisms.
