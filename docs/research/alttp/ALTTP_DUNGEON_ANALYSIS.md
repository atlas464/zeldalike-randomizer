# A Link to the Past: dungeon structure analysis

Research for Bryce's dungeon-design review (Dec 30, 2026). It compares the original SNES dungeons with our own dungeons and the paused D4 to D6 drafts. No ROM or ROM dump was downloaded. Every number comes from public randomizer logic, public room data and public walkthroughs (sources at the end). The game repo was not modified.

## How things are counted

- **Room = one underworld supertile.** A supertile is the game's own room unit: one room ID on the underworld map, 512x512 px, which is 2x2 SNES screens (32x32 tiles). The camera scrolls inside it. Counts are the distinct supertiles in each dungeon's room list on the ALttPR wiki. Two boss rooms that the lists leave out were added: Skull Woods 0x29 and Ice Palace 0xDE. Both appear in the z3-json-data room files.
- **Our rooms are one screen each** (320x180 viewport, `LEVEL_DESIGN.md`). One ALTTP supertile holds up to 4 screens of area, so a raw room count makes ALTTP look smaller than it is. As a rough upper bound, multiply the supertile count by up to 4. Many supertiles are partly pits, ledges or narrow corridors, so the real factor is lower.
- **Wiki sub-areas** are the finer named parts in the same room lists: ledges, balconies and split halves of one supertile. They are listed for reference only.
- **Checks** are every item location the randomizer logic tracks inside the dungeon. That includes chests, the big chest, pots, enemy and block drops, the boss heart and the dungeon prize (pendant or crystal). Sources are the z3-json-data item lists and Archipelago `worlds/alttp/Regions.py`. The two agree, except that Archipelago leaves out the Sanctuary heart container, which is counted here.
- **Small-key doors** are the small-key locks in z3-json-data. **Big-key doors/locks** are big-key doors plus cell locks. Big chests are not counted as doors.
- **Small keys on the critical path** is the number needed to reach the boss in vanilla, following the StrategyWiki route. It is lower than the total only where a key or door is optional.
- **Critical-path length** is the number of distinct supertiles entered on the vanilla route from the entrance to the boss, counted by me from the walkthrough and the maps. Treat it as ±1.

## Summary table

| # | Dungeon | Supertile rooms | Wiki sub-areas | Floors | Small keys (total / critical) | Big key | Small-key doors | Big-key doors/locks | Checks | Keys per room | Checks per room | Critical-path rooms (distinct) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Hyrule Castle / Sewers | 21 | 29 | castle 1F-2F, B1-B3, sewers | 4 / 4 | 1 | 4 | 1 (Zelda's cell) | 12 | 0.19 | 0.57 | ~17 |
| 2 | Eastern Palace | 12 | 29 | 1F, 2F | 2 / 2 | 1 | 2 | 2 | 9 | 0.17 | 0.75 | ~11 |
| 3 | Desert Palace | 10 | 27 | 1F, 2F, B1 (+outside ledge) | 4 / 4 | 1 | 4 | 1 | 10 | 0.40 | 1.00 | ~10 |
| 4 | Tower of Hera | 6 | 11 | 1F-6F (enter on 2F) | 1 / 1 | 1 | 1 | 1 | 7 | 0.17 | 1.17 | 6 |
| 5 | Castle Tower (Agahnim) | 7 | 18 | 2F-7F | 4 / 4 | 0 | 4 | 0 | 4 | 0.57 | 0.57 | 7 |
| 6 | Palace of Darkness | 14 | 35 | 1F, B1 | 6 / 6 | 1 | 6 | 1 | 15 | 0.43 | 1.07 | ~13 |
| 7 | Swamp Palace | 13 | 42 | 1F, B1, B2 | 6 / 6 | 1 | 6 | 0 (big chest only) | 16 | 0.46 | 1.23 | ~12 |
| 8 | Skull Woods | 9 | 23 | B1, B2 (+forest outside) | 5 / 4 | 1 | 5 | 0 (big chest only) | 11 | 0.56 | 1.22 | ~8 |
| 9 | Thieves' Town | 12 | 30 | 1F, B1, B2 | 3 / 2 | 1 | 3 | 2 (door + cell) | 11 | 0.25 | 0.92 | ~11 |
| 10 | Ice Palace | 21 | 40 | 1F, B1-B7 | 6 / 6 | 1 | 6 | 1 | 13 | 0.29 | 0.62 | ~17 |
| 11 | Misery Mire | 18 | 52 | 1F, B1, B2 | 6 / 5 | 1 | 6 | 3 | 12 | 0.33 | 0.67 | ~15 |
| 12 | Turtle Rock | 17 | 33 | 1F, B1-B3 (+outside ledges) | 6 / 6 | 1 | 6 | 2 | 15 | 0.35 | 0.88 | ~15 |
| 13 | Ganon's Tower | 26 | 69 | B1, 1F-7F | 8 / 8 | 1 | 8 | 2 | 31 | 0.31 | 1.19 | ~24 |

