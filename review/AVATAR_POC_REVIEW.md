# Avatar Rendering POC Review — Q-Tales (AppDev_v3)

Date: 2026-10-21
Scope: Phase 3 proof of concept from `planning/AVATAR_RENDERING_AUDIT.md` and
`planning/AVATAR_RENDERING_TECHNOLOGY_REVIEW.md`.
Gate: the client reviews the **actual rendered result** before the catalogue or
the environments are expanded.

Status: **built and verified on the host; waiting for client visual approval.**

---

## 1. What was delivered

| Piece | Where | Notes |
|---|---|---|
| Layered 2.5D renderer | `lib/ui/avatar_painter.dart` | Code only. No images, no fonts, no third-party assets. One shared light direction (upper-left). |
| Option catalogue (single source of truth) | `lib/ui/avatar_catalog.dart` | Ids, labels, swatches and safe fallbacks for 5 skins, 5 hair styles, 6 hair colours, 6 outfits, 5 accessories. |
| Visual editor | `lib/screens/avatar_screen.dart` | Live animated preview, named option tiles, "Surprise me", accessible semantics, sticky save bar. |
| Idle animation | `AvatarView(animate: true)` | 5.2 s breathing cycle, periodic blink, tiny sway. Static by default; honours `MediaQuery.disableAnimations`. |
| Persistence | `lib/state/learning_state.dart` (unchanged) | Same ids, same save format, per-learner separation, mirrored into the player slot. |
| Profile labels | `lib/screens/profile_screen.dart` | The learner list now shows "Braids hair • Star Pin" instead of raw ids. |

No new dependency was added. The renderer is pure Dart + `CustomPainter`, so it
is offline-first, crisp at every size, and costs 0 KB of assets.

## 2. What the proof of concept had to show

1. A **complete character** — head, face, hair, neck, body, garment, accessory.
2. **Multiple** skins, hairstyles, hair colours, clothing and accessories.
3. **Idle animation** that does not cost anything when it is not wanted.
4. **Persistence** across the editor, the player slots, the learners and a
   save/reload round trip.
5. No clipping, no floating accessories, no broken hair, no mismatched
   proportions.

All five are implemented and verified (section 4).

## 3. Evidence (real rendering, not mock-ups)

### 3.1 The full option matrix

`C:\Users\Teacher\AppData\Local\Temp\opencode\avatar_sheet_final.png` — every
skin, hairstyle, outfit, accessory and hair colour rendered by the shipped
painter in one sheet (27 combinations, 168 px each).

### 3.2 The app itself (Chrome, 390×844, device scale 2)

Captured with `review/capture_avatar_run.py` against the release web build
(`flutter build web --release`, served over HTTP on 127.0.0.1:8098):

| Screenshot | What it shows |
|---|---|
| `review/screenshots/a01_welcome.png` | Welcome screen of a fresh install |
| `review/screenshots/a02_pair_setup.png` | Pair setup before the editors |
| `review/screenshots/a03_avatar_editor_default.png` | Editor, default look: preview card, summary line, skin swatches, sticky "Next Reader" bar |
| `review/screenshots/a04_avatar_editor_styled.png` | Reader 1 styled: Rich Cocoa + Braids (Chestnut) + Trail Jacket + Star Pin, with the live preview and the summary line "Rich Cocoa • Braids hair • Trail Jacket" |
| `review/screenshots/a05_avatar_editor_options.png` | The option tiles (mini avatars per hairstyle, colour swatches, selected tiles outlined) |
| `review/screenshots/a06_avatar_editor_reader2.png` | Editor for reader 2 |
| `review/screenshots/a07_avatar_editor_reader2_styled.png` | Reader 2 styled: Golden Amber + Long (Auburn) + Plum Pinafore + Coral Bow |
| `review/screenshots/a08_map_avatars.png` | Both readers standing at the camp on the adventure map |
| `review/screenshots/a09_profile_avatars.png` | Profile: both learners with their own avatars and friendly labels |

### 3.3 The gate

