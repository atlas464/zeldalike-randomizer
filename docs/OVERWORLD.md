# Overworld Plan

Purpose: a plan for turning the single-screen `overworld.tscn` into a multi-screen overworld that links Dungeon 1 (Ember Crypt, own item Emberseed), Dungeon 2 (Hanging Canopy), Dungeon 3 and the planned Dungeons 4 to 10. Dungeon 2 and Dungeon 3 are built in code. **Design only.** No game code, scenes or assets change with this document. Rule IDs `R1`–`R14` and constraints `C1`/`C2` come from [LEVEL_DESIGN.md](LEVEL_DESIGN.md); item rules `I1`–`I11` come from [ITEM_DESIGN.md](ITEM_DESIGN.md). Everything marked **Default** is a proposal made for this draft, not a decision by Bryce. Points marked **Decided by Bryce (Dec 27)** are settled and listed under [Decisions](#decisions-bryce-dec-27). Choices that need Bryce are collected under [Open questions for Bryce](#open-questions-for-bryce).

> **Placeholder:** the names and design of the dungeon items mentioned above are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

## Decisions (Bryce, Dec 27)

| # | Decision | Where it applies |
| --- | --- | --- |
| 1 | Keep the 8 by 8 grid for now. Bryce expects it will be too small later, and the overworld will be finalized later. | [Screen grid](#screen-grid) |
| 2 | Screens scroll into each other, in the classic 16-bit top-down style, rather than flipping. | [Movement between screens](#movement-between-screens) |
| 3 | Overworld enemies: a killed enemy stays gone while the player remains on the overworld, and respawns after the player enters a cave or dungeon and comes back out. | [Overworld enemies](#overworld-enemies) |
| 4 | All regular enemies deal 1 damage for now. | [Overworld enemies](#overworld-enemies) |
| 5 | Names for Dungeons 3 to 10 are deferred. | [Dungeon placement](#dungeon-placement) |
| 6 | Shop items will be in the randomizer pool eventually. The first goal is a working vanilla playthrough, so shop randomization comes after that. | [Shops and healing spots](#shops-and-healing-spots) |
| 7 | Dungeon 1 is named **Ember Crypt** and Dungeon 2 is named **Hanging Canopy** (accepted Dec 27, 2026). | [Dungeon placement](#dungeon-placement) |

## The current overworld

Checked against `main` at `413fd87`.

- `overworld.tscn` is one 320x180 screen (the project viewport size). It uses `room.gd`, so its `dungeon_id` falls back to `dungeon_1`.
- The floor is tiled grass. All four edges are solid brick walls, so the player cannot leave the screen.
- A castle sprite sits at the top center, at (160, 56). An invisible door, `DoorCave`, at (160, 68) leads to `rooms/d1_entrance.tscn` and arrives at `FromSouth`.
- `FromCave` at (160, 100) is where the hero lands when leaving Dungeon 1. The hero starts at (160, 120).
- A canopy sprite sits at (72, 56). A second invisible door, `DoorCanopy`, at (72, 68) is a test entrance to Dungeon 2: it leads to `rooms/d2_entrance.tscn` and arrives at `FromSouth`. `FromCanopy` at (72, 100) is where the hero lands when leaving Dungeon 2.
- A shrine sprite sits at (248, 56). A third invisible door, `DoorShrine`, at (248, 68) is a test entrance to Dungeon 3: it leads to `rooms/d3_entrance.tscn` and arrives at `FromSouth`. `FromShrine` at (248, 100) is where the hero lands when leaving Dungeon 3.
- There are no enemies, chests, shops or NPCs.
- `game.gd` plays `music_overworld_dark.ogg` when the scene path ends in `overworld.tscn`, and `player.gd` plays grass footsteps on that same scene. Both checks match one exact file name, so new overworld screens will need a different way to be recognized (see Implementation notes).
- After a defeat outside a dungeon room, the current scene reloads at its default start point. On a multi-screen overworld that means the screen where the hero fell.

## Design goals

1. **No limit is placed on what overworld items can gate for now (Decided by Bryce, Dec 30, 2026).** They can be required; for example, all present-era items, including the present's overworld items, are needed before the past opens. They can still open optional areas, heart pieces, caches and shortcuts. **Superseded (Dec 30, 2026):** the earlier goal that overworld items open only optional content.
2. **Later items send the player back** to earlier areas (DESIGN.md, Retroactive Progression; R13). Every earlier region shows blocked optional spots with clear landmarks.
3. **No soft-locks** (I8): every one-way route has a way back, and no optional area traps the player.

**Changed by Bryce (Dec 30, 2026):** dungeon entrances may sit behind items; seed logic decides what is reachable.

## Screen grid

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Decided by Bryce (Dec 27):** an 8 by 8 grid, 64 screens, kept for now. Bryce expects it will be too small later, and the overworld will be finalized later. Each one is a 320x180 screen like the current overworld. Columns are A to H from west to east. Rows are 1 to 8 from north to south. The current overworld becomes screen **D4, Ember Clearing**, kept as it is except that its walls open where a neighboring screen exists.

![Overworld grid](art/overworld_grid.png)

### ASCII map

```
      A            B            C            D            E            F            G            H
   +------------+------------+------------+------------+------------+------------+------------+------------+
 1 | A1         | B1         | C1         | D1         | E1         | F1         | G1         | H1         |
   | West Peak  | High Pass  | North      | Summit     | East       | Frost      | Frozen     | Sky Ledge  |
   | ^GLIDE     |            | Highlands  | Shrine D10 | Ridge D6   | Overlook ^ | Tarn       | ^GLIDE     |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 2 | A2         | B2         | C2         | D2         | E2         | F2         | G2         | H2         |
   | Root Warren| Old Growth | North      | North      | Gale       | Frost      | Frozen     | East       |
   | D8         |            | Woods      | Approach   | Heights D3 | Foothills  | Shore      | Cliffs ^   |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 3 | A3         | B3         | C3         | D3         | E3         | F3         | G3         | H3         |
   | West Woods | Mossback   | West       | Crypt      | East Road  | Lake       | North Isle | Far        |
   |            | Pasture    | Meadow     | Approach   |            | Shore ~    | ~RAFT      | North Isle |
   |            |            |            |            |            |            |            | ~RAFT      |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 4 | A4         | B4         | C4         | D4         | E4         | F4         | G4         | H4         |
   | Burrow     | Hamlet     | West       | EMBER      | River      | Lake       | Mid Isle   | East Isle  |
   | Fields     | $ +        | Orchard    | CLEARING   | Bank ~     | ~RAFT      | ~RAFT      | ~RAFT      |
   |            |            |            | START, D1  |            |            |            |            |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 5 | A5         | B5         | C5         | D5         | E5         | F5         | G5         | H5         |
   | Thorn      | Bog Edge   | South      | South Road | River      | Lake       | South Isle | Far        |
   | Thicket D7 |            | Meadow     |            | Mouth ~    | ~RAFT      | ~RAFT      | South Isle |
   |            |            |            |            |            |            |            | ~RAFT      |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 6 | A6         | B6         | C6         | D6         | E6         | F6         | G6         | H6         |
   | Beast      | Deep Bog   | Bog        | South      | Delta      | Lake       | South      | East Beach |
   | Hollows D9 | ~MOUNT     | Crossing   | Marsh      | ~MOUNT     | ~RAFT      | Shore      |            |
   |            |            | ~MOUNT     |            |            |            |            |            |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 7 | A7         | B7         | C7         | D7         | E7         | F7         | G7         | H7         |
   | Wild       | Bog        | South      | South      | Tidal      | Reed Beds  | South      | Southeast  |
   | Thicket    | Hollow     | Woods      | Gate       | Flats D4   |            | Beach      | Shore      |
   |            | ~MOUNT     |            |            |            |            |            |            |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 8 | A8         | B8         | C8         | D8         | E8         | F8         | G8         | H8         |
   | Deep       | Southwest  | South      | Bark Coast | Shell      | Tide       | Heartseed  | Sunken     |
   | Thicket    | Corner     | Clearing   |            | Beach D5   | Pools      | Isle ~RAFT | Grotto     |
   |            |            |            |            |            |            |            | ~RAFT      |
   +------------+------------+------------+------------+------------+------------+------------+------------+
```

Legend: `D1`–`D10` dungeon entrance. `^` high ground with a glider launch or landing. `~RAFT` water or island reached by the River Raft. `~MOUNT` shallow bog crossed by the Mossback Mount. `$` shop. `+` healing spot. `START` new-game start.

### Screen list

| Screen | Name | Region | Contents |
| --- | --- | --- | --- |
| A1 | West Peak | Highlands | High ledge with a glider launch. Optional check `ow_west_peak_glide`. |
| B1 | High Pass | Highlands | Pass between the west peak and the north. Waystone. |
| C1 | North Highlands | Highlands | Open highland. |
| D1 | Summit Shrine | Highlands | **Dungeon 10** entrance (Mosslight Spores). Waystone. |
| E1 | East Ridge | Highlands | **Dungeon 6** entrance (Frostbloom Lantern). |
| F1 | Frost Overlook | Highlands | High ledge, glider launch toward H1. Optional check `ow_frost_overlook_glide`. |
| G1 | Frozen Tarn | Highlands | Frozen lake. Optional check `ow_frozen_tarn_thaw` (Emberseed melts the ice). |
| H1 | Sky Ledge | Highlands | Isolated ledge reached only by gliding. Optional check `ow_sky_ledge`. |
| A2 | Root Warren | West | **Dungeon 8** entrance (Burrow Form). |
| B2 | Old Growth | West | Forest. Creature guardian blocks an optional grove, `ow_old_growth_mask` (Wildspeak Mask). |
| C2 | North Woods | North | Forest path. **Dungeon 2, Hanging Canopy**, entrance (Vine Whip). **Default** location. |
| D2 | North Approach | North | Road north from the crypt. |
| E2 | Gale Heights | North | **Dungeon 3** entrance (Galeleaf Fan). |
| F2 | Frost Foothills | Northeast | Path up to Dungeon 6. |
| G2 | Frozen Shore | Northeast | Shore of the lake. |
| H2 | East Cliffs | Northeast | Cliff path. |
| A3 | West Woods | West | Forest. |
| B3 | Mossback Pasture | West | Open field. **Default** seed-zero home of the Mossback Mount, `ow_pasture_mount`. |
| C3 | West Meadow | Center | Meadow west of the crypt. |
| D3 | Crypt Approach | Center | Road up to the crypt. |
| E3 | East Road | Center | Road east toward the lake. |
| F3 | Lake Shore | Lake | Dock. **Default** seed-zero home of the River Raft, `ow_lake_shore_raft`. |
| G3 | North Isle | Lake | Island. Optional check `ow_north_isle`. |
| H3 | Far North Isle | Lake | Island. Optional check `ow_far_north_isle`. |
| A4 | Burrow Fields | West | Fields with soft soil. |
| B4 | Hamlet | West | Village. Shop and healing spot. |
| C4 | West Orchard | Center | Orchard. Optional check `ow_orchard_ledge` (Vine Whip post). |
| D4 | Ember Clearing | Center | **The current overworld screen.** New-game start. **Dungeon 1, Ember Crypt**, entrance through the castle door. Waystone. |
| E4 | River Bank | Lake | Dock on the lake's west bank. |
| F4 | Lake | Lake | Open water, crossed by raft. |
| G4 | Mid Isle | Lake | Island. Optional check `ow_mid_isle`. |
| H4 | East Isle | Lake | Island. Optional check `ow_east_isle`. |
| A5 | Thorn Thicket | West | **Dungeon 7** entrance (Thornbloom Bow). |
| B5 | Bog Edge | Southwest | Edge of the bog. |
| C5 | South Meadow | South | Meadow. |
| D5 | South Road | South | Road south. |
| E5 | River Mouth | Lake | Dock where the river meets the lake. |
| F5 | Lake | Lake | Open water. |
| G5 | South Isle | Lake | Island. Optional check `ow_south_isle`. |
| H5 | Far South Isle | Lake | Island. Optional check `ow_far_south_isle`. |
| A6 | Beast Hollows | Southwest | **Dungeon 9** entrance (Beastcall Whistle). |
| B6 | Deep Bog | Southwest | Shallow bog. Optional check `ow_deep_bog_mount`. |
| C6 | Bog Crossing | Southwest | Shallow bog. |
| D6 | South Marsh | South | Marsh on firm ground. |
| E6 | Delta | South | Shallow bog at the river delta. |
| F6 | Lake | Lake | Open water. |
| G6 | South Shore | Southeast | Shore path. |
| H6 | East Beach | Southeast | Beach. Shop. |
| A7 | Wild Thicket | Southwest | Creature guardian blocks an optional hollow, `ow_wild_thicket_mask`. |
| B7 | Bog Hollow | Southwest | Shallow bog. Optional check `ow_bog_hollow_mount`. |
| C7 | South Woods | South | Woods. |
| D7 | South Gate | South | Road south. Waystone. |
| E7 | Tidal Flats | South | **Dungeon 4** entrance (Tide Pearl). |
| F7 | Reed Beds | South | Reeds. |
| G7 | South Beach | Southeast | Beach. |
| H7 | Southeast Shore | Southeast | Shore. |
| A8 | Deep Thicket | Southwest | Deep woods. |
| B8 | Southwest Corner | Southwest | Woods. |
| C8 | South Clearing | South | Clearing. Healing spot. |
| D8 | Bark Coast | South | Coast. |
| E8 | Shell Beach | South | **Dungeon 5** entrance (Barkhide Shell). |
| F8 | Tide Pools | South | Pools. |
| G8 | Heartseed Isle | Lake | Island with a healing spring. **Default** seed-zero home of the Heartseed Relic, `ow_heartseed_isle_relic`. |
| H8 | Sunken Grotto | Lake | Island grotto. Optional check `ow_sunken_grotto`. |

### Dungeon placement

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Default** placements. Dungeon 1's entrance and a test Dungeon 2 entrance both exist on the current overworld today. Dungeon 1 is **Ember Crypt** and Dungeon 2 is **Hanging Canopy** (accepted by Bryce, Dec 27, 2026). Names for Dungeons 3 to 10 are deferred by Bryce (Dec 27), so they are listed by number and own item.

| Dungeon | Own item | Screen | Region | Entrance requirement |
| --- | --- | --- | --- | --- |
| 1, Ember Crypt | Emberseed | D4 | Center | Decided by logic / TBD |
| 2, Hanging Canopy | Vine Whip | **C2, North Woods (Default)** | North | Decided by logic / TBD |
| 3 | Galeleaf Fan | E2 | North | Decided by logic / TBD |
| 4 | Tide Pearl | E7 | South | Decided by logic / TBD |
| 5 | Barkhide Shell | E8 | South | Decided by logic / TBD |
| 6 | Frostbloom Lantern | E1 | Northeast highlands | Decided by logic / TBD |
| 7 | Thornbloom Bow | A5 | West | Decided by logic / TBD |
| 8 | Burrow Form | A2 | West | Decided by logic / TBD |
| 9 | Beastcall Whistle | A6 | Southwest | Decided by logic / TBD |
| 10 | Mosslight Spores | D1 | North highlands | Decided by logic / TBD |

**Dungeon 2.** LEVEL_DESIGN.md describes its second layout concept, L-B, as a flooded vault, but that concept belongs to an older item set (Grapple Hook). ITEM_DESIGN.md makes Vine Whip the Dungeon 2 item: it swings from branches and posts. The Dungeon 2 spec ([DUNGEON_2.md](DUNGEON_2.md)) names it Hanging Canopy, a ruined walkway strung between giant trees, and does not place its overworld entrance. **Default:** Hanging Canopy sits at **C2, North Woods**, a forest screen two screens north and one west of the start, which suits a vine and branch theme and puts the second seed-zero dungeon close to the first. Its entrance location is an open question. For now the game has a test Dungeon 2 entrance on the current overworld screen (D4), at (72, 68), not at C2.

The seed-zero order runs outward from the center: D1 in the center, D2 and D3 to the north, D4 and D5 to the south, D6 in the northeast, D7 to D9 in the west and southwest, and D10 at the northern summit. This order is only a suggestion for seed zero.

## Movement between screens

- **Decided by Bryce (Dec 27):** screens scroll into each other, in the classic 16-bit top-down style, rather than flipping. When the hero walks off a screen edge, the view scrolls to the neighboring screen.
- Edges blocked by terrain (cliffs, deep water, bog) stop the player unless the matching item is owned.
- Each overworld screen keeps `From*` arrival markers for each edge it connects to, following the `room.gd` convention.

## Overworld enemies

The current overworld has no enemies. The enemy roster ([ENEMY_DESIGN.md](ENEMY_DESIGN.md)) proposes overworld enemies.

- **Decided by Bryce (Dec 27):** a killed overworld enemy stays gone while the player remains on the overworld. It respawns after the player enters a cave or dungeon and comes back out to the overworld.
- **Decided by Bryce (Dec 27):** all regular enemies deal 1 damage for now. Damage tuning comes later.
- **Default:** "remains on the overworld" includes scrolling between overworld screens, so moving to the next screen does not bring enemies back.

## Overworld items and the optional areas they gate

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Decided by Bryce, Dec 30, 2026:** no limit is placed on what overworld items can gate for now. They can be required; for example, all present-era items, including the present's overworld items, are needed before the past opens. The table below lists the optional areas the current plan gives them. **Superseded (Dec 30, 2026):** the earlier rule that all six overworld items open optional content only.

| Item | Optional area it opens | Screens | Way back (I8) |
| --- | --- | --- | --- |
| Leaf Glider | Sky Ledge and the high ledges | A1, F1 to H1 | Ledge paths down, or a cave exit to H2 |
| River Raft | Lake islands | G3, H3, G4, H4, G5, H5, G8, H8, and the water screens F4, F5, F6 | Docks connect both ways, as ITEM_DESIGN.md requires |
| Mossback Mount | Shallow bogs of the southwest and delta | B6, C6, E6, B7 | Bog edges lead back to firm ground |
| Waystone Chime | Nothing. Fast travel only | Waystones at D4, B1, D1, D7 | Not applicable |
| Heartseed Relic | Nothing by itself. Never a logic key | Found on G8 | Not applicable |
| Wildspeak Mask | Creature-guarded groves | B2, A7 | The calmed guardian stays calm, and the path stays open both ways |

**Default:** the current plan uses the Mossback Mount for the optional bog checks. Whether it is required to reach a dungeon or for other progress is decided by logic.

**Default seed-zero homes of the overworld items** (ITEM_DESIGN.md lists them only as "Overworld"):

| Item | Default seed-zero location | Why |
| --- | --- | --- |
| Leaf Glider | `ow_west_peak_glider`, a chest on A1 at the top of the walking path up the peak | The cliff above a safe meadow is the teaching spot (I3) |
| River Raft | F3, Lake Shore dock | "A dock beside the start" |
| Mossback Mount | B3, Mossback Pasture | "A short open field" |
| Waystone Chime | B4, Hamlet | Close to the D4 waystone, so two waystones are near each other |
| Heartseed Relic | G8, Heartseed Isle, beside its healing spring | "A relic beside a healing spring"; on an island, so it is optional |
| Wildspeak Mask | `ow_west_woods_mask`, a chest on A3 on the forest path before the B2 guardian | The player sees the guardian first (I3) |

## Overworld checks for the randomizer

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Check IDs follow the Dungeon 1 pattern: `ow_<screen>_<what>`. Required logic lists only each check's direct gate. "No direct gate" means the check itself needs no item. Dungeon-local keys never appear in overworld logic. Every overworld item check is shuffleable by default (decided Dec 27, 2026).

| Check ID | Screen | Default seed-zero contents | Required logic |
| --- | --- | --- | --- |
| `ow_crypt_approach_cache` | D3 | Currency | No direct gate |
| `ow_west_meadow_cache` | C3 | Currency | No direct gate |
| `ow_hamlet_gift` | B4 | Heart piece | No direct gate |
| `ow_pasture_mount` | B3 | Mossback Mount | No direct gate |
| `ow_lake_shore_raft` | F3 | River Raft | No direct gate |
| `ow_hamlet_chime` | B4 | Waystone Chime | No direct gate |
| `ow_west_peak_glider` | A1 | Leaf Glider | No direct gate |
| `ow_west_woods_mask` | A3 | Wildspeak Mask | No direct gate |
| `ow_north_woods_cache` | C2 | Currency | No direct gate |
| `ow_south_clearing_cache` | C8 | Heart piece | No direct gate |
| `ow_east_beach_cache` | H6 | Currency | No direct gate |
| `ow_hamlet_shop_1` | B4 | Shop slot | Currency only |
| `ow_hamlet_shop_2` | B4 | Shop slot | Currency only |
| `ow_east_beach_shop_1` | H6 | Shop slot | Currency only |
| `ow_orchard_ledge` | C4 | Heart piece | Vine Whip |
| `ow_crypt_fog_hollow` | D3 | Currency | Galeleaf Fan |
| `ow_south_meadow_pool` | C5 | Heart piece | Tide Pearl |
| `ow_west_orchard_gust` | C4 | Currency | Barkhide Shell |
| `ow_frozen_tarn_thaw` | G1 | Heart piece | Emberseed |
| `ow_east_road_target` | E3 | Currency | Thornbloom Bow |
| `ow_burrow_fields_soil` | A4 | Heart piece | Burrow Form |
| `ow_west_woods_fetch` | A3 | Currency | Beastcall Whistle |
| `ow_root_warren_dark` | A2 | Heart piece | Mosslight Spores |
| `ow_west_peak_glide` | A1 | Currency | Leaf Glider |
| `ow_frost_overlook_glide` | F1 | Heart piece | Leaf Glider |
| `ow_sky_ledge` | H1 | Heart piece | Leaf Glider |
| `ow_north_isle` | G3 | Currency | River Raft |
| `ow_far_north_isle` | H3 | Heart piece | River Raft |
| `ow_mid_isle` | G4 | Currency | River Raft |
| `ow_east_isle` | H4 | Heart piece | River Raft |
| `ow_south_isle` | G5 | Currency | River Raft |
| `ow_far_south_isle` | H5 | Currency | River Raft |
| `ow_heartseed_isle_relic` | G8 | Heartseed Relic | River Raft |
| `ow_sunken_grotto` | H8 | Heart piece | River Raft |
| `ow_deep_bog_mount` | B6 | Heart piece | Mossback Mount |
| `ow_bog_hollow_mount` | B7 | Currency | Mossback Mount |
| `ow_old_growth_mask` | B2 | Heart piece | Wildspeak Mask |
| `ow_wild_thicket_mask` | A7 | Currency | Wildspeak Mask |

That is 38 overworld checks. Dungeon boss rewards are listed in each dungeon spec, not here.

Logic notes:

- **Currency in shop logic.** Shop slots need enough currency. Whether currency counts in logic is an open question. **Default:** shop slots are treated as reachable whenever the shop itself is reachable, because currency drops from pods and enemies everywhere.
- **Heartseed Relic** never appears in any requirement.
- **Waystone Chime**: whether it appears in any requirement is decided by logic.
- **Heart pieces.** How many heart pieces make a Heart Container is not decided. **Default:** heart pieces are ordinary optional checks.
- **Global shuffle.** Any overworld check may hold any item. Logic must confirm that every dungeon entrance and every required check stays reachable for each seed. Entering or reaching the dungeon can require other items, as logic decides.
- **Local shuffle.** Overworld checks join the global pool only. **Default:** in local key shuffle, overworld checks may hold anything except dungeon-local small keys and Boss Keys, which stay in their own dungeon.

## Retroactive progression

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

DESIGN.md asks that late-game items list at least one retroactive unlock of earlier areas, and that the fixed playthrough leave areas under-explored so the randomizer can send players back. The two hard rules still apply:

- **C1.** Inside a dungeon, the critical path may require only that dungeon's own item, plus keys. Entering or reaching the dungeon can require other items, as logic decides. No retroactive hook is ever on a critical path inside a dungeon.
- **C2.** Later dungeon items unlock optional content in earlier areas. Overworld items are exempt from C2 for now (Decided by Bryce, Dec 30, 2026).

### Later dungeon items opening earlier overworld areas

| Later item | Earlier area reopened | Check |
| --- | --- | --- |
| Vine Whip (D2) | Post across a gap in the West Orchard, next to the start | `ow_orchard_ledge` |
| Galeleaf Fan (D3) | Fog hollow on the Crypt Approach | `ow_crypt_fog_hollow` |
| Tide Pearl (D4) | Deep pool in the South Meadow | `ow_south_meadow_pool` |
| Barkhide Shell (D5) | Gusty ledge in the West Orchard | `ow_west_orchard_gust` |
| Emberseed (D1) | Ice over the Frozen Tarn, in the northeast. D1 is the earliest dungeon, so this hook matters when a shuffle puts the Emberseed late | `ow_frozen_tarn_thaw` |
| Thornbloom Bow (D7) | Wooden target across a gap on the East Road | `ow_east_road_target` |
| Burrow Form (D8) | Soft soil in the Burrow Fields | `ow_burrow_fields_soil` |
| Beastcall Whistle (D9) | Item on a ledge in the West Woods that the companion fetches | `ow_west_woods_fetch` |
| Mosslight Spores (D10) | Dark hollow near the Root Warren | `ow_root_warren_dark` |

Each hook is visible early and marked by a landmark (R13): a post, a fog bank, a dark pool, a wind-bent tree, a sheet of ice, a wooden target, a patch of soft soil, a ledge with a glint, and a dark cave mouth.

Dungeon 1 already has three inside hooks for later items: Burrow Form, Galeleaf Fan and Vine Whip (DUNGEON_1.md). The overworld hooks above add reasons to return to the area around it.

### Overworld items opening earlier areas

The overworld items are not tied to a dungeon, so in a shuffled run they can arrive at any time. Each one reopens optional spots spread across the map, including near the start:

- **Leaf Glider:** the Sky Ledge and the high ledges in the north.
- **River Raft:** the lake islands in the east.
- **Mossback Mount:** the southwest bogs.
- **Wildspeak Mask:** the guarded groves in the west and southwest.

### Under-explored areas

**Default:** each region keeps at least two optional spots that need a later item, so there is always a reason to come back. DESIGN.md leaves the minimum number undecided.

## Shops and healing spots

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

| Place | Screen | Type | Notes |
| --- | --- | --- | --- |
| Hamlet shop | B4 | Shop | **Default:** two shop slots. Sells healing and currency items in seed zero. |
| East Beach shop | H6 | Shop | **Default:** one shop slot. Reached on foot along the south shore. |
| Hamlet spring | B4 | Healing | Restores health for free. |
| South Clearing spring | C8 | Healing | Restores health for free. |
| Heartseed Isle spring | G8 | Healing | The spring beside the Heartseed Relic's default home. Reached by raft. |

**Default:** healing spots are free springs, and shops sell recovery items for currency. Prices and stock are open questions.

**Decided by Bryce (Dec 27):** shop items will be in the randomizer pool eventually. The first goal is a working vanilla playthrough, so shop randomization comes after that. Until then, the shop slots listed as checks above are vanilla shop stock.

## Travel and fast travel

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

- **Mossback Mount** runs faster on open ground and crosses shallow bogs. On firm ground it is a speed convenience only.
- **River Raft** travels between docks: F3, E4, E5, G6 and the island docks. Every dock connects both ways.
- **Leaf Glider** makes one-way glides from high ground to lower ground, which work as shortcuts. Every landing has a walking way back (I8).
- **Waystone Chime** warps between activated waystones. **Default** waystones: D4 Ember Clearing, B1 High Pass, D1 Summit Shrine, D7 South Gate. A waystone activates when the player touches it. Whether fast travel is required is decided by logic.
- **Tide Pearl** (Dungeon 4) lets the player swim, which can open optional water shortcuts. **Default:** swimming is not needed for any route the raft serves.

## Implementation notes (for later, not part of this design task)

- New overworld screens need their own scene files. The music and footstep checks in `game.gd` and `player.gd` match only `overworld.tscn`, so they would need to recognize every overworld screen, for example by a folder or a flag on `room.gd`.
- `room.gd` sets `Game.current_dungeon_id` to `dungeon_1` on the overworld. Overworld checks should use their own IDs and not depend on the current dungeon.
- Gates check item-table entries, never item names (AGENTS.md).
- Defeat on the overworld reloads the current screen. Whether that stays, or the hero returns to the last healing spot or waystone, is an open question.

## Open questions for Bryce

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

1. **Dungeon 2 entrance.** The default is C2, North Woods. Should Hanging Canopy go there, or somewhere else?
2. **Dungeon entrances and items.** Which dungeon entrances, if any, should require items? The entrance requirements are not decided yet.
3. **Seed-zero homes of the six overworld items.** Are the defaults in the table above right?
4. **Currency in shop logic.** Once shop slots are randomized, does currency count in logic?
5. **Heart pieces.** How many heart pieces make a Heart Container?
6. **Waystones.** Are four waystones enough, and should they need activation?
7. **Overworld defeat.** Should the hero restart on the screen where they fell, or at the last spring or waystone?
8. **Castle sprite.** The current overworld shows a castle over the Dungeon 1 entrance. Should the Ember Crypt keep that look or get its own entrance art?
9. **Under-explored minimum.** How many come-back-later spots should each region have? The default is two.
