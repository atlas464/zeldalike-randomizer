# Audio

All sounds and music in this folder were generated procedurally from code (synthesis only, no samples or recordings). The music is original and is not based on any existing melodies. The assets are project-owned and released as CC0.

## Sound effects (`sfx/`)

Ogg Vorbis, 44.1 kHz mono, peaks around -1 dBFS, trimmed, with short fades at each end. Filtered noise, pulse waves, pitch sweeps and light bit reduction give them a retro 16-bit character.

| File | Use | Length |
|---|---|---|
| sfx_swing_light.ogg | Light weapon swing | 0.20 s |
| sfx_swing_heavy.ogg | Heavy weapon swing | 0.35 s |
| sfx_hit_light.ogg | Light hit or impact | 0.10 s |
| sfx_hit_heavy.ogg | Heavy hit or impact | 0.32 s |
| sfx_footstep_grass_01.ogg / _02 | Footstep on grass (2 variants) | 0.08 s |
| sfx_footstep_stone_01.ogg / _02 | Footstep on stone (2 variants) | 0.04 s |
| sfx_interact.ogg | Talk, open or interact | 0.14 s |
| sfx_use_item.ogg | Use the equipped item | 0.35 s |
| sfx_item_pickup.ogg | Pick up an item | 0.63 s |
| sfx_enemy_death.ogg | Enemy defeated | 0.64 s |
| sfx_ui_select.ogg | Move the menu cursor | 0.04 s |
| sfx_ui_confirm.ogg | Confirm in a menu | 0.34 s |
| sfx_ui_cancel.ogg | Cancel or back in a menu | 0.16 s |

## Music (`music/`)

Ogg Vorbis, 44.1 kHz stereo, around quality 6. Dark, atmospheric 16-bit style: drones, pads, sparse melodies and echo.

Every track is a seamless loop. Its length is an exact number of bars, and the echo and reverb tails are wrapped from the end back onto the start. Each `.import` file has `loop=true` and `loop_offset=0`, so the tracks loop from the very start.

| File | Use | Tempo / meter | Key / mode | Loop |
|---|---|---|---|---|
| music_overworld_dark.ogg | Overworld exploration | 84 BPM, 4/4 | D Dorian | 24 bars, 68.57 s |
| music_dungeon.ogg | Dungeon | 64 BPM, 4/4 | E Phrygian | 18 bars, 67.50 s |
| music_boss.ogg | Boss fight | 140 BPM, 4/4 | F harmonic minor | 40 bars, 68.57 s |
| music_tension.ogg | Tension and stealth | 100 BPM, 4/4 | B, chromatic clusters | 32 bars, 76.80 s |
| music_safe_area.ogg | Calm, safe area | 76 BPM, 4/4 | F Lydian / D minor | 24 bars, 75.79 s |
| music_title.ogg | Title and menu | 60 BPM, 4/4 | G harmonic minor | 20 bars, 80.00 s |
