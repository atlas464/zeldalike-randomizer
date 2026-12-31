# Sunbleached Sky Shrine (Dungeon 3) starter art assets

Native-resolution pixel art in the chosen art direction, take A (Sunbleached Sky Shrine), picked by Bryce on Dec 29, 2026. Art direction, palette roles, and usage rules: [ART_DIRECTION.md](../../docs/art/dungeon3/ART_DIRECTION.md). Dungeon 3 has no name yet, so these files are named after the style take.

All PNGs are RGBA, use only colors from the `sunbleached_sky_shrine` palette, and use alpha 0 or 255 only (no partial transparency). Tiles and props sit on a 16x16 grid with no spacing and no margin. Atlas coordinates below are given as cell (column, row), counted from 0 at the top-left, and as a pixel rectangle.

These are starter and placeholder assets. Dungeon 3 rooms on `main` apply this tileset and these props through `sky_shrine_look.gd`.

## Files

| File | Size (px) | What it is |
| --- | --- | --- |
| `sunbleached_sky_shrine_tileset.png` | 128x112 | Tileset, 8 columns x 7 rows of 16x16 tiles (the last cell of row 6 is empty) |
| `sunbleached_sky_shrine_props.png` | 128x64 | Props, 8 columns x 4 rows of 16x16 cells; some props span several cells |
| `sunbleached_sky_shrine_palette.png` | 128x80 | Palette swatches, 8 columns of 16x16 cells, in palette index order |
| `sunbleached_sky_shrine_palette.gpl` | text | GIMP palette, same order, with the key of each color |
| `sunbleached_sky_shrine_palette.hex` | text | One hex color per line, same order |
| `gustwing_idle.png` | 64x32 | Enemy sprite |
| `rootbound_husk_idle.png` | 64x32 | Enemy sprite |
| `vane_sentinel_idle.png` | 64x48 | Mini-boss sprite |
| `stormcrown_roc_idle.png` | 192x64 | Boss sprite |

## Importing as a Godot 4.6 TileSet

1. Create a TileSet with **Tile Size** 16x16.
2. Add `sunbleached_sky_shrine_tileset.png` as a TileSetAtlasSource. Set **Texture Region Size** to 16x16, **Margins** and **Separation** to (0, 0).
3. Props can be a second atlas source from `sunbleached_sky_shrine_props.png` with the same settings, or placed as Sprite2D regions using the rectangles below.
4. Keep texture filtering on Nearest (the project default is already nearest).

## Tileset atlas (`sunbleached_sky_shrine_tileset.png`)

