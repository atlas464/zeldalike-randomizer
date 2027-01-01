# Art Direction: Sunbleached Sky Shrine (Dungeon 3)

**Chosen direction: take A**, picked by Bryce for Dungeon 3 on Dec 29, 2026. This is the art bible for building Dungeon 3 rooms. The starter assets that go with it are in [art/dungeon3/](../../../art/dungeon3/README.md). Overview of the Dungeon 3 samples: [THEMES_D3.md](THEMES_D3.md).

Dungeon 3 is unnamed (Bryce deferred names for Dungeons 3 to 10, Dec 27, 2026). It is a wind-scoured highland sanctuary of pale limestone terraces, built around the old wind engines of a ruined sky temple. Wind wheels drive shutters, lifts and bridges; fog banks fill the lower courts; cloth sails and banners show which way the wind blows; and light stone blocks slide along the floor. Mini-boss: **Vane Sentinel**. Boss: **Stormcrown Roc** (3 phases). New enemies: **Gustwing** and **Rootbound Husk**, alongside reused Barkguards, Lashvines, beetles and bats. Own item: **Galeleaf Fan**. Layout and mechanics: [DUNGEON_3.md](../../DUNGEON_3.md).

## 1. Reference images (take A)

| Native (320x180) | Preview (4x) |
| --- | --- |
| [take_a.png](take_a.png) | ![Dungeon 3 take A, Sunbleached Sky Shrine](take_a_4x.png) |

What the sample shows, and what to carry into the game:

- **Room:** a bright, open shrine room of pale limestone flagstones in long horizontal courses, with ashlar block walls on every side. The north wall carries a carved spiral frieze above a shadowed face, and an arched doorway opens in the middle.
- **Architecture:** fluted columns with simple capitals stand in pairs. Wind-blown sand drifts gather in pale patches along the floor edges.
- **Wind engines:** a wind wheel on a post, with a brass ring and hub and four pale sky-blue sail blades. A banner pole carries a terracotta pennant over a sky-blue pennant, both streaming the same way to show the wind direction.
- **Puzzle props:** a wooden chest with brass bands, a light stone block, a floor plate with a brass ring, and a small pale fog bank with a blue swirl.
- **Wind:** thin sky-blue and white gust streaks run across the floor.
- **Scale:** the Rootbound Husk and the Sand and Teal hero show the scale.

Compared with Dungeon 2, rooms are brighter and more open: pale stone instead of dark wood, daylight instead of shade, and hazards made of air (fog, gusts) rather than drops.

## 2. Palette

Use only these colors. Every starter asset in art/dungeon3/ is quantized to this palette. Files: [sunbleached_sky_shrine_palette.png](../../../art/dungeon3/sunbleached_sky_shrine_palette.png), [sunbleached_sky_shrine_palette.gpl](../../../art/dungeon3/sunbleached_sky_shrine_palette.gpl), [sunbleached_sky_shrine_palette.hex](../../../art/dungeon3/sunbleached_sky_shrine_palette.hex).

![Sunbleached Sky Shrine palette](../../../art/dungeon3/sunbleached_sky_shrine_palette.png)

| Key | Hex | Role |
| --- | --- | --- |
| K | #2e2a24 | Outline around props, enemies and bosses; dark joints and base lines |
| V | #16130f | Void: open doorways, deepest shadow, wheel hubs' dark core |
| F0 | #8a8272 | Floor shadow: grout between flagstones, cracks |
| F1 | #b0a792 | Floor mid-dark: shaded stone, sand drift shadow |
| F2 | #d0c7b0 | Floor base: pale limestone flagstones |
| F3 | #eae2cc | Floor light: sunlit stone, sand drift |
| F4 | #fcf8ec | Floor highlight: sun-bleached edges, dust specks |
| W0 | #6a6254 | Wall dark: shadowed wall face, column flutes |
| W1 | #968c78 | Wall mid: wall face base |
| W2 | #c0b69e | Wall light: ashlar blocks, wall top |
| W3 | #e4dcc6 | Wall highlight: lit top edge of walls and columns |
| S0 | #2c5c88 | Sky-blue dark: deep pool depth, wheel blade shadow |
| S1 | #4c84b2 | Sky-blue mid: wheel blades, sky-blue pennant, deep pool |
| S2 | #84b4d6 | Sky-blue light: blade highlight, gust streaks, water glint |
| S3 | #cfe6f4 | Pale sky: pale sail blades (fan targets), fog, wind streaks |
| B0 | #86601c | Brass dark: fittings shadow, brass rims |
| B1 | #c49636 | Brass: wheel rims, hubs, pole caps, chest bands |
| B2 | #f0cc6a | Brass light: brass highlight, Roc crown |
| T0 | #8a382a | Terracotta dark: banner shadow, folds |
| T1 | #c0583e | Terracotta: banners, cloth |
| T2 | #e8906a | Terracotta light: banner highlight |
| H0 | #4a3a24 | Wood and husk dark: posts, pod shadow, Rootbound Husk |
| H1 | #6e5636 | Wood and husk mid: posts, poles, chests, pods, husk |
| H2 | #96784c | Wood and husk light: lit wood, husk highlight |
| Y0 | #8a6820 | Gold dark (shared with Dungeons 1 and 2): locks, key shadow |
| Y1 | #d0a838 | Gold (shared with Dungeons 1 and 2): locks, keys, boss emblem |
| G0 | #274414 | Vine dark (shared with Dungeon 2): vine curtain shadow |
| G1 | #3d6420 | Vine mid (shared with Dungeon 2): vine curtain, swing post |
| G2 | #5c8a2e | Vine light (shared with Dungeon 2): vine leaves |
| P0 | #cfc890 | Pale tip (shared with Dungeon 2): swing post tip, Vine Whip target |
| P1 | #f0ecc0 | Pale tip highlight (shared with Dungeon 2) |
| Q0 | #a2bcc7 | Fog shadow: underside of fog banks |
| Q1 | #cfdee3 | Fog mid: fog banks |
| Q2 | #f2f5f8 | Fog light: fog highlight, swirl |

The first 24 colors (K through H2) are the take A palette. Y0, Y1, G0-G2, P0 and P1 are shared with Dungeons 1 and 2 so locks, keys, vine curtains and Vine Whip targets look the same everywhere. Q0-Q2 are the fog colors from the take A sample.

Color balance: pale limestone (floors, walls, columns) about 70%, sky blue and pale sails about 12%, wood and brass about 10%, and small accents: terracotta banners, fog, gold and vines. The floor is the lightest large surface in the game so far, so outlines and shadows do the work of separating objects from it.

## 3. Tile size and grid

- **Tile size: 16x16 px**, the same as Dungeons 1 and 2, so all dungeons share one grid and one TileSet setup.
- **Viewport: 1920x1080 px**, native, with 96x96 tiles (project.godot: canvas_items stretch, keep aspect, nearest-neighbor filtering). The 16x16 source tiles are shown at 6x; see docs/art/README.md.
- A room is one screen, 1920x1080, 20 tiles wide. Boundary walls are 96 px thick at the top (y 0-96) and bottom (y 984-1080), as in the existing rooms.
- Upper-terrace rooms (High Terrace, Cloud Loft, Spire Loft) use the same tiles, with `floor_dark` or drop tiles to show the terrace edge and the floor below.
- The hero sheet uses 32x32 frames. Gustwing and Rootbound Husk are 32x32, Vane Sentinel 32x48, Stormcrown Roc 64x64.
- Tilesets and props sheets have no spacing and no margin; atlas cell (col, row) starts at pixel (col x 16, row x 16).

## 4. Lighting and mood

- **Mood:** bright, airy and sunlit, a highland shrine bleached by sun and wind. Calm and open, but the wind is always moving: banners stream, sails belly, fog swirls and gust streaks cross the floor.
- **Light direction:** from above and slightly from the left, as in Dungeons 1 and 2. Top edges of walls, columns and blocks get W3 or F4 highlights; lower edges and the base of north walls get W0 and a K base line.
- **Contrast:** because the floor is pale, dark shapes carry the contrast. Doorways and drops are near-black (V), outlines are K, and wood posts and poles are H0-H2.
- **Depth:** ledge drops use V and W0 with a lit rim on the south side. The deep pool uses S0 and S1, clearly bluer and darker than the floor.
- **Sun bleaching:** use F3, F4 and sand drifts sparingly, on worn paths and in corners, not evenly across the floor.
- Outlines: tiles have no outer outline; props, enemies and bosses get a 1 px K outline.

## 5. Materials and props

| Element | Look | Starter asset |
| --- | --- | --- |
| Floor | Pale limestone flagstones in horizontal courses, staggered joints, faint specks; cracked, sand-drift and shaded variants | floor_a, floor_b, floor_cracked, floor_sand, floor_dark |
| Floor medallion | Carved spiral in a ring, 2x2 tiles | spiral_tl/tr/bl/br |
| Walls | Ashlar block courses; north walls add the carved spiral frieze and a shadowed face | wall_top, wall_north_face, wall_south, wall_west, wall_east, wall_frieze, corners |
| Columns | Fluted limestone columns with a capital and base | column (prop) |
| Doors | Wooden doors with a brass band; locked doors have a gold lock; boss door is a stone slab with a brass spiral emblem; wooden shutter for the Thornbloom Bow hook | door_* |
| Drops and ledges | Deep shadowed drop with stone rims, for the Vine Whip ledge in Wheel Terrace and terrace edges | drop_* |
| Deep pool | Dark sky-blue water with lighter ripples, stone rim (Tide Pearl hook) | pool_deep, pool_edge_n |
| Wind wheels | Brass ring and hub, four **pale sail blades** (S3, S2), wooden post | wind_wheel_1/2 (prop) |
| Switches | Small wheels: Gale Switch plain, Vane Wheel with a terracotta tail vane | gale_switch, vane_wheel (props) |
| Fog banks | Pale fog puffs (Q1, Q2, Q0) with a slow sky-blue swirl | fog_bank_1, fog_bank_2 |
| Gust lanes | Floor strips with pale streaks and arrow heads showing the push direction | gust_lane_h, gust_lane_v |
| Blocks and plates | Light stone block, pale with a sky-blue mark; heavy gust block, darker with carved swirls; floor plates with a brass ring, raised or pressed | light_block, gust_block, floor_plate, floor_plate_pressed (props) |
| Lifts | Stone platform with a brass ring and an up or down arrow | lift, lift_down (props) |
| Bridge and seal | Wind bridge of planks with brass rails, turned aside or in place; wind seal, a stone slab with a sky-blue spiral, open or closed | wind_bridge_aside/start/mid/end, wind_seal_closed/open |
| Cloth | Terracotta and sky-blue pennants on banner poles; pale sails with a sky-blue band | banner_pole, sail (props) |
| Fan-gate markers | Carved floor swirl in sky blue | fan_gate_marker (prop) |
| C2 hooks | Vine curtain (Emberseed), swing post with pale curled tip (Vine Whip), deep pool (Tide Pearl), wooden shutter (Thornbloom Bow) | vine_curtain, swing_post, pool_deep, door_shutter_h |
| Chests, pods, keys | Wooden chests with brass bands, breakable pods, gold small key, brass boss key, Galeleaf Fan pickup | chest_closed/open, pod, pod_broken, small_key, boss_key, galeleaf_fan (props) |

Notes:

- The wind bridge is drawn turned aside (starting state) and in place as a north-south span. Rotate or extend it if a room needs another orientation.
- Stairs down use `stairs_down`.

Placement rules:

- **Every Galeleaf Fan target must read as one.** Wind wheels, the Gale Switch and the Vane Wheel show **pale sail blades** (S3/S2). Fog banks show a **slow swirl**. This is the readability rule from the Dungeon 3 spec (I5). Do not give pale sail blades to decoration that the fan cannot spin.
- Sails, banners and pennants in one room stream the same way, so the wind direction is readable. Gust lane streaks point the way the lane pushes.
- Light blocks are paler than the gust block, so the player can tell a block they can walk-push from one only the fan moves.
- Floor plates sit flush with the floor and use a brass ring so they read as targets for blocks.
- Put columns, banner poles and sails against walls or in symmetrical pairs. Keep the middle of combat rooms open.
- Keep fog banks in doorways or across paths, never covering a chest or a key item completely.

## 6. Enemies and bosses

| Enemy | Look | Sprite |
| --- | --- | --- |
| Gustwing | Broad, pale leaf-winged flier with a brown body, terracotta crest and forked sky-blue tail, about the size of the hero. Wings fold and flash pale during the 0.45 s dive tell | gustwing_idle.png (32x32, 2 frames) |
| Rootbound Husk | Hulking hollow trunk wrapped in roots, cracked core that glows pale before the slam; raises both arms during the 0.45 s tell | rootbound_husk_idle.png (32x32, 2 frames) |
| Vane Sentinel (mini-boss) | Tall limestone guardian with a spinning wind vane set in its chest, terracotta sash. Frame 1 raises both arms for the gust clap | vane_sentinel_idle.png (32x48, 2 frames) |
| Stormcrown Roc (boss) | Huge pale storm bird with sky-blue wing feathers and tail, brass hooked beak, and a crown of brass storm feathers. Frame 0 airborne with wings spread, frame 1 grounded with wings folded, frame 2 crown blazing | stormcrown_roc_idle.png (64x64, 3 frames) |
| Barkguard, Lashvine | Reused from Dungeon 2 | art/dungeon2/barkguard_idle.png, art/dungeon2/lashvine_idle.png |
| Beetle, cave bat | Reused generic enemies | art/beetle.png, art/bat.png |