### Check breakdown

| Dungeon | Checks | Big chest holds | Map | Compass | Small keys | Big key | Boss heart | Prize | Other |
|---|---|---|---|---|---|---|---|---|---|
| Hyrule Castle / Sewers | 12 | none | 1 | 0 | 4 | 1 (guard drop) | 1 (Sanctuary) | 0 | Boomerang, Lamp (Zelda's cell), 3 secret-room chests |
| Eastern Palace | 9 | Bow | 1 | 1 | 2 | 1 | 1 | Pendant of Courage | Cannonball chest (100 rupees) |
| Desert Palace | 10 | Power Glove | 1 | 1 | 4 | 1 | 1 | Pendant of Power | none |
| Tower of Hera | 7 | Moon Pearl | 1 | 1 | 1 | 1 | 1 | Pendant of Wisdom | none |
| Castle Tower | 4 | none | 0 | 0 | 4 | 0 | 0 | 0 | none |
| Palace of Darkness | 15 | Hammer | 1 | 1 | 6 | 1 | 1 | Crystal 1 | 3 supply chests |
| Swamp Palace | 16 | Hookshot | 1 | 1 | 6 | 1 | 1 | Crystal 2 | 4 rupee chests |
| Skull Woods | 11 | Fire Rod | 1 | 1 | 5 | 1 | 1 | Crystal 3 | none |
| Thieves' Town | 11 | Titan's Mitt | 1 | 1 | 3 | 1 | 1 | Crystal 4 | 2 supply chests |
| Ice Palace | 13 | Blue Mail | 1 | 1 | 6 | 1 | 1 | Crystal 5 | 1 bomb chest |
| Misery Mire | 12 | Cane of Somaria | 1 | 1 | 6 | 1 | 1 | Crystal 6 | none |
| Turtle Rock | 15 | Mirror Shield | 1 | 1 | 6 | 1 | 1 | Crystal 7 | 3 rupee chests |
| Ganon's Tower | 31 | Red Mail | 1 | 1 | 8 | 1 | 0 | 0 | 19 supply chests (arrows, bombs, rupees) |

## Aggregate stats

| Metric | Median | Range | Mean |
|---|---|---|---|
| Supertile rooms | 13 | 6 (Hera) to 26 (GT) | 14.3 |
| Wiki sub-areas | 30 | 11 to 69 | 33.7 |
| Small keys | 5 | 1 to 8 | 4.7 |
| Small keys on critical path | 4 | 1 to 8 | 4.5 |
| Checks | 12 | 4 (Castle Tower) to 31 (GT) | 12.8 |
| Small keys per supertile room | 0.33 | 0.17 to 0.57 | |
| Checks per supertile room | 0.92 | 0.57 to 1.23 | |
| Supertile rooms per small key | 3.0 | 1.75 to 6 | |

Leaving out Hyrule Castle/Sewers, which is a story sequence, the medians are 12.5 rooms, 5.5 small keys and 11.5 checks.

## Growth curve in game order

| Step | Rooms | Small keys | Checks |
|---|---|---|---|
| HC/Sewers → EP | 21 → 12 | 4 → 2 | 12 → 9 |
| EP → DP | 12 → 10 | 2 → 4 | 9 → 10 |
| DP → Hera | 10 → 6 | 4 → 1 | 10 → 7 |
| Hera → Castle Tower | 6 → 7 | 1 → 4 | 7 → 4 |
| Castle Tower → PoD | 7 → 14 | 4 → 6 | 4 → 15 |
| PoD → Swamp | 14 → 13 | 6 → 6 | 15 → 16 |
| Swamp → Skull Woods | 13 → 9 | 6 → 5 | 16 → 11 |
| Skull Woods → Thieves' Town | 9 → 12 | 5 → 3 | 11 → 11 |
| TT → Ice Palace | 12 → 21 | 3 → 6 | 11 → 13 |
| Ice → Misery Mire | 21 → 18 | 6 → 6 | 13 → 12 |
| Mire → Turtle Rock | 18 → 17 | 6 → 6 | 12 → 15 |
| TR → Ganon's Tower | 17 → 26 | 6 → 8 | 15 → 31 |

**ALTTP does not grow steadily.** Of the 12 steps, rooms shrink 6 times, keys shrink 4 times and checks shrink 5 times.

- **Light World:** the three pendant dungeons get smaller, from 12 to 10 to 6 rooms. Difficulty comes from puzzles and vertical layout, not size. Hera, the hardest of the three, is the smallest dungeon in the game.
- **Dark World:** size jumps at Palace of Darkness (14), then stays around 9 to 14 through Thieves' Town. It jumps again at Ice Palace (21), eases to 17-18, and peaks at Ganon's Tower (26).
- **Keys plateau at 6** for five of the seven Dark World crystal dungeons. The exceptions are Skull Woods (5) and Thieves' Town (3). Only Ganon's Tower goes higher, with 8.
- **Checks plateau around 11 to 16** from Palace of Darkness to Turtle Rock, then jump to 31 in Ganon's Tower, mostly supply chests.

## Per-dungeon notes

Each critical path is the vanilla route in brief. "Own item" means the item in the dungeon's big chest.

### 1. Hyrule Castle / Sewers
- **Path:** first guard's key → south door → boomerang room, where a guard drops a key → locked north door → Ball-and-Chain guard drops the big key → Zelda's cell → back up through B1 and 1F → throne room → secret passage → dark sewers, chest key → locked door → rat key → locked door → Sanctuary.
- **Own item:** none as a dungeon item. The Boomerang and Lamp are found here. The Lamp is early, and it helps in the dark sewers but isn't required.
- **Space reuse:** you go back up through the basement and first floor with Zelda, using an upper-path shortcut in B1. The sewers are a one-way escape.
- **Gimmicks:** dark rooms, chasm catwalks, the escort, a push block, and a choice of two switches at the end. About 5 puzzle types.
- **Entry:** none.
- **Note:** 21 supertiles includes the castle's 1F/2F halls (7) and the Sanctuary (1). The basement and sewers alone are about 13.
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Hyrule_Castle ; ALttPR wiki "Hyrule Castle Escape" (archived).

### 2. Eastern Palace
- **Path:** lobby pot switch → bridge tile → cannonball hall → right wing (map) → left wing (compass) → dark room → pot key → big-key room (clear enemies, step on the tile) → big key → big-key door → big chest (Bow) → dark Eyegore room, Eyegore drops a key → locked door → 2F rooms → Armos Knights.
- **Own item:** Bow, found about halfway through, after the big key. It is needed for the red Eyegores before the boss.
- **Space reuse:** a strong hub. The courtyard is seen from the ledge above before you can reach the big chest, and you cross it again on the lower level. The east and west wings loop back to the courtyard. There are ledges you can drop from.
- **Gimmicks:** hidden floor tiles and pot switches, rolling cannonballs, dark rooms, shutter rooms, Eyegores. About 6 puzzle types.
- **Entry:** none. The Lamp is useful in the dark rooms.
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Eastern_Palace ; https://github.com/vg-json-data/z3-json-data (rooms/dungeons/light/Eastern Palace.json).

### 3. Desert Palace
- **Path:** west wing, bonk the torch for a key → east wing door (locked) → map → compass → big key → back to the lobby → big chest (Power Glove) → leave by the south exit → lift the rocks outside → re-enter the back → tile room pot key → locked door → Beamos hall pot key → locked door → tile room pot key → locked door → light 4 torches → Lanmolas.
- **Own item:** Power Glove, about 50-60% through. It is used outside the dungeon to open the back half.
- **Space reuse:** the lobby is a hub crossed several times. The route leaves the dungeon and comes back through another entrance.
- **Gimmicks:** bonkable torch, pot switches, push blocks, flying tiles, Beamos, torch lighting. About 6 puzzle types.
- **Entry:** Book of Mudora (desert tablet), or the back door.
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Desert_Palace ; ALttPR wiki "Desert Palace" (archived).

### 4. Tower of Hera
- **Path:** enter on 2F → down to the basement cage, crystal switch, small key → up, locked stairs → 3F, light 4 torches, big key → big-key door → 3F star tiles and crystal switches → 4F → 5F, drop through a hole to the big chest (Moon Pearl) → 6F Moldorm.
- **Own item:** Moon Pearl, about 80% through. It isn't needed inside this dungeon; it matters for the Dark World afterwards.
- **Space reuse:** vertical. The basement is visited, then you return to 2F. Holes drop you to lower floors, and the Magic Mirror is a shortcut back to the entrance. A hole on 5F leads to a fairy pond.
- **Gimmicks:** crystal switches, star tiles that move holes, floor holes, flying tiles. About 4 puzzle types in only 6 rooms.
- **Entry:** Death Mountain access, then the route past Spectacle Rock (Mirror).
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Death_Mountain ; ALttPR wiki "Tower of Hera" (archived).

### 5. Castle Tower (Agahnim)
- **Path:** 2F → key chest after the guards → locked stairs → 3F dark maze, chest key → locked door → 4F → key from a guard → locked stairs → 5F → key from a knight → locked door → 6F push statue → 7F Agahnim.
- **Own item:** none. The Master Sword, brought from outside, is what beats Agahnim.
- **Space reuse:** a straight climb with almost no optional space. 4 checks, all keys.
- **Gimmicks:** dark rooms, pits, push statue, shutter rooms. About 4 puzzle types.
- **Entry:** Master Sword, or the Cape; hammer if swordless. All 3 pendants to reach the tower.
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Agahnim%27s_Tower ; ALttPR wiki "Hyrule Castle Tower" (archived).

### 6. Palace of Darkness
- **Path:** entrance hub → left passage → basement, chest key → Magic Mirror back to the hub → right side → bomb the bridge, drop → key on the ledge → locked door → basement key → locked door up to the big key → center door (locked) → statue on a pressure plate → shoot the statue's eye, hidden stairs → hammer tiles → big chest (Hammer) → dark basement key → locked door → boss basement → Helmasaur King.
- **Own item:** Hammer, about 65-70% through. It flattens the bouncing tiles and stuns the turtles.
- **Space reuse:** the entrance room is a hub visited three times (left, right, center). The Magic Mirror returns you to the entrance. Bomb holes and one-way drops from bridges. The basement loops.
- **Gimmicks:** darkness plus Lamp, bombable floors and walls, crumble bridge, conveyor belts, crystal switches, statue pressure plates, warp tiles, hammer tiles. About 8 puzzle types.
- **Entry:** Dark World (Moon Pearl, and the Mirror or another route). Pay Kiki to open the gate. The wiki lists the Lamp, Hammer and Bow as needed to complete it, but the Hammer is found inside.
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Dark_Palace ; z3-json-data Palace of Darkness.json.

### 7. Swamp Palace
- **Path:** entrance chest key → locked north door → pot key → flood the eastern channel → swim to the hub → compass → west, key → locked door → flood the western channel → big key → hub big chest (Hookshot) → hookshot across the hub, pot key → locked north door → statue on a plate → drain B2 → river pot key → locked door → Arrghus.
- **Own item:** Hookshot, about 65% through. It crosses gaps in the hub and beats Arrghus.
- **Space reuse:** the hub (big chest room) is the center, returned to several times. Flooding changes rooms you have already seen, so the same rooms play differently. Falling through holes is required.
- **Gimmicks:** water levers that flood or drain, swimming, crystal switches, push blocks, pressure plates, hookshot targets. About 6 puzzle types.
- **Entry:** Magic Mirror and Flippers. The wiki also lists the Hammer for most of the dungeon.
- **Note:** there is no boss door. The big key opens the big chest. Archipelago and z3-json-data both give 6 small keys; the ALttPR wiki says 5.
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Swamp_Palace ; ALttPR wiki "Swamp Palace" (archived).

### 8. Skull Woods
- **Path:** drop into entrance C → compass → key → entrance B, key → locked door → map → out through entrance A → entrance D, statue plate, big key → out, entrance E (hidden hole) → pull switch, wall explodes, big chest (Fire Rod) → hookshot out → outside, burn the big skull with the Fire Rod → entrance H → bridge key → locked door → star-tile pits → light 4 torches → Gibdo key → locked door → drop to Mothula.
- **Own item:** Fire Rod, about 55% through. It is used outside to open the boss section.
- **Space reuse:** the dungeon is spread across the overworld forest, with 8 entrances. You leave and re-enter several times, so the forest is the hub. Star tiles change the pits.
- **Gimmicks:** multiple entrances, Wallmasters, star tiles, bunny beams, pressure plates, torches. About 6 puzzle types.
- **Entry:** Dark World. The Fire Rod is found inside.
- **Keys:** 5 small keys and 5 small-key doors, but one door ("Door to Nowhere") leads nowhere, so 4 keys are enough for the critical path.
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Skull_Woods ; z3-json-data Skull Woods.json.

### 9. Thieves' Town
- **Path:** map → compass → big key → big-key door → hallway pot key → locked door → spike switch room pot key → locked door to the attic → throw a bomb to open the lit floor → basement, Blind's cell (big key), small key → locked door, big chest (Titan's Mitt) → rescue the girl → boss hallway switch → girl into the light → Blind.
- **Own item:** Titan's Mitt, about 80% through. It isn't needed to finish this dungeon.
- **Space reuse:** the big key is found near the entrance, early. The route returns to the hallway after the basement. The attic is reached from below and changes the room below.
- **Gimmicks:** conveyor belts with spikes, crystal switches, bombable walls and floors, the girl escort, bunny beams. About 5 puzzle types.
- **Entry:** Dark World, Village of Outcasts.
- **Keys:** 3 small keys. The attic door is optional (bombs), so 2 keys cover the critical path.
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Village_of_Outcasts ; z3-json-data Thieves' Town.json.