| Name | Cell (col, row) | Pixel rect (x, y, w, h) | Notes |
| --- | --- | --- | --- |
| `floor_a` | (0, 0) | (0, 0, 16, 16) | limestone flagstone floor, base |
| `floor_b` | (1, 0) | (16, 0, 16, 16) | limestone flagstone floor, variant (joints shifted) |
| `floor_cracked` | (2, 0) | (32, 0, 16, 16) | flagstone floor with hairline cracks |
| `floor_sand` | (3, 0) | (48, 0, 16, 16) | flagstone floor with a wind-blown sand drift |
| `floor_dark` | (4, 0) | (64, 0, 16, 16) | shaded flagstone, used in alcoves and under upper-terrace shadows |
| `spiral_tl` | (5, 0) | (80, 0, 16, 16) | carved spiral floor medallion, top-left quarter |
| `spiral_tr` | (6, 0) | (96, 0, 16, 16) | carved spiral floor medallion, top-right quarter |
| `stairs_down` | (7, 0) | (112, 0, 16, 16) | stairs down into shadow |
| `wall_top` | (0, 1) | (0, 16, 16, 16) | wall top surface (ashlar cap stones), seen from above |
| `wall_north_face` | (1, 1) | (16, 16, 16, 16) | north wall: cap on top, carved spiral frieze, shadowed face, dark base line |
| `wall_south` | (2, 1) | (32, 16, 16, 16) | south wall: cap stones with dark base lip |
| `wall_west` | (3, 1) | (48, 16, 16, 16) | west wall: cap stones, shadow line on the room side (right) |
| `wall_east` | (4, 1) | (64, 16, 16, 16) | east wall: cap stones, shadow line on the room side (left) |
| `spiral_bl` | (5, 1) | (80, 16, 16, 16) | carved spiral floor medallion, bottom-left quarter |
| `spiral_br` | (6, 1) | (96, 16, 16, 16) | carved spiral floor medallion, bottom-right quarter |
| `wall_frieze` | (7, 1) | (112, 16, 16, 16) | wall band with the carved spiral frieze |
| `corner_nw` | (0, 2) | (0, 32, 16, 16) | outer corner, north-west |
| `corner_ne` | (1, 2) | (16, 32, 16, 16) | outer corner, north-east |
| `corner_sw` | (2, 2) | (32, 32, 16, 16) | outer corner, south-west |
| `corner_se` | (3, 2) | (48, 32, 16, 16) | outer corner, south-east |
| `inner_corner_nw` | (4, 2) | (64, 32, 16, 16) | inner corner, north-west |
| `inner_corner_ne` | (5, 2) | (80, 32, 16, 16) | inner corner, north-east |
| `inner_corner_sw` | (6, 2) | (96, 32, 16, 16) | inner corner, south-west |
| `inner_corner_se` | (7, 2) | (112, 32, 16, 16) | inner corner, south-east |
| `door_closed_h` | (0, 3) | (0, 48, 16, 16) | closed wooden door with a brass band in a north/south wall |
| `door_open_h` | (1, 3) | (16, 48, 16, 16) | open doorway in a north/south wall |
| `door_locked_h` | (2, 3) | (32, 48, 16, 16) | locked door (gold lock) in a north/south wall |
| `door_boss_h` | (3, 3) | (48, 48, 16, 16) | boss door (stone slab, brass spiral emblem) in a north/south wall |
| `door_shutter_h` | (4, 3) | (64, 48, 16, 16) | wooden shutter, closed (Thornbloom Bow hook) |
| `door_closed_v` | (5, 3) | (80, 48, 16, 16) | closed door in an east/west wall |
| `door_open_v` | (6, 3) | (96, 48, 16, 16) | open doorway in an east/west wall |
| `door_locked_v` | (7, 3) | (112, 48, 16, 16) | locked door in an east/west wall |
| `drop_middle` | (0, 4) | (0, 64, 16, 16) | ledge drop interior (deep) |
| `drop_n` | (1, 4) | (16, 64, 16, 16) | drop with broken rim on the north side |
| `drop_s` | (2, 4) | (32, 64, 16, 16) | drop with a lit rim on the south side |
| `drop_w` | (3, 4) | (48, 64, 16, 16) | drop with rim on the west side |
| `drop_e` | (4, 4) | (64, 64, 16, 16) | drop with rim on the east side |
| `drop_nw` | (5, 4) | (80, 64, 16, 16) | drop corner, north and west rims |
| `drop_ne` | (6, 4) | (96, 64, 16, 16) | drop corner, north and east rims |
| `drop_sw` | (7, 4) | (112, 64, 16, 16) | drop corner, south and west rims |
| `drop_se` | (0, 5) | (0, 80, 16, 16) | drop corner, south and east rims |
| `pool_deep` | (1, 5) | (16, 80, 16, 16) | deep pool water (Tide Pearl hook) |
| `pool_edge_n` | (2, 5) | (32, 80, 16, 16) | deep pool with a stone rim on the north side |
| `gust_lane_h` | (3, 5) | (48, 80, 16, 16) | gust lane running left-right, streaks point right |
| `gust_lane_v` | (4, 5) | (64, 80, 16, 16) | gust lane running top-bottom, streaks point down |
| `fog_bank_1` | (5, 5) | (80, 80, 16, 16) | fog bank, swirl frame 1 (cleared by the Galeleaf Fan) |
| `fog_bank_2` | (6, 5) | (96, 80, 16, 16) | fog bank, swirl frame 2 |
| `vine_curtain` | (7, 5) | (112, 80, 16, 16) | vine curtain blocking a doorway (Emberseed hook) |
| `vine_curtain_burned` | (0, 6) | (0, 96, 16, 16) | vine curtain burned away (transparent, charred stubs) |
| `wind_bridge_aside` | (1, 6) | (16, 96, 16, 16) | wind bridge turned aside: drop with the bridge deck lying along the north edge |
| `wind_bridge_start` | (2, 6) | (32, 96, 16, 16) | wind bridge in place, north end with stone landing |
| `wind_bridge_mid` | (3, 6) | (48, 96, 16, 16) | wind bridge in place, middle |
| `wind_bridge_end` | (4, 6) | (64, 96, 16, 16) | wind bridge in place, south end with stone landing |
| `wind_seal_closed` | (5, 6) | (80, 96, 16, 16) | wind seal, closed: stone slab with a sky-blue spiral and brass ring |
| `wind_seal_open` | (6, 6) | (96, 96, 16, 16) | wind seal, open: stone doors slid apart |

