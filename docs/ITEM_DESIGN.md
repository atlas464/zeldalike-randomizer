# Item Design

Purpose: rules and the chosen Wildroot item set for designing items in this randomizer. Read before designing, adding, or changing items. Rule IDs (I1–I11) are stable; cite them in plans and reviews. Constraints C1 and C2 are defined in [LEVEL_DESIGN.md](LEVEL_DESIGN.md); dungeon scope, hook caps, and item-timing rules live in [DUNGEON_RULES.md](DUNGEON_RULES.md) (`DR1`–`DR16`).

## Hard constraints (MUST)

- **C1. Own item only.** Inside a dungeon, the critical path may require only that dungeon's own item, plus keys. Entering or reaching the dungeon can require other items, as logic decides. Each dungeon item below is its dungeon's required item.
- **C2. Other dungeon items are optional only.** Items from other dungeons may open only optional content in another dungeon: shortcuts, secrets, heart pieces, alternate routes. **Decided by Bryce, Dec 30, 2026:** overworld items are exempt from C2, and no limit is placed on what they can gate for now. C1 still applies inside every dungeon.

## Rules

Each rule is imperative. Rationale and sources follow in brackets.

1. **I1. Give every item more than one use.** [An item that only opens one door feels like a key, not an upgrade. S3, S5]
2. **I2. Make each item change movement, combat, or both.** [Upgrades should change how the player plays, not just add a stat. S3]
3. **I3. Show the gate before the key.** [Seeing an obstacle first sets up the aha moment when the item arrives. S5, S6]
4. **I4. Let items combine.** [Combinations add depth without adding items. S3, S8]
5. **I5. Make items and their targets readable.** [Players should see what an item can affect. S6, S9]
6. **I6. Keep each item distinct from the others.** [Distinct items create different situations. S8]
7. **I7. Treat items as logic keys, and list what each one unlocks.** [Randomizer logic needs clear item-to-gate rules. S10, S11]
8. **I8. Avoid soft-locks.** [One-way paths, irreversible states and lost items can strand a player. S12, S13]
9. **I9. Allow intended sequence breaks only through skill, never required.** [Optional skips reward mastery without breaking logic. S2, S11]
10. **I10. Inside a dungeon, the critical path may require only that dungeon's own item, plus keys (C1).** Entering or reaching the dungeon can require other items, as logic decides. [Level design C1]
11. **I11. Use dungeon items in other dungeons only for optional content (C2).** Overworld items are exempt for now. [Keeps shuffled runs fair and rewards returning later. Level design C2]

## Item build checklist

Run before calling an item done. Each item names the rules it checks.

- [ ] The item has more than one use, across traversal, puzzle, or combat. (I1, I2)
- [ ] Its targets are visually distinct, and the obstacle it solves is shown before the item is found. (I3, I5)
- [ ] It is distinct from every other item in the set. (I6)
- [ ] Any combination with another item is optional, never required. (I4)
- [ ] If it is a dungeon item, the critical path inside its dungeon may require only this item, plus keys. Entering or reaching the dungeon can require other items, as logic decides. Walk the critical path from the dungeon entrance with the player's current items. (C1, I10)
- [ ] If it is a dungeon item, every use of this item in another dungeon opens only optional content. Overworld items are exempt from C2, with no limit on what they can gate for now. (C2, I11)
- [ ] It cannot strand the player: no one-way travel without a way back, no irreversible state, no lost companion. (I8)
- [ ] Any sequence break it enables is skill-based and never required. (I9)
- [ ] If it is a risk-reward relic or economy item, it is marked as never a logic key. (I7)
- [ ] Its logic notes list what it unlocks and whether it is a logic key. (I7)
- [ ] It is an item-table entry in `items/`, and gates check the entry, never the item name. (Repo conventions)
- [ ] The game runs in Godot 4.6 with no errors, and the item can be picked up, equipped, and used.

## Repo conventions

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Checked against `main` at `413fd87`.

