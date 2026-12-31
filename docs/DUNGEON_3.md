# Dungeon 3

**Build status:** not on `main`; spec and art only (0 rooms on `main`); see [README Build status](../README.md#build-status).

> Predates docs/DUNGEON_RULES.md; to be rebuilt under the new rules.

Purpose: the build spec for Dungeon 3 of the Wildroot set. Read before building or changing any Dungeon 3 room, gate, chest, or check. Rule IDs `R1`–`R14` and constraints `C1`/`C2` come from [LEVEL_DESIGN.md](LEVEL_DESIGN.md); item rules `I1`–`I11` come from [ITEM_DESIGN.md](ITEM_DESIGN.md). Sections marked **[Draft — for review]** are first passes and are not final.

Dungeon 3 has no name yet. Bryce deferred names for Dungeons 3 to 10 (Dec 27, 2026), so this spec calls it **Dungeon 3** throughout. Name suggestions are listed under [Open questions](#open-questions-for-bryce-draft--for-review).

## Overview

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

- **Dungeon:** Dungeon 3 (unnamed), Wildroot set. 22 rooms on a grid: 19 on the main floor and 3 on an upper terrace. Coordinates `(x,y)`: `x` grows east, `y` grows north. Upper-terrace rooms carry the suffix `U`. Galeleaf Fan is the dungeon's own item.
- **Implementation status:** this is a spec. Dungeon 3 has art direction, but `main` has no Dungeon 3 rooms; its rooms are on the unmerged `dungeon-3` branch.
- **Overworld entrance:** **E2, Gale Heights**, North region, on the 8 by 8 overworld grid ([OVERWORLD.md](OVERWORLD.md)). The entrance is on the south wall of `(1,0)`.
- **Theme:** a wind-scoured highland sanctuary of stone terraces, built around the old wind engines of a ruined sky temple. Wind wheels drive lifts, shutters, and bridges. Fog banks fill the lower courts, cloth sails and banners show which way the wind blows, and light stone blocks slide along the floor. (R6)
- **Own item: Galeleaf Fan.** Blows a gust of wind in the facing direction. It spins wind wheels, clears fog, pushes light blocks and objects, pushes enemies back, and deflects light projectiles. (I1, I2)
- **Dungeon Map:** reveals the full 22-room grid, with the upper terrace drawn as a second layer, on the pause screen.
- **Wayfinder:** the compass-equivalent. It marks unopened chests and the boss room on the Dungeon Map.
- **Small keys:** Key 1, Key 2, and Key 3. Key 1 opens Lock 1. Key 2 and Key 3 open Lock 2 and Lock 3 in either order, like Dungeon 2. Small keys are interchangeable and dungeon-local. Bryce cut Dungeon 3 from 4 small keys to 3 (Dec 29, 2026).
- **Gale Switch:** a dungeon-local wind wheel in `(3,2)` that turns the wind bridge in `(1,3)`. It is spun with the Galeleaf Fan. It is not an item and never shuffles.
- **Vane Wheel:** a dungeon-local wind wheel in `(1,2)` Vane Chamber that opens the wind seal in `(1,3)`. It is spun with the Galeleaf Fan. It is not an item and never shuffles.
- **Shuffle modes:** the logic below supports both **local key shuffle** (small keys and the Boss Key stay inside Dungeon 3) and **global shuffle** (any check can hold any item). The Dungeon 3 validator (`randomizer/dungeon3_validator.gd`) on the unmerged `dungeon-3` branch models both; the game does not shuffle items yet.
- **Per-dungeon items:** the Galeleaf Fan, Dungeon Map, Wayfinder, small keys, and Boss Key belong to Dungeon 3 (`dungeon_id` `dungeon_3`). The Galeleaf Fan auto-equips on pickup, as the Emberseed and Vine Whip do.
- **Constraints verified:**
  - **C1:** inside the dungeon, the critical path may require only the Galeleaf Fan, plus dungeon-local keys, the Gale Switch, and the Vane Wheel. Entering or reaching the dungeon can require other items, as logic decides. The Emberseed and Vine Whip are never required inside Dungeon 3.
  - **C2:** two optional hooks for earlier items (Emberseed, Vine Whip) and two optional hooks for later Wildroot items (Tide Pearl, Thornbloom Bow). None is on the critical path.
- **Difficulty:** Dungeon 3 is a deliberate step up from Dungeon 2. See [Difficulty step-up vs Dungeon 2](#difficulty-step-up-vs-dungeon-2).
- **Map image:** [art/dungeon3_map.png](art/dungeon3_map.png).
- **Visual style:** **take A, Sunbleached Sky Shrine**, chosen by Bryce on Dec 29, 2026. Takes B and C are rejected alternatives. See [art/dungeon3/THEMES_D3.md](art/dungeon3/THEMES_D3.md).

## Progression and critical path

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

### Critical path walk (C1, R12)

Start at the dungeon entrance with the player's current items.

1. Enter `(1,0)` Entrance from the south, from E2 on the overworld. The north door to `(1,1)` is open.
2. Go west to `(0,0)` Guard Court. Fight 1 Barkguard and 2 beetles. Open chest `d3_guard_key1` (Key 1).
3. Go west to `(-1,0)` Map Alcove. Open chest `d3_map_dungeon_map` (Dungeon Map). Optional.
4. Return to `(1,0)`, go east to `(2,0)` Wheel Terrace. See a wind wheel across a fog bank, with a chest behind it (Galeleaf Fan preview, R4). Optional.
5. Go north to `(1,1)` Gale Hub. See the fog bank on the east door to `(2,1)` (preview). The north wall of the hub is solid.
6. Go west to `(0,1)` West Gallery. See the wind wheel on the west door to `(-1,1)` (preview).
7. Use Key 1 on **Lock 1**, the north door from `(0,1)` to `(0,2)`.
8. Defeat the mini-boss in `(0,2)`. Chest `d3_miniboss_galeleaf_fan` appears: **Galeleaf Fan**.
9. Return to `(0,1)`. Spin the west wheel with the Galeleaf Fan and enter `(-1,1)` Wheel Nook. Open chest `d3_wheelnook_key2` (Key 2).
10. Return to `(1,1)`. Clear the east fog bank and enter `(2,1)` Sail Walk. Read the sails, push the light block, and open chest `d3_sail_key3` (Key 3).
11. Optional: go east to `(3,1)` Wayfinder Loft. Open chest `d3_wayfinder_wayfinder` (Wayfinder).
12. Optional: from `(3,1)`, blow the gust block east with the Galeleaf Fan and enter `(4,1)` Block Yard. Open chest `d3_blockyard_bonus` (optional bonus).
13. Return to `(2,1)` and go north to `(2,2)` Split Court. Two locked doors are visible: **Lock 2** to the north and **Lock 3** to the east. Open them with Key 2 and Key 3 in either order (R2). The west door to `(1,2)` is a wind wheel.
14. Through Lock 2, in `(2,3)` Boss Key Loft, push the light blocks onto the floor plates and open chest `d3_bosskey_boss_key` (Boss Key).
15. Through Lock 3, in `(3,2)` Switch Terrace, spin the **Gale Switch** wheel with the Galeleaf Fan. The wind bridge in `(1,3)` turns into place (R9).
16. From `(2,2)`, spin the west wind wheel with the Galeleaf Fan and enter `(1,2)` Vane Chamber. Spin the **Vane Wheel** with the Galeleaf Fan. The wind seal in `(1,3)` opens (R9).
17. From `(1,2)` Vane Chamber, go north through the open doorway into `(1,3)` Boss Antechamber. The doorway is two-way and is the only way into the antechamber. The west wall of `(2,3)` is solid, so the Boss Key Loft has no way into `(1,3)`.
18. Cross the turned wind bridge, pass the open wind seal, and use the Boss Key on the **Boss Door**, the north door from `(1,3)` to `(1,4)`.
19. Defeat the boss in `(1,4)`. It drops a Heart Container. The Dungeon 3 progression reward is planned and not implemented yet.

Steps 3, 4, 11, and 12 are optional checks; the route works without them. If a shuffle moves Key 1, Key 2, or Key 3, the player searches the reachable checks listed under Randomizer logic.

### Galeleaf Fan teaching arc (R5, R11)

| Step | Room(s) | What the player learns |
| --- | --- | --- |
| Preview (R4, I3) | `(2,0)` Wheel Terrace, `(1,1)` east door, `(0,1)` west door | Wind wheels and fog banks are visible before the Galeleaf Fan is found. |
| Safe intro | `(-1,1)` Wheel Nook | One wheel opens one shutter, with no enemies, to reach Key 2. The wheel stays turned. |
| Develop | `(2,1)` Sail Walk and optional `(4,1)` Block Yard | Clearing fog, reading wind direction from sails, and pushing a light block, with 1 Barkguard and 1 Gustwing applying pressure. The fan's push and deflect are useful here. |
| Twist | `(2,3)` Boss Key Loft, `(3,2)` Switch Terrace, `(1,2)` Vane Chamber | Blocks that must sit on floor plates, and wheels that change a distant room, each with enemies. |
| Final exam | `(1,4)` Boss | The boss is beaten with the Galeleaf Fan and the skills above. |

### Difficulty step-up vs Dungeon 2

Each dungeon should be a bit harder than the one before. Damage is in half-heart units, and the hero starts with 6 (3 hearts).

| Measure | Dungeon 2, Hanging Canopy | Dungeon 3 |
| --- | --- | --- |
| Rooms | 18, with 2 rooms on an upper floor | 22, with 3 rooms on an upper terrace (R8) |
| Small keys / small-key locks | 3 / 3; Lock 2 and Lock 3 in either order | 3 / 3; Lock 2 and Lock 3 in either order (R2). The same as Dungeon 2 (Bryce cut Dungeon 3 from 4 keys to 3, Dec 29, 2026) |
| Key chain depth (steps from entry to Boss Door) | 8: Key 1, Lock 1, Vine Whip, Key 2 and Key 3, Lock 2 and Lock 3, Boss Key and Canopy Switch | 10: Key 1, Lock 1, Galeleaf Fan, Key 2 and Key 3, Lock 2 and Lock 3, Boss Key, Gale Switch and Vane Wheel |
| Extra dungeon-local conditions | 1: Canopy Switch raises the bridge to the Boss Door | 2: Gale Switch turns the wind bridge, and Vane Wheel opens the wind seal, both before the Boss Door (R9) |
| Item puzzle depth | 2–3 steps per gate: branch chains, a timed moving branch, a pull across a gap | 3 steps per gate: wheel plus fog, block pushes onto plates, wheels that change distant rooms |
| Hazards | thorn-bed gaps (1 damage and return to the near ledge), swinging branches on timers | gust lanes that push the player (no damage), fog that hides enemies and shots, wind-blown shots |
| Regular enemy HP | beetle 3, bat 2, Barkguard 4, Lashvine 5 | beetle 3, bat 2, Barkguard 4, Lashvine 5, Rootbound Husk 6, Gustwing 5 |
| Regular enemy damage | 1 for every hit | 1 for every hit: contact, bash, lash, slam, dive |
| Regular enemies per room | 0–3, 22 in total | 0–3, 27 in total, in mixed groups of up to three roles |
| Mini-boss | Canopy Snapper, 12 HP, 2 phases | Vane Sentinel, 16 HP, 3 phases, adds a spinning charge in phase 3 |
| Boss | Boughmother, 18 HP, 3 phases | Stormcrown Roc, 24 HP, 3 phases, arena crossed by gust lanes |
| Checks | 15 + boss reward | 17 + boss reward |

**Damage (decided by Bryce, Dec 27):** for now, all regular enemies deal 1 damage. Damage tuning comes later. Dungeon 3 now has the same 3 small keys as Dungeon 2. Its step up comes from enemy HP, speed, shorter tells, the layout (more rooms, a longer key chain, two distant switches instead of one, and multi-step fan puzzles), and the stronger mini-boss and boss.

Enemy counts stay low: no room holds more than 3 regular enemies. The step up comes from tougher enemies, mixed groups, hazards, and longer puzzles, not from larger crowds.

## Room connections

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

```mermaid
flowchart TB
  MAP["(-1,0) Map Alcove"] --- GC["(0,0) Guard Court"]
  GC --- EN["(1,0) Entrance"]
  EN --- WT["(2,0) Wheel Terrace"]
  GC --- WG["(0,1) West Gallery"]
  EN --- HUB["(1,1) Gale Hub"]
  WN["(-1,1) Wheel Nook"] -. Galeleaf Fan wheel .-> WG
  WG -- Lock 1 --> MB["(0,2) Mini-boss"]
  VC["(1,2) Vane Chamber"] --- BA["(1,3) Boss Antechamber"]
  BA -- Boss Door --> BOSS["(1,4) Boss"]
  HUB -. Galeleaf Fan fog .-> SW["(2,1) Sail Walk"]
  SW --- WL["(3,1) Wayfinder Loft"]
  WL -. Galeleaf Fan gust block .-> BY["(4,1) Block Yard"]
  SW --- SC["(2,2) Split Court"]
  SC -- Lock 2 --> BK["(2,3) Boss Key Loft"]
  SC -- Lock 3 --> ST["(3,2) Switch Terrace"]
  ST --- LO["(4,2) Lookout"]
  ST -. Galeleaf Fan lift .-> HT["(3,3) High Terrace U"]
  HT --- CL["(4,3) Cloud Loft U"]
  SC -. Galeleaf Fan wheel .-> VC
  ST -. Gale Switch turns bridge .-> BA
  VC -. Vane Wheel opens seal .-> BA
  BA --- LOFT["(0,3) West Loft"]
  BK -. Galeleaf Fan lift .-> SP["(2,3) Spire Loft U"]
  EXT(["Overworld E2"]) --> EN
```

Solid lines are open doorways. Dashed lines are gated or remote effects. `(2,3)` holds two floors: the Boss Key Loft below and the Spire Loft above.

## Room-by-room specification

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Each room is one screen and one scene under `rooms/`, following the repo conventions in `LEVEL_DESIGN.md`. Suggested scene names use the `d3_` prefix, for example `rooms/d3_entrance.tscn`. Every Dungeon 3 room sets `dungeon_id` to `dungeon_3`. The Rootbound Husk comes from the enemy roster draft; Gustwing, Vane Sentinel, and Stormcrown Roc are new proposals in this spec. Beetles, bats, Barkguards, and Lashvines are existing enemies. Counts are what matters. Pods (`O`) break into a random drop from a money/health pool.

Gust lanes are floor strips with a steady wind. A player standing in one is pushed slowly along it and takes no damage. A gust lane never pushes the player off a ledge or into a pit, and it never blocks the way back (I8). Wind wheels have pale sail blades so they read as Galeleaf Fan targets, and fog banks have a slow swirl (I5). Light blocks slide one tile per gust and stop against walls, plates, or other blocks. A block can always be pushed back, so a block never strands the player.

| Coord | Room | Doors and gates | Enemies | Pods | Chests (ID: vanilla contents) | C2 hooks / notes |
| --- | --- | --- | --- | --- | --- | --- |
| `(1,0)` | Entrance | South: overworld E2. West: `(0,0)` open. East: `(2,0)` open. North: `(1,1)` open. | 0 | 2 | none | Hub landmark (R7). Quiet room (R14). Banners show the wind direction. |
| `(0,0)` | Guard Court | East: `(1,0)` open. West: `(-1,0)` open. North: `(0,1)` open. | 1 Barkguard, 2 beetles | 4 (corners) | `d3_guard_key1`: Key 1 | First combat room. |
| `(-1,0)` | Map Alcove | East: `(0,0)` open. | 1 beetle | 0 | `d3_map_dungeon_map`: Dungeon Map. `d3_c2_emberseed`: optional bonus, behind an Emberseed vine curtain. | Emberseed vine curtain (C2, R13). |
| `(2,0)` | Wheel Terrace | West: `(1,0)` open. | 1 Gustwing | 1 | `d3_wheel_optional`: optional check, near side. `d3_wheel_far_side`: optional bonus, behind the fog bank and wheel, needs Galeleaf Fan. `d3_c2_vinewhip`: optional bonus, on a ledge across a gap with a swing post, needs Vine Whip. | Galeleaf Fan preview (R4). Vine Whip post (C2). |
| `(1,1)` | Gale Hub | South: `(1,0)`. West: `(0,1)`. Both open. East: `(2,1)` fog bank, cleared by Galeleaf Fan. North: solid wall. | 1 Barkguard, 1 Gustwing | 1 | none | Central landmark (R7). Shows the fog preview. |
| `(0,1)` | West Gallery | East: `(1,1)` open. South: `(0,0)` open. West: `(-1,1)` wind wheel, spun by Galeleaf Fan. North: `(0,2)` **Lock 1**. | 1 Lashvine, 1 bat | 0 | none | Shows Lock 1 and the wheel preview. |
| `(0,2)` | Mini-boss Room | South: `(0,1)` **Lock 1**. North: solid wall. | Mini-boss (1) | 2 | `d3_miniboss_galeleaf_fan`: Galeleaf Fan. Appears when the mini-boss is defeated. | Doors seal during the fight. |
| `(-1,1)` | Wheel Nook | East: `(0,1)` wind wheel. | 0 | 2 | `d3_wheelnook_key2`: Key 2 | Safe Galeleaf Fan intro: one wheel, one shutter. |
| `(1,2)` | Vane Chamber | East: `(2,2)` wind wheel, spun by Galeleaf Fan. North: `(1,3)` open, two-way. South: solid wall. West: solid wall. | 1 Rootbound Husk, 1 Lashvine | 1 | `d3_vane_bonus`: optional bonus | Vane Wheel. Spinning it opens the wind seal in `(1,3)` (R9). The wind wheel from `(2,2)` is its only entrance. |
| `(2,1)` | Sail Walk | West: `(1,1)` fog bank. East: `(3,1)` open. North: `(2,2)` open. | 1 Barkguard, 1 Gustwing | 1 | `d3_sail_key3`: Key 3 | Develop: fog, sails, and a light block under enemy pressure. |
| `(3,1)` | Wayfinder Loft | West: `(2,1)` open. East: `(4,1)` gust block, moved only by the Galeleaf Fan. | 1 Lashvine | 0 | `d3_wayfinder_wayfinder`: Wayfinder | Optional side room (R3). |
| `(4,1)` | Block Yard | West: `(3,1)` gust block. | 1 Rootbound Husk, 1 beetle | 1 | `d3_blockyard_bonus`: optional bonus | Optional reward room: blow the gust block out of the doorway, then reach the chest past a gust lane. |
| `(2,2)` | Split Court | South: `(2,1)` open. North: `(2,3)` **Lock 2**. East: `(3,2)` **Lock 3**. West: `(1,2)` wind wheel, spun by Galeleaf Fan. | 1 Barkguard, 1 Lashvine | 1 | none | Both locks visible together, so the player chooses the order (R2). The west wind wheel is visible too. |
| `(2,3)` | Boss Key Loft (lower floor) | South: `(2,2)` **Lock 2**. West: solid wall. Lift wheel up to `(2,3) U`. | 1 Barkguard, 1 Lashvine | 1 | `d3_bosskey_boss_key`: Boss Key | Galeleaf Fan twist: two light blocks pushed onto floor plates. Leave south through Lock 2, which is already open. |
| `(3,2)` | Switch Terrace | West: `(2,2)` **Lock 3**. East: `(4,2)` open. North: lift up to `(3,3) U`, started by the Galeleaf Fan. | 1 Rootbound Husk, 1 Gustwing | 1 | none | Gale Switch wheel. Spinning it turns the wind bridge in `(1,3)` (R9). |
| `(4,2)` | Lookout | West: `(3,2)` open. | 1 Gustwing | 0 | `d3_lookout_bonus`: optional bonus | Optional side room (R3). |
| `(0,3)` | West Loft | East: `(1,3)` open. South: solid wall. | 1 Lashvine | 1 | none | Optional side room (R3). No check. |
| `(3,3)` | High Terrace (upper floor) | South: lift down to `(3,2)`. East: `(4,3)` open. | 1 Rootbound Husk | 0 | `d3_high_bonus`: optional bonus | Upper terrace (R8). Optional mastery branch (R10). |
| `(4,3)` | Cloud Loft (upper floor) | West: `(3,3)` open. | 1 Gustwing | 0 | `d3_c2_tidepearl`: optional bonus, in a deep pool, behind Tide Pearl. | Upper terrace (R8). Tide Pearl pool (C2). |
| `(2,3) U` | Spire Loft (upper floor) | Down: lift to `(2,3)` Boss Key Loft. | 1 Lashvine | 0 | `d3_c2_thornbloom`: optional bonus, behind a wooden shutter pinned by Thornbloom Bow. | Upper floor above the Boss Key Loft (R8). Thornbloom Bow shutter (C2). |
| `(1,3)` | Boss Antechamber | South: `(1,2)` open, two-way. West: `(0,3)` open. North: `(1,4)` **Boss Door**, reached across the wind bridge and through the wind seal. East: solid wall. | 0 | 2 | none | Quiet room before the boss (R14). The bridge starts turned aside and the seal starts closed. |
| `(1,4)` | Boss Room | South: `(1,3)` **Boss Door**. | Boss (1) | 0 | Boss drop: Heart Container (the Dungeon 3 progression reward is planned, not implemented yet) | Final exam (R11). |

Totals: 22 rooms. Enemies are 0–3 per room plus the mini-boss and boss. Regular enemies: 27.

**Block Yard decision:** `(4,1)` Block Yard is kept, and so is the gust-block lead-in from `(3,1)`. Removing Key 4 left the room with no check, but removing the room would also drop the gust-block fan puzzle and leave the east side of the grid ending at `(3,1)`. Keeping the room as an optional reward room preserves that puzzle and the 22-room layout. Its chest is now `d3_blockyard_bonus`, an optional bonus that needs the Galeleaf Fan.

### Gate rules

- **Lock 1, Lock 2, and Lock 3** are small-key doors. Opening one spends one small key. An opened lock stays open for the rest of the run.
- **Vane Chamber wheel:** the west door of `(2,2)` Split Court into `(1,2)` Vane Chamber is a wind wheel. It opens only when spun with the Galeleaf Fan, stays open, and can be used from either side once spun. It is the only way into `(1,2)`.
- **Wind wheels** are spun by a Galeleaf Fan gust. A spun wheel stays spun. Wheels that open a shutter or start a lift can be used from either side.
- **Fog banks** block a doorway until a Galeleaf Fan gust clears them. A cleared fog bank stays clear.
- **Light blocks** slide when pushed by a gust or by the player walking into them. They never cover a required doorway in a way that cannot be undone.
- **Gust block** between `(3,1)` and `(4,1)`: a heavy block wedged in a doorway slot. The player cannot walk-push it, because there is no room to stand behind it from the Block Yard side and it is too heavy to push by walking. Only a Galeleaf Fan gust from `(3,1)` blows it into `(4,1)`, clearing the doorway. It stays cleared, and the doorway can be crossed both ways afterward.
- **Gale Switch:** spinning its wheel with the Galeleaf Fan turns the wind bridge in `(1,3)` into place. The bridge stays turned. The switch is dungeon-local and is not a check.
- **Vane Wheel:** spinning it with the Galeleaf Fan opens the wind seal in `(1,3)`. The seal stays open. The wheel is dungeon-local and is not a check.
- **Boss Door** needs the Boss Key and stays open once opened. It can only be reached after the wind bridge is turned and the wind seal is open.
- **Vane Chamber and Boss Antechamber:** `(1,2)` and `(1,3)` connect two-way through an open doorway. It is the only way into `(1,3)`, so arriving in the antechamber early never traps the player (I8).
- **Upper-terrace lifts** `(3,2)` to `(3,3)` and `(2,3)` to `(2,3) U`: the lift starts only when its wheel is spun with the Galeleaf Fan, and then runs both ways.
- Every gate checks data (an item-table entry, a key count, a switch state, or a saved door state), never an item name.

## Enemies

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

All regular enemies deal 1 damage for now (decided by Bryce, Dec 27).

| Enemy | Source | Role | HP | Notes for Dungeon 3 |
| --- | --- | --- | --- | --- |
| Beetle | Existing | Ground crawler | 3 | Filler and combo partner. |
| Cave bat | Existing | Flier | 2 | Filler. Gust lanes push it off its circle. |
| Barkguard | Existing, Dungeon 2 | Front-shield blocker | 4 | A Galeleaf Fan gust from the side or rear staggers it and turns its shield. |
| Lashvine | Existing, Dungeon 2 | Mid-range reach attacker | 5 | Its lash lane is shown before it strikes. |
| Rootbound Husk | Existing roster, Dungeon 3 and later | Heavy bruiser | 6 | Slam shockwave, radius 28 px. A Galeleaf Fan gust staggers it (optional shortcut). |
| Gustwing | New proposal | Wind-lane flier | 5 | See below. |

### Gustwing (new, Dungeon 3) [Draft — for review]

- **Look:** a broad, pale leaf-winged flier with a forked tail, about the size of the hero.
- **Behavior:** glides along a fixed wind lane across the room, back and forth, at 55 px/s. When the hero is in the lane ahead of it, it dips and dives along the lane.
- **HP:** 5. **Contact:** 1. **Dive:** 1.
- **Tell:** its wings fold and flash pale for **0.45 s** before the dive. After the dive it climbs back to the lane over 0.8 s, the window to strike.
- **Sword:** normal, 1 per hit, safest during the climb.
- **Galeleaf Fan:** a gust pushes it off its lane and stuns it for 1.0 s. Optional; the sword always works.
- **Use:** a moving ranged-lane threat that pairs with the Rootbound Husk, which holds the floor while the Gustwing works the air.

## Randomizer logic and check pool

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

> **Current focus: baseline design logic (Bryce, Dec 29, 2026).** Randomizer seed-checking rules are deferred. Bryce will review all the logic later, along with planned level changes. The shuffle analysis below is a first pass for reference, not a spec to build against yet. The vanilla layout is the design target, and it is verified under [Vanilla key walk](#vanilla-key-walk).

### Vanilla key walk

With the normal placement, a player can't softlock:

1. **Before the fan:** Key 1 (Guard Court, no direct gate) is the only small key reachable, and Lock 1 is the only reachable lock. Locks 2 and 3 sit behind the fog bank east of the Gale Hub. Key 1 can only open Lock 1 or be held. Holding it gets the player nowhere, so it always ends up in Lock 1.
2. **Lock 1 gives the Galeleaf Fan.** With the fan, Key 2 (Wheel Nook) and Key 3 (Sail Walk) are both reachable without opening any lock. The player holds 2 keys, and only Lock 2 and Lock 3 remain, so either order works.
3. **Lock 2** gives the Boss Key. **Lock 3** gives the Gale Switch. The Vane Wheel needs only the fan. The Boss Door opens once all three are done.
4. **Two-way antechamber door:** the Boss Antechamber connects both ways with the Vane Chamber, so arriving early, before the bridge is turned or the seal is open, never traps the player. The player can walk back south to `(1,2)` and out to Split Court.

17 checks plus the boss reward.

| Check ID | Room | Vanilla contents | Required logic |
| --- | --- | --- | --- |
| `d3_guard_key1` | `(0,0)` | Key 1 | No direct gate |
| `d3_map_dungeon_map` | `(-1,0)` | Dungeon Map | No direct gate |
| `d3_wheel_optional` | `(2,0)` | Optional check | No direct gate |
| `d3_miniboss_galeleaf_fan` | `(0,2)` | Galeleaf Fan | Lock 1 (small key) |
| `d3_wheelnook_key2` | `(-1,1)` | Key 2 | Galeleaf Fan |
| `d3_sail_key3` | `(2,1)` | Key 3 | Galeleaf Fan |
| `d3_blockyard_bonus` | `(4,1)` | Optional bonus | Galeleaf Fan |
| `d3_wayfinder_wayfinder` | `(3,1)` | Wayfinder | Galeleaf Fan |
| `d3_wheel_far_side` | `(2,0)` | Optional bonus | Galeleaf Fan |
| `d3_bosskey_boss_key` | `(2,3)` | Boss Key | Galeleaf Fan + Lock 2 (small key) |
| `d3_lookout_bonus` | `(4,2)` | Optional bonus | Galeleaf Fan + Lock 3 (small key) |
| `d3_vane_bonus` | `(1,2)` | Optional bonus | Galeleaf Fan |
| `d3_high_bonus` | `(3,3)` | Optional bonus | Galeleaf Fan + Lock 3 (small key) |
| `d3_c2_emberseed` | `(-1,0)` | Optional bonus | Emberseed |
| `d3_c2_vinewhip` | `(2,0)` | Optional bonus | Vine Whip |
| `d3_c2_tidepearl` | `(4,3)` | Optional bonus | Galeleaf Fan + Lock 3 + Tide Pearl |
| `d3_c2_thornbloom` | `(2,3) U` | Optional bonus | Galeleaf Fan + Lock 2 + Thornbloom Bow |
| Boss reward | `(1,4)` | Heart Container (progression reward planned, not implemented yet) | Galeleaf Fan + Gale Switch + Vane Wheel + Boss Key |

Required logic lists only each check's direct gate (decided Dec 27, 2026). Reachability assumes worst-case small-key use. Every item check in this pool is shuffleable, including the mini-boss chest and the boss reward. The Gale Switch and the Vane Wheel are not items and do not shuffle.

The other C2 checks sit in rooms that are reachable from the dungeon entrance without keys or dungeon items, so a player who returns with the other item can take them at any time. The upper-terrace C2 checks need a lock and the Galeleaf Fan as well. None is ever required (C2).

**Why the Vane Chamber wheel cannot be bypassed:** the wind wheel on the west door of `(2,2)` is the only way into `(1,2)`. The south and west walls of `(1,2)` are solid. `(1,3)` can only be reached through `(1,2)`, so the two-way door between them gives no early way in. Split Court is reached only through the fog bank east of `(1,1)`, which needs the Galeleaf Fan. So the Vane Wheel stays unreachable until the player has the fan, and no small key opens that door. Lock 1 is the only lock reachable before the fan.

Worst-case key walk for the 3-key layout, checked for the vanilla placement and for targeted shuffled placements. A small model of this layout tried all 6 orders of spending keys on Lock 1, Lock 2, and Lock 3, always spending a key on the first reachable closed lock in that order:

1. **Before the Galeleaf Fan.** The only reachable lock is Lock 1. A small key can only be spent there or saved.
2. **Vanilla placement** (fan behind Lock 1; keys in `(0,0)`, `(-1,1)`, and `(2,1)`; Boss Key behind Lock 2): beatable in all 6 orders.
3. **Local shuffle, fan moved to a check with no direct gate** (`(1,1)` hub), keys in their vanilla places: beatable in all 6 orders.
4. **Local shuffle, fan in the `(-1,0)` Map Alcove, Boss Key still behind Lock 2, keys in their vanilla places:** beatable in all 6 orders.
5. **Local shuffle, fan behind Lock 1, Key 1 moved behind Lock 2, a small key still reachable early in `(0,0)`:** beatable in all 6 orders.
6. **Global shuffle, all 3 small keys and the Boss Key outside Dungeon 3,** fan in its vanilla chest: beatable in all 6 orders.
7. **Global shuffle, fan outside Dungeon 3, all 3 small keys and the Boss Key outside:** beatable in all 6 orders.
8. **Global shuffle, fan outside Dungeon 3, Boss Key behind Lock 1, the 3 small keys in early rooms:** beatable in all 6 orders.

**Key logic rule (Bryce, Dec 29, 2026).** Once the player has the Galeleaf Fan, Lock 1, Lock 2, and Lock 3 can all be reached at the same time, with no key needed to stand in front of any of them. So the seed logic counts keys this way:

- **Lock 2 and Lock 3:** every check behind either lock needs the Galeleaf Fan **and all 3 small keys**.
- **Lock 1:** while the Galeleaf Fan sits behind Lock 1, Lock 1 is the only lock the player can reach, so its checks need just 1 small key. If the fan is placed anywhere else, Lock 1 is one of three reachable locks, and its checks also need all 3 small keys.

Under this rule, a small key can never count toward the lock it sits behind, so the generator never places a key where a wrong-order spend could strand the player. When all 3 keys are reachable before any lock is opened, the player can open the three locks in any order. **No separate softlock check is needed;** this rule replaces the earlier wasted-key rule.

The rule rejects every failing placement the earlier model found. Those all had a small key behind Lock 2 or Lock 3 with the fan outside Lock 1, for example: fan in the `(-1,0)` Map Alcove, one key in `(0,0)`, one behind Lock 2, and one behind Lock 3. There the player could take the one free key, spend it on Lock 1, and be left with the other two keys locked behind Lock 2 and Lock 3. The vanilla placement passes the rule: Lock 1 needs Key 1 (no direct gate), and Lock 2 and Lock 3 need the fan plus Key 1, Key 2, and Key 3, which are all reachable without opening Lock 2 or Lock 3.

The simpler "all 3 keys for every locked check" version, with no exception for Lock 1, would reject the vanilla placement. Key 2 and Key 3 need the fan, so they can't be counted toward the lock the fan sits behind. That is why Lock 1 keeps the 1-key exception while the fan is behind it.

### Retroactive progression (C2, R13)

- **Later items in Dungeon 3:** Tide Pearl dives the deep pool in `(4,3)`. Thornbloom Bow pins the wooden shutter in `(2,3) U`. Each hook is visible early or marked by a landmark.
- **Earlier items in Dungeon 3:** the Emberseed burns a vine curtain in `(-1,0)`. The Vine Whip swings to a ledge across a gap in `(2,0)`. In a shuffled run either item can arrive after Dungeon 3, so both are optional only.
- **Galeleaf Fan in earlier dungeons:** Dungeon 1 has the optional check `d1_c2_galeleaf` in its `(0,1)` West Hall, inside a fog alcove, and Dungeon 2 has `d2_c2_galeleaf` in its `(0,1)` West Walkway (see [DUNGEON_1.md](DUNGEON_1.md) and [DUNGEON_2.md](DUNGEON_2.md)). The overworld has `ow_crypt_fog_hollow` on the Crypt Approach ([OVERWORLD.md](OVERWORLD.md)). The Galeleaf Fan is the retroactive unlock for those checks. Those docs are not changed by this spec.

### Local key shuffle

- Small keys and the Boss Key stay inside Dungeon 3. Every Dungeon 3 item check is still shuffleable, including the Galeleaf Fan, the mini-boss chest, and the boss reward.
- Placement follows the key logic rule above: checks behind Lock 2 and Lock 3 need the Galeleaf Fan and all 3 small keys, and checks behind Lock 1 need 1 key while the fan is behind Lock 1, otherwise all 3.
- **No soft-lock:** the seed must remain beatable under that worst-case key use. (I8)
- Lock 2 and Lock 3 are both visible from `(2,2)` and can be opened in either order, so the player chooses between locked doors (R2).
- The Galeleaf Fan may be placed outside the mini-boss chest. Logic must still confirm that, before the fan, no small key can be spent on a lock other than Lock 1, which the layout guarantees because every other lock is behind a fan gate.

### Global shuffle

- Any check may hold any item, subject to the full seed logic across all dungeons. Every item check is shuffleable, including the boss reward.
- Sphere-zero checks are early checks that can hold items for anywhere in the seed. In Dungeon 3 these are `d3_guard_key1`, `d3_map_dungeon_map`, and `d3_wheel_optional`.
- A check behind a small-key lock is reachable only when a small key for that lock is reachable. If small keys shuffle globally, the logic applies the same key logic rule, counting Dungeon 3 small keys reachable anywhere in the seed.
- The Gale Switch and the Vane Wheel are not items, so they never move. The boss reward's direct gates are the Galeleaf Fan, the Gale Switch, the Vane Wheel, and the Boss Key. Reaching the Gale Switch needs Lock 3, and reaching the Boss Key needs Lock 2, so the boss also needs those small keys to be reachable. The Vane Wheel needs only the Galeleaf Fan.
- C2 checks count in logic only once their other item is reachable.
- Dungeon Map and Wayfinder are never required for logic; they only help the player.

## First-pass mini-boss behavior [Draft — for review]

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Vane Sentinel.** A tall stone guardian built around a spinning wind vane, standing in `(0,2)` and guarding the Galeleaf Fan chest. It is fought with the **sword only**, because the Galeleaf Fan has not been found yet. It teaches reading tells and striking during recovery.

- **HP:** 16. Each sword hit deals 1. The vane blades deflect sword hits from the front while they spin; the back and the pauses take damage.
- **Move 1, gust clap:** it raises both arms and the vane whirs for about 0.55 s, then claps, sending a gust in a straight line. The gust pushes the player back and deals 1. A miss leaves it open for about 1.0 s.
- **Move 2, vane sweep:** it crouches and the blades glow for about 0.45 s, then sweeps in a half circle. After the sweep it pauses for about 0.9 s.
- **Phase 1 (16 to 11 HP):** alternate the two moves.
- **Phase 2 (10 to 6 HP):** gusts come in pairs, and the sweep tell shortens to about 0.4 s.
- **Phase 3 (5 to 0 HP):** adds **Move 3, spinning charge:** it tucks in, spins, and crosses the room in a straight line (tell about 0.4 s). If it hits a wall it wobbles for about 1.2 s, the window to strike its back.
- **Contact:** touching it damages the player (1). Claps, sweeps, and charges deal 1.
- **Room:** the doors seal when the fight starts and reopen when it ends. The 2 pods stay available for recovery.
- **Defeat:** the Galeleaf Fan chest `d3_miniboss_galeleaf_fan` appears in the center of the room.

## First-pass boss behavior [Draft — for review]

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Stormcrown Roc.** A huge storm bird nested on a high stone perch at the top of the arena, with a crown of crackling feathers. Gust lanes cross the floor. It is the final exam for the Galeleaf Fan (R11).

- **HP:** 24. Each sword hit on the grounded boss deals 1. While it flies, sword hits cannot reach it.
- **Room:** a wide terrace with two wind wheels on side platforms and gust lanes running between them. The boss starts in the air above the perch.
- **Phase 1 (24 to 17 HP):**
  - The boss circles overhead and drops feather shots. The player spins a side wheel with the Galeleaf Fan, which turns the gust lanes upward and grounds the boss for about 5 s.
  - While grounded, the boss is open to sword hits. It pecks and sweeps a wing (tell about 0.5 s, 1 damage).
  - When it takes off, the player repeats.
- **Phase 2 (16 to 9 HP):**
  - The boss adds a dive along a gust lane (tell about 0.45 s, 1 damage) and calls two Gustwings, one at a time.
  - One side wheel jams with debris for a few seconds at a time, so the player uses the other wheel.
  - A Galeleaf Fan gust deflects feather shots back at the flying boss, which shortens its next flight.
- **Phase 3 (8 to 0 HP):**
  - Dives and shots are faster. The boss beats its wings and reverses both gust lanes (tell: banners flip), which can push the player into a dive path.
  - Both wheels jam in turn. The player grounds the boss and strikes in shorter windows.
- **Defeat:** drops a Heart Container (+1 max health). The Dungeon 3 progression reward is planned and not implemented yet.
- **Boss requirement note:** the boss cannot be grounded without the Galeleaf Fan, so the Boss Room must never be reachable without it (C1). The Emberseed and Vine Whip are not needed.

## First-pass UI and HUD rules [Draft — for review]

Starting point: the layout conventions of classic 16-bit top-down action games. Dungeon 3 uses the same HUD and pause screen as Dungeon 1 and Dungeon 2.

### In-game HUD (top bar)

- A thin bar across the top of the screen. It never covers the center of the playfield.
- **Top-left:** the equipped item frame (the item used by `use_item`), then the small-key count, then the currency count.
- **Top-right:** the heart row. Each heart shows full, half, or empty. The row grows as max health grows.
- Show the Boss Key icon in the top-left group once it is collected.
- Keep it minimal: icons and numbers, no sentences.

### Pause screen (two panels)

- **Left panel: equipment and dungeon items.**
  - A grid of collected usable items. The player selects one to equip it into the `use_item` slot. The equipped item is highlighted.
  - A separate Dungeon Items row shows the **Dungeon Map**, **Wayfinder**, **Boss Key**, and the **small-key count** for Dungeon 3. Items not yet collected show as empty slots.
- **Right panel: Dungeon Map grid.**
  - Before the Dungeon Map is collected, show only rooms the player has visited, or nothing.
  - Once the Dungeon Map is collected, show all 22 rooms and highlight the current room. Upper-terrace rooms `(3,3)`, `(4,3)`, and `(2,3) U` are drawn as a second layer over or beside their floor.
  - Once the Wayfinder is collected, add markers for unopened chests in rooms that still have checks, and a boss marker on `(1,4)`. This helps randomizer players see what is left.
  - The grid follows the room coordinates in this spec.

### General UI rules

1. **U1. Use one pixel font and one palette everywhere.** [Consistent look; readable at small sizes.]
2. **U2. Support controller and keyboard for every menu.** [Either input must work fully.]
3. **U3. Pause and unpause instantly, with no animation delay.** [Players check the map often.]
4. **U4. Give clear feedback on pickup, key spend, and damage.** [A sound, flash, or counter change confirms each event.]
5. **U5. Avoid text walls; prefer icons and short labels.** [Keeps play moving.]
6. **U6. Never place HUD elements over the center of the playfield.** [The player must see enemies and hazards.]

## Build order for missing systems

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

The Dungeon 1 and Dungeon 2 systems (small keys, persistent doors, chest IDs, health, pods, one-way drops, upper floors, HUD, pause map, and Wayfinder) are already built. Build these before the 22 room scenes. Each is a separate change for review.

1. **Galeleaf Fan gust.** Add the Galeleaf Fan item entry and a gust in the facing direction that pushes enemies and light objects and deflects light projectiles.
2. **Wind wheels, fog banks, and lifts.** Add wheels that stay spun, fog banks that stay cleared, and lifts that run both ways once started.
3. **Light blocks and floor plates.** Add blocks that slide one tile per push and plates that read whether a block sits on them.
4. **Gale Switch, Vane Wheel, wind bridge, and wind seal.** Save both switch states, turn the bridge and open the seal in `(1,3)`, with a visible or audible cue. Save them as `Game` fields with a save/load test.
5. **Gust lanes.** Add gust lanes that push without damage.
6. **New enemies and C2 hook placeholders.** Add the Gustwing, the Vane Sentinel, and the Stormcrown Roc, and placeholder props for the Emberseed vine curtain, Vine Whip post, Tide Pearl pool, and Thornbloom Bow shutter.

Then build the 22 room scenes, the mini-boss, and the boss, and run the critical path walk above in Godot 4.6.

## Open questions for Bryce [Draft — for review]

1. **Name:** Dungeon 3 stays unnamed for now. If you want to pick one later, three suggestions are **Gale Sanctum**, **Windward Terraces**, and **Stormvane Temple**.
2. **Small keys (decided by Bryce, Dec 29, 2026):** Dungeon 3 uses 3 small keys, cut from 4. Lock 2 and Lock 3 open in either order, like Dungeon 2.
3. **Two distant switches:** should both the Gale Switch and the Vane Wheel be needed before the Boss Door, or only one?
4. **Upper terrace:** are the three optional upper-terrace rooms welcome, or should Dungeon 3 stay on one floor?
5. **New names:** Gustwing, Vane Sentinel, and Stormcrown Roc are proposals. Keep them, or rename?
