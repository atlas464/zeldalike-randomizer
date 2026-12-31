# Overworld design survey: data and sources

Research for the overworld phase of the Zelda-like randomizer (present, past and future map states). Compiled Dec 30, 2026. The original Zelda (Zelda 1) is left out, as asked. No ROMs or copyrighted game files were downloaded. Map pixel sizes come from the public vgmaps.com index pages, and check counts come from open-source randomizer code (Archipelago worlds, the Oracles randomizer) and public guide sites.

Confidence tags: **[src]** read from a cited source. **[derived]** computed from source numbers (for example pixels divided by screen size). **[est]** my estimate or a commonly cited figure I could not confirm from a primary page. Treat [est] numbers as rough.

Our docs were read at repo commit 09a0f6e (local, unpushed). Line numbers below refer to that commit.

## 1. Summary table

| Game | Overworld size | Regions | Dungeons on the map | Overworld collectibles | Shops | Fast travel | Parallel world / time | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **Our plan** | 8x8 = 64 screens of 320x180, per map state; 3 states = up to 192 screens | 9 named regions in one state | 10 entrances, all in one state; requirements "Decided by logic / TBD" | 38 overworld checks (14 heart pieces, 15 currency, 3 shop slots, 6 item homes) | 2 (3 slots) | 4 waystones + Waystone Chime | Present, past, future on the same grid; not yet laid out | 21 of 64 screens list no check, dungeon, shop, spring or waystone |
| A Link to the Past | 4096x4096 px per world = 8x8 "chunks" of 512x512 (each chunk is 2x2 SNES screens) [src vgmaps; derived] | About 8 core regions plus connecting zones, about 11 in one analysis [src Game Developer] | 3 Light World + 7 Dark World + Hyrule Castle/Tower [est] | 24 Pieces of Heart [src]; about 100 named overworld and cave locations in Archipelago logic, not counting heart pieces [derived] | About 10 shop caves [derived from Archipelago regions] | Flute bird: 8 Light World spots [src] | Light World and Dark World, same grid, different terrain; 9 warp tiles into the Dark World, Magic Mirror back [src] | Mirror is one-way (Dark to Light) and leaves a temporary return portal |
| Link's Awakening (GB/DX) | 2560x2048 px = 16x16 screens [src vgmaps; src Zelda Central] | 18 named areas [src] | 8 + Color Dungeon + Wind Fish's Egg [src] | 12 Pieces of Heart, 26 Secret Seashells [src] | About 3 shops plus mini-games [src] | 4 warp holes (cycle through visited ones); Manbo's Mambo to Manbo's Pond [src] | None | Most dungeon entrances are opened by an overworld key or event |
| Link's Awakening (Switch, 2019) | Same island, drawn as one seamless space [src IGN] | Same | Same + Chamber Dungeons | 32 Pieces of Heart, 50 Secret Seashells [src] | Same | More warp pads, chosen from the map screen [src] | None | Adds map stamps to mark places to return to |
| Oracle of Seasons | Holodrum 2720x2048 px = about 17x16 screens; Subrosia 1880x1024 px [src vgmaps; derived] | About 12 Holodrum areas plus Subrosia [derived from randomizer area list] | 8 + Onox's Castle [src] | 12 Pieces of Heart [src]; about 75 non-dungeon checks in the randomizer hints, including Subrosia [derived] | Several (Horon shop, member's shop, Subrosia market) [src] | Gale Seeds warp to visited seed trees [src manual] | 4 seasons change terrain per region; Subrosia is a separate underground land reached by 6 portals [src] | Season is changed only at a stump and resets to the region's default when you leave |
| Oracle of Ages | Labrynna 2240x1792 px = about 14x14 screens per era, two eras [src vgmaps; derived] | About 15 areas, most existing in both eras [src] | 8 + Black Tower; entrances split between eras [src] | 12 Pieces of Heart [src]; about 66 non-dungeon checks in the randomizer hints [derived] | Several | Gale Seeds to seed trees [src] | Past and present, about 400 years apart; 13+ time portals; later tunes travel without a portal [src] | Actions in the past change the present |
| The Minish Cap | 4992x3168 px, continuous scrolling, not a strict screen grid [src vgmaps] | 16 named region maps [src] | 6 + Royal Crypt [src] | 44 Pieces of Heart [src]; 100 Kinstone fusions [src] | Hyrule Town shops | 8 Wind Crests with the Ocarina of Wind [src] | Minish-size layer reached through portals (stumps, pots) [src] | Criticized for a predetermined path |
| A Link Between Worlds | Continuous scrolling; Hyrule and Lorule on the same layout [est] | Lorule split into 7 regions by canyons [src Zelda Wiki] | 3 Hyrule + 7 Lorule [src] | 28 Pieces of Heart; 100 Maiamai (50 per world) [src] | Ravio's shop plus item shops; 15 shop locations in Archipelago data [derived] | 22 weather vanes (9 Hyrule, 13 Lorule) with Irene's Bell [src] | Hyrule and Lorule linked by 28 fissures [src] | Dungeons can be done in almost any order (rent items) |
| Tunic | Continuous; a central "Overworld" hub with about 10 connected areas [src wiki] | About 10 to 12 areas | 3 main dungeons (the three keys) + smaller areas [est] | About 97 checks in hub areas in Archipelago data; 12 Secret Treasures; 56 manual pages [derived; src] | Few | None as such; shortcuts loop back | Day/night only | Knowledge and hidden shortcuts gate progress |
| Hyper Light Drifter | Continuous | 5 regions: Central hub + North, East, West, South [src] | 4 area bosses + the Abyss [src] | 186 Gearbits; modules and keys [src] | Central Town shops | None found | None | Secrets marked by faint ground marks |
| Death's Door | Continuous; hub-and-spoke | Hall of Doors hub + island with 3 spokes [src] | About 3 main areas | 24 Shiny Things [src] | Few | Doors in the Hall of Doors | None | Shortcuts loop back to the start of each hub |
| Blossom Tales 1 / 2 | Segmented screen map [src review] | Several (forests, beaches, lakes, deserts, wastelands) | Several | 48 heart pieces in Blossom Tales 1 [src Steam guide] | Stan the Merchant and others | Portal stones double as save and teleport points [src review] | None | Criticized for a fixed area order |
| Ittle Dew 2 | Open island, several themed overworlds [src dev interview] | Several themed overworlds | 7, any order [src] | Cards and secrets | Some | Not researched | None | Most secrets solvable with starting equipment |
| Anodyne | Screen-based | Nexus hub with portals to 18 areas [src Reddit] | Several | 50 cards [src] | None notable | Hub portals | None | Card hunt criticized as backtracking |
| Eastward | Chapter-based towns and areas | Potcrock Isle, Greenberg, Old Town and others [src] | Several | Food and collectibles | Town shops | Not researched | None | Story-led, fairly linear |

