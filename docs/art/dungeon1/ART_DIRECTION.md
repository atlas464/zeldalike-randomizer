# Art Direction: Ember Crypt (Dungeon 1)

**Chosen direction: take C**, picked by Bryce for every aspect of Dungeon 1 (entrance, brazier hall, mini-boss room, boss chamber). This is the art bible for building Ember Crypt rooms. The starter assets that go with it are in [art/dungeon1/](../../../art/dungeon1/README.md). Overview of all samples: [THEMES.md](../THEMES.md).

Dungeon 1 is the **Ember Crypt**: a buried crypt of cold blue-grey stone, overgrown with dry brown brambles. Braziers and bramble vine curtains gate the way, and the Emberseed's fire is the warm accent that opens them. Mini-boss: **Bramble Stalker**. Boss: **Briarheart**. Own item: **Emberseed**.

## 1. Reference images (take C)

| Entrance | Brazier hall |
| --- | --- |
| ![Ember Crypt entrance, take C](entrance_take_c.png) | ![Ember Crypt brazier hall, take C](brazier_hall_take_c.png) |

| Mini-boss room (Bramble Stalker) | Boss chamber (Briarheart) |
| --- | --- |
| ![Ember Crypt mini-boss room, take C](miniboss_take_c.png) | ![Ember Crypt boss chamber, take C](boss_take_c.png) |

What the four takes have in common, and what to carry into the game:

- **Entrance:** a formal, symmetrical crypt. A carved circular floor medallion sits in the middle, four stone monuments wrapped in dry brambles stand around it, small lit braziers sit at the corners, and barred windows and arched side doors are set into the walls.
- **Brazier hall:** a symmetrical hall lined with carved standing figures along the side walls, a lit brazier in each corner throwing warm pools of light, and a green vine curtain hanging over the north door.
- **Mini-boss room:** a torch-lit hall with arched alcoves holding skulls along the walls, brambles piled in the corners, and a square stone-rimmed pit in the floor where the Bramble Stalker bursts up.
- **Boss chamber:** Briarheart is a huge knot of roots and vines grown into the north wall, with a glowing ember core in the middle. Thick roots spread across the floor and walls. Two braziers stand on stone plinths left and right of it, and brambles crowd the edges of the room.

## 2. Palette

Use only these colors. Every starter asset in art/dungeon1/ is quantized to this palette. Files: [ember_crypt_palette.png](../../../art/dungeon1/ember_crypt_palette.png), [ember_crypt_palette.gpl](../../../art/dungeon1/ember_crypt_palette.gpl), [ember_crypt_palette.hex](../../../art/dungeon1/ember_crypt_palette.hex).

![Ember Crypt palette](../../../art/dungeon1/ember_crypt_palette.png)

| Key | Hex | Role |
| --- | --- | --- |
| K | #0b0d14 | Outline around props, enemies and bosses; deepest shadow line at the base of north walls |
| V | #05060a | Void: inside open doorways and the bottom of pits and stairs |
| P | #0f1420 | Pit walls and depth just above the void |
| S0 | #171d2b | Darkest stone: cracks, mortar in wall faces, shadow under objects |
| S1 | #232b3c | Dark stone: grout between floor slabs, recessed carving |
| S2 | #313b4f | Stone shadow side; shaded face of slabs |
| S3 | #414d64 | **Base floor stone** and prop stone |
| S4 | #56637c | Stone lit edge (top and left of slabs); **wall cap stones** |
| S5 | #6f7c95 | Stone highlight: lit lip where a north wall's cap meets its face |
| B0 | #2a1710 | Bramble darkest, shadow under bramble strands |
| B1 | #4a2a1a | Bramble dark |
| B2 | #6e4226 | **Bramble mid**, the main bramble color |
| B3 | #9a6438 | Bramble light strands |
| B4 | #c08a50 | Thorn tips on brambles |
| E0 | #7a2410 | Ember deep red, base of flames, dying embers |
| E1 | #c4461a | Ember orange, outer flame |
| E2 | #f07a24 | Flame orange |
| E3 | #ffb43c | Flame yellow; enemy eye glow |
| E4 | #ffe89a | Flame core, hottest point |
| G0 | #1b2c16 | Vine curtain background, darkest green |
| G1 | #2f4a22 | Vine dark; moss in grout |
| G2 | #4a6a2e | **Vine curtain mid green** |
| G3 | #6f8e40 | Vine light, leaf highlights; pale rear of the Bramble Stalker |
| M0 | #3a3a44 | Iron dark (door bands, moth wing markings) |
| M1 | #5e5e6a | Iron mid; Cinder Moth wings |
| M2 | #8a8a96 | Iron light |
| N0 | #8a8270 | Bone shadow; Sporepod stem shadow |
| N1 | #c8c0a8 | Bone; **Sporepod pale cap** |
| W0 | #3a2418 | Wood dark (door planks, chest shadow) |
| W1 | #5e3c24 | Wood mid (doors, chests) |
| W2 | #86603a | Wood light |
| Y0 | #8a6820 | Gold dark (locks, chest bands) |
| Y1 | #d0a838 | Gold (locks, keys, chest fittings) |
| R0 | #6e1c2a | Red thorn dark |
| R1 | #b0303a | **Thornling head thorn** red |
| A0 | #8a8a80 | Ash and smoke dark |
| A1 | #bcb8aa | Smoke light |

