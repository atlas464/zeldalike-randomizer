# Art Direction: Hanging Canopy (Dungeon 2)

**Chosen direction: take B**, picked by Bryce for every aspect of Dungeon 2 (entrance, bridge walk, mini-boss room, boss chamber). This is the art bible for building Hanging Canopy rooms. The starter assets that go with it are in [art/dungeon2/](../../../art/dungeon2/README.md). Overview of all samples: [THEMES.md](../THEMES.md).

Dungeon 2 is the **Hanging Canopy** (working name): a ruined canopy walkway strung between giant trees, split by thorn-bed gaps, crossed by swinging from branches and vine posts with the Vine Whip. Mini-boss: **Canopy Snapper**. Boss: **Boughmother** (3 phases). Enemies: **Barkguard** (bark shield) and **Lashvine** (rooted lash). Own item: **Vine Whip**.

## 1. Reference images (take B)

| Entrance | Bridge walk |
| --- | --- |
| ![Hanging Canopy entrance, take B](entrance_take_b.png) | ![Hanging Canopy bridge walk, take B](bridge_walk_take_b.png) |

| Mini-boss room (Canopy Snapper) | Boss chamber (Boughmother) |
| --- | --- |
| ![Hanging Canopy mini-boss room, take B](miniboss_take_b.png) | ![Hanging Canopy boss chamber, take B](boss_take_b.png) |

What the four takes have in common, and what to carry into the game:

- **Entrance:** a shaded, root-choked ruin. A stone arch overgrown with roots at the bottom leads onto broken plank walkways, and bridges climb to a high platform under shafts of green light. Giant trunks and hanging vines frame the scene, and pale curled branch tips mark swing points.
- **Bridge walk:** layered walkways over a deep pit. A sagging hanging bridge crosses below, a ladder climbs the middle, stairs run up both sides, and moss and ferns grow along the plank edges. Rope rails edge the drops.
- **Mini-boss room:** a broad plank platform between trunks, with the Canopy Snapper, a long bark-scaled serpent, coiled on it. Broken edges show thorn beds below, and roots and leaves surround the arena.
- **Boss chamber:** Boughmother, a great trunk crowned with pink blossoms, stands on a central island with its golden core glowing in a hollow. Side platforms are linked by swing branches, thorn pods hang and fall, and the gaps below are filled with tangled thorny roots.

Compared with Dungeon 1, rooms are more open and broken up: floors end at gaps, paths stack in layers, and danger comes from drops as well as enemies.

## 2. Palette

Use only these colors. Every starter asset in art/dungeon2/ is quantized to this palette. Files: [hanging_canopy_palette.png](../../../art/dungeon2/hanging_canopy_palette.png), [hanging_canopy_palette.gpl](../../../art/dungeon2/hanging_canopy_palette.gpl), [hanging_canopy_palette.hex](../../../art/dungeon2/hanging_canopy_palette.hex).

![Hanging Canopy palette](../../../art/dungeon2/hanging_canopy_palette.png)

| Key | Hex | Role |
| --- | --- | --- |
| K | #0c0f0a | Outline around props, enemies and bosses; dark lip at deck edges |
| V | #070a0c | Void: deepest part of gaps and open doorways |
| D0 | #101a1c | Gap shadow, dark teal |
| D1 | #1b2a28 | Gap mid, faint distant shapes in the depth |
| T0 | #241710 | Thorn bed shadow |
| T1 | #3a2618 | Thorn branch dark |
| T2 | #5a3c24 | Thorn branch mid |
| W0 | #2e1e12 | Wood darkest: gaps between planks, plank ends |
| W1 | #4a3220 | Wood dark: grain, shadow |
| W2 | #6b4a2c | **Plank mid**, base walkway color |
| W3 | #8a6440 | Plank light |
| W4 | #a8825a | Plank highlight, top edge of planks |
| B0 | #3a2a1e | Bark dark, trunk shadow |
| B1 | #5a4230 | **Bark mid**, trunks and the Barkguard's shield |
| B2 | #7c6044 | Bark light, lit ridges |
| M0 | #16280f | Moss darkest |
| M1 | #274414 | Moss dark |
| M2 | #3d6420 | **Leaf mid**, vines and ferns |
| M3 | #5c8a2e | Leaf light |
| M4 | #86b043 | Leaf highlight, light through the canopy |
| P0 | #cfc890 | **Pale swing tip**: marks Vine Whip targets |
| P1 | #f0ecc0 | Pale tip highlight |
| F0 | #8a3e5c | Blossom dark |
| F1 | #c46a8a | **Blossom pink**, Boughmother's crown |
| F2 | #e8a4b8 | Blossom light |
| E1 | #c4461a | Ember orange (shared with Dungeon 1), lantern flame edge |
| E2 | #f07a24 | Flame orange |
| E3 | #ffb43c | Flame yellow; boss core; enemy eyes |
| E4 | #ffe89a | Core center, hottest point |
| Y0 | #8a6820 | Gold dark (locks, chest bands, switch ring) |
| Y1 | #d0a838 | Gold |
| S1 | #34383a | Ruin stone dark |
| S2 | #4e5456 | Ruin stone mid |
| S3 | #6c7474 | Ruin stone light |
| S4 | #8e9694 | Ruin stone highlight |
| N0 | #6e6a58 | Rope and dry vine shadow; thorn pale shadow |
| N1 | #a8a184 | Rope light; pale thorns on thorn beds and pods |
| R0 | #5e1c22 | Dark red (Snapper mouth, red thorn shadow) |
| R1 | #9a3030 | Red thorn, Lashvine barb |

