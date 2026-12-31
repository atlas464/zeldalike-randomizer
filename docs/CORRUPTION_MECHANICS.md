# Corruption Mechanics

- **Status:** **[Draft — for review]**. Nothing here is final until Bryce reviews it.
- **Owner:** Coding Bot
- **Last updated:** Dec 30, 2026

Purpose: the mechanics side of the story's resets, corruption points and cross-run progression. Read before working on corruption points, resets, run settings, cross-run unlocks, boss shuffle, entrance shuffle, or Enemizer. The story these mechanics serve is in [STORY.md](STORY.md), which is owned by Story Bot. Rule IDs `R1`–`R14` and constraints `C1`/`C2` come from [LEVEL_DESIGN.md](LEVEL_DESIGN.md); item rules `I1`–`I11` come from [ITEM_DESIGN.md](ITEM_DESIGN.md). Sections marked **[Draft — for review]** are proposals and are not final.

> **Seed checking is deferred (Bryce, Dec 29, 2026).** Randomizer seed-checking rules are on hold until Bryce reviews the logic. This doc defines modes and progression only. It does not define the seed validator, and nothing here should be built into one yet.

**Markers:** "Decided by Bryce, <date>" means Bryce stated it. "(first pass)" means he can still revise it. **Proposal** means a suggestion from Coding Bot for Bryce to accept, change or reject. **Placeholder** means a name or item that is still open.

## What is decided

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

These points come from Bryce, as recorded in [STORY.md](STORY.md) and the design docs. Everything else in this doc is a proposal.

| Point | Source |
| --- | --- |
| The first playthrough is fixed and identical for every player (seed zero). Later playthroughs support item randomization. | [AGENTS.md](../AGENTS.md), [DESIGN.md](../DESIGN.md) |
| The first journey is the vanilla playthrough, at corruption tier 0. | Decided by Bryce, Dec 30, 2026 (first pass) |
| The vanilla run ends with a climb up a tower to the final boss, the antagonist. The boss is not truly beaten. As a last act, the antagonist resets the timeline. The hero keeps his memory, and the world is reshuffled. This is the in-story reason for the randomizer. The antagonist triggers the reset; the hero does not. | Decided by Bryce, Dec 30, 2026 (first pass) |
| Every item has a standard vanilla location, and those locations are story canon. Once items are shuffled, the story only acknowledges that they have been displaced. Where a shuffled item lands never carries story meaning. | Decided by Bryce, Dec 30, 2026 |
| Corruption is point-based. Vanilla (tier 0) is the base game with no randomization. Clearing vanilla earns 1 corruption point. The player spends points à la carte on individual shuffles: Boss Key shuffle, small key shuffle, boss shuffle, entrance shuffle, dungeon item shuffle (Dungeon Maps and Wayfinders), and shop shuffle. There is no forced order; for example, the player can take entrance shuffle without boss shuffle. | Decided by Bryce, Dec 30, 2026 |
| There are 6 corruption points, one per shuffle: Boss Key shuffle, small key shuffle, boss shuffle, entrance shuffle, dungeon item shuffle and shop shuffle. The future is not a spendable corruption point; it unlocks once, permanently, on a run with exactly 2 points spent (the second randomized run), when the antagonist flees into the future after the final boss is beaten. | Decided by Bryce, Dec 30, 2026 |
| A **profile** tracks progress across runs. After the player beats the game, the antagonist resets the timeline and sends the hero back. Collecting all corruption points is the only requirement for the true ending. | Decided by Bryce, Dec 30, 2026 |
| Certain content needs a minimum level of corruption. At maximum corruption, the world reflects the full extent of the antagonist's power. | Decided by Bryce, Dec 30, 2026 |
| **Enemizer**, the enemy randomizer, is a separate on/off toggle. It does not cost a corruption point. It unlocks at the true ending and is available only in randomized runs, never in vanilla. It is not a story element. | Decided by Bryce, Dec 30, 2026 |
| The world has three periods: the present, the prosperous past and the ruined future. The overworld is tripled through three map states (present, past and future) on the same grid. They are not separate worlds. The future map state is the ruined future, which unlocks later. The reset between runs is separate from visiting the past. | Decided by Bryce, Dec 29, 2026 (first pass); Dec 30, 2026 |
| Vanilla flow, all within one run: collecting all the present-era items earns a **travel item** (placeholder) that reaches the past. Bryce, Dec 30, 2026 (first pass): the travel item goes one way only, from the present to the past, and the hero returns from the past to the present through fixed return points in the past, with no item needed. Completing all the past dungeons unlocks a **past-only final-access item** (placeholder), which grants access to the final dungeon and the final boss back in the present. The vanilla clear is this present-to-past journey. | Decided by Bryce, Dec 30, 2026 |
| Beating the final boss on the second randomized run (run 3, exactly 2 corruption points spent) makes the antagonist flee into the future. The antagonist's flight into the future opens the future permanently. This is followed by a vanilla-style first visit to the future in the same run. The future opens more content. Once unlocked, the future joins the randomizer pool (see [Map states](#map-states)). **Superseded (Dec 30, 2026):** the earlier first-pass idea that the item in a check unreachable on the first playthrough drives the antagonist to flee. | Decided by Bryce, Dec 30, 2026 |
| Collecting all corruption points is the only requirement for the true ending. No separate ending item is needed. The true ending happens in the future (first pass). **Superseded (Dec 30, 2026):** the earlier first-pass decision that beating the antagonist in the future is not enough without a second, separate item for the true ending. | Decided by Bryce, Dec 30, 2026 |
| Boss shuffle moves bosses between arenas without changing their mechanics. Each boss is handled like any other gated check: the player needs the items that beat it and the keys on the way to it. A boss's required items can never be its own reward; they can be in any other check reachable without beating that boss. Whenever boss shuffle is active, finishing a dungeon may need another dungeon's item, an explicit exception to C1. | Decided by Bryce, Dec 30, 2026 |
| The game plans for both local key shuffle (small keys and the Boss Key stay in their own dungeon) and global shuffle (any check can hold any item). | Bryce, Dec 17, 2026; [DUNGEON_1.md](DUNGEON_1.md), [DUNGEON_2.md](DUNGEON_2.md), [DUNGEON_3.md](DUNGEON_3.md) |
| Every item check is shuffleable by default. An exception exists only if Bryce calls one out. Reachability assumes worst-case small-key use. | Decided by Bryce, Dec 27, 2026 |
| Shop items will be in the randomizer pool eventually, after a working vanilla playthrough. | Decided by Bryce, Dec 27, 2026 |

## Terms

- **Run:** one playthrough, from a new game until its ending or until the player starts over. A run has one seed and one set of run settings.
- **Reset:** the antagonist's act at the end of a run that sends the hero back to the start and reshuffles the world. Starting the next run is the reset, in game terms.
- **Clear:** finishing a run. The vanilla clear is the present-to-past journey, ending at the final dungeon and final boss back in the present, where the antagonist resets the timeline.
- **Map state:** one of the three versions of the same overworld grid: present, past or future.
- **Corruption point:** a point the player earns and spends on one individual shuffle. Vanilla (tier 0) is the base game, with no randomization.
- **Randomized run:** any run played with randomization on, after the first vanilla clear.
- **Local key shuffle:** items shuffle, but each dungeon's small keys and Boss Key stay inside that dungeon.
- **Global shuffle:** any check can hold any item, including small keys and Boss Keys from any dungeon.
- **Profile:** the record of progress across runs, such as corruption points, shuffles and unlocks. Earlier drafts of this doc called it the **meta save**. It is separate from the data of an individual run.

## Why the world reshuffles

