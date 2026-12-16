# Q-Tales Visual Asset Inventory
**Date:** 2026-11-09  
**Project:** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3`  
**Policy:** No copyrighted/unlicensed/watermarked/paid-subscription assets. No runtime remote image downloads. All integrated assets must be verifiable, licensed appropriately for educational use, bundled locally, and offline-capable.

## 1. Currently bundled/integrated assets (verified in project)

| Asset | Source | Author / origin | License | Attribution | Local location | Modifications |
|---|---|---|---|---|---|---|
| Baloo 2 variable font | Google Fonts distribution / bundled font file in repo | Ek Type (Baloo 2) | SIL Open Font License 1.1 (bundled) | OFL text bundled | `assets/fonts/Baloo2-Variable.ttf`, `assets/fonts/OFL-Baloo2.txt` | None known; used as display/heading font |
| Nunito variable font | Google Fonts distribution / bundled font file in repo | Vernon Adams, Cyreal, Jacques Le Bailly (Nunito) | SIL Open Font License 1.1 (bundled) | OFL text bundled | `assets/fonts/Nunito-Variable.ttf`, `assets/fonts/OFL-Nunito.txt` | None known; used for body/reading/UI text |
| Q-Tales ambient/correct/incorrect/tap/celebrate audio | Project-local audio files | Project-created/bundled for Q-Tales (verify provenance in project history before external redistribution) | **NEEDS VERIFICATION** for external redistribution; treated as project-local bundled assets | Document project audio provenance if distributing outside project | `assets/audio/*.wav` | As bundled |
| Q-Tales welcoming mascot (reading adventurer) | Original code artwork | Created for Q-Tales project (2026-11-09) | Original project asset/code artwork (project use permitted); obtain owner permission for reuse outside project | None required in-app beyond this inventory | `lib/ui/q_tales_mascot.dart`, `assets/mascot/README.md` | N/A (original) |
| Environment/story illustrations (map, story panels, thumbnails) | Flutter `CustomPainter` / local illustration widgets | Q-Tales project code (original/generated in-app drawing) | Original project code/artwork | None required | `lib/ui/illustration_view.dart`, `lib/ui/adventure_map_view.dart`, `lib/ui/game_art.dart`, `lib/ui/game_thumbnails.dart`, `lib/ui/opening_sequence.dart`, `lib/ui/storybook_background.dart`, etc. | Iterative project modifications |
| UI icons | Flutter Material Icons (SDK) | Google / Flutter SDK | Apache 2.0 (Flutter/Material icon set as provided by SDK) — verify per SDK distribution terms | As per Flutter/Material terms | Flutter framework (no separate bundled icon font added beyond Material) | None |
| Session/story/game content JSON | Project content files | Project curriculum/content (DepEd-aligned source material as documented elsewhere in repo) | Project content; verify redistribution rights separately | N/A | `assets/sessions/*.json`, `assets/stories/*` | Content managed in project |

## 2. External resource evaluation (requested sources) — **no new packs integrated in this pass**

> **Honesty note:** The requested sources were considered against Q-Tales’ needs. **No new Kenney, OpenGameArt, or Lucide asset packs were downloaded/integrated** in this pass because each selected file/pack must have a verifiable per-asset/per-pack license, local bundling, and integration testing. Adding unverified assets would violate policy.

| Resource | Candidate use | Access/licensing note (verify before integration) | Status |
|---|---|---|---|
| Kenney UI Pack / Nature Kit / Tiny Town / characters / icons — https://kenney.nl/assets | UI elements, nature/adventure decor, game icons | Kenney states UI Pack is CC0 on its page; **verify license for each specific pack** before use (packs may differ). Bundle locally; record pack name/URL/author/license in this inventory. | Evaluated only; **not integrated** |
| OpenGameArt — https://opengameart.org/ | Nature/storybook/characters/decor/game art | **Licenses vary per asset** (CC0, CC-BY, CC-BY-SA, GPL, etc.). Must check each asset’s page; record author/URL/license/attribution. Avoid incompatible/copyleft obligations unless accepted. | Evaluated only; **not integrated** |
| Google Fonts — https://fonts.google.com/ | Headings/body/buttons | Baloo 2 and Nunito (OFL) already bundled locally — satisfies requirement. Additional fonts only if license verified and bundled. | **Satisfied by existing bundled OFL fonts** |
| Lucide — https://lucide.dev/ | Consistent UI icons | Open-source icon set (typically ISC for Lucide packages) — verify current license/version before adding dependency/assets. App currently uses Material Icons via Flutter; adding Lucide requires justification and dependency review. | Evaluated only; **Material Icons retained** (no unnecessary dependency added) |
| Flutter capabilities | Layouts, CustomPainter illustrations, gradients, shadows, transitions, lightweight animation | Flutter SDK | **Used/preferred** |

## 3. Integration checklist for any future external asset
Before adding an asset, record:
1. Asset/pack name and exact source URL
2. Author/creator
3. Exact license and version/date checked
4. Attribution requirements (in-app/about screen/inventory)
5. Local path under `assets/` and `pubspec.yaml` entry
6. Modifications made
7. Image optimization (dimensions/size) and offline confirmation
8. `flutter analyze`/`flutter test` after integration

## 4. Optimization notes
- Fonts/audio are bundled; review audio sizes if APK size becomes a concern.
- CustomPainter illustrations avoid bitmap download/duplication and work offline.
- Avoid adding large unoptimized raster packs; prefer vector/code art or optimized local images.