Color balance: warm browns (planks, bark) about 55%, greens (moss, leaves, vines) about 25%, dark gap depths about 15%, and small accents: pale tips, pink blossoms, gold and fire. The ember and flame colors E1-E4 are shared with Dungeon 1 so fire reads the same across the game.

## 3. Tile size and grid

- **Tile size: 16x16 px**, the same as Dungeon 1 and every existing tile in the repo (art/dungeon_floor.png, art/wall_brick.png, art/ledge.png), so both dungeons share one grid and one TileSet setup.
- **Viewport: 1920x1080 px**, native, with 96x96 tiles (project.godot: canvas_items stretch, keep aspect, nearest-neighbor filtering). The 16x16 source tiles are shown at 6x; see docs/art/README.md.
- A room is one screen, 1920x1080, 20 tiles wide. 1080 is not a multiple of 96, so vertical placement follows the existing rooms: boundary walls are 96 px thick at the top (y 0-96) and bottom (y 984-1080).
- Gaps, bridges and ladders are built from 16x16 tiles. A gap should be at least 2 tiles wide so the depth reads.
- The hero is 24x24 per frame. Barkguard is 24x24, Lashvine 16x32, Canopy Snapper 48x32, Boughmother 64x64.
- Tilesets and props sheets have no spacing and no margin; atlas cell (col, row) starts at pixel (col x 16, row x 16).

## 4. Lighting and mood

- **Mood:** shaded, humid and overgrown, with green daylight filtering down from the canopy. Warmer and greener than the Ember Crypt, but still dark enough for the hero and enemies to stand out.
- **Light direction:** from above. Plank tops get W4 highlights, lower edges and gaps between planks get W0. Deck edges facing a gap to the south get a dark lip (W0, K) so the drop reads.
- **Depth:** gaps are dark teal-black (D0, V), clearly darker than the planks. Thorn beds at the bottom of gaps use T0-T2 with pale thorns (N1) so the player sees what is down there.
- **Shafts of light** from the canopy can be suggested with lighter leaf colors (M3, M4) on surfaces, not with transparent overlays.
- Outlines: tiles have no outer outline; props, enemies and bosses get a 1 px K outline.

## 5. Materials and props

| Element | Look | Starter asset |
| --- | --- | --- |
| Walkway floor | Wooden planks, 4 px per plank, staggered end joints, grain and nails | planks_h_a, planks_h_b, planks_v, planks_mossy, planks_broken |
| Deck edges | Plank edge with a dark lip where the deck meets a gap | deck_edge_n/s/e/w |
| Gaps | Deep dark drop between walkways, shadow on the side next to a deck | gap_middle, gap_n/s/e/w, gap_nw/ne/sw/se |
| Thorn bed | Tangled thorny branches at the bottom of a gap | thorn_bed |
| Room boundary | Giant trunk bark with vertical ridges; trunk foot with roots | trunk_wall, trunk_base |
| Ruins | Mossy stone walls and the root-covered stone entrance arch | ruin_wall_mossy, stone_arch (prop) |
| Bridges and ladders | Hanging plank bridge with rope sides; ladders across gaps | bridge_start/mid/end, ladder, ladder_top |
| Rails | Rope railings along drops | rope_rail_h, rope_rail_v |
| Swing targets | Branches and vine posts with a **pale curled tip** (P0, P1) | swing_branch_e/w/s/n, swing_branch_prop_1/2, vine_post |
| Doors | Plank doors in a bark frame with vine bands; locked doors have a gold lock; boss door has a blossom emblem | door_* |
| Plants | Hanging vines, ferns, blossoms, fallen petals, seed pods, stumps | hanging_vines, fern, blossom_cluster, petals, seed_pod, stump |
| Other props | Lanterns, chests, canopy switch ring, thorn pods, root barriers, vine slide | lantern_lit/unlit, chest_closed/open, canopy_switch, thorn_pod, root_barrier, vine_slide |