### 10. Ice Palace
- **Path:** entrance, Bari key → locked stairs down → B1 junction, compass → bomb the floor, drop → B2 → B3 spike rooms → key → ... → B1 big key (second visit) → back down → big chest (Blue Mail) → B5 iced-T key → hammer block key, map → ... → B6, push a block onto the plate → lift the block → hole to Kholdstare (B7).
- **Own item:** Blue Mail (armor), about 60% through. It isn't needed for progress.
- **Space reuse:** built on one-way drops. You fall through floors and climb back up by other stairs, and several floors are visited two or three times. The big key is found on a return visit to B1.
- **Gimmicks:** ice physics, floor holes, bomb-timed crystal switch, hammer pegs, block puzzles, spike traps, freezors. About 7 puzzle types.
- **Entry:** Flippers, Titan's Mitt, Moon Pearl.
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Ice_Lake ; z3-json-data Ice Palace.json.

### 11. Misery Mire
- **Path:** hub → keys from chests, pots and a Bari drop → locked doors around the hub → bridge chest → big key (drop from the attic) → big-key door → big chest (Cane of Somaria) → make blocks to cross → big-key door to the basement → basement → boss door → Vitreous.
- **Own item:** Cane of Somaria, about 70% through. Its blocks cross gaps and hold switches.
- **Space reuse:** a hub with many doors, revisited throughout ("nearly every door is accessible from another entrance"). Crystal switches change which parts of the hub are open. There are teleporter loops.
- **Gimmicks:** crystal switches, Somaria blocks, darkness, conveyor spikes, wizzrobes, collapsing bridge. About 6 puzzle types.
- **Entry:** Flute, Titan's Mitt, Moon Pearl, and the Ether Medallion.
- **Keys:** 6 small keys. The basement cache door is optional (rupees), so about 5 keys cover the critical path.
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Misery_Mire ; z3-json-data Misery Mire.json.

