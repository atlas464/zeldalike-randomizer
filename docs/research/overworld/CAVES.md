# Caves: research and draft rulebook for connector interiors

> **Note (Dec 30, 2026):** On Dec 30, 2026, Bryce chose "Underways" as the working name for in-game reference, superseding "caves" from earlier that day. The name may change later, and an Underway need not be a literal cave. The rulebook is [docs/UNDERWAYS.md](../../UNDERWAYS.md), which uses `UW1`–`UW22`. Each of those rules corresponds to the draft rule with the same number among the `CV1`–`CV22` rules in this research file; where wording differs, the rulebook takes precedence.

Research and draft rules for "caves": small interior spaces that are neither dungeons nor overworld, and that can also connect different parts of the overworld. Compiled Dec 30, 2026. The original Zelda is left out, as asked. Nothing in the repo was changed.

**Status:** draft for Bryce to review. Nothing here is final. All item names are placeholders. Rule IDs \`CV1\`–\`CV22\` are draft IDs.

**Repo context read:** \`docs/OVERWORLD.md\`, \`docs/CORRUPTION_MECHANICS.md\`, \`docs/DUNGEON_RULES.md\`, \`docs/ITEM_DESIGN.md\` and \`docs/research/overworld/*.md\` at \`origin/main\` (\`711246f\`). The local checkout was behind and was not pulled. The unmerged local branch \`design/overworld-rules\` (\`8c26630\`) holds draft overworld rules \`OW1\`–\`OW18\` and three rough three-state concepts. This doc lines its rules up with those drafts.

Confidence tags: **[src]** read from a cited source or data file. **[derived]** counted or computed from source data. **[est]** my estimate. Treat [est] numbers as rough.

---

## 1. Summary

- **Caves are common, and most are small.** In ALTTP's entrance-randomizer data, the two worlds hold **68 single-entrance cave doors** and **12 multi-exit connector caves** (24 mouths), plus 5 one-way drop caves. [derived from Archipelago ALTTP entrance data]
- **Most single caves hold no shuffleable check.** Of the 68 single-entrance doors, about 24 lead to a check. The rest are shops, fairy fountains, hint NPCs, mini-games, or houses the randomizer itself labels "a boring house". [derived]
- **Connectors carry the routing value.** ALTTP's 12 connector caves hold 16 checks between them, but 7 of those are in one cave (Paradox Cave). Their main job is linking ledges, regions and, across worlds, the Light and Dark Worlds. [derived]
- **Good caves show their promise early.** The reward, or a hint of it, is visible or signposted from the entrance. The puzzle is short and self-contained. The cave has one clear identity: a puzzle, a fight, a shortcut, a shop or a rest. ALBW's Treasure Hunter caves put a hint-giving NPC at the door. BotW shrines show their state on the outside.
- **Bad caves are empty, padded, or unreadable.** ALTTP has houses with nothing in them. Ittle Dew 2 players complained about "dead-ends you just can't know are dead-ends". In entrance shuffle, players get lost when exits stop matching entrances, and one-way exits can strand them.
- **For our game,** caves are the natural place for Bryce's "items you can see but can't reach yet" and for links between regions and eras. The proposed budget is **about 40 cave interiors across the three states**, holding **about 42 shuffleable checks**, with **8 connector interiors** whose exits are listed for entrance shuffle.

---

## 2. Data: how many caves, how big, how many checks

### 2.1 A Link to the Past, counted from Archipelago's ALTTP entrance data

Source files: \`worlds/alttp/EntranceShuffle.py\` (entrance and exit lists) and \`worlds/alttp/Regions.py\` (cave regions, their hint labels and their check lists), ArchipelagoMW/Archipelago, main branch, read Dec 30, 2026. [src]

**Entrance pools used by the entrance randomizer** [derived]

| Pool | Count | Members |
| --- | --- | --- |
| Light World multi-exit cave mouths | 14 | Elder House E/W, Two Brothers House E/W, Old Man Cave (West), Old Man House (Bottom), Death Mountain Return Cave (West), Paradox Cave ×3, Fairy Ascension Cave ×2, Spiral Cave ×2 |
| Death Mountain multi-exit cave mouths | 6 | Old Man Cave (East), Old Man House (Top), Death Mountain Return Cave (East), Spectacle Rock Cave ×3 |
| Dark World multi-exit cave mouths | 4 | Bumper Cave (Bottom), Superbunny Cave Top/Bottom, Hookshot Cave |
| **Connector cave mouths, total** | **24** | |
| Light World single-entrance cave doors | 40 | includes houses, shops, fairy caves, mini-games |
| Dark World single-entrance cave doors | 28 | includes hint caves, shops, fairy caves |
| **Single-entrance cave doors, total** | **68** | |

**Connector interiors (multi-exit caves), 12 in total** [derived]

| Connector cave | Exits | Checks inside | Notes |
| --- | --- | --- | --- |
| Elder House (Kakariko) | 2 | 0 | Village shortcut through a house |
| Two Brothers House | 2 | 0 | East door leads to the Maze Race ledge; the west wall must be bombed |
| Old Man Cave | 2 | 1 (Old Man) | Links the Light World foot of Death Mountain to the mountain |
| Old Man House | 2 | 0 | Mountain passage |
| Death Mountain Return Cave | 2 | 0 | Links the mountain to the Return Ledge |
| Spectacle Rock Cave | 3 | 1 | Three mouths on Death Mountain, with drop holes between levels |
| Paradox Cave | 3 | 7 | The big chest cave; also holds a shop |
| Spiral Cave | 2 | 1 | Drop from top to bottom |
| Fairy Ascension Cave | 2 | 0 | Climb between plateau and ledge |
| Bumper Cave | 2 | 0 | One-way in practice: the top exit lands on Bumper Cave Ledge, which cannot be climbed back up |
| Superbunny Cave | 2 | 2 | Dark Death Mountain |
| Hookshot Cave | 2 | 4 | The back entrance is a separate mouth; a bomb wall splits the interior |

Connector interiors hold **16 checks** in total. Six of the 12 hold none. [derived]

**One-way drop caves, 5** [derived]: Kakariko Well (5 checks), Lost Woods Hideout (1), Lumberjack Tree (1), Bat Cave (1, Magic Bat), North Fairy Cave (0). The hero drops in from a hole or stump and leaves by a cave mouth. Hyrule Castle's secret passage is a similar drop-exit route but belongs to the castle.

**Single-entrance interiors by the randomizer's own hint label** [derived]

| Kind (hint label) | Interiors | Checks |
| --- | --- | --- |
| Five-item bounty rooms (Blind's Hideout, Mini Moldorm Cave, Hype Cave) | 3 | 15 |
| Two-chest caves (Waterfall of Wishing, Pyramid Fairy, Mire Shed) | 3 | 6 |
| One-chest caves (King's Tomb, Aginah, Ice Rod Cave, Bonk Rock Cave) | 4 | 4 |
| Caves with an item (Cave 45, Graveyard Cave, Checkerboard Cave, Peg Cave) | 4 | 4 |
| Challenge or special caves (Spike Cave, Mimic Cave) | 2 | 2 |
| Houses and huts with checks (Sahasrahla 4, Blacksmith 2, Chicken House, Sick Kid, Brewery, C-shaped House, Library, Link's House, Tavern, Dam 2) | 10 | 16 |
| Shops and upgrades (Potion Shop, Capacity Upgrade, Chest Game) | 3 | 3 |
| Shops with no vanilla check (8 common shops, bomb shop, bomb hut, Red Shield Shop) | 11 | 0 |
| Fairy fountains (includes Long Fairy Cave and Hookshot Fairy) | 10 | 0 |
| Hint NPCs and storytellers (fortune tellers, hint caves, spike-hint cave) | 9 | 0 |
| Mini-games (2 gamble games, archery) | 3 | 0 |
| "Boring" houses and empty caves (Snitch Lady ×2, Lumberjack House, Bush Covered House, Good Bee Cave, 20 and 50 Rupee caves) | 7 | 0 |

Reading: about **24 of the 68** single-entrance doors lead to at least one check. About **7** are plainly empty, and the randomizer labels three of them "a boring house". The rest give a service: healing, shopping, hints or a game. [derived]

**Checks:** Archipelago lists 76 cave locations in total, including connector and drop caves. [derived; matches the overworld survey's "76 cave locations"]

**Size** [est]: most ALTTP single caves are one underworld room. A few run to 2–3 rooms (Kakariko Well, Spike Cave). Connector caves run about 2–6 rooms; Paradox Cave is the largest. I did not measure room counts from maps, so these sizes are estimates.

### 2.2 Other games

| Game | Cave-like content | Size and checks | Connector role |
| --- | --- | --- | --- |
| **Link's Awakening** | Many short caves and passages; Moblin Cave (a mini-dungeon with King Moblin and BowWow); Manbo's cave (fast-travel teacher); Bird Key cave [src] | Caves of 1–3 screens are common; heart pieces sit in sealed, flooded and bomb-wall caves [src LA heart piece guides] | Tal Tal mountain caves chain together: "go through the cave… go west and into the next cave", linking ledges and exits on the mountain [src Thonky] |
| **Oracle of Seasons** | Subrosia, an underground land reached by **6 portals** spread over Holodrum; season-gated caves [src] | Subrosia is a whole sub-world, not a cave | The 6 portals make Subrosia a transit layer: "some are easier to reach from another entrance" [src] |
| **Oracle of Ages** | Era-specific caves (West Lynna cave in the past, Goron cave bomb wall in the present); Moonlit Grotto is a dungeon [src] | 1–2 rooms per cave [est] | Time portals link eras; caves differ by era |
| **Minish Cap** | Minish-sized interiors entered from stumps, pots and rocks: at least 16 stumps and 8 Hyrule Town pots [src] | Small; many hold Kinstone fusions or heart pieces | The Mole Mitts cave at Lake Hylia "comes out at Lon Lon Ranch"; dungeon portal pairs are shortcuts [src] |
| **A Link Between Worlds** | Many small caves holding heart pieces; **7 Treasure Hunter caves** (5 Hyrule, 2 Lorule) [src]; rental-item caves such as the Big Bomb Flower cave | Treasure Hunter caves are "optional miniature dungeons" with "elaborated puzzles and often platforming"; each ends in a big rupee, with some rupees on the way [src] | Caves and fissures link Hyrule and Lorule ledges |
| **Ittle Dew 2** | Optional caves, "transport caves" that move the player across the island, and 15 Portal Worlds (optional challenge areas) behind concealed caves [src] | Upgrade chests and crayons | Transport caves are connectors |
| **Hyper Light Drifter** | Compact underground vaults, 4–8 modules per zone [src, our 2D dungeon survey] | Module pickups | Elevators link hidden regions |
| **Breath of the Wild** (3D contrast) | 120 shrines | Self-contained; "gameplay length does not usually exceed seven minutes"; introduce, reinforce, twist; usually one hidden chest [src] | Shrines double as fast-travel points |

### 2.3 Community writing on entrance shuffle

- ALTTPR's entrance modes grow step by step. *Simple* shuffles single-entrance caves among themselves and multi-entrance caves among themselves, and "two-entrance caves remain connected together via a two-entrance cave". *Restricted* mixes caves with each other. *Crossed* lets multi-entrance caves lead to the other world. *Insanity* decouples exits: "exiting the way you entered will take you somewhere entirely different", but "Single-Entrance Caves still exit to where you came in." [src ALTTPR wiki, archived]
- Trackers treat connectors as routing facts. "A connector is a pair of entrances linked together… the tracker treats both ends as physically reachable — granting access to the overworld region surrounding each entrance." Players mark entrances by hand, and can mark them as "junk, dark caves" or pin them to revisit. [src tracker wiki]
- One player's complaint about Insanity mode: "every bombed cave, hell every cave I enter inevitably leads to that one cave exit that you can't hop down from in the dark world… No mirror." [src r/alttpr] One-way exits plus decoupled exits cause the stranding.
- The Oracles randomizer notes that "each dungeon can only have one exit" under its entrance shuffle, and it added dormant portals "in order to prevent softlocks". [src, via PRINCIPLES 3.3]

---

## 3. Taxonomy of caves

| # | Type | Exits | Typical size | Typical checks | Examples |
| --- | --- | --- | --- | --- | --- |
| T1 | **Single-room item cave** | 1 | 1 room | 1 (sometimes 2) | ALTTP Ice Rod Cave, Cave 45; ALBW waterfall cave |
| T2 | **Mini-puzzle cave** | 1 | 1–3 rooms | 1–2 | ALBW Treasure Hunter caves; OoA West Lynna cave (pits, pots, crumbling floor) |
| T3 | **Multi-room connector** | 2+ | 2–6 rooms | 0–2 (Paradox Cave: 7) | ALTTP Elder House, Paradox Cave, Spiral Cave; Minish Cap Mole Mitts cave |
| T4 | **One-way cave** | drop in, exit elsewhere | 1–3 rooms | 0–1 (Kakariko Well: 5) | ALTTP Kakariko Well, Lumberjack Tree; Bumper Cave ledge exit |
| T5 | **Combat challenge room** | 1 | 1–2 rooms | 1–5 | ALTTP Mini Moldorm Cave, Hype Cave; LA Moblin Cave; BotW Tests of Strength |
| T6 | **Fairy or healing spot** | 1 | 1 room | 0 (service) | ALTTP fairy fountains; LA health spa |
| T7 | **Shop** | 1 | 1 room | 0–3 slots | ALTTP cave shops; our Hamlet and East Beach shops |
| T8 | **NPC house or hint room** | 1 | 1 room | 0–1 | ALTTP Sahasrahla, hint caves; LA telephone booths |
| T9 | **Secret grotto** | 1, hidden | 1 room | 0–1 | ALTTP bonk-rock and cracked-wall caves; Ittle Dew 2 concealed caves |
| T10 | **Mini-dungeon** | 1 | 4–6 rooms | 2–4 | LA Moblin Cave; ALBW Treasure Hunter caves; BotW shrines |
| T11 | **Transit layer** (special) | many | a sub-world | many | Subrosia (6 portals) |

Types overlap. A connector can hold a puzzle and a check, and a secret grotto can be a one-way drop. Each cave should still have **one primary type**, so players learn what to expect.

---

## 4. What makes cave checks and puzzles good

### 4.1 Puzzle types that fit 1–4 rooms

| Puzzle type | Fits | Item tie-in (placeholders) | Evidence |
| --- | --- | --- | --- |
| **Block or pot push** | 1–2 rooms | Power Bracelet-style lifting; our items | LA Tal Tal cave block puzzle; OoA pots |
| **Bomb a cracked wall or floor** | 1 room | Bombs | ALTTP desert heart piece; LA sealed cave; MC Mt. Crenel caves |
| **Gap jump or glide** | 1–2 rooms | Leaf Glider, Vine Whip | OoA West Lynna cave pits; ALBW Cucco-glide cave |
| **Switch, timed or remote** | 1–2 rooms | Thornbloom Bow, Beastcall Whistle | Oracles cave under Tingle (switch shot) |
| **Light and darkness** | 1–3 rooms | Mosslight Spores | Our D10 item lights dark caves (ITEM_DESIGN) |
| **Element change** (burn, freeze, gust) | 1–2 rooms | Emberseed, Frostbloom Lantern, Galeleaf Fan | Our overworld hooks use ice, fog and gusts |
| **Dig or burrow** | 1–2 rooms | Burrow Form | MC Mole Mitts caves |
| **Water and diving** | 1–2 rooms | Tide Pearl | LA flooded cave; ALBW waterfall cave |
| **Hazard crossing** (spikes, bumpers, crumbling floor) | 1–2 rooms | Barkhide Shell | ALTTP Spike Cave, Bumper Cave |
| **Combat clear or arena** | 1 room | Any combat item | ALTTP Mini Moldorm Cave; BotW combat trials |
| **Era comparison** | 1–3 rooms | Travel between states | ALTTP Light/Dark differences; OoA past/present |
| **Knowledge or observation** | 1 room | None | Tunic's secrets reward noticing and remembering |

Keep to **one main idea per cave**, with at most one twist. BotW shrines follow "introduce, reinforce and finish with a twist" inside one concept. [src]

### 4.2 How to make the reward feel earned

1. **Show or hint the prize from the entrance.** The player should see the chest across a gap, or read a hint. ALBW's Treasure Hunter "usually waits at the door muttering a hint about the trick the cave needs". BotW shrine names "hint at the solution subtly". [src]
2. **Match effort to reward.** A one-room cave with no obstacle can hold a check, but a puzzle cave should pay better than a walk-in cave. Our overworld gap analysis found rewards thin: 15 of 38 checks are currency.
3. **Make the reward worth the trip.** Prefer heart pieces, upgrades and useful items over plain currency (draft OW7).
4. **Let the shortcut be a reward.** Opening a connector or loop pays off in saved travel. Death's Door players feel "a tangible feeling of relief each time you open a gate or generate a ladder". [src]
5. **Give a visible "done" state.** BotW shrines change color when completed, and the map marks the hidden chest. [src]
6. **Keep it short.** BotW shrines rarely take more than seven minutes, so being stuck is cheap. [src]
7. **Reward curiosity with a glimpse.** Tunic's designer values secrets that players glimpse first, so mystery "subtly radiate[s]" into the rest of the game. [src]

### 4.3 What makes caves feel like filler

- **Nothing inside.** ALTTP's "boring house" label fits three houses, and four more single caves hold only loose cash or a bee. [derived]
- **Plain currency as the only reward.** Our overworld already leans on currency (OW7).
- **Maze padding.** Extra rooms that add walking but no new beat. CrossCode's oversized temples caused burnout (DR1 rationale).
- **Unreadable dead ends.** Ittle Dew 2: "dead-ends you just can't know are dead-ends, never knowing if you're stuck because you're being dumb, or because you don't have the [item]". [src]
- **Repeating the same puzzle.** Oracle of Ages players complained about going "through the same warps/cave grinding (puzzles)". Blossom Tales reviewers tired of repeated memory and floor-painting puzzles. [src]
- **Getting lost in entrance shuffle.** Exits that no longer match entrances, especially one-way exits (section 2.3).
- **Respawning enemies after a quick cave visit.** Ittle Dew 2 players complained about this; our decided rule already prevents it (OW18).

---

## 5. Draft cave rulebook (\`CV1\`–\`CV22\`)

> **Draft for review.** Each rule gives an imperative statement, a rationale with evidence, and a designer check, in the style of \`docs/DUNGEON_RULES.md\`. Numbers marked **Default** are proposals.

### Standing decisions these rules respect

- Every item check is shuffleable by default (Dec 27, 2026).
- The overworld is an 8x8 grid in present, past and future states (Dec 30, 2026).
- Entrance shuffle covers all entrances, can cross map states, and needs the future unlocked (Dec 30, 2026). Return trips go back through the same connection (proposal).
- No soft-locks (I8): every one-way route has a way back.
- A killed overworld enemy stays gone until the hero enters a cave or dungeon (Dec 27, 2026).
- All regular enemies deal 1 damage (Dec 27, 2026).

### Scope and budgets

#### **CV1. Give every cave one primary type**
Assign each cave one primary type from the taxonomy (T1–T10) before laying it out. A cave may add one secondary role, such as a connector that also holds a check.
- *Rationale:* ALTTP's cave labels sort cleanly into item caves, connectors, drop exits, shops, fairy fountains, hint rooms and games (section 2.1). A clear type sets the player's expectation.
- *Check:* Every cave in the cave table has a primary type. No cave claims more than one secondary role.

#### **CV2. Size budget: 1–4 rooms, mini-dungeons up to 6**
Keep caves to **1 room** (T1, T6–T9), **1–3 rooms** (T2, T4, T5) or **2–4 rooms** (T3 connectors). Mini-dungeons (T10) may use **4–6 rooms**. A cave never exceeds 6 rooms; anything larger is a dungeon and follows \`DR1\`.
- *Rationale:* ALTTP single caves are mostly one room, and its connectors run about 2–6 rooms [est]. BotW shrines stay under about seven minutes. DR1 caps dungeons at 12+ rooms, so caves must stay clearly smaller.
- *Check:* Count room scenes per cave. Each is within its type's range and ≤6.

#### **CV3. Check budget per cave**
Give each cave **0–2 shuffleable checks**, except five-item bounty rooms and mini-dungeons, which may hold **3–5**. A connector may hold 0 checks if the route itself is the reward. Across all caves, target **about 1 check per cave on average**.
- *Rationale:* In ALTTP, most single caves hold 0 or 1 check; the three five-item rooms hold 5 each; Paradox Cave holds 7 across a large connector [derived].
- *Check:* Count checks per cave against its type's limit, and compute total cave checks divided by cave count (about 0.8–1.2).

#### **CV4. Every cave earns its place**
Every cave gives at least one of: a shuffleable check, a connector or shortcut, a service (shop, healing, hint, save or spawn point), or a non-check reward (consumable, currency cache, healing). No cave is empty.
- *Rationale:* ALTTP has about 7 single interiors with nothing in them, three labeled "a boring house" [derived]. DR12 allows non-check rewards in optional spots.
- *Check:* For each cave, name its payoff. Any cave without one is cut or given one.

#### **CV5. Budget caves per state and spread them across regions**
Plan caves for all three states together. **Default:** about 13–14 caves per state (section 7), at least one cave in each major region of each state, and no region holds more than a third of a state's caves.
- *Rationale:* ALTTP spreads about 80 cave interiors over two worlds of about 256 screens each [derived/est]. Our 64-screen states are smaller, and 21 of 64 present screens list nothing (GAP_ANALYSIS gap 5).
- *Check:* Count caves per state and per region against the budget.

### Checks, puzzles and reward feel

#### **CV6. Puzzle budget: one idea, at most one twist**
A puzzle cave has **one main puzzle idea** and **at most one twist or second step**. Mini-dungeons may use up to three steps of the same idea (introduce, reinforce, twist). No cave needs a dungeon-local key.
- *Rationale:* BotW shrines build several puzzles on one concept and stay short [src]. Small spaces cannot carry a dungeon-style key chain.
- *Check:* Name the puzzle idea for each puzzle cave. Count steps (≤2; ≤3 in mini-dungeons). Confirm no small keys or Boss Keys are used.

#### **CV7. Puzzle variety: no repeated idea in neighboring caves**
Use at least **6 different puzzle types** across all caves (section 4.1). No two caves in the same region, and no two caves entered from neighboring screens, use the same main puzzle idea.
- *Rationale:* Blossom Tales reviewers tired of repeated memory and floor-painting puzzles, and Oracle of Ages players disliked repeating the same puzzles [src]. DR13 applies the same variety rule to dungeons.
- *Check:* List each puzzle cave's idea. Count distinct ideas (≥6) and check neighbors.

#### **CV8. Show or hint the reward from the entrance**
From the entrance room, or from the overworld screen outside, the player can see the reward, see the obstacle in front of it, or read a hint about it (sign, NPC, visible mechanism).
- *Rationale:* ALBW's Treasure Hunter hints at the trick at the door; BotW shrine names hint at solutions; Oracle of Seasons shows a dungeon entrance from a dead end before it can be reached [src]. Bryce wants items the player can see but not yet reach.
- *Check:* For each cave with a check, record what the player sees or reads at the entrance that promises it.

#### **CV9. Visible come-back-later caves**
At least **a third** of puzzle caves are gated by an item found later, and the blocked reward or route is visible on the first visit. Mark each with a landmark, as the overworld hooks do.
- *Rationale:* Our retroactive hooks are "visible early and marked by a landmark" (OVERWORLD.md). Ittle Dew 2's designer made sure that when an item is missing, "the player knows that something is missing" [src].
- *Check:* Count item-gated puzzle caves (≥1/3). Confirm each shows its block on the first visit.

#### **CV10. Rewards worth the trip**
Cave checks favor heart pieces, upgrades and useful items. **Default:** plain currency is at most 20% of cave checks, matching OW7. Harder caves pay at least as well as easier ones.
- *Rationale:* 15 of 38 planned overworld checks are currency (GAP_ANALYSIS gap 6). ALBW Treasure Hunter caves pay a large rupee, but their reward is fixed, which a randomizer removes; the effort still has to feel fair.
- *Check:* Compute currency cave checks divided by all cave checks (≤20%). Compare effort and reward across caves.

#### **CV11. Readable dead ends**
When a cave or route is blocked by a missing item, the block looks like a block: a visible obstacle tied to an item, not an empty room or a passage that looks open. Every cave exit is clearly an exit.
- *Rationale:* Ittle Dew 2 players complained about "dead-ends you just can't know are dead-ends" [src]. OW10 asks for readable goals.
- *Check:* Walk each cave without the gating item. Every stop shows a recognizable obstacle.

### Connectors

#### **CV12. Connectors link places that walking cannot easily join**
A connector cave joins two or more overworld exits that are separated by terrain, distance or map state, and saves meaningful travel or opens a new route. Do not add a connector whose exits are already a short walk apart, unless it exists for era or entrance-shuffle reasons.
- *Rationale:* ALTTP's Death Mountain caves link ledges and levels that cliffs separate; Minish Cap's Mole Mitts cave comes out at Lon Lon Ranch; Subrosia's portals link distant Holodrum regions [src].
- *Check:* For each connector, record the walking distance between its exits without it, and the route it opens.

#### **CV13. List every exit of every connector**
Keep a connector table: each cave with two or more exits, and for each exit its screen, region, map state, and whether it is one-way. Include dungeon exterior links.
- *Rationale:* Draft OW15 asks for this list. ALTTPR trackers model connectors as links between overworld regions [src].
- *Check:* The table exists and matches the cave list.

#### **CV14. One-way caves always leave a way back**
A one-way cave or one-way exit ends where the hero can return to the entrance side, by a loop, a return point or a travel point, within **N** screens (**Default** N = 3, as in OW12). One-way exits are marked as one-way in the connector table.
- *Rationale:* ALTTP's Bumper Cave top exit lands on a ledge that cannot be climbed back; in entrance shuffle this stranded a player with "No mirror. No moon pearl." [src]. I8 forbids soft-locks; OW14 asks for loops before one-way paths.
- *Check:* For each one-way exit, trace the way back (≤ N screens).

#### **CV15. Connector interiors stay readable**
Inside a connector, each exit is distinguishable (landmark, light, sign or shape), and the path between exits is short: **Default** at most 4 rooms from any entrance to any exit.
- *Rationale:* Entrance shuffle players must work out where a cave leads; ALTTPR trackers exist to record it [src]. Short, readable interiors keep that manageable.
- *Check:* Walk each connector. Each exit has a distinct look, and each path is ≤4 rooms.

### Eras and map states

#### **CV16. Caves change across eras**
Each state has some caves that exist only there, and some caves whose interior, exits or contents change between states. **Default:** at least 3 era-only caves per state, and at least 3 caves that change between states.
- *Rationale:* OW2 asks each era to change routes, not only looks. Oracle of Ages puts some caves in one era only; ALTTP's Light and Dark World caves differ at the same spot [src].
- *Check:* Count era-only caves and changed caves per state against the defaults.

#### **CV17. Cross-state caves are deliberate and listed**
A cave may link two map states in vanilla only if it is listed as a cross-state connector, with its exits' states, and it respects the travel rules (one-way travel to the past, fixed return points). Otherwise, state links happen only through entrance shuffle.
- *Rationale:* Entrance shuffle can cross map states (CORRUPTION_MECHANICS.md). Subrosia's portals and ALBW's fissures show cross-layer links working as designed routes [src].
- *Check:* Every cave whose exits sit in different states is in the connector table with a note on travel rules.

### Entrance shuffle

#### **CV18. Keep exits coupled: leaving returns through the same connection**
When entrance shuffle is on, leaving a cave by the way the hero came in returns the hero to the entrance used, and a connector's exits stay linked to each other as a group. Do not decouple exits (ALTTPR's Insanity mode) unless Bryce asks for it.
- *Rationale:* CORRUPTION_MECHANICS.md proposes that return trips go back through the same connection. ALTTPR keeps single caves coupled even in Insanity mode, and decoupled exits draw complaints [src].
- *Check:* For each cave, confirm the exit mapping returns to the entrance used.

#### **CV19. Shuffle connectors as connectors**
Under entrance shuffle, a connector interior keeps its exits joined, so whichever mouths it is placed behind, it still links them. Single-entrance caves stay dead ends. One-way exits keep their direction.
- *Rationale:* ALTTPR's Simple mode keeps "two-entrance caves… connected together via a two-entrance cave" [src]. This keeps connectors useful as routes after shuffling.
- *Check:* The entrance data marks each interior as single, connector (with exit count) or one-way.

#### **CV20. No stranding after a shuffled landing**
Wherever a shuffled entrance can drop the hero, including a one-way exit or another map state, the hero can get back to a reachable area, a return point or a travel point with the items logic assumes.
- *Rationale:* Draft OW16. The Oracles randomizer added portals "in order to prevent softlocks" [src].
- *Check:* For each exit a shuffled entrance can lead to, trace a way back. Logic rules for this stay deferred with seed checking (Bryce, Dec 29, 2026).

### Readability

#### **CV21. Cave mouths are readable from outside**
Each cave mouth shows its kind from the overworld: for example a distinct shape for connectors, shops, healing spots and hidden grottos, kept consistent across states. A cave already cleared or collected shows it.
- *Rationale:* BotW shrines are easy to spot and show their state by color [src]. OW5 and OW10 ask for landmarks and sightlines.
- *Check:* List the mouth styles per type and confirm each is used consistently. Confirm cleared caves show a done state.

#### **CV22. Names describe mood or function**
Cave names, including the umbrella name for this category, describe mood or function and avoid trademarked or franchise names (AGENTS.md naming conventions).
- *Rationale:* AGENTS.md: "Describe mood or function instead of referencing source material or inspiration."
- *Check:* Check each proposed name against the naming conventions (section 8).

---

## 6. Connector and entrance-shuffle rules, gathered

1. List every connector and each exit's screen, region and state (CV13, OW15).
2. Keep exits coupled, so leaving returns through the same connection (CV18).
3. Shuffle connector interiors as joined groups (CV19).
4. Mark one-way exits, and give each a way back within N screens (CV14).
5. Guarantee a way back from any shuffled landing, including across states (CV20, OW16).
6. Keep connector interiors short and their exits distinct (CV15).
7. Treat cross-state cave links as deliberate and listed (CV17).

Open point: the logic rules for entrance shuffle are deferred with seed checking (Bryce, Dec 29, 2026). These rules describe layout, not the seed checker.

---

## 7. Proposed cave budget for the 8x8, three-state overworld

**Default proposal.** Counts are interiors, not mouths. A connector with 2–3 exits counts once.

| Type | Present | Past | Future | Total | Rooms each | Checks each | Checks total |
| --- | --- | --- | --- | --- | --- | --- | --- |
| T1 Single-room item cave | 2 | 2 | 2 | 6 | 1 | 1 | 6 |
| T2 Mini-puzzle cave | 2 | 2 | 2 | 6 | 1–3 | 1–2 | 8 |
| T3 Multi-room connector | 3 | 3 | 2 | 8 | 2–4 | 0–2 | 6 |
| T4 One-way cave | 1 | 1 | 1 | 3 | 1–3 | 0–1 | 2 |
| T5 Combat challenge room | 1 | 1 | 1 | 3 | 1–2 | 1–2 | 4 |
| T6 Healing spot | 1 | 1 | 1 | 3 | 1 | 0 | 0 |
| T7 Shop | 1 | 1 | 1 | 3 | 1 | 1–3 slots | 5 |
| T8 NPC house or hint room | 1 | 1 | 1 | 3 | 1 | 0–1 | 2 |
| T9 Secret grotto | 1 | 1 | 1 | 3 | 1 | 1 | 3 |
| T10 Mini-dungeon | 0 | 1 | 1 | 2 | 4–6 | 2–4 | 6 |
| **Total** | **13** | **14** | **13** | **40** | | | **42** |

Notes:
- Healing spots and shops overlap the current plan's 3 springs and 2 shops. Count them once.
- Shop slots are checks only once shop shuffle arrives (Dec 27 decision 6).
- The present's 3 connectors can include the glider cave exit to H2 already mentioned in OVERWORLD.md.
- Room total: about **70–90 cave rooms** across all states [est], against 103 rooms in the six redesigned dungeons.
- Checks: about **42 cave checks** across three states, close to the rough 98–102 overworld checks in the draft concepts. Whether cave checks count as overworld checks for OW8 density is a question for Bryce.
- Era placement: put more connectors in the past if Concept C (the past as a transit layer) is chosen, since the past then carries cross-region travel.

---

## 8. Naming suggestions

Repo rule: no trademarked or franchise names; describe mood or function (AGENTS.md). None of the names below is a franchise title. "Grotto" is a common word in Zelda games (for example Link's Awakening's Bottle Grotto), so it reads as a reference even though the word itself is generic.

| Name | Pros | Cons |
| --- | --- | --- |
| **Hollows** | Mood word; suggests sheltered, hidden spaces; works for caves, houses and shrines | Already used on the map: "Beast Hollows" (A6), "Bog Hollow" (B7), fog hollow, dark hollow |
| **Grottos** | Clear "small cave" meaning | Strong Zelda association; implies literal caves |
| **Underways** | Functional: says "route underneath", fits connectors | Less natural for shops and houses; unusual word |
| **Nooks** | Friendly; fits small optional spaces | Sounds too minor for connectors and mini-dungeons |
| **Interiors** | Neutral and accurate; covers every type | Dry; says nothing about mood or function |
| **Passages** | Functional; fits connectors | Implies every one is a through-route; single caves are not |
| **Hideaways** | Mood word; fits secrets and optional rewards | Suggests optional only; weak for shops and connectors |
| **Burrows** | Earthy mood | Clashes with the placeholder item Burrow Form and Burrow Fields (A4) |

**Recommendation: Underways** as the umbrella term, with "hollow" kept for individual place names only where it does not clash. Underways describes function (ways under the land that link places) without pointing at any franchise, and it covers connectors, item caves and services alike if defined as "small interiors entered from the overworld". If Bryce prefers a mood word, **Hideaways** is the runner-up, but it undersells connectors.

---

## 9. Questions for Bryce

1. Which umbrella name should this category use?
2. Should cave checks count toward the overworld check density budget (OW8), or be budgeted separately?
3. Should any cave link two map states in vanilla, or only through entrance shuffle?
4. Should mini-dungeons (4–6 rooms) be included, or should caves stay at 4 rooms or fewer?
5. Should shops, healing spots and NPC houses count as caves for entrance shuffle?

---

## 10. Sources

- Archipelago, ALTTP entrance data: https://github.com/ArchipelagoMW/Archipelago/blob/main/worlds/alttp/EntranceShuffle.py
- Archipelago, ALTTP regions and cave checks: https://github.com/ArchipelagoMW/Archipelago/blob/main/worlds/alttp/Regions.py
- ALTTPR wiki, Entrance Randomizer (archived): https://web.archive.org/web/2023/http://alttp.mymm1.com/wiki/Entrance_Randomizer
- ALTTPR tracker wiki, Entrance Shuffle Logic: https://github-wiki-see.page/m/hutchch/ALTTPR-Tracker/wiki/Entrance-Shuffle-Logic
- ALTTPR tracker wiki, Entrance Shuffle Marking: https://github-wiki-see.page/m/hutchch/ALTTPR-Tracker/wiki/Entrance-Shuffle-Marking
- r/alttpr, Insanity mode complaint: https://www.reddit.com/r/alttpr/comments/9ci8li/entrance_randomizer_insane_mode_is_so_gdamn
- ALTTP heart piece guide (cave examples): Thonky, via repo research file alttp_thonky.md
- Link's Awakening, Moblin Cave: https://zeldawiki.wiki/wiki/Moblin_Cave
- Link's Awakening, Koholint map: https://zeldacentral.com/games/links-awakening-remake/koholint-island-map/
- Link's Awakening, Tal Tal Mountains walkthrough: https://www.thonky.com/zelda-links-awakening/tal-tal-mountains
- Link's Awakening heart pieces and shells: repo research files la_nl.md, la_hearts_dx.md, la_shells.md
- Oracle of Seasons, Subrosia: https://zeldacentral.com/games/oracle-of-seasons/subrosia/
- Oracle of Seasons heart pieces: https://zeldacentral.com/games/oracle-of-seasons/heart-piece-locations/
- Oracle of Ages heart pieces: https://zeldacentral.com/games/oracle-of-ages/heart-piece-locations/
- Oracle of Ages, Moonlit Grotto: https://strategywiki.org/wiki/The_Legend_of_Zelda:_Oracle_of_Ages/Crescent_Island_and_Moonlit_Grotto
- Oracles randomizer manual: https://jangle.dev/oracles-randomizer/manual.html
- Minish Cap, Minish portals: https://zeldacentral.com/games/the-minish-cap/minish-portals/
- Minish Cap heart pieces: repo research file mc_hearts.md
- A Link Between Worlds, Treasure Hunter caves: https://zeldawiki.wiki/wiki/Treasure_Hunter_Cave
- A Link Between Worlds mini-games: https://zeldacentral.com/games/a-link-between-worlds/mini-games/
- A Link Between Worlds heart pieces: repo research files albw_hearts.md, albw_hp.md
- Archipelago ALBW locations (mini-dungeons): repo research folder src/albw/Locations.py
- BotW shrine design: https://uxdesign.cc/shrine-design-in-zelda-breath-of-the-wild-f3b1093469cf
- Tunic secrets interview: https://www.rockpapershotgun.com/how-tunic-was-born-from-a-lifelong-obsession-with-zelda-secrets-and-hidden-object-games
- Ittle Dew 2 guide (optional caves, transport caves, Portal Worlds): https://www.cheatbook.de/files/ittledew2.htm
- Ittle Dew 2 review and developer interview: repo research files id2_rps.md, ittle_dev.md
- Hyper Light Drifter review: repo research file hld_gamespot.md
- Death's Door design notes: repo research files dd_gamespot.md, dd_menary.md
- Blossom Tales review: https://playcritically.com/2022/08/13/blossom-tales-the-sleeping-king-review/
- Repo: docs/OVERWORLD.md, docs/CORRUPTION_MECHANICS.md, docs/DUNGEON_RULES.md, docs/ITEM_DESIGN.md, docs/research/overworld/SURVEY.md, PRINCIPLES.md, GAP_ANALYSIS.md; draft OW rules on local branch design/overworld-rules.
