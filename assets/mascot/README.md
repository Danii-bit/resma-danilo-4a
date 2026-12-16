# Q-Tales Welcoming Mascot Asset

## Character
Permanent Q-Tales welcoming character: a friendly Grade 4 reading adventurer with a warm smile, expressive eyes, waving gesture, open storybook, and adventure-inspired outfit (cap/scarf/satchel style) in Q-Tales colors.

## Role (important)
This mascot is **not** a learner avatar. It greets learners on the opening screen and is visually distinct from learner-selected avatars/profiles.

## Implementation / bundling
- Primary implementation: `lib/ui/q_tales_mascot.dart` (`QTalesMascot`, original Flutter `CustomPainter` artwork).
- Bundled locally as part of the app source/build (offline). No network fetch required.
- Animation: lightweight one-time welcoming motion (wave/blink/gentle bob) when permitted; respects reduced-motion/accessibility settings.

## Source and license
- **Source:** Original artwork created for the Q-Tales project as code-drawn illustration (2026-11-09).
- **License:** Original project asset/code artwork. Permitted for use within this Q-Tales project. No third-party stock character or external image asset was used for the mascot illustration. If reused outside the project, obtain project-owner permission.
