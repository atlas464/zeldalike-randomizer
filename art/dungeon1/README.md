# Ember Crypt (Dungeon 1) starter art assets

Native-resolution pixel art in the chosen art direction. Art direction, palette roles, and usage rules: [ART_DIRECTION.md](../../docs/art/dungeon1/ART_DIRECTION.md).

All PNGs are RGBA, use only colors from the `ember_crypt` palette, and use alpha 0 or 255 only (no partial transparency). Tiles and props sit on a 16x16 grid with no spacing and no margin. Atlas coordinates below are given as cell (column, row), counted from 0 at the top-left, and as a pixel rectangle.

These are starter and placeholder assets. They are not wired into any scene yet.

## Files

| File | Size (px) | What it is |
| --- | --- | --- |
| `ember_crypt_tileset.png` | 128x96 | Tileset, 8 columns x 6 rows of 16x16 tiles |
| `ember_crypt_props.png` | 128x64 | Props, 8 columns x 4 rows of 16x16 cells; some props span several cells |
| `ember_crypt_palette.png` | 128x80 | Palette swatches, 8 columns of 16x16 cells, in palette index order |
| `ember_crypt_palette.gpl` | text | GIMP palette, same order, with the key of each color |
| `ember_crypt_palette.hex` | text | One hex color per line, same order |
| `thornling_idle.png` | 32x16 | Enemy or boss sprite |
| `sporepod_idle.png` | 32x16 | Enemy or boss sprite |
| `cinder_moth_idle.png` | 32x16 | Enemy or boss sprite |
| `bramble_stalker_idle.png` | 32x32 | Enemy or boss sprite |
| `briarheart_idle.png` | 96x48 | Enemy or boss sprite |

## Importing as a Godot 4.6 TileSet

1. Create a TileSet with **Tile Size** 16x16.
2. Add `ember_crypt_tileset.png` as a TileSetAtlasSource. Set **Texture Region Size** to 16x16, **Margins** and **Separation** to (0, 0).
3. Props can be a second atlas source from `ember_crypt_props.png` with the same settings, or placed as Sprite2D regions using the rectangles below.
4. Keep texture filtering on Nearest (the project default is already nearest).

## Tileset atlas (`ember_crypt_tileset.png`)

