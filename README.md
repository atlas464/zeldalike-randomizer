See [AGENTS.md](AGENTS.md) for project rules and [DESIGN.md](DESIGN.md) for the design doc.

# zeldalike

> **Placeholder:** the names and design of specific items mentioned in this introduction are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

A Godot 4 top-down, 2D action-adventure game. Play starts on an overworld. Twelve labeled doors sit on a clock face: hour 1 leads into Dungeon 1, Ember Crypt (13 rooms), whose own item is the Emberseed; hour 2 leads into Dungeon 2, Hanging Canopy (16 rooms), whose own item is the Vine Whip; hour 3 leads into Dungeon 3 (18 rooms), whose own item is the Galeleaf Fan; hours 4–12 are closed. `main.tscn` is still the old combat sandbox. The art is generated placeholder pixel art (see `tools/gen_sprites.py`).

## Build status

This is the single source of truth for what is built on `main`. "Rooms built" counts `rooms/dN_*.tscn` on `main`.

| Dungeon | Rooms built | Enemies and bosses built | Art applied | Overworld entrance |
| --- | --- | --- | --- | --- |
| [Dungeon 1: Ember Crypt](docs/DUNGEON_1.md) | 13 | 4 cave bats, 10 beetles; mini-boss: Bramble Stalker; boss: Briarheart | Yes: room and enemy art | Clock hour 1, `Door1` on D4 |
| [Dungeon 2: Hanging Canopy](docs/DUNGEON_2.md) | 16 | 6 Barkguards, 5 Lashvines, 4 beetles, 6 cave bats; mini-boss: Canopy Snapper; boss: Boughmother | Yes: room and enemy art | Clock hour 2, `Door2` on D4 |
| [Dungeon 3](docs/DUNGEON_3.md) | 18 | 9 Gustwings, 4 Rootbound Husks, 4 Barkguards, 4 Lashvines, 3 beetles, 2 cave bats; mini-boss: Vane Sentinel; boss: Stormcrown Roc | Yes: room and enemy art | Clock hour 3, `Door3` on D4 |
| [Dungeon 4](docs/DUNGEON_4.md) | 0 | None on `main` | No: layout spec only | Clock hour 4, `Door4` on D4, closed |
| [Dungeon 5](docs/DUNGEON_5.md) | 0 | None on `main` | No: layout spec only | Clock hour 5, `Door5` on D4, closed |
| [Dungeon 6](docs/DUNGEON_6.md) | 0 | None on `main` | No: layout spec only | Clock hour 6, `Door6` on D4, closed |

Dungeons 1–6 were redesigned on Dec 30, 2026 under [docs/DUNGEON_RULES.md](docs/DUNGEON_RULES.md) (see [docs/DUNGEON_SCOPE_COMPARISON.md](docs/DUNGEON_SCOPE_COMPARISON.md)). Dungeons 1, 2, and 3 on `main` match that redesign.

Other docs should link to this table rather than repeat build status.

## Open and run

