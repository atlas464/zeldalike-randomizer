# Dungeon Theme Samples: Ember Crypt and Hanging Canopy

Purpose: visual theme samples for Dungeon 1 and Dungeon 2, for review. Design only; no game code or existing art is changed. Each dungeon shows four aspects, with three different takes on each (24 samples), plus a palette, a tiles-and-props sheet, and an enemy and boss sheet as supporting material.

All samples are top-down, classic 16-bit pixel art in one shared style: dark outlines, detailed pixel shading, and a small placeholder figure for scale. That figure is not the hero design; the only hero reference is [hero/concept/hero_base_cel_vigil.jpg](hero/concept/hero_base_cel_vigil.jpg) (Decided by Bryce, Dec 30, 2026). They are mood and direction references, not final in-game sprites.

## Chosen directions

Bryce picked **take C for Dungeon 1 (Ember Crypt)** and **take B for Dungeon 2 (Hanging Canopy)**, for every aspect of each dungeon.

| Dungeon | Pick | Art bible | Starter assets |
| --- | --- | --- | --- |
| Dungeon 1: Ember Crypt | Take C (entrance, brazier hall, mini-boss room, boss chamber) | [dungeon1/ART_DIRECTION.md](dungeon1/ART_DIRECTION.md) | [art/dungeon1/README.md](../../art/dungeon1/README.md) |
| Dungeon 2: Hanging Canopy | Take B (entrance, bridge walk, mini-boss room, boss chamber) | [dungeon2/ART_DIRECTION.md](dungeon2/ART_DIRECTION.md) | [art/dungeon2/README.md](../../art/dungeon2/README.md) |

The art bibles give the palette, grid, lighting, props, enemy looks, and rules for building rooms. The starter assets are native 16x16 pixel art drawn to those bibles.

## Shared style and difficulty step-up

- **Shared style:** the same top-down view, pixel density, outline weight, and hero sprite carry across both dungeons, so they read as one game.
- **Each dungeon is harder than the last.** Dungeon 1 is a closed crypt: flat stone floors, walls on every side, and a few hazards (braziers, bramble curtains) with sparse enemies. Dungeon 2 opens into a ruined canopy: floors break into deep gaps with thorn beds, paths stack in layers and split into islands, and tougher enemies (Barkguard with its bark shield, Lashvine with its long lash) appear in mixed pairs. The Dungeon 2 samples are meant to look busier and more dangerous than the Dungeon 1 samples while keeping the same art style.
- Sources: [DUNGEON_1.md](../DUNGEON_1.md), the Dungeon 2 spec ([DUNGEON_2.md](../DUNGEON_2.md); difficulty step-up table), [LEVEL_DESIGN.md](../LEVEL_DESIGN.md), [ITEM_DESIGN.md](../ITEM_DESIGN.md). Enemy names follow the enemy roster draft.

## Dungeon 1: Ember Crypt

**Theme:** a buried crypt of cold blue-grey stone, overgrown with dry brambles. Unlit braziers and bramble vine curtains gate the way, and the Emberseed's fire is the warm accent that opens them. Mini-boss: **Bramble Stalker**. Boss: **Briarheart**. Own item: **Emberseed**.

### Entrance

| Take | Image | Description |
| --- | --- | --- |
| A | ![Dungeon 1 entrance take A](dungeon1/entrance_take_a.png) | A bare, cold stone hall with burial slabs, urns, and thin dry brambles creeping along the walls; quiet and unlit. |
| B | ![Dungeon 1 entrance take B](dungeon1/entrance_take_b.png) | A round, root-lined chamber where one brazier burns in the middle, lighting the cracked floor and a skull niche. |
| C | ![Dungeon 1 entrance take C](dungeon1/entrance_take_c.png) | A formal crypt with a carved floor medallion, four bramble-wrapped monuments, and small braziers at the corners. |

### Brazier hall (signature hazard and puzzle)

