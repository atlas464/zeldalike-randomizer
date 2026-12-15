See [AGENTS.md](AGENTS.md) for project rules and [DESIGN.md](DESIGN.md) for the design doc.

# zeldalike

A Godot 4 scaffold for a top-down, 2D action-adventure game. This commit set is **controls only**: a player you can walk around a test arena. There are no dungeons, items, enemies, or UI yet, and no art (everything is a placeholder color).

## Open and run

1. Install [Godot 4.3+](https://godotengine.org/download) (standard build, not .NET).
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

Keyboard bindings use physical keycodes, so they follow key position on non-QWERTY layouts.

## Files

- `project.godot`: project settings, display and stretch setup, Input Map.
- `player.gd`: player controller (`CharacterBody2D`).
- `player.tscn`: player scene.
- `main.tscn`: test arena (the main scene).

## What is implemented

- 8-direction movement with `Input.get_vector()`. Diagonal movement is not faster.
- A two-state machine (`IDLE`, `WALK`) with enter/exit handlers and a `state_changed` signal.
- Facing tracking: `facing` (last non-zero input) and `facing_4` (snapped to up, down, left, or right).
- Wall and obstacle collision in the test arena.

## What is stubbed

- **Animations.** `player.gd` calls `AnimatedSprite2D.play()` with `idle_<dir>` or `walk_<dir>` (`up`, `down`, `left`, `right`) only if that animation exists. The `SpriteFrames` is empty, so nothing plays.
- **Interact.** Pressing the action prints a line and emits the `interacted(facing)` signal. There is no interaction logic.
- **Attack.** Pressing the action prints a line and emits the `attacked(facing)` signal. There is no attack state, hitbox, or animation.
- **Art.** The player is a green 16x16 `ColorRect`. The arena is made of `ColorRect` nodes. There are no art assets, and there is no `config/icon`.
- **Camera.** There is no `Camera2D`. The arena is exactly one screen (320x180).

## What you will customize

- **Walk speed:** the `walk_speed` export on the Player node (default 90 px/s).
- **Bindings:** the Input Map, in the editor or in `project.godot`.
- **Sprites:** add `SpriteFrames` animations (`idle_down`, `walk_left`, and so on) to the `AnimatedSprite2D` in `player.tscn`, then delete or hide the `Placeholder` `ColorRect`.
- **Collision size:** the `CollisionShape2D` in `player.tscn` is a small 10x6 rectangle at the feet. Resize or move it to match your sprite.
- **Arena:** replace the `ColorRect` floor and walls in `main.tscn` with a `TileMap` or your own level scenes.
