# Open-Source Asset Inventory — Q-Tales Mini-Game Library Visual Upgrade
**Date:** 2026-11-09  
**Project:** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3` only (`AppDev_v2` not accessed). No APK generated.

## 1. Resource discovery / selection (as requested)
| Source | Evaluated for | Decision | Notes |
|---|---|---|---|
| **Kenney Game Assets** (https://kenney.nl/assets) — UI Pack, 2D/puzzle/educational, backgrounds, buttons/panels, icons, characters, rewards | Mini-game cards, UI panels, feedback/reward art | **Not bundled as external binary packs in this pass** | Kenney assets are generally CC0 per Kenney licensing FAQ; individual pack license files should be verified before bundling. In this constrained environment, reliable download/extraction and per-file license verification of specific packs was not automatable. To meet offline/no-extra-deps/licensing-clarity goals, cohesive visuals were implemented via **original procedural artwork** (below). Kenney packs remain suitable candidates for a future curated import with verified `License.txt` files preserved. |
| **Lucide Icons** (https://lucide.dev/) | Navigation, game controls, status, settings, progress | **Material Icons used (bundled with Flutter SDK)** | Avoided adding `lucide_icons`/`flutter_svg` dependency (no unnecessary deps). Material icons provide consistent sizing/weight and are offline/bundled. |
| **OpenGameArt** (https://opengameart.org/) | Complementary 2D assets | **Not adopted** | License varies per asset (CC0/CC-BY/OGA-BY/etc.). No assets with unclear/attribution-incompatible licenses were used; no scraped/watermarked/paid/unclear assets used. |
| **Flutter/existing packages** | Animations, painters, Material, drag/drop | **Used** | `CustomPainter`/Canvas (procedural art), `AnimatedScale`/`AnimatedContainer`, Material components, existing game mechanics/widgets, `audioplayers`/`flutter_tts` (already present). No Flame/other game engine added. |

## 2. Adopted assets (bundled/local)
### A. Newly created procedural artwork (original, created for Q-Tales in this change)
| Asset | File(s) | Source / Author | License | Attribution required | Modifications | Usage |
|---|---|---|---|---|---|---|
| Official mini-game thumbnails & motifs (8 official games) | `lib/ui/game_thumbnails.dart` | Original work created for Q-Tales (AppDev_v3) | Original / project-owned (no external license encumbrance) | No | N/A (created) | Mini-Game Library cards, game shell header icon |
| S3 Picture Ordering distinct story-event overlays (A arrive, B Sweet reminds quietly “Shh…”, C Meldred helps older visitor find seat, D visitor thanks/heart/peaceful) | `lib/games/picture_order_game.dart` (`_PictureEventPainter`) | Original procedural artwork created for Q-Tales, derived from **authored S3 card descriptions** in `assets/sessions/session_03.json` (not invented) | Original / project-owned (no external license encumbrance) | No | N/A (created); does **not** change descriptions/order/answers/questions/scoring or reveal sequence | Session 3 “Put the Pictures in Order” — visually distinct, story-aligned event cues over existing `church` environment |
| Existing procedural game/storybook painters (retained) | `lib/ui/game_art.dart`, `lib/ui/storybook_background.dart`, `lib/ui/design/storybook_widgets.dart` painters, `lib/ui/illustration_view.dart`, etc. | Existing project code/artwork | Project-owned/existing | No | Word Search cell visual polish; mechanics preserved | In-game surfaces, backgrounds, UI |

### B. Existing bundled assets (pre-existing; preserved)
| Asset | Path | Source/Author (as known in project) | License (file/evidence) | Attribution | Notes |
|---|---|---|---|---|---|
| Baloo 2 variable font | `assets/fonts/Baloo2-Variable.ttf` | Baloo 2 (Google Fonts / Ek Type) | SIL OFL 1.1 | License text bundled | `assets/fonts/OFL-Baloo2.txt` registered in app licenses |
| Nunito variable font | `assets/fonts/Nunito-Variable.ttf` | Nunito (Google Fonts / Vernon Adams et al.) | SIL OFL 1.1 | License text bundled | `assets/fonts/OFL-Nunito.txt` registered in app licenses |
| Font license texts | `assets/fonts/OFL-Baloo2.txt`, `assets/fonts/OFL-Nunito.txt` | SIL OFL texts | SIL OFL 1.1 | Included | Registered via `LicenseRegistry` |
| Audio (ambient/correct/incorrect/tap/celebrate WAV) | `assets/audio/*.wav` | Project-bundled (provenance per project/tools; e.g., `tools/make_music.py` context noted in `main.dart`) | **VERIFY/record author/license in project records if distributing** | As applicable | Offline bundled; no runtime downloads. This audit did not add new audio. |
| Session/story JSON content & illustrations metadata | `assets/sessions/*.json`, `assets/stories/*` | Project educational content | Project-owned/client content | N/A | Not modified in this visual pass |

### C. Icons / UI primitives
| Item | Source | License | Attribution | Notes |
|---|---|---|---|---|
| Material Icons | Flutter/Material (bundled) | As per Flutter/Material/icon font licenses | Included with framework | Used consistently for nav/controls/status/progress |
| No external icon packs added | — | — | — | Avoided unnecessary deps |

## 3. Dependencies added or avoided
- **Added:** none.
- **Avoided (intentional):** `lucide_icons`, `flutter_svg`, Flame, external image/network asset packages — to preserve performance, offline-first behavior, and minimize risk. Visual richness achieved with procedural painting + existing Flutter capabilities.

## 4. Offline-first / performance / compliance
- All visual assets used by this pass are **bundled as code** (painters) or **already bundled** in `assets/`. **No external image URLs, no runtime downloads, no paid APIs, no remote services.**
- Animations are lightweight (`AnimatedScale`/`AnimatedContainer`, short durations) and respect reduced-motion patterns where implemented (`MediaQuery.disableAnimations` used in card press states). No unnecessary continuous animations added.
- **No copyrighted/unlicensed/scraped/watermarked/unclear assets used.** CC0 preference noted for any future Kenney/OpenGameArt imports; attribution-required assets must be credited and recorded before adoption.

## 5. Files changed in this visual pass
- `lib/ui/game_thumbnails.dart` (new, original procedural thumbnails)
- `lib/screens/games_screen.dart` (Mini-Game Library redesign, 8 official games prominent, Practice Mode, independently accessible)
- `lib/games/game_shell.dart` (uses game thumbnail; visual polish)
- `lib/games/word_search_game.dart` (grid cell visual polish; mechanics/keys preserved)
- `review/OPEN_SOURCE_ASSET_INVENTORY.md`, `review/MINIGAME_LIBRARY_VISUAL_ACCEPTANCE_REPORT.md` (this report set)

## 6. Limitations
- External CC0 art packs (Kenney/OpenGameArt) were not physically downloaded/bundled in this pass; license verification must accompany any future curated import.
- Audio file provenance/license should be confirmed in project distribution records (pre-existing, not added here).
- Visible browser screenshots of all required states were **not** automatable in this environment (see acceptance report).