- **Items as data.** Per `AGENTS.md`, every key item is an `ItemData` resource in `items/` (`item_data.gd`), with name, what it enables, and dependency notes. Seed-zero location lives on the check in `placements/vanilla.tres`. Never hardcode "if player has X" in room scripts; gate through the item table. Existing entries: `items/hammer.tres`, `items/bow.tres`, `items/boss_key.tres`, `items/emberseed.tres`, `items/vine_whip.tres`, `items/small_key.tres`, `items/dungeon_map.tres`, `items/wayfinder.tres`, `items/d2_small_key.tres`, `items/d2_dungeon_map.tres`, `items/d2_wayfinder.tres`, `items/d2_boss_key.tres`, `items/galeleaf_fan.tres`, `items/d3_small_key.tres`, `items/d3_dungeon_map.tres`, `items/d3_wayfinder.tres`, `items/d3_boss_key.tres`, `items/heart_container.tres`, `items/heart_drop.tres`, `items/currency_shard.tres`.
- **Item table fields.** `item_data.gd` supports melee swings (`melee_swing`) and ranged projectiles (`ranged`, `projectile_speed`, `projectile_texture`), plus `icon` and `use_sound`. New mechanics such as swimming, gliding, or companions need new fields or scripts.
- **Using items.** The `use_item` input action uses whatever is in the player's single item slot (`player.gd`, `item_slot`). Collected items are cycled with the swap controls and equipped from the pause menu.
- **Collected state.** `game.gd` tracks `collected_paths` and the equipped item, and compares items by resource path. `Game.has_item()` is true if the item is equipped or collected.
- **Doors.** `door.gd` (`door.tscn`) stays blocked until its `required_item` entry has been collected.
- **Switches.** `switch.gd` (`switch.tscn`) is smashed only by its `required_item`.
- **Chests.** `chest.gd` (`chest.tscn`) looks up its contents by `chest_id` through `Game.placed_item()` and equips that item-table entry.
- **Pickups.** `pickup.gd` adds an entry to the collected set without replacing the equipped slot.
- **Boss.** `boss.gd` is the old sandbox boss; it takes damage only from its `vulnerable_to` item. The built bosses are `briarheart.gd` (Dungeon 1), `boughmother.gd` (Dungeon 2), and `stormcrown_roc.gd` (Dungeon 3), which use their own damage rules tied to the dungeon's own item.
- **Design doc.** `DESIGN.md` holds the item table and asks that late-game items list retroactive unlocks of earlier dungeons.
- **Naming.** No franchise or trademarked names in any file name.

## Wildroot item set

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

- **Theme:** natural and elemental. Plants, fire, wind, water, beasts, and spirits. Items are grown or found in nature.
- **Travel:** glide, raft, mount, waystone, and swimming.
- **Count:** 16 items, 10 dungeon items and 6 overworld items.
- **Dungeon order:** assumed seed-zero order, Dungeon 1 to Dungeon 10. Each dungeon item is that dungeon's required item (C1).

### Balance

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

| Group | Count |
| --- | --- |
| Movement | 4 |
| Range | 3 |
| Defense | 1 |
| State | 1 |
| Transformation | 2 |
| Summon, Companion | 1 |
| Perception | 2 |
| Resource, Risk-reward | 1 |
| Travel-tagged (counted separately) | 5 |

Movement includes Vine Whip, Tide Pearl, Leaf Glider, and Mossback Mount. Transformation counts Burrow Form and Wildspeak Mask. Perception counts Mosslight Spores and Wildspeak Mask.

### Dungeon items

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