## Props atlas (`sunbleached_sky_shrine_props.png`)

| Name | Cell (col, row) | Pixel rect (x, y, w, h) | Notes |
| --- | --- | --- | --- |
| `wind_wheel_1` | (0, 0) | (0, 0, 32, 32) | wind wheel on a post, brass ring and pale sail blades, frame 1 (Galeleaf Fan target) |
| `wind_wheel_2` | (2, 0) | (32, 0, 32, 32) | wind wheel, frame 2 (blades turned), for the spinning animation |
| `column` | (4, 0) | (64, 0, 16, 32) | fluted limestone column |
| `banner_pole` | (5, 0) | (80, 0, 16, 32) | banner pole with a terracotta pennant over a sky-blue pennant, streaming right to show the wind |
| `sail` | (6, 0) | (96, 0, 16, 32) | cloth sail on a mast with a sky-blue band, bellying right |
| `swing_post` | (7, 0) | (112, 0, 16, 32) | swing post with a pale curled tip (Vine Whip hook) |
| `chest_closed` | (0, 2) | (0, 32, 16, 16) | chest, closed, brass bands |
| `chest_open` | (1, 2) | (16, 32, 16, 16) | chest, open |
| `pod` | (2, 2) | (32, 32, 16, 16) | breakable pod, whole |
| `pod_broken` | (3, 2) | (48, 32, 16, 16) | breakable pod, broken |
| `light_block` | (4, 2) | (64, 32, 16, 16) | light stone block, pale with a sky-blue mark |
| `floor_plate` | (5, 2) | (80, 32, 16, 16) | floor plate, raised, brass ring |
| `floor_plate_pressed` | (6, 2) | (96, 32, 16, 16) | floor plate, pressed down by a block |
| `gust_block` | (7, 2) | (112, 32, 16, 16) | heavy gust block with carved wind swirls, moved only by the Galeleaf Fan |
| `lift` | (0, 3) | (0, 48, 16, 16) | lift platform with a brass up arrow |
| `lift_down` | (1, 3) | (16, 48, 16, 16) | lift platform with a brass down arrow |
| `gale_switch` | (2, 3) | (32, 48, 16, 16) | Gale Switch, small wind wheel on a post with pale blades |
| `vane_wheel` | (3, 3) | (48, 48, 16, 16) | Vane Wheel, small wind wheel with a terracotta tail vane on top |
| `fan_gate_marker` | (4, 3) | (64, 48, 16, 16) | carved floor swirl marking a Galeleaf Fan gate (overlay) |
| `small_key` | (5, 3) | (80, 48, 16, 16) | small key |
| `boss_key` | (6, 3) | (96, 48, 16, 16) | boss key, brass with a terracotta bow |
| `galeleaf_fan` | (7, 3) | (112, 48, 16, 16) | Galeleaf Fan pickup, pale leaf blades |

## Enemy and boss sprites

Frames are laid out left to right, with no spacing.

| File | Size (px) | Frame size | Frames | Contents |
| --- | --- | --- | --- | --- |
| `gustwing_idle.png` | 64x32 | 32x32 | 2 | Gustwing: frame 0 gliding, wings spread; frame 1 dive tell (wings folded, flashing pale) |
| `rootbound_husk_idle.png` | 64x32 | 32x32 | 2 | Rootbound Husk: frame 0 idle, frame 1 slam tell (arms raised, core glowing pale) |
| `vane_sentinel_idle.png` | 64x48 | 32x48 | 2 | Vane Sentinel mini-boss: frame 0 idle, frame 1 gust clap tell (arms raised, vane blades bright) |
| `stormcrown_roc_idle.png` | 192x64 | 64x64 | 3 | Stormcrown Roc boss: frame 0 airborne (wings spread), frame 1 grounded (wings folded, open to the sword), frame 2 phase 3 (crown blazing) |

### Reused enemies

Dungeon 3 also uses enemies that already have sprites, so they are not redrawn here:

- **Barkguard** and **Lashvine**: reuse [../dungeon2/barkguard_idle.png](../dungeon2/barkguard_idle.png) and [../dungeon2/lashvine_idle.png](../dungeon2/lashvine_idle.png).
- **Beetle** and **cave bat**: reuse the generic [../beetle.png](../beetle.png) and [../bat.png](../bat.png).

## Palette