| Name | Cell (col, row) | Pixel rect (x, y, w, h) | Notes |
| --- | --- | --- | --- |
| `floor_a` | (0, 0) | (0, 0, 16, 16) | flagstone floor, base |
| `floor_b` | (1, 0) | (16, 0, 16, 16) | flagstone floor, variant (joints shifted) |
| `floor_cracked` | (2, 0) | (32, 0, 16, 16) | flagstone floor with cracks |
| `floor_mossy` | (3, 0) | (48, 0, 16, 16) | flagstone floor with moss in the grout |
| `floor_dark` | (4, 0) | (64, 0, 16, 16) | darker flagstone, used under hazards and in alcoves |
| `medallion_tl` | (5, 0) | (80, 0, 16, 16) | carved floor medallion, top-left quarter |
| `medallion_tr` | (6, 0) | (96, 0, 16, 16) | carved floor medallion, top-right quarter |
| `stairs_down` | (7, 0) | (112, 0, 16, 16) | stairs down into darkness |
| `medallion_bl` | (5, 1) | (80, 16, 16, 16) | carved floor medallion, bottom-left quarter |
| `medallion_br` | (6, 1) | (96, 16, 16, 16) | carved floor medallion, bottom-right quarter |
| `wall_top` | (0, 1) | (0, 16, 16, 16) | wall top surface (cap stones), seen from above |
| `wall_north_face` | (1, 1) | (16, 16, 16, 16) | north wall: cap on top, shadowed face below, dark base line |
| `wall_south` | (2, 1) | (32, 16, 16, 16) | south wall: cap stones with dark base lip |
| `wall_west` | (3, 1) | (48, 16, 16, 16) | west wall: cap stones, shadow line on the room side (right) |
| `wall_east` | (4, 1) | (64, 16, 16, 16) | east wall: cap stones, shadow line on the room side (left) |
| `wall_face` | (7, 1) | (112, 16, 16, 16) | wall face only, brick courses in shadow |
| `corner_nw` | (0, 2) | (0, 32, 16, 16) | outer corner, north-west |
| `corner_ne` | (1, 2) | (16, 32, 16, 16) | outer corner, north-east |
| `corner_sw` | (2, 2) | (32, 32, 16, 16) | outer corner, south-west |
| `corner_se` | (3, 2) | (48, 32, 16, 16) | outer corner, south-east |
| `inner_corner_nw` | (4, 2) | (64, 32, 16, 16) | inner corner, north-west |
| `inner_corner_ne` | (5, 2) | (80, 32, 16, 16) | inner corner, north-east |
| `inner_corner_sw` | (6, 2) | (96, 32, 16, 16) | inner corner, south-west |
| `inner_corner_se` | (7, 2) | (112, 32, 16, 16) | inner corner, south-east |
| `door_closed_h` | (0, 3) | (0, 48, 16, 16) | closed door in a north/south wall |
| `door_open_h` | (1, 3) | (16, 48, 16, 16) | open doorway in a north/south wall |
| `door_locked_h` | (2, 3) | (32, 48, 16, 16) | locked door (gold lock) in a north/south wall |
| `door_boss_h` | (3, 3) | (48, 48, 16, 16) | boss door (stone slab, gold emblem) in a north/south wall |
| `door_shutter_h` | (4, 3) | (64, 48, 16, 16) | iron shutter, closed |
| `door_closed_v` | (5, 3) | (80, 48, 16, 16) | closed door in an east/west wall |
| `door_open_v` | (6, 3) | (96, 48, 16, 16) | open doorway in an east/west wall |
| `door_locked_v` | (7, 3) | (112, 48, 16, 16) | locked door in an east/west wall |
| `pit_middle` | (0, 4) | (0, 64, 16, 16) | pit interior (deep) |
| `pit_n` | (1, 4) | (16, 64, 16, 16) | pit with broken rim on the north side |
| `pit_s` | (2, 4) | (32, 64, 16, 16) | pit with broken rim on the south side |
| `pit_w` | (3, 4) | (48, 64, 16, 16) | pit with broken rim on the west side |
| `pit_e` | (4, 4) | (64, 64, 16, 16) | pit with broken rim on the east side |
| `pit_nw` | (5, 4) | (80, 64, 16, 16) | pit corner, north and west rims |
| `pit_ne` | (6, 4) | (96, 64, 16, 16) | pit corner, north and east rims |
| `pit_sw` | (7, 4) | (112, 64, 16, 16) | pit corner, south and west rims |
| `pit_se` | (0, 5) | (0, 80, 16, 16) | pit corner, south and east rims |
| `bramble` | (1, 5) | (16, 80, 16, 16) | dry bramble hazard (burns away with the Emberseed) |
| `bramble_burned` | (2, 5) | (32, 80, 16, 16) | bramble after burning: ash and embers |
| `vine_curtain` | (3, 5) | (48, 80, 16, 16) | vine curtain blocking a doorway |
| `vine_curtain_burned` | (4, 5) | (64, 80, 16, 16) | vine curtain burned away (transparent, charred stubs) |
| `briar_hazard` | (5, 5) | (80, 80, 16, 16) | creeping briar vines over floor |
| `thorn_patch_up` | (6, 5) | (96, 80, 16, 16) | thorn patch, spikes out |
| `thorn_patch_down` | (7, 5) | (112, 80, 16, 16) | thorn patch, spikes retracted |

## Props atlas (`ember_crypt_props.png`)

| Name | Cell (col, row) | Pixel rect (x, y, w, h) | Notes |
| --- | --- | --- | --- |
| `brazier_lit_1` | (0, 0) | (0, 0, 16, 16) | brazier, lit, flame frame 1 |
| `brazier_lit_2` | (1, 0) | (16, 0, 16, 16) | brazier, lit, flame frame 2 |
| `brazier_unlit` | (2, 0) | (32, 0, 16, 16) | brazier, unlit |
| `urn` | (3, 0) | (48, 0, 16, 16) | burial urn |
| `urn_broken` | (4, 0) | (64, 0, 16, 16) | broken urn |
| `chest_closed` | (5, 0) | (80, 0, 16, 16) | chest, closed |
| `chest_open` | (6, 0) | (96, 0, 16, 16) | chest, open |
| `bones` | (7, 0) | (112, 0, 16, 16) | skull and bone |
| `monument_bramble` | (0, 1) | (0, 16, 16, 32) | burial monument wrapped in dry brambles |
| `statue_hooded` | (1, 1) | (16, 16, 16, 32) | hooded guardian statue |
| `sarcophagus` | (2, 1) | (32, 16, 32, 16) | stone sarcophagus |
| `emberseed` | (4, 1) | (64, 16, 16, 16) | Emberseed pickup |
| `small_key` | (5, 1) | (80, 16, 16, 16) | small key |
| `boss_key` | (6, 1) | (96, 16, 16, 16) | boss key |
| `roots_floor` | (7, 1) | (112, 16, 16, 16) | dry roots over floor (overlay, transparent) |
| `bramble_wall` | (4, 2) | (64, 32, 16, 16) | dry brambles climbing a wall (overlay, transparent) |
| `smoke_1` | (5, 2) | (80, 32, 16, 16) | smoke puff frame 1 |
| `smoke_2` | (6, 2) | (96, 32, 16, 16) | smoke puff frame 2 |