Placement rules:

- **Every Vine Whip target must show a pale curled tip** (P0/P1). This is the readability rule from the Dungeon 2 spec (I5). Do not use pale tips on decoration that cannot be swung from.
- Gaps must read as dangerous at a glance: dark depth, a dark lip on the deck edge, and thorn beds visible in some gaps.
- Layer paths: use ladders, stairs, bridges and hanging vines to show height, as in the bridge walk take B.
- Use moss and ferns along plank edges and trunk bases, not scattered evenly over the floor.

## 6. Enemies and bosses

| Enemy | Look | Sprite |
| --- | --- | --- |
| Barkguard | Hunched green figure behind a slab of bark held like a shield; shield faces the hero | barkguard_idle.png (24x24) |
| Lashvine | Rooted vine stalk with a barbed tip, taller than the hero; leans back and curls its tip during the 0.5 s wind-up | lashvine_idle.png (16x32, 2 frames) |
| Canopy Snapper (mini-boss) | Long bark-scaled serpent coiled on the platform, jaws open, moss on its back | canopy_snapper_idle.png (48x32) |
| Boughmother (boss) | Great trunk crowned with pink blossoms, golden core in a hollow, root arms. Phase 1: petals closed over a dim core. Phase 2: petals open on a glowing core. Phase 3: core blazing, branch arms raised | boughmother_idle.png (64x64, 3 frames) |

- Silhouettes must stay distinct from Dungeon 1 enemies: the Barkguard is defined by its shield slab, the Lashvine by its tall stalk.
- All enemies deal 1 damage for now.

## 7. Do's and don'ts

Do:

- Keep plank walkways warm brown and gaps dark, so walkable ground and drops separate clearly.
- Mark every swing branch and vine post with a pale curled tip.
- Use pink blossoms for Boughmother and as sparse decoration.
- Keep the same outline weight, top-left lighting and pixel density as Dungeon 1.
- Make Dungeon 2 look busier and more dangerous than Dungeon 1: more gaps, layers and hazards.

Don't:

- Don't use the blue-grey crypt stone for floors here; stone appears only in ruins and the entrance arch.
- Don't make gaps the same value as the floor.
- Don't use pale tips on non-interactive branches.
- Don't add colors outside the palette, anti-aliasing, partial alpha or blur.
- Don't use franchise names in file names; describe mood or function.

## 8. File manifest

| File | Size | Contents |
| --- | --- | --- |
| [art/dungeon2/hanging_canopy_tileset.png](../../../art/dungeon2/hanging_canopy_tileset.png) | 128x96 | 8x6 tiles of 16x16: planks, deck edges, trunk walls, rails, ladders, doors, gaps, thorn bed, bridge, swing branches |
| [art/dungeon2/hanging_canopy_props.png](../../../art/dungeon2/hanging_canopy_props.png) | 128x64 | Vine post, hanging vines, stone arch, swing branches, fern, blossoms, seed pods, chests, stump, lanterns, switch, thorn pod, petals, root barrier |
| [art/dungeon2/hanging_canopy_palette.png](../../../art/dungeon2/hanging_canopy_palette.png) | 128x80 | Palette swatches |
| [art/dungeon2/hanging_canopy_palette.gpl](../../../art/dungeon2/hanging_canopy_palette.gpl) | text | GIMP palette |
| [art/dungeon2/hanging_canopy_palette.hex](../../../art/dungeon2/hanging_canopy_palette.hex) | text | Hex palette |
| [art/dungeon2/barkguard_idle.png](../../../art/dungeon2/barkguard_idle.png) | 24x24 | Barkguard idle |
| [art/dungeon2/lashvine_idle.png](../../../art/dungeon2/lashvine_idle.png) | 32x32 | Lashvine idle and wind-up |
| [art/dungeon2/canopy_snapper_idle.png](../../../art/dungeon2/canopy_snapper_idle.png) | 48x32 | Canopy Snapper idle |
| [art/dungeon2/boughmother_idle.png](../../../art/dungeon2/boughmother_idle.png) | 192x64 | Boughmother phases 1-3 |
| [art/dungeon2/README.md](../../../art/dungeon2/README.md) | text | Atlas coordinates and Godot 4.6 TileSet import notes |

Atlas coordinates for every tile and prop are listed in the asset README.
