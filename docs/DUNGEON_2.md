# Dungeon 2: Hanging Canopy

**Build status:** built on `main` (18 rooms); see [README Build status](../README.md#build-status).

> Predates docs/DUNGEON_RULES.md; to be rebuilt under the new rules.

Purpose: the build spec for Dungeon 2 of the Wildroot set. Read before building or changing any Dungeon 2 room, gate, chest, or check. Rule IDs `R1`–`R14` and constraints `C1`/`C2` come from [LEVEL_DESIGN.md](LEVEL_DESIGN.md); item rules `I1`–`I11` come from [ITEM_DESIGN.md](ITEM_DESIGN.md). Sections marked **[Draft — for review]** are first passes and are not final.

## Overview

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

- **Dungeon:** Dungeon 2, **Hanging Canopy**, Wildroot set. The name is accepted (Bryce, Dec 27, 2026). 18 rooms on a grid, two of them on an upper floor. Coordinates `(x,y)`: `x` grows east, `y` grows north. Upper-floor rooms carry the suffix `U`. Vine Whip is the dungeon's own item.
- **Theme:** a ruined canopy walkway strung between giant trees, split by deep gaps. Swing branches and vine posts cross the gaps, hanging bridges link the platforms, and thorn beds grow at the bottom of the gaps. (R6)
- **Own item: Vine Whip.** Swings the player from branches and posts across gaps, pulls items, switches, and shields toward the player, and lashes enemies at mid range. (I1, I2)
- **Dungeon Map:** reveals the full 18-room grid, with the upper floor drawn as a second layer, on the pause screen.
- **Wayfinder:** the compass-equivalent. It marks unopened chests and the boss room on the Dungeon Map.
- **Small keys:** Key 1, Key 2, and Key 3. Key 1 opens Lock 1. Key 2 and Key 3 open Lock 2 and Lock 3 in either order. Small keys are interchangeable and dungeon-local.
- **Canopy Switch:** a dungeon-local switch in `(3,2)` that raises the hanging bridge in `(1,3)`. It is not an item and never shuffles.
- **Shuffle modes:** the logic below supports both **local key shuffle** (small keys and the Boss Key stay inside Dungeon 2) and **global shuffle** (any check can hold any item). The Dungeon 2 validator (`randomizer/dungeon2_validator.gd`) models both; the game does not shuffle items yet.
- **Per-dungeon items:** the Vine Whip, Dungeon Map, Wayfinder, small keys, and Boss Key belong to Dungeon 2 (`dungeon_id` `dungeon_2`). The Vine Whip auto-equips on pickup, as the Emberseed does.
- **Constraints verified:**
  - **C1:** inside the dungeon, the critical path may require only the Vine Whip, plus dungeon-local keys and the Canopy Switch. Entering or reaching the dungeon can require other items, as logic decides. The Emberseed is never required inside Dungeon 2.
  - **C2:** one optional hook for an earlier item (Emberseed) and three optional hooks for later Wildroot items (Galeleaf Fan, Tide Pearl, Thornbloom Bow). None is on the critical path.
- **Difficulty:** Dungeon 2 is a deliberate step up from Dungeon 1. See [Difficulty step-up vs Dungeon 1](#difficulty-step-up-vs-dungeon-1).
- **Map image:** [art/dungeon2_map.png](art/dungeon2_map.png).

## Progression and critical path

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

### Critical path walk (C1, R12)

Start at the dungeon entrance with the player's current items.

1. Enter `(1,0)` Entrance from the south. The north door to `(1,1)` is open.
2. Go west to `(0,0)` Root Guard. Fight 2 beetles and 1 bat. Open chest `d2_guard_key1` (Key 1).
3. Go west to `(-1,0)` Map Alcove. Open chest `d2_map_dungeon_map` (Dungeon Map). Optional.
4. Return to `(1,0)`, go east to `(2,0)` Branch Ledge. See a swing branch across a gap, with a chest on the far ledge (Vine Whip preview, R4). Optional.
5. Go north to `(1,1)` Canopy Hub. Open chest `d2_hub_optional` (optional check). Optional. See the swing branch on the east door to `(2,1)` (preview).
6. Go west to `(0,1)` West Walkway. See the swing branch on the west door to `(-1,1)` (preview).
7. Use Key 1 on **Lock 1**, the north door from `(0,1)` to `(0,2)`.
8. Defeat the mini-boss in `(0,2)`. Chest `d2_miniboss_vine_whip` appears: **Vine Whip**.
9. Return to `(0,1)`. Swing west across the gap with the Vine Whip and enter `(-1,1)` Swing Nook. Open chest `d2_swingnook_key2` (Key 2).
10. Return to `(1,1)`. Swing east across the gap and enter `(2,1)` Bridge Walk. Cross the two-branch chain over the thorn beds and open chest `d2_bridge_key3` (Key 3).
11. Optional: go east to `(3,1)` Wayfinder Perch. Open chest `d2_wayfinder_wayfinder` (Wayfinder).
12. Go north to `(2,2)` Split Landing. Two locked doors are visible: **Lock 2** to the north and **Lock 3** to the east. Open them with Key 2 and Key 3 in either order (R2).
13. Through Lock 2, in `(2,3)` Boss Key Loft, cross the moving-branch puzzle and open chest `d2_bosskey_boss_key` (Boss Key).
14. Through Lock 3, in `(3,2)` Switch Bough, pull the **Canopy Switch** ring across the gap. The hanging bridge in `(1,3)` rises (R9).
15. Take the **one-way vine slide** west from `(2,3)` into `(1,3)` Boss Antechamber, or walk back to `(1,1)` and go north through `(1,2)`.
16. Cross the raised bridge in `(1,3)` and use the Boss Key on the **Boss Door**, the north door from `(1,3)` to `(1,4)`.
17. Defeat the boss in `(1,4)`. It drops a Heart Container. The Dungeon 2 progression reward is planned and not implemented yet.

Steps 3, 4, 5, and 11 are optional checks; the route works without them. If a shuffle moves Key 1, Key 2, or Key 3, the player searches the reachable checks listed under Randomizer logic.

### Vine Whip teaching arc (R5, R11)

| Step | Room(s) | What the player learns |
| --- | --- | --- |
| Preview (R4, I3) | `(2,0)` Branch Ledge, `(1,1)` east door, `(0,1)` west door | Swing branches and vine posts across gaps are visible before the Vine Whip is found. |
| Safe intro | `(-1,1)` Swing Nook | One branch over one short gap, with no enemies, to reach Key 2. Pulling a chest toward the player is shown here too. |
| Develop | `(2,1)` Bridge Walk | A chain of two branches over thorn beds, with 1 Barkguard and 1 Lashvine applying pressure. The whip's lash and shield pull are useful here. |
| Twist | `(2,3)` Boss Key Loft and `(3,2)` Switch Bough | A branch that swings on a timer, and a switch ring that must be pulled from across a gap, each with enemies. |
| Final exam | `(1,4)` Boss | The boss is beaten with the Vine Whip and the skills above. |

### Difficulty step-up vs Dungeon 1

Each dungeon should be a bit harder than the one before. Damage is in half-heart units, and the hero starts with 6 (3 hearts).

| Measure | Dungeon 1, Ember Crypt | Dungeon 2, Hanging Canopy |
| --- | --- | --- |
| Rooms | 13, one floor | 18, with 2 rooms on an upper floor (R8) |
| Small keys / small-key locks | 2 / 2, in a fixed order | 3 / 3; Lock 2 and Lock 3 can be opened in either order (R2) |
| Key chain depth (steps from entry to Boss Door) | 6: Key 1, Lock 1, Emberseed, Key 2, Lock 2, Boss Key | 8: Key 1, Lock 1, Vine Whip, Key 2 and Key 3, Lock 2 and Lock 3, Boss Key and Canopy Switch |
| Extra dungeon-local condition | none | Canopy Switch in one wing raises the bridge to the Boss Door (R9) |
| Item puzzle depth | 1 step per gate: burn a curtain, or light braziers (timed in `(2,1)`) | 2–3 steps per gate: branch chains, a timed moving branch, a pull across a gap |
| Hazards | braziers, vine curtains | thorn-bed gaps (1 damage and return to the near ledge), swinging branches on timers |
| Regular enemy HP | beetle 3, bat 2 | beetle 3, bat 2, Barkguard 4, Lashvine 5 |
| Regular enemy damage | 1 (contact only; beetles and bats do not attack) | 1 for every hit: contact, Barkguard bash, Lashvine lash |
| Regular enemies per room | 0–3, 14 in total | 0–3, 22 in total, in mixed pairs |
| Mini-boss | Bramble Stalker, 8 HP, 1 phase with a faster charge below half HP | Canopy Snapper, 12 HP, 2 phases, adds a grab in phase 2 |
| Boss | Briarheart, 12 HP, 2 phases | Boughmother, 18 HP, 3 phases, arena split by gaps |
| Checks | 10 + boss reward | 15 + boss reward |

**Damage (decided by Bryce, Dec 27):** for now, all regular enemies deal 1 damage. Damage tuning comes later. Dungeon 2 gets its step up from enemy HP, speed, shorter tells, the layout (more rooms, a longer key chain, multi-step Vine Whip puzzles, and hazards), and the stronger mini-boss and boss.

Enemy counts stay low: no room holds more than 3 regular enemies. The step up comes from tougher enemies, mixed pairs, hazards, and longer puzzles, not from larger crowds.

## Room connections

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

```mermaid
flowchart TB
  MAP["(-1,0) Map Alcove"] --- GR["(0,0) Root Guard"]
  GR --- EN["(1,0) Entrance"]
  EN --- BL["(2,0) Branch Ledge"]
  GR --- WW["(0,1) West Walkway"]
  EN --- HUB["(1,1) Canopy Hub"]
  SN["(-1,1) Swing Nook"] -. Vine Whip .-> WW
  WW -- Lock 1 --> MB["(0,2) Mini-boss"]
  HUB --- UH["(1,2) Upper Hall"]
  UH --- BA["(1,3) Boss Antechamber"]
  BA -- Boss Door --> BOSS["(1,4) Boss"]
  HUB -. Vine Whip .-> BW["(2,1) Bridge Walk"]
  BW --- WP["(3,1) Wayfinder Perch"]
  BW --- SL["(2,2) Split Landing"]
  SL -- Lock 2 --> BK["(2,3) Boss Key Loft"]
  BK -. one-way slide .-> BA
  SL -- Lock 3 --> SB["(3,2) Switch Bough"]
  SB -. Vine Whip .-> CP["(3,3) Crown Perch U"]
  CP -. Vine Whip .-> HP["(2,3) High Bough U"]
  SB -. Canopy Switch raises bridge .-> BA
  EXT(["Overworld"]) --> EN
```

Solid lines are open doorways. Dashed lines are gated, one-way, or remote effects. `(2,3)` holds two floors: the Boss Key Loft below and the High Bough above.

## Room-by-room specification

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Each room is one screen and one scene under `rooms/`, following the repo conventions in `LEVEL_DESIGN.md`. Suggested scene names use the `d2_` prefix, for example `rooms/d2_entrance.tscn`. Enemy names Barkguard and Lashvine are proposals from the parallel enemy roster draft; beetles and bats are the existing enemies. Counts are what matters. Pods (`O`) break into a random drop from a money/health pool.

Gaps are thorn-bed gaps. A player who falls in takes 1 damage and is returned to the ledge they fell from, so a gap never strands the player (I8). Swing branches and vine posts are marked with a pale curled tip so they read as Vine Whip targets (I5).

| Coord | Room | Doors and gates | Enemies | Pods | Chests (ID: vanilla contents) | C2 hooks / notes |
| --- | --- | --- | --- | --- | --- | --- |
| `(1,0)` | Entrance | South: overworld. West: `(0,0)` open. East: `(2,0)` open. North: `(1,1)` open. | 0 | 2 | none | Hub landmark (R7). Quiet room (R14). |
| `(0,0)` | Root Guard | East: `(1,0)` open. West: `(-1,0)` open. North: `(0,1)` open. | 2 beetles, 1 bat | 4 (corners) | `d2_guard_key1`: Key 1 | First combat room. |
| `(-1,0)` | Map Alcove | East: `(0,0)` open. | 1 beetle | 0 | `d2_map_dungeon_map`: Dungeon Map. `d2_c2_emberseed`: optional bonus, behind an Emberseed vine curtain. | Emberseed vine curtain (C2, R13). |
| `(2,0)` | Branch Ledge | West: `(1,0)` open. | 1 Lashvine | 1 | `d2_branch_optional`: optional check, near ledge. `d2_branch_far_ledge`: optional bonus, far ledge across the gap, behind Vine Whip. | Vine Whip preview (R4). The Lashvine sits on the far ledge and lashes across the gap. |
| `(1,1)` | Canopy Hub | South: `(1,0)`. West: `(0,1)`. North: `(1,2)`. All open. East: `(2,1)` Vine Whip swing branch. | 1 Barkguard, 1 beetle | 1 | `d2_hub_optional`: optional check | Central landmark (R7). Shows the east swing branch preview. |
| `(0,1)` | West Walkway | East: `(1,1)` open. South: `(0,0)` open. West: `(-1,1)` Vine Whip swing branch. North: `(0,2)` **Lock 1**. | 1 bat, 1 beetle | 0 | `d2_c2_galeleaf`: optional bonus, inside the fog alcove, behind Galeleaf Fan. | Galeleaf Fan fog alcove (C2). Shows Lock 1 and the swing preview. |
| `(0,2)` | Mini-boss Room | South: `(0,1)` **Lock 1**. | Mini-boss (1) | 2 | `d2_miniboss_vine_whip`: Vine Whip. Appears when the mini-boss is defeated. | Doors seal during the fight. |
| `(-1,1)` | Swing Nook | East: `(0,1)` Vine Whip swing branch. | 0 | 2 | `d2_swingnook_key2`: Key 2 | Safe Vine Whip intro: one branch over one short gap. |
| `(1,2)` | Upper Hall | South: `(1,1)` open. North: `(1,3)` open. | 1 Barkguard | 1 | none | Combat beat on the way to the boss (R14). |
| `(2,1)` | Bridge Walk | West: `(1,1)` Vine Whip gate. East: `(3,1)` open. North: `(2,2)` open. | 1 Barkguard, 1 Lashvine | 1 | `d2_bridge_key3`: Key 3, on the far platform | Develop: two-branch chain over thorn beds under enemy pressure. |
| `(3,1)` | Wayfinder Perch | West: `(2,1)` open. | 1 Lashvine | 0 | `d2_wayfinder_wayfinder`: Wayfinder | Optional side room (R3). |
| `(2,2)` | Split Landing | South: `(2,1)` open. North: `(2,3)` **Lock 2**. East: `(3,2)` **Lock 3**. | 1 Barkguard, 1 bat | 1 | none | Both locks visible together, so the player chooses the order (R2). |
| `(2,3)` | Boss Key Loft (lower floor) | South: `(2,2)` **Lock 2**. West: one-way vine slide to `(1,3)`. | 1 Barkguard, 1 Lashvine | 1 | `d2_bosskey_boss_key`: Boss Key | Vine Whip twist: a branch that swings on a timer. The slide cannot be climbed back up. |
| `(3,2)` | Switch Bough | West: `(2,2)` **Lock 3**. North: `U` ladder up to `(3,3)`, which needs the Vine Whip. | 2 beetles, 1 Lashvine | 1 | none | Canopy Switch ring across a gap. Pulling it raises the bridge in `(1,3)` (R9). |
| `(3,3)` | Crown Perch (upper floor) | South: `U` ladder down to `(3,2)`. West: `(2,3) U` Vine Whip branch chain. | 1 Barkguard | 0 | `d2_c2_tidepearl`: optional bonus, in a deep pool, behind Tide Pearl. | Upper floor (R8). Optional mastery branch (R10). Tide Pearl pool (C2). |
| `(2,3) U` | High Bough (upper floor) | East: `(3,3)` Vine Whip branch chain. | 1 Lashvine | 0 | `d2_highbough_bonus`: optional bonus. `d2_c2_thornbloom`: optional bonus, behind a wooden shutter pinned by Thornbloom Bow. | Upper floor above the Boss Key Loft (R8). Thornbloom Bow shutter (C2). |
| `(1,3)` | Boss Antechamber | South: `(1,2)` open. North: `(1,4)` **Boss Door**, reached across the hanging bridge. East: landing of the one-way slide from `(2,3)`. | 0 | 2 | none | Quiet room before the boss (R14). The bridge starts lowered over a gap and rises when the Canopy Switch is pulled. |
| `(1,4)` | Boss Room | South: `(1,3)` **Boss Door**. | Boss (1) | 0 | Boss drop: Heart Container (the Dungeon 2 progression reward is planned, not implemented yet) | Final exam (R11). |

Totals: 18 rooms. Enemies are 0–3 per room plus the mini-boss and boss.

### Gate rules

- **Lock 1, Lock 2, and Lock 3** are small-key doors. Opening one spends one small key. An opened lock stays open for the rest of the run.
- **Vine Whip gates** are gaps crossed by a swing branch or vine post. The far side can always swing back, so a gate never strands the player (I8).
- **Upper-floor ladder** `(3,2)` to `(3,3)`: the ladder is pulled up out of reach. The Vine Whip pulls it down, and it stays down.
- **Canopy Switch:** pulling its ring with the Vine Whip raises the hanging bridge in `(1,3)`. The bridge stays raised. The switch is dungeon-local and is not a check.
- **Boss Door** needs the Boss Key and stays open once opened.
- **One-way vine slide** `(2,3) -> (1,3)`: the player can slide west from `(2,3)` but cannot climb back. It is a shortcut, never a gate (R1, R8). The Boss Antechamber can also be reached on foot from `(1,2)`.
- Every gate checks data (an item-table entry, a key count, a switch state, or a saved door state), never an item name.

## Randomizer logic and check pool

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

15 checks plus the boss reward.

| Check ID | Room | Vanilla contents | Required logic |
| --- | --- | --- | --- |
| `d2_guard_key1` | `(0,0)` | Key 1 | No direct gate |
| `d2_map_dungeon_map` | `(-1,0)` | Dungeon Map | No direct gate |
| `d2_hub_optional` | `(1,1)` | Optional check | No direct gate |
| `d2_branch_optional` | `(2,0)` | Optional check | No direct gate |
| `d2_miniboss_vine_whip` | `(0,2)` | Vine Whip | Lock 1 (small key) |
| `d2_swingnook_key2` | `(-1,1)` | Key 2 | Vine Whip |
| `d2_bridge_key3` | `(2,1)` | Key 3 | Vine Whip |
| `d2_wayfinder_wayfinder` | `(3,1)` | Wayfinder | Vine Whip |
| `d2_branch_far_ledge` | `(2,0)` | Optional bonus | Vine Whip |
| `d2_bosskey_boss_key` | `(2,3)` | Boss Key | Vine Whip + Lock 2 (small key) |
| `d2_highbough_bonus` | `(2,3) U` | Optional bonus | Vine Whip + Lock 3 (small key) |
| `d2_c2_emberseed` | `(-1,0)` | Optional bonus | Emberseed |
| `d2_c2_galeleaf` | `(0,1)` | Optional bonus | Galeleaf Fan |
| `d2_c2_tidepearl` | `(3,3)` | Optional bonus | Vine Whip + Lock 3 + Tide Pearl |
| `d2_c2_thornbloom` | `(2,3) U` | Optional bonus | Vine Whip + Lock 3 + Thornbloom Bow |
| Boss reward | `(1,4)` | Heart Container (progression reward planned, not implemented yet) | Vine Whip + Canopy Switch + Boss Key |

Required logic lists only each check's direct gate (decided Dec 27, 2026). Reachability assumes worst-case small-key use. Every item check in this pool is shuffleable, including the mini-boss chest and the boss reward. The Canopy Switch is not an item and does not shuffle.

The other C2 checks sit in rooms that are reachable from the dungeon entrance without keys or dungeon items, so a player who returns with the other item can take them at any time. The upper-floor C2 checks need Lock 3 and the Vine Whip as well. None is ever required (C2).

### Retroactive progression (C2, R13)

- **Later items in Dungeon 2:** Galeleaf Fan clears the fog alcove in `(0,1)`. Tide Pearl dives the deep pool in `(3,3)`. Thornbloom Bow pins the wooden shutter in `(2,3) U`. Each hook is visible early or marked by a landmark.
- **Earlier item in Dungeon 2:** the Emberseed burns a vine curtain in `(-1,0)`. In a shuffled run the Emberseed can arrive after Dungeon 2, so this is optional only.
- **Vine Whip in Dungeon 1:** Dungeon 1 already has the optional check `d1_c2_vinewhip` in its `(1,2)` Boss Antechamber, across a gap and post (see [DUNGEON_1.md](DUNGEON_1.md)). The Vine Whip is the retroactive unlock for that check. DUNGEON_1.md is not changed by this spec.

### Local key shuffle

- Small keys and the Boss Key stay inside Dungeon 2. Every Dungeon 2 item check is still shuffleable, including the Vine Whip, the mini-boss chest, and the boss reward.
- Placement must stay completable under worst-case small-key use. The player can spend keys on any reachable lock, in any order.
- **No soft-lock:** the seed must remain beatable under that worst-case key use. (I8)
- Lock 2 and Lock 3 are both visible from `(2,2)` and can be opened in either order, so the player chooses between locked doors (R2).

### Global shuffle

- Any check may hold any item, subject to the full seed logic across all dungeons. Every item check is shuffleable, including the boss reward.
- Sphere-zero checks are early checks that can hold items for anywhere in the seed.
- A check behind a small-key lock is reachable only when a small key for that lock is reachable. If small keys shuffle globally, the logic must count reachable small keys across the seed, under worst-case key use.
- The Canopy Switch is not an item, so it never moves. The boss reward's direct gates are the Vine Whip, the Canopy Switch, and the Boss Key.
- C2 checks count in logic only once their other item is reachable.
- Dungeon Map and Wayfinder are never required for logic; they only help the player.

## First-pass mini-boss behavior [Draft — for review]

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Canopy Snapper.** A long, bark-plated vine serpent that hangs from the canopy in `(0,2)` and guards the Vine Whip chest. It is fought with the **sword only**, because the Vine Whip has not been found yet. It teaches reading tells and striking during recovery.

- **HP:** 12. Each sword hit deals 1. The plated head deflects sword hits with a flash; the neck and body take damage.
- **Move 1, snap lunge:** it draws back into an S-curve and hisses for about 0.6 s, then lunges in a straight line toward where the player stood. A miss leaves its neck stretched out for about 1.2 s.
- **Move 2, tail sweep:** it coils low and rattles for about 0.5 s, then sweeps its tail in a half circle. After the sweep it pauses for about 1 s.
- **Phase 1 (12 to 7 HP):** alternate the two moves.
- **Phase 2 (6 to 0 HP):** lunges are faster (tell about 0.45 s). It adds **Move 3, canopy grab:** it climbs out of sight for about 0.8 s while leaves shake above the player's position, then drops straight down. Step away from the shaking leaves.
- **Contact:** touching it damages the player (1). Lunges and sweeps deal 1.
- **Room:** the doors seal when the fight starts and reopen when it ends. The 2 pods stay available for recovery.
- **Defeat:** the Vine Whip chest `d2_miniboss_vine_whip` appears in the center of the room.

## First-pass boss behavior [Draft — for review]

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Boughmother.** A huge flowering tree spirit rooted on a central island, with a glowing seed core. The arena is split by gaps into the island and two side platforms with swing branches. It is the final exam for the Vine Whip (R11).

- **HP:** 18. Each sword or Vine Whip hit on the exposed core deals 1. The bark body takes no damage from the sword.
- **Room:** the central island holds the boss. Two swing branches link it to the side platforms. Seed pods on the side platforms can be pulled with the Vine Whip.
- **Phase 1 (18 to 13 HP):**
  - The core is closed behind petals. The boss uses slow root sweeps, telegraphed by roots rising from the ground, and drops seed pods on the side platforms.
  - The player swings to a side platform, pulls a seed pod with the Vine Whip, and the pod bursts against the boss, opening the petals for about 5 s. The core is then exposed to sword or Vine Whip hits.
  - When the petals close, the player repeats.
- **Phase 2 (12 to 7 HP):**
  - The boss adds vine lashes across the gaps (tell about 0.5 s, 1 damage) and shakes thorn pods down onto the platforms.
  - One swing branch retracts for a few seconds at a time, so the player times the swing.
  - A Vine Whip lash on the open core pulls the petals wider, extending the exposed window.
- **Phase 3 (6 to 0 HP):**
  - Sweeps and lashes are faster. The boss pulls the player toward the island with grasping vines (tell: vines creep along the floor), which can drag the player into a gap.
  - Both side branches retract in turn. The player pulls seed pods and strikes the core in shorter windows.
- **Defeat:** drops a Heart Container (+1 max health). The Dungeon 2 progression reward is planned and not implemented yet.
- **Boss requirement note:** the boss cannot be beaten without the Vine Whip, so the Boss Room must never be reachable without it (C1). The Emberseed is not needed.

## First-pass UI and HUD rules [Draft — for review]

Starting point: the layout conventions of classic 16-bit top-down action games. Dungeon 2 uses the same HUD and pause screen as Dungeon 1.

### In-game HUD (top bar)

- A thin bar across the top of the screen. It never covers the center of the playfield.
- **Top-left:** the equipped item frame (the item used by `use_item`), then the small-key count, then the currency count.
- **Top-right:** the heart row. Each heart shows full, half, or empty. The row grows as max health grows.
- Show the Boss Key icon in the top-left group once it is collected.
- Keep it minimal: icons and numbers, no sentences.

### Pause screen (two panels)

- **Left panel: equipment and dungeon items.**
  - A grid of collected usable items. The player selects one to equip it into the `use_item` slot. The equipped item is highlighted.
  - A separate Dungeon Items row shows the **Dungeon Map**, **Wayfinder**, **Boss Key**, and the **small-key count** for Dungeon 2. Items not yet collected show as empty slots.
- **Right panel: Dungeon Map grid.**
  - Before the Dungeon Map is collected, show only rooms the player has visited, or nothing.
  - Once the Dungeon Map is collected, show all 18 rooms and highlight the current room. Upper-floor rooms `(3,3)` and `(2,3) U` are drawn as a second layer over or beside their floor.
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

The Dungeon 1 systems (small keys, persistent doors, chest IDs, health, pods, one-way drops, HUD, pause map, and Wayfinder) are already built. Build these before the 18 room scenes. Each is a separate change for review.

1. **Vine Whip swing.** Add the Vine Whip item entry, swing branches and vine posts, and gap crossings with fixed landing points. Check that swing arcs cannot drop the player into a gap.
2. **Vine Whip pull and lash.** Pull items, switch rings, ladders, and shields toward the player, and add the mid-range lash.
3. **Thorn-bed gaps.** Damage the player on a fall and return them to the ledge they fell from.
4. **Canopy Switch and hanging bridge.** Save the switch state and raise the bridge in `(1,3)`, with a visible or audible cue.
5. **Upper floor and ladder.** Add the upper-floor rooms, the ladder between `(3,2)` and `(3,3)`, and the upper-floor layer on the pause map.
6. **One-way vine slide and C2 hook placeholders.** Add the slide from `(2,3)` to `(1,3)`, and placeholder props for the Emberseed vine curtain, Galeleaf Fan fog, Tide Pearl pool, and Thornbloom Bow shutter.

Then build the 18 room scenes, the mini-boss, and the boss, and run the critical path walk above in Godot 4.6.

## Decisions [Decided by Bryce — Dec 27]

- **Dungeon name:** **Hanging Canopy** is accepted (Bryce, Dec 27, 2026).
- **Enemy damage:** for now, all regular enemies deal 1 damage. Damage tuning comes later; the step up comes from HP, speed, tells, layout, and the bosses.

## Open questions for Bryce [Draft — for review]

**Resolved by the build:** the upper floor (`d2_crown_perch` and `d2_high_bough`, reached from `d2_switch_bough` by a whip ladder), the Canopy Switch that gates the bridge, the Barkguard and Lashvine under those names, and the difficulty (3 small keys, 18 rooms, Boughmother with 18 HP and 3 phases) are all built.
