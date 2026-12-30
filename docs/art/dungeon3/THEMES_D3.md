# Dungeon 3 Theme Samples

Purpose: visual theme samples for Dungeon 3, and the chosen direction. Design only; no game code or existing art is changed. Dungeon 3 shows one mock room in three different takes (A, B, C), each with a palette, plus a combined comparison image. Dungeon 3 has no name yet, because Bryce deferred names for Dungeons 3 to 10 (Dec 27, 2026).

The samples are top-down pixel art drawn on the game's own grid: 320x180, 16x16 tiles. Each take is saved at native size and as a 4x nearest-neighbor preview. They are mood and direction references, not final in-game sprites. The chosen directions for the earlier dungeons are in [THEMES.md](../THEMES.md): take C for Dungeon 1 (Ember Crypt) and take B for Dungeon 2 (Hanging Canopy).

## Shared content of each sample

Every take shows the same mock room, so the three palettes and materials can be compared directly:

- a stone or timber floor, walls on every side, and an arched north door;
- two columns or posts;
- a wind wheel on a post (a Galeleaf Fan target), a banner pole with two streaming pennants that show the wind direction, a chest, a light stone block, a floor plate, and a small fog bank;
- gust streaks across the floor;
- a Rootbound Husk, the Dungeon 3 and later heavy enemy, as the enemy silhouette;
- the Sand and Teal hero ([../hero/sprite/hero_sheet.png](../hero/sprite/hero_sheet.png), idle down) for scale.

The layout follows the Dungeon 3 spec ([../../DUNGEON_3.md](../../DUNGEON_3.md)): a wind-scoured highland sanctuary built around old wind engines, with wind wheels, fog banks, sails and banners, and light blocks.

## Chosen direction

Bryce picked **take A, Sunbleached Sky Shrine**, for Dungeon 3 on Dec 29, 2026. Takes B and C are rejected alternatives, kept here for reference.

| Dungeon | Pick | Samples |
| --- | --- | --- |
| Dungeon 3 (unnamed) | Take A: Sunbleached Sky Shrine | [take_a.png](take_a.png), [take_a_4x.png](take_a_4x.png) |

## Comparison

![Dungeon 3 style takes A, B and C side by side](styles_compare.png)

## Takes

| Take | Native (320x180) | Preview (4x) | Description |
| --- | --- | --- | --- |
| A (chosen) | [take_a.png](take_a.png) | ![Dungeon 3 take A preview](take_a_4x.png) | **Sunbleached Sky Shrine.** A bright, open highland shrine of pale limestone flagstones and ashlar walls, with a carved spiral frieze, fluted columns, and wind-blown sand drifts in the corners. Sky-blue wheel blades and pennants, brass fittings, and terracotta banners. Airy and sunlit. |
| B (not chosen) | [take_b.png](take_b.png) | ![Dungeon 3 take B preview](take_b_4x.png) | **Stormspire Observatory.** A dark night-time tower of indigo and violet stone, with a star-chart ring inlaid in the floor, small star glints along the walls, and cyan wind streaks. Silver-blue wheel blades, a gold-trimmed chest, and storm-yellow and cyan pennants. Moody and stormy. |
| C (not chosen) | [take_c.png](take_c.png) | ![Dungeon 3 take C preview](take_c_4x.png) | **Verdigris Windmill Terrace.** A warm working windmill of honey-brown plank floors and timber walls, banded with oxidized copper (verdigris) trim and copper-bound posts. Copper wheel blades and fittings, and red and teal pennants. Warm, crafted, and weathered. |

## Palettes

Each palette has 24 colors. Outline and void, floor, wall, sky and wind accents, metal fittings, cloth, and the enemy.

### Take A: Sunbleached Sky Shrine

| Role | Colors |
| --- | --- |
| Outline, void | `#2e2a24`, `#16130f` |
| Floor | `#8a8272`, `#b0a792`, `#d0c7b0`, `#eae2cc`, `#fcf8ec` |
| Wall | `#6a6254`, `#968c78`, `#c0b69e`, `#e4dcc6` |
| Sky blue (wheel, wind) | `#2c5c88`, `#4c84b2`, `#84b4d6`, `#cfe6f4` |
| Brass | `#86601c`, `#c49636`, `#f0cc6a` |
| Terracotta cloth | `#8a382a`, `#c0583e`, `#e8906a` |
| Enemy (Rootbound Husk) | `#4a3a24`, `#6e5636`, `#96784c` |

### Take B: Stormspire Observatory

| Role | Colors |
| --- | --- |
| Outline, void | `#06050d`, `#020207` |
| Floor | `#1a1830`, `#282646`, `#38365e`, `#4c4a78`, `#64619a` |
| Wall | `#121026`, `#221f42`, `#322e5a`, `#484476` |
| Cyan wind | `#1d4c74`, `#2d7cac`, `#5abee4`, `#b8f0ff` |
| Silver and gold trim | `#4a4e66`, `#9a90b8`, `#e0c878` |
| Storm-yellow cloth | `#866810`, `#d6ae1e`, `#fff08a` |
| Enemy (Rootbound Husk) | `#3a2c20`, `#6a5238`, `#94744e` |

### Take C: Verdigris Windmill Terrace

| Role | Colors |
| --- | --- |
| Outline, void | `#18120e`, `#0a0806` |
| Floor | `#6a462c`, `#90643c`, `#b4844c`, `#d2a464`, `#eac68c` |
| Wall | `#563624`, `#7a5034`, `#a06e46`, `#c69064` |
| Verdigris copper | `#1c4842`, `#2c6a5e`, `#4c9682`, `#84c2ac` |
| Copper fittings | `#643622`, `#a25c38`, `#d68c5c` |
| Red cloth | `#76222e`, `#ac383e`, `#de6e68` |
| Enemy (Rootbound Husk) | `#2e2418`, `#4a3a26`, `#6a5436` |

## Distinct from Dungeon 1 and Dungeon 2

- **Dungeon 1, Ember Crypt (take C):** cold blue-grey stone, brown brambles, and ember orange firelight in a closed crypt.
- **Dungeon 2, Hanging Canopy (take B):** warm bark and plank browns, moss and leaf greens, and deep gaps, in a shaded forest ruin.
- **Dungeon 3 takes** share a wind motif (wheels, pennants, gust streaks, fog) and each uses a palette neither earlier dungeon uses: pale limestone with sky blue (A), indigo night with cyan (B), and honey wood with verdigris copper (C). Take C uses warm wood like Dungeon 2, but its plank floors are lighter and more golden, and the verdigris copper bands separate it from the canopy's moss greens.

## Notes

- The samples show direction, not final sprites. With take A chosen, an art bible like [../dungeon2/ART_DIRECTION.md](../dungeon2/ART_DIRECTION.md) and starter assets can be drawn to it.
- Rootbound Husk is a proposed name from the enemy roster draft.
- The take names describe the look only. They are not proposed dungeon names.
