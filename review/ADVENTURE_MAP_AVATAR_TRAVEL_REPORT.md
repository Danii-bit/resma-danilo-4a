# Adventure Map Avatar Travel Animation Report

## Scope
Implemented a one-time avatar journey animation on the Adventure Map in `AppDev_v3` when a newly unlocked session destination becomes available (e.g. Session 1 completed/passed → Session 2 unlocked).

## Files modified
- `lib/state/learning_state.dart`
  - Added persisted `seenMapTravels` (`team.seen_map_travels`) to remember shown unlock journeys.
  - Added `markMapTravelSeen(from, to)` and reset handling in `hardReset()`.
  - Legacy save migration: if `seen_map_travels` is absent, transitions up to the current unlocked story are marked seen to avoid replaying historical unlocks.
- `lib/ui/adventure_map_view.dart`
  - Exposed map layout helpers (`storyMapPosition`, `trailPath`, `trailSegmentPath`) for responsive/path-consistent travel.
  - Added `AdventureMapTravel` request model and optional `travel` input to `AdventureMapView`.
  - Implemented travel animation along the actual connecting trail segment (PathMetrics sampling), subtle bobbing while moving, arrival celebration (glow/sparkles, "We made it!", "Story N is ready to explore").
  - Reduced-motion handling: skips travel animation and moves to immediate arrival/celebration fallback; animation/timers respect map visibility lifecycle hooks.
  - Added travel overlay rendering without changing terrain/route artwork.
- `lib/screens/story_list_screen.dart`
  - Detects genuine unseen unlock transition (`unlockedStory-1 -> unlockedStory`) only when previous session is completed and transition not yet seen.
  - Passes travel request to map and marks it seen on completion; guards against rebuild replay with local handled key.
  - Individual Mode: animates active learner's actual avatar. Partner Mode: animates both configured learner avatars together (distinct, no generic/relationship symbols).
- `test/adventure_map_travel_test.dart` (new)
  - Targeted tests for persistence/legacy behavior, travel rendering/completion, partner avatars, reduced motion fallback, responsive path/position bounds, and no replay when already seen.

## Animation trigger logic
- Trigger candidate: `from = unlockedStory - 1`, `to = unlockedStory`, key `from->to`.
- Conditions: map route visible/active, `unlockedStory >= 2`, `completedStories` contains `from` (genuine progression already achieved), `seenMapTravels` does not contain key.
- Progression authority remains unchanged: `LearningState.recordAttempt()` still controls passing (>= required/80%), completion, and `unlockedStory` advancement; animation never unlocks destinations.
- Completion callback marks travel seen in persisted state (`markMapTravelSeen`) after arrival/celebration finishes (or reduced-motion fallback completes). If interrupted before completion, next opening can handle gracefully by showing once.

## Individual and Partner Mode behavior
- **Individual Mode:** animates the active learner's actual avatar (`visibleStudents.first.avatar`, fallback to player1).
- **Partner Mode:** animates both configured learner avatars (`player1`, `player2`) together with slight offsets so both remain visible/distinguishable.
- Learner appearance/identity preserved; no generic avatars and no heart/relationship indicators added.

## Persistence implementation
- Save schema: `team.seen_map_travels` (list of `from->to` strings), version-compatible additive field.
- Read/write in `LearningState.fromDict/toDict`; cleared in `hardReset`.
- Legacy compatibility: missing field pre-populates all reached transitions (`1->2 ... (unlockedStory-1)->unlockedStory`) to prevent replaying historical unlocks.

## Test results
- `flutter analyze`: **PASS** (`No issues found!`).
- `flutter test test/adventure_map_travel_test.dart`: **PASS** (7 tests).
- `flutter test` (full suite): **PASS** (`00:56 +327: All tests passed!`, 0 failures). Includes existing progression/content/session/game tests plus new travel tests.

## Known limitations
- Travel animation currently visualizes the latest adjacent unlock transition (`unlockedStory-1 -> unlockedStory`). It does not queue/replay multiple historical transitions.
- No genuine browser/device screenshots captured in this environment (cannot be fabricated). Visual confirmation on real browser/device sizes is still recommended.
- Static camp/terrain avatar details in the painted map were not redesigned; travel uses an overlay for the journey feature as specified.
- Arrival celebration is brief and non-blocking visually but uses a timed completion; if the app is closed mid-animation the journey may be shown again on next open until completion is recorded.

## Verification notes
- No APK generation, no device installation, no deployment, no `AppDev_v2` access.
- Existing progression/unlock logic and tests not weakened.