The client is asked to look at section 3.2 (and the option matrix) and answer
one question:

> Do the new characters look right for Q-Tales — and may the catalogue and the
> environments be expanded on this basis?

**The expansion (more outfits, more accessories, themed backgrounds per story)
has not started.** It waits for that answer, because the art direction of the
character decides how those backgrounds should be painted.

## 4. Verification

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| `flutter test` | 94/94 passing (19 new avatar tests) |
| `flutter build web --release` | Succeeds |
| New test file | `test/avatar_render_test.dart` |
| AppDev_v2 | Untouched (read-only reference, re-verified) |

New tests cover:

- catalogue integrity (unique ids, every id resolvable, no empty labels);
- fallback behaviour for hand-edited saves (`safeSkin`, `safeOutfit`, … and
  `AvatarCatalog.sanitize`);
- the renderer painting **every** skin × hairstyle × outfit × accessory
  combination (750) plus every hair colour on every hairstyle, without an
  exception;
- `shouldRepaint` only firing on a visible change;
- animation: static by default, a live frame loop when asked for, and no frame
  loop under reduced motion;
- the editor: all sections present, tapping an option updates the preview
  summary, "Next Reader" saves the look to the player, a hand-edited save falls
  back to known ids, and the option tiles expose a labelled button semantic;
- persistence: a learner keeps their own avatar, saving mirrors into the
  matching player slot only, and an avatar survives a save/reload round trip.

## 5. Defects found by looking at the rendered result (and fixed)

The first render was reviewed as an image, not as code. These were real
problems, all fixed before this review:

| Seen in the render | Cause | Fix |
|---|---|---|
| Pale grey ribbons floating beside long hair | Strand highlights were drawn exactly on the hair edge, so they read against the cream page | Highlights moved inside the hair mass and softened |
| A translucent "veil" over the left cheek | The face-framing lock crossed the eye corner in a lighter tone | Lock pulled outward, darkened, and given a soft cast shadow on the cheek |
| Long neck, collar looked like a necklace | Torso top sat low; the crew neckline was a stroke arcing below the neck | Torso raised, neck shortened, neckline rebuilt as a band that hugs the neck base |
| Pinafore looked like a bottle on a shawl | The "square neckline" was a bright rounded box floating on the chest | Blouse rebuilt in sage green with a cream lace collar over the bib |
| Puffed blouse sleeves floating like balloons | Sleeves were separate circles outside the body | Sleeves removed; the garment is now one silhouette |
| The body had no arms | The torso was one bell shape | Torso rebuilt with shoulders and two short sleeves that run under the body, so no background can leak between arm and torso |
| White slashes between shoulder and sleeve | The rim-light stroke was drawn for the old silhouette | Rim light moved to the cheek and the outer arm |
| Cap read as a headband | The brim was a thin cream line | Brim rebuilt as a deep teal band with a warm edge, gold star on the crown |
| Hair showed flat triangular facets | Side-part highlights were filled wedges | Replaced with soft round-capped strokes |
| Braids looked like beads | Separate ovals with arcs | One continuous plait with woven chevrons, tie and tail |

## 6. Decisions taken in this round

Recorded in `planning/DECISION_LOG.md` as D-051 … D-057.

## 7. Still open (unchanged blockers)

- **Client visual approval** of section 3.2 — the gate for this phase.
- **Physical Android measurements** (Phase 7). Nothing in this document is a
  device performance claim; the numbers here are host test results only.
- **Real TTS listen-through** on a device (D-049).
- **Filipino/Cebuano meanings** — still waiting on client translations.
- **Release APK** — still needs explicit authorisation and a keystore decision.
- **Blender fallback pipeline** — Blender is not installed on this host, so the
  fallback path in the technology review is unproven; the primary path
  (original vector art) is what ships.

## 8. Licensing and assets

No new asset files were added. Every pixel of the character is drawn by
`AvatarPainter` from code in this repository, so there is nothing to license,
nothing to attribute and 0 KB of download for the avatar system. See
`ASSET_CREDITS.md`.