1. Install [Godot 4.6+](https://godotengine.org/download) (standard build, not .NET).
2. Open Godot, click **Import**, and select `project.godot` in this folder.
3. Press **F5** (Play). `title_screen.tscn` is the main scene. **Currently built:** Continue, New Game, and Load Game pick one of three save slots. A new run starts on the overworld. Walk into the hour-1 door labeled Dungeon 1 to enter the dungeon.

**Decided by Bryce, Dec 30, 2026.** **Planned (design):** one local save file holds four profiles, switchable from the main menu. Each profile holds its unlocks plus one active or suspended run. Starting a new run ends that profile's current run and keeps the profile's unlocks. The player can delete all progress on a profile or delete the profile. Continue never loads the run where the player quit; it loads at a predetermined spawn point, such as the hero's house or the starting area, plus possibly a few others added during development. Spawn points, including their map states and how one is picked, will be decided as the map is developed. The old per-run save slots are retired. See [docs/CORRUPTION_MECHANICS.md](docs/CORRUPTION_MECHANICS.md).

**Currently built:** three save slots; profiles and the new Continue spawn points are not built yet. Saves live under `user://saves/` as `slot_0.json` … `slot_2.json`. The pause menu can save the current slot or return to the title. Room changes also write the current slot. Each file stores run state plus `seed` and `shuffle_mode` (seed zero, `"fixed"` until the randomizer fills them in), and reserved overworld fields `overworld_screen`, `player_x`, and `player_y` for the multi-screen overworld in `docs/OVERWORLD.md`. Unknown keys are kept in `extras`. Missing or corrupt files are treated as empty or bad slots and never crash the title screen.

**Defaults of the current code that the design docs do not settle:** autosave on every play-scene change plus a manual Save on the pause menu; Continue loads the last slot that was saved or loaded.

Headless save tests live in `tests/test_save.gd` and run with the suite runner from the headless-tests change:

```
godot --headless --path . --script res://tests/run_tests.gd
```

The project is set up for pixel art: a native 1920x1080 viewport with 96x96 tiles, canvas_items stretch, keep aspect, fractional scale, and nearest-neighbor texture filtering. The window opens maximized on a 1080p monitor.

## Tests

Headless tests live in `tests/` and run with a small custom runner (`godot --headless --script`). They cover small-key doors, chests, per-dungeon item tracking, vine curtains, braziers and lit gates, player damage and respawn, the placement table, the Dungeon 1, Dungeon 2, and Dungeon 3 logic validators, saves, debug tools, the overworld dungeon entrances, and a smoke load of every scene in `rooms/` plus `overworld.tscn` and `title_screen.tscn`.

1. Install [Godot 4.6.x](https://godotengine.org/download/archive/) (standard build, not .NET). The CI workflow pins 4.6.3.
2. From the project root, import once so `.godot/` exists:

```
godot --headless --path . --import
```

3. Run the suite:

```
godot --headless --path . --script res://tests/run_tests.gd
```

The process exits `0` when every check passes and `1` when any check fails. GitHub Actions runs the same import and test commands on every push and pull request (`.github/workflows/tests.yml`).

## Input map

Godot has no standalone `input_map.tres`. The Input Map is stored in the `[input]` section of `project.godot`, so that is where it is defined. You can also edit it in the editor under **Project > Project Settings > Input Map**.

| Action | Binding | Gamepad |
| --- | --- | --- |
| `move_up` | W, Up arrow | D-pad up, left stick up |
| `move_down` | S, Down arrow | D-pad down, left stick down |
| `move_left` | A, Left arrow | D-pad left, left stick left |
| `move_right` | D, Right arrow | D-pad right, left stick right |
| `interact` | Space | A button (bottom face button) |
| `attack` | Left mouse button | West face button |
| `use_item` | Right mouse button | East face button |
| `pause` | Escape | Start |
| `item_prev` | Q | Left bumper |
| `item_next` | E | Right bumper |

Keyboard bindings use physical keycodes, so they follow key position on non-QWERTY layouts. `attack` and `use_item` are the mouse buttons. `interact` is Space. Q and E swap the equipped item. On this project's gamepad map the left bumper is button 9 and the right bumper is button 10 (the d-pad is 11–14); buttons 4 and 5 are bound as well.

## Files

- `project.godot`: project settings, display and stretch setup, Input Map.
- `player.gd`: player controller (`CharacterBody2D`).
- `player.tscn`: player scene.
- `overworld.tscn`: the overworld, where a new run starts. Twelve clock-face doors are driven by `overworld_entrances.gd`. `main.tscn` is the old combat sandbox.
- `rooms/`: the 47 dungeon rooms, 13 in Dungeon 1 (`d1_*.tscn`), 16 in Dungeon 2 (`d2_*.tscn`), and 18 in Dungeon 3 (`d3_*.tscn`).
- `item_data.gd` / `items/`: the item data table. `items/` holds 20 entries: `items/hammer.tres`, `items/bow.tres`, `items/boss_key.tres`, `items/emberseed.tres`, `items/vine_whip.tres`, `items/galeleaf_fan.tres`, `items/small_key.tres`, `items/dungeon_map.tres`, `items/wayfinder.tres`, `items/d2_small_key.tres`, `items/d2_dungeon_map.tres`, `items/d2_wayfinder.tres`, `items/d2_boss_key.tres`, `items/d3_small_key.tres`, `items/d3_dungeon_map.tres`, `items/d3_wayfinder.tres`, `items/d3_boss_key.tres`, `items/heart_container.tres`, `items/heart_drop.tres`, `items/currency_shard.tres`.
- `chest.gd` / `chest.tscn`: a chest that gives its item to the player's item slot.
- `enemy.gd` / `enemy.tscn`: slime test enemy with 3 health.
- `health_pips.gd`: small health pip row drawn above the enemy.
- `art/`: placeholder pixel art (PNGs, their `.import` files, and `SpriteFrames` `.tres` files).
- `tools/gen_sprites.py`: regenerates everything in `art/` (`python3 tools/gen_sprites.py`, needs Pillow).

## What is implemented

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

- 8-direction movement with `Input.get_vector()`. Diagonal movement is not faster.
- A state machine (`IDLE`, `WALK`, `ATTACK`) with enter/exit handlers and a `state_changed` signal.
- **Sword.** `attack` swings the sword in the facing direction for 0.2 s (the hero stands still meanwhile). A slash sprite plays and an `Area2D` hitbox is enabled only during the swing. Each hit deals 1 damage, at most once per enemy per swing.
- **Enemy.** A slime with 3 health and three pips above it. A hit flashes it red and knocks it back. At 0 health it blinks, shrinks, and is removed.
- **Item slot.** `player.gd` has one `item_slot`. It starts empty. Facing the test-arena chest and pressing `interact` puts that chest's item (the hammer) into the slot. `use_item` then swings it. The swing uses the item's damage, duration, animation, and texture. The player script does not branch on the item's name.
- **Animations.** 4-direction idle, walk, attack, and hammer frames for the hero (`art/player_frames.tres`). The hammer swing art is `art/hammer_swing.png`.
- Collision layers: 1 world, 2 player, 3 enemy, 4 player_hitbox, 5 enemy_hurtbox.
- Facing tracking: `facing` (last non-zero input) and `facing_4` (snapped to up, down, left, or right).
- Wall and obstacle collision in the test arena.

## What is stubbed

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

- **Interact.** Pressing the action checks a short ray in the facing direction and calls `interact` on whatever it hits (the chest). It also emits `interacted(facing)`.
- **Items.** `use_item()` does nothing while the slot is empty. A melee item, such as the hammer, runs the sword's swing pattern from the item's own data. The bow fires an arrow, the Emberseed fires a fire seed, and the Vine Whip swings, pulls, and lashes. Other items play a use sound and emit `item_used`.
- **Enemy AI.** The slime does not move or attack; it is a training dummy.
- **Art.** Placeholder pixel art only, and there is no `config/icon`.
- **Camera.** There is no `Camera2D`. The arena is exactly one screen (1920x1080).

## What you will customize

- **Walk speed:** the `walk_speed` export on the Player node (default 540 px/s).
- **Bindings:** the Input Map, in the editor or in `project.godot`.
- **Sprites:** edit `tools/gen_sprites.py` and rerun it, or replace the PNGs in `art/` (animation names: `idle_<dir>`, `walk_<dir>`, `attack_<dir>`, `hammer_<dir>`).
- **Combat tuning:** `sword_damage` and `swing_duration` on the Player, `max_health` and knockback on the Enemy.
- **Collision size:** the `CollisionShape2D` in `player.tscn` is an 84x48 rectangle at the feet. Resize or move it to match your sprite.
- **Arena:** the floor and walls in `main.tscn` are tiled `TextureRect` nodes. Replace them with a `TileMapLayer` or your own level scenes.