The first run is vanilla, at corruption tier 0. Within that run the hero goes from the present to the prosperous past and back, as described under [Vanilla progression](#vanilla-progression). It ends at the top of the final tower, where the hero faces the antagonist. The antagonist is not truly beaten. He spends his remaining power to reset the timeline. The hero is sent back to the start and remembers his earlier runs, but the world has been reshuffled to slow him down.

That reset is the in-story reason for the randomizer. In game terms:

- Tier 0 always uses seed zero and the vanilla placement table (`placements/vanilla.tres`). Every player sees the same first run.
- Every later randomized run uses a seed and the shuffles chosen at the reset (see [Profiles and cross-run progress](#profiles-and-cross-run-progress)). The player can also replay vanilla, which still uses seed zero and the vanilla placement table.
- The vanilla location of every item is story canon, so story scenes can refer to it. A shuffled location never carries story meaning. The story only notes that items have moved from where they belong.

## Corruption points

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

### Earning and spending

**Decided by Bryce, Dec 30, 2026:**

- Vanilla (tier 0) is the base game with no randomization. The player can replay it as a normal game.
- Clearing vanilla earns **1 corruption point**.
- The player spends corruption points à la carte on six individual shuffles. There is no forced order. For example, the player can take entrance shuffle without taking boss shuffle. One exception: entrance shuffle requires the future to be unlocked.
- Collecting all corruption points is the only requirement for the true ending. No separate ending item is needed.

| Shuffle | Flag (Proposal) | What it changes when active | When it is not active (Proposal) |
| --- | --- | --- | --- |
| Boss Key shuffle | `boss_key_shuffle` | Boss Keys can leave their own dungeon and appear in checks outside it. | Each Boss Key shuffles within its own dungeon. |
| Small key shuffle | `small_key_shuffle` | Small keys can leave their own dungeon and appear in checks outside it. | Each small key shuffles within its own dungeon. |
| Boss shuffle | `boss_shuffle` | Bosses move between compatible boss rooms, with their mechanics unchanged (see [Boss shuffle](#boss-shuffle)). Each boss keeps its own defeat requirements. | Each boss stays in its own arena. |
| Entrance shuffle | `entrance_shuffle` | Changes which locations the entrances connect, for example which overworld entrance leads to which dungeon (see [Entrance shuffle](#entrance-shuffle-draft--for-review)). | Entrances keep their vanilla connections. |
| Dungeon item shuffle | `dungeon_item_shuffle` | Dungeon Maps and Wayfinders can leave their own dungeon and appear in checks outside it. | Each Dungeon Map and Wayfinder shuffles within its own dungeon. |
| Shop shuffle | `shop_shuffle` | Shop slots join the item pool and can hold any shuffled item; shop stock can appear in other checks. Available once shop randomization is built. Decided by Bryce, Dec 30, 2026: shops are their own point, and a shop slot's logic is only what it takes to reach the shop. Prices are randomized from 2 up to 300 money. | Shops sell their vanilla stock at vanilla prices. |

**Dungeon item shuffle covers only Dungeon Maps and Wayfinders (Decided by Bryce, Dec 30, 2026, confirmed on the afternoon call):** it refers to nothing else. Per dungeon, that is the Dungeon Map and the Wayfinder, which serve as the map and the compass. The Dungeon Map reveals every room of its dungeon on the pause screen. The Wayfinder marks unopened chests and the boss room. Dungeons 1 to 3 each define one of each, and later dungeons would add their own pairs. This shuffle does **not** cover the required tool of each dungeon, such as the Emberseed or the Vine Whip, which [ITEM_DESIGN.md](ITEM_DESIGN.md) also calls "dungeon items". What happens to Dungeon Maps and Wayfinders when this shuffle is not active is open (see question 39), because the earlier draft shuffled them with everything else.

The six shuffles are independent. Taking small key shuffle does not require Boss Key shuffle, and taking Boss Key shuffle does not move small keys.

**Decided by Bryce, Dec 30, 2026 (afternoon call):**

- **The future unlocks without a point (Decided by Bryce, Dec 30, 2026):** The future is not a spendable corruption point. It unlocks automatically as part of the story, once and permanently, and needs no point. **Superseded (Dec 30, 2026):** the earlier decision that the future becomes its own spendable corruption option once unlocked.
- **Earning points:** a new point is earned only by clearing a run with all current points spent. Unspent points earn nothing, so points can't be banked.
- **Free reallocation:** at the start of each new run, the player can move their points to any options they like. Spent points are not locked in.

**Proposals, not yet decided by Bryce:**

- **Point count:** **Decided by Bryce, Dec 30, 2026 (evening call):** every option costs exactly 1 point. **Decided by Bryce, Dec 30, 2026:** there are **6 points** in total, one per shuffle: Boss Key shuffle, small key shuffle, boss shuffle, entrance shuffle, dungeon item shuffle and shop shuffle. Collecting all 6 points leads to the true ending. **Superseded (Dec 30, 2026):** the earlier count of 7 points, which added the future to the six shuffles.
- **Progression count:** clearing vanilla earns point 1. Each clear of a run with every earned point spent earns one more, up to 6. Runs that spend all earned points therefore start with 0, 1, 2, 3, 4 and 5 points and end with 1, 2, 3, 4, 5 and 6. All 6 points are collected after 6 such clears: the vanilla run and 5 randomized runs. The second randomized run, with 2 points spent, unlocks the future and earns point 3. Runs with fewer points spent do not advance this count.
- **Permanent or per run:** points can be reallocated freely at the start of each run (decided above). **Superseded (Dec 30, 2026):** the earlier question of whether shuffles were permanent or per run.
- **Randomized run with no points spent:** **Decided by Bryce, Dec 30, 2026 (evening call):** a randomized run can start with zero points spent. It is a plain item shuffle with every key kept in its own dungeon.
- **Runs below the player's max:** **Decided by Bryce, Dec 30, 2026 (evening call):** any run with fewer points spent than the player has earned, including a vanilla replay or a zero-point run, earns nothing and unlocks nothing. It is just a way to play the randomizer. Only a clear with every earned point spent earns a new point.

Notes:

- **Overworld checks** join the pool in every randomized run. [OVERWORLD.md](OVERWORLD.md) already proposes that in local key shuffle, overworld checks may hold anything except dungeon-local small keys and Boss Keys.
- **Dungeon Maps and Wayfinders** are never required for logic.
- **Dungeon-local switches** such as the Canopy Switch, the Gale Switch and the Vane Wheel are not items and never shuffle.
- **Shop slots** join the pool eventually (Dec 27). **Decided by Bryce, Dec 30, 2026:** shop shuffle is its own corruption point, not part of the base item shuffle.
- **Boss shuffle** is one of the six shuffles. Whenever it is active, finishing a dungeon may require another dungeon's item, an accepted exception to C1. The final tower boss, the antagonist, is never shuffled.
- **The future** unlocks through the story. **Decided by Bryce, Dec 30, 2026:** the future is not a spendable corruption point. It unlocks automatically as part of the story, once and permanently, and needs no point. **Decided by Bryce, Dec 30, 2026:** beating the final boss on the second randomized run (run 3, exactly 2 corruption points spent) makes the antagonist flee into the future. The antagonist's flight into the future opens the future permanently. This is followed by a vanilla-style first visit to the future in the same run. See question 33.
- **Enemizer** does not cost a corruption point. It is a separate on/off toggle that unlocks at the true ending (see [Enemy randomizer: Enemizer](#enemy-randomizer-enemizer-draft--for-review)).

**Superseded (Dec 30, 2026):** the original proposed ladder (0 vanilla, 1 local keys with full item shuffle, 2 global keys, 3 full pool with shop slots, 4 boss shuffle).

**Superseded (Dec 30, 2026):** Bryce's earlier revised ladder (0 vanilla, 1 local keys, 2 Boss Key shuffle, 3 full small key shuffle, 4 boss shuffle), in which each tier stacked on the one before it and boss shuffle was the final tier before the true ending. Corruption points replace both ladders.

### Choosing shuffles between runs

- A new profile starts at tier 0. **Proposal:** before the first reset, only tier 0 is offered.
- After vanilla, the player has 1 corruption point and can start a randomized run.
- **Decided by Bryce, Dec 30, 2026 (afternoon call):** at the start of each new run, the player can reallocate all points freely. **Decided by Bryce, Dec 30, 2026:** the player can also replay vanilla, which uses no points; vanilla replays earn and unlock nothing (see question 27).
- **Proposal:** the active shuffles are fixed for the whole run and saved with it.
- **Decided by Bryce, Dec 30, 2026:** at the start of every new run, the player can move their points to any options they like. Spent points are not locked in (see Free reallocation under [Earning and spending](#earning-and-spending), and resolved questions 35 and 36).
- **Note:** Bryce is open to an optional in-game console with commands that unlock corruption options for players who want them. That is non-standard and separate from the intended path.

**Superseded (Dec 30, 2026):** the earlier rule that tiers opened one at a time, building on each other, where beating tier N offered tier N+1 at the reset and the player chose to raise the tier or replay the same tier with no progression. An even earlier draft let the player freely pick any unlocked tier.

### How corruption shows in the world [Draft — for review]

[STORY.md](STORY.md) describes the antagonist's corruption sinking deeper as corruption rises, starting with small changes, and says that at maximum corruption the world reflects the full extent of his power. **Proposal:** corruption visuals scale with the number of corruption points. Each point adds small visual changes to the present, such as darker growth, dimmer light or more worn landmarks, and spending every point shows the full effect. These are cosmetic and never change logic. **Decided by Bryce, Dec 30, 2026:** the visuals follow the number of points spent on the current run, not the total earned. The details belong with the art direction and the story.

## Enemy randomizer: Enemizer [Draft — for review]

**Parked by Bryce (Dec 30, 2026, evening call):** all Enemizer details are on hold, and Bryce may cut Enemizer entirely. Don't expand or resolve Enemizer questions until he returns to it.

**Decided by Bryce, Dec 30, 2026:** the enemy randomizer is named **Enemizer**. It is a separate on/off toggle and does not cost a corruption point. The true ending unlocks it. Once unlocked, it can be turned on in randomized runs only, never in vanilla. It is solely a mechanics topic and is not a story element, so it is not part of STORY.md.

Rules that follow from that:

- Before the true ending, the toggle is not available.
- After the true ending, the toggle is offered next to the shuffle choice when a new randomized run starts.
- In vanilla (tier 0), the toggle is hidden or disabled and always off.
- In randomized runs, it can be on or off, whatever shuffles are active.
- The setting is fixed for the run and saved with it.
- The unlock is stored in the profile, because it must survive across runs.

**Decided by Bryce, Dec 30, 2026:** Enemizer covers regular enemies and mini-bosses, with spawn logic still to be defined. It does not include bosses. It shuffles both overworld and dungeon enemies, and it will need its own logic, separate from the item logic. Which enemies appear where is not defined yet. **Proposal:** it never changes logic. Enemy stats stay tied to the area, as [ENEMY_DESIGN.md](ENEMY_DESIGN.md) notes, and no check or gate depends on which enemy guards it. Boss shuffle stays separate: it is a corruption shuffle, not part of this toggle.

**Superseded (Dec 30, 2026):** the earlier alternative unlock options, which made the enemy randomizer available from the first reset or when the player first reached the end of the fixed ladder.

## Map states

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Decided by Bryce, Dec 30, 2026:** the overworld is tripled through map states. The present, the past and the future are three states of the same grid, not separate worlds. This is like the split between the Light World and the Dark World in *A Link to the Past*, where one map has two versions, extended here to three versions.

- One 8 by 8 grid, as in [OVERWORLD.md](OVERWORLD.md): 64 screen positions, columns A to H and rows 1 to 8. Each position exists in each of the three map states, for up to 192 screens in total.
- The same grid position keeps the same landmark in each state, changed to fit that period. STORY.md proposes that the past shows shared landmarks cared for and in use, and that the future is bleaker than the present.

| Map state | What it is | How the hero reaches it |
| --- | --- | --- |
| Present | The main downtrodden world. Every run starts here, and the final dungeon and final boss are here. | Starting state |
| Past | The prosperous past. | Earned in vanilla by collecting all the present-era items, which gives the **travel item** (placeholder). Bryce, Dec 30, 2026 (first pass): the travel item goes one way only, from the present to the past, and the hero returns from the past to the present through fixed return points in the past, with no item needed. Return points are placed as the map is built, and all other travel details are deferred until the map is created and the travel items are developed (see question 20). |
| Future | The ruined future, which unlocks later. | Locked through runs 1 and 2. **Decided by Bryce, Dec 30, 2026:** Beating the final boss on the second randomized run (run 3, exactly 2 corruption points spent) makes the antagonist flee into the future. That flight opens the future permanently. This is followed by a vanilla-style first visit to the future in the same run. Shuffled into the item pool from run 4. How the hero travels there is open. |

### Map states in detail [Draft — for review]

**Proposal:**

- **Bryce, Dec 30, 2026 (first pass):** the travel item goes one way only, from the present to the past, and the hero returns from the past to the present through fixed return points in the past, with no item needed. Return points are placed as the map is built, and all other travel details are deferred until the map is created and the travel items are developed (see question 20). **Proposal:** using the travel item from the present to the past keeps the hero on the same grid position, for example D4 in the present becomes D4 in the past. Whether the item works anywhere in the present or only at set places is deferred.
- Each state has its own checks. A check keeps a unique, stable name, and its state belongs to the check. The same screen can hold different checks in the present, the past and the future, because each state differs.
- The three map states do not change the local and global key modes. Keys still follow the rules of the shuffles active in that run.

### Future checks in the randomizer pool [Draft — for review]

- Before the future unlocks, its map state is not available, and its checks and any items that exist only there are left out of the pool.
- **Decided by Bryce, Dec 30, 2026:** the future's checks stay out of the pool until the player beats the vanilla-style future portion at the end of run 3. From run 4 onward, the future is part of the randomized item pool.
- **Decided by Bryce, Dec 30, 2026:** the future is not a spendable corruption point. It unlocks automatically as part of the story, once and permanently, and needs no point. **Decided by Bryce, Dec 30, 2026:** beating the final boss on the second randomized run (run 3, exactly 2 corruption points spent) makes the antagonist flee into the future. The antagonist's flight into the future opens the future permanently. This is followed by a vanilla-style first visit to the future in the same run. See question 33.
- **Proposal:** whether a run includes the future is recorded when that run starts, so unlocking the future never changes a run already in progress.
- **Decided by Bryce, Dec 30, 2026 (corrected run sequence):** the story beats are to beat vanilla, beat the first randomized run, and beat the second randomized run, which unlocks the future. Run 1 is the vanilla run (tier 0, present to past). Run 2 is the first randomized run. Run 3 is the second randomized run, the equivalent of the earlier "corruption 2". At the end of run 3, a story beat unlocks the future, followed within that same run by a vanilla-style first visit to the future. Beating that future portion makes the future join the randomized item pool from run 4 onward. These story beats do not depend on which shuffles the player chose. **Decided by Bryce, Dec 30, 2026:** Beating the final boss on the second randomized run (run 3, exactly 2 corruption points spent) makes the antagonist flee into the future. The antagonist's flight into the future opens the future permanently. This is followed by a vanilla-style first visit to the future in the same run. **Superseded (Dec 30, 2026):** the earlier versions tied run 2 and run 3 to fixed tiers; other earlier versions unlocked the future at the end of run 2 and shuffled it from the run after. **Timing (decided by Bryce, Dec 30, 2026, afternoon call):** the future unlocks when the hero beats the final boss in run 3. The hero has to go all the way through run 3, and that final boss fight is what triggers the unlock. **Permanent unlock (decided by Bryce, Dec 30, 2026, afternoon call):** the future unlock is permanent for the profile. The future story beat triggers only once; replaying a second randomized run never triggers it again. **Decided by Bryce, Dec 30, 2026:** the future unlock triggers only on a run with exactly 2 corruption points spent, the second randomized run.

### Effect on the overworld plan

[OVERWORLD.md](OVERWORLD.md) describes a single-state 8 by 8 grid, with 10 dungeon entrances and 38 overworld checks. It does not assign screens, dungeons or checks to the past or the future. Its check count and layout will need a three-state pass later. That pass has not been done here, and OVERWORLD.md is unchanged by this doc. **Update (Dec 30, 2026):** OVERWORLD.md now holds draft overworld design rules (`OW1`–`OW18`) and rough three-state concepts, which are proposals and not final. Bryce decided on Dec 30, 2026 that dungeon entrances can require items, so reaching the past dungeons can need the travel item. (The former travel-item rule, that travel items never gate progress, was removed by Bryce on Dec 30, 2026.)

## Vanilla progression

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

**Decided by Bryce, Dec 30, 2026.** The vanilla clear is one journey from the present to the past and back, within a single run:

1. **Present:** the hero collects all the present-era items. This earns the **travel item** (placeholder), which reaches the past.
2. **Travel to the past and back (Bryce, Dec 30, 2026, first pass):** the travel item goes one way only, from the present to the past, and the hero returns from the past to the present through fixed return points in the past, with no item needed. Return points are placed as the map is built, and all other travel details are deferred until the map is created and the travel items are developed (see question 20). **Superseded (Dec 30, 2026):** the earlier wording that the hero moves freely between the present and the past.
3. **Past:** completing all the past dungeons unlocks the **past-only final-access item** (placeholder).
4. **Back in the present:** after returning through a fixed return point in the past (first pass), the past-only final-access item grants access to the final dungeon and the final boss in the present.

After that, the antagonist resets the timeline, and the player receives 1 corruption point and can start a randomized run or replay vanilla (see [Profiles and cross-run progress](#profiles-and-cross-run-progress)).

**Superseded (Dec 30, 2026):** the earlier draft counted one trip from the present to the past per run across several runs (`past_trips`, proposed as 3) and unlocked the future when that count was reached.

## Profiles and cross-run progress

**Decided by Bryce, Dec 30, 2026:**

- A **profile** tracks progress across runs.
- After the player beats the game, the antagonist resets the timeline and sends the hero back.
- Clearing vanilla earns 1 corruption point. Points are spent on individual shuffles in any order.
- The player can replay vanilla as a normal game with no randomization.
- Collecting all corruption points is the only requirement for the true ending. No separate ending item is needed.

The following table shows the proposed choices at the reset.

| Run just beaten | Choices at the reset (Proposal) | Ending |
| --- | --- | --- |
| First vanilla run (tier 0) | Start the first randomized run, with or without spending the 1 point, or replay vanilla. | No real ending. The antagonist resets the timeline. |
| Randomized run, before all corruption points are collected | Reallocate all earned points freely and start another randomized run, spending all, some or none of them, or replay vanilla. | No real ending. The antagonist resets the timeline. |
| Randomized run with all corruption points collected | Reallocate all earned points freely and start another randomized run, or replay vanilla. | **Decided by Bryce, Dec 30, 2026:** collecting all corruption points is the only requirement for the true ending. No separate ending item is needed (see question 28). |

**Superseded (Dec 30, 2026):** the earlier reset choice between raising the corruption tier and replaying the same tier with no progression, and the rule that the true ending happened only on the highest tier.

The reset is still caused by the antagonist, not the hero. The player chooses the next run's shuffles after the antagonist sends the hero back.

**Decided by Bryce, Dec 30, 2026:** at the start of every new run, the player can freely reallocate all earned points among any options (resolved questions 35 and 36). Any run with fewer points spent than the player has earned, including a vanilla replay, earns nothing and unlocks nothing (resolved question 27). See [Open questions for Bryce](#open-questions-for-bryce-draft--for-review). The saved profile fields are proposed under [Proposed profile save](#proposed-profile-save-draft--for-review).

## Progression across runs [Draft — for review]

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

STORY.md separates two kinds of time change. The antagonist causes the reset between runs. The hero visits the prosperous past using an item. This doc keeps that distinction.

### Stages

| Stage | What happens | Carried in the profile |
| --- | --- | --- |
| 1. Vanilla run: present | Tier 0. The hero collects all the present-era items and earns the **travel item** (placeholder). | None within the run |
| 2. Vanilla run: past | Bryce, Dec 30, 2026 (first pass): the travel item goes one way only, from the present to the past, and the hero returns from the past to the present through fixed return points in the past, with no item needed. Details are deferred (see question 20). Completing all the past dungeons unlocks the **past-only final-access item** (placeholder). | None within the run |
| 3. Vanilla run: final dungeon | The past-only final-access item opens the final dungeon and the final boss back in the present. The antagonist resets the timeline. This completes the vanilla clear and earns 1 corruption point. The player can start a randomized run or replay vanilla. | `vanilla_cleared`, `points_earned` |
| 4. Randomized runs | The world is reshuffled with the shuffles the player chose, in any order. Run 2 is the first randomized run, and beating it is a story beat. After each clear before the true ending, the antagonist resets the timeline. **Decided by Bryce, Dec 30, 2026:** clearing a randomized run earns 1 more corruption point only if every earned point was spent on that run, up to 6 points (see resolved question 34). Any run with fewer points spent than the player has earned, including a vanilla replay or a zero-point run, earns nothing and unlocks nothing (see resolved question 27). The true ending stays locked until all corruption points are collected. | `points_earned`, `points_allocation`, `shuffles_active`, `randomized_clears` |
| 5. The flight opens the future | **Decided by Bryce, Dec 30, 2026:** Beating the final boss on the second randomized run (run 3, exactly 2 corruption points spent) makes the antagonist flee into the future. The antagonist's flight into the future opens the future permanently. This is followed by a vanilla-style first visit to the future in the same run. Beating that portion adds the future to the randomized item pool from run 4. | `future_unlocked` |
| 6. Former separate flight stage | **Superseded (Dec 30, 2026):** this separate later stage, in which the hero found the reset-stopping item in the check that cannot be reached on the first playthrough and the antagonist then fled into the future. The flight is merged into stage 5. | None |
| 7. True ending | **Decided by Bryce, Dec 30, 2026:** collecting all corruption points is the only requirement for the true ending. No separate ending item is needed. The true ending happens in the future (first pass) and unlocks Enemizer. **Superseded (Dec 30, 2026):** the earlier version in which the hero needed the reset-stopping item and the true-ending item. | `true_ending_reached`, `enemizer_unlocked` |

**Decided by Bryce, Dec 30, 2026:** the antagonist's flight into the future is what opens the future; it is not a separate later event. **Superseded (Dec 30, 2026):** the earlier note that the flight and the opening of the future might happen in a different order, and that obtaining the reset-stopping item made the antagonist flee.

### The vanilla items in later runs

- **Proposal:** the **travel item** (placeholder) and the **past-only final-access item** (placeholder) keep their vanilla roles in vanilla runs. In randomized runs, whether they stay rewards for completing a period or shuffle as normal items is open. Under the Dec 27 default, every item check is shuffleable unless Bryce calls out an exception.
- **Decided by Bryce, Dec 30, 2026:** "all the present-era items" includes the present dungeons' own items and the present's overworld items (see question 6).
- The vanilla run is the only run whose order Bryce has described. How randomized runs handle the travel between map states is open.

### The future

- **Decided by Bryce, Dec 30, 2026 (corrected run sequence):** the story beats are to beat vanilla, beat the first randomized run, and beat the second randomized run, which unlocks the future. Run 1 is the vanilla run (tier 0, present to past). Run 2 is the first randomized run. Run 3 is the second randomized run, the equivalent of the earlier "corruption 2". At the end of run 3, a story beat unlocks the future, followed within that same run by a vanilla-style first visit to the future. Beating that future portion makes the future join the randomized item pool from run 4 onward. These story beats do not depend on which shuffles the player chose. **Decided by Bryce, Dec 30, 2026:** Beating the final boss on the second randomized run (run 3, exactly 2 corruption points spent) makes the antagonist flee into the future. The antagonist's flight into the future opens the future permanently. This is followed by a vanilla-style first visit to the future in the same run. **Superseded (Dec 30, 2026):** the earlier versions tied run 2 and run 3 to fixed tiers; other earlier versions unlocked the future at the end of run 2 and shuffled it from the run after. **Timing (decided by Bryce, Dec 30, 2026, afternoon call):** the future unlocks when the hero beats the final boss in run 3. The hero has to go all the way through run 3, and that final boss fight is what triggers the unlock. **Permanent unlock (decided by Bryce, Dec 30, 2026, afternoon call):** the future unlock is permanent for the profile. The future story beat triggers only once; replaying a second randomized run never triggers it again. **Decided by Bryce, Dec 30, 2026:** the future unlock triggers only on a run with exactly 2 corruption points spent, the second randomized run.
- Once unlocked, the future's checks join the randomizer pool as described under [Future checks in the randomizer pool](#future-checks-in-the-randomizer-pool-draft--for-review).
- **Decided by Bryce, Dec 30, 2026:** the future is not a spendable corruption point. It unlocks automatically as part of the story, once and permanently, and needs no point. **Decided by Bryce, Dec 30, 2026:** beating the final boss on the second randomized run (run 3, exactly 2 corruption points spent) makes the antagonist flee into the future. The antagonist's flight into the future opens the future permanently. This is followed by a vanilla-style first visit to the future in the same run. See question 33.
- The future's layout, checks and content are not designed yet.

### True ending requirements

**Decided by Bryce, Dec 30, 2026:** collecting all corruption points is the only requirement for the true ending. No other item is needed. The true ending unlocks Enemizer. Before all points are collected, beating the game leads to the antagonist's reset.

### The two ending items (superseded)

**Superseded (Dec 30, 2026):** both placeholder ending items, which are no longer requirements for the future unlock or the true ending (see questions 10, 28 and 29).

- **Superseded (Dec 30, 2026):** the **reset-stopping item** (placeholder), which was to be found in the one check that cannot be reached on the first playthrough; getting it was to make the antagonist flee to the future.
- **Superseded (Dec 30, 2026):** the **true-ending item** (placeholder), a separate item that was needed for the true ending in the future.
- **Superseded (Dec 30, 2026):** the earlier questions about whether both ending items had to be collected, during the same run or earlier, and what happens after a clear with all points but without those items.
- **Superseded (Dec 30, 2026):** the **Proposal** for logic: once all corruption points were collected and the future was unlocked, both ending items would count as progression items for reaching the true ending.

**Unreachable check: dropped by Bryce (Dec 30, 2026).** There is no check that is unreachable on the first playthrough. **Superseded:** the earlier idea of a check behind a gate closed on the first playthrough, whose item let the hero follow the antagonist to the future.

## Boss shuffle

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Boss shuffle is one of the six shuffles a player can spend a corruption point on. The player can take it independently of the other five.

**Decided by Bryce, Dec 30, 2026:**

- **Boss mechanics don't change.** Bosses move between dungeon boss arenas, and each boss fights exactly as it does in its original arena. There are no arena-specific versions of a fight.
- **Boss shuffle is pure logic.** The randomizer treats each boss's defeat requirements like any other gated check. Those requirements are the items needed to beat the boss, plus the key locks on the way to it.
- **A boss's required items can never be its own reward.** They can be in any other check in the game, as long as they are reachable without beating that boss. For example, a boss that needs two specific items to beat can't drop either of them, but both can appear anywhere else in the game. This is modeled on how a classic 16-bit randomizer handles a boss with two required items.

The current bosses keep these defeat requirements wherever they move:

- **Briarheart** (Dungeon 1) needs the Emberseed to burn off its vine armor.
- **Boughmother** (Dungeon 2) needs the Vine Whip to pull seed pods and open its petals.
- **Stormcrown Roc** (Dungeon 3) needs the Galeleaf Fan to spin the wheels that ground it.

**Consequences:**

- **Exception to C1 (Decided by Bryce, Dec 30, 2026):** whenever boss shuffle is active, finishing a dungeon may need another dungeon's item. For example, if Briarheart moves to Dungeon 2, the player needs the Emberseed to beat it there, even though Dungeon 2's own item is the Vine Whip. This is an explicit, accepted exception to C1 whenever boss shuffle is active. C1 still applies in every run where boss shuffle is not active. Inside a dungeon, the critical path may require only that dungeon's own item, plus keys. Entering or reaching the dungeon can require other items, as logic decides. Related to this, a boss moved out of its dungeon is no longer the final test of that dungeon's own item (R11).
- **Arena route unchanged.** The arena's Boss Door and the route to it still use the arena dungeon's own logic: its own item, keys and switches. The moved boss's defeat requirements are added on top of that route.
- **Final tower boss.** The final tower boss, the antagonist, is still never shuffled.

**Proposal:** the boss reward stays a check of the arena's dungeon and shuffles like any other check. **Decided by Bryce, Dec 30, 2026:** mini-bosses are not included in boss shuffle; they would only move under Enemizer. **Decided by Bryce, Dec 30, 2026 (evening call):** with boss shuffle active, a boss can still end up in its own arena. This is just like an item landing in its vanilla location: both are allowed outcomes of their shuffles. **Decided by Bryce, Dec 30, 2026 (evening call):** the final boss is excluded from boss shuffle and always stays in his own room.

These are design rules for the mode. Building them into the randomizer's seed checker remains deferred (Bryce, Dec 29, 2026).

**Arena compatibility (decided by Bryce, Dec 30, 2026):** a boss may be locked out of boss rooms where its fight can't work. Which bosses fit which rooms is a level design decision. Bosses are excluded from incompatible arenas, and arenas are not given new props to fit a boss.

- **Design goal:** every boss can be shuffled into at least one boss room other than its own. Not every boss has to fit every boss room.
- Each dungeon spec lists which boss rooms its boss is allowed in, for example a "Boss shuffle arenas" line beside the boss behavior.
- The randomizer places bosses only into allowed rooms, and every boss room must still get exactly one boss.

**Superseded (Dec 30, 2026):** the earlier draft's proposed rules 1–5 gave each moved boss arena-specific fight versions built around the new arena's own item, so that every boss could be beaten with that item and C1 still held.

## Entrance shuffle [Draft — for review]

**Decided by Bryce, Dec 30, 2026:** entrance shuffle is one of the six shuffles a player can spend a corruption point on. It can be taken without any of the other shuffles, including boss shuffle.

**Decided by Bryce, Dec 30, 2026 (afternoon call):** entrance shuffle covers all entrances, including the final dungeon, but not the doors between rooms inside a dungeon (no room randomizer for now; it may return later), and entrances can connect across map states, so a present-day door can lead into the past or the future.

- **Dependencies (decided by Bryce, Dec 30, 2026, evening call):** entrance shuffle requires the future to be unlocked; it cannot be bought before then. This is the first exception to "no forced order". **Decided by Bryce, Dec 30, 2026:** having the future unlocked is enough. The future costs no point, so nothing else is needed for it. **Superseded:** the earlier note that entrance shuffle stays independent for now.
- **Proposal:** until the future is unlocked, no entrance leads into the future map state.
- **Proposal:** return trips lead back through the same connection, so leaving a place puts the hero at the entrance that led there.

The logic rules for entrance shuffle are deferred, together with the seed-checking rules (Bryce, Dec 29, 2026). This doc does not define them.

## Saves and cross-run progress [Draft — for review]

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

### Current state

Checked against `main` at `a2cd50f`.

- `save_data.gd` stores three per-run slots, `user://saves/slot_0.json` to `slot_2.json`, in format version 1. Each slot holds one run: items, keys, doors, chests, health, and the reserved `seed` and `shuffle_mode` fields (`seed` defaults to `0`, `shuffle_mode` to `"fixed"`).
- `user://saves/meta.json` already exists, but it only stores `last_slot`, the last slot saved or loaded.
- Nothing records whether a run was cleared, how many corruption points were earned, which shuffles are owned, which map state the run is in, the future unlock, or the true ending. Starting a new game in a slot replaces that slot's run and keeps no history.
- So the profiles and cross-run unlocks in this doc cannot be saved yet. These three slots describe the current code only; the new design retires them (Decided by Bryce, Dec 30, 2026).

### Proposed profile save [Draft — for review]

**Decided by Bryce, Dec 30, 2026 (afternoon call):** the local save file holds **four profiles**. The main menu has an option to switch profiles. Each profile holds everything that profile has unlocked, plus at most one run, which is either active or suspended. A profile can only have one run going at a time. This replaces the idea of several per-run save slots per profile. Starting a new run ends the current one. A profile's progress can be wiped, or the profile deleted. Continue loads the run at a predetermined spawn point, not where the player quit. **Placeholder:** Continue spawn points will be decided as the map is developed.

**Decided by Bryce, Dec 30, 2026:** the old per-run save slots are retired. Each profile holds its unlocks and one active or suspended run.

**Proposal:** the earlier draft's meta save becomes the **profile**. Store each profile as JSON, with that profile's single run kept with it. Give the profile a version field (`meta_version`) so later changes can migrate, and write it through a temp file, as the current slots already do.

**Superseded (Dec 30, 2026):** the earlier proposal to keep the per-run slots, with either one shared profile in `meta.json` next to `last_slot` or a separate profile record for each slot, for example `user://saves/profile_0.json`.

| Field | Type | Default | Meaning |
| --- | --- | --- | --- |
| `meta_version` | int | 1 | Version of the meta save format. |
| `last_slot` | int | (existing) | Already stored in `meta.json`. Global bookkeeping, not part of a profile. Unchanged. |
| `vanilla_cleared` | bool | false | The tier 0 run completed the present-to-past journey and reached the reset after the final boss in the present. |
| `points_earned` | int | 0 | **Proposal:** total corruption points collected by this profile. The first vanilla clear sets it to 1. |
| `points_allocation` | array of strings | [] | **Proposal:** shuffles the profile's points are currently spent on. The future is not one of them; its unlock is stored in `future_unlocked`. Reallocated freely at each run start. Replaces the earlier `shuffles_owned`. |
| `shuffles_active` | array of strings | [] | **Proposal:** the allocation locked in for the current run. A clear earns a point only if this uses every earned point. |
| `randomized_clears` | int | 0 | **Proposal:** number of randomized runs cleared. The first and second randomized clears are story beats; the second unlocks the future. |
| `vanilla_clears` | int | 0 | **Proposal:** number of vanilla clears, including vanilla replays. |
| `future_unlocked` | bool | false | **Proposal:** the vanilla-style first visit to the future was completed, so the future is open and its checks are in the pool from the next run. The unlock is permanent and costs no corruption point. **Decided by Bryce, Dec 30, 2026:** Beating the final boss on the second randomized run (run 3, exactly 2 corruption points spent) makes the antagonist flee into the future. The antagonist's flight into the future opens the future permanently. This is followed by a vanilla-style first visit to the future in the same run. See question 33. |
| `past_trips` | — | — | **Superseded (Dec 30, 2026).** Earlier draft field for counting trips to the past across runs. Not needed; do not add it. |
| `profile_tier`, `highest_tier_unlocked`, `clears_by_tier` | — | — | **Superseded (Dec 30, 2026).** Earlier draft fields for the fixed ladder. Replaced by the corruption point fields above; do not add them. |
| `antagonist_fled` | — | — | **Superseded (Dec 30, 2026):** earlier draft field that recorded that the reset-stopping item was obtained and the antagonist fled. The flight now opens the future itself. **Proposal:** do not add a separate field. |
| `true_ending_reached` | bool | false | The true ending was reached. **Decided by Bryce, Dec 30, 2026:** collecting all corruption points is the only requirement for the true ending; no profile field tracks ending items. |
| `enemizer_unlocked` | bool | false | **Proposal:** Enemizer is available. Set when the true ending is reached. Replaces the earlier proposed name `enemy_randomizer_unlocked`. |
| `extras` | dict | {} | Unknown keys from a newer build, kept as the slots do. |

The vanilla journey happens within one run, so it needs no profile fields beyond `vanilla_cleared` and `points_earned`. **Proposal:** each profile's run data gains `map_state`, one of `present`, `past` or `future`, defaulting to `present` for existing saves. The travel item and the past-only final-access item are ordinary item-table entries, so the existing collected-item fields can record them. If completed past dungeons are not already derivable from existing save fields, they need a per-run field too. Today, Continue starts the player at the default spawn in the center of the overworld grid; which map state it uses is open.

Each profile's run data would also need the run's settings. **Proposal:** keep `seed` and keep `shuffle_mode` as a string, with only `"fixed"` for vanilla and `"randomized"` for a randomized run. Add `shuffle_flags`, a dictionary of flags that records the combination active for that run:

```json
{
  "boss_key_shuffle": false,
  "small_key_shuffle": false,
  "boss_shuffle": false,
  "entrance_shuffle": false,
  "dungeon_item_shuffle": false,
  "shop_shuffle": false
}
```

In vanilla, every flag is false and Enemizer is off. A randomized run with every flag false is the proposed plain item shuffle with all keys local. Also add `enemizer`, `includes_future`, and an `is_replay` flag, either as new fields in the profile's run data or inside its `extras`, with a save/load test, as AGENTS.md requires for new persistent state. Existing saves load with every shuffle flag false.

**Superseded (Dec 30, 2026):** the earlier per-run `corruption_tier` field, and `shuffle_mode` values that named one step of the fixed ladder (`"local_keys"`, `"boss_key_shuffle"`, `"full_key_shuffle"`, `"boss_shuffle"`).

Rules:

- **Decided by Bryce, Dec 30, 2026:** the old per-run save slots are retired. One local save file holds four profiles, and each profile holds one active or suspended run (see question 25).
- Starting a new run ends only that profile's current run and keeps the profile's unlocks. **Superseded (Dec 30, 2026):** the earlier draft stated as a rule that the meta save is shared by all three slots, and that deleting or overwriting a slot never changes it.
- **Decided by Bryce, Dec 30, 2026:** a clear earns a new corruption point only if every earned point was spent on that run (resolved question 34). Any run with fewer points spent than the player has earned, including a vanilla replay or a zero-point run, earns nothing and unlocks nothing (resolved question 27). The profile keeps its existing progress and unlocks.
- **Proposal:** profile progress is written when it is earned, such as at a clear and the choice that follows, or when the future unlocks, not only when the player saves.
- **Proposal:** a missing or corrupt profile reads as the defaults, the way missing slots are handled now.

## Story consistency

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

This draft follows [STORY.md](STORY.md), which Story Bot synced on Dec 30, 2026 (`aa843a5`):

- The antagonist causes the reset, and the hero keeps his memory. See [Time and memory](STORY.md#time-and-memory) in STORY.md.
- Tier 0 is vanilla, and corruption points replace the fixed tiers.
- Enemizer is a separate toggle and solely a mechanics topic. It is not a story element and is not in STORY.md. It remains parked and may be cut.
- The past reuses the present's map. The antagonist's flight into the future opens the ruined future, which then joins the randomizer pool.
- Collecting all corruption points is the only requirement for the true ending.
- STORY.md leaves travel details out until they are settled as the map and travel items are developed.

Story Bot owns STORY.md. Points where a proposal could touch the story are listed under open questions as "check with the story".

## Open questions for Bryce [Draft — for review]

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

> **Priority: the future, the story and corruption points**
>
> - **(a) What unlocks the future (resolved by Bryce, Dec 30, 2026):** Beating the final boss on the second randomized run (run 3, exactly 2 corruption points spent) makes the antagonist flee into the future. The antagonist's flight into the future opens the future permanently. This is followed by a vanilla-style first visit to the future in the same run. The future joins the randomized pool from run 4. See question 8.
> - **(b) [STORY.md](STORY.md) (resolved Dec 30, 2026):** Story Bot synced it with this doc on Dec 30, 2026 (`aa843a5`). See question 24.
>
> - **(c) Corruption points (resolved by Bryce, Dec 30, 2026):** a new point is earned only by clearing a run with every earned point spent (question 34); points can be reallocated freely at the start of every new run (questions 35 and 36); and the future unlock costs no point (question 33).

1. **Corruption points (resolved by Bryce, Dec 30, 2026):** corruption is point-based. Vanilla (tier 0) has no randomization, and clearing it earns 1 corruption point. Points are spent à la carte on Boss Key shuffle, small key shuffle, boss shuffle, entrance shuffle, dungeon item shuffle and shop shuffle, in any order. **Decided by Bryce, Dec 30, 2026:** there are 6 points, one per shuffle, and collecting all 6 unlocks the true ending. The future is not a spendable corruption point. It unlocks automatically as part of the story, once and permanently, and needs no point. **Superseded (Dec 30, 2026):** the earlier decision that the future becomes its own spendable corruption option once unlocked. **Superseded (Dec 30, 2026):** the earlier questions about the number of tiers and the fixed ladders, both the original proposed ladder with shop slots as its own step and Bryce's revised five-step ladder.
2. **Shop slots (resolved by Bryce, Dec 30, 2026):** shop shuffle is its own corruption point. In logic, a shop slot only requires reaching the shop; there are no additional requirements beyond getting there, so price and money are not logic requirements. Shop slots are part of the general randomized pool, with nothing else special about them. Shops are set up with vanilla prices; when shop shuffle is active, prices are randomized in a range of 2 to 300 money. Confirmed by Bryce: the range is 2 up to 300, so a randomized price can be as low as two single units of money (currency name not yet decided).
3. **Corruption progression (resolved by Bryce, Dec 30, 2026):** the player chooses individual shuffles in any order. **Note:** Bryce is open to an optional in-game console with commands that unlock corruption options for players who want them. That is non-standard and separate from the intended path. **Superseded (Dec 30, 2026):** the earlier decision that tiers unlocked one at a time, each building on the previous one, as the intended standard progression.
4. **Tier 0 replay (resolved by Bryce, Dec 30, 2026):** after a reset, the player can replay tier 0 as vanilla, a normal game with no randomization. Question 27 covers what replays keep and whether they earn points.
5. **What counts as a clear (resolved by Bryce, Dec 30, 2026):** every run, vanilla or randomized, is cleared by defeating the final boss. The final dungeon is the tower from STORY.md.
6. **Present-era items and dungeon completion (resolved by Bryce, Dec 30, 2026):** "all present items" includes the present's overworld items, not just the dungeon items. All six overworld items are required before the past opens, so they are no longer optional. Completing any dungeon, in the past, present or future, means defeating its boss, even if not every check in it has been collected. **Follow-up done (Dec 30, 2026):** OVERWORLD.md, LEVEL_DESIGN.md and ITEM_DESIGN.md now exempt overworld items from C2 and I11. No limit is placed on what overworld items can gate for now. The optional-only limit applies to dungeon items used in other dungeons. C1 still applies. Inside a dungeon, the critical path may require only that dungeon's own item, plus keys. Entering or reaching the dungeon can require other items, as logic decides.
7. **Travel item and past-only final-access item:** what are these two items, and is the travel item earned directly or found in a check? In randomized runs, do they stay rewards for completing a period, or do they shuffle like other items? What the two items are and what they mean in the story is also deferred in STORY.md. **Deferred by Bryce (Dec 30, 2026):** travel item details will be decided as the items are developed.
8. **Future unlock (resolved by Bryce, Dec 30, 2026):** run 1 is vanilla, run 2 is the first randomized run, and run 3 is the second randomized run. **Decided by Bryce, Dec 30, 2026:** Beating the final boss on the second randomized run (run 3, exactly 2 corruption points spent) makes the antagonist flee into the future. The antagonist's flight into the future opens the future permanently. This is followed by a vanilla-style first visit to the future in the same run. Beating that portion adds the future to the randomized pool from run 4. **Superseded (Dec 30, 2026):** the deferred question about how the future fits with the reset-stopping item, the unreachable check and the true-ending item, and whether the flight was to happen later than the opening of the future (see questions 9 and 28). **Superseded (Dec 30, 2026):** the multi-trip count, tying runs 2 and 3 to fixed tiers, and the earlier versions that unlocked the future at the end of run 2. Resolved: the unlock is permanent and the story beat triggers only once. **Decided by Bryce, Dec 30, 2026:** the future unlock triggers only on a run with exactly 2 corruption points spent, the second randomized run. Each shuffle costs 1 point, so this means two shuffles are active. A zero-point run earns nothing toward it, even after the first point is earned.
9. **Unreachable check (dropped by Bryce, Dec 30, 2026):** there is no check that is unreachable on the first playthrough. The future opens through the antagonist's flight when the final boss is beaten on the second randomized run (question 8), and collecting all corruption points is the only true-ending requirement. **Superseded:** the earlier question about where that check was and when its gate opened.
10. **Ending items (superseded Dec 30, 2026):** **Decided by Bryce, Dec 30, 2026:** collecting all corruption points is the only requirement for the true ending. **Superseded (Dec 30, 2026):** the deferred question about what the reset-stopping item and the true-ending item are, and their candidate names.
11. **Enemizer unlock (resolved by Bryce, Dec 30, 2026):** the enemy randomizer is named Enemizer. The true ending unlocks it. It is an on/off toggle, not a corruption point, and it is available only in randomized runs, never in vanilla.
12. **Enemizer scope:** does Enemizer shuffle regular enemies only, or mini-bosses too? Can it place dungeon enemies on the overworld, or the other way round? **Decided by Bryce, Dec 30, 2026:** mini-bosses are part of Enemizer, not boss shuffle. Enemizer includes mini-bosses, with spawn logic to be defined; it does not include bosses, which only move under boss shuffle. Enemizer shuffles both overworld and dungeon enemies and will need its own logic. **Still open:** whether an enemy can move from a dungeon to the overworld or back, or each area only mixes its own pool. **Parked (Dec 30, 2026):** Enemizer may be cut; leave this alone for now.
13. **Boss shuffle scope (resolved by Bryce, Dec 30, 2026):** mini-bosses are not included in boss shuffle; they are handled only by Enemizer. A boss can stay in its own arena, just as an item can land in its vanilla location. The final boss is excluded from boss shuffle and always stays in his own room.
14. **Boss arena versions (resolved by Bryce, Dec 30, 2026):** boss mechanics don't change, and there are no arena-specific fight versions. **Superseded:** the earlier question asked whether each moved boss should get a version built around its new arena's own item.
15. **Profile save location and reset:** where should a profile be stored, in the existing `meta.json` or in a separate profile file? Should there be a way to reset a profile? **Superseded:** the earlier version asked specifically about a meta save shared by all three slots; question 25 records the profile design and the retirement of the old per-run save slots. **Partly resolved (Dec 30, 2026):** profiles live in the local save file, four per file. The player can delete all progress on a profile or delete the profile; the exact UI is open.
16. **Run settings in the profile:** should the active shuffle flags, the Enemizer setting, the future flag and the replay flag be new fields in the profile's run data, or go in `extras`? Under the four-profile decision, run settings would be stored with the profile's single run.
17. **Corruption visuals (resolved by Bryce, Dec 30, 2026):** yes, more corruption should change how the world looks. The exact changes will be decided later. Visual changes follow the number of points spent on the current run, not the total points earned.
18. **Minimum corruption content:** does some content need a minimum number of corruption points, or a specific shuffle, and if so, which content? Check with the story. **Deferred by Bryce (Dec 30, 2026):** minimum point requirements for content will be determined later.
19. **Three-state overworld pass:** when should [OVERWORLD.md](OVERWORLD.md) get its three-state pass? Its single 8 by 8 grid, 10 dungeon entrances and 38 overworld checks need a new layout and check count across the present, past and future. Which of the existing dungeons are in the present, and which dungeons are in the past? **Bryce, Dec 30, 2026:** each piece of content (a dungeon, a map tile and so on) gets its checks and the logic relevant to them worked out when that piece is designed. No need to settle this earlier.
20. **Travel between map states:** does the travel item keep the hero on the same grid position and work anywhere, or only at set places? How does the hero reach the future map state once it unlocks? **Bryce, Dec 30, 2026 (first pass):** the travel item works one way only, from the present to the past. Getting back from the past to the present uses fixed travel points in the past, with no item needed. The future will probably use a similar mechanic, either from the present or from the past, with similar warp points once the future is unlocked. Bryce leans toward a future item that travels one way from the present to the future, which serves the randomizer better, but also likes the idea of one-way travel from the past to the future. Undecided. The fixed travel spots, from the past back to the present and any from the present into the past, will be placed as the map is created, not predefined. **Deferred by Bryce (Dec 30, 2026):** all questions about travel between the past, present and future will be decided as the map is created and as the travel items are developed.
21. **Travel items and existing rules:** the former travel-item rule (travel items never gate progress) was removed by Bryce on Dec 30, 2026. Bryce also decided that dungeon entrances can require items (Dec 30, 2026), so the time travel item can gate the past dungeons. **Deferred by Bryce (Dec 30, 2026):** all questions about travel between the past, present and future will be decided as the map is created and as the travel items are developed.
22. **First playthrough and the past:** **Decided by Bryce (Dec 30, 2026):** the story requires visiting the past on the first journey in the vanilla game. The earlier reconciliation note is resolved: under [Time and memory](STORY.md#time-and-memory) in STORY.md, the antagonist does not know the hero when the game starts, and both characters keep the memories made from then on through every reset, whichever time period they are in (**Decided by Bryce, Dec 30, 2026**). **Still open (story):** what the hero learns in the past.
23. **Map state on Continue (resolved by Bryce, Dec 30, 2026):** Continue after save and quit never returns the hero to where they quit. It loads at a predetermined spawn point, such as the hero's house or the starting area, plus possibly a few others added during development. Spawn points, including their map states and how one is picked, will be decided as the map is developed. **Placeholder:** Continue spawn points are not final.
24. **STORY.md update (resolved Dec 30, 2026):** Story Bot synced STORY.md with this doc on Dec 30, 2026 (`aa843a5`). It now uses the single-run vanilla journey and corruption points, and it records the antagonist's flight as what opens the future and collecting all corruption points as the only requirement for the true ending. **Decided by Bryce, Dec 30, 2026:** STORY.md also records the new memory rule: the antagonist does not know the hero when the game starts, and both characters keep the memories made from then on through every reset (see [Time and memory](STORY.md#time-and-memory) and question 22). Enemizer is intentionally absent from STORY.md because it is solely a mechanics topic. Travel details remain deferred (question 20).
25. **Profiles and save slots (resolved by Bryce, Dec 30, 2026):** one local save file with four profiles, switchable from the main menu. Each profile holds its unlocks and one active or suspended run. Starting a new run ends the current one. **Decided by Bryce, Dec 30, 2026:** the old per-run save slots are retired.
26. **Lowering corruption (superseded Dec 30, 2026):** points can be reallocated freely at the start of every new run, which resolves both turning shuffles on or off per run (question 35) and refunding spent points (question 36). **Superseded (Dec 30, 2026):** the earlier question asked whether the player could choose a lower tier.
27. **Replays and runs below max (resolved by Bryce, Dec 30, 2026):** vanilla replays earn nothing. Any run with fewer points spent than the player has earned does not earn or unlock anything; it is just a way to play the randomizer. Randomized replays always generate a new seed; old seeds are never reused.
28. **True-ending requirements (resolved by Bryce, Dec 30, 2026):** **Decided by Bryce, Dec 30, 2026:** collecting all corruption points is the only requirement for the true ending. **Superseded (Dec 30, 2026):** the deferred questions about whether the reset-stopping item and the true-ending item were also needed and when they had to be collected, and the question of whether every shuffle must be active on that run.
29. **All points without the true ending (superseded Dec 30, 2026):** **Decided by Bryce, Dec 30, 2026:** collecting all corruption points is the only requirement for the true ending. **Superseded (Dec 30, 2026):** the deferred question about what happens if the player beats the game with all corruption points but without both ending items, since that case no longer arises.
30. **After the true ending (resolved by Bryce, Dec 30, 2026):** yes, the profile can keep playing. At that point every randomizer option is unlocked, including Enemizer. There is no more story; play continues purely for the sake of the randomizer.
31. **Saving unspent points (resolved by Bryce, Dec 30, 2026):** no. A new point is earned only by clearing a run with every point spent.
32. **Arena features for moved bosses (resolved by Bryce, Dec 30, 2026):** a boss is excluded from arenas where its fight can't work, rather than the arena getting new props. Every boss must fit at least one boss room. Which rooms each boss fits is a level design call, recorded in each dungeon spec.
33. **Future as a corruption point (resolved by Bryce, Dec 30, 2026):** the future is not a spendable corruption point. It unlocks automatically as part of the story, once and permanently, and needs no point. **Superseded (Dec 30, 2026):** the earlier decision that the future becomes its own spendable corruption option once unlocked.
34. **Earning later points (resolved by Bryce, Dec 30, 2026):** clear a run with all points spent to earn a new one. Every option costs exactly 1 point, making 6 points total: one for each of the six shuffles, including shop shuffle. Clearing vanilla earns the first point, and five further full-spend randomized clears earn the other five. Collecting all 6 points leads to the true ending. **Superseded (Dec 30, 2026):** the earlier total of 7 points, which counted the future as a point.
35. **Permanent or per-run shuffles (resolved by Bryce, Dec 30, 2026):** points can be reallocated freely at the start of each new run.
36. **Respec (resolved by Bryce, Dec 30, 2026):** free reallocation at the start of every new run.
37. **Entrance shuffle scope (resolved by Bryce, Dec 30, 2026):** all entrances, including the final dungeon, and they can cross map states. Doors inside dungeons are not shuffled: there is no room randomizer for now, so once the hero is inside a dungeon its rooms keep their vanilla layout. Room shuffle may return later. **Superseded:** the earlier note that doors inside dungeons were included. Entrance shuffle requires the future to be unlocked. **Decided by Bryce, Dec 30, 2026:** having the future unlocked is enough. The future costs no point, so nothing else is needed for it.
38. **Randomized run with no points spent (resolved by Bryce, Dec 30, 2026):** allowed, as a plain item shuffle with every key kept in its own dungeon. Once the player has earned a point, a zero-point run earns nothing and does not count toward the future unlock.
39. **Dungeon Maps and Wayfinders without their shuffle (resolved by Bryce, Dec 30, 2026):** when dungeon item shuffle is off, Dungeon Maps and Wayfinders are still randomized; they just stay within their own dungeon. **Superseded:** the earlier draft that shuffled them with everything else.
