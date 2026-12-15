# ALTTP-Style Randomizer v0.1

Status: skeleton. Items marked TODO or TBD are not decided yet. See [AGENTS.md](AGENTS.md) for project rules.

## Core Concept

A top-down, Zelda-style (A Link to the Past) action-adventure game.

- The first playthrough is fixed and identical for every player. It is treated as **seed zero**.
- Subsequent runs randomize item placement.
- Items are data, never hardcoded logic (see AGENTS.md, Core Architecture Rule).

## Item Table

Every key item is defined as data in a single table (Resource, JSON, or Godot Resource). Each entry has three fields besides its name.

| Item | What it enables | Starting dungeon (fixed run) | Dependency notes |
| --- | --- | --- | --- |
| Hammer | Opens the sealed dungeon door, smashes the boss-key switch, and is the only weapon that damages the boss. Also a melee swing. | Dungeon chest room | Found before the sealed door. The sword cannot smash the switch or harm the boss. |
| Boss Key | Opens the door into the boss room. | Dungeon switch room, after the hammer switch is smashed | Requires the hammer. Collecting it does not replace the equipped hammer. |
| Bow | Fires an arrow in the facing direction. | Dungeon hall | Does not open doors or harm the boss. The hammer is still required for the switch and the boss. |

TODO: Fill in one row per key item once the item list is decided.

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
