# Overworld Plan

Purpose: a plan for turning the single-screen `overworld.tscn` into a multi-screen overworld that links Dungeon 1 (Ember Crypt, own item Emberseed), Dungeon 2 (Hanging Canopy), Dungeon 3 and the planned Dungeons 4 to 10. Dungeon 2 and Dungeon 3 are built in code. **Design only.** No game code, scenes or assets change with this document. Rule IDs `R1`–`R14` and constraints `C1`/`C2` come from [LEVEL_DESIGN.md](LEVEL_DESIGN.md); item rules `I1`–`I11` come from [ITEM_DESIGN.md](ITEM_DESIGN.md). Everything marked **Default** is a proposal made for this draft, not a decision by Bryce. Points marked **Decided by Bryce (Dec 27)** are settled and listed under [Decisions](#decisions-bryce-dec-27). Choices that need Bryce are collected under [Open questions for Bryce](#open-questions-for-bryce).

> **Underways (draft, Dec 30, 2026):** small interiors that are neither dungeon nor overworld have their own draft rulebook, [UNDERWAYS.md](UNDERWAYS.md) (`UW1`–`UW22`).

> **Draft overworld design rules (Dec 30, 2026):** see [Overworld design rules (draft, Dec 30, 2026)](#overworld-design-rules-draft-dec-30-2026) and [Rough concepts (placeholder, pending story)](#rough-concepts-placeholder-pending-story). The plan below describes one map state; where the draft rules supersede it, a **Superseded (Dec 30, 2026)** note says so. Nothing in the draft is final.

> **Placeholder:** the names and design of the dungeon items mentioned above are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

## Decisions (Bryce, Dec 27)

| # | Decision | Where it applies |
| --- | --- | --- |
| 1 | Keep the 8 by 8 grid for now. Bryce expects it will be too small later, and the overworld will be finalized later. | [Screen grid](#screen-grid) |
| 2 | Screens scroll into each other, in the classic 16-bit top-down style, rather than flipping. | [Movement between screens](#movement-between-screens) |
| 3 | Overworld enemies: a killed enemy stays gone while the player remains on the overworld, and respawns after the player enters a cave or dungeon and comes back out. | [Overworld enemies](#overworld-enemies) |
| 4 | All regular enemies deal 1 damage for now. | [Overworld enemies](#overworld-enemies) |
| 5 | Names for Dungeons 3 to 10 are deferred. | [Dungeon placement](#dungeon-placement) |
| 6 | Shop items will be in the randomizer pool eventually. The first goal is a working vanilla playthrough, so shop randomization comes after that. | [Shops and healing spots](#shops-and-healing-spots) |
| 7 | Dungeon 1 is named **Ember Crypt** and Dungeon 2 is named **Hanging Canopy** (accepted Dec 27, 2026). | [Dungeon placement](#dungeon-placement) |

## Overworld design rules (draft, Dec 30, 2026)

> **Draft for review. Nothing here is final.** These rules are proposals from the Dec 30, 2026 overworld research ([research/overworld/SURVEY.md](research/overworld/SURVEY.md), [PRINCIPLES.md](research/overworld/PRINCIPLES.md), [GAP_ANALYSIS.md](research/overworld/GAP_ANALYSIS.md)) for Bryce to accept, change or reject. They are written so a real overworld build can follow once Story Bot hands down story details. Rule IDs `OW1`–`OW26` are draft IDs (`OW19`–`OW26` are the item-placement rules added later on Dec 30, 2026); the research's candidate rules `OW-1`–`OW-17` map onto them as noted. Every number marked **Default** is a proposal, not a decision. All item names are placeholders, and Dungeons 3–10 have no names yet.

Each rule gives an imperative statement, a one-line rationale with research evidence, and a concrete check a designer runs before calling a layout done.

### Standing decisions these rules respect

- **Grid (Dec 27, 2026):** the overworld is 8 by 8 for now, and screens scroll.
- **Three map states (Dec 30, 2026):** present, past and future are three states of the same grid, up to 192 screens ([CORRUPTION_MECHANICS.md](CORRUPTION_MECHANICS.md#map-states)). The future unlocks permanently at the end of the second randomized run (run 3). Earlier decisions (CORRUPTION_MECHANICS.md, STORY.md) put the final dungeon and final boss in the tower in the present.
- **Tentative layout (Bryce, Dec 30, 2026, 7:53 PM):** Concept A (era split), with 3 dungeons in the present (D1–D3), 5 in the past (D4–D8) and 2 in the future (D9–D10). Separately, the main antagonist's tower persists across all three states. The two future dungeon items are locked to the future (shuffle question below). Everything here stays tentative and story-dependent.
- **Travel so far (first pass):** the travel item goes one way, present to past, and fixed return points in the past lead back to the present. The future gets similar warp points. Exact travel details and spots are deferred.
- **Entrances and items (Dec 30, 2026):** dungeon entrances can require items, as logic decides. C1 applies only inside a dungeon. The removed sword-only, on-foot reachability rule is not reintroduced here.
- **Shuffle:** every item check is shuffleable. There is no limit on what overworld items can gate. Shop slots are in the pool. Entrance shuffle covers all entrances, including the final dungeon, and can cross map states; it requires the future to be unlocked.
- **Enemies (Dec 27, 2026):** a killed overworld enemy stays gone until the hero enters a cave or dungeon; all regular enemies deal 1 damage.

### Map states and eras

#### **OW1. Design all three map states together** *(research OW-1)*
Lay out the present, past and future versions of the 8x8 grid in one pass. Every screen position gets a row for each state listing its routes, edges, checks, entrances, return or warp points and role (region, connector or landmark).
- *Rationale:* ALTTP designs its Light and Dark Worlds as one map with two versions, and Oracle of Ages ships separate past and present maps of Labrynna; our plan covers one state only, and the three-state pass "has not been done" (GAP_ANALYSIS gap 1).
- *Check:* The layout has three grids, and every one of the 64 positions has an entry for each state. No state is left as "same as present" without saying so.

#### **OW2. Make each era change routes, not only looks** *(research OW-2)*
In every region, at least one route, bridge, terrain feature, edge or entrance differs between the present and the past, and again between the present and the future, so the same grid position plays differently in each era.
- *Rationale:* ALTTP's two worlds "look alike but have subtle differences" in cliffs, ledges, water and buildings, and comparing them is "the game's central navigation puzzle"; ALBW's Lorule canyons make Hyrule the route between Lorule regions; Oracle of Seasons' seasons change terrain per region (PRINCIPLES 1.5).
- **Era differences visible at the spot (research OP9):** when an era changes a route, the change is visible where it happens, such as a bridge standing in the past and broken in the present, lower water, or a sealed entrance.
- *Check:* For each region, list at least one route difference per era pair (present/past, present/future). A region whose eras differ only in palette fails. For each era route change, name what the player sees at the spot in each era.

#### **OW3. Give every era-locked place a visible reason to revisit it in another era** *(research OW-3)*
A place that is blocked, empty or unreachable in one era is open, changed or rewarded in another era, and the block is visible from a nearby screen so the player remembers it.
- *Rationale:* Many ALTTP heart pieces need the other world, for example mirroring from a Dark World ledge onto a Light World ledge, and Oracle of Ages' past actions change the present; STORY.md notes that a place seen in more than one period can change meaning (STORY.md, World structure).
- **Other-era views (research OP8):** **Default:** each region has at least one check that is visible in one era and taken from the same grid position, or a neighboring one, in another era. 7 of ALTTP's 24 heart pieces use the other world and the Magic Mirror, and Oracle of Ages has ledges reached by warping from the other era (ITEM_PLACEMENT 1.1, 1.3).
- **Tentative Concept A application:** show the entrance of each dungeon as a sealed or ruined preview in the other eras, including the future dungeons. Before the future unlocks, the previews of future entrances can simply read as sealed, without promising a reward the player cannot yet reach. The tower's shared position is a landmark the player returns to in each era.
- *Check:* List every era-locked spot with the era that opens or rewards it and the screen it is visible from. At least some checks in each state need a map-state change to reach (see OW9). List the other-era view checks per region (at least 1), with the viewing era and the taking era.

### Dungeons and regions

#### **OW4. Assign each of the ten dungeons to a map state, place the tower in all three, and state vanilla entrance requirements** *(research OW-4, OW-5)*
Each of the ten dungeons has its entrance in one state (present, past or future). Its vanilla entrance requirement is written down: open, or the item, event or map-state travel it needs. Requirements may use overworld items, dungeon items or travel between states, as logic decides. **Tentative (Bryce, Dec 30, 2026, 7:53 PM):** D1–D3 are in the present, D4–D8 in the past and D9–D10 in the future. Separately, the main antagonist's tower persists across all three states, at the same grid position (**Default**). State the tower's role and entrance requirement in each state; whether its past and future versions can be entered is open.
- *Rationale:* Oracle of Ages splits dungeon entrances between eras, and in Link's Awakening most entrances are opened by an overworld key or event, so reaching a dungeon is itself an overworld puzzle; our placement table leaves every requirement "Decided by logic / TBD" and names no state (GAP_ANALYSIS gap 3).
- *Check:* The placement table has a state column and a vanilla requirement column with no "TBD" left for the vanilla seed. The past dungeons named in vanilla progression (CORRUPTION_MECHANICS.md, Vanilla progression) are listed, as are the future dungeons. The tower appears in all three states.

#### **OW5. Give each region an identity: one landmark, one terrain rule, one signature secret** *(research OW-6)*
Every region in every state has one landmark visible from at least one neighboring screen, one terrain rule that shapes how the hero moves there (for example water crossed only by raft, bogs crossed only by mount, high ledges left only by gliding), and one signature secret.
- *Rationale:* Link's Awakening's guide notes that landmarks such as "the beach, castle moat and waterfall are easy to spot from nearby screens", and Blossom Tales II is praised because "each area feels like it has its own unique visual identity"; our regions have names only (GAP_ANALYSIS gap 7). Landmark looks per era are placeholders until Story Bot provides them.
- *Check:* A region table lists, per region and state, the landmark and the screens it is visible from, the terrain rule, and the signature secret.

### Screens, rewards and checks

#### **OW6. Keep empty screens rare, and label connectors** *(research OW-7)*
Every screen in every state holds a check, entrance, landmark, NPC, shortcut, return or warp point, or a deliberate connector role, and connector screens are labeled as connectors. **Default:** at most 10% of a state's screens are unlabeled empty, and no two unlabeled empty screens touch.
- *Rationale:* 21 of 64 screens (about a third) in the current plan list nothing, including blank south and southwest corners such as A8, B8, C7, F7, F8 and D8, while some empty roads and shores work as connectors (GAP_ANALYSIS gap 5).
- *Check:* Count unlabeled screens per state (≤10%) and confirm each connector screen carries the connector label.

#### **OW7. Make overworld rewards worth the trip** *(research OW-8)*
Favor heart pieces, upgrade collectibles and useful items over plain currency. **Default:** plain currency is at most 20% of a state's overworld checks, and any upgrade collectible set has a stated reward.
- **Luck and paid rewards stay rare (research OP12):** **Default:** minigame, luck and paid checks together are at most 10% of a state's checks, and no luck check holds a progression item in logic. This is a separate cap from the 20% currency cap: currency counts checks whose reward is plain currency, while this counts checks reached through a minigame, luck or payment, whatever they hold. Shop slots count toward the paid share. ALTTP's luck-based heart pieces "can take a while", and minigames are only 2 of its 24 heart pieces (ITEM_PLACEMENT 3.4).
- **Reward chains with a clear end (research OP13):** if a trading sequence or collectible set is used, each step names or hints at who wants the item, and the final reward is worth the chain. Link's Awakening's 14-step chain and Oracle of Ages' 12-step chain across eras end in strong rewards (**Story-dependent**).
- *Rationale:* 15 of our 38 planned checks are currency (about 39%), while the comparison games lean on heart pieces and collectibles that buy upgrades: Link's Awakening's Secret Seashells (26 in DX), ALBW's Maiamai and Hyper Light Drifter's Gearbits (GAP_ANALYSIS gap 6). Players disliked Anodyne's card hunt as padding.
- *Check:* For each state, compute currency checks divided by overworld checks (≤20%), and confirm every collectible set names its reward. Count minigame, luck and paid checks (≤10%). For each chain step, name the hint that points to the next step, and name the final reward.

#### **OW8. Budget check density per screen and per state** *(new; from GAP_ANALYSIS section 1)*
Give each state a check budget before placing checks. **Default:** 0.4–0.7 overworld checks per screen in each state (about 26–45 checks per state), no screen holds more than 3 checks, and the future is budgeted like the others even though it opens later.
- *Rationale:* Our 38 checks on 64 screens are about 0.6 per screen, close to or above Link's Awakening DX (about 0.3) and the Oracles (about 0.2–0.3), but spreading the same 38 over 192 screens would drop to about 0.2 (SURVEY section 3).
- *Check:* Report checks, checks per screen and the busiest screen for each state, and confirm each is inside the budget.

#### **OW9. Spread gated checks across items and states** *(research OW-9)*
No single item gates more than about a fifth of a state's overworld checks, and each state has some checks that need a map-state change to reach.
- **Mix placement patterns (research OP11):** **Default:** each state uses at least 6 of the placement patterns in the [catalog](#placement-pattern-catalog-from-the-research), and no single pattern holds more than about a quarter of the state's gated checks. The 8 River Raft island checks are one pattern on similar islands.
- *Rationale:* 8 of 38 planned checks sit behind the River Raft on similar lake islands, about a fifth of the overworld on one item (GAP_ANALYSIS section 4).
- *Check:* For each gating item, compute the share of the state's checks it gates (≤ about 20%). List the checks that need another state. Tag each gated check with a pattern; count patterns used (≥6) and the largest share (≤25%).

### Guidance

#### **OW10. Plan guidance and sightlines for the whole map** *(research OW-10)*
From the start area and each region's entry, the player can see the next goal or a blocked goal from a distance. Terrain such as forests, cliffs, buildings and water breaks sightlines so the player is not shown everything at once, and NPCs or signs hint at goals and return points.
- *Rationale:* Oracle of Seasons lets the player see the second dungeon entrance from a dead end before reaching it, and BotW's triangle rule hides and reveals landmarks as the player moves; Ittle Dew 2 players complained about dead ends "you just can't know are dead-ends" (GAP_ANALYSIS gap 8).
- **Per-check views:** OW10 covers sightlines across the map. The distance from which one gated check can be seen is set by OW19.
- *Check:* For each region entry, name the goal or blocked goal visible from it and the terrain that limits the view. List the hint NPCs or signs.

#### **OW11. Offer at least two routes that converge on each main goal where terrain allows** *(research OW-11)*
Each dungeon entrance and each main goal can be reached by at least two routes that meet there, counting routes through another era.
- *Rationale:* In Oracle of Seasons' Woods of Winter two routes form a loop and both lead to the same progression item, which "will create a strong sense of exploration while still funneling a player towards game progression"; players disliked Minish Cap and Blossom Tales II for fully fixed paths.
- *Check:* For each dungeon entrance, trace two routes to it, or note why terrain allows only one.

### Travel between states and fast travel

#### **OW12. Cover the past and future with return points and warp points** *(research OW-12)*
Place fixed return points in the past, and warp points in the future, so every reachable past or future screen is within **N** screens of one. Cover every dungeon entrance and every place a shuffled entrance can land. **Default:** N = 3, counted along walkable screens in that state.
- *Rationale:* Travel to the past is one way, and ALTTPR's Inverted mode had to change terrain so reversed one-way portals still left everything reachable; the Oracles randomizer added dormant portals "in order to prevent softlocks" (PRINCIPLES 3.1, 3.3; I8).
- *Check:* For every reachable screen in the past and in the future, measure the walking distance to the nearest return or warp point (≤ N).

#### **OW13. Scale fast travel to three states** *(research OW-13)*
Put at least one fast-travel point in each major region, and make sure each state has usable fast-travel points, or state why it does not. **Default:** 2–3 fast-travel points per state.
- *Rationale:* The current plan has 4 waystones for the whole map, against ALTTP's 8 flute spots, Minish Cap's 8 Wind Crests and ALBW's 22 weather vanes, and three states make up to 192 screens (GAP_ANALYSIS gap 9).
- **Tentative Concept A application:** each state, including the future now that it holds two dungeons, gets 3 fast-travel points. **Default:** fixed return points in the past and warp points in the future may also serve as fast-travel points once activated, so major regions between the dedicated points are covered. Whether this is allowed is open (see decision 14).
- *Check:* Count fast-travel points per state and per major region; each state has at least one, or a written reason.

#### **OW14. Put loops or fast travel before long one-way paths** *(research OW-14)*
Every one-way glide, drop, passage or one-way trip between states ends near a loop back, a return point or a travel point.
- *Rationale:* Oracle of Seasons' analysis advises to "seriously consider warp points or introduce a fast-travel ability before the player accesses one-way paths", and Oracle of Ages players complained about repeating the same puzzles to get back.
- *Check:* For each one-way path, name the loop, return point or travel point within N screens of its end (OW12).

### Entrance shuffle and randomizer pacing

#### **OW15. List every multi-exit passage for entrance shuffle** *(research OW-15)*
List every passage, Underway ([UNDERWAYS.md](UNDERWAYS.md), UW13) or dungeon with two or more exits, with the screen, region and state of each exit. Entrance shuffle logic treats these as connectors between regions and states.
- *Rationale:* ALTTPR tracks multi-exit dungeons and caves as connectors between overworld regions and separates "reached the dungeon" from "can walk around outside it"; our entrance shuffle can cross map states (CORRUPTION_MECHANICS.md, Entrance shuffle; GAP_ANALYSIS gap 10). Dungeon 5's spec already has three exterior entrances.
- *Check:* The multi-exit table exists and covers every passage with two or more exits, including dungeon exterior links.

#### **OW16. Guarantee a way back after any entrance-shuffle landing** *(research OW-16)*
Wherever a shuffled entrance can drop the hero, including across states, the hero can reach a return point, warp point or travel point, or walk back out, with the items logic assumes at that point.
- *Rationale:* ALTTPR players describe crossed-world entrance shuffle as volatile because of chains of one-way connectors, and the Oracles randomizer notes a Crescent Island soft-lock from combining the raft with a time portal (PRINCIPLES 3.2, 3.3; I8).
- *Check:* For each exit that a shuffled entrance can lead to, trace a way back to the present start area or a travel point.

#### **OW17. Make the overworld friendly to quick dips and go-mode** *(new; overworld counterpart of DR16)*
Under global shuffle the player revisits the overworld many times. **Default:** each state reachable at the start of a sphere has at least 3 overworld checks within 3 screens of the start, a Continue spawn or a return or warp point; and once the hero holds the items for a dungeon, the trip from the nearest travel point or state arrival to its entrance is at most 6 screens, with no repeated puzzle on the way.
- *Rationale:* DR16 sets quick dips and a go-mode limit inside dungeons, and Oracle of Ages players complained about going "through the same warps/cave grinding (puzzles)" to reach known places.
- *Check:* Count the nearby checks per arrival point (≥3 within 3 screens). Trace each dungeon approach in go-mode (≤6 screens).

#### **OW18. Keep killed overworld enemies gone until the hero leaves the overworld** *(research OW-17; already decided)*
Restates Dec 27 decision 3 so the rulebook is complete: a killed overworld enemy stays gone while the hero remains on the overworld, including across map states (**Default**), and respawns after the hero enters a cave or dungeon.
- *Rationale:* Ittle Dew 2 players complained that enemies came back "because you briefly went inside a building".
- *Check:* Confirm enemy persistence treats scrolling and state travel as staying on the overworld.

### Item placement (draft, Dec 30, 2026)

> **Draft for review. Nothing here is final.** This section folds the candidate placement rules OP1–OP16 from [research/overworld/ITEM_PLACEMENT.md](research/overworld/ITEM_PLACEMENT.md) into OW1–OW18. Where an OP rule overlapped an existing OW rule, it was merged into that rule instead of added again (see the merge table). Bryce asked for rules covering items the player can **see but cannot get yet** because an item, route or era is missing; this section calls those **visible-but-gated** checks. All item names are placeholders. Rules or examples that depend on story details are marked **Story-dependent**.

#### How the OP rules were merged

| Research rule | Where it went | Why |
| --- | --- | --- |
| OP1 Show the reward, not only the gate; OP2 Keep the viewing spot close | **OW19** (new) | New placement detail |
| OP3 Several visible come-back spots per region | **OW20** (new) | Replaces the "two per region" under-explored default |
| OP4 Each item reopens several earlier spots | **OW21** (new) | New |
| OP5 Readable gates; OP6 Readable dead ends | **OW22** (new) | Two halves of one readability rule |
| OP7 Hidden rewards need a tell or hint | **OW23** (new) | New |
| OP8 Other-era views | **OW3**, extended | OW3 already asks for a visible reason to revisit in another era |
| OP9 Era differences visible at the spot | **OW2**, extended | OW2 already requires route changes between eras |
| OP10 Small overworld puzzles | **OW24** (new) | New |
| OP11 Mix placement patterns | **OW9**, extended | OW9 already spreads gated checks across items |
| OP12 Luck and paid rewards rare | **OW7**, extended | OW7 already sets the reward mix |
| OP13 Reward chains with a clear end | **OW7**, extended | Chains and collectible sets are part of the reward mix |
| OP14 Visible checks show their contents | **OW25** (new) | New randomizer display rule |
| OP15 Separate seeing from taking in logic | **OW26** (new) | New |
| OP16 List alternate solutions | **OW26** (new) | Same logic-table concern as OP15 |
| Sightlines (OP1, OP2 viewing) | **OW10** stays the map-wide sightline rule; OW19 sets the per-check viewing distance | No duplicate sightline rule |

#### Placement-pattern catalog (from the research)

Use these tags when placing checks (OW9). Examples cite source games; our own placements use placeholder items only.

| Tag | Pattern | What opens it |
| --- | --- | --- |
| P1 | Ledge view: reward on a raised ledge seen from below | Drop from above, climb, glide, or a route from the other side |
| P2 | Across a gap or water: island, pits, chasm | Raft, swim, glide, Vine Whip swing |
| P3 | Breakable, burnable or liftable obstacle | Bombs or equivalent, Emberseed, Burrow Form |
| P4 | Other-era view: visible in one state, taken from the same or a neighboring position in another | Travel between states |
| P5 | Hidden with a tell: odd bush, soft soil, lone tree, suspicious wall | Dig, dash, bombs, or a hint |
| P6 | Small overworld puzzle: blocks, switches, drains | Solving it, sometimes with an item |
| P7 | Minigame or skill challenge | Payment plus skill |
| P8 | Shop slot | Currency |
| P9 | NPC trade or trading chain | Carrying the right trade item (**Story-dependent**) |
| P10 | Collectible set with milestone rewards | Finding enough of them |
| P11 | Remote trigger: something elsewhere changes the reward site | Switch or event elsewhere |
| P12 | Form change: small holes, paths behind obstacles | Burrow Form or similar |
| P13 | Side path or loop around: seen from one side, reached by walking around | Finding the loop, sometimes an item |
| P14 | Dungeon exit onto an overworld ledge | Progress inside the dungeon, sometimes plus a state change |

#### **OW19. Show the reward, not only the gate, and keep the viewing spot close** *(research OP1, OP2)*
For every visible-but-gated check, the reward or its container (chest, pedestal, glint) is drawn in the world and can be seen from a place the player reaches before the gate opens. **Default:** that viewing spot is on the same screen as the reward or on a neighboring screen, and terrain does not hide the reward from it.
- *Rationale:* About 50% of ALTTP's 24 heart pieces and about 44% of the Link's Awakening remake's 32 are visible before they can be taken; ALTTP's Spectacle Rock piece is seen from the lower mountain, and Link's Awakening's Animal Village piece from the path beside it (ITEM_PLACEMENT sections 1 and 3.1). I3 says show the gate before the key; this extends it to the prize.
- *Check:* For each gated check, name the viewing screen and confirm it is reachable before the gate opens and at most 1 screen from the reward.

#### **OW20. Give every region several visible come-back spots** *(research OP3)*
**Default:** each region in each state has at least 3 visible-but-gated checks, gated by at least 2 different items or states. A spot may layer a near reward and a far reward.
- *Rationale:* Link's Awakening's guide groups heart pieces by the item that unlocks them, in batches of 2–6 per item; our plan has one hook per later dungeon item and a default of two come-back spots per region (ITEM_PLACEMENT gap 3).
- *Check:* Count visible-but-gated checks and distinct gates per region and state (≥3 and ≥2).

#### **OW21. Make each item reopen several earlier spots** *(research OP4)*
**Default:** every logic-key item, dungeon or overworld, opens at least 3 overworld or Underway checks across at least 2 regions, counting all states, and at least one of them is near the start area.
- *Rationale:* Link's Awakening unlocks heart pieces in batches per item (Power Bracelet 5, Pegasus Boots 6, Flippers 5), and ALTTP's Magic Mirror opens 7 heart pieces across the map (ITEM_PLACEMENT 3.5).
- *Check:* For each logic-key item, list the checks it opens and confirm the counts.

#### **OW22. Make every gate and dead end readable** *(research OP5, OP6)*
Each gate type has one consistent look (for example cracked wall, burnable growth, deep water, high ledge, soft soil, fog, ice, dark), used the same way everywhere, and the look hints at the kind of item that opens it. A blocked path shows whether an item, a state or nothing blocks it; if a puzzle needs a later item, the missing piece is visible.
- *Rationale:* Tunic's designer describes the bombable wall as a lesson: finding one tells the player "there are vulnerable walls in this world"; Ittle Dew 2 players hit "dead-ends you just can't know are dead-ends" (ITEM_PLACEMENT 3.2, 3.3).
- *Check:* Build a gate-look table with one look per gate type. For each dead end, write what tells the player why it is blocked.

#### **OW23. Give hidden rewards a tell or a hint** *(research OP7)*
**Default:** a hidden reward has a visible tell, an audio tell, or a hint from an NPC, sign or map. At most 10% of a state's checks may be fully hidden, and none of those may hold a progression item in logic.
- *Rationale:* Link's Awakening's Secret Seashells hide under odd bushes and dig spots, ALBW's Maiamai chirp when near, and LADXR lists hidden spots that players forget (ITEM_PLACEMENT 3.3).
- *Check:* For each hidden check, name its tell or hint. Count fully hidden checks (≤10%).

#### **OW24. Put small puzzles on the overworld** *(research OP10)*
**Default:** each region in each state has at least one overworld puzzle (block, switch, drain, timed, state or environmental) that guards an optional check, and its solution is visible or deducible from the screen. Small puzzle interiors belong to the Underways rulebook ([UNDERWAYS.md](UNDERWAYS.md), UW6–UW8).
- *Rationale:* ALTTP's swamp block puzzle, stake garden and Swamp Ruins drain lever, and Oracle of Ages' Maku Road block room, show small puzzles guarding optional rewards (ITEM_PLACEMENT 3.2).
- *Check:* List overworld puzzles per region and state (≥1) and the check each guards.

#### **OW25. Show what a visible check holds** *(research OP14)*
A visible check shows the sprite of the item placed there in this seed. If an item has no sprite, it shows one neutral "unknown" sprite. A visible check never shows its vanilla contents after a shuffle.
- *Rationale:* Archipelago's ALTTP patch draws standing overworld items with the placed item's sprite and uses one generic sprite for items from other games; LADXR draws heart pieces and seashells with the placed item's sprite (ITEM_PLACEMENT 3.6).
- *Check:* For each visible check type, confirm the drawn sprite follows the placed item, and list items that fall back to the neutral sprite.

#### **OW26. Separate seeing from taking in logic, and list every alternate solution** *(research OP15, OP16)*
Each check records its viewing spot and its taking requirement separately. Logic uses only the taking requirement, so a check that can be seen but not taken is never treated as reachable. If a check can be taken in more than one way (another item, another era, an allowed skill skip), list every way. Skill skips stay optional (I9).
- *Rationale:* The ALTTPR tracker marks checks "Visible/reachable but cannot obtain yet", and LADXR lists alternatives such as "Boomerang, Feather, Hookshot or Rooster" for one heart piece (ITEM_PLACEMENT 3.6).
- *Check:* The check table has a viewing-spot column, a pattern tag and a required-logic column listing all solutions; confirm no logic rule treats visibility as reachability.

#### Placement concepts (rough, placeholder, pending story)

> **Not final. Story-dependent.** Examples of how the placement rules could land in the three concepts above. They use existing screens and placeholder items only, and name no new places.

| Concept | Visible-but-gated idea | Rules |
| --- | --- | --- |
| A: Era split | Under the tentative Concept A, the sealed past entrances (d4–d8) and future entrances (d9–d10) in the present are visible come-back spots; the tower stands at D3 in all three states; a reward on a past ledge is seen from the present at the same grid position (P4). | OW3, OW19, OW20 |
| B: Interleaved (set aside) | A present ledge reward is reached by a route that exists only in the past, so the player sees it early and returns after reaching the past (P4, P13). | OW3, OW21 |
| C: Past as transit (set aside) | Rewards behind present barriers (`#`) are seen from the present and reached by the past roads that replace them (P1, P4). | OW2, OW19 |
| All | Replace some of the 8 River Raft island checks with ledge, puzzle and other-era placements so no pattern holds more than about a quarter of a state's gated checks. | OW9 |

## The current overworld

Checked against `main` at `274876a`.

- `overworld.tscn` is one 1920x1080 screen (the project viewport size). It uses `overworld.gd`, which extends `room.gd`, so its `dungeon_id` falls back to `dungeon_1`.
- The floor is tiled grass. All four edges are solid brick walls, so the player cannot leave the screen.
- Twelve invisible walk-in doors sit on a clock face around the center. Each door has a pixel-font label: hours 1–10 read `Dungeon 1` through `Dungeon 10`, hour 11 reads `Overworld`, and hour 12 reads `Tower`. Destination data lives in `overworld_entrances.gd`.
- Hour 1, `Door1` at (1134, 240), leads to `rooms/d1_entrance.tscn` and arrives at `FromSouth`. `FromCave` at (1056, 378) is where the hero lands when leaving Dungeon 1.
- Hour 2, `Door2` at (1260, 366), leads to `rooms/d2_entrance.tscn` and arrives at `FromSouth`. `FromCanopy` at (1122, 444) is where the hero lands when leaving Dungeon 2.
- Hour 3, `Door3` at (1308, 540), leads to `rooms/d3_entrance.tscn` and arrives at `FromSouth`. `FromShrine` at (1152, 540) is where the hero lands when leaving Dungeon 3.
- Hours 4–12 are closed. Walking into one shows `Not built yet` and stays on the overworld. Wiring one later is a one-line `target_scene_path` change in `overworld_entrances.gd`.
- The hero starts at (960, 540). There are no enemies, chests, shops or NPCs.
- `game.gd` plays `music_overworld_dark.ogg` when the scene path ends in `overworld.tscn`, and `player.gd` plays grass footsteps on that same scene. Both checks match one exact file name, so new overworld screens will need a different way to be recognized (see Implementation notes).
- After a defeat outside a dungeon room, the current scene reloads at its default start point. On a multi-screen overworld that means the screen where the hero fell.

## Design goals

1. **No limit is placed on what overworld items can gate for now (Decided by Bryce, Dec 30, 2026).** They can be required; for example, all present-era items, including the present's overworld items, are needed before the past opens. They can still open optional areas, heart pieces, caches and shortcuts. **Superseded (Dec 30, 2026):** the earlier goal that overworld items open only optional content.
2. **Later items send the player back** to earlier areas (DESIGN.md, Retroactive Progression; R13). Every earlier region shows blocked optional spots with clear landmarks.
3. **No soft-locks** (I8): every one-way route has a way back, and no optional area traps the player.

**Changed by Bryce (Dec 30, 2026):** dungeon entrances may sit behind items; seed logic decides what is reachable.

## Screen grid

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Decided by Bryce (Dec 27):** an 8 by 8 grid, 64 screens, kept for now. Bryce expects it will be too small later, and the overworld will be finalized later. Each one is a 1920x1080 screen (20 by 11.25 tiles of 96 px) like the current overworld. (Originally decided as 320x180; the game moved to native 1920x1080 on Dec 31, 2026.) Columns are A to H from west to east. Rows are 1 to 8 from north to south. The current overworld becomes screen **D4, Ember Clearing**, kept as it is except that its walls open where a neighboring screen exists.

**Superseded (Dec 30, 2026):** this grid, its ASCII map and its screen list describe a single map state. The overworld is three states of the same grid (present, past and future; CORRUPTION_MECHANICS.md, Map states), and draft rule OW1 asks for all three to be laid out together. The grid below is kept as the present-state starting point.

![Overworld grid](art/overworld_grid.png)

### ASCII map

```
      A            B            C            D            E            F            G            H
   +------------+------------+------------+------------+------------+------------+------------+------------+
 1 | A1         | B1         | C1         | D1         | E1         | F1         | G1         | H1         |
   | West Peak  | High Pass  | North      | Summit     | East       | Frost      | Frozen     | Sky Ledge  |
   | ^GLIDE     |            | Highlands  | Shrine D10 | Ridge D6   | Overlook ^ | Tarn       | ^GLIDE     |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 2 | A2         | B2         | C2         | D2         | E2         | F2         | G2         | H2         |
   | Root Warren| Old Growth | North      | North      | Gale       | Frost      | Frozen     | East       |
   | D8         |            | Woods      | Approach   | Heights D3 | Foothills  | Shore      | Cliffs ^   |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 3 | A3         | B3         | C3         | D3         | E3         | F3         | G3         | H3         |
   | West Woods | Mossback   | West       | Crypt      | East Road  | Lake       | North Isle | Far        |
   |            | Pasture    | Meadow     | Approach   |            | Shore ~    | ~RAFT      | North Isle |
   |            |            |            |            |            |            |            | ~RAFT      |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 4 | A4         | B4         | C4         | D4         | E4         | F4         | G4         | H4         |
   | Burrow     | Hamlet     | West       | EMBER      | River      | Lake       | Mid Isle   | East Isle  |
   | Fields     | $ +        | Orchard    | CLEARING   | Bank ~     | ~RAFT      | ~RAFT      | ~RAFT      |
   |            |            |            | START, D1  |            |            |            |            |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 5 | A5         | B5         | C5         | D5         | E5         | F5         | G5         | H5         |
   | Thorn      | Bog Edge   | South      | South Road | River      | Lake       | South Isle | Far        |
   | Thicket D7 |            | Meadow     |            | Mouth ~    | ~RAFT      | ~RAFT      | South Isle |
   |            |            |            |            |            |            |            | ~RAFT      |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 6 | A6         | B6         | C6         | D6         | E6         | F6         | G6         | H6         |
   | Beast      | Deep Bog   | Bog        | South      | Delta      | Lake       | South      | East Beach |
   | Hollows D9 | ~MOUNT     | Crossing   | Marsh      | ~MOUNT     | ~RAFT      | Shore      |            |
   |            |            | ~MOUNT     |            |            |            |            |            |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 7 | A7         | B7         | C7         | D7         | E7         | F7         | G7         | H7         |
   | Wild       | Bog        | South      | South      | Tidal      | Reed Beds  | South      | Southeast  |
   | Thicket    | Hollow     | Woods      | Gate       | Flats D4   |            | Beach      | Shore      |
   |            | ~MOUNT     |            |            |            |            |            |            |
   +------------+------------+------------+------------+------------+------------+------------+------------+
 8 | A8         | B8         | C8         | D8         | E8         | F8         | G8         | H8         |
   | Deep       | Southwest  | South      | Bark Coast | Shell      | Tide       | Heartseed  | Sunken     |
   | Thicket    | Corner     | Clearing   |            | Beach D5   | Pools      | Isle ~RAFT | Grotto     |
   |            |            |            |            |            |            |            | ~RAFT      |
   +------------+------------+------------+------------+------------+------------+------------+------------+
```

Legend: `D1`–`D10` dungeon entrance. `^` high ground with a glider launch or landing. `~RAFT` water or island reached by the River Raft. `~MOUNT` shallow bog crossed by the Mossback Mount. `$` shop. `+` healing spot. `START` new-game start.

### Screen list

| Screen | Name | Region | Contents |
| --- | --- | --- | --- |
| A1 | West Peak | Highlands | High ledge with a glider launch. Optional check `ow_west_peak_glide`. |
| B1 | High Pass | Highlands | Pass between the west peak and the north. Waystone. |
| C1 | North Highlands | Highlands | Open highland. |
| D1 | Summit Shrine | Highlands | **Dungeon 10** entrance (Mosslight Spores). Waystone. |
| E1 | East Ridge | Highlands | **Dungeon 6** entrance (Frostbloom Lantern). |
| F1 | Frost Overlook | Highlands | High ledge, glider launch toward H1. Optional check `ow_frost_overlook_glide`. |
| G1 | Frozen Tarn | Highlands | Frozen lake. Optional check `ow_frozen_tarn_thaw` (Emberseed melts the ice). |
| H1 | Sky Ledge | Highlands | Isolated ledge reached only by gliding. Optional check `ow_sky_ledge`. |
| A2 | Root Warren | West | **Dungeon 8** entrance (Burrow Form). |
| B2 | Old Growth | West | Forest. Creature guardian blocks an optional grove, `ow_old_growth_mask` (Wildspeak Mask). |
| C2 | North Woods | North | Forest path. **Dungeon 2, Hanging Canopy**, entrance (Vine Whip). **Default** location. |
| D2 | North Approach | North | Road north from the crypt. |
| E2 | Gale Heights | North | **Dungeon 3** entrance (Galeleaf Fan). |
| F2 | Frost Foothills | Northeast | Path up to Dungeon 6. |
| G2 | Frozen Shore | Northeast | Shore of the lake. |
| H2 | East Cliffs | Northeast | Cliff path. |
| A3 | West Woods | West | Forest. |
| B3 | Mossback Pasture | West | Open field. **Default** seed-zero home of the Mossback Mount, `ow_pasture_mount`. |
| C3 | West Meadow | Center | Meadow west of the crypt. |
| D3 | Crypt Approach | Center | Road up to the crypt. |
| E3 | East Road | Center | Road east toward the lake. |
| F3 | Lake Shore | Lake | Dock. **Default** seed-zero home of the River Raft, `ow_lake_shore_raft`. |
| G3 | North Isle | Lake | Island. Optional check `ow_north_isle`. |
| H3 | Far North Isle | Lake | Island. Optional check `ow_far_north_isle`. |
| A4 | Burrow Fields | West | Fields with soft soil. |
| B4 | Hamlet | West | Village. Shop and healing spot. |
| C4 | West Orchard | Center | Orchard. Optional check `ow_orchard_ledge` (Vine Whip post). |
| D4 | Ember Clearing | Center | **The current overworld screen.** New-game start. Twelve clock-face doors: Dungeon 1 at hour 1, Dungeon 2 at hour 2, Dungeon 3 at hour 3; hours 4–12 closed. Waystone. |
| E4 | River Bank | Lake | Dock on the lake's west bank. |
| F4 | Lake | Lake | Open water, crossed by raft. |
| G4 | Mid Isle | Lake | Island. Optional check `ow_mid_isle`. |
| H4 | East Isle | Lake | Island. Optional check `ow_east_isle`. |
| A5 | Thorn Thicket | West | **Dungeon 7** entrance (Thornbloom Bow). |
| B5 | Bog Edge | Southwest | Edge of the bog. |
| C5 | South Meadow | South | Meadow. |
| D5 | South Road | South | Road south. |
| E5 | River Mouth | Lake | Dock where the river meets the lake. |
| F5 | Lake | Lake | Open water. |
| G5 | South Isle | Lake | Island. Optional check `ow_south_isle`. |
| H5 | Far South Isle | Lake | Island. Optional check `ow_far_south_isle`. |
| A6 | Beast Hollows | Southwest | **Dungeon 9** entrance (Beastcall Whistle). |
| B6 | Deep Bog | Southwest | Shallow bog. Optional check `ow_deep_bog_mount`. |
| C6 | Bog Crossing | Southwest | Shallow bog. |
| D6 | South Marsh | South | Marsh on firm ground. |
| E6 | Delta | South | Shallow bog at the river delta. |
| F6 | Lake | Lake | Open water. |
| G6 | South Shore | Southeast | Shore path. |
| H6 | East Beach | Southeast | Beach. Shop. |
| A7 | Wild Thicket | Southwest | Creature guardian blocks an optional hollow, `ow_wild_thicket_mask`. |
| B7 | Bog Hollow | Southwest | Shallow bog. Optional check `ow_bog_hollow_mount`. |
| C7 | South Woods | South | Woods. |
| D7 | South Gate | South | Road south. Waystone. |
| E7 | Tidal Flats | South | **Dungeon 4** entrance (Tide Pearl). |
| F7 | Reed Beds | South | Reeds. |
| G7 | South Beach | Southeast | Beach. |
| H7 | Southeast Shore | Southeast | Shore. |
| A8 | Deep Thicket | Southwest | Deep woods. |
| B8 | Southwest Corner | Southwest | Woods. |
| C8 | South Clearing | South | Clearing. Healing spot. |
| D8 | Bark Coast | South | Coast. |
| E8 | Shell Beach | South | **Dungeon 5** entrance (Barkhide Shell). |
| F8 | Tide Pools | South | Pools. |
| G8 | Heartseed Isle | Lake | Island with a healing spring. **Default** seed-zero home of the Heartseed Relic, `ow_heartseed_isle_relic`. |
| H8 | Sunken Grotto | Lake | Island grotto. Optional check `ow_sunken_grotto`. |

**Superseded (Dec 30, 2026):** 21 of these 64 screens list no check, dungeon, shop, spring or waystone. Draft rule OW6 asks that every screen hold something or be labeled a connector, with at most 10% unlabeled empty screens per state (Default).

### Dungeon placement

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Default** placements. Dungeon 1, Dungeon 2, and Dungeon 3 entrances exist on the current overworld today, at clock hours 1, 2, and 3. Dungeon 1 is **Ember Crypt** and Dungeon 2 is **Hanging Canopy** (accepted by Bryce, Dec 27, 2026). Names for Dungeons 3 to 10 are deferred by Bryce (Dec 27), so they are listed by number and own item.

**Superseded (Dec 30, 2026):** this table places every dungeon on one map state and leaves every entrance requirement "Decided by logic / TBD". Draft rule OW4 asks for a map state and a stated vanilla entrance requirement for each dungeon, including the final tower in the present. Dungeon entrances can require items, as logic decides (Bryce, Dec 30, 2026).

| Dungeon | Own item | Screen | Region | Entrance requirement |
| --- | --- | --- | --- | --- |
| 1, Ember Crypt | Emberseed | D4 | Center | Decided by logic / TBD |
| 2, Hanging Canopy | Vine Whip | **C2, North Woods (Default)** | North | Decided by logic / TBD |
| 3 | Galeleaf Fan | E2 | North | Decided by logic / TBD |
| 4 | Tide Pearl | E7 | South | Decided by logic / TBD |
| 5 | Barkhide Shell | E8 | South | Decided by logic / TBD |
| 6 | Frostbloom Lantern | E1 | Northeast highlands | Decided by logic / TBD |
| 7 | Thornbloom Bow | A5 | West | Decided by logic / TBD |
| 8 | Burrow Form | A2 | West | Decided by logic / TBD |
| 9 | Beastcall Whistle | A6 | Southwest | Decided by logic / TBD |
| 10 | Mosslight Spores | D1 | North highlands | Decided by logic / TBD |

**Dungeon 2.** LEVEL_DESIGN.md describes its second layout concept, L-B, as a flooded vault, but that concept belongs to an older item set (Grapple Hook). ITEM_DESIGN.md makes Vine Whip the Dungeon 2 item: it swings from branches and posts. The Dungeon 2 spec ([DUNGEON_2.md](DUNGEON_2.md)) names it Hanging Canopy, a ruined walkway strung between giant trees, and does not place its overworld entrance. **Default:** Hanging Canopy sits at **C2, North Woods**, a forest screen two screens north and one west of the start, which suits a vine and branch theme and puts the second seed-zero dungeon close to the first. Its entrance location is an open question. For now the game has the Dungeon 2 entrance on the current overworld screen (D4), at clock hour 2, not at C2.

The seed-zero order runs outward from the center: D1 in the center, D2 and D3 to the north, D4 and D5 to the south, D6 in the northeast, D7 to D9 in the west and southwest, and D10 at the northern summit. This order is only a suggestion for seed zero.

## Movement between screens

- **Decided by Bryce (Dec 27):** screens scroll into each other, in the classic 16-bit top-down style, rather than flipping. When the hero walks off a screen edge, the view scrolls to the neighboring screen.
- Edges blocked by terrain (cliffs, deep water, bog) stop the player unless the matching item is owned.
- Each overworld screen keeps `From*` arrival markers for each edge it connects to, following the `room.gd` convention.

## Overworld enemies

The current overworld has no enemies. The enemy roster ([ENEMY_DESIGN.md](ENEMY_DESIGN.md)) proposes overworld enemies.

- **Decided by Bryce (Dec 27):** a killed overworld enemy stays gone while the player remains on the overworld. It respawns after the player enters a cave or dungeon and comes back out to the overworld.
- **Decided by Bryce (Dec 27):** all regular enemies deal 1 damage for now. Damage tuning comes later.
- **Default:** "remains on the overworld" includes scrolling between overworld screens, so moving to the next screen does not bring enemies back.

## Overworld items and the optional areas they gate

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Decided by Bryce, Dec 30, 2026:** no limit is placed on what overworld items can gate for now. They can be required; for example, all present-era items, including the present's overworld items, are needed before the past opens. The table below lists the optional areas the current plan gives them. **Superseded (Dec 30, 2026):** the earlier rule that all six overworld items open optional content only.

| Item | Optional area it opens | Screens | Way back (I8) |
| --- | --- | --- | --- |
| Leaf Glider | Sky Ledge and the high ledges | A1, F1 to H1 | Ledge paths down, or a cave exit to H2 |
| River Raft | Lake islands | G3, H3, G4, H4, G5, H5, G8, H8, and the water screens F4, F5, F6 | Docks connect both ways, as ITEM_DESIGN.md requires |
| Mossback Mount | Shallow bogs of the southwest and delta | B6, C6, E6, B7 | Bog edges lead back to firm ground |
| Waystone Chime | Nothing. Fast travel only | Waystones at D4, B1, D1, D7 | Not applicable |
| Heartseed Relic | Nothing by itself. Never a logic key | Found on G8 | Not applicable |
| Wildspeak Mask | Creature-guarded groves | B2, A7 | The calmed guardian stays calm, and the path stays open both ways |

**Default:** the current plan uses the Mossback Mount for the optional bog checks. Whether it is required to reach a dungeon or for other progress is decided by logic.

**Default seed-zero homes of the overworld items** (ITEM_DESIGN.md lists them only as "Overworld"):

| Item | Default seed-zero location | Why |
| --- | --- | --- |
| Leaf Glider | `ow_west_peak_glider`, a chest on A1 at the top of the walking path up the peak | The cliff above a safe meadow is the teaching spot (I3) |
| River Raft | F3, Lake Shore dock | "A dock beside the start" |
| Mossback Mount | B3, Mossback Pasture | "A short open field" |
| Waystone Chime | B4, Hamlet | Close to the D4 waystone, so two waystones are near each other |
| Heartseed Relic | G8, Heartseed Isle, beside its healing spring | "A relic beside a healing spring"; on an island, so it is optional |
| Wildspeak Mask | `ow_west_woods_mask`, a chest on A3 on the forest path before the B2 guardian | The player sees the guardian first (I3) |

## Overworld checks for the randomizer

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Check IDs follow the Dungeon 1 pattern: `ow_<screen>_<what>`. Required logic lists only each check's direct gate. "No direct gate" means the check itself needs no item. Dungeon-local keys never appear in overworld logic. Every overworld item check is shuffleable by default (decided Dec 27, 2026).

| Check ID | Screen | Default seed-zero contents | Required logic |
| --- | --- | --- | --- |
| `ow_crypt_approach_cache` | D3 | Currency | No direct gate |
| `ow_west_meadow_cache` | C3 | Currency | No direct gate |
| `ow_hamlet_gift` | B4 | Heart piece | No direct gate |
| `ow_pasture_mount` | B3 | Mossback Mount | No direct gate |
| `ow_lake_shore_raft` | F3 | River Raft | No direct gate |
| `ow_hamlet_chime` | B4 | Waystone Chime | No direct gate |
| `ow_west_peak_glider` | A1 | Leaf Glider | No direct gate |
| `ow_west_woods_mask` | A3 | Wildspeak Mask | No direct gate |
| `ow_north_woods_cache` | C2 | Currency | No direct gate |
| `ow_south_clearing_cache` | C8 | Heart piece | No direct gate |
| `ow_east_beach_cache` | H6 | Currency | No direct gate |
| `ow_hamlet_shop_1` | B4 | Shop slot | Currency only |
| `ow_hamlet_shop_2` | B4 | Shop slot | Currency only |
| `ow_east_beach_shop_1` | H6 | Shop slot | Currency only |
| `ow_orchard_ledge` | C4 | Heart piece | Vine Whip |
| `ow_crypt_fog_hollow` | D3 | Currency | Galeleaf Fan |
| `ow_south_meadow_pool` | C5 | Heart piece | Tide Pearl |
| `ow_west_orchard_gust` | C4 | Currency | Barkhide Shell |
| `ow_frozen_tarn_thaw` | G1 | Heart piece | Emberseed |
| `ow_east_road_target` | E3 | Currency | Thornbloom Bow |
| `ow_burrow_fields_soil` | A4 | Heart piece | Burrow Form |
| `ow_west_woods_fetch` | A3 | Currency | Beastcall Whistle |
| `ow_root_warren_dark` | A2 | Heart piece | Mosslight Spores |
| `ow_west_peak_glide` | A1 | Currency | Leaf Glider |
| `ow_frost_overlook_glide` | F1 | Heart piece | Leaf Glider |
| `ow_sky_ledge` | H1 | Heart piece | Leaf Glider |
| `ow_north_isle` | G3 | Currency | River Raft |
| `ow_far_north_isle` | H3 | Heart piece | River Raft |
| `ow_mid_isle` | G4 | Currency | River Raft |
| `ow_east_isle` | H4 | Heart piece | River Raft |
| `ow_south_isle` | G5 | Currency | River Raft |
| `ow_far_south_isle` | H5 | Currency | River Raft |
| `ow_heartseed_isle_relic` | G8 | Heartseed Relic | River Raft |
| `ow_sunken_grotto` | H8 | Heart piece | River Raft |
| `ow_deep_bog_mount` | B6 | Heart piece | Mossback Mount |
| `ow_bog_hollow_mount` | B7 | Currency | Mossback Mount |
| `ow_old_growth_mask` | B2 | Heart piece | Wildspeak Mask |
| `ow_wild_thicket_mask` | A7 | Currency | Wildspeak Mask |

That is 38 overworld checks. **Superseded (Dec 30, 2026):** 38 checks cover one map state only, and 15 of them are currency. Draft rules OW7 (currency at most 20% of a state's checks, Default) and OW8 (a check budget per state, Default 0.4–0.7 checks per screen) replace this as the planning target; OW9 limits any one item to about a fifth of a state's gated checks (8 of these 38 sit behind the River Raft). Dungeon boss rewards are listed in each dungeon spec, not here.

**Placement columns (draft, Dec 30, 2026):** OW26 asks for a viewing-spot column and a pattern tag beside each check, and for every alternate solution in the required-logic column. This table predates that rule.

Logic notes:

- **Currency in shop logic.** Shop slots need enough currency. Whether currency counts in logic is an open question. **Default:** shop slots are treated as reachable whenever the shop itself is reachable, because currency drops from pods and enemies everywhere.
- **Heartseed Relic** never appears in any requirement.
- **Waystone Chime**: whether it appears in any requirement is decided by logic.
- **Heart pieces.** How many heart pieces make a Heart Container is not decided. **Default:** heart pieces are ordinary optional checks.
- **Global shuffle.** Any overworld check may hold any item. Logic must confirm that every dungeon entrance and every required check stays reachable for each seed. Entering or reaching the dungeon can require other items, as logic decides.
- **Local shuffle.** Overworld checks join the global pool only. **Default:** in local key shuffle, overworld checks may hold anything except dungeon-local small keys and Boss Keys, which stay in their own dungeon.

## Retroactive progression

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

DESIGN.md asks that late-game items list at least one retroactive unlock of earlier areas, and that the fixed playthrough leave areas under-explored so the randomizer can send players back. The two hard rules still apply:

- **C1.** Inside a dungeon, the critical path may require only that dungeon's own item, plus keys. Entering or reaching the dungeon can require other items, as logic decides. No retroactive hook is ever on a critical path inside a dungeon.
- **C2.** Later dungeon items unlock optional content in earlier areas. Overworld items are exempt from C2 for now (Decided by Bryce, Dec 30, 2026).

### Later dungeon items opening earlier overworld areas

| Later item | Earlier area reopened | Check |
| --- | --- | --- |
| Vine Whip (D2) | Post across a gap in the West Orchard, next to the start | `ow_orchard_ledge` |
| Galeleaf Fan (D3) | Fog hollow on the Crypt Approach | `ow_crypt_fog_hollow` |
| Tide Pearl (D4) | Deep pool in the South Meadow | `ow_south_meadow_pool` |
| Barkhide Shell (D5) | Gusty ledge in the West Orchard | `ow_west_orchard_gust` |
| Emberseed (D1) | Ice over the Frozen Tarn, in the northeast. D1 is the earliest dungeon, so this hook matters when a shuffle puts the Emberseed late | `ow_frozen_tarn_thaw` |
| Thornbloom Bow (D7) | Wooden target across a gap on the East Road | `ow_east_road_target` |
| Burrow Form (D8) | Soft soil in the Burrow Fields | `ow_burrow_fields_soil` |
| Beastcall Whistle (D9) | Item on a ledge in the West Woods that the companion fetches | `ow_west_woods_fetch` |
| Mosslight Spores (D10) | Dark hollow near the Root Warren | `ow_root_warren_dark` |

Each hook is visible early and marked by a landmark (R13): a post, a fog bank, a dark pool, a wind-bent tree, a sheet of ice, a wooden target, a patch of soft soil, a ledge with a glint, and a dark cave mouth.

Dungeon 1 already has three inside hooks for later items: Burrow Form, Galeleaf Fan and Vine Whip (DUNGEON_1.md). The overworld hooks above add reasons to return to the area around it.

### Overworld items opening earlier areas

The overworld items are not tied to a dungeon, so in a shuffled run they can arrive at any time. Each one reopens optional spots spread across the map, including near the start:

- **Leaf Glider:** the Sky Ledge and the high ledges in the north.
- **River Raft:** the lake islands in the east.
- **Mossback Mount:** the southwest bogs.
- **Wildspeak Mask:** the guarded groves in the west and southwest.

### Under-explored areas

**Default:** each region keeps at least two optional spots that need a later item, so there is always a reason to come back. Draft rule OW20 raises the default to at least 3 visible-but-gated checks per region and state (**Superseded (Dec 30, 2026):** the default of two). Draft rule OW3 extends this to map states: every era-locked place has a visible reason to revisit it in another era. DESIGN.md leaves the minimum number undecided.

## Shops and healing spots

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

| Place | Screen | Type | Notes |
| --- | --- | --- | --- |
| Hamlet shop | B4 | Shop | **Default:** two shop slots. Sells healing and currency items in seed zero. |
| East Beach shop | H6 | Shop | **Default:** one shop slot. Reached on foot along the south shore. |
| Hamlet spring | B4 | Healing | Restores health for free. |
| South Clearing spring | C8 | Healing | Restores health for free. |
| Heartseed Isle spring | G8 | Healing | The spring beside the Heartseed Relic's default home. Reached by raft. |

**Default:** healing spots are free springs, and shops sell recovery items for currency. Prices and stock are open questions.

**Decided by Bryce (Dec 27):** shop items will be in the randomizer pool eventually. The first goal is a working vanilla playthrough, so shop randomization comes after that. Until then, the shop slots listed as checks above are vanilla shop stock.

## Travel and fast travel

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

- **Mossback Mount** runs faster on open ground and crosses shallow bogs. On firm ground it is a speed convenience only.
- **River Raft** travels between docks: F3, E4, E5, G6 and the island docks. Every dock connects both ways.
- **Leaf Glider** makes one-way glides from high ground to lower ground, which work as shortcuts. Every landing has a walking way back (I8).
- **Waystone Chime** warps between activated waystones. **Default** waystones: D4 Ember Clearing, B1 High Pass, D1 Summit Shrine, D7 South Gate. A waystone activates when the player touches it. Whether fast travel is required is decided by logic. **Superseded (Dec 30, 2026):** four waystones cover one map state. Draft rule OW13 scales fast travel to three states, with at least one fast-travel point in each major region and usable points in each state (Default 2–3 per state). Travel between states (the one-way travel item, fixed return points in the past, and future warp points) is covered by OW12 and OW14.
- **Tide Pearl** (Dungeon 4) lets the player swim, which can open optional water shortcuts. **Default:** swimming is not needed for any route the raft serves.

## Rough concepts (placeholder, pending story)

> **Tentative choice (Bryce, Dec 30, 2026, 7:53 PM):** Concept A is the tentative layout. Concepts B and C are set aside and kept below for reference.
>
> **Not final. Placeholder, pending story.** Three alternative macro-layouts for the three-state 8x8, sketched to test the draft rules above. They reuse the existing screen positions and region names from the [Screen grid](#screen-grid) only as a starting point; nothing here assigns final places, names or looks. For the sketch, the small Northeast region is drawn as part of the Highlands and Lake. Visual style comes from Story Bot later, so no style notes are given. Dungeons 3–10 are shown by number only. All item names are placeholders.

Legend for all grids: `D1`–`D10` dungeon entrance in that state; lowercase `d1`–`d10` a sealed or ruined entrance visible in that state but entered in another (OW3); `TW` the main antagonist's tower (all three states in Concept A; present only in the set-aside Concepts B and C); the new-game start is present D4, which shows `D1` in Concept A and `S` in Concepts B and C; `r` fixed return point (past to present); `w` future warp point; `f` fast-travel point; `=` connector screen; `~` water; `#` blocked terrain (cliff, ruin or chasm); other letters are region screens: `C` Center, `N` North, `H` Highlands, `W` West, `L` Lake, `S` South (region), `E` Southwest, `K` Southeast. The tower position (D3, one screen north of the start) is a proposal only.

### Concept A: Era split by progression (tentative layout)

> **Tentative (Bryce, Dec 30, 2026, 7:53 PM). Story-dependent.** 10 dungeons: 3 in the present (D1–D3), 5 in the past (D4–D8) and 2 in the future (D9–D10). Separately, the main antagonist's tower persists across all three states. The two future dungeon items are locked to the future. All screen positions, travel points and check counts below are rough proposals.

```
Present                               Past                                  Future
     A   B   C   D   E   F   G   H         A   B   C   D   E   F   G   H         A   B   C   D   E   F   G   H
1    H   H   f d10  d6   H   H   H    1    H   H   f d10  D6   H   H   H    1    H   H   f D10  d6   H   H   H
2   d8   W  D2   =  D3   H   H   H    2   D8   r  d2   =  d3   H   r   H    2   d8   w  d2   N  d3   H   w   H
3    W   W   C  TW   C   L   L   L    3    W   W   C  TW   C   =   L   L    3    =   W   #  TW   =   L   L   L
4    W   #   C  D1   L   ~   L   L    4    W   =   r  d1   f   L   L   L    4    W   #   w  d1   f   ~   L   L
5   d7   =   S   =   L   ~   L   L    5   D7   E   S   S   L   L   r   L    5   d7   E   S   S   L   ~   w   L
6   d9   E   E   S   S   ~   f   K    6   d9   E   E   S   S   =   K   K    6   D9   E   E   S   S   ~   K   K
7    E   E   S   f  d4   S   K   K    7    E   E   r   S  D4   S   K   K    7    E   E   w   #  d4   S   K   K
8    E   E   S   S  d5   S   L   L    8    E   E   S   f  D5   S   r   L    8    E   E   S   f  d5   S   w   L
```

| Dungeon | State | Screen | Vanilla entrance requirement (rough proposal) |
| --- | --- | --- | --- |
| D1, Ember Crypt (Emberseed) | Present | D4, shared with the new-game start | Open |
| D2, Hanging Canopy (Vine Whip) | Present | C2 | Open |
| D3 (Galeleaf Fan) | Present | E2 | Open |
| D4 (Tide Pearl), D5 (Barkhide Shell), D6 (Frostbloom Lantern), D7 (Thornbloom Bow), D8 (Burrow Form) | Past | E7, E8, E1, A5, A2 | Travel item, which reaches the past; no further gate proposed |
| D9 (Beastcall Whistle), D10 (Mosslight Spores) | Future | A6, D1 | Future unlocked and a way to reach it; how the hero travels there is open |
| Tower (separate) | Present, past and future | D3 in every state | Present: past-only final-access item, as in current vanilla progression. Past and future: open |

All item names are placeholders. Dungeon 5 has three exterior entrances in [DUNGEON_5.md](DUNGEON_5.md); the sketch shows its main entrance on past E8, and the other two need nearby past screens.

**Logic implication (open question for Bryce):** with item shuffle on, does "locked to the future" mean only that the D9 and D10 items are found in future dungeons in vanilla, so that they join the global shuffle like every other item? Or are they an explicit exception that the randomizer can place only in future checks? Every item check is shuffleable unless Bryce names an exception. This draft does not decide it (see decision 20).

- **How routes differ by era:** in the present, B4 blocks the west side of the center, and the lake needs the raft. In the past, B4 is an open crossing and the lake is lower, so the east islands join the mainland by land. In the future, B4, C3 and D7 are collapsed (`#`), and the lake fills again; A3 and E3 are connector routes. The tower at D3 stays in place across all three states and serves as a shared landmark. **Story-dependent:** why each change happened, and what the tower is in each era.
- **Revisits:** every dungeon shows a sealed or ruined entrance in the two states where it cannot be entered (OW3).
- **Travel:** the travel item goes one way from the present to the past (first pass). Past return points `r` lead back to the present from B2, G2, C4, G5, C7 and G8. Future warp points `w` sit at the same six grid positions, as a rough proposal only; where they send the hero (present, past or a choice) is undecided. In both sketches, every land screen is within 3 screen steps of a return or warp point (OW12), avoiding blocked screens and water. Fast-travel points `f`: present C1, D7 and G6; past and future C1, E4 and D8 (OW13). Exact travel details and spots remain deferred.
- **Rough overworld checks:** present about 32, past about 40, future about 32 (about 104 total). Per screen: 0.50, 0.63 and 0.50, within OW8. The past gets the most because it holds five dungeons; the present loses some to reflect three dungeons, and the future gains some to support its two dungeons. Dungeon checks and Underway checks are not included.
- **Runs before the future unlocks:** under [CORRUPTION_MECHANICS.md](CORRUPTION_MECHANICS.md#map-states), the future opens only at the end of the second randomized run. Vanilla and earlier runs therefore need to work without D9, D10 and their items unless Bryce changes the unlock timing.
- **Needs from Story Bot:** what links each group of dungeons to its era; what the tower is in the story, where it stands and what the hero can do inside it in each era; how the hero reaches the two future dungeons; whether the future has settlements or only ruins.

**Superseded (Dec 30, 2026):** the earlier Concept A split of D1–D5 in the present, D6–D10 in the past, no future dungeons, and the tower in the present only.

### Concept B: Interleaved regions (set aside)

> **Set aside (Dec 30, 2026):** kept for reference only; Bryce tentatively chose Concept A. This sketch keeps its original dungeon split.

Regions alternate between eras, so the hero switches states more often, and a dungeon in one era can be reached by a route through another era.

```
   Present                         Past                            Future
     A   B   C   D   E   F   G   H    A   B   C   D   E   F   G   H    A   B   C   D   E   F   G   H
1    H   f   H d10  D6   H   H   H    H   f   # D10   H   H   H   H    H   w   H d10   H   H   H   H
2   d8   W  D2   =  D3   L   L   L   D8   W   C   #   N   L   L   L    W   W   C   N   N   L   L   #
3    W   W   C  TW   C   L   L   L    W   W   C   C   C   L   L   L    W   W   C   C   C   L   L   L
4    W   W   C   S   C   ~   L   L    W   W   C   C   C   L   L   L    W   W   C   C   C   ~   L   L
5   d7   =   S   =   S   ~   L   L   D7   =   S   r   S   L   L   L    #   E   S   S   S   ~   L   w
6   d9   E   S   S   S   ~   L   K   D9   E   S   S   S   L   L   K    #   #   S   S   S   ~   L   K
7    E   E   S   f  D4   S   K   K    E   E   S   S   S   S   K   K    E   E   S   S   S   S   K   K
8    E   E   S   S  D5   L   L   L    E   r   S   S   S   L   L   L    #   #   S   =   S   L   L   L
```

- **Dungeon states (vanilla proposal):** present D1 (D4), D2 (C2), D3 (E2), D4 (E7), D5 (E8), D6 (E1) and the tower (D3); past D7 (A5), D8 (A2), D9 (A6), D10 (D1). In this sketch the west and southwest lean on the past, while the center, north, lake and south stay present-focused.
- **How routes differ by era:** in the past the north approach (D2) is blocked by a cliff (`#`) while the west opens, so the way to the past west dungeons runs through the southwest; the lake is lower in the past, as in Concept A. The future keeps the present's shape but breaks the southwest edge.
- **Travel:** past return points at D5 and B8; future warp points at B1 and H5.
- **Rough checks:** present about 36, past about 36, future about 30 (about 102 total).
- **Needs from Story Bot:** which regions thrived in the past and which fell first; whether any region exists in only one era (as Oracle of Ages' Deku Forest is past only).

### Concept C: The past as a transit layer (set aside)

> **Set aside (Dec 30, 2026):** kept for reference only; Bryce tentatively chose Concept A. This sketch keeps its original dungeon split.

The present is split into pockets by cliffs and water. The prosperous past has the bridges and roads that link those pockets, so the past is how the hero crosses the map, and the future breaks those links again in some places.

```
   Present                         Past                            Future
     A   B   C   D   E   F   G   H    A   B   C   D   E   F   G   H    A   B   C   D   E   F   G   H
1    H   f   # d10  d6   H   H   H    H   f   = D10   H   H   H   H    H   H   w d10  d6   H   H   H
2   d8   #  D2   N  D3   L   L   L   D8   =   C   =   N   L   L   L    W   #   C   N   N   L   L   #
3    W   #   C  TW   #   L   L   L    W   =   C   C   =   L   L   L    W   #   C   C   #   L   L   L
4    W   #   C   S   #   ~   L   L    W   =   C   C   =   L   L   L    W   #   C   C   C   ~   L   L
5   d7   #   S   S   S   ~   L   L   D7   =   r   =   S   L   L   L    #   #   S   S   S   ~   L   w
6   d9   #   S   S   S   ~   L   K   D9   =   S   S   S   L   L   K    #   #   S   S   S   ~   L   K
7    E   #   S   f  D4   S   K   K    E   =   S   S   S   S   K   K    E   E   S   f   S   S   K   K
8    E   E   S   S  D5   L   L   L    E   r   S   S   S   L   L   L    #   #   S   S   S   L   L   L
```

- **Dungeon states (vanilla proposal):** present D1 (D4), D2 (C2), D3 (E2), D4 (E7), D5 (E8) and the tower (D3); past D6 (E1), D7 (A5), D8 (A2), D9 (A6), D10 (D1). The west column is cut off from the center in the present and joined to it by past roads (`=` on B2–B7 and C1).
- **How routes differ by era:** present column B and parts of the north and east are barriers (`#`); in the past those barriers are open roads, and the lake is lower. The future keeps many present barriers, and its warp points become the way across.
- **Travel:** past return points at C5 and B8; future warp points at C1 and H5. Because the past is a transit layer, OW12 return coverage matters most here.
- **Rough checks:** present about 34, past about 38, future about 26 (about 98 total).
- **Needs from Story Bot:** what the prosperous past built (bridges, roads, waterworks) and what ruined it; whether the future's breaks follow the antagonist's corruption.

### Concept comparison

| | A: Era split (tentative) | B: Interleaved (set aside) | C: Past as transit (set aside) |
| --- | --- | --- | --- |
| State switching | Few switches; one long past visit, then a later future visit | More switches | Many switches; past used to cross |
| Dungeons (present / past / future) | 3 / 5 / 2 | 6 / 4 / 0 | 5 / 5 / 0 |
| Tower | All three states | Present only | Present only |
| Main risk | The past can feel like a separate late game; future dungeons are unavailable until the future unlocks | Harder to read which era holds what | One-way past travel plus transit raises soft-lock risk (OW12, OW16) |
| Closest reference | Oracle of Ages era split | ALTTP two-world heart pieces | ALBW Lorule canyons |

## Implementation notes (for later, not part of this design task)

- New overworld screens need their own scene files. The music and footstep checks in `game.gd` and `player.gd` match only `overworld.tscn`, so they would need to recognize every overworld screen, for example by a folder or a flag on `room.gd`.
- `room.gd` sets `Game.current_dungeon_id` to `dungeon_1` on the overworld. Overworld checks should use their own IDs and not depend on the current dungeon.
- Gates check item-table entries, never item names (AGENTS.md).
- Defeat on the overworld reloads the current screen. Whether that stays, or the hero returns to the last healing spot or waystone, is an open question.

## Open questions for Bryce

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

1. **Dungeon 2 entrance.** The default is C2, North Woods. Should Hanging Canopy go there, or somewhere else?
2. **Dungeon entrances and items.** Which dungeon entrances, if any, should require items? The entrance requirements are not decided yet. **Update (Dec 30, 2026):** Bryce decided dungeon entrances can require items, as logic decides; draft rule OW4 asks for each vanilla requirement to be stated.
3. **Seed-zero homes of the six overworld items.** Are the defaults in the table above right?
4. **Currency in shop logic.** Once shop slots are randomized, does currency count in logic?
5. **Heart pieces.** How many heart pieces make a Heart Container?
6. **Waystones.** Are four waystones enough, and should they need activation? **Superseded (Dec 30, 2026):** see decision 9 under [Decisions for Bryce](#decisions-for-bryce) and draft rule OW13.
7. **Overworld defeat.** Should the hero restart on the screen where they fell, or at the last spring or waystone?
8. **Castle sprite.** The current overworld shows a castle over the Dungeon 1 entrance. Should the Ember Crypt keep that look or get its own entrance art? **Built as:** the clock-face hub uses pixel-font labels (`Dungeon 1` through `Dungeon 10`, `Overworld`, `Tower`) and no castle, canopy, or shrine landmark sprites.
9. **Under-explored minimum.** How many come-back-later spots should each region have? The default is two. **Superseded (Dec 30, 2026):** draft rule OW20 proposes at least 3 visible-but-gated checks per region and state.

## Needs from Story Bot

Nothing in the draft rules or concepts is final until these arrive:

1. What each era looks like at shared landmarks, and which landmarks stay recognizable across all three states (STORY.md suggests visual versions of shared landmarks for each period).
2. Which places belong to each era, why the dungeons are split across them (tentatively D1–D3 present, D4–D8 past, D9–D10 future), and whether any place exists in only one era.
3. What the prosperous past built, and what ruined it, so era route changes (OW2) have a story reason.
4. What the ruined future looks like, and whether its breaks follow the antagonist's corruption.
5. The main antagonist's tower: its place in the story, where it stands, and how it persists across the present, past and future.
6. What the travel item and the past-only final-access item are, and how the hero reaches the future.
7. Whether actions in the past change the present, as in Oracle of Ages.
8. Which NPCs or hint sources exist in each era, for guidance (OW10) and for hints to hidden rewards (OW23).
9. Region and place names, once Story Bot provides them. Until then the existing region names stay as placeholders.
10. **Story-dependent placement:** whether the story supports a trading chain or collectible set (OW7), and what its steps and final reward mean.
11. **Story-dependent Underways:** what the small interiors are in each era, and how their mouths look ([UNDERWAYS.md](UNDERWAYS.md), UW16, UW21).

## Decisions for Bryce

Ordered by importance, so they can be asked one at a time. Nothing here is final.

1. **Draft rules.** Accept, change or reject OW1–OW26 and the Underways rules UW1–UW22, including the Default numbers: N = 3 screens for return and warp coverage (OW12, UW14), at most 10% unlabeled empty screens (OW6), currency at most 20% of a state's checks (OW7, UW10), luck and paid checks at most 10% (OW7), 0.4–0.7 checks per screen (OW8), about a fifth per gating item and about a quarter per placement pattern (OW9), 2–3 fast-travel points per state (OW13), the quick-dip and go-mode limits (OW17), at least 3 visible-but-gated checks per region and state (OW20), and at least 3 checks reopened per logic-key item (OW21).
2. **Concept (tentative, Bryce, Dec 30, 2026, 7:53 PM).** Concept A (era split) is the tentative layout. Concepts B and C are set aside for reference. Everything stays tentative and story-dependent.
3. **Dungeon states (tentative, Bryce, Dec 30, 2026, 7:53 PM).** 10 dungeons: D1–D3 in the present, D4–D8 in the past and D9–D10 in the future (Bryce confirmed this order). Separately, the main antagonist's tower persists across all three states. The D9 and D10 items are locked to the future; see decision 20 for item shuffle.
4. **Era differences.** Should each era change routes, or mostly looks? The draft rules assume routes (OW2).
5. **Grid size.** Should the 8x8 grid stay per state, given three states make up to 192 screens?
6. **Underways name (recorded Dec 30, 2026).** On Dec 30, 2026, Bryce chose "Underways" as the working name for in-game reference, superseding "caves" from earlier that day. The name may change later, and an Underway need not be a literal cave.
7. **Underway checks and density.** Should Underway checks count toward the overworld check density budget (OW8), or be budgeted separately?
8. **Visible shuffled checks.** Should a visible check show the sprite of the item placed there, with a neutral sprite otherwise (OW25)?
9. **Cross-state Underways.** Should any Underway link two map states in vanilla, or only through entrance shuffle (UW17)?
10. **Coupled exits.** Keep Underway exits coupled by default under entrance shuffle (UW18)?
11. **Tower position and roles.** Where the tower stands (the concepts propose D3 in all three states), whether its past and future versions can be entered, and whether the final boss stays in the present version only.
12. **Future travel.** How the hero reaches the future, and whether future warp points return the hero to the present, the past, or both.
13. **Travel item position.** Whether using the travel item keeps the hero on the same grid position, and whether it works anywhere or only at set places (deferred).
14. **Fast travel across states.** Whether waystones work in the past and future, or each state gets its own, and whether return points and future warp points can double as fast-travel points (OW13).
15. **Mini-dungeons.** Include 4–6 room mini-dungeons, or keep Underways at 4 rooms or fewer (UW2)?
16. **Entrance shuffle scope for services.** Should shops, healing spots and NPC houses count as Underways for entrance shuffle?
17. **Continue spawns.** Which predetermined Continue spawn points exist, and in which map states.
18. **Upgrade collectible.** Whether to add an upgrade collectible set or trading chain (OW7), and what it rewards.
19. **Heart pieces.** How many heart pieces make a Heart Container (existing open question 5).
20. **Future dungeon items under item shuffle.** When item shuffle is on, are the D9 and D10 items "locked to the future" only in vanilla (they join the global shuffle like every other item), or must the randomizer always place them in future checks? The second option would be an explicit exception to the shuffleable-by-default rule.
21. **Future dungeons before the future unlocks.** What replaces D9 and D10, and their items, in vanilla and in runs before the future unlocks? Or does the future unlock earlier?
