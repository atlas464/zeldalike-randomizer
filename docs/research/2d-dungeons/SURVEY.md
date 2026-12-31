# 2D Top-Down Adventure Dungeon Survey (Outside ALTTP)

*Prepared Dec 30, 2026. Scope excludes A Link to the Past (covered in a separate track) and The Legend of Zelda (NES, dropped per owner scope change). Numbers are pulled from open-source randomizer logic/location tables (LADXR, Archipelago OoS/OoA/TMC/Tunic) and public wiki/walkthrough references. No ROMs or copyrighted files were downloaded.*

---

## 1. Executive Cross-Game Summary

| Game | # Main Dungeons | Typical Rooms / Dungeon | Small Keys / Dungeon | Checks / Dungeon | Floors | Dungeon Item Timing | Core Structural Pattern |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **Link's Awakening (DX / 2019)** | 8 (+ Color) | ~20–35 (1-screen rooms, tight) | 2–8 (most 3–5; Key Cavern 8, Turtle Rock 7) | 12–22 (avg 17.1) | 1–4 (Eagle's Tower 4F) | Mid-dungeon (often via mini-boss or side wing) | Tight grid puzzle-boxes; late dungeons shift to macro-gimmicks (ball-and-pillars in D7) |
| **Oracle of Seasons** | 8 (+ Hero's Cave) | ~18–32 | 2–7 (avg 4.0) | **11–15** (avg 12.5) | 1–5 (Ancient Ruins 5F) | Mid-dungeon | Rock-steady check budget; variety comes from floor topology & gimmicks (rotating carts, trampolines, magnetic gloves) |
| **Oracle of Ages** | 8 (+ Maku Path) | ~20–35 | 3–7 (avg 5.0) | **12–17** (avg 14.0) | 1–3 (+ Past/Present split) | Mid-dungeon | Macro-puzzle dungeons: Past/Present split (D6), 3-floor water level (D7), 4 Slates + 5 keys (D8) |
| **The Minish Cap** | 6 | ~15–28 (multi-screen rooms) | 2–6 (4, 2, 4, 4, 4, 6) | 9–42 (AP includes minor drops; ~12–20 major) | 2–5 (Palace of Winds 5F) | Mid-dungeon | Strong thematic gimmicks (lily pad, minecart, shrinking, ice blocks, wind gusts) + generous warp/shortcut loops |
| **A Link Between Worlds** | 10 (+ Hyrule/Lorule Castles) | ~10–22 (multi-screen rooms) | **1–5** (Thieves' 1; Hera/Eastern 2; Ice/Skull/Turtle 3; Dark/Swamp/Gales 4; Desert 5) | ~10–16 | **2–13** (Hera 13F, Ice Ruins 6F) | **Before entry** (Ravio rental) | Zero fixed skeleton; every dungeon has a unique macro-gimmick & silhouette (vertical shaft, escort co-op, darkness/light, water level) |
| **Tunic** | ~8 major zones/dungeons | Seamless / ~10–25 zones | 0 traditional small keys (1–2 key items / shortcuts) | 7–23 per dungeon region | Multi-elevation isometric | Mixed (overworld + dungeon) | Interconnected Dark Souls-style shortcut loops, secret knowledge gates, no map-handholding |
| **CrossCode** | 5 main (+ 1 DLC) | **21–58** (Mine 44, Faj'ro 42, Ku'lero 58) | 2–10 (Mine 10, Faj'ro 9, later 2–5) | 5–25 chests | 2–4 | Mid-dungeon (elemental circuit) | Extremely puzzle-dense rooms; **notorious for length/fatigue** in 40+ room temples, later trimmed to 21–25 rooms |
| **Ittle Dew 2** | 8 main (+ Secret/Dream) | ~10–18 | 0–3 (minimal key-locking) | Compact (item + secret shard) | 1–2 | Any order (all dungeons solvable with starting gear + own item) | Short, punchy 10–20 min puzzle gauntlets; multiple solutions per puzzle; zero bloat |
| **Blossom Tales 1 & 2** | 4–5 main each | ~15–28 | 2–5 | ~10–18 | 1–3 | Mid-dungeon | Classic ALTTP homage; criticized when late dungeons pad length with repetitive Simon-Says / switch rooms |
| **Death's Door** | 3–4 main dungeons | Seamless / ~12–20 arenas | 3–4 keys per dungeon | ~8–15 | 1–3 | Mid-dungeon (spells unlocked via arena trials) | Fast combat + Souls shortcuts; criticized for repetitive "find 4 souls / 3 keys on 4 branches" middle structure |
| **Hyper Light Drifter** | 4 regional networks | Compact underground vaults | 0 small keys (4–8 modules per zone) | 4–8 modules + keys | 1–2 | Overworld/shop upgrades | Combat-and-atmosphere first; modular, bite-sized subterranean delves (~5–10 min each) |
| **Anodyne** | ~8 main dungeons | ~15–30 (1-screen rooms) | 1–4 | ~6–12 | 1 | Broom (whole game) + upgrades | Atmospheric, surreal, minimal gating; avoids formulaic skeletons |
| **Eastward** | Linear chapter dungeons | ~10–20 | 0–2 | Minimal (story-driven) | 1–2 | Chapter-gated (dual-character switching) | Linear narrative pacing; duo-character puzzle switching rather than key-door labyrinths |
| **OUR GAME (D1–D3 specs)** | 3 | 13, 18, 22 | 2, 3, 3 | 10, 15, 17 (+ boss) | 1–2 | Always behind Lock 1 + Mini-boss | Fixed skeleton repeated every dungeon; switches grow 0 -> 1 -> 2 |
| **OUR GAME (D4–D6 drafts)** | 3 (paused) | **27, 31, 34** | **3, 3, 3** | **22, 27, 30 (+ boss)** | 3 (Main + Upper + Lower) | Always behind Lock 1 + Mini-boss | Same fixed skeleton stretched to 34 rooms; switches grow 3 -> 4 -> 5; C2 hooks grow 5 -> 6 -> 7 |

---

## 2. Per-Dungeon Quantitative Data: 2D Zelda Games

### 2.1 Link's Awakening (DX / 2019 Remake)
*Source: daid/LADXR (checkMetadata.py, logic/dungeon1.py–dungeon8.py), ZeldaCentral, Zelda Wiki.*

| # | Dungeon | Checks (LADXR) | Small Keys | Floors | Dungeon Item | When Obtained | Signature Gimmick / Structure |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | **Tail Cave** | 15 | 3 | 1F | Roc's Feather | Mid-dungeon (side room, before mini-boss) | Introduces 2D jumping & 2D side-scrolling passages; crisp loop around central hub |
| 2 | **Bottle Grotto** | 17 | 5 | 1F | Power Bracelet | Mid-dungeon (after Hinox mini-boss) | Pot-lifting & enemy-kill-order puzzle ("Pols Voice, Keese, Stalfos") |
| 3 | **Key Cavern** | 22 | **8** (9 vanilla w/ spare) | 1F + B1F | Pegasus Boots | Mid-dungeon | Infamous **key-block hub** (4 sequential key blocks + branching wings); huge key density |
| 4 | **Angler's Tunnel** | 16 | 5 | 1F + B1F | Flippers | Mid-dungeon | Water currents, tile-memory puzzle, underwater boss |
| 5 | **Catfish's Maw** | 16 | 3 | 1F | Hookshot | Mid-dungeon (chase Master Stalfos 4x!) | **Recurring mini-boss hunt** across rooms before getting Hookshot; very open loop |
| 6 | **Face Shrine** | 18 | 3 | 1F + B1F | L-2 Power Bracelet | Mid-dungeon | Elephant statues, cracked tiles, multi-entrance feel via side-scrolling links |
| 7 | **Eagle's Tower** | **16** | **3** | **4F** (1F–4F) | Mirror Shield | Mid-dungeon | **Macro puzzle-box**: carry an iron ball across rooms to smash 4 pillars and **collapse the entire 4th floor** onto the 3rd floor! |
| 8 | **Turtle Rock** | 22 | **7** | 1F + B1F | Magic Rod | Mid-dungeon | Sprawling lava-filling puzzle (moving tile machine), multi-mini-bosses, 2-way exterior entrance loop |
| C | **Color Dungeon** | 12 | 2 | 1F | Red/Blue Tunic | End reward | Color-matching switch/orb puzzles; short, punchy bonus dungeon |

**Key takeaway from Link's Awakening:** Even the crowning late-game masterpiece, **Eagle's Tower (D7)**, has only **16 checks and 3 small keys**! Its complexity comes from a **4-floor macro-gimmick** (the iron ball + collapsing 4th floor), NOT from adding 34 rooms or 30 checks.

---

### 2.2 Oracle of Seasons
*Source: Dinopony/ArchipelagoOoS (worlds/tloz_oos/data/locations.py, Items.py), ZeldaCentral.*

| # | Dungeon | Checks (AP) | Small Keys | Floors | Dungeon Item | Signature Gimmick / Structure |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | **Gnarled Root Dungeon** | 11 | 2 | 1F | Seed Satchel | Introduces ember seeds, minecart rail + lever switch |
| 2 | **Snake's Remains** | 12 | 3 | 1F | Power Bracelet | Bombable walls, moving platforms, rolling-pot/block rooms |
| 3 | **Poison Moth's Lair** | 11 | 2 | 2 (1F, B1F) | Roc's Feather | **Trampoline verticality** (bouncing between B1F and 1F to reach new ledges!) |
| 4 | **Dancing Dragon Dungeon** | 13 | 5 | 3 (2F, 1F, B1F) | Slingshot | Multi-floor minecart + water currents + switch-track routing |
| 5 | **Unicorn's Cave** | 12 | 5 | 1F | Magnetic Gloves | **Magnetic polarity** puzzles (pulling/pushing iron ball & self across pits) |
| 6 | **Ancient Ruins** | 13 | 3 | **5** (1F–5F) | Magical Boomerang | Vertical tower ascent with **crumbling/trampoline drops** and boomerang trick shots |
| 7 | **Explorer's Crypt** | 13 | 5 | 3 (1F, B1F, B2F) | Roc's Cape | Haunted crypt; Poe Sisters mini-bosses, dark rooms, long-jump chasms |
| 8 | **Sword & Shield Maze** | **15** | **7** | 2 (1F, B1F) | Hyper Slingshot | **Hot vs. Cold dual-half dungeon** (fire/ice wings, pouring lava to freeze into floor!) |

**Key takeaway from Oracle of Seasons:** Check counts stay flat at **11–15 across all 8 dungeons**! Difficulty ramps through **floor count, small-key density (2 -> 7), and distinct room/dungeon gimmicks**—never by bloating room or check counts.

---

### 2.3 Oracle of Ages
*Source: SenPierre/ArchipelagoOoA (worlds/tloz_ooa/data/Locations.py, Items.py), ZeldaCentral.*

| # | Dungeon | Checks (AP) | Small Keys | Floors | Dungeon Item | Signature Gimmick / Structure |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | **Spirit's Grave** | 12 | 3 | 1F | Power Bracelet | Tombstone/bracelet intro, rotating floor puzzles |
| 2 | **Wing Dungeon** | 13 | 5 | 2 (1F, B1F) | Roc's Feather | **Color-cube rolling** & multi-floor feather platforming |
| 3 | **Moonlit Grotto** | 14 | 4 | 2 (1F, B1F) | Seed Shooter | **4 Crystal Orbs** macro-goal (smash orbs to drop central floor) + ricochet shots |
| 4 | **Skull Dungeon** | ~14 | 5 | 2 (1F, B1F) | Switch Hook | **Floor-tile coloring**, minecarts, swapping self/blocks across gaps |
| 5 | **Crown Dungeon** | 12 | 5 | 2 (1F, B1F) | Cane of Somaria | Block-spawning switches, colored statue alignment |
| 6 | **Mermaid's Cave** | 17 | 6 | 2 eras x 2F | Mermaid Suit | **Past & Present dual-dungeon**: enter in Past and Present; actions in Past alter Present layout! |
| 7 | **Jabu-Jabu's Belly** | 16 | **7** | 3 (1F, 2F, 3F) | Long Hook | **3-level water-height puzzle-box** (polarizing: clever macro-design, painful backtracking) |
| 8 | **Ancient Tomb** | ~16 | 5 (+ 4 Slates) | 2 (B1F, B2F) | Power Glove | **4-Slate macro-lock** + 5 small keys + rotating bridge hub; tests *multiple* earlier items |

**Key takeaway from Oracle of Ages:** Again, checks stay at **12–17** even in the deepest late-game dungeons. Several late dungeons (D3, D6, D7, D8) replace generic "walk to switch" progression with **dungeon-wide physical transformations** (breaking 4 crystals to collapse the floor, Past/Present duality, 3-level flooding, 4 Slates).

---

### 2.4 The Minish Cap
*Source: eternalcode0/Archipelago (worlds/tmc/locations.py), ZeldaCentral.*

| # | Dungeon | AP Checks* | Small Keys | Floors | Dungeon Item | Signature Gimmick / Structure |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | **Deepwood Shrine** | 17 | 4 | 2 (1F, B1F) | Gust Jar | **Rotating barrel hub** (walk inside to flip exits!), lily-pad rafting, shrinking |
| 2 | **Cave of Flames** | 21 | **2** | 3 (1F, B1F, B2F) | Cane of Pacci | Minecarts, flipping holes into launch pads, lava bridges; tight & punchy |
| 3 | **Fortress of Winds** | 31 | 4 | 3 (1F, 2F, 3F) | Mole Mitts | **3-wing symmetrical fortress**, shrinking into tiny mouseholes, multi-floor eye switches |
| 4 | **Temple of Droplets** | 42 | 4 | 2 (B1F, B2F) | Flame Lantern | **Frozen central hub**: push sunlight mirrors / melt ice blocks to thaw the Boss Key & Big Octorok! |
| 5 | **Palace of Winds** | 24 | 4 | **5** (1F–5F) | Roc's Cape | Floating cloud fortress, fan-drafts, grate-bridges, clone-switch puzzles, sky-riding boss |
| 6 | **Dark Hyrule Castle** | 9 | **6** | 3 (1F, B1F, 2F) | None new | Finale gauntlet testing all items; 4-branch hub + Darknut trio + 3-phase Vaati |

**Note: Archipelago TMC counts minor rupee/pot/heart checks; traditional chest/key/item counts are ~12–18 per dungeon.*

**Key takeaway from Minish Cap:** Every single dungeon has a **signature visual + mechanical centerpiece** (the rotating barrel in Deepwood, the frozen skylight hub in Droplets, the floating cloud decks in Palace of Winds). Notice too that Cave of Flames (D2) drops to **2 small keys**—key count serves the layout, not a monotonic escalation ladder!

---

### 2.5 A Link Between Worlds (ALBW)
*Source: ZeldaCentral walkthrough tables, rickfay/z17-randomizer.*

| # | Dungeon | Small Keys | Floors | Primary Item (Rented Before Entry!) | Signature Gimmick / Structure |
| --- | --- | --- | --- | --- | --- |
| 1 | **Eastern Palace** | 2 | 3 (1F–3F) | Bow (+ unlocks Wall Merge) | Rolling balls, elevation switches, post-boss wall-merge escape loop |
| 2 | **House of Gales** | 4 | 4 (1F–3F + Top) | Tornado Rod | Moving platforms, fan gusts, vertical central atrium |
| 3 | **Tower of Hera** | **2** | **13** (1F–13F!) | Hammer | Ultra-compact 1-room-per-floor vertical tower; spring-hammers launch you up floors |
| 4 | **Dark Palace** | 4 | 3 (1F, B1F, 2F) | Bombs + Lamp + Wall Merge | **Light vs. Darkness**: blow open ceiling windows on upper floors to illuminate switches below; invisible floors visible *only in the dark*! |
| 5 | **Swamp Palace** | 4 | 2 (1F, B1F) | Hookshot | Central flooded atrium; raise/lower water to access underwater/elevated doors |
| 6 | **Skull Woods** | 3 | 2 (B1F, B2F) + Overworld | Wall Merge + Lamp | Multi-entrance overworld-intertwined dungeon + carrying Giant Eyeballs to sockets |
| 7 | **Thieves' Hideout** | **1** | 3 (B1F–B3F) | Wall Merge | **Co-op escort dungeon** (Thief Girl holds switches while you pull levers/merge); only 1 small key! |
| 8 | **Turtle Rock** | 3 | 3 (1F, B1F, B2F) | Ice Rod | Cooling lava into platforms, warp-tile puzzle network, multi-elevation lava chamber |
| 9 | **Desert Palace** | 5 | 3 (1F–3F) | Sand Rod | Raising sand pillars as bridges/barriers; culminates in exterior Lorule fissure boss |
| 10 | **Ice Ruins** | 3 | **6** (1F–B5F) | Fire Rod + Hookshot | **6-floor vertical shaft**; drop down through stacked ice platforms and loop back up via lifts/wall-merge |

**Key takeaway from ALBW:** ALBW proves that when the item is available from the start (as in a randomizer!), dungeons **do not need** a standardized "find Key 1 -> Lock 1 -> Mini-boss -> Item" first half. They jump straight into a **unique macro-gimmick**, vary wildly in shape (13-floor tower vs. 1-key escort heist vs. 6-floor ice shaft), and stay tight (~10–18 rooms, 1–5 small keys).

---

## 3. 2D Zelda-Likes Survey

### 3.1 Tunic
*Source: ArchipelagoMW/Archipelago (worlds/tunic/locations.py), Rock Paper Shotgun, IGN, r/TunicGame.*
- **Structure:** Seamless isometric world with ~8 dungeon-like zones (West Garden: 23 checks; Ruined Atoll: 17; Beneath the Well: 14; Eastern Vault Fortress: 13; Frog's Domain: 11; Rooted Ziggurat: 11; Great Library: 10; Cathedral: 9; Dark Tomb: 7).
- **Keys & Shortcuts:** Almost zero traditional small-key doors. Instead, uses **Dark Souls-style one-way shortcut ladders/gates**, prayer/obelisk activation, and **knowledge-gated shortcuts** (hidden paths revealed in the in-game manual that were accessible from minute one).
- **Lesson for us:** Shortcuts that connect back to a **central shrine/hub** make 10–15 room spaces feel rich and interconnected without needing 30 rooms or 5 switch gates.

### 3.2 CrossCode
*Source: Official CrossCode Wiki (Temple_Mine, Faj'ro_Temple, Zir'vitar_Temple, So'najiz_Temple, Grand_Krys'kajo, Ku'lero_Temple), r/CrossCode.*
- **Per-dungeon numbers:**
  - **Temple Mine:** 44 rooms, 10 small keys, 1 Master Key, 25 chests.
  - **Faj'ro Temple:** 42 rooms, 9 small keys, 1 Master Key, 20 chests.
  - **Zir'vitar Temple:** 21 rooms, 2 small keys, 5 chests.
  - **So'najiz Temple:** 25 rooms, 5 small keys, 12 chests.
  - **Grand Krys'kajo:** 22 rooms, 2 small keys, 9 chests.
  - **Ku'lero Temple (DLC):** 58 rooms, 3 small keys, 16 chests.
- **Lesson for us (CRITICAL WARNING!):** CrossCode is our **cautionary tale** on room bloat. Even though its puzzles are widely praised as brilliant, its 42–44 room early temples (Temple Mine, Faj'ro Temple) trigger massive **dungeon fatigue** ("85% of rooms have puzzles... you get burnt out"). Notably, the developers themselves cut the mid-game trio (Zir'vitar, So'najiz, Grand Krys'kajo) down to **21–25 rooms**! Our D4–D6 drafts (27, 31, 34 rooms) are marching straight into CrossCode's fatigue zone—with *far fewer* small keys (only 3) and *less* puzzle variety.

### 3.3 Ittle Dew 2
*Source: Siliconera developer interview with Daniel Remar, GameFAQs, r/NintendoSwitch.*
- **Structure:** 8 main dungeons (Pillow Fort, Sand Castle, Art Exhibit, Trash Cave, Flood Basement, Potassium Mine, Boiling Grave, Grand Library) + Secret Shard / Dream World dungeons.
- **Room/Time budget:** Short, ultra-tight (~10–18 rooms; 6–15 minutes per dungeon).
- **Design breakthrough:** Designed so **all 8 dungeons can be beaten in any order** using starting gear (Stick) or upgraded items, with **multiple valid solutions** to puzzles (e.g., Force Wand + Ice Ring + Dynamite combos).
- **Lesson for us:** Tight, 12–18 room dungeons with **layered, multi-tool puzzles** feel *way* more replayable and randomizer-friendly than 30-room linear switch-hunts.

### 3.4 Blossom Tales: The Sleeping King (1) & The Minotaur Prince (2)
*Source: Steam guides, Zelda Dungeon review, Nintendo Life, r/zelda.*
- **Structure:** 4–5 traditional ALTTP-style dungeons per game (~15–28 rooms, 2–5 small keys, mid-dungeon item, boss).
- **What works / what fails:** Praised for charming pacing and crisp early dungeons, but criticized in late dungeons for **padded puzzle rooms** (notably repetitive Simon-Says memory tiles and stretched key-hunts) that slow momentum.

### 3.5 Death's Door
*Source: roseasromeo/DeathsDoorAPWorld, Gameranx, IGN, r/ZeldaLikes.*
- **Structure:** 3 main boss-soul regions with compact dungeons (Ceramic Manor, Mushroom Dungeon, Flooded Fortress, Castle Lockstone), typically 3–4 small keys or 4 "corrupted soul" gates per dungeon, plus a new spell (Fire, Bomb, Hookshot) gained via combat-arena trials.
- **Lesson for us:** Fluid movement + Souls-like shortcut levers make backtracking painless, **but** players specifically call out its **cookie-cutter middle structure** ("collect 4 souls at the end of 4 branching paths to open the big door, get tool, fight boss, rinse and repeat")—the *exact* trap our D2–D6 required-switch escalation falls into!

### 3.6 Hyper Light Drifter, Anodyne, and Eastward
- **Hyper Light Drifter:** 4 directional overworld zones, each hiding 4–8 bite-sized underground module vaults. Zero small keys; pure combat rhythm, visual storytelling, and secret-hunting. Shows that **combat + atmosphere + tight 5–10 min spaces** can carry high replayability without key-door bloat.
- **Anodyne:** ~8 surreal 1-screen-room dungeons (~15–30 rooms, 1–4 small keys) using a single primary tool (the Broom) recontextualized through environmental gimmicks (dust, switches, enemies, surreal spaces). Shows that **environmental gimmicks** can differentiate dungeons even when the player's toolset barely changes.
- **Eastward:** Linear chapter-based dungeons (~10–20 rooms) built around **switching between two characters (John & Sam)** for combat/puzzle synergy. Good pacing and charm, but too linear and low-check-density to serve as a randomizer blueprint.

---

## 4. Sources
- daid/LADXR (Link's Awakening DX Randomizer): https://github.com/daid/LADXR
- Dinopony/ArchipelagoOoS (Oracle of Seasons Archipelago): https://github.com/Dinopony/ArchipelagoOoS
- SenPierre/ArchipelagoOoA (Oracle of Ages Archipelago): https://github.com/SenPierre/ArchipelagoOoA
- eternalcode0/Archipelago (Minish Cap Archipelago): https://github.com/eternalcode0/Archipelago
- ArchipelagoMW/Archipelago (Tunic): https://github.com/ArchipelagoMW/Archipelago
- roseasromeo/DeathsDoorAPWorld: https://github.com/roseasromeo/DeathsDoorAPWorld
- rickfay/z17-randomizer & ALBW-Randomizer-Tracker: https://github.com/rickfay/z17-randomizer
- ZeldaCentral Dungeon Guides (Minish Cap, LA, OoS, OoA, ALBW): https://zeldacentral.com/
- CrossCode Wiki (Temple Mine, Faj'ro, Zir'vitar, So'najiz, Grand Krys'kajo, Ku'lero): https://crosscode.fandom.com/
- Siliconera Ittle Dew 2 Developer Interview: https://www.siliconera.com/ittle-dew-2-developer-talks-complex-dungeon-system/
