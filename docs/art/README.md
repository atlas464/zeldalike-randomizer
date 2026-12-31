# Art guide

Start here for any visual work. This file says what each art file is for and how to apply it to the game.

## What's here

| Path | Purpose |
| --- | --- |
| [THEMES.md](THEMES.md) | The chosen visual direction: take C for Dungeon 1 (Ember Crypt) and take B for Dungeon 2 (Hanging Canopy), with the sample images. |
| [dungeon3/THEMES_D3.md](dungeon3/THEMES_D3.md) | Dungeon 3 visual style samples. The chosen direction is take A (Sunbleached Sky Shrine), picked by Bryce on Dec 29, 2026. The Dungeon 3 layout map is [dungeon3_map.png](dungeon3_map.png), and the spec is [../DUNGEON_3.md](../DUNGEON_3.md). |
| [dungeon1/ART_DIRECTION.md](dungeon1/ART_DIRECTION.md) | Ember Crypt style rules: palette, lighting, tile and prop language, enemy look. Follow it when making or changing any Dungeon 1 art. |
| [dungeon2/ART_DIRECTION.md](dungeon2/ART_DIRECTION.md) | Hanging Canopy style rules. Follow it when making or changing any Dungeon 2 art. |
| [dungeon3/ART_DIRECTION.md](dungeon3/ART_DIRECTION.md) | Sunbleached Sky Shrine style rules: palette, lighting, tile and prop language, enemy look. Follow it when making or changing any Dungeon 3 art. |
| [../../art/dungeon1/README.md](../../art/dungeon1/README.md) | Ember Crypt starter assets: tileset, props, palette and idle enemy, mini-boss and boss sprites, with Godot 4.6 import steps and a map of every tile. |
| [../../art/dungeon2/README.md](../../art/dungeon2/README.md) | Hanging Canopy starter assets, laid out the same way. |
| [../../art/dungeon3/README.md](../../art/dungeon3/README.md) | Sunbleached Sky Shrine starter assets, laid out the same way, plus idle sprites for the Gustwing, Rootbound Husk, Vane Sentinel and Stormcrown Roc. |
| [hero/concept/hero_base_cel_vigil.jpg](hero/concept/hero_base_cel_vigil.jpg) | **Current hero concept** (`docs/art/hero/concept/hero_base_cel_vigil.jpg`). **Decided by Bryce, Dec 30, 2026.** The only visual reference for the hero; see [../CHARACTERS.md](../CHARACTERS.md). |
| [hero/sprite/SPRITES.md](hero/sprite/SPRITES.md) | Old placeholder hero sprite sheet (superseded design, still loaded by the game until it is redrawn from [hero/concept/hero_base_cel_vigil.jpg](hero/concept/hero_base_cel_vigil.jpg)): every animation with its row, frame count, fps, loop and mirroring. Not a design reference. |
| [hero/sprite/SPRITE_RESEARCH.md](hero/sprite/SPRITE_RESEARCH.md) | Background research on sprite-sheet conventions. Reference only. |

## Shared specs

- **Art standard: native 1920x1080 detailed pixel art. Decided by Bryce, Dec 30, 2026.** Tiles are 96x96 and a screen shows about 20 x 11.25 tiles. The hero is about 120 px tall, seen from a classic top-down angle. All new art is drawn at this size. The reference scene is in the 1080p comparison drafts.
- Hero frame size is set when the hero is redrawn from the concept. On this branch the v2 hero sheet (`art/hero_v2/`) is wired at 1:1 in 1920x1080 rooms. Existing 16x16 tiles and placeholder sprites stay in the repo and display at 6x.
- Import pixel art with filtering off (Nearest) and no mipmaps.
- Keep the palette files as the source of truth for colors. New art should use only those colors unless the art direction doc allows an exception.
- Filenames describe function or mood, never franchise names (see Naming Conventions in AGENTS.md).

## Applying the art to the game

Do these as separate, reviewable steps. Check each one in the running game before moving on.

1. **Dungeon 1 rooms.** Follow `art/dungeon1/README.md` to build a Godot TileSet from `ember_crypt_tileset.png`, then replace the placeholder floor and wall art (`art/dungeon_floor.png`, `art/wall_brick.png` and similar) in the Dungeon 1 rooms under `rooms/`. Place props from `ember_crypt_props.png` following `docs/art/dungeon1/ART_DIRECTION.md`. Do not change collision, room layout, gates or checks.
2. **Dungeon 1 enemies.** Swap the enemy and boss placeholder sprites for the idle sprites in `art/dungeon1/`. Only idle frames exist so far; keep the current animation names, and reuse the idle frames until walk and attack frames are drawn.
3. **Dungeon 2.** Do the same with `art/dungeon2/` in the existing Dungeon 2 rooms under `rooms/` (`d2_*.tscn`); Dungeon 2 is built in code. The specs live in `docs/DUNGEON_2.md`.
4. **Dungeon 3.** Do the same with `art/dungeon3/` in the existing Dungeon 3 rooms under `rooms/` (`d3_*.tscn`); Dungeon 3 is built in code. The specs live in `docs/DUNGEON_3.md`.
5. **Hero.** The current hero sheet is superseded; redraw it from [hero/concept/hero_base_cel_vigil.jpg](hero/concept/hero_base_cel_vigil.jpg) before using it. Build a new SpriteFrames resource from `docs/art/hero/sprite/hero_sheet.png` and `hero_frames.json`. Animation names follow the existing `<animation>_<direction>` pattern used by `player.gd`. The sheet draws the sword inside the hero frames, while the game currently draws sword swings separately (`art/sword_slash.png`). Pick one approach so the sword doesn't appear twice, and ask Bryce if unsure.
6. **Skins (later).** `hero_sheet_indexed.png` and `hero_palette.json` store colors by palette group, so cosmetic skins can be palette swaps. Don't build a skin system until it is asked for.

All of this is draft art. If something reads badly in game, note it rather than redesigning it.
