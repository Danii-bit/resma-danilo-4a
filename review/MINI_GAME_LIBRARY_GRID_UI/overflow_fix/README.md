# Mini-Game Library Bottom Overflow Fix

## Cause
- S7 (Barangay Mission Board / Helping Our Barangay) and S8 (The Story Treasure Quest / Learning About Our Place) have longer titles that can wrap to 2 lines each. The previous grid aspect ratios and text/illustration flex split left ~5.5px insufficient vertical space in the text area at certain widths.

## Fix (no clipping, design preserved)
- `lib/screens/games_screen.dart`:
  - Increased card height by lowering grid `childAspectRatio` responsively (`w<360: 0.76`, `<420: 0.80`, `<600: 0.84`, `>=600: 0.82`) so all 8 cards remain consistent and fit content.
  - Rebalanced card internals to give text room while keeping illustration prominent: illustration panel `flex 11 -> 10` (margin bottom reduced), text area `flex 8 -> 9` with tighter vertical padding (`fromLTRB 10,2,10,8 -> 10,2,10,6`, gap `3 -> 2`, story title line height `1.2 -> 1.15`).
  - Preserved 2-column grid, illustrations/icon sizes, colors, borders, shadows, titles, session indicators, tap behavior, and overall approved design.

## Validation
- `flutter analyze`: No issues found.
- `flutter test test/minigame_library_access_test.dart`: 7/7 passed, including no-overflow/render-exception checks at 360x740, 390x844, 430x932, 1280x800 and scroll-through checks.
- Browser: inspect Games > Mini-Game Library at mobile/responsive widths and confirm S7/S8 fully visible with no `BOTTOM OVERFLOWED`/RenderFlex warnings. Capture genuine corrected screenshot to `review/MINI_GAME_LIBRARY_GRID_UI/overflow_fix/`.