### 12. Turtle Rock
- **Path:** compass → hub → roller room key → locked door → Pokey key → chain chomp room → locked door → lava pipes → big key → leave to the outside ledge → big chest (Mirror Shield) → re-enter → laser bridge → crystaroller key → locked door → dark room → eye bridge chests, key → peg maze → boss door → Trinexx.
- **Own item:** Mirror Shield, about 55% through. It blocks the lasers.
- **Space reuse:** the pipe maze is crossed several times by different pipes, and one pipe ends at a one-way door. The route leaves to outside ledges and comes back. There are teleporter chains.
- **Gimmicks:** pipes, lava, crystal switches, laser eyes, chain chomps, rollers, Somaria platform. About 7 puzzle types.
- **Entry:** Titan's Mitt and Hammer for the entrance puzzle, plus the Quake Medallion.
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Turtle_Rock ; z3-json-data Turtle Rock.json.

### 13. Ganon's Tower
- **Path:** enter on 1F → down to the basement → torch bonk key → left and right basement wings, each with keys and locked doors → teleporters → icy Armos Knights → big key → big chest (Red Mail) → up the tower, big-key door → 3F-6F gauntlets with mini-boss rematches → top, mini-Helmasaur key → locked door → Moldorm → key → locked door → Agahnim 2.
- **Own item:** Red Mail (armor), about 50% through. It isn't needed for progress.
- **Space reuse:** the basement splits into two wings that meet again before the big key. The climb revisits earlier bosses. There are many teleporters.
- **Gimmicks:** a sampler of every earlier dungeon: conveyors, star tiles, crystal switches, ice, darkness, lasers. About 9 puzzle types.
- **Entry:** all 7 crystals, then the tower opens.
- Sources: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Ganon%27s_Tower ; z3-json-data Ganon's Tower.json.