| Item | Dungeon | Category | What it does | Teaching | C2 hooks | Combat use | Randomizer logic |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Emberseed | Dungeon 1 | Range | Fires a seed of flame in a straight line that lights braziers, burns vines and thaws ice. | An unlit brazier in view; then a vine curtain; then ice. | Burns vines and melts ice in optional rooms of other dungeons. | Burns foes. | Logic key. Teach the straight shot and its range on the first use. |
| Vine Whip | Dungeon 2 | Movement | Swings from branches and posts, pulls items, and lashes enemies. | One post over a short gap; then a chain of posts. | Swings to optional ledges in other dungeons. | Mid-range lash; pulls shields away. | Logic key. Check swing arcs cannot drop the player into pits. |
| Galeleaf Fan | Dungeon 3 | Range | Blows wind to spin wheels, clear fog, push objects, and deflect projectiles. | A wheel in view; then fog; then a light block. | Spins wheels and clears fog over optional caches. | Pushes enemies and reflects light shots. | Logic key. Wind direction should be visible. |
| Tide Pearl | Dungeon 4 | Movement, travel | Lets the player swim and dive in deep water. | A shallow pool leading to a short underwater passage. | Dives to optional underwater rooms in other dungeons. | None. | Logic key and travel option. Every dive needs a way back (I8). |
| Barkhide Shell | Dungeon 5 | Defense | Raises a bark shield that blocks attacks, reflects seeds, and braces against gusts and currents. | A slow seed-shooting plant; then a windy ledge. | Braces through gusts to reach optional ledges. | Core defense. | Logic key. Blocking should never be the only answer to a required hazard without a readable cue. |
| Frostbloom Lantern | Dungeon 6 | State | Freezes water into ice platforms, snuffs flame jets, and freezes enemies. | A small pool; then a flame jet. | Freezes waterfalls and pools for optional routes. | Briefly freezes enemies. | Logic key. Ice melts on a timer long enough to cross. |
| Thornbloom Bow | Dungeon 7 | Range | Fires thorn arrows that lodge in wood, pin switches, and can be lit by fire to make flaming arrows. | A wooden target across a gap; then a combination with fire. | Hits wooden switches in optional rooms. | Ranged damage. | Logic key. Unlimited arrows, so no ammo soft-lock. Fire combo is optional (I4). |
| Burrow Form | Dungeon 8 | Transformation | Turns the player into a burrowing creature that passes under walls and through soft soil. | A gap under a root wall. | Digs into optional buried rooms. | Safe from ground attacks while burrowed. | Logic key. Always able to surface; mark diggable soil clearly. |
| Beastcall Whistle | Dungeon 9 | Summon, Companion | Calls a small beast companion that fetches items, presses far switches and distracts enemies. | A switch across a fence the companion can pass. | Fetches optional items from unreachable ledges. | Distracts and nips foes. | Logic key. Companion returns when called, so it cannot be lost (I8). |
| Mosslight Spores | Dungeon 10 | Perception | Releases glowing spores that light dark caves and reveal hidden paths, tracks and invisible foes. | A dark room with a faint glow ahead. | Reveals hidden optional paths in other dungeons. | Reveals invisible foes. | Logic key for dark rooms. Dark rooms remain survivable without it. |

### Overworld items

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

| Item | Where | Category | What it does | Teaching | C2 hooks | Combat use | Randomizer logic |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Leaf Glider | Overworld | Movement, travel | Glides from heights across gaps and to lower areas. | A cliff above a safe meadow. | Reaches optional high ledges. | None. | Travel option. One-way glides; check landings. |
| River Raft | Overworld | Travel | Rides rivers and lakes between docks. | A dock beside the start. | Reaches island optional areas. | None. | Travel option. Keep docks connected both ways. |
| Mossback Mount | Overworld | Movement, travel | A mount that runs faster, crosses shallow bogs, and charges through foes. | A short open field. | Crosses bogs to optional areas. | Charge attack. | Travel convenience. Not a logic key unless a bog is the only route. |
| Waystone Chime | Overworld | Travel | Warps between activated waystones. | Two waystones close together. | Returns to optional areas quickly. | None. | Fast travel. Whether it's required is decided by logic. |
| Heartseed Relic | Overworld | Resource, Risk-reward | Trades a permanent heart pip for a powerful bloom burst that clears a room. | A relic beside a healing spring. | Clears optional guarded caches quickly. | Screen-clearing burst. | Never a logic key. The trade is optional and must not drop health below survival. |
| Wildspeak Mask | Overworld | Perception, Transformation | Lets the player understand and calm wild creatures, opening creature-guarded optional paths. | A shy creature blocking a side path. | Calms guardians of optional caches. | Avoids fights. | Logic key. No limit is placed on what it can gate for now (Decided by Bryce, Dec 30, 2026). |

