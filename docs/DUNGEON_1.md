# Dungeon 1: Ember Crypt

**Build status:** built on `main` (13 rooms); see [README Build status](../README.md#build-status).

> Predates docs/DUNGEON_RULES.md; to be rebuilt under the new rules.

Purpose: the build spec for Dungeon 1 of the Wildroot set. Read before building or changing any Dungeon 1 room, gate, chest, or check. Rule IDs `R1`–`R14` and constraints `C1`/`C2` come from [LEVEL_DESIGN.md](LEVEL_DESIGN.md); item rules `I1`–`I11` come from [ITEM_DESIGN.md](ITEM_DESIGN.md). Sections marked **[Draft — for review]** are first passes and are not final.

## Overview

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

- **Dungeon:** Dungeon 1, Ember Crypt, Wildroot set. 13 rooms on a grid. Coordinates `(x,y)`: `x` grows east, `y` grows north. The name Ember Crypt is accepted (Bryce, Dec 27, 2026). Emberseed is the dungeon's own item.
- **Own item: Emberseed.** A fire seed shot in a straight line. It lights braziers, burns vine curtains, thaws ice, and burns foes. (I1, I2) The dungeon name is Ember Crypt; Emberseed is the item.
- **Dungeon Map:** reveals the full 13-room grid on the pause screen.
- **Wayfinder:** the compass-equivalent. It marks unopened chests and the boss room on the Dungeon Map.
- **Small keys:** Key 1 opens Lock 1, Key 2 opens Lock 2. Small keys are interchangeable and dungeon-local.
- **Shuffle modes:** the logic below supports both **local key shuffle** (small keys and the Boss Key stay inside Dungeon 1) and **global shuffle** (any check can hold any item). The Dungeon 1 validator (`randomizer/dungeon1_validator.gd`) models both; the game does not shuffle items yet.
- **Constraints verified:**
  - **C1:** inside the dungeon, the critical path may require only the Emberseed, plus dungeon-local keys. Entering or reaching the dungeon can require other items, as logic decides.
  - **C2:** three optional hooks for later Wildroot items (Burrow Form, Galeleaf Fan, Vine Whip). None is on the critical path.

## Progression and critical path

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

### Critical path walk (C1, R12)

Start at the dungeon entrance with the player's current items.

1. Enter `(1,0)` Entrance from the south. The north door to `(1,1)` is open.
2. Go west to `(0,0)` Guard Room. Open chest `d1_guard_key1` (Key 1).
3. Go west to `(-1,0)` Map Alcove. Open chest `d1_map_dungeon_map` (Dungeon Map). Optional.
4. Return to `(1,0)`, go north to `(1,1)` Central Hub. Open chest `d1_hub_optional` (optional check). Optional.
5. Go west to `(0,1)` West Hall. See the vine curtain on the west door to `(-1,1)` (preview).
6. Use Key 1 on **Lock 1**, the north door from `(0,1)` to `(0,2)`.
7. Defeat the mini-boss in `(0,2)`. Chest `d1_miniboss_emberseed` appears: **Emberseed**.
8. Return to `(0,1)`. Burn the west vine curtain with the Emberseed and enter `(-1,1)` Item Key Room. Open chest `d1_itemkey_key2` (Key 2).
9. Go to `(2,0)` Vine Gate. Burn the north vine curtain and enter `(2,1)` Brazier Hall.
10. Optional: go east to `(3,1)` Wayfinder Grove. Open chest `d1_wayfinder_wayfinder` (Wayfinder).
11. Use Key 2 on **Lock 2**, the north door from `(2,1)` to `(2,2)`.
12. In `(2,2)` Boss Key Room, open chest `d1_bosskey_boss_key` (Boss Key).
13. Take the **one-way ledge drop** west from `(2,2)` into `(1,2)` Boss Antechamber.
14. Use the Boss Key on the **Boss Door**, the north door from `(1,2)` to `(1,3)`.
15. Defeat the boss in `(1,3)`. It drops a Heart Container.

Steps 3, 4, and 10 are optional checks; the route works without them. If a shuffle moves Key 1 or Key 2, the player searches the reachable checks listed under Randomizer logic.

### Emberseed teaching arc (R5, R11)

| Step | Room(s) | What the player learns |
| --- | --- | --- |
| Preview (R4, I3) | `(2,0)` north door, `(-1,1)` east door | Unlit braziers and vine curtains are visible before the Emberseed is found. |
| Safe intro | `(-1,1)` Item Key Room | Burn the vine curtain and light a brazier with no enemies present to reach Key 2. |
| Develop | `(2,0)` and `(2,1)` Brazier Hall | Burn vines, then light timed braziers while 2–3 enemies apply pressure. |
| Twist | `(2,2)` Boss Key Room | Combine braziers and vines in a new order, with one enemy. |
| Final exam | `(1,3)` Boss | The boss is beaten with the Emberseed and the skills above. |

## Room connections

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

```mermaid
flowchart TB
  MAP["(-1,0) Map Alcove"] --- GR["(0,0) Guard Room"]
  GR --- EN["(1,0) Entrance"]
  EN --- VG["(2,0) Vine Gate"]
  EN --- HUB["(1,1) Central Hub"]
  IK["(-1,1) Item Key Room"] -. Emberseed .-> WH["(0,1) West Hall"]
  WH --- HUB
  WH -- Lock 1 --> MB["(0,2) Mini-boss"]
  HUB --- BA["(1,2) Boss Antechamber"]
  BA -- Boss Door --> BOSS["(1,3) Boss"]
  VG -. Emberseed .-> BH["(2,1) Brazier Hall"]
  BH --- WG["(3,1) Wayfinder Grove"]
  BH -- Lock 2 --> BK["(2,2) Boss Key"]
  BK -. one-way drop .-> BA
  EXT(["Overworld"]) --> EN
```

Solid lines are open doorways. Dashed lines are gated or one-way.

## Room-by-room specification

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Each room is one screen and one scene under `rooms/`, following the repo conventions in `LEVEL_DESIGN.md`. Enemy types are placeholders until enemies are chosen; counts are what matters. Pods (`O`) break into a random drop from a money/health pool.

| Coord | Room | Doors and gates | Enemies | Pods | Chests (ID: vanilla contents) | C2 hooks / notes |
| --- | --- | --- | --- | --- | --- | --- |
| `(1,0)` | Entrance | South: overworld. West: `(0,0)` open. East: `(2,0)` open. North: `(1,1)` open (old lock removed). | 0 | 2 | none | Hub landmark (R7). Quiet room (R14). |
| `(0,0)` | Guard Room | East: `(1,0)` open. West: `(-1,0)` open. | 3 | 4 (corners) | `d1_guard_key1`: Key 1 | First combat room. |
| `(-1,0)` | Map Alcove | East: `(0,0)` open. | 1 | 0 | `d1_map_dungeon_map`: Dungeon Map. `d1_c2_burrow`: optional bonus, behind Burrow Form. | Burrow Form soft-soil patch (C2, R13). |
| `(1,1)` | Central Hub | South: `(1,0)`. West: `(0,1)`. North: `(1,2)`. All open. | 2 | 1 | `d1_hub_optional`: optional check | Central landmark (R7). |
| `(0,1)` | West Hall | East: `(1,1)` open. West: `(-1,1)` Emberseed vine curtain. North: `(0,2)` **Lock 1**. | 1 | 0 | `d1_c2_galeleaf`: optional bonus, inside the fog alcove, behind Galeleaf Fan. | Galeleaf Fan fog alcove (C2). Shows Lock 1 and the vine preview. |
| `(0,2)` | Mini-boss Room | South: `(0,1)` **Lock 1**. | Mini-boss (1) | 2 | `d1_miniboss_emberseed`: Emberseed. Appears when the mini-boss is defeated. | Doors seal during the fight. |
| `(-1,1)` | Item Key Room | East: `(0,1)` Emberseed vine curtain. | 0 | 2 | `d1_itemkey_key2`: Key 2 | Safe Emberseed intro: one brazier and the vine curtain. |
| `(2,0)` | Vine Gate | West: `(1,0)` open. North: `(2,1)` Emberseed vine curtain and unlit brazier. | 2 | 1 | none | Emberseed preview (R4). |
| `(2,1)` | Brazier Hall | South: `(2,0)` Emberseed gate. East: `(3,1)` open. North: `(2,2)` **Lock 2**. | 3 | 1 | none | Develop: timed braziers under enemy pressure. |
| `(3,1)` | Wayfinder Grove | West: `(2,1)` open. | 1 | 0 | `d1_wayfinder_wayfinder`: Wayfinder | Optional side room (R3). |
| `(2,2)` | Boss Key Room | South: `(2,1)` **Lock 2**. West: one-way ledge drop to `(1,2)`. | 1 | 1 | `d1_bosskey_boss_key`: Boss Key | Emberseed twist. The drop cannot be climbed back up. |
| `(1,2)` | Boss Antechamber | South: `(1,1)` open. North: `(1,3)` **Boss Door**. East: landing of the one-way drop from `(2,2)`. | 0 | 2 | `d1_c2_vinewhip`: optional bonus, across the gap, behind Vine Whip. | Quiet room before the boss (R14). Vine Whip gap and post (C2). |
| `(1,3)` | Boss Room | South: `(1,2)` **Boss Door**. | Boss (1) | 0 | Boss drop: Heart Container | Final exam (R11). |

Totals: 13 rooms. Enemies are 0–3 per room plus the mini-boss and boss.

### Gate rules

- **Lock 1 and Lock 2** are small-key doors. Opening one spends one small key. An opened lock stays open for the rest of the run.
- **Emberseed gates** are vine curtains, alone or with a brazier. They stay burned or lit once solved.
- **Boss Door** needs the Boss Key and stays open once opened.
- **One-way ledge drop** `(2,2) -> (1,2)`: the player can drop west from `(2,2)` but cannot climb back. It is a shortcut, never a gate (R1, R8).
- Every gate checks data (an item-table entry, a key count, or a saved door state), never an item name.

## Randomizer logic and check pool

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

10 checks plus the boss reward.

| Check ID | Room | Vanilla contents | Required logic |
| --- | --- | --- | --- |
| `d1_guard_key1` | `(0,0)` | Key 1 | No direct gate |
| `d1_map_dungeon_map` | `(-1,0)` | Dungeon Map | No direct gate |
| `d1_hub_optional` | `(1,1)` | Optional check | No direct gate |
| `d1_miniboss_emberseed` | `(0,2)` | Emberseed | Lock 1 (small key) |
| `d1_itemkey_key2` | `(-1,1)` | Key 2 | Emberseed |
| `d1_wayfinder_wayfinder` | `(3,1)` | Wayfinder | Emberseed |
| `d1_bosskey_boss_key` | `(2,2)` | Boss Key | Emberseed + Lock 2 (small key) |
| `d1_c2_burrow` | `(-1,0)` | Optional bonus | Burrow Form |
| `d1_c2_galeleaf` | `(0,1)` | Optional bonus | Galeleaf Fan |
| `d1_c2_vinewhip` | `(1,2)` | Optional bonus | Vine Whip |
| Boss reward | `(1,3)` | Heart Container | Boss Key + Emberseed |

Required logic lists only each check's direct gate (decided Dec 27, 2026). The Item Key Room and Wayfinder Grove need the Emberseed, not Lock 1. Reachability assumes worst-case small-key use: the player can spend keys on any reachable door, in any order.

The three C2 checks sit in rooms that are reachable from the dungeon entrance without keys or dungeon items, so a player who returns with the later item can take them at any time. They are never required (C2).

Every item check in this pool is shuffleable, including the mini-boss chest and the boss reward (decided Dec 27, 2026). Nothing is pinned to its vanilla check. Under shuffle, the Emberseed can land in any check that is reachable without the Emberseed. That settles where the Emberseed goes if Key 2 takes the mini-boss check: the Emberseed may leave that chest.

### Local key shuffle

- Small keys and the Boss Key stay inside Dungeon 1. Every Dungeon 1 item check is still shuffleable, including the Emberseed, the mini-boss chest, and the boss reward.
- Placement must stay completable under worst-case small-key use. A key or the Boss Key may sit in any Dungeon 1 check whose direct gate can be met without that item already being required to open the door that holds it.
- **No soft-lock:** the seed must remain beatable if the player spends keys on any reachable lock, in any order. (I8)
- The two locks are in a fixed order in the vanilla layout, so the player does not choose between locked doors (R2). This is an accepted simplification for Dungeon 1. Logic still cannot assume the player opens Lock 1 before any other reachable door.

### Global shuffle

- Any check may hold any item, subject to the full seed logic across all dungeons. Every item check is shuffleable, including the boss reward.
- Sphere-zero checks are early checks that can hold items for anywhere in the seed.
- A check behind a small-key lock is reachable only when a small key for that lock is reachable. If small keys shuffle globally, the logic must count reachable small keys across the seed, under worst-case key use.
- The Emberseed can land in any check that is reachable without the Emberseed.
- C2 checks count in logic only once their later item is reachable.
- Dungeon Map and Wayfinder are never required for logic; they only help the player.

## First-pass mini-boss behavior [Draft — for review]

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Bramble Stalker.** A low, armored thorn beast that guards the Emberseed chest in `(0,2)`. It is fought with the **sword only**, because the Emberseed has not been found yet. It teaches spacing and timing.

- **HP:** 8. Each sword hit deals 1.
- **Armor:** the front and sides deflect sword hits with a flash and no damage. Only the rear takes damage.
- **Move 1, armored charge:** it paws the ground and flashes for about 0.8 s, then charges in a straight line toward where the player stood. If it hits a wall it is stunned for about 1.5 s with its rear exposed.
- **Move 2, thorn spin:** it crouches and glows for about 0.5 s, then spins in place, throwing a short ring of thorns. After the spin it pauses for about 1 s, rear exposed.
- **Pattern:** alternate the two moves. Below half HP, charges are slightly faster.
- **Contact:** touching it damages the player. Sword hits during a charge are deflected.
- **Room:** the doors seal when the fight starts and reopen when it ends. The 2 pods stay available for recovery.
- **Defeat:** the Emberseed chest `d1_miniboss_emberseed` appears in the center of the room.

## First-pass boss behavior [Draft — for review]

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Briarheart.** A massive root beast wrapped in vine armor, with a glowing core. It is the final exam for the Emberseed (R11).

- **HP:** 12. Each sword or Emberseed hit on the exposed core deals 1. The armored body takes no damage from the sword.
- **Room:** 2 braziers, one on each side. Lighting both with the Emberseed burns away the vine armor.
- **Phase 1 (12 to 7 HP):**
  - Vine armor covers the core. Sword hits bounce off.
  - The boss uses slow root sweeps across the floor, telegraphed by roots rising from the ground.
  - The player either hits the vine shell directly with an Emberseed, or lights both braziers. Either way the armor burns off for about 6 s and the core is exposed to sword or Emberseed hits.
  - When the armor grows back, the player repeats.
- **Phase 2 (6 to 0 HP):**
  - Sweeps are faster, and the boss sends out 1–2 vine hazards that creep across the floor.
  - The vine hazards snuff the braziers. The Emberseed burns the hazards away and relights the braziers.
  - An Emberseed hit on the exposed core briefly stuns the boss, giving a window to finish it.
- **Defeat:** drops a Heart Container (+1 max health). That reward is final unless Bryce changes it (decided Dec 27, 2026).
- **Boss requirement note:** the boss cannot be beaten without the Emberseed, so the Boss Room must never be reachable without it (C1).

## First-pass UI and HUD rules [Draft — for review]

Starting point: the layout conventions of classic 16-bit top-down action games. The current HUD and pause menu need a full overhaul.

### In-game HUD (top bar)

- A thin bar across the top of the screen. It never covers the center of the playfield.
- **Top-left:** the equipped item frame (the item used by `use_item`), then the small-key count, then the currency count.
- **Top-right:** the heart row. Each heart shows full, half, or empty. The row grows as max health grows.
- Show the Boss Key icon in the top-left group once it is collected.
- Keep it minimal: icons and numbers, no sentences.

### Pause screen (two panels)

- **Left panel: equipment and dungeon items.**
  - A grid of collected usable items. The player selects one to equip it into the `use_item` slot. The equipped item is highlighted.
  - A separate Dungeon Items row shows the **Dungeon Map**, **Wayfinder**, **Boss Key**, and the **small-key count**. Items not yet collected show as empty slots.
- **Right panel: Dungeon Map grid.**
  - Before the Dungeon Map is collected, show only rooms the player has visited, or nothing.
  - Once the Dungeon Map is collected, show all 13 rooms and highlight the current room.
  - Once the Wayfinder is collected, add markers for unopened chests in rooms that still have checks, and a boss marker on `(1,3)`. This helps randomizer players see what is left.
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

Build these before the 13 room scenes. Each is a separate change for review.

1. **Small keys and persistent doors.** Add a small-key count and a saved set of opened doors. Lock 1 and Lock 2 spend a key and stay open.
2. **Chest ID persistence and multi-item pickup.** Give each chest a unique ID and save opened state by ID, not by item. Let chests give keys, currency, maps, and duplicate items, and open even when the item slot is full.
3. **Player health, damage, currency, and breakable pods.** Track hearts and currency, handle damage and defeat, and add pods that drop from a random money/health pool.
4. **Emberseed, vine curtains, and braziers.** Add the straight-line fire projectile, burnable vine curtains, and braziers, including timed braziers.
5. **One-way ledge drop.** Add a drop that moves the player from `(2,2)` to `(1,2)` and cannot be climbed back.
6. **HUD, pause map and Wayfinder UI, and C2 hook placeholders.** Rebuild the HUD and pause screen to the rules above, and add placeholder props for the Burrow Form soil, Galeleaf Fan fog, and Vine Whip gap and post.

Then build the 13 room scenes, the mini-boss, and the boss, and run the critical path walk above in Godot 4.6.