The first 24 colors are the take A palette from [THEMES_D3.md](../../docs/art/dungeon3/THEMES_D3.md). The last 10 are shared gameplay colors from the Dungeon 1 and Dungeon 2 palettes (gold locks and keys, vines, pale swing tips) plus fog colors from the take A sample, so shared objects read the same in every dungeon.

| Index | Key | Hex | Swatch cell (col, row) | Role |
| --- | --- | --- | --- | --- |
| 0 | `K` | `#2e2a24` | (0, 0) | Outline around props, enemies and bosses; dark joints and base lines |
| 1 | `V` | `#16130f` | (1, 0) | Void: open doorways, deepest shadow, wheel hubs' dark core |
| 2 | `F0` | `#8a8272` | (2, 0) | Floor shadow: grout between flagstones, cracks |
| 3 | `F1` | `#b0a792` | (3, 0) | Floor mid-dark: shaded stone, sand drift shadow |
| 4 | `F2` | `#d0c7b0` | (4, 0) | Floor base: pale limestone flagstones |
| 5 | `F3` | `#eae2cc` | (5, 0) | Floor light: sunlit stone, sand drift |
| 6 | `F4` | `#fcf8ec` | (6, 0) | Floor highlight: sun-bleached edges, dust specks |
| 7 | `W0` | `#6a6254` | (7, 0) | Wall dark: shadowed wall face, column flutes |
| 8 | `W1` | `#968c78` | (0, 1) | Wall mid: wall face base |
| 9 | `W2` | `#c0b69e` | (1, 1) | Wall light: ashlar blocks, wall top |
| 10 | `W3` | `#e4dcc6` | (2, 1) | Wall highlight: lit top edge of walls and columns |
| 11 | `S0` | `#2c5c88` | (3, 1) | Sky-blue dark: deep pool depth, wheel blade shadow |
| 12 | `S1` | `#4c84b2` | (4, 1) | Sky-blue mid: wheel blades, sky-blue pennant, deep pool |
| 13 | `S2` | `#84b4d6` | (5, 1) | Sky-blue light: blade highlight, gust streaks, water glint |
| 14 | `S3` | `#cfe6f4` | (6, 1) | Pale sky: pale sail blades (fan targets), fog, wind streaks |
| 15 | `B0` | `#86601c` | (7, 1) | Brass dark: fittings shadow, brass rims |
| 16 | `B1` | `#c49636` | (0, 2) | Brass: wheel rims, hubs, pole caps, chest bands |
| 17 | `B2` | `#f0cc6a` | (1, 2) | Brass light: brass highlight, Roc crown |
| 18 | `T0` | `#8a382a` | (2, 2) | Terracotta dark: banner shadow, folds |
| 19 | `T1` | `#c0583e` | (3, 2) | Terracotta: banners, cloth |
| 20 | `T2` | `#e8906a` | (4, 2) | Terracotta light: banner highlight |
| 21 | `H0` | `#4a3a24` | (5, 2) | Wood and husk dark: posts, pod shadow, Rootbound Husk |
| 22 | `H1` | `#6e5636` | (6, 2) | Wood and husk mid: posts, poles, chests, pods, husk |
| 23 | `H2` | `#96784c` | (7, 2) | Wood and husk light: lit wood, husk highlight |
| 24 | `Y0` | `#8a6820` | (0, 3) | Gold dark (shared with Dungeons 1 and 2): locks, key shadow |
| 25 | `Y1` | `#d0a838` | (1, 3) | Gold (shared with Dungeons 1 and 2): locks, keys, boss emblem |
| 26 | `G0` | `#274414` | (2, 3) | Vine dark (shared with Dungeon 2): vine curtain shadow |
| 27 | `G1` | `#3d6420` | (3, 3) | Vine mid (shared with Dungeon 2): vine curtain, swing post |
| 28 | `G2` | `#5c8a2e` | (4, 3) | Vine light (shared with Dungeon 2): vine leaves |
| 29 | `P0` | `#cfc890` | (5, 3) | Pale tip (shared with Dungeon 2): swing post tip, Vine Whip target |
| 30 | `P1` | `#f0ecc0` | (6, 3) | Pale tip highlight (shared with Dungeon 2) |
| 31 | `Q0` | `#a2bcc7` | (7, 3) | Fog shadow: underside of fog banks |
| 32 | `Q1` | `#cfdee3` | (0, 4) | Fog mid: fog banks |
| 33 | `Q2` | `#f2f5f8` | (1, 4) | Fog light: fog highlight, swirl |