## Cross-dungeon C2 hook matrix

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Every hook is optional content (C2). Per [DUNGEON_RULES.md](DUNGEON_RULES.md) (`DR12`, Dec 30, 2026), this table is a **catalog**, not a per-dungeon checklist: each dungeon should use only **2–3 C2 hooks** from this matrix, placed in existing hub or critical-path rooms where possible (**superseded (Dec 30, 2026):** unbounded C2 hook growth under `R13`).

| Item | Optional content opened elsewhere | Combat use |
| --- | --- | --- |
| Emberseed | Burns vines and melts ice in optional rooms | Burns foes |
| Vine Whip | Swings to optional ledges | Lash; pulls shields |
| Galeleaf Fan | Spins wheels, clears fog over caches | Pushes enemies; reflects light shots |
| Tide Pearl | Dives to optional underwater rooms | None |
| Barkhide Shell | Braces through gusts to optional ledges | Core defense |
| Frostbloom Lantern | Freezes waterfalls for optional routes | Freezes enemies |
| Thornbloom Bow | Hits wooden switches in optional rooms | Ranged damage |
| Burrow Form | Digs into optional buried rooms | Safe while burrowed |
| Beastcall Whistle | Fetches optional items from unreachable ledges | Distracts foes |
| Mosslight Spores | Reveals hidden optional paths | Reveals invisible foes |
| Leaf Glider | Reaches optional high ledges | None |
| River Raft | Reaches island optional areas | None |
| Mossback Mount | Crosses bogs to optional areas | Charge attack |
| Waystone Chime | Returns to optional areas quickly | None |
| Heartseed Relic | Clears optional guarded caches quickly | Screen-clearing burst |
| Wildspeak Mask | Calms guardians of optional caches | Avoids fights |

## Sources

Research came from transcripts and written sources; no video was watched.

- S1. The Secret of a platformer's jump (and other Versatile Verbs) (GMTK). https://www.youtube.com/watch?v=7daTGyVZ60I
- S2. The World Design of a metroidvania, Boss Keys (GMTK). https://www.youtube.com/watch?v=7ITtPPE-pXE
- S3. The Foundation of Metroidvania Design (Josh Bycer, Game Developer). https://www.gamedeveloper.com/design/the-foundation-of-metroidvania-design
- S4. Why You (Probably) Didn't Get Lost in a guided metroidvania (GMTK). https://www.youtube.com/watch?v=5pop-cc9kmY
- S5. The Metroidvania Recipe (Leila Hann, Sufficient Velocity). https://forums.sufficientvelocity.com/threads/the-metroidvania-recipe-or-how-to-design-an-ability-based-exploration-game.29189/
- S6. Boss Keys, episode on metroidvania world design (GMTK). https://www.youtube.com/watch?v=nn2MXwplMZA
- S7. Boss Keys, episode on the handheld sequel's dungeon design (GMTK). https://www.youtube.com/watch?v=AezAN2RcO8Y
- S8. Every game designer should understand Orthogonal Design (Steve Lee). https://www.youtube.com/watch?v=hW5s5Wb5vo4
- S9. Designing levels for abilities the player might not have (Steve Lee). https://www.youtube.com/watch?v=oL36vqpc5Ng
- S10. Planning for Randomizers (Jordan Thayer, SEP). https://sep.com/blog/planning-for-randomizers/
- S11. Lock and Key Dungeons (Boris the Brave). https://www.boristhebrave.com/2021/02/27/lock-and-key-dungeons
- S12. About a metroidvania map randomizer. https://maprando.com/about
- S13. Common Softlocks And Crashes (randomizer wiki). https://wiki.ootrandomizer.com/index.php?title=Common_Softlocks_And_Crashes
- S14. Logic Reference (randomizer tracker wiki). https://github-wiki-see.page/m/hutchch/ALTTPR-Tracker/wiki/Logic-Reference
- S15. What Happens When You Randomize a classic adventure game (Kotaku). https://kotaku.com/what-happens-when-you-randomize-the-legend-of-zelda-1758777271
