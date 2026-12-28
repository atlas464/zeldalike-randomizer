# Hanging Canopy (Dungeon 2) starter art assets

Native-resolution pixel art in the chosen art direction. Art direction, palette roles, and usage rules: [ART_DIRECTION.md](../../docs/art/dungeon2/ART_DIRECTION.md).

All PNGs are RGBA, use only colors from the `hanging_canopy` palette, and use alpha 0 or 255 only (no partial transparency). Tiles and props sit on a 16x16 grid with no spacing and no margin. Atlas coordinates below are given as cell (column, row), counted from 0 at the top-left, and as a pixel rectangle.

These are starter and placeholder assets. They are not wired into any scene yet.

## Files

| File | Size (px) | What it is |
| --- | --- | --- |
| `hanging_canopy_tileset.png` | 128x96 | Tileset, 8 columns x 6 rows of 16x16 tiles |
| `hanging_canopy_props.png` | 128x64 | Props, 8 columns x 4 rows of 16x16 cells; some props span several cells |
| `hanging_canopy_palette.png` | 128x80 | Palette swatches, 8 columns of 16x16 cells, in palette index order |
| `hanging_canopy_palette.gpl` | text | GIMP palette, same order, with the key of each color |
| `hanging_canopy_palette.hex` | text | One hex color per line, same order |
| `barkguard_idle.png` | 24x24 | Enemy or boss sprite |
| `lashvine_idle.png` | 32x32 | Enemy or boss sprite |
| `canopy_snapper_idle.png` | 48x32 | Enemy or boss sprite |
| `boughmother_idle.png` | 192x64 | Enemy or boss sprite |

## Importing as a Godot 4.6 TileSet

1. Create a TileSet with **Tile Size** 16x16.
2. Add `hanging_canopy_tileset.png` as a TileSetAtlasSource. Set **Texture Region Size** to 16x16, **Margins** and **Separation** to (0, 0).
3. Props can be a second atlas source from `hanging_canopy_props.png` with the same settings, or placed as Sprite2D regions using the rectangles below.
4. Keep texture filtering on Nearest (the project default is already nearest).

## Tileset atlas (`hanging_canopy_tileset.png`)