## Enemy and boss sprites

Frames are laid out left to right, with no spacing.

| File | Size (px) | Frame size | Frames | Contents |
| --- | --- | --- | --- | --- |
| `thornling_idle.png` | 32x16 | 16x16 | 2 | Thornling: frame 0 idle, frame 1 lunge tell (head thorn glowing) |
| `sporepod_idle.png` | 32x16 | 16x16 | 2 | Sporepod: frame 0 idle, frame 1 shot tell (cap swollen pale yellow) |
| `cinder_moth_idle.png` | 32x16 | 16x16 | 2 | Cinder Moth: frame 0 wings up, frame 1 wings down |
| `bramble_stalker_idle.png` | 32x32 | 32x32 | 1 | Bramble Stalker mini-boss, idle, facing left; pale patch on the rear is the weak point |
| `briarheart_idle.png` | 96x48 | 48x48 | 2 | Briarheart boss: frame 0 vine armor closed, frame 1 core exposed |

## Palette

| Index | Key | Hex | Swatch cell (col, row) |
| --- | --- | --- | --- |
| 0 | `K` | `#0b0d14` | (0, 0) |
| 1 | `V` | `#05060a` | (1, 0) |
| 2 | `P` | `#0f1420` | (2, 0) |
| 3 | `S0` | `#171d2b` | (3, 0) |
| 4 | `S1` | `#232b3c` | (4, 0) |
| 5 | `S2` | `#313b4f` | (5, 0) |
| 6 | `S3` | `#414d64` | (6, 0) |
| 7 | `S4` | `#56637c` | (7, 0) |
| 8 | `S5` | `#6f7c95` | (0, 1) |
| 9 | `B0` | `#2a1710` | (1, 1) |
| 10 | `B1` | `#4a2a1a` | (2, 1) |
| 11 | `B2` | `#6e4226` | (3, 1) |
| 12 | `B3` | `#9a6438` | (4, 1) |
| 13 | `B4` | `#c08a50` | (5, 1) |
| 14 | `E0` | `#7a2410` | (6, 1) |
| 15 | `E1` | `#c4461a` | (7, 1) |
| 16 | `E2` | `#f07a24` | (0, 2) |
| 17 | `E3` | `#ffb43c` | (1, 2) |
| 18 | `E4` | `#ffe89a` | (2, 2) |
| 19 | `G0` | `#1b2c16` | (3, 2) |
| 20 | `G1` | `#2f4a22` | (4, 2) |
| 21 | `G2` | `#4a6a2e` | (5, 2) |
| 22 | `G3` | `#6f8e40` | (6, 2) |
| 23 | `M0` | `#3a3a44` | (7, 2) |
| 24 | `M1` | `#5e5e6a` | (0, 3) |
| 25 | `M2` | `#8a8a96` | (1, 3) |
| 26 | `N0` | `#8a8270` | (2, 3) |
| 27 | `N1` | `#c8c0a8` | (3, 3) |
| 28 | `W0` | `#3a2418` | (4, 3) |
| 29 | `W1` | `#5e3c24` | (5, 3) |
| 30 | `W2` | `#86603a` | (6, 3) |
| 31 | `Y0` | `#8a6820` | (7, 3) |
| 32 | `Y1` | `#d0a838` | (0, 4) |
| 33 | `R0` | `#6e1c2a` | (1, 4) |
| 34 | `R1` | `#b0303a` | (2, 4) |
| 35 | `A0` | `#8a8a80` | (3, 4) |
| 36 | `A1` | `#bcb8aa` | (4, 4) |
