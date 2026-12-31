# Level Design

Purpose: rules and reference layouts for building dungeon levels in this randomizer. Read before any level, room, or dungeon work. Rule IDs (R1–R14) and constraint IDs (C1, C2) are stable; cite them in plans and reviews.

> **Authoritative dungeon rulebook (Dec 30, 2026):** [docs/DUNGEON_RULES.md](DUNGEON_RULES.md) (`DR1`–`DR16`) is now the authoritative rulebook for dungeon scope, budgets, keys, switches, hooks, and difficulty step-up. Hard constraints `C1` and `C2` below remain in force; `R3`, `R8`, `R9`, `R13`, the open-ended "at least two optional hooks" checklist item, and the "more rooms, a longer key chain" step-up wording in earlier specs are superseded.

## Hard constraints (MUST)

- **C1. Own item only.** Inside a dungeon, the critical path may require only that dungeon's own item, plus keys. Entering or reaching the dungeon can require other items, as logic decides. Small keys, the Boss Key, and switches belong to the dungeon and are not outside items.
  - Check: the validator starts from the dungeon entrance with the player's current items. Every critical-path gate inside the dungeon must open without an item, with a dungeon-local key or switch, or with the dungeon's own item.
  - **Changed by Bryce, Dec 30, 2026:** C1 applies once the player enters the dungeon; other items can lock access to the dungeon itself.
- **C2. Other items are optional only.** Items from other dungeons may interact with a dungeon only through optional content: shortcuts, secrets, heart pieces, alternate routes. A hook must never be needed to reach or beat the boss.
  - Check: every obstacle that needs a different item sits on an optional branch.
  - This applies to items from earlier dungeons too, because a shuffled run can hand them to the player later.
  - **Decided by Bryce, Dec 30, 2026:** C2's optional-only limit applies to dungeon items used in other dungeons. Overworld items are exempt from C2, and no limit is placed on what they can gate for now. They can be required; for example, all present-era items are needed before the past opens. C1 still applies. Inside a dungeon, the critical path may require only that dungeon's own item, plus keys. Entering or reaching the dungeon can require other items, as logic decides.

## Rules

Each rule is imperative. Rationale and sources follow in brackets.

1. **R1. Build on a loop, not a dead end.** Route the return trip through new rooms or a one-way shortcut. [Avoids walking the same hallway back. S5, S13, S15]
2. **R2. Give keys and locks real choices.** Allow the player to hold more than one small key and choose between locked doors. [A fixed order feels predetermined. S1, S3, S6, S9]
3. **R3. Hide the critical path in a larger space.** Add optional rooms, detours, and crossing routes. [A guided path still feels like exploration. S1] **Superseded (Dec 30, 2026):** unbounded optional space caused runaway room growth in D4–D6; see `DR1` (room budget) and `DR12` (optional rooms ≤1/3 of budget) in [DUNGEON_RULES.md](DUNGEON_RULES.md).
4. **R4. Make the dungeon item change earlier rooms.** Place obstacles the item solves before the item is found. [Getting the item reopens rooms already seen. S2, S3, S4]
5. **R5. Teach through space: introduce, develop, twist, conclude.** Show the mechanic safely, repeat it with pressure, twist it, then test it in the boss fight. [Players learn by doing, in stages. S10, S17]
6. **R6. Let one theme drive the dungeon.** Pick the gameplay first, then the theme and the item that interacts with it. [Rooms, puzzles, and boss share one idea. S18]
7. **R7. Anchor navigation with a hub and landmarks.** Give the dungeon a central room to return to and distinct rooms worth remembering. [Supports the player's mental map. S3, S7, S8]
8. **R8. Use height as a puzzle, not decoration.** Stack floors and make drops or ledges part of the route. [Makes the player treat the dungeon as a building. S1, S3, S6, S16] **Superseded (Dec 30, 2026):** extra floors must stay inside the room budget and physically interact across floors rather than acting as side annexes; see `DR3` in [DUNGEON_RULES.md](DUNGEON_RULES.md).
9. **R9. Let distant actions change distant rooms.** Have switches alter other rooms, and make the effect visible or audible. [The dungeon reads as one connected space. S8] **Superseded (Dec 30, 2026):** stacking +1 required distant switch per dungeon inflated rooms and go-mode length; capped at 0–2 required distant switches with local puzzle switches preferred in `DR11` of [DUNGEON_RULES.md](DUNGEON_RULES.md).
10. **R10. Reward mastery off the critical path.** Put the hardest optional puzzles and secrets beside the main route, never on it. [Rewards skilled players without blocking anyone. S6, S8]
11. **R11. Make the boss the final exam.** Require the dungeon item and the skills the rooms taught. [Caps the dungeon with a test of what was learned. S3]
12. **R12. Design for the dungeon's own item; treat other items as bonuses inside the dungeon.** Inside a dungeon, the critical path may require only that dungeon's own item, plus keys. Entering or reaching the dungeon can require other items, as logic decides. [Implements C1. S11]
13. **R13. Plant visible come-back-later hooks.** Show blocked optional paths early, marked by a clear landmark. [Gives later items a reason to send the player back. Implements C2. S7, S12] **Superseded (Dec 30, 2026):** hooks grew to 5–7 per dungeon and inflated check pools; capped at 2–3 C2 hooks placed in existing rooms where possible in `DR12` of [DUNGEON_RULES.md](DUNGEON_RULES.md).
14. **R14. Pace in waves and ramp toward the boss.** Alternate combat, puzzle, and quiet rooms, then tighten into a short run of rooms before the boss door. [Builds tension toward the finale. S1, S3]

## Level build checklist

Run before calling a level done. Each item names the rules it checks. For all new and rebuilt dungeons, also run every check in [DUNGEON_RULES.md](DUNGEON_RULES.md) (`DR1`–`DR16`), which takes precedence where rules overlap.

- [ ] The dungeon has one theme and one own item, and the item's mechanic is used in rooms, puzzles, and the boss. (R6, R11)
- [ ] Critical path walk, starting from the dungeon entrance with the player's current items: list every room and gate from entrance to boss, and name what opens each gate. Every critical-path gate inside the dungeon opens without an item, with a dungeon-local key or switch, or with the dungeon's own item. Entering or reaching the dungeon can require other items, as logic decides. (C1, R12)
- [ ] Every obstacle that needs a different item is on an optional branch that the boss route never needs. (C2, R10)
- [ ] ~~At least two optional hooks for other items exist, each visible early and marked by a landmark. (R13, C2)~~ **Superseded (Dec 30, 2026):** cap at 2–3 C2 hooks, placed in existing rooms where possible (`DR12` in [DUNGEON_RULES.md](DUNGEON_RULES.md)).
- [ ] The own item's obstacles appear before the item is found, and the item reopens them. (R4)
- [ ] The own item is introduced safely, developed under pressure, twisted, and tested by the boss. (R5, R11)
- [ ] Return trips use a loop or one-way shortcut, not a repeated hallway. (R1)
- [ ] Small keys allow some choice of order or door, where the dungeon has more than one. (R2)
- [ ] ~~Optional rooms exist off the critical path. (R3)~~ **Superseded (Dec 30, 2026):** cap optional rooms at ≤1/3 of the dungeon's room budget (`DR1`, `DR12` in [DUNGEON_RULES.md](DUNGEON_RULES.md)).
- [ ] There is a hub or landmark the player returns to. (R7)
- [ ] Combat, puzzle, and quiet rooms alternate, and the rooms before the boss ramp up. (R14)
- [ ] Every gate checks an item-table entry, never an item name. (Repo conventions)
- [ ] The level runs in Godot 4.6 with no errors, and each room is reachable.

## Repo conventions

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Checked against `main` at `413fd87`.

- **Rooms.** Each room is one screen (1920x1080 viewport) and one scene under `rooms/`. Existing rooms: the 13 Dungeon 1 scenes (`rooms/d1_*.tscn`), the 16 Dungeon 2 scenes (`rooms/d2_*.tscn`), and the 18 Dungeon 3 scenes (`rooms/d3_*.tscn`). The overworld is `overworld.tscn`, with twelve clock-face dungeon doors driven by `overworld_entrances.gd`.
- **Room script.** `room.gd` places the hero at the arrival marker and restores the equipped item. Give each room a `Player` node and `From*` `Marker2D` nodes for arrivals.
- **Doors.** `door.gd` (`door.tscn`) is a walk-through doorway. Set `target_scene_path`, `arrival_marker`, and `arrival_facing`. Set `required_item` to an item-table entry to keep it blocked until that entry is collected. The door checks `Game.has_item()` and never checks names.
- **Switches.** `switch.gd` (`switch.tscn`) is smashed only by its `required_item` and reveals nodes in the `boss_key` group.
- **Chests.** `chest.gd` (`chest.tscn`) looks up its contents by `chest_id` through `Game.placed_item()` and equips that item-table entry.
- **Pickups.** `pickup.gd` adds an entry to the collected set without replacing the equipped slot. `boss_key_pickup.tscn` and `bow_pickup.tscn` use it.
- **Items as data.** Per `AGENTS.md`, every key item is an `ItemData` resource in `items/` (`item_data.gd`), with name, what it enables, and dependency notes. Seed-zero location lives on the check in `placements/vanilla.tres`. Never hardcode "if player has X" in room scripts; gate through the item table. Existing entries: `items/hammer.tres`, `items/bow.tres`, `items/boss_key.tres`, `items/emberseed.tres`, `items/vine_whip.tres`, `items/small_key.tres`, `items/dungeon_map.tres`, `items/wayfinder.tres`, `items/d2_small_key.tres`, `items/d2_dungeon_map.tres`, `items/d2_wayfinder.tres`, `items/d2_boss_key.tres`, `items/galeleaf_fan.tres`, `items/d3_small_key.tres`, `items/d3_dungeon_map.tres`, `items/d3_wayfinder.tres`, `items/d3_boss_key.tres`, `items/heart_container.tres`, `items/heart_drop.tres`, `items/currency_shard.tres`.
- **Boss.** `boss.gd` is the old sandbox boss; it takes damage only from its `vulnerable_to` item and flashes otherwise. The built bosses are `briarheart.gd` (Dungeon 1), `boughmother.gd` (Dungeon 2), and `stormcrown_roc.gd` (Dungeon 3), which use their own damage rules tied to the dungeon's own item. (R11)
- **Keys are dungeon-local.** Small keys and the Boss Key belong to their dungeon and are never carried between dungeons. Small keys are counted per dungeon in `Game.small_keys_by_dungeon`; the boss key is an item-table entry.
- **Existing dungeons.** Dungeon 1, Ember Crypt, is the 13 `d1_` rooms, specified in [DUNGEON_1.md](DUNGEON_1.md). Its own item is the Emberseed, which lights braziers and burns vine curtains. Dungeon 2, Hanging Canopy, is the 16 `d2_` rooms, specified in [DUNGEON_2.md](DUNGEON_2.md). Its own item is the Vine Whip, which swings across gaps and pulls switches and ladders. Dungeon 3 is the 18 `d3_` rooms, specified in [DUNGEON_3.md](DUNGEON_3.md). Its own item is the Galeleaf Fan, which blows a gust to spin wheels, clear fog, and push light objects. The old six-room hammer dungeon is gone; the hammer is left only as the `sandbox_hammer` check in `main.tscn`.
- **Naming.** No franchise or trademarked names in any file name. Use `sfx_` and `music_` prefixes for audio.

## Layout concepts

> **Note (Dec 30, 2026):** These early layout concepts predate [DUNGEON_RULES.md](DUNGEON_RULES.md) and are kept for historical reference only.

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Assumed seed-zero order: A, B, C, D. All names are original. Solid arrows are the critical path; hooks are listed separately and are optional.

### L-A. Ember Crypt (own item: Ember Rod)

- **Theme:** buried crypt of cold stone; unlit braziers gate doors.
- **Own item:** Ember Rod. Short swing that lights braziers, burns thorn doors, and hurts fire-weak foes. Can follow the hammer's melee swing path.
- **Small keys:** key 1 in A2, key 2 in A3. The two locked doors into A4 take one key each, in either order.
- **Big key:** A6, behind a thorn door only the Ember Rod burns.
- **Own item location:** A4, plain chest.
- **Boss:** Cinder Warden. Shrugs off the sword; the Ember Rod cracks its shell. Arena braziers must be lit to expose it.
- **Teaching arc:** introduce the brazier gate at A1; develop lighting under beetle pressure at A5; twist by burning thorns at A6 and timed braziers at A7; conclude in the boss.
- **Critical path:** A1 to A2 and A3 for keys, A4 for the Ember Rod, A5 to light the gate, loop to A1, A6 for the big key, A7, boss.
- **Hooks (optional):** A2 grapple post over a pit to a heart piece (Grapple Hook). A5 lava vent quenched for a rupee cache (Zephyr Fan). A6 frost-sealed alcove with a heart piece (Frost Lantern).
- **Rules exercised:** R1, R2, R3, R4, R5, R6, R11, R12, R13.
- **Suggested first build:** reuses the sword, item slot, slimes (3 HP), and health pips; smallest loop.

```mermaid
flowchart TD
  A1[A1 Entrance Hall] --> A2[A2 West Gallery: small key 1]
  A1 --> A3[A3 East Hall: small key 2]
  A2 -->|key 1| A4[A4 Cinder Chamber: Ember Rod]
  A3 -->|key 2| A4
  A4 --> A5[A5 Brazier Loop]
  A5 -->|lit gate| A1
  A1 -->|north gate| A6[A6 Big Key Vault]
  A6 -->|big key| A7[A7 Boss Antechamber]
  A7 --> A8[A8 Cinder Warden]
```

### L-B. Tidal Vault (own item: Grapple Hook)

- **Theme:** flooded vault split by channels, posts on the far banks.
- **Own item:** Grapple Hook. Pulls the player across a gap to a post; pulls light objects and switches.
- **Small keys:** key 1 in B2. Key 2 on a ledge in B5, reached only with the hook.
- **Big key:** B6, behind a gap crossed with the hook.
- **Own item location:** B3, behind the first locked door.
- **Boss:** Tide Maw. Dives and surfaces across a channel; the hook pulls it onto the bank for sword hits.
- **Teaching arc:** introduce the post at B1 with no way across; develop the short crossing at B4; twist with a moving-platform crossing at B6; conclude by hooking the boss.
- **Critical path:** B1 to B2 for key 1, B3 for the hook, B4, hook to B5 for key 2, B6 for the big key, one-way drain from B7 back to B1, big key door, boss.
- **Hooks (optional):** B2 vine curtain to a secret chest (Ember Rod). B4 wind wheel drains a side pool (Zephyr Fan). B5 waterfall frozen into a shortcut (Frost Lantern).
- **Rules exercised:** R1, R3, R4, R5, R7, R8, R11, R12, R13.

```mermaid
flowchart TD
  B1[B1 Landing] --> B2[B2 West Channel: small key 1]
  B2 -->|key 1| B3[B3 Hook Chamber: Grapple Hook]
  B3 --> B4[B4 Hub Pool]
  B4 -->|hook| B5[B5 Ledge Ring: small key 2]
  B5 -->|key 2| B6[B6 Sunken Vault: big key]
  B6 --> B7[B7 Drain Lock]
  B7 -->|one-way drain| B1
  B1 -->|big key door| B8[B8 Tide Maw]
```

### L-C. Gale Spire (own item: Zephyr Fan)

- **Theme:** tall tower of wind shafts, sails, and spinning vanes.
- **Own item:** Zephyr Fan. Spins wheels, blows out flames, clears fog, pushes light blocks.
- **Small keys:** key 1 in C2. Key 2 in C5, reached by clearing fog.
- **Big key:** C6, reached by an updraft the fan starts.
- **Own item location:** C3, behind key 1.
- **Boss:** Storm Roc. Circles out of sword reach; the fan grounds it for sword hits.
- **Teaching arc:** introduce the wheel and fog at C1; develop by spinning the wheel at C4; twist by clearing fog while bats attack at C5; conclude by grounding the boss.
- **Verticality:** stacked floors; the drop chute from C6 is the loop back to the base.
- **Critical path:** C1 to C2 for key 1, C3 for the fan, C4, C5 for key 2, C6 for the big key, drop to C1, C7, boss.
- **Hooks (optional):** C2 dark braziers open a storeroom (Ember Rod). C4 ledge switch drops a ladder (Grapple Hook). C5 steam jet frozen to reach a heart piece (Frost Lantern).
- **Rules exercised:** R1, R4, R5, R7, R8, R9, R11, R12, R13, R14.

```mermaid
flowchart TD
  C1[C1 Tower Base] --> C2[C2 Lower Stair: small key 1]
  C2 -->|key 1| C3[C3 Fan Chamber: Zephyr Fan]
  C3 --> C4[C4 Wheel Floor]
  C4 --> C5[C5 Sail Loft: small key 2]
  C5 -->|key 2| C6[C6 Crown: big key]
  C6 -->|drop chute| C1
  C1 --> C7[C7 Gale Bridge]
  C7 -->|big key| C8[C8 Storm Roc]
```

### L-D. Frost Gallery (own item: Frost Lantern)

- **Theme:** ice gallery where water channels and frozen floors change the route.
- **Own item:** Frost Lantern. Freezes water into walkable ice, briefly freezes enemies, snuffs steam and flame jets.
- **Small keys:** key 1 in D2. Key 2 in D5, guarded by a sliding ice block puzzle.
- **Big key:** D6, across a pool the lantern freezes.
- **Own item location:** D3, behind key 1.
- **Boss:** Rime Colossus. Shielded by flowing water; freezing the pool locks it in place for sword damage.
- **Teaching arc:** introduce the pool at D1; develop with a short freeze at D4; twist with sliding blocks frozen in place at D5; conclude by freezing the boss.
- **Critical path:** D1 to D2 for key 1, D3 for the lantern, D4, D5 for key 2, D6 for the big key, slide back to D1, freeze the pool, big key door, boss.
- **Hooks (optional):** D2 ice wall to a heart piece (Ember Rod). D4 frozen chest pulled across a gap (Grapple Hook). D5 buried floor switch uncovered (Zephyr Fan).
- **Rules exercised:** R1, R4, R5, R7, R9, R10, R11, R12, R13.

```mermaid
flowchart TD
  D1[D1 Gallery Door] --> D2[D2 East Wing: small key 1]
  D2 -->|key 1| D3[D3 Lantern Chamber: Frost Lantern]
  D3 --> D4[D4 Frozen Hall]
  D4 --> D5[D5 Melt Chamber: small key 2]
  D5 -->|key 2| D6[D6 Glacier Heart: big key]
  D6 --> D7[D7 Ice Slide]
  D7 -->|one-way slide| D1
  D1 -->|frozen pool, big key| D8[D8 Rime Colossus]
```

## Cross-dungeon interaction matrix

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Rows are dungeons, columns are items. Every hook is optional (C2).

| Dungeon | Ember Rod | Grapple Hook | Zephyr Fan | Frost Lantern |
| --- | --- | --- | --- | --- |
| L-A. Ember Crypt | Own item | Grapple post over a pit to a heart piece | Quench a lava vent to reach a rupee cache | Frost switch unfreezes a sealed alcove with a heart piece |
| L-B. Tidal Vault | Burn a vine curtain to a secret chest | Own item | Spin a wind wheel to drain a side pool | Freeze a waterfall to climb to a shortcut |
| L-C. Gale Spire | Light braziers to open a dark storeroom | Pull a ledge switch to drop a ladder | Own item | Freeze a steam jet to cross to a heart piece |
| L-D. Frost Gallery | Melt an ice wall to a heart piece | Pull a frozen chest across a gap | Blow snow off a buried floor switch | Own item |

## Sources

Research came from transcripts and written sources; no video was watched.

- S1. Boss Keys, episode on the third game's dungeon design (GMTK). https://www.youtube.com/watch?v=ouO1R6vFDBo
- S2. Boss Keys, episode on the handheld sequel's dungeon design (GMTK). https://www.youtube.com/watch?v=AezAN2RcO8Y
- S3. Boss Keys, episode on the first 3D game's dungeon design (GMTK). https://www.youtube.com/watch?v=6LO8Z1DkDqc
- S4. Boss Keys, episode on the paired handheld games' dungeon design (GMTK). https://www.youtube.com/watch?v=fqKGl6exyyY
- S5. Boss Keys, episode on the first two games' dungeon design (GMTK). https://www.youtube.com/watch?v=emtlJ5SXLM4
- S6. Boss Keys, episode on the open-order 3DS game's dungeon design (GMTK). https://www.youtube.com/watch?v=E7sm-0nGV34
- S7. Boss Keys, episode on metroidvania world design (GMTK). https://www.youtube.com/watch?v=nn2MXwplMZA
- S8. How puzzle box dungeons work (GMTK). https://www.youtube.com/watch?v=pwHqY_4nsJ4
- S9. How my Boss Key dungeon graphs work (Mark Brown). https://www.patreon.com/GameMakersToolkit/posts/how-my-boss-key-13801754
- S10. The 4 step level design of a 3D platformer (GMTK). https://www.youtube.com/watch?v=dBmIkEvEBtA
- S11. Designing levels for abilities the player might not have (Steve Lee). https://www.youtube.com/watch?v=oL36vqpc5Ng
- S12. Good Game Design: Growing Stronger (Snoman Gaming). https://www.youtube.com/watch?v=y6ckkZDjxLw
- S13. Dungeon design of the third game, all dungeons examined (CaptBurgerson). https://www.youtube.com/watch?v=53erGMTiuZM
- S14. Lock and Key Dungeons (Boris the Brave). https://www.boristhebrave.com/2021/02/27/lock-and-key-dungeons
- S15. Dungeon Generation in Unexplored (Boris the Brave). https://www.boristhebrave.com/2021/04/10/dungeon-generation-in-unexplored/
- S16. Unexplored's Secret: Cyclic Dungeon Generation (Tommy Thompson). https://www.gamedeveloper.com/design/unexplored-s-secret-cyclic-dungeon-generation-
- S17. Adventures in Level Design: Generating Missions and Spaces (Joris Dormans, 2010). https://www.pcgworkshop.com/archive/dormans2010adventures.pdf
- S18. How a dungeon is made (Kotaku interview with the series producer). https://kotaku.com/how-a-zelda-dungeon-is-made-1686291960