Color balance: about 80% cold blue-grey stone, 10-15% dry brown bramble, and small amounts of warm fire. Green appears only on vine curtains, moss and creeping briars. Fire colors (E0-E4) are reserved for flames, embers, the Emberseed, glowing cores and enemy tells.

## 3. Tile size and grid

- **Tile size: 16x16 px.** Every existing tile in the repo is 16x16 (art/dungeon_floor.png, art/wall_brick.png, art/ledge.png, art/vine_curtain.png), tools/gen_sprites.py uses T = 16, and doors, curtains and gates are sized in multiples of 16.
- **Viewport: 1920x1080 px**, native, with 96x96 tiles (project.godot: canvas_items stretch, keep aspect, nearest-neighbor filtering). The 16x16 source tiles are shown at 6x; see docs/art/README.md.
- A room is one screen: 1920x1080, which is **20 tiles wide**. 1080 is not a multiple of 96 (11.25 tiles), so the vertical layout follows the existing rooms instead of a strict 96 px row count: the north wall fills y 0-96, the south wall fills y 984-1080, and both are 96 px thick, as in rooms/d1_entrance.tscn. Floor rows between them do not need to start on a 96 px boundary.
- Doors sit in the middle of each wall, 16 px thick, matching the existing door positions.
- The hero sprite is 24x24 per frame (art/player.png). Use it as the scale reference: small enemies fit in 16x16, the mini-boss is 32x32, the boss is 48x48.
- Tilesets and props sheets have no spacing and no margin, so atlas cell (col, row) starts at pixel (col x 16, row x 16).

## 4. Lighting and mood

- **Mood:** cold, still and formal. The crypt is dim blue-grey, and warmth comes only from fire.
- **Light direction:** from above. Top and left edges of stone are lighter (S4, S5); bottom and right edges are darker (S2, S1). North walls show a shadowed front face under a lit lip. South walls show mostly their top.
- **Braziers** are the only warm light sources. A lit brazier may tint nearby floor warm, but keep the tint subtle and inside the palette (no new colors, no gradients or alpha blending). Unlit braziers stay cold grey.
- **Contrast:** floors are mid-value (S3) so the hero, enemies and items stand out. Pits and open doorways are near black (V, P). Walls are lighter on top (S4) than the floor so the room boundary reads clearly.
- Outlines: tiles have no outer outline; props, enemies and bosses get a 1 px K outline.

## 5. Materials and props

| Element | Look | Starter asset |
| --- | --- | --- |
| Floor | Large rectangular flagstone slabs in staggered rows, dark grout, slight tone variation | floor_a, floor_b, floor_cracked, floor_mossy, floor_dark |
| Floor medallion | Carved circular ring, 2x2 tiles, small ember-shaped motif in the center | medallion_tl/tr/bl/br |
| Walls | Cap stones on top; north walls add a shadowed brick face | wall_top, wall_north_face, wall_south, wall_west, wall_east, corners |
| Doors | Wooden plank doors with iron bands; locked doors have a gold lock; boss door is a stone slab with a gold emblem | door_* |
| Pits | Broken floor with jagged stone rims, near-black depth | pit_* |
| Brambles | Dry brown thorny tangles on the floor and wrapped around monuments; burned brambles leave ash and embers | bramble, bramble_burned, monument_bramble, bramble_wall |
| Vine curtain | Green hanging vines over a doorway; burned state is transparent with charred stubs | vine_curtain, vine_curtain_burned |
| Braziers | Grey stone bowl on a pedestal, flame in E1-E4 | brazier_lit_1/2, brazier_unlit |
| Burial props | Urns, sarcophagi, skulls and bones, hooded statues | urn, urn_broken, sarcophagus, bones, statue_hooded |
| Chests and keys | Wooden chests with gold bands | chest_closed, chest_open, small_key, boss_key |