| Name | Cell (col, row) | Pixel rect (x, y, w, h) | Notes |
| --- | --- | --- | --- |
| `planks_h_a` | (0, 0) | (0, 0, 16, 16) | walkway planks running left-right, base |
| `planks_h_b` | (1, 0) | (16, 0, 16, 16) | walkway planks running left-right, variant |
| `planks_v` | (2, 0) | (32, 0, 16, 16) | walkway planks running top-bottom |
| `planks_mossy` | (3, 0) | (48, 0, 16, 16) | planks with moss at the edges |
| `planks_broken` | (4, 0) | (64, 0, 16, 16) | planks with a hole showing darkness |
| `deck_edge_n` | (5, 0) | (80, 0, 16, 16) | deck edge facing a gap to the north |
| `deck_edge_s` | (6, 0) | (96, 0, 16, 16) | deck edge facing a gap to the south (dark lip) |
| `deck_edge_w` | (7, 0) | (112, 0, 16, 16) | deck edge facing a gap to the west |
| `deck_edge_e` | (0, 1) | (0, 16, 16, 16) | deck edge facing a gap to the east |
| `trunk_wall` | (1, 1) | (16, 16, 16, 16) | giant trunk bark, room boundary |
| `trunk_base` | (2, 1) | (32, 16, 16, 16) | foot of a trunk with roots spreading onto the deck |
| `ruin_wall_mossy` | (3, 1) | (48, 16, 16, 16) | mossy ruin stone wall top |
| `rope_rail_h` | (4, 1) | (64, 16, 16, 16) | rope railing, horizontal |
| `rope_rail_v` | (5, 1) | (80, 16, 16, 16) | rope railing, vertical |
| `vine_slide` | (6, 1) | (96, 16, 16, 16) | vine slide strip on planks |
| `ladder` | (7, 1) | (112, 16, 16, 16) | ladder across a gap |
| `door_closed_h` | (0, 2) | (0, 32, 16, 16) | closed door in a north/south wall |
| `door_open_h` | (1, 2) | (16, 32, 16, 16) | open doorway in a north/south wall |
| `door_locked_h` | (2, 2) | (32, 32, 16, 16) | locked door (gold lock) in a north/south wall |
| `door_boss_h` | (3, 2) | (48, 32, 16, 16) | boss door (stone slab, gold emblem) in a north/south wall |
| `door_closed_v` | (4, 2) | (64, 32, 16, 16) | closed door in an east/west wall |
| `door_open_v` | (5, 2) | (80, 32, 16, 16) | open doorway in an east/west wall |
| `door_locked_v` | (6, 2) | (96, 32, 16, 16) | locked door in an east/west wall |
| `ladder_top` | (7, 2) | (112, 32, 16, 16) | ladder with a landing at the top |
| `gap_middle` | (0, 3) | (0, 48, 16, 16) | deep gap interior |
| `gap_n` | (1, 3) | (16, 48, 16, 16) | gap next to a deck on the north |
| `gap_s` | (2, 3) | (32, 48, 16, 16) | gap next to a deck on the south |
| `gap_w` | (3, 3) | (48, 48, 16, 16) | gap next to a deck on the west |
| `gap_e` | (4, 3) | (64, 48, 16, 16) | gap next to a deck on the east |
| `gap_nw` | (5, 3) | (80, 48, 16, 16) | gap corner, deck to north and west |
| `gap_ne` | (6, 3) | (96, 48, 16, 16) | gap corner, deck to north and east |
| `gap_sw` | (7, 3) | (112, 48, 16, 16) | gap corner, deck to south and west |
| `gap_se` | (0, 4) | (0, 64, 16, 16) | gap corner, deck to south and east |
| `thorn_bed` | (1, 4) | (16, 64, 16, 16) | thorn bed at the bottom of a gap |
| `bridge_start` | (2, 4) | (32, 64, 16, 16) | hanging bridge, north end |
| `bridge_mid` | (3, 4) | (48, 64, 16, 16) | hanging bridge, middle |
| `bridge_end` | (4, 4) | (64, 64, 16, 16) | hanging bridge, south end |
| `swing_branch_e` | (5, 4) | (80, 64, 16, 16) | swing branch reaching east, pale curled tip |
| `swing_branch_w` | (6, 4) | (96, 64, 16, 16) | swing branch reaching west, pale curled tip |
| `swing_branch_s` | (7, 4) | (112, 64, 16, 16) | swing branch reaching south, pale curled tip |
| `swing_branch_n` | (0, 5) | (0, 80, 16, 16) | swing branch reaching north, pale curled tip |

## Props atlas (`hanging_canopy_props.png`)

| Name | Cell (col, row) | Pixel rect (x, y, w, h) | Notes |
| --- | --- | --- | --- |
| `vine_post` | (0, 0) | (0, 0, 16, 32) | vine post with pale curled tip (Vine Whip anchor) |
| `hanging_vines` | (1, 0) | (16, 0, 16, 32) | curtain of hanging vines |
| `stone_arch` | (2, 0) | (32, 0, 32, 32) | ruined stone arch with roots, entrance |
| `swing_branch_prop_1` | (4, 0) | (64, 0, 32, 16) | swing branch prop reaching right, frame 1 |
| `swing_branch_prop_2` | (4, 1) | (64, 16, 32, 16) | swing branch prop, frame 2 (tip glint) |
| `fern` | (6, 0) | (96, 0, 16, 16) | fern |
| `blossom_cluster` | (7, 0) | (112, 0, 16, 16) | pink blossoms |
| `seed_pod` | (6, 1) | (96, 16, 16, 16) | seed pod, whole |
| `seed_pod_broken` | (7, 1) | (112, 16, 16, 16) | seed pod, broken |
| `chest_closed` | (0, 2) | (0, 32, 16, 16) | chest, closed |
| `chest_open` | (1, 2) | (16, 32, 16, 16) | chest, open |
| `stump` | (2, 2) | (32, 32, 16, 16) | tree stump |
| `lantern_lit` | (3, 2) | (48, 32, 16, 16) | hanging lantern, lit |
| `lantern_unlit` | (4, 2) | (64, 32, 16, 16) | hanging lantern, unlit |
| `canopy_switch` | (5, 2) | (80, 32, 16, 16) | canopy switch ring, hanging |
| `canopy_switch_pulled` | (6, 2) | (96, 32, 16, 16) | canopy switch ring, pulled |
| `thorn_pod` | (7, 2) | (112, 32, 16, 16) | hanging thorn pod |
| `petals` | (0, 3) | (0, 48, 16, 16) | fallen petals (overlay) |
| `root_barrier` | (1, 3) | (16, 48, 16, 16) | root tangle blocking a path |

