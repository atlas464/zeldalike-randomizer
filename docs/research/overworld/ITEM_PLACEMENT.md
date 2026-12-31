# Overworld item placement and overworld puzzles: research

Research for the overworld design rules of our Zelda-like randomizer: an 8x8 scrolling-screen overworld with present, past and future states. All item names are placeholders, and every item check is shuffleable. The original Zelda is left out on purpose.

**Scope note.** Bryce asked for items the player can **see but cannot reach yet** until a certain item, era or route opens them: heart pieces on ledges, chests across water, cracked walls, items visible in another era. This doc calls those **visible-but-gated** placements.

**Context read.** docs/OVERWORLD.md, docs/CORRUPTION_MECHANICS.md, docs/ITEM_DESIGN.md and docs/research/overworld/{SURVEY,PRINCIPLES,GAP_ANALYSIS}.md from origin/main (711246f). The local checkout was behind and diverged, so the files were read with git show and nothing in the repo was changed. A local branch, design/overworld-rules (8c26630, not pushed), already drafts overworld rules OW1–OW18. The candidate rules here use the prefix OP (overworld placement) so they don't clash with those IDs, and each one says how it relates to them.

---

## 1. Data: how many overworld rewards are visible but gated

Method: each game's heart-piece list (or collectible list) was read from a guide, and each entry was classed by how it is reached. "Visible-but-gated" means the reward, or its container, can be seen from a spot the player reaches before they can take it, and taking it needs an item, a route or a state change. Entries that are hidden until dug, bombed or revealed are counted separately as hidden-with-tell or hidden. These classes are my reading of the guide text, not an official category, so treat the counts as approximate.

### 1.1 A Link to the Past: 24 Pieces of Heart