| Take | Image | Description |
| --- | --- | --- |
| A | ![Dungeon 1 brazier hall take A](dungeon1/brazier_hall_take_a.png) | Three braziers in a row, one lit, with beetles, a bat, and brambles along the walls; the hero holds the Emberseed. |
| B | ![Dungeon 1 brazier hall take B](dungeon1/brazier_hall_take_b.png) | A split-level hall: two lit braziers on a raised ledge, a lower floor with urns and a chest, and a bramble-curtained arch. |
| C | ![Dungeon 1 brazier hall take C](dungeon1/brazier_hall_take_c.png) | A symmetrical hall lined with carved figures, lit braziers in each corner, and a bramble curtain over the north door. |

### Mini-boss room (Bramble Stalker)

| Take | Image | Description |
| --- | --- | --- |
| A | ![Dungeon 1 mini-boss take A](dungeon1/miniboss_take_a.png) | A round arena with a raised ring; the Bramble Stalker, a low spiny thorn beast, charges and kicks up dust, with seed pods in the corners. |
| B | ![Dungeon 1 mini-boss take B](dungeon1/miniboss_take_b.png) | A square stone room where the Bramble Stalker curls up for its thorn spin, ringed by flying thorns. |
| C | ![Dungeon 1 mini-boss take C](dungeon1/miniboss_take_c.png) | A torch-lit hall with alcoves where the Bramble Stalker bursts up through a broken floor pit, scattering stone. |

### Boss chamber (Briarheart)

| Take | Image | Description |
| --- | --- | --- |
| A | ![Dungeon 1 boss take A](dungeon1/boss_take_a.png) | Briarheart as a huge tangle of roots and briars spread across the floor, its orange core glowing in the center, with urns on either side. |
| B | ![Dungeon 1 boss take B](dungeon1/boss_take_b.png) | Briarheart burning, its briar crown on fire around a blazing core, ringed by thorn spikes, with braziers in the corners. |
| C | ![Dungeon 1 boss take C](dungeon1/boss_take_c.png) | Briarheart as a root wall across the top of the room, core exposed, with creeping vine hazards, braziers, and the hero firing the Emberseed. |

### Supporting material

| Sheet | Image | Description |
| --- | --- | --- |
| Palette | ![Dungeon 1 palette](dungeon1/palette.png) | 16 colors sampled from the Dungeon 1 samples: cold blue-grey stone, brown bramble, and ember oranges and gold. |
| Tiles and props | ![Dungeon 1 tiles and props](dungeon1/tiles_props.png) | Stone floors and walls, pillar, sarcophagus, urn, chest, unlit and lit braziers, bramble curtain, doors, stairs, and an ember seed. |
| Enemies and boss | ![Dungeon 1 enemy and boss sheet](dungeon1/enemy_boss_silhouettes.png) | Beetle, cave bat, Thornling, Sporepod, Cinder Moth, Bramble Stalker, and Briarheart, each with a silhouette below. |

## Dungeon 2: Hanging Canopy

**Theme:** a ruined canopy walkway strung between giant trees, split by deep gaps with thorn beds at the bottom. Swing branches and vine posts cross the gaps, and hanging bridges link the platforms. Own item: **Vine Whip**. Mini-boss: **Canopy Snapper**, a long bark-plated vine serpent. Boss: **Boughmother**, a huge flowering tree spirit with three phases, on a central island. Regular enemies: **Barkguard** (bark shield) and **Lashvine** (rooted lash), plus beetles and bats.

Compared with Dungeon 1, these samples add thorn-bed gaps, layered walkways, split arenas, and enemies that attack from range or behind shields.

### Entrance

| Take | Image | Description |
| --- | --- | --- |
| A | ![Dungeon 2 entrance take A](dungeon2/entrance_take_a.png) | A sunlit plank deck between giant trunks, with a central gap full of thorn branches, hanging swing branches, and stairs up the sides. |
| B | ![Dungeon 2 entrance take B](dungeon2/entrance_take_b.png) | A shaded, root-choked ruin: a stone arch at the bottom, broken walkways, and bridges climbing to a high platform under shafts of light. |
| C | ![Dungeon 2 entrance take C](dungeon2/entrance_take_c.png) | A dusk entrance inside a hollow tree, lit by lanterns, with a ladder across a thorn gap and side bridges leading off into the dark. |

