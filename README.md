See [AGENTS.md](AGENTS.md) for project rules and [DESIGN.md](DESIGN.md) for the design doc.

# zeldalike

A Godot 4 scaffold for a top-down, 2D action-adventure game. It is a **combat sandbox**: a Link-like hero you can walk around a test arena, swing a sword, and use to defeat one slime enemy. There are no dungeons, real items, or UI yet. The art is generated placeholder pixel art (see `tools/gen_sprites.py`).

## Open and run

1. Install [Godot 4.6+](https://godotengine.org/download) (standard build, not .NET).
2. Open Godot, click **Import**, and select `project.godot` in this folder.
3. Press **F5** (Play). `main.tscn` is the main scene. You can walk around immediately.

The project is set up for pixel art: a 320x180 viewport, shown in a 1280x720 window with integer scaling, and nearest-neighbor texture filtering.

## Input map

Godot has no standalone `input_map.tres`. The Input Map is stored in the `[input]` section of `project.godot`, so that is where it is defined. You can also edit it in the editor under **Project > Project Settings > Input Map**.

| Action | Keyboard | Gamepad |
| --- | --- | --- |
| `move_up` | W, Up arrow | D-pad up, left stick up |
| `move_down` | S, Down arrow | D-pad down, left stick down |
| `move_left` | A, Left arrow | D-pad left, left stick left |
| `move_right` | D, Right arrow | D-pad right, left stick right |
| `interact` | E, Space | A button (bottom face button) |
| `attack` | J, Z | X button (left face button) |
| `use_item` | F | RB / R1 (right shoulder) |

Keyboard bindings use physical keycodes, so they follow key position on non-QWERTY layouts. `use_item` is on F because E is already `interact`.

## Files

- `project.godot`: project settings, display and stretch setup, Input Map.
- `player.gd`: player controller (`CharacterBody2D`).
- `player.tscn`: player scene.
- `main.tscn`: test arena (the main scene), with one enemy.
- `enemy.gd` / `enemy.tscn`: slime test enemy with 3 health.
- `health_pips.gd`: small health pip row drawn above the enemy.
- `art/`: placeholder pixel art (PNGs, their `.import` files, and `SpriteFrames` `.tres` files).
- `tools/gen_sprites.py`: regenerates everything in `art/` (`python3 tools/gen_sprites.py`, needs Pillow).

## What is implemented

- 8-direction movement with `Input.get_vector()`. Diagonal movement is not faster.
- A state machine (`IDLE`, `WALK`, `ATTACK`) with enter/exit handlers and a `state_changed` signal.
- **Sword.** `attack` swings the sword in the facing direction for 0.2 s (the hero stands still meanwhile). A slash sprite plays and an `Area2D` hitbox is enabled only during the swing. Each hit deals 1 damage, at most once per enemy per swing.
- **Enemy.** A slime with 3 health and three pips above it. A hit flashes it red and knocks it back. At 0 health it blinks, shrinks, and is removed.
- **Item slot.** `player.gd` has one generic `item_slot` (a `Resource`, empty for now) and a `use_item()` function wired to `use_item`. It does nothing yet. Items will come from the item data table, never hardcoded.
- **Animations.** 4-direction idle, walk and attack frames for the hero (`art/player_frames.tres`).
- Collision layers: 1 world, 2 player, 3 enemy, 4 player_hitbox, 5 enemy_hurtbox.
- Facing tracking: `facing` (last non-zero input) and `facing_4` (snapped to up, down, left, or right).
- Wall and obstacle collision in the test arena.

## What is stubbed

- **Interact.** Pressing the action prints a line and emits the `interacted(facing)` signal. There is no interaction logic.
- **Items.** `use_item()` returns immediately while the slot is empty. TODO: run the equipped item's behaviour from the item data table.
- **Enemy AI.** The slime does not move or attack; it is a training dummy.
- **Art.** Placeholder pixel art only, and there is no `config/icon`.
- **Camera.** There is no `Camera2D`. The arena is exactly one screen (320x180).

## What you will customize

- **Walk speed:** the `walk_speed` export on the Player node (default 90 px/s).
- **Bindings:** the Input Map, in the editor or in `project.godot`.
- **Sprites:** edit `tools/gen_sprites.py` and rerun it, or replace the PNGs in `art/` (animation names: `idle_<dir>`, `walk_<dir>`, `attack_<dir>`).
- **Combat tuning:** `sword_damage` and `swing_duration` on the Player, `max_health` and knockback on the Enemy.
- **Collision size:** the `CollisionShape2D` in `player.tscn` is a small 10x6 rectangle at the feet. Resize or move it to match your sprite.
- **Arena:** the floor and walls in `main.tscn` are tiled `TextureRect` nodes. Replace them with a `TileMapLayer` or your own level scenes.
