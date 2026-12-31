# Underways Design Rules

> **Draft rulebook for review (Dec 30, 2026). Nothing here is final.** **Underways** is the working name for in-game reference for small interior spaces entered from the overworld that are neither dungeons nor overworld. On Dec 30, 2026, Bryce chose "Underways" as the working name for in-game reference, superseding "caves" from earlier that day. The name may change later, and an Underway need not be a literal cave. They connect parts of the overworld, and they can hold item checks and puzzles. The name comes from [research/overworld/CAVES.md](research/overworld/CAVES.md) section 8 and describes function without pointing at any franchise. Rule IDs `UW1`–`UW22` are draft IDs, adapted from that research's `CV1`–`CV22`. Read alongside [OVERWORLD.md](OVERWORLD.md) (draft overworld rules `OW1`–`OW26`) and [DUNGEON_RULES.md](DUNGEON_RULES.md) (`DR1`–`DR16`).
>
> **Placeholder:** all item names are placeholders pending Bryce's item decisions. Dungeons 3–10 have no names yet. Anything that depends on story details is marked **Story-dependent**.

---

## 1. Standing Decisions (Do Not Override)

- **Every item check is shuffleable by default** (Dec 27, 2026), including Underway checks and shop slots.
- **Three map states (Dec 30, 2026):** present, past and future are three states of the same 8x8 grid. The future unlocks permanently at the end of the second randomized run.
- **Travel (first pass):** the travel item goes one way, present to past; fixed return points in the past lead back to the present; the future gets similar warp points. Details are deferred.
- **Entrance shuffle (Dec 30, 2026):** covers all entrances, including the final dungeon, can cross map states, and requires the future to be unlocked. Return trips going back through the same connection is a proposal in CORRUPTION_MECHANICS.md; UW18 adopts it as the default for Underways.
- **No soft-locks (I8):** every one-way route has a way back.
- **Enemies (Dec 27, 2026):** a killed overworld enemy stays gone until the hero enters an Underway or dungeon (Bryce's decision used the word "cave"); all regular enemies deal 1 damage.
- **Dungeon entrances can require items, as logic decides (Dec 30, 2026).** C1 applies only inside a dungeon.
- **Seed checking is deferred (Dec 29, 2026).** These rules describe layout, not the seed checker.

---

## 2. What counts as an Underway

An Underway is an interior entered from an overworld screen that is not a dungeon: item Underways, puzzle Underways, connectors, one-way drops, challenge rooms, shops, healing spots, NPC houses and secret interiors. Dungeons follow DUNGEON_RULES.md. Whether shops, healing spots and NPC houses count as Underways for entrance shuffle is a decision for Bryce (section 6).

## 3. Taxonomy

| # | Type | Exits | Typical size | Typical checks | Notes |
| --- | --- | --- | --- | --- | --- |
| T1 | Single-room item interior | 1 | 1 room | 1 (sometimes 2) | Walk-in or lightly gated |
| T2 | Mini-puzzle interior | 1 | 1–3 rooms | 1–2 | One puzzle idea |
| T3 | Multi-room connector | 2+ | 2–4 rooms | 0–2 | Links places walking cannot easily join |
| T4 | One-way interior | drop in, exit elsewhere | 1–3 rooms | 0–1 | Needs a way back (UW14) |
| T5 | Combat challenge room | 1 | 1–2 rooms | 1–2 | Fight as the gate |
| T6 | Healing spot | 1 | 1 room | 0 (service) | Overlaps the planned springs |
| T7 | Shop | 1 | 1 room | 0–3 slots | Shop slots join the pool later |
| T8 | NPC house or hint room | 1 | 1 room | 0–1 | Guidance (OW10) |
| T9 | Secret interior | 1, hidden | 1 room | 0–1 | Needs a tell or hint (OW23) |
| T10 | Mini-dungeon | 1 | 4–6 rooms | 2–4 | Optional; a decision for Bryce |

Types overlap: a connector can hold a puzzle and a check. Each Underway still gets one primary type (UW1).

---

## 4. Rules (`UW1`–`UW22`)

Each rule gives an imperative statement, a one-line rationale with research evidence, and a concrete check a designer runs before calling a layout done. Numbers marked **Default** are proposals.

### Scope and budgets

#### **UW1. Give every Underway one primary type** *(CV1)*
Assign each Underway one primary type from the taxonomy (T1–T10) before laying it out. It may add one secondary role, such as a connector that also holds a check.
- *Rationale:* ALTTP's cave labels sort cleanly into item caves, connectors, drop exits, shops, fairy fountains, hint rooms and games; a clear type sets what the player expects (CAVES sections 2.1 and 3).
- *Check:* Every Underway in the table has a primary type and at most one secondary role.

#### **UW2. Size budget: 1–4 rooms, mini-dungeons up to 6** *(CV2)*
Keep Underways to **1 room** (T1, T6–T9), **1–3 rooms** (T2, T4, T5) or **2–4 rooms** (T3 connectors). Mini-dungeons (T10) may use **4–6 rooms**. Nothing exceeds 6 rooms; anything larger is a dungeon and follows DR1.
- *Rationale:* ALTTP single caves are mostly one room and its connectors run about 2–6 rooms [est]; BotW shrines stay under about seven minutes; DR1 starts dungeons at 12 rooms (CAVES CV2).
- *Check:* Count room scenes per Underway; each is within its type's range and ≤6.

#### **UW3. Check budget per Underway** *(CV3)*
Give each Underway **0–2 shuffleable checks**; mini-dungeons and bounty rooms may hold **3–5**. A connector may hold 0 checks if the route itself is the reward. Target **about 1 check per Underway** on average (0.8–1.2).
- *Rationale:* Most ALTTP single caves hold 0 or 1 check; its three five-item rooms hold 5 each; Paradox Cave holds 7 across a large connector (CAVES 2.1).
- *Check:* Count checks per Underway against its type's limit, and total checks divided by Underway count.

#### **UW4. Every Underway earns its place** *(CV4)*
Every Underway gives at least one of: a shuffleable check, a connector or shortcut, a service (shop, healing, hint, spawn point), or a non-check reward (consumable, currency cache, healing). No Underway is empty.
- *Rationale:* About 7 of ALTTP's 68 single interiors hold nothing, and the randomizer labels three "a boring house"; DR12 allows non-check rewards in optional spots (CAVES 2.1).
- *Check:* Name each Underway's payoff; cut or fill any without one.

#### **UW5. Budget Underways per state and spread them across regions** *(CV5)*
Plan Underways for all three states together (OW1). **Default:** about 13–14 per state (section 5), at least one in each major region of each state, and no region holds more than a third of a state's Underways.
- *Rationale:* ALTTP spreads about 80 cave interiors over two large worlds; our 64-screen states are smaller, and 21 of 64 present screens list nothing (CAVES CV5; GAP_ANALYSIS gap 5).
- *Check:* Count Underways per state and per region against the budget.

### Checks, puzzles and reward feel

#### **UW6. Puzzle budget: one idea, at most one twist** *(CV6)*
A puzzle Underway has **one main puzzle idea** and **at most one twist or second step**. Mini-dungeons may use up to three steps of the same idea (introduce, reinforce, twist). No Underway uses dungeon-local keys.
- *Rationale:* BotW shrines build several puzzles on one concept and stay short; small spaces cannot carry a dungeon-style key chain (CAVES 4.1).
- *Check:* Name each puzzle idea and count steps (≤2; ≤3 in mini-dungeons); confirm no small keys or Boss Keys.

#### **UW7. Puzzle variety: no repeated idea in neighboring Underways** *(CV7)*
Use at least **6 different puzzle types** across all Underways, such as block push, cracked wall, gap glide, switch, light and dark, element change, burrow, diving, hazard crossing, combat, era comparison, or observation. No two Underways in the same region, or entered from neighboring screens, use the same main idea.
- *Rationale:* Blossom Tales reviewers tired of repeated puzzles, and Oracle of Ages players disliked repeating the same puzzles; DR13 applies the same variety idea to dungeons (CAVES 4.3).
- *Check:* List each puzzle idea, count distinct ideas (≥6), and check neighbors.

#### **UW8. Show or hint the reward from the entrance** *(CV8)*
From the entrance room, or from the overworld screen outside, the player can see the reward, see the obstacle in front of it, or read a hint about it.
- *Rationale:* ALBW's Treasure Hunter caves put a hint-giving NPC at the door, and BotW shrine names hint at the solution; this matches OW19 for the overworld (CAVES 4.2).
- *Check:* For each Underway with a check, record what the player sees or reads at the entrance that promises it.

#### **UW9. Visible come-back-later Underways** *(CV9)*
At least **a third** of puzzle Underways are gated by an item found later, and the blocked reward or route is visible on the first visit, marked by a landmark.
- *Rationale:* Our retroactive hooks are "visible early and marked by a landmark" (OVERWORLD.md); Ittle Dew 2's designer made sure that when an item is missing, "the player knows that something is missing" (CAVES CV9).
- *Check:* Count item-gated puzzle Underways (≥1/3) and confirm each shows its block on the first visit.

#### **UW10. Rewards worth the trip, and anti-filler** *(CV10, CV4)*
Underway checks favor heart pieces, upgrades and useful items. **Default:** plain currency is at most 20% of Underway checks, matching OW7. Harder Underways pay at least as well as easier ones. Avoid filler: no empty interiors (UW4), no maze padding rooms with no beat, no repeated puzzle (UW7), and a visible "done" state once cleared.
- *Rationale:* 15 of 38 planned overworld checks are currency; ALTTP has empty houses; CrossCode's oversized spaces caused burnout (CAVES 4.2, 4.3).
- *Check:* Compute currency share (≤20%); compare effort and reward; confirm each room has a beat, landmark or reward.

#### **UW11. Readable dead ends** *(CV11)*
When an Underway or route is blocked by a missing item, the block looks like a block: a visible obstacle tied to an item, not an empty room or a passage that looks open. Every exit is clearly an exit. Gate looks follow the OW22 gate-look table.
- *Rationale:* Ittle Dew 2 players complained about "dead-ends you just can't know are dead-ends" (CAVES 4.3).
- *Check:* Walk each Underway without the gating item; every stop shows a recognizable obstacle.

### Connectors

#### **UW12. Connectors link places that walking cannot easily join** *(CV12)*
A connector joins two or more overworld exits separated by terrain, distance or map state, and saves meaningful travel or opens a new route. Do not add a connector whose exits are already a short walk apart, unless it exists for era or entrance-shuffle reasons.
- *Rationale:* ALTTP's Death Mountain caves link ledges cliffs separate; the Minish Cap's Mole Mitts cave comes out at a distant ranch; Subrosia's 6 portals link distant regions (CAVES 2.2).
- *Check:* For each connector, record the walking distance between its exits without it and the route it opens.

#### **UW13. List every exit of every connector** *(CV13)*
Keep a connector table: each Underway or dungeon with two or more exits, and for each exit its screen, region, map state, and whether it is one-way. This is the same list OW15 asks for in OVERWORLD.md; keep one table, not two.
- *Rationale:* ALTTPR trackers model connectors as links between overworld regions (CAVES 2.3).
- *Check:* The table exists and matches the Underway list.

#### **UW14. One-way Underways always leave a way back** *(CV14)*
A one-way Underway or one-way exit ends where the hero can return to the entrance side by a loop, a return point or a travel point, within **N** screens (**Default** N = 3, as in OW12). One-way exits are marked in the connector table.
- *Rationale:* ALTTP's Bumper Cave top exit lands on a ledge that cannot be climbed back, and in entrance shuffle this stranded a player; I8 forbids soft-locks (CAVES 2.3).
- *Check:* For each one-way exit, trace the way back (≤ N screens).

#### **UW15. Connector interiors stay readable** *(CV15)*
Inside a connector, each exit is distinguishable by a landmark, light, sign or shape, and the path between exits is short: **Default** at most 4 rooms from any entrance to any exit.
- *Rationale:* Entrance shuffle players must work out where an interior leads, and ALTTPR trackers exist to record it (CAVES 2.3).
- *Check:* Walk each connector; each exit has a distinct look, and each path is ≤4 rooms.

### Eras and map states

#### **UW16. Underways change across eras** *(CV16)*
Each state has some Underways that exist only there, and some whose interior, exits or contents change between states. **Default:** at least 3 era-only Underways per state, and at least 3 that change between states. **Story-dependent:** which ones, and why, follows Story Bot's era details.
- *Rationale:* OW2 asks each era to change routes, not only looks; Oracle of Ages puts some caves in one era only, and ALTTP's Light and Dark World caves differ at the same spot (CAVES CV16).
- *Check:* Count era-only and changed Underways per state against the defaults.

#### **UW17. Cross-state Underways are deliberate and listed** *(CV17)*
An Underway may link two map states in vanilla only if it is listed as a cross-state connector, with its exits' states, and respects the travel rules (one-way travel to the past, fixed return points). Otherwise state links happen only through entrance shuffle.
- *Rationale:* Entrance shuffle can cross map states (CORRUPTION_MECHANICS.md); Subrosia's portals and ALBW's fissures show cross-layer links working as designed routes (CAVES 2.2).
- *Check:* Every Underway whose exits sit in different states is in the connector table with a travel-rule note.

### Entrance shuffle

#### **UW18. Keep exits coupled by default: leaving returns through the same connection** *(CV18)*
When entrance shuffle is on, leaving an Underway by the way the hero came in returns the hero to the entrance used, and a connector's exits stay linked as a group. Do not decouple exits unless Bryce asks for it.
- *Rationale:* CORRUPTION_MECHANICS.md proposes that return trips go back through the same connection; ALTTPR keeps single caves coupled even in its decoupled Insanity mode, and decoupled exits draw complaints (CAVES 2.3).
- *Check:* For each Underway, confirm the exit mapping returns to the entrance used.

#### **UW19. Shuffle connectors as connectors** *(CV19)*
Under entrance shuffle, a connector keeps its exits joined, so whichever mouths it is placed behind, it still links them. Single-entrance Underways stay dead ends. One-way exits keep their direction.
- *Rationale:* ALTTPR's Simple mode keeps "two-entrance caves… connected together via a two-entrance cave" (CAVES 2.3).
- *Check:* Entrance data marks each interior as single, connector (with exit count) or one-way.

#### **UW20. No stranding after a shuffled landing** *(CV20)*
Wherever a shuffled entrance can drop the hero, including a one-way exit or another map state, the hero can get back to a reachable area, a return point or a travel point with the items logic assumes. This is the Underway side of OW16.
- *Rationale:* The Oracles randomizer added portals "in order to prevent softlocks" (PRINCIPLES 3.3).
- *Check:* For each exit a shuffled entrance can lead to, trace a way back. Logic rules stay deferred with seed checking.

### Readability and names

#### **UW21. Underway mouths are readable from outside** *(CV21)*
Each mouth shows its kind from the overworld, for example a distinct shape for connectors, shops, healing spots and secret interiors, kept consistent across states. A cleared or collected Underway shows it. **Story-dependent:** the actual looks come from Story Bot's art direction.
- *Rationale:* BotW shrines are easy to spot and show their state by color; OW5 and OW10 ask for landmarks and sightlines (CAVES CV21).
- *Check:* List mouth styles per type, confirm consistent use, and confirm cleared Underways show a done state.

#### **UW22. Names describe mood or function** *(CV22)*
Underway names, including the umbrella name, describe mood or function and avoid trademarked or franchise names (AGENTS.md naming conventions). Bryce chose "Underways" as the working name on Dec 30, 2026; the name may change later.
- *Rationale:* AGENTS.md: "Describe mood or function instead of referencing source material or inspiration."
- *Check:* Check each proposed name against the naming conventions.

---

## 5. Per-state budget (Default proposal)

Counts are interiors, not mouths; a connector with 2–3 exits counts once.

| Type | Present | Past | Future | Total | Rooms each | Checks each | Checks total |
| --- | --- | --- | --- | --- | --- | --- | --- |
| T1 Single-room item interior | 2 | 2 | 2 | 6 | 1 | 1 | 6 |
| T2 Mini-puzzle interior | 2 | 2 | 2 | 6 | 1–3 | 1–2 | 8 |
| T3 Multi-room connector | 3 | 3 | 2 | 8 | 2–4 | 0–2 | 6 |
| T4 One-way interior | 1 | 1 | 1 | 3 | 1–3 | 0–1 | 2 |
| T5 Combat challenge room | 1 | 1 | 1 | 3 | 1–2 | 1–2 | 4 |
| T6 Healing spot | 1 | 1 | 1 | 3 | 1 | 0 | 0 |
| T7 Shop | 1 | 1 | 1 | 3 | 1 | 1–3 slots | 5 |
| T8 NPC house or hint room | 1 | 1 | 1 | 3 | 1 | 0–1 | 2 |
| T9 Secret interior | 1 | 1 | 1 | 3 | 1 | 1 | 3 |
| T10 Mini-dungeon | 0 | 1 | 1 | 2 | 4–6 | 2–4 | 6 |
| **Total** | **13** | **14** | **13** | **40** | | | **42** |

Notes:
- Healing spots and shops overlap the current plan's 3 springs and 2 shops; count them once.
- Shop slots are checks only once shop shuffle arrives (Dec 27 decision 6).
- The present's connectors can include the glider exit to H2 already mentioned in OVERWORLD.md (called a "cave exit" there). Dungeon 5's three exterior entrances make it a multi-exit connector for UW13.
- About 70–90 Underway rooms across all states [est], against 103 rooms in the six redesigned dungeons.
- About 42 Underway checks, close to the rough 98–102 overworld checks in the OVERWORLD.md concepts. Whether they count toward OW8 density is a decision for Bryce.
- If Concept C (the past as a transit layer) is chosen, put more connectors in the past.

---

## 6. Defaults and decisions for Bryce

**Defaults used above:** 1–4 rooms (mini-dungeons 4–6); 0–2 checks per Underway; about 13–14 Underways per state; at least 6 puzzle types; at least a third of puzzle Underways visibly gated; currency at most 20% of Underway checks; N = 3 screens for ways back; at most 4 rooms across a connector; coupled exits by default.

**Decisions for Bryce:**
1. **Name (recorded Dec 30, 2026).** On Dec 30, 2026, Bryce chose "Underways" as the working name for in-game reference, superseding "caves" from earlier that day. The name may change later, and an Underway need not be a literal cave.
2. Should Underway checks count toward the overworld check density budget (OW8), or be budgeted separately?
3. Should any Underway link two map states in vanilla, or only through entrance shuffle?
4. Include mini-dungeons (4–6 rooms), or keep Underways at 4 rooms or fewer?
5. Should shops, healing spots and NPC houses count as Underways for entrance shuffle?
6. Keep exits coupled by default (UW18)?

## 7. Related docs

- [OVERWORLD.md](OVERWORLD.md): draft overworld rules OW1–OW26, including item placement, and rough three-state concepts.
- [DUNGEON_RULES.md](DUNGEON_RULES.md): dungeon rulebook DR1–DR16; anything over 6 rooms is a dungeon.
- [CORRUPTION_MECHANICS.md](CORRUPTION_MECHANICS.md): map states, travel and entrance shuffle.
- [research/overworld/CAVES.md](research/overworld/CAVES.md): the research behind this rulebook.