### Bridge walk (signature hazard: gaps and swing branches)

| Take | Image | Description |
| --- | --- | --- |
| A | ![Dungeon 2 bridge walk take A](dungeon2/bridge_walk_take_a.png) | A plank walkway crossing two thorn-bed gaps, with hanging swing seats, a Barkguard with its shield in the middle, and a chest on the top ledge. |
| B | ![Dungeon 2 bridge walk take B](dungeon2/bridge_walk_take_b.png) | Layered walkways over a deep pit: a sagging hanging bridge below, a ladder up the middle, a Barkguard and a bat above, and stairs on both sides. |
| C | ![Dungeon 2 bridge walk take C](dungeon2/bridge_walk_take_c.png) | A diagonal chain of small plank platforms between huge trunks, split by deep thorn-bed gaps, with pale-tipped swing branches; the hero swings across on the Vine Whip while a Barkguard with its shield, a rooted Lashvine, and bats guard the far platforms and a chest. |

### Mini-boss room (Canopy Snapper)

| Take | Image | Description |
| --- | --- | --- |
| A | ![Dungeon 2 mini-boss take A](dungeon2/miniboss_take_a.png) | An oval plank platform where the Canopy Snapper arches over the hero from the canopy, jaws open, with seed pods at the sides. |
| B | ![Dungeon 2 mini-boss take B](dungeon2/miniboss_take_b.png) | The Canopy Snapper coiled on the platform, sweeping its tail in a half circle that throws up dust and leaves, while the hero dodges with sword raised. |
| C | ![Dungeon 2 mini-boss take C](dungeon2/miniboss_take_c.png) | Phase 2: the Canopy Snapper drops head-first from the canopy onto a platform torn open by claw marks, as the hero steps aside. |

### Boss chamber (Boughmother)

| Take | Image | Description |
| --- | --- | --- |
| A | ![Dungeon 2 boss take A](dungeon2/boss_take_a.png) | Phase 1: Boughmother rooted on a central island, petals closed over its core, with a blossom crown, root arms, and side platforms linked by pale-tipped swing branches. |
| B | ![Dungeon 2 boss take B](dungeon2/boss_take_b.png) | Phase 2: the petals open on a glowing golden core, thorn pods hang and fall around the arena, and the hero swings a vine whip on the island's edge. |
| C | ![Dungeon 2 boss take C](dungeon2/boss_take_c.png) | Phase 3: Boughmother with its golden core blazing and branch arms raised, on a central island between two side platforms linked by pale-tipped swing branches, with thorn pods, thorny vines, and falling petals across the gaps. |

### Supporting material

| Sheet | Image | Description |
| --- | --- | --- |
| Palette | ![Dungeon 2 palette](dungeon2/palette.png) | 16 colors sampled from the Dungeon 2 samples: deep shadow, warm bark and plank browns, moss and leaf greens, and pale yellow-green light. |
| Tiles and props | ![Dungeon 2 tiles and props](dungeon2/tiles_props.png) | Plank floors, broken planks, rope railings, trunk base, hanging vines, swing branch with pale curled tip, vine post, hanging bridge, thorn bed, ladder, vine slide, chest, seed pod, canopy switch ring, and trunk door. |
| Enemies and boss | ![Dungeon 2 enemy and boss sheet](dungeon2/enemy_boss_silhouettes.png) | Beetle, cave bat, Barkguard, Lashvine, Canopy Snapper, and Boughmother, each with a silhouette below. |

## Notes for review

- The samples show direction, not final sprites. The starter assets linked above are redrawn on the game's 16x16 sprite grid.
- Thornling, Sporepod, Cinder Moth, Barkguard, and Lashvine are proposed names from the enemy roster draft and may change after review.
- Dungeon 1 is **Ember Crypt** and Dungeon 2 is **Hanging Canopy** (accepted by Bryce, Dec 27, 2026).