Sources: [Thonky list](https://www.thonky.com/zelda-link-to-the-past/pieces-of-heart), [Zelda Xtreme list](https://www.zeldaxtreme.com/link-to-the-past/hearts/).

| Class | Count | Pieces (Thonky numbering) |
| --- | --- | --- |
| Visible-but-gated, reached through the other world (Magic Mirror) | 7 | 11 Spectacle Rock, 13 Lake Hylia island, 15 grove circle, 17 graveyard ledge, 18 Bumper Cave ledge, 23 invisible bridge, 24 Turtle Rock ledge |
| Visible-but-gated, reached by a route, drop or item in the same world | 5 | 6 desert ledge below Desert Palace, 8 below Zora's Waterfall (Flippers), 10 Death Mountain ledge cave (drop), 12 Pyramid ledge, 14 lumberjack tree ledge |
| Visible obstacle, hidden reward (cracked wall, rocks, bush, drain lever) | 6 | 1 Kakariko well, 2 thieves' hideout, 4 Lost Woods bush, 5 swamp pool, 7 desert cave, 9 Sanctuary rocks |
| Puzzle or task | 3 | 20 stake garden, 21 swamp block puzzle, 22 mirror then blocks |
| Minigame or luck | 2 | 16 digging game, 19 chest game |
| Other | 1 | 3 fifteen-second dash cave |

- **12 of 24 (50%)** are visible-but-gated. **7 of 24 (29%)** need the Magic Mirror and the other world, so the other world is the single biggest key to ALTTP's overworld heart pieces.
- Spectacle Rock: the piece sits on top of the rock, seen from the lower Death Mountain. The route is to warp to the Dark World, stand where the rock is, and use the Mirror to land on top ([Thonky #11](https://www.thonky.com/zelda-link-to-the-past/pieces-of-heart)).
- Lake Hylia island: in the Dark World's Ice Lake, stand in the shallow ring of stones and use the Mirror to land on the Light World islet ([Zelda Xtreme #18](https://www.zeldaxtreme.com/link-to-the-past/hearts/)).
- Zelda Xtreme sums up the pattern: "if a piece is on a ledge or island you can't reach, go to the same spot in the Dark World and use the Mirror."

### 1.2 Link's Awakening

DX has **12** Pieces of Heart and **26** Secret Seashells ([Zelda Central checklist](https://zeldacentral.com/games/links-awakening/100-completion-checklist/)). The Switch remake has **32** heart pieces and **50** seashells ([Nintendo Life](https://www.nintendolife.com/guides/zelda-links-awakening-all-heart-pieces-map-and-locations), [IGN seashells](https://www.ign.com/wikis/the-legend-of-zelda-links-awakening-switch/All_Secret_Seashells_Locations_-_By_Region)).

Switch remake heart pieces, classed from the Nintendo Life list:

| Class | Count | Examples |
| --- | --- | --- |
| Visible across pits or gaps | 4 | 6 pit circle (Feather), 7 line of pits, 11 Pothole Field, 15 cemetery (bombs + dash jump) |
| Visible under water (dive) | 5 | 19 flooded cave, 20 castle moat, 21 tunnel, 22 flooded tunnel, 23 Martha's Bay |
| Visible, reached by hookshot across a chasm | 3 | 25 Mysterious Forest, 27 raft shop cave, 29 Animal Village |
| Visible, reached by a side path or loop | 2 | 17 Animal Village ("loop up and around the houses ... to get the heart piece you will have seen"), 31 mountain side path |
| Cracked wall or cave puzzle | 5 | 8, 9, 16, 18, 30 |
| Minigame, shop or collectible count | 8 | Trendy Game x2, tool shop, fishing x2, seashell mansion, Dampé x2, rapids race |
| Other | 5 | well, open paths, Turtle Rock peak |

- About **14 of 32 (44%)** are visible across a gap, under water or on a ledge. The guide groups them by the item that unlocks them ("Available After Tail Cave", "... After Angler's Tunnel"), which shows the design intent: each new item reopens a batch of earlier spots.
- The Animal Village note is a clean example of layering: the player sees heart piece 17 and reaches it by a loop, and on the way passes a cracked wall that leads to heart piece 29, which needs bombs and the hookshot later.
- Seashells are mostly **hidden-with-tell**: under bushes, buried in dig spots, under boulders, or behind a tree you dash into ("bonk seashells"). LADXR's own tips page lists bonk seashells and the underwater castle heart piece among locations "new players often forget" ([LADXR tips](https://daid.github.io/LADXR/tips.html)).

### 1.3 Oracle of Seasons and Oracle of Ages: 12 Pieces of Heart each

| Game | State-gated pieces | Other fixed pieces | Random sources |
| --- | --- | --- | --- |
| Seasons ([Zelda Central](https://zeldacentral.com/games/oracle-of-seasons/heart-piece-locations/)) | 6 need a season: winter x2, summer x1, spring x2, autumn x1 | 4 (burn a bush, shop, Moblin keep, cracked wall after eruption) | 2 (Maple, Gasha Nut) |
| Ages ([Zelda Central](https://zeldacentral.com/games/oracle-of-ages/heart-piece-locations/)) | 5 in the past, 5 in the present; 2 reached by warping from the other era (Talus Peaks ledge, East Rolling Ridge ledge) | dig, block puzzle, lift stone, burn tree, pits, cracked wall, underwater, shop | 2 (Maple, Gasha Nut) |

- In Seasons, **6 of the 10 fixed pieces** need a specific season, and each of the four seasons gates at least one. The season changes terrain (winter snow, summer drained lake, spring flowers and currents, autumn), so the gate is a visible change to the ground.
- In Ages, the fixed pieces are split evenly between eras, and two are ledges you reach by warping from the matching spot in the other era, the same idea as ALTTP's Mirror.
- GB Studio Central's analysis of Seasons names the memory loop: areas "can be accessed early-on, but within are elements still locked behind a progression item", and the player must "remember where it is and return". It cites the dead-end northern route that shows the second dungeon entrance in the Woods of Winter ([part 1](https://gbstudiocentral.com/spotlight/tloz-the-oracle-of-seasons-part-1/), [part 2](https://gbstudiocentral.com/spotlight/tloz-the-oracle-of-seasons-part-2/)).

### 1.4 The Minish Cap: 44 Pieces of Heart, 100 Kinstone fusions

Source: [Zelda Xtreme heart pieces](https://www.zeldaxtreme.com/minish-cap/heart-pieces/), [Thonky Kinstone list](https://www.thonky.com/zelda-minish-cap/kinstone-fusion).

- The guide's own summary: "Many Pieces of Heart can't be reached until you have a certain item, so if one is out of reach, come back later."
- Shrinking is a placement tool: several pieces sit in Minish-sized caves, behind buildings or up vines that only a tiny Link can climb (for example #16 behind the inn, #41 in a Minish cave under a cliff).
- Kinstone fusions are a remote-trigger placement: fusing with an NPC somewhere changes the world elsewhere. Of the 94 fusion results listed on Thonky, about 25 make a chest appear, about 12 open a tree, 5 grow a beanstalk, 5 drain a pool, 9 spawn a golden enemy, 4 open a crack, and 8 give a Piece of Heart. At least 6 results are described as being in an area that is "for now inaccessible", so the reward can appear before the player can reach it.
- Minigames and collections: Simon's Simulation, the Cucco game, and the last piece for all 136 figurines.

### 1.5 A Link Between Worlds: 28 Pieces of Heart, 100 Maiamai

Sources: [Zelda Central heart pieces](https://zeldacentral.com/games/a-link-between-worlds/heart-piece-locations/), [Nerd Burglars Maiamai](https://nerdburglars.net/gameguides/all-100-lost-maiamai-locations-in-a-link-between-worlds/).

- 18 heart pieces are in Hyrule and 10 in Lorule. At least 9 of 28 list wall merging as a requirement (#3, 4, 5, 10, 13, 16, 18, 23, 24). Wall merging turns cliff faces into paths, so ledges and gaps that look unreachable become routes.
- At least 7 of 28 are minigame or paid rewards (rooster, Rupee Rush x2, Hotfoot, Fortune's Choice, Octoball, Treacherous Tower).
- Maiamai: 100, split 50/50 between Hyrule and Lorule. Many are stuck on walls and freed by merging, others sit in trees (dash), under loose tiles (Tornado Rod) or under water (dive). A chirping sound tells the player one is near, even when it is under a tile or on the back of a wall. Every 10 returned buys an item upgrade, and all 100 give the Great Spin.

### 1.6 Summary table

| Game | Collectible counted | Visible-but-gated share (approx.) | Main gating device |
| --- | --- | --- | --- |
| ALTTP | 24 heart pieces | 12/24 = 50% | Other world + Mirror (7), ledges and routes (5) |
| LA (Switch) | 32 heart pieces | about 14/32 = 44% | Pits, water, chasms |
| LA DX | 26 seashells | low; mostly hidden-with-tell | Bushes, dig spots, boulders |
| OoS | 12 heart pieces | 6/10 fixed need a season | Seasons change terrain |
| OoA | 12 heart pieces | 5 past / 5 present; 2 era-warp ledges | Eras |
| Minish Cap | 44 heart pieces + 100 fusions | "many" need an item (guide) | Shrinking, items, remote fusions |
| ALBW | 28 heart pieces + 100 Maiamai | at least 9/28 need wall merge | Wall merge, Lorule fissures |

Reading: in the comparison games, roughly **40–50% of heart pieces are visible before they can be taken**, and the biggest single gate is often a **world or state change** (ALTTP's other world, the Oracles' seasons and eras), not a single traversal item.

---

## 2. Placement-pattern catalog

| # | Pattern | What the player sees | What opens it | Concrete examples |
| --- | --- | --- | --- | --- |
| P1 | **Ledge view** | A reward on a raised ledge, seen from below or from a lower path | A drop from above, a climb, a glide, or a route from the other side | ALTTP desert ledge below Desert Palace, Death Mountain ledge cave, Pyramid ledge ([Thonky](https://www.thonky.com/zelda-link-to-the-past/pieces-of-heart)); LA Turtle Rock peak ([Nintendo Life](https://www.nintendolife.com/guides/zelda-links-awakening-all-heart-pieces-map-and-locations)) |
| P2 | **Across the gap or water** | A reward on an island, across pits or across a chasm | Swim, raft, jump, hookshot, glide | ALTTP Lake Hylia island; LA pit circle on Koholint Prairie (Feather), castle moat (dive), Mysterious Forest hookshot chasm ([Nintendo Life](https://www.nintendolife.com/guides/zelda-links-awakening-all-heart-pieces-map-and-locations)); OoS Spool Swamp island in spring |
| P3 | **Breakable, burnable or liftable obstacle** | A cracked wall, cracked rock, burnable bush, odd rocks or a heavy stone | Bombs, fire, dash, bracelet | ALTTP cracked walls in the Kakariko well and thieves' hideout; OoS Horon Village ledge bush burned with Ember Seeds; OoA Deku Forest lone tree burned, Yoll Graveyard stone lifted ([OoS](https://zeldacentral.com/games/oracle-of-seasons/heart-piece-locations/), [OoA](https://zeldacentral.com/games/oracle-of-ages/heart-piece-locations/)) |
| P4 | **Other-era or other-world view** | A reward at a grid position that is unreachable in this state | Travel to the other state and come back at that spot, or change the state | ALTTP Spectacle Rock, Lake Hylia islet, graveyard ledge, Turtle Rock ledge (Mirror); OoA Talus Peaks ledge and East Rolling Ridge ledge (warp from the past); OoS Eyeglass Lake drained in summer ([OoS](https://zeldacentral.com/games/oracle-of-seasons/heart-piece-locations/)) |
| P5 | **Secret dig, bonk or hidden drop** | A tell only: odd bush, soft soil, lone tree, suspicious wall | Shovel, dash, bombs; sometimes no tell at all | LA seashells under bushes, dug by owl statues, bonk trees ([Zelda Central](https://zeldacentral.com/games/links-awakening/100-completion-checklist/)); ALTTP Lost Woods center bush; Minish Cap bomb spots between trees on Mt. Crenel |
| P6 | **Environmental or block puzzle on the overworld** | A small puzzle space: blocks, stakes, levers, drains | Solving it, sometimes with an item | ALTTP swamp block puzzle, stake garden (Hammer), Swamp Ruins lever draining the pool; OoA Maku Road block room ([OoA](https://zeldacentral.com/games/oracle-of-ages/heart-piece-locations/)) |
| P7 | **Minigame or skill challenge** | A game booth, race or timed cave | Payment plus skill | ALTTP digging game and chest game; LA Trendy Game, fishing, rapids race under 40 s; ALBW Rupee Rush, Hotfoot ([ALBW](https://zeldacentral.com/games/a-link-between-worlds/heart-piece-locations/)) |
| P8 | **Shop** | Items on a counter with prices | Currency | LA tool shop heart piece (200 rupees); OoA hidden shop (500 rupees); OoS Subrosian Market |
| P9 | **NPC trade or chained trading sequence** | An NPC who wants something | Carrying the right trade item, often across the map or eras | LA 14-step chain from Yoshi Doll to Magnifying Lens, which is required to finish ([Zelda Xtreme](https://www.zeldaxtreme.com/links-awakening/trading-sequence/)); OoA 12-step chain across past and present ending in the Noble Sword ([Zelda Central](https://zeldacentral.com/games/oracle-of-ages/trading-sequence/)) |
| P10 | **Collectible set with milestone rewards** | Many small pickups spread over the map | Finding enough of them | LA Secret Seashells (sword at 20, heart piece at 5); ALBW Maiamai (upgrade every 10); Minish Cap figurines |
| P11 | **Remote trigger** | Nothing at the reward site until a trigger elsewhere fires | A fusion, switch or event somewhere else | Minish Cap Kinstone fusions: chests appear, trees open, beanstalks grow, pools drain ([Thonky](https://www.thonky.com/zelda-minish-cap/kinstone-fusion)) |
| P12 | **Scale or form change** | Small holes, cracks, paths behind buildings | Shrinking or a form | Minish Cap Minish portals and tiny caves ([Zelda Xtreme](https://www.zeldaxtreme.com/minish-cap/heart-pieces/)); ALBW wall merge along cliff faces |
| P13 | **Side path or loop around** | A reward seen from one side, reached by walking around | Knowing or finding the loop; sometimes an item | LA Animal Village heart piece 17, reached by looping behind the houses ([Nintendo Life](https://www.nintendolife.com/guides/zelda-links-awakening-all-heart-pieces-map-and-locations)) |
| P14 | **Dungeon exit onto an overworld ledge** | An outside ledge reached only from inside a dungeon | Progress inside the dungeon, sometimes plus a state change | ALTTP Turtle Rock outside ledge (#24); LA Turtle Rock peak (#32) |

---

## 3. Findings by topic

### 3.1 "Seen early, gotten late"

- The comparison games show rewards early and often. About half of ALTTP's and the LA remake's heart pieces are visible before they can be taken (section 1).
- **How far ahead to show.** In a scrolling-screen game the natural unit is the screen. ALTTP's Spectacle Rock piece is seen from the lower mountain on the same or a neighboring screen; LA's Animal Village piece is seen from the path beside it. Hyper Light Drifter's level designer describes a room where the player could see the exit, and on a different level above it an important item they wanted, so the player knows roughly which direction to explore ([Lisa Brown GDC talk, transcript](https://indienova.com/indie-game-development/dc17-lisa-brown-applying-3d-level-design-to-2d-hyper-light-drifter/)). Showing a reward from the same screen or the next screen keeps the link between sight and memory.
- **How many per region.** Our earlier gap analysis found one retroactive hook per later dungeon item, and a default of two come-back spots per region. The comparison games cluster: LA groups heart pieces by the item that unlocks them, so one item reopens two to six earlier spots at once (section 1.2).
- **Layering.** LA's Animal Village shows a reachable heart piece next to a cracked wall for a later one. A spot can hold a near reward and a far reward.

### 3.2 Overworld puzzle types that work

- **Block and push puzzles** in small caves off the overworld (ALTTP swamp, OoA Maku Road).
- **Switch and lever puzzles** that change the outside (ALTTP Swamp Ruins lever drains the pool).
- **State puzzles**: seasons (OoS), eras (OoA), worlds (ALTTP). The puzzle is choosing where and when to change state.
- **Timed challenges**: ALTTP 15-second cave, LA rapids race.
- **Light and dark**: ALTTP needs a lamp in dark caves; our Mosslight Spores hook (dark hollow) fits here.
- **Environmental**: draining, freezing, burning, flooding. OoS summer drains Eyeglass Lake; our Emberseed thaw of the Frozen Tarn fits.
- Ittle Dew 2 shows the risk: its overworld puzzles can be solved with the starting stick or with later items, but a reviewer found "dead-ends you just can't know are dead-ends, never knowing if you're stuck because you're being dumb, or because you don't have the ability to create extra blocks yet" ([Rock Paper Shotgun](https://www.rockpapershotgun.com/ittle-dew-2-review)). A gate must tell the player it is a gate.

### 3.3 Readable hints and tells, and fairness

- Tunic's Andrew Shouldice describes the bombable wall as a lesson: finding one tells the player "there are vulnerable walls in this world", so every wall becomes a question ([Game Developer interview](https://www.gamedeveloper.com/design/tunic-interview)). A tell teaches a rule that applies everywhere.
- Tunic also uses viewpoint: a secret passage may be hidden from one side and understood when the player comes back to it from the other end (programmer Eric Billingsley, same interview).
- Readable gate checklist, from a metroidvania design explainer: the obstacle is recognizably intentional, similar obstacles behave the same way, the payoff is understandable, and the player learns the ability before it is demanded repeatedly ([RottenWifi](https://rottenwifi.com/what-makes-a-metroidvania-backtracking-ability-gates-and-map-design-explained/)).
- ALBW gives Maiamai an audio tell (chirping) when they are hidden under tiles or on walls.
- Fairness fails when a gate has no tell (Ittle Dew 2), or when a hidden reward has no tell and no hint. LADXR lists easily forgotten hidden spots, which shows hidden spots cost players time.

### 3.4 Reward mix and density

- Currency is a weak reward. Our plan has 15 of 38 checks as currency. The comparison games use heart pieces and upgrade collectibles (seashells, Maiamai).
- Density: our earlier survey put LA DX at about 0.3 overworld checks per screen and the Oracles at 0.2–0.3; draft OW8 proposes 0.4–0.7 per screen per state.
- Minigames and luck rewards exist but are a small share in ALTTP (2 of 24), and larger in the LA remake and ALBW. Luck rewards (digging game, chest game, Maple, Gasha Nuts) are disliked when they take many tries (Zelda Xtreme: "can take a while").

### 3.5 One item reopening many earlier spots

- LA's guide is organized by unlock item: the Feather opens 2 heart pieces, the Power Bracelet 5, the Pegasus Boots 6, the Flippers 5, and the Hookshot most of the rest. Each item is a payoff across the map.
- ALTTP's Mirror opens 7 heart pieces spread across the map.
- Minish Cap's shrinking and Kinstones reopen spots across regions.
- Death's Door: "Many of them will require backtracking to early areas after you unlock certain abilities, like the hookshot", and one collectible "you can see ... as you walk on a bridge" but needs the bomb ability from another room ([Polygon](https://www.polygon.com/deaths-door-guide/22618595/shiny-things-collectables-items-locations-map-list/)).

### 3.6 Randomizer implications

- **Visible standing items show their contents.** In Archipelago's ALTTP world, the ROM patch writes each location's item code, and standing overworld items (Spectacle Rock at 0x180140, Floating Island, Desert Ledge, Lake Hylia Island, Sunken Treasure, Bumper Cave Ledge, Pyramid, Zora's Ledge, Flute Spot) are drawn with the sprite of the item placed there. Items from another game show a generic sprite (Power Star), and traps are disguised as nothing ([Archipelago worlds/alttp Rom.py and Regions.py](https://github.com/ArchipelagoMW/Archipelago/tree/main/worlds/alttp)).
- **LADXR does the same for Link's Awakening.** Heart pieces and seashells are treated as dropped items, and the patch loads the placed item's type and renders it with the chest-item sprite table, so a visible heart piece or seashell shows what it holds ([LADXR locations/heartPiece.py, locations/seashell.py, patches/bank3e.asm/chest.asm](https://github.com/daid/LADXR)).
- **Trackers mark "visible but not obtainable".** The ALTTPR tracker legend has an orange state: "Visible/reachable but cannot obtain yet". Its notes say Spectacle Rock is "Always visible from left side DM", Desert West Ledge is "Always visible with LW access", and Bumper Cave Ledge is a "DW check, always visible" ([ALTTPR tracker logic reference](https://github-wiki-see.page/m/hutchch/ALTTPR-Tracker/wiki/Logic-Reference)). So randomizer logic already separates seeing a check from taking it.
- **Pedestals give text hints.** Archipelago gives the Master Sword pedestal and the tablets hint text describing the item placed there.
- **Hints.** LADXR and Archipelago LA put hints in owl statues and hint books (38 hint sources in Archipelago LA) ([Archipelago LA DX wiki](https://archipelago.miraheze.org/wiki/Links_Awakening_DX)).
- **Logic clarity.** LADXR lists alternate solutions explicitly, for example the forest heart piece needs "Boomerang, Feather, Hookshot or Rooster", and some connections are one-way ([LADXR logic/overworld.py](https://github.com/daid/LADXR)). Archipelago Tunic leaves bushes out of logic because the player can pass them in several ways ([Archipelago Tunic](https://archipelago.gg/games/TUNIC/info/en)).
- **Lesson for us.** If a check is visible, the player will plan around what they see. In a shuffle, a visible check should show its contents, or show a clear "unknown" marker, and never show a misleading vanilla sprite.

---

## 4. Candidate rules (OP1–OP16)

Draft rules for Bryce to accept, change or reject. Format follows docs/DUNGEON_RULES.md: imperative rule, rationale with evidence, designer check. Numbers marked **Default** are proposals. All item names are placeholders.

### Visibility and "seen early, gotten late"

#### **OP1. Show the reward, not only the gate**
For every visible-but-gated check, the reward or its container (chest, pedestal, glint) is drawn in the world and can be seen from a place the player reaches before the gate opens.
- *Rationale:* About 50% of ALTTP's heart pieces and about 44% of the LA remake's are visible before they can be taken (section 1); I3 says show the gate before the key, and this extends it to showing the prize.
- *Check:* For each gated check, name the screen and position the player stands on to see it, and confirm that spot is reachable before the gate opens.

#### **OP2. Keep the viewing spot close**
**Default:** the viewing spot is on the same screen as the reward or on a neighboring screen, and the reward is not hidden behind terrain from that spot.
- *Rationale:* Spectacle Rock is seen from the lower mountain, and LA's Animal Village piece is seen from the path beside it; Hyper Light Drifter uses a visible item on another level to point the player roughly which direction to explore.
- *Check:* Measure the screen distance from viewing spot to reward (at most 1).

#### **OP3. Give every region several visible come-back spots**
**Default:** each region in each state has at least 3 visible-but-gated checks, gated by at least 2 different items or states. This answers open question 9 in OVERWORLD.md (default two).
- *Rationale:* LA unlocks heart pieces in batches of 2–6 per item; our plan has one hook per later dungeon item (GAP_ANALYSIS section 4).
- *Check:* Count visible-but-gated checks and distinct gates per region and state.

#### **OP4. Make each item reopen several earlier spots**
**Default:** every logic-key item, dungeon or overworld, opens at least 3 overworld checks across at least 2 regions, counting all states, and at least one of them is near the start area.
- *Rationale:* LA groups unlocks by item; ALTTP's Mirror opens 7 heart pieces; Death's Door sends players back to early areas after new abilities.
- *Check:* For each logic-key item, list the overworld checks it opens (at least 3, at least 2 regions, at least 1 near the start).

### Gates and tells

#### **OP5. Make every gate readable**
Each gate type has one consistent look (cracked wall, burnable bush, deep water, high ledge, soft soil, fog, ice, dark), used the same way everywhere, and the look hints at the kind of item that opens it.
- *Rationale:* Tunic's Shouldice: one bombable wall teaches that "there are vulnerable walls in this world"; readable gates are recognizable, consistent and have an understandable payoff (RottenWifi).
- *Check:* Build a gate-look table: one look per gate type, no look shared by two gate types. Walk each region and confirm every gate matches the table.

#### **OP6. Never leave a dead end unreadable**
A blocked path shows whether it is blocked by an item, a state or nothing. If a puzzle needs a later item, the missing piece is visible (a gap where a block should go, a target, a socket).
- *Rationale:* Ittle Dew 2 players hit "dead-ends you just can't know are dead-ends", unsure whether they lacked an ability they had never seen.
- *Check:* For each dead end, write what tells the player why it is blocked. A dead end with no tell fails.

#### **OP7. Give hidden rewards a tell or a hint**
**Default:** a hidden reward (dig spot, bonk tree, secret cave) has a visible tell, an audio tell, or a hint from an NPC, sign or map. At most a small share (**Default:** 10% of a state's checks) may be fully hidden, and none of those may hold a progression item in logic.
- *Rationale:* LA seashells hide under odd bushes and dig spots; ALBW's Maiamai chirp when near; LADXR lists hidden spots players forget.
- *Check:* For each hidden check, name its tell or hint. Count fully hidden checks (at most 10%).

### Eras

#### **OP8. Use other-era views**
**Default:** each region has at least one check that is visible in one era and taken from the same grid position, or a neighboring one, in another era.
- *Rationale:* 7 of ALTTP's 24 heart pieces use the other world and the Mirror; OoA has era-warp ledges; OW3 asks for a visible reason to revisit a place in another era.
- *Check:* List the other-era view checks per region (at least 1), with the viewing era and the taking era.

#### **OP9. Show era differences at the spot itself**
When an era changes a route, the change is visible at the spot: a bridge standing in the past and broken in the present, lower water, a sealed entrance.
- *Rationale:* OW2 requires route changes between eras; ALTTP's worlds differ in cliffs, ledges and water, and comparing them is the navigation puzzle.
- *Check:* For each era route change, name what the player sees at the spot in each era.

### Puzzles and rewards

#### **OP10. Put small puzzles on the overworld**
**Default:** each region has at least one overworld puzzle (block, switch, drain, timed, state or environmental) that guards an optional check, and its solution is visible or deducible from the screen.
- *Rationale:* ALTTP's swamp block puzzle, stake garden and Swamp Ruins lever; OoA's Maku Road block room.
- *Check:* List overworld puzzles per region (at least 1) and the check each guards.

#### **OP11. Mix placement patterns**
**Default:** each state uses at least 6 of the catalog patterns (section 2), and no single pattern holds more than about a quarter of the state's gated checks.
- *Rationale:* 8 of our 38 checks are River Raft island checks, one pattern on similar islands (GAP_ANALYSIS section 4).
- *Check:* Tag each gated check with a pattern; count patterns used (at least 6) and the largest share (at most 25%).

#### **OP12. Keep luck and paid rewards rare**
**Default:** minigame, luck and paid checks together are at most 10% of a state's checks, and no luck check holds a progression item in logic.
- *Rationale:* ALTTP's luck pieces "can take a while"; minigames are a small share in ALTTP (2 of 24).
- *Check:* Count minigame, luck and paid checks per state (at most 10%).

#### **OP13. Reward chains with a clear end**
If a trading sequence or collectible set is used, each step names or hints at who wants the item, and the final reward is worth the chain.
- *Rationale:* LA's 14-step chain ends in the Magnifying Lens, needed to finish; OoA's 12-step chain crosses eras and ends in the Noble Sword; LA seashells and ALBW Maiamai pay upgrades.
- *Check:* For each chain step, name the hint that points to the next step; name the final reward.

### Randomizer

#### **OP14. Show what a visible check holds**
A visible check shows the sprite of the item placed there in this seed. If an item has no sprite, it shows one neutral "unknown" sprite. A visible check never shows its vanilla contents after a shuffle.
- *Rationale:* Archipelago ALTTP draws standing items with the placed item's sprite and uses one generic sprite for foreign items; LADXR renders heart pieces and seashells with the placed item's sprite.
- *Check:* For each visible check type, confirm the drawn sprite follows the placed item, and list items that fall back to the neutral sprite.

#### **OP15. Separate seeing from taking in logic**
Each check records its viewing spot and its taking requirement separately. Logic uses only the taking requirement. A check that can be seen but not taken is never treated as reachable.
- *Rationale:* The ALTTPR tracker marks checks "Visible/reachable but cannot obtain yet" in orange, and notes which ledge checks are always visible.
- *Check:* The check table has a viewing-spot column and a required-logic column; confirm no logic rule uses visibility as reachability.

#### **OP16. Write every alternate solution into logic**
If a visible check can be taken in more than one way (another item, another era, a skill skip that is allowed), list every way. Skill skips stay optional (I9).
- *Rationale:* LADXR lists alternatives such as "Boomerang, Feather, Hookshot or Rooster" for one heart piece; Archipelago Tunic leaves bushes out of logic because several tools pass them.
- *Check:* For each check, list all solutions the game allows and confirm logic accepts each one.

---

## 5. Gap analysis against our OVERWORLD.md

Compared with origin/main OVERWORLD.md, and with the draft OW1–OW18 on design/overworld-rules.

| # | Gap | Evidence in our docs | Candidate rule |
| --- | --- | --- | --- |
| 1 | Checks are not marked visible or hidden. The plan says hooks are "visible early and marked by a landmark", but the check table has no visibility column. | OVERWORLD.md check table and retroactive hooks | OP1, OP15 |
| 2 | No viewing spots. Nothing says from where the player sees a gated check. | Same | OP2 |
| 3 | Too few come-back spots per item: one hook per later dungeon item; under-explored default is two per region. | OVERWORLD.md retroactive progression; open question 9 | OP3, OP4 |
| 4 | No other-era views. No check is described as seen in one era and taken in another. | OVERWORLD.md is single-state; OW3 on the draft branch asks for visible era reasons but not for visible rewards across eras | OP8, OP9 |
| 5 | No gate-look table. Landmarks are listed for hooks, but there is no rule that each gate type has one consistent look. | OVERWORLD.md hook landmarks | OP5, OP6 |
| 6 | Reward mix is thin: 15 of 38 checks are currency; no collectible set, trading sequence or minigame. | OVERWORLD.md check table | OP11, OP12, OP13; draft OW7 |
| 7 | One pattern dominates: 8 River Raft island checks. | OVERWORLD.md check table | OP11; draft OW9 |
| 8 | No overworld puzzle types are named (blocks, switches, drains, timed). | OVERWORLD.md | OP10 |
| 9 | No randomizer display rule for visible checks: nothing says whether a shuffled visible item shows its contents. | OVERWORLD.md logic notes | OP14 |
| 10 | Alternate solutions are not listed per check. | OVERWORLD.md logic notes list one direct gate per check | OP16 |

What our plan already does well: the nine retroactive hooks each have a landmark, the seed-zero homes put items after their teaching obstacle (I3), and the draft OW3, OW9 and OW10 already cover visible era reasons, spread of gates and sightlines. The OP rules add the placement detail those drafts leave open.

---

## 6. Sources

- ALTTP heart pieces: https://www.thonky.com/zelda-link-to-the-past/pieces-of-heart , https://www.zeldaxtreme.com/link-to-the-past/hearts/
- Link's Awakening: https://www.nintendolife.com/guides/zelda-links-awakening-all-heart-pieces-map-and-locations , https://zeldacentral.com/games/links-awakening/100-completion-checklist/ , https://www.ign.com/wikis/the-legend-of-zelda-links-awakening-switch/All_Secret_Seashells_Locations_-_By_Region , https://www.zeldaxtreme.com/links-awakening/trading-sequence/
- Oracles: https://zeldacentral.com/games/oracle-of-seasons/heart-piece-locations/ , https://zeldacentral.com/games/oracle-of-ages/heart-piece-locations/ , https://zeldacentral.com/games/oracle-of-ages/trading-sequence/ , https://gbstudiocentral.com/spotlight/tloz-the-oracle-of-seasons-part-1/ , https://gbstudiocentral.com/spotlight/tloz-the-oracle-of-seasons-part-2/
- Minish Cap: https://www.zeldaxtreme.com/minish-cap/heart-pieces/ , https://www.thonky.com/zelda-minish-cap/kinstone-fusion
- ALBW: https://zeldacentral.com/games/a-link-between-worlds/heart-piece-locations/ , https://nerdburglars.net/gameguides/all-100-lost-maiamai-locations-in-a-link-between-worlds/
- Randomizers: https://github.com/ArchipelagoMW/Archipelago/tree/main/worlds/alttp , https://github-wiki-see.page/m/hutchch/ALTTPR-Tracker/wiki/Logic-Reference , https://github.com/daid/LADXR , https://daid.github.io/LADXR/tips.html , https://archipelago.miraheze.org/wiki/Links_Awakening_DX , https://archipelago.gg/games/TUNIC/info/en
- Indie games and design: https://www.gamedeveloper.com/design/tunic-interview , https://www.vg247.com/tunic-secrets-andrew-shouldice-interview , https://indienova.com/indie-game-development/dc17-lisa-brown-applying-3d-level-design-to-2d-hyper-light-drifter/ , https://www.polygon.com/deaths-door-guide/22618595/shiny-things-collectables-items-locations-map-list/ , https://www.nme.com/features/acid-nerve-developers-david-fenn-and-mark-foster-on-making-deaths-door-3203321 , https://www.rockpapershotgun.com/ittle-dew-2-review , https://ludosity.fandom.com/wiki/Ittle_Dew_2 , https://www.nintendolife.com/reviews/switch-eshop/blossom-tales-ii-the-minotaur-prince , https://rottenwifi.com/what-makes-a-metroidvania-backtracking-ability-gates-and-map-design-explained/

Limits: no video was watched. Indie coverage rests on interviews, reviews and guides, and gave less placement-level detail than the Zelda guides. Visible-but-gated counts are my classification of guide text.