- Silhouettes must stay distinct: the Gustwing is defined by its broad pale wings and forked tail, the Rootbound Husk by its blocky trunk and root arms, the Vane Sentinel by the wheel in its chest, and the Roc by its crown and wingspan.
- Pale sky blue marks wind: fan targets, fog swirls, gust streaks, and the tells of wind enemies.
- All regular enemies deal 1 damage for now.

## 7. Do's and don'ts

Do:

- Keep floors and walls pale limestone, and use dark outlines, doorways and drops for contrast.
- Mark every wind wheel and fan switch with pale sail blades, and every fog bank with a swirl.
- Use terracotta for banners and cloth accents, and brass for fittings, rims and hubs.
- Point sails, banners and gust streaks the same way within a room.
- Keep the same outline weight, top-left lighting and pixel density as Dungeons 1 and 2.
- Make Dungeon 3 feel brighter and more open than Dungeon 2, with moving air as its signature.

Don't:

- Don't use the blue-grey crypt stone of Dungeon 1 or the brown planks of Dungeon 2 for floors here.
- Don't use the indigo night palette of take B or the verdigris copper of take C.
- Don't put pale sail blades on decoration that the fan cannot spin.
- Don't let pale fog or pale blocks disappear against the pale floor; keep their outlines and swirls.
- Don't add colors outside the palette, anti-aliasing, partial alpha or blur.
- Don't use franchise names in file names; describe mood or function. Don't treat "Sunbleached Sky Shrine" as a dungeon name.

## 8. File manifest

| File | Size | Contents |
| --- | --- | --- |
| [art/dungeon3/sunbleached_sky_shrine_tileset.png](../../../art/dungeon3/sunbleached_sky_shrine_tileset.png) | 128x112 | 8x7 tiles of 16x16: flagstone floors, spiral medallion, walls and frieze, corners, doors, drops, deep pool, gust lanes, fog banks, vine curtain, wind bridge, wind seal |
| [art/dungeon3/sunbleached_sky_shrine_props.png](../../../art/dungeon3/sunbleached_sky_shrine_props.png) | 128x64 | Wind wheels, column, banner pole, sail, swing post, chests, pods, blocks, floor plates, lifts, Gale Switch, Vane Wheel, fan-gate marker, keys, Galeleaf Fan |
| [art/dungeon3/sunbleached_sky_shrine_palette.png](../../../art/dungeon3/sunbleached_sky_shrine_palette.png) | 128x80 | Palette swatches |
| [art/dungeon3/sunbleached_sky_shrine_palette.gpl](../../../art/dungeon3/sunbleached_sky_shrine_palette.gpl) | text | GIMP palette |
| [art/dungeon3/sunbleached_sky_shrine_palette.hex](../../../art/dungeon3/sunbleached_sky_shrine_palette.hex) | text | Hex palette |
| [art/dungeon3/gustwing_idle.png](../../../art/dungeon3/gustwing_idle.png) | 64x32 | Gustwing glide and dive tell |
| [art/dungeon3/rootbound_husk_idle.png](../../../art/dungeon3/rootbound_husk_idle.png) | 64x32 | Rootbound Husk idle and slam tell |
| [art/dungeon3/vane_sentinel_idle.png](../../../art/dungeon3/vane_sentinel_idle.png) | 64x48 | Vane Sentinel idle and gust clap tell |
| [art/dungeon3/stormcrown_roc_idle.png](../../../art/dungeon3/stormcrown_roc_idle.png) | 192x64 | Stormcrown Roc airborne, grounded, crown blazing |
| [art/dungeon3/README.md](../../../art/dungeon3/README.md) | text | Atlas coordinates and Godot 4.6 TileSet import notes |

Atlas coordinates for every tile and prop are listed in the asset README.