Placement rules:

- Keep rooms readable: hazards (brambles, pits, thorn patches) must contrast with the floor. Brambles are brown on blue-grey, pits are near black with a light rim.
- Put monuments, statues and sarcophagi against walls or in symmetrical pairs, as in take C. Keep the middle of combat rooms open.
- Symmetry is part of the look of take C: mirror braziers, monuments and alcoves across the room where the layout allows.

## 6. Enemies and bosses

| Enemy | Look | Sprite |
| --- | --- | --- |
| Thornling | Small knot of bramble on two root legs, single red thorn on its head; the head thorn glows orange (E2, E3) during the 0.6 s lunge tell | thornling_idle.png (16x16, 2 frames) |
| Sporepod | Squat puffball mushroom with a pale cap (N1), rooted to the floor; the cap swells pale yellow (E3) during the 0.8 s shot tell | sporepod_idle.png (16x16, 2 frames) |
| Cinder Moth | Grey moth (M0-M2) with ember-orange wing tips (E1, E2); wings flare orange before a dive | cinder_moth_idle.png (16x16, 2 frames) |
| Bramble Stalker (mini-boss) | Low spiny thorn beast with a bristling back, armored plates, and a pale weak spot on its rear | bramble_stalker_idle.png (32x32) |
| Briarheart (boss) | Huge knot of roots and vines on the north wall with an ember core; vine armor closed (dim core) or burned open (bright core) | briarheart_idle.png (48x48, 2 frames) |

- Enemy tells use warm colors (E2, E3) so they read against the cold stone.
- Damage flashes and state tints (for example the Bramble Stalker's stunned blue-grey or pale-green recovery) can be done with modulate on the sprite; they do not need extra frames.
- All enemies deal 1 damage for now.

## 7. Do's and don'ts

Do:

- Keep the cold blue-grey stone as the base and use fire as the only strong warm accent.
- Use dry brown brambles, not green ones, for bramble hazards and wrapped monuments.
- Keep green for vine curtains, moss and Briarheart's creeping briars.
- Keep 1 px outlines on props and characters, and top-left lighting on everything.
- Keep pixel edges hard: no anti-aliasing, no partial alpha, no blur.

Don't:

- Don't use bright saturated floors; the floor must stay darker and quieter than the characters.
- Don't add colors outside the palette.
- Don't make brambles look lush or leafy; they are dry and dead until burned.
- Don't light rooms evenly. Warm light belongs around lit braziers only.
- Don't use franchise names in file names; describe mood or function.

## 8. File manifest

| File | Size | Contents |
| --- | --- | --- |
| [art/dungeon1/ember_crypt_tileset.png](../../../art/dungeon1/ember_crypt_tileset.png) | 128x96 | 8x6 tiles of 16x16: floors, medallion, walls, corners, doors, pits, brambles, vine curtain, hazards |
| [art/dungeon1/ember_crypt_props.png](../../../art/dungeon1/ember_crypt_props.png) | 128x64 | Braziers, urns, chests, bones, monument, statue, sarcophagus, Emberseed, keys, overlays, smoke |
| [art/dungeon1/ember_crypt_palette.png](../../../art/dungeon1/ember_crypt_palette.png) | 128x80 | Palette swatches |
| [art/dungeon1/ember_crypt_palette.gpl](../../../art/dungeon1/ember_crypt_palette.gpl) | text | GIMP palette |
| [art/dungeon1/ember_crypt_palette.hex](../../../art/dungeon1/ember_crypt_palette.hex) | text | Hex palette |
| [art/dungeon1/thornling_idle.png](../../../art/dungeon1/thornling_idle.png) | 32x16 | Thornling idle and tell |
| [art/dungeon1/sporepod_idle.png](../../../art/dungeon1/sporepod_idle.png) | 32x16 | Sporepod idle and tell |
| [art/dungeon1/cinder_moth_idle.png](../../../art/dungeon1/cinder_moth_idle.png) | 32x16 | Cinder Moth, two wing frames |
| [art/dungeon1/bramble_stalker_idle.png](../../../art/dungeon1/bramble_stalker_idle.png) | 32x32 | Bramble Stalker idle |
| [art/dungeon1/briarheart_idle.png](../../../art/dungeon1/briarheart_idle.png) | 96x48 | Briarheart closed and exposed |
| [art/dungeon1/README.md](../../../art/dungeon1/README.md) | text | Atlas coordinates and Godot 4.6 TileSet import notes |

Atlas coordinates for every tile and prop are listed in the asset README.
