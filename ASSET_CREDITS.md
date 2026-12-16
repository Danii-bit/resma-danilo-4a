# Asset and Content Credits — Q-Tales (Flutter)

## Bundled third-party files

| Asset | Creator | Source | License |
|---|---|---|---|
| `assets/fonts/Baloo2-Variable.ttf` | The Baloo 2 Project Authors (EkType) | Google Fonts (`google/fonts`, `ofl/baloo2`) | SIL Open Font License 1.1 |
| `assets/fonts/Nunito-Variable.ttf` | The Nunito Project Authors (Google) | Google Fonts (`google/fonts`, `ofl/nunito`) | SIL Open Font License 1.1 |
| `assets/fonts/OFL-Baloo2.txt` | The Baloo 2 Project Authors | Google Fonts | SIL Open Font License 1.1 (copyright notice + licence text) |
| `assets/fonts/OFL-Nunito.txt` | The Nunito Project Authors | Google Fonts | SIL Open Font License 1.1 (copyright notice + licence text) |

The SIL Open Font License permits use, modification and redistribution, including embedding in an application, provided the copyright notice and license notice are retained. Full text: https://openfontlicense.org

**As of 2026-10-21 the two licence texts are bundled as assets and registered with
Flutter's `LicenseRegistry`, so they can be read inside the app under
**Settings → Licences**. (Previously the font files shipped without them, which
OFL section 2 does not allow.)

These two fonts are the **only** third-party files in the application.

## Story content

`assets/stories/*.json` are copied verbatim from the verified AppDev_v2 (Godot) reference project. They are prototype/placeholder content and are explicitly marked as such in the source JSON (`is_placeholder`, `placeholder_note`). Client-supplied legend material and any future illustrated artwork must be recorded here with its license and attribution.

## Original code artwork

Avatar, scenery and illustration work is original procedural drawing written for this project. No ripped, extracted or unlicensed game assets are used.

### Avatar rendering POC (2026-10-21)

The avatar characters (skin, hairstyles, hair colours, garments, accessories,
faces) are drawn entirely by `lib/ui/avatar_painter.dart`, a `CustomPainter`
written for this project. They ship as **code, not files**: there is no sprite
sheet, no texture, no 3D model and no font tied to the avatar system, so the
avatar artwork adds **0 KB** to the download and carries no third-party
licence, attribution requirement or export step.

- Source: original work in this repository.
- Licence: the same licence as the rest of the project code.
- Format: vector paths painted at runtime (resolution independent).
- Memory cost: no image surfaces, no texture memory; only the painter's path
  objects, which are rebuilt per frame while an avatar animates.
- Export workflow: none required. If a raster export is ever needed it is a
  screenshot of the running app, and the resulting file would be recorded here
  with its creator and licence.
- Attribution: none required (original work).