# ALTTP-Style Randomizer v0.1

Status: skeleton. Items marked TODO or TBD are not decided yet. See [AGENTS.md](AGENTS.md) for project rules.

## Core Concept

A top-down, Zelda-style (A Link to the Past) action-adventure game.

- The first playthrough is fixed and identical for every player. It is treated as **seed zero**.
- Subsequent runs randomize item placement.
- Items are data, never hardcoded logic (see AGENTS.md, Core Architecture Rule).

## Checks and placement

**Decided by Bryce, Dec 27, 2026.** Canonical convention; also recorded in [AGENTS.md](AGENTS.md).

- Every check (item location) in the world has its own unique, stable name, for example a Dungeon 1 chest named `d1_emberseed_chest`.
- The data is keyed location → item: each check entry holds the vanilla item mapped to it. Items do not store where they live.
- Each check also carries its access logic: the requirements (progression items, keys, and so on) needed to reach it. Sphere-zero checks have no requirements. Collecting progression items unlocks further checks.
- The randomizer shuffles items across checks using that per-check logic.
- **Every item check is shuffleable by default** (decided Dec 27, 2026). This is a game-wide standard for current and future dungeons and the overworld. Nothing is pinned to its vanilla check unless Bryce explicitly calls out an exception. If he does not say otherwise, the check is shuffleable. Under shuffle, a progression item such as the Emberseed can land in any check that is reachable without that item.
- **Reachability assumes worst-case small-key use** (decided Dec 27, 2026). A player can spend keys on any door they can reach, in any order. Logic cannot depend on the vanilla layout or route. Required logic lists only each check's direct gate.

Seed-zero contents live on the check table (`placements/vanilla.tres`), not on the item row and not on the chest's exported item.

## Item Table

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Every key item is defined as data in a single table (Resource, JSON, or Godot Resource). Each entry has two fields besides its name. Where the item sits in seed zero is a property of the check that holds it, not of the item.

| Item | What it enables | Dependency notes |
| --- | --- | --- |
| Hammer | Opens the sealed dungeon door, smashes the boss-key switch, and is the only weapon that damages the boss. Also a melee swing. | Found before the sealed door. The sword cannot smash the switch or harm the boss. |
| Boss Key | Opens the door into the boss room. | Requires the hammer. Collecting it does not replace the equipped hammer. |
| Bow | Fires an arrow in the facing direction. | Does not open doors or harm the boss. The hammer is still required for the switch and the boss. |

TODO: Fill in one row per key item once the item list is decided. The Wildroot item set is in [docs/ITEM_DESIGN.md](docs/ITEM_DESIGN.md).

## Fixed Playthrough

Numbered dungeon order for seed zero. Placeholder only.

1. TODO: Dungeon 1
2. TODO: Dungeon 2
3. TODO: Dungeon 3
4. ...
N. TODO: Final dungeon

## Retroactive Progression

- Late-game items must list at least one retroactive unlock of earlier dungeons (recorded in the item's dependency notes).
- The fixed playthrough should deliberately leave areas under-explored, so the randomizer can send players back to them.

TODO: Decide a minimum number of under-explored areas per dungeon.

## Filler Chests

- Insignificant chests (for example, ones that hold a 20-rupee drop) are marked on maps as camouflage slots.
- In randomized runs, these slots can hold progression items.

TODO: Define how filler chests are tagged in map data.

## Engine and Stack

- Godot 4.x, 2D.
- Placeholder art (shapes and colors) until art direction is locked.
- Focused commits, batched per task, following the commit pacing rules in AGENTS.md.

## Milestones

1. Linear beatable game.
2. Shuffle layer.
3. Logic validation.

## Open Decisions

- Seed validity: strict completable-seed logic vs allowing unwinnable seeds.
- Dungeon layouts: fixed vs randomized.

## Decided

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

- **Dec 27, 2026:** placement is keyed check → item. Each check has a unique stable name, holds its vanilla item, and carries its access logic. Items do not store where they live.
- **Dec 27, 2026:** Continue after save-and-quit does not restore the saved position. For now it always starts the player at the default spawn in the center of the overworld grid. Later, Bryce will define predetermined continue points so players can save-warp, for example save and quit inside a dungeon and continue outside it. Not built yet.
- **Dec 27, 2026:** every item check is shuffleable by default, in current and future dungeons and the overworld. An exception exists only if Bryce explicitly calls one out.
- **Dec 27, 2026:** reachability assumes worst-case small-key use. Required logic lists only each check's direct gate.
- **Dec 27, 2026:** Dungeon 1 is **Ember Crypt** and Dungeon 2 is **Hanging Canopy**. Emberseed is the Dungeon 1 item, not the dungeon name.
- **Dec 27, 2026:** the Dungeon 1 progression reward is the Heart Container, a max-life increase. That reward is final unless Bryce changes it.