## Enemy and boss sprites

Frames are laid out left to right, with no spacing.

| File | Size (px) | Frame size | Frames | Contents |
| --- | --- | --- | --- | --- |
| `barkguard_idle.png` | 24x24 | 24x24 | 1 | Barkguard, idle, shield facing left |
| `lashvine_idle.png` | 32x32 | 16x32 | 2 | Lashvine: frame 0 idle sway, frame 1 wind-up (leaning back, tip curled) |
| `canopy_snapper_idle.png` | 48x32 | 48x32 | 1 | Canopy Snapper mini-boss, idle, facing left |
| `boughmother_idle.png` | 192x64 | 64x64 | 3 | Boughmother boss: frame 0 phase 1 (petals closed), frame 1 phase 2 (core open), frame 2 phase 3 (core blazing, arms raised) |

## Palette

| Index | Key | Hex | Swatch cell (col, row) |
| --- | --- | --- | --- |
| 0 | `K` | `#0c0f0a` | (0, 0) |
| 1 | `V` | `#070a0c` | (1, 0) |
| 2 | `D0` | `#101a1c` | (2, 0) |
| 3 | `D1` | `#1b2a28` | (3, 0) |
| 4 | `T0` | `#241710` | (4, 0) |
| 5 | `T1` | `#3a2618` | (5, 0) |
| 6 | `T2` | `#5a3c24` | (6, 0) |
| 7 | `W0` | `#2e1e12` | (7, 0) |
| 8 | `W1` | `#4a3220` | (0, 1) |
| 9 | `W2` | `#6b4a2c` | (1, 1) |
| 10 | `W3` | `#8a6440` | (2, 1) |
| 11 | `W4` | `#a8825a` | (3, 1) |
| 12 | `B0` | `#3a2a1e` | (4, 1) |
| 13 | `B1` | `#5a4230` | (5, 1) |
| 14 | `B2` | `#7c6044` | (6, 1) |
| 15 | `M0` | `#16280f` | (7, 1) |
| 16 | `M1` | `#274414` | (0, 2) |
| 17 | `M2` | `#3d6420` | (1, 2) |
| 18 | `M3` | `#5c8a2e` | (2, 2) |
| 19 | `M4` | `#86b043` | (3, 2) |
| 20 | `P0` | `#cfc890` | (4, 2) |
| 21 | `P1` | `#f0ecc0` | (5, 2) |
| 22 | `F0` | `#8a3e5c` | (6, 2) |
| 23 | `F1` | `#c46a8a` | (7, 2) |
| 24 | `F2` | `#e8a4b8` | (0, 3) |
| 25 | `E1` | `#c4461a` | (1, 3) |
| 26 | `E2` | `#f07a24` | (2, 3) |
| 27 | `E3` | `#ffb43c` | (3, 3) |
| 28 | `E4` | `#ffe89a` | (4, 3) |
| 29 | `Y0` | `#8a6820` | (5, 3) |
| 30 | `Y1` | `#d0a838` | (6, 3) |
| 31 | `S1` | `#34383a` | (7, 3) |
| 32 | `S2` | `#4e5456` | (0, 4) |
| 33 | `S3` | `#6c7474` | (1, 4) |
| 34 | `S4` | `#8e9694` | (2, 4) |
| 35 | `N0` | `#6e6a58` | (3, 4) |
| 36 | `N1` | `#a8a184` | (4, 4) |
| 37 | `R0` | `#5e1c22` | (5, 4) |
| 38 | `R1` | `#9a3030` | (6, 4) |