## 2. Game by game

### 2.1 A Link to the Past (Light World and Dark World)

- **Size.** vgmaps lists the Light World and the Dark World at 4096x4096 px each. Each is 8x8 chunks of 512x512 px, and each chunk is 2x2 screens. [https://www.vgmaps.com/Atlas/SuperNES/index.htm] So each world is about 16x16 SNES screens, and the two worlds together are about 512 screens. Our 8x8 grid of 320x180 screens is one quarter of one ALTTP world by screen count.
- **Regions.** "Overworld Overload" (Game Developer, 2016) breaks the Light World into about 8 core regions, most of them 2x2 chunks, joined by connecting zones, and consolidates them into 11 regions. The core regions hold the dungeons or are needed to reach Dark World dungeons. [https://www.gamedeveloper.com/design/overworld-overload-an-analysis-of-link-to-the-past-s-light-world-part-1]
- **Flow.** Part 3 of the same series: after the intro, "at least 60% of the map becomes available to visit, if not interact with in a meaningful way". You can walk to the Master Sword or the second dungeon early, but lack the tools to use them. After Dungeon 2 "you have the tools you need to access almost the entire map." [https://www.gamedeveloper.com/design/overworld-overload-an-analysis-of-link-to-the-past-s-light-world-part-3]
- **Parallel worlds.** The two maps "look alike but have subtle differences". Cliffs, ledges, water and buildings differ, so a blocked route in one world can be open in the other. There are 9 warp tiles into the Dark World, several hidden under rocks or behind stakes. The Magic Mirror returns Link from the Dark World to the same spot in the Light World and leaves a temporary portal back. Without the Moon Pearl, Link is a bunny in the Dark World. [https://www.itechguides.com/how-the-light-world-and-dark-world-work-in-a-link-to-the-past/; https://www.zeldaxtreme.com/link-to-the-past/warp-portals/]
- **Heart pieces.** 24 Pieces of Heart. Many need the other world: for example, using the Mirror on a Dark World ledge to land on a Light World ledge. [https://www.zeldaxtreme.com/link-to-the-past/hearts/]
- **Checks.** Archipelago's ALTTP region file lists 17 Light World overworld locations, 7 Dark World overworld locations and 76 cave locations, plus 168 dungeon locations. Heart pieces are handled separately. [Archipelago worlds/alttp/Regions.py, github.com/ArchipelagoMW/Archipelago]
- **Shops.** The same file names about 10 shop caves across both worlds (Kakariko Shop, Lake Hylia cave shop, Death Mountain shops, Village of Outcasts, Dark World shops, potion shops, bomb shop, Red Shield Shop).
- **Fast travel.** The Flute calls a bird that flies Link to any of eight Light World locations. [https://zeldawiki.wiki/wiki/Flute] The flute only works in the Light World in vanilla.
- **Shortcuts and connectors.** Caves and passages connect distant areas (for example the Death Mountain cave network). The Dark World itself works as a transit layer: places cut off in one world can be reached through the other.

### 2.2 Link's Awakening (DX and 2019)

- **Size.** 16x16 screens, 256 screens. vgmaps gives 2560x2048 px, which fits 16x16 screens of 160x128. [https://zeldacentral.com/games/links-awakening/maps/]
- **Regions.** 18 named areas, from Toronbo Shores to Mt. Tamaranch. The guide notes that landmarks such as "the beach, castle moat and waterfall are easy to spot from nearby screens".
- **Dungeon entrance gating.** Most entrances need an overworld key or event: Tail Key, BowWow eating the Goponga flowers, Slime Key, Angler's Key, a dive in Martha's Bay, Face Key, Bird Key plus the Flying Rooster, and the Frog's Song on the turtle. So reaching a dungeon is itself an overworld puzzle.
- **Collectibles.** 12 Pieces of Heart and 26 Secret Seashells in DX (20 shells buy the L-2 Sword). [https://zeldacentral.com/games/links-awakening/heart-pieces/; https://zeldacentral.com/games/links-awakening/secret-seashells/] The 2019 remake has 32 Pieces of Heart and 50 Secret Seashells. [https://zeldacentral.com/games/links-awakening-remake/koholint-island-map/]
- **Fast travel.** 4 outdoor warp holes that cycle through the holes you have visited; Manbo's Mambo takes you to Manbo's Pond outdoors. The remake has more warp pads, chosen on the map.
- **Guidance.** Telephone booths give hints from Grandpa Ulrira. The trading sequence sends the player across the island.
- **Randomizer data.** LADXR (bundled in Archipelago's ladx world) defines, on the overworld side, 10 heart pieces, 16 seashells, 23 chests, 9 owl statues, 6 shop items and 4 Mad Batter visits, among others. [Archipelago worlds/ladx/LADXR/logic/overworld.py]

### 2.3 Oracle of Seasons (seasons as map states)

- **Size.** Holodrum 2720x2048 px, about 17x16 screens; Subrosia 1880x1024 px. vgmaps has a separate Holodrum map for the default and for each of the four seasons. [https://www.vgmaps.com/Atlas/GB-GBC/index.htm]
- **Seasons.** Every region has a default season and resets to it when you enter from another area. Seasons change only at a tree stump. Some regions never change (Goron Mountain is always winter, Samasa Desert always summer). Winter freezes water, summer grows climbable vines, spring grows flowers, autumn grows mushrooms. [https://zeldacentral.com/games/oracle-of-seasons/maps/]
- **Dungeon gating by season.** Snake's Remains needs winter ice; Poison Moth's Lair and Dancing Dragon Dungeon need summer vines; Unicorn's Cave needs autumn mushrooms.
- **Subrosia.** A volcanic land under Holodrum with 6 portals, its own currency (Ore Chunks) and the Temple of Seasons. [https://zeldacentral.com/games/oracle-of-seasons/subrosia/]
- **Collectibles.** 12 Pieces of Heart, each season needed for one or two. [https://zeldacentral.com/games/oracle-of-seasons/heart-piece-locations/]
- **Checks.** The Oracles randomizer hint file groups about 75 non-dungeon checks by area, including Subrosia. [github.com/Dinopony/oracles-archipelago-patcher, randomizer/hints/seasons_areas.yaml]
- **Corridor design.** See PRINCIPLES.md: the game opens with 3 screens, then 31 more, and expands and contracts the reachable area item by item.

### 2.4 Oracle of Ages (past and present)

- **Size.** Labrynna 2240x1792 px per era, about 14x14 screens, with separate past and present maps. [vgmaps GBC index]
- **Eras.** Most regions exist in both eras; some exist in only one (Deku Forest is past only; Yoll Graveyard and Forest of Time are present only). Dungeon entrances are split: Wing Dungeon and Ancient Tomb are in the past, and Mermaid's Cave has a present entrance and a past entrance. [https://zeldacentral.com/games/oracle-of-ages/maps/]
- **Travel.** At least 13 time portal spots. The Tune of Echoes opens dormant portals; the Tune of Currents goes from past to present without a portal; the Tune of Ages goes both ways. Time travel is blocked in Yoll Graveyard, the Sea of No Return, the Black Tower grounds and inside dungeons. [https://zeldacentral.com/games/oracle-of-ages/harp-of-ages/time-portals/]
- **Cause and effect.** Actions in the past change the present (a diverted stream becomes a river; planting seeds grows vines).
- **Collectibles.** 12 Pieces of Heart. [https://strategywiki.org/wiki/The_Legend_of_Zelda:_Oracle_of_Ages/Heart_Pieces]

### 2.5 The Minish Cap

- 4992x3168 px continuous map; 16 named region maps; 6 dungeons plus the Royal Crypt; 8 Wind Crests for fast travel; 44 Pieces of Heart; 100 Kinstone fusions. [https://zeldacentral.com/games/the-minish-cap/maps/; https://www.zeldaxtreme.com/minish-cap/heart-pieces/; https://www.thonky.com/zelda-minish-cap/kinstone-fusion]
- The Minish-size layer is a second scale of the same world, reached through portals.

### 2.6 A Link Between Worlds

- Hyrule and Lorule share a layout, linked by 28 fissures. Lorule is split into seven regions by canyons, so travel between Lorule regions often goes through Hyrule. [https://zeldawiki.wiki/wiki/Fissure; https://zeldawiki.wiki/wiki/Lorule]
- 22 weather vanes (9 Hyrule, 13 Lorule) for fast travel with Irene's Bell. [https://zeldacentral.com/games/a-link-between-worlds/weather-vanes/]
- 28 Pieces of Heart; 100 Maiamai split evenly between the worlds. [https://nerdburglars.net/gameguides/all-28-pieces-of-heart-locations-in-a-link-between-worlds/; https://nerdburglars.net/gameguides/all-100-lost-maiamai-locations-in-a-link-between-worlds/]
- Archipelago ALBW data: Hyrule overworld list 159 entries (48 Maiamai, 9 Ravio shop slots, 8 vanes, 6 shop slots, 62 normal), Lorule 116 (52 Maiamai, 14 vanes, 9 shop slots, 31 normal). [github.com/randomsalience/albw-archipelago, Locations.py]
- Dungeon order is mostly free because items are rented. One Reddit calculation puts the number of possible orders at 5040. [https://www.reddit.com/r/truezelda/comments/c78ycs/]

### 2.7 Zelda-likes

- **Tunic.** A central Overworld hub connects East Forest, West Garden, the Quarry, the Swamp, the Ruined Atoll, the Dark Tomb and others. The hub alone holds 60 to 61 chests and 14 manual sheets. [https://tunic.wiki/books/locations/page/overworld] Archipelago's Tunic location table has about 72 Overworld checks plus 25 Overworld Holy Cross checks, and 116 entrance-randomizer regions. [Archipelago worlds/tunic/locations.py] 12 Secret Treasures, 56 manual pages. [IGN guides]
- **Hyper Light Drifter.** Five regions around Central Town; three outer areas can be done in any order, the south opens after them. 186 Gearbits. Secrets are hinted by faint ground markings. [https://hyperlightdrifter.fandom.com/wiki/Land_of_Light; https://hyperlightdrifter.fandom.com/wiki/Gearbits]
- **Death's Door.** Hall of Doors hub; the island has a central cemetery with three spokes. 24 Shiny Things. Shortcuts loop back to the start of each hub. [https://deaths-door-game.fandom.com/wiki/World_Map; GameSpot review]
- **Blossom Tales 1 and 2.** Segmented screen maps; portal stones save and teleport; 48 heart pieces in the first game. A review praises each area's "unique visual identity" but criticizes the fixed area order in the sequel. [https://steamcommunity.com/sharedfiles/filedetails/?id=910786182; Zelda Dungeon review of Blossom Tales II; Nintendo Life review]
- **Ittle Dew 2.** Open island; seven dungeons in any order; most secrets can be solved with starting equipment; items mostly add shortcuts and combat options. [https://www.siliconera.com/ittle-dew-2-developer-talks-complex-dungeon-system/]
- **Anodyne.** Nexus hub with portals to 18 areas, each distinct. 50 cards act as keys to progress. [Reddit r/patientgamers; GameSpot review]
- **Eastward.** Chapter-based towns and areas (Potcrock Isle, Greenberg, Old Town and others); story-led and fairly linear. Included for contrast. [IGN walkthrough]

## 3. Density comparison (rough)

Screens are not the same size across games, so these are only rough.

| Game | Screens (approx.) | Overworld checks or collectibles | Per screen (approx.) |
| --- | --- | --- | --- |
| Our plan, one state | 64 | 38 checks | 0.6 |
| Our plan, if checks stay at 38 across 3 states | 192 | 38 | 0.2 |
| Link's Awakening DX | 256 | 12 heart pieces + 26 shells + chests, keys, trades (LADXR: about 80 overworld-side checks) | about 0.3 |
| Oracle of Ages, one era | about 196 | about 66 non-dungeon checks over both eras | about 0.2 to 0.3 |
| Oracle of Seasons | about 272 + Subrosia | about 75 non-dungeon checks | about 0.2 to 0.3 |
| A Link to the Past, both worlds | about 512 SNES screens | about 100 locations + 24 heart pieces | about 0.25 |

Reading: our planned density per screen is not low compared with these games. The problem is different: 21 screens are empty, rewards are thin (15 of 38 checks are currency), and the plan covers only one of three map states. See GAP_ANALYSIS.md.

## 4. Source list

- vgmaps indexes: https://www.vgmaps.com/Atlas/SuperNES/index.htm, https://www.vgmaps.com/Atlas/GB-GBC/index.htm, https://www.vgmaps.com/Atlas/GBA/index.htm
- Zelda Central guides: LA maps, LA heart pieces, LA shells, OoS maps, OoS Subrosia, OoS heart pieces, OoA maps, OoA time portals, Minish Cap maps, ALBW weather vanes, LA remake map (URLs above)
- Archipelago: https://github.com/ArchipelagoMW/Archipelago (worlds/alttp, worlds/ladx including LADXR, worlds/tunic)
- ALBW Archipelago world: https://github.com/randomsalience/albw-archipelago
- Oracles randomizer: https://github.com/Dinopony/oracles-archipelago-patcher and manual https://jangle.dev/oracles-randomizer/manual.html
- Design analyses and reviews: listed in PRINCIPLES.md
