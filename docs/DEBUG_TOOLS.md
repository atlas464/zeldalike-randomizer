# Debug tools

Dev-only helpers so a run can be warped, stocked, and cheated without playing the critical path. They are not part of a shipped release.

## Debug flag

`DebugFlags.enabled()` decides whether any of these tools run.

- **Debug builds** (the editor, and `godot --path .`): on by default.
- **Release exports**: off. The menu never opens, warps and grants do nothing, and the F3 panel stays closed.
- **Force on in a release export:** pass `--debug-tools` after `--`, or set the environment variable `ZELDALIKE_DEBUG=1`.

```
godot --path . -- --debug-tools
```

Headless tests can force the flag with `DebugFlags.set_override(false)` and restore it with `DebugFlags.clear_override()`.

## Open the menu

| Input | Action |
| --- | --- |
| F1 or backtick (`) | Toggle the debug menu |
| Controller: hold LB and RB, press Start | Toggle the debug menu |
| F3 | Existing fight-tuning panel (also gated by the debug flag) |

The menu uses the pixel font and the HUD palette (U1). Keyboard and controller both work (U2): arrows or d-pad move, Q/E or bumpers change tab, Space or A confirms, left/right adjust a value, Escape or Start closes.

## Tabs

**WARP.** Lists every `rooms/*.tscn` scene plus the overworld, grouped by `dungeon_id`. Overworld scenes (`overworld.tscn`, `overworld/*.tscn`, and root `overworld*.tscn`) sit in their own group. New Dungeon 3 rooms and new overworld screens appear automatically. Left/right picks an arrival `From*` marker. Confirm warps through `change_scene_to_file` after setting `Game.arrival_marker`, the same path a doorway uses, so music, `dungeon_id`, HUD, and room state stay correct.

**ITEMS.** Every entry in `items/*.tres`, labeled with the item table `item_name`. Confirm toggles ownership through `Game.collect_item()` or the matching revoke. Small-key rows add or remove keys with left/right. Below that, per-dungeon small keys, Dungeon Map, Wayfinder, and Boss Key, then max hearts, refill health, and currency. Nothing branches on a hardcoded item name.

**FLAGS.** `switch_smashed`, the Canopy Switch (`d2_canopy_switch`), and every `flag_id` found on discovered scenes. Confirm toggles the Game field and reloads the current room so vines, bridges, and switches catch up.

**TOOLS.** Invincibility, noclip (walk through world collision), one-hit-kill sword, and a reveal-all-checks overlay. The overlay draws each chest's check id and the item from `Game.placed_item()`.

## Code

- `debug_flags.gd`: the flag.
- `debug_catalog.gd`: room, item, dungeon, and flag discovery, plus warp and grant helpers.
- `debug_tools.gd` / `debug_tools.tscn`: autoload menu.
- Existing `debug_mode.gd` (F3) uses the same flag.