## Structural observations, compared with our docs

Our numbers come from `docs/DUNGEON_SCOPE_COMPARISON.md` in the D4-D6 worktree: D1 13 rooms, D2 18, D3 22, D4 27, D5 31, D6 34, with 2-3 small keys and 10-30 checks.

1. **ALTTP dungeons are small in room units, and they don't grow steadily.** The median is 13 supertiles and the range is 6 to 26. Rooms shrink 6 times in 12 steps. Our drafts grow every step, and D6 at 34 of our rooms is already past Ganon's Tower's 26 supertiles. Even counting generously in screens, ALTTP gets its difficulty from denser rooms, not more rooms.
2. **ALTTP uses more keys per room than we do.** The median is one small key per 3 supertiles, and 0.33 keys per room. Dark World dungeons hold 5-6 keys in 9-21 rooms. Our D4-D6 hold 3 keys in 27-34 rooms, about 0.1 keys per room. In ALTTP a locked door comes often, so keys keep mattering. In our drafts the keys are spread thin across a large map.
3. **Keys plateau instead of climbing.** Five of the seven crystal dungeons have exactly 6 small keys. Difficulty after that comes from puzzles, hazards and routing, not more keys or rooms.
4. **Small dungeons carry dense puzzles.** Hera has 6 rooms, 1 small key and about 4 puzzle types, and it is the hardest Light World dungeon. Castle Tower has 7 rooms and 4 keys, with a key on almost every floor. Size and difficulty are decoupled.
5. **Optional space is small, and optional checks are mostly supplies.** Critical paths cover most rooms: about 6 of 6 in Hera, 7 of 7 in Castle Tower, about 11 of 12 in Eastern Palace, about 8 of 9 in Skull Woods. Optional checks are often rupees, bombs or arrows: 19 of Ganon's Tower's 31 checks, 4 of Swamp's 16, 3 of Turtle Rock's 15. Our rule R3 ("hide the critical path in a larger space") plus one check per optional room is what inflates D4-D6.
6. **Space is reused through hubs, loops and returns.** Palace of Darkness returns to its entrance hub three times. Swamp Palace and Misery Mire revolve around a hub. Eastern Palace shows the big chest from a ledge before you can reach it. Our R1 and R7 already ask for loops and hubs; the ALTTP data says these replace extra rooms rather than add to them.
7. **Several dungeons leave to the overworld and come back.** Desert Palace (south exit, lift rocks, back entrance), Skull Woods (8 forest entrances, and the Fire Rod opens the boss entrance outside) and Turtle Rock (outside ledges) all do this. The overworld is part of the dungeon layout.
8. **The dungeon item usually arrives around the middle or later.** Rough estimates: Bow ~50%, Power Glove ~55%, Fire Rod ~55%, Mirror Shield ~55%, Blue Mail ~60%, Hookshot ~65%, Hammer ~65-70%, Cane of Somaria ~70%, Moon Pearl ~80%, Titan's Mitt ~80%. Once found, it often opens the way onward: the glove outside Desert Palace, the Fire Rod outside Skull Woods, the Hookshot in the Swamp hub, Somaria blocks in Misery Mire. Some dungeon items aren't needed to finish their own dungeon: Moon Pearl, Titan's Mitt, Blue Mail, Red Mail.
9. **Big keys guard the big chest as often as the boss.** In Swamp Palace and Skull Woods there is no boss door, and the big key opens the big chest. Eastern Palace has two big-key doors, one of them the big chest. Big-key doors are sometimes one-way in key terms: they take a big key from one side and a small key from the other (Eastern Palace, Thieves' Town, Misery Mire, Turtle Rock, Ganon's Tower).
10. **Switches are local puzzle tools, not a growing list of required distant switches.** Crystal switches, star tiles, floor tiles and pressure plates appear inside rooms and change nearby blocks, pits or doors. Few are distant required switches. Our drafts add one required distant switch per dungeon (0 to 5 from D1 to D6), and each one brings rooms with it.
11. **One-way drops and vertical movement create loops without new rooms.** Hera's holes, Ice Palace's drops through 8 floors, Swamp Palace's required falls and Skull Woods' pits all send you back to rooms you have seen, by a different route.
12. **Entrance requirements sit outside the dungeon, which fits the new C1.** Book of Mudora, Death Mountain access, Moon Pearl, Flippers, Titan's Mitt, Hammer, Flute and the medallions gate entry. Inside, the dungeon's own item plus keys and local switches carry the path. Some dungeons also expect items brought from outside for convenience or for optional fights, such as the Lamp in dark rooms or the Fire Rod against freezors.

## Caveats

- Critical-path room counts and item-timing percentages are my estimates from the walkthrough routes and maps, not values stored in the data. Other numbers come straight from the sources.
- Skull Woods' room count leaves out the forest screens outside, which act as its hub.
- Hyrule Castle/Sewers includes the castle halls and the Sanctuary.
- Room-unit mismatch: see "How things are counted".

## Sources

- ALttPR wiki dungeon pages, room lists with supertiles (read through the Internet Archive, because the live site did not respond to automated fetches): http://alttp.mymm1.com/wiki/Eastern_Palace and the matching pages for each dungeon.
- z3-json-data room files (items, locked doors, supertiles, room diagrams): https://github.com/vg-json-data/z3-json-data
- Archipelago ALttP world (dungeon key counts, locations): https://github.com/ArchipelagoMW/Archipelago/tree/main/worlds/alttp
- StrategyWiki walkthroughs: https://strategywiki.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past/Walkthrough
- Map images: the z3-json-data room diagrams, and https://www.snesmaps.com
