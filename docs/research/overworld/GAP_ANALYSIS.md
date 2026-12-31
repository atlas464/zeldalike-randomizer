# Overworld gap analysis: our plan versus well-loved overworlds

Compares our overworld plan with the games in SURVEY.md and the principles in PRINCIPLES.md. Our docs were read at local commit 09a0f6e. Line numbers refer to that commit. All item names are placeholders. Nothing in the repo was changed.

## 0. What our plan says today

- **Grid.** 8x8 = 64 screens of 320x180, kept for now; Bryce expects it will be too small later (OVERWORLD.md:11, :40-46). Screens scroll (OVERWORLD.md:12).
- **Regions.** 9 named regions in the screen list: Highlands 8, West 7, North 3, Northeast 3, Center 5, Lake 14, Southwest 8, South 12, Southeast 4 (OVERWORLD.md:95-162).
- **Dungeons.** 10 entrances, all on the one grid. Every entrance requirement reads "Decided by logic / TBD" (OVERWORLD.md:172-181). The seed-zero order runs outward from the center (OVERWORLD.md:185).
- **Checks.** 38 overworld checks: 14 heart pieces, 15 currency, 3 shop slots, 6 item homes (OVERWORLD.md:229-276). 30 of 64 screens hold at least one check. 21 screens list no check, dungeon, shop, spring or waystone: C1, D2, G2, H2, F4, B5, D5, F5, C6, D6, E6, F6, G6, C7, F7, G7, H7, A8, B8, D8, F8.
- **Items.** 6 overworld items, which may now be required (OVERWORLD.md:34, :201-227). 9 retroactive hooks, one per later dungeon item (OVERWORLD.md:296-312).
- **Shops and healing.** 2 shops with 3 slots, 3 springs (OVERWORLD.md:327-341).
- **Travel.** Mount, raft, glider, 4 waystones, optional swimming (OVERWORLD.md:343-351).
- **Map states.** The overworld is tripled: present, past and future on the same grid, up to 192 screens (CORRUPTION_MECHANICS.md:149-162). Travel to the past is one way, with fixed return points in the past; other travel details are deferred (CORRUPTION_MECHANICS.md:158, :191). The future's layout, checks and content are not designed (CORRUPTION_MECHANICS.md:254). OVERWORLD.md "does not assign screens, dungeons or checks to the past or the future" (CORRUPTION_MECHANICS.md:182; question 19 at :431).
- **Entrance shuffle.** All entrances, including the final dungeon; can cross map states; needs the future unlocked (CORRUPTION_MECHANICS.md:307-317). Return trips go back through the same connection (proposal, :316).

## 1. Size versus content density

**Finding: the grid is small for three states, but density per screen is not the main problem. Empty screens, thin rewards and one undesigned state are.**

- By screen count, one ALTTP world is about 16x16 SNES screens, and Link's Awakening is 16x16 Game Boy screens (SURVEY.md). Our 64 screens per state is about a quarter of one ALTTP world. Across three states we reach up to 192 screens, close to one ALTTP world pair or one Koholint, but only if each state is filled with its own content.
- Rough checks per screen: ours about 0.6 in one state; Link's Awakening DX about 0.3; the Oracles about 0.2 to 0.3 (SURVEY.md section 3). So our density is not low. But if the 38 checks are not multiplied across states, density over 192 screens drops to about 0.2.
- 21 of 64 screens (about a third) have nothing listed. Several are roads or shores (D2, D5, G6, G7, H7), which work as connectors, but the south and southwest corners (A8, B8, C7, F7, F8, D8) are large blank areas.
- Rewards are thin: 15 of 38 checks are currency. In the comparison games the common overworld rewards are heart pieces, collectibles that buy upgrades (Secret Seashells, Maiamai, Gearbits) and useful items.
- Heart pieces: 14 planned, with the pieces-per-container ratio undecided (OVERWORLD.md:283, :368). Comparison: ALTTP 24, LA DX 12, Oracles 12 each, Minish Cap 44, ALBW 28.

## 2. Region identity

**Finding: regions are named, but the plan does not say what makes each one distinct.**

- The screen list gives each screen a name and region, but no region has a stated landmark, terrain rule, enemy set, music or signature secret (OVERWORLD.md:95-162).
- Region sizes are uneven: North has 3 screens, Lake 14 (mostly water), South 12.
- Comparison: Link's Awakening has 18 named areas on 256 screens, each with a landmark; Blossom Tales II is praised because "each area feels like it has its own unique visual identity"; Anodyne's areas are "significantly different from one another" (PRINCIPLES.md section 2).
- ALTTP's core regions are mostly 2x2 chunks and hold the dungeons or lead to them (Overworld Overload). Our regions are not tied to dungeons in any stated way, apart from placement.

## 3. Use of map states

**Finding: this is the biggest gap. The plan is a single-state overworld, while the game's core idea is three states of the same grid.**

- OVERWORLD.md has no past or future screens, checks, entrances or return points. The corruption doc says the three-state pass "has not been done" (CORRUPTION_MECHANICS.md:182).
- Nothing says what changes between eras. STORY.md gives mood only: the present is downtrodden, the past cared for, the future bleaker (STORY.md:21-25). It suggests "visual versions of shared landmarks for each period" (STORY.md:149). No doc says which routes, bridges, terrain or entrances differ.
- Nothing says why the player revisits a grid position in another era. In ALTTP, the other world opens routes that are blocked in this one, and many heart pieces need the Mirror. In OoA, past actions change the present. In ALBW, Lorule's canyons make Hyrule the route between Lorule regions.
- Dungeons are not assigned to eras. Question 19 asks which dungeons are in the present and which in the past (CORRUPTION_MECHANICS.md:431). Vanilla needs "all the past dungeons" completed (CORRUPTION_MECHANICS.md:192), but no doc lists them.
- The return points from the past are not placed (CORRUPTION_MECHANICS.md:158, :191).
- Travel to the future is open (CORRUPTION_MECHANICS.md:160; question 20 at :432).

## 4. Secrets and rewards cadence

**Finding: secrets exist, but they are spread thin and mostly gated by one item each.**

- The retroactive hooks are good: each is "visible early and marked by a landmark" (OVERWORLD.md:310), which matches R13 and the Oracle lesson of showing locks early.
- But there is only one hook per later dungeon item, and the under-explored default is two spots per region (OVERWORLD.md:325). Comparison games put several secrets on many screens: LA has 26 shells plus 12 heart pieces on 256 screens, ALBW has 100 Maiamai.
- 8 of 38 checks are behind the River Raft, all on lake islands (OVERWORLD.md:229-276). That makes one item the key to a fifth of the overworld checks, and the islands are otherwise similar.
- No secret uses a map state. No check is described as reachable only by combining two states, which is the signature trick of ALTTP and OoA.

## 5. Guidance and landmarks

**Finding: landmarks are mentioned for hooks, but there is no guidance plan for the map as a whole.**

- The hooks have landmarks (OVERWORLD.md:310). Nothing else says how the player finds the next dungeon, region or return point.
- There are no stated sightlines, no tall landmarks visible across screens, and no NPCs or signs that hint at goals. Link's Awakening uses telephone hints and a trading sequence; Oracle of Seasons uses NPCs and signs; BotW uses landmarks that stand out at a distance.
- Open question 9 asks how many come-back-later spots each region needs (OVERWORLD.md:371). That is the only guidance-related open question.
- Risk: with 10 dungeons spread to the edges and logic deciding entrance requirements, a shuffled run can leave the player without a readable next step. Ittle Dew 2 players complained about dead ends "you just can't know are dead-ends".

## 6. Dungeon placement and gating

**Finding: placement is a default list, and gating is entirely undecided.**

- All 10 entrances are "Decided by logic / TBD" (OVERWORLD.md:172-181). Since the sword-only rule was removed, entrances can require items, so this is now a real design space, not a fixed rule.
- In Link's Awakening, most dungeon entrances are opened by an overworld key or event (Tail Key, BowWow, Slime Key, Angler's Key, a dive, Face Key, Bird Key and Rooster, Frog's Song). In Oracle of Seasons, seasons gate several entrances. Reaching the dungeon is part of the overworld puzzle.
- No entrance is assigned to the past or future, and the final tower is not placed on the grid in OVERWORLD.md.
- Dungeon 2's entrance is still a test door on D4 in the build, while the plan puts it at C2 (OVERWORLD.md:183; open question 1 at :362).

## 7. Travel

**Finding: travel inside one state is sketched; travel between states is not designed.**

- Within a state: mount, raft between docks, one-way glides, 4 waystones (OVERWORLD.md:343-351). Four waystones on 64 screens is thin next to ALTTP's 8 flute spots, Minish Cap's 8 crests, or ALBW's 22 vanes, and far thinner across 192 screens.
- Between states: one-way travel to the past and fixed return points (CORRUPTION_MECHANICS.md:158). Whether the travel item keeps the same grid position and works anywhere is deferred (:168, question 20).
- One-way travel is a soft-lock risk (I8). The Oracles randomizer added portals "in order to prevent softlocks" (PRINCIPLES.md 3.3). ALTTPR's Inverted mode changed terrain so the reversed one-way portals still left everything reachable (PRINCIPLES.md 3.1).
- Continue loads at a predetermined spawn point, and spawn points' map states are undecided (AGENTS.md:84).

## 8. Entrance shuffle and the layout

**Finding: the layout was not designed with entrance shuffle in mind.**

- Entrance shuffle can send a present door into the past or future (CORRUPTION_MECHANICS.md:311). Any cave or passage with two exits can then link regions or states.
- OVERWORLD.md lists caves only as check spots or exits (for example the glider cave exit to H2, OVERWORLD.md:209). It does not list which passages have two or more exits, or where each exit lands.
- ALTTPR tracks multi-exit dungeons as connectors between regions, and separates "reached the dungeon" from "can walk around outside it" (PRINCIPLES.md 3.2). Crossed-world entrance shuffle is described by players as volatile because of one-way connectors.
- Combined with one-way travel to the past, a shuffled entrance could drop the hero into a state or region with no return path unless the layout guarantees one.

## 9. Top 10 gaps

1. **No three-state layout.** OVERWORLD.md is single-state; the corruption doc says the pass is not done (:182). Every comparison game with parallel worlds designs both versions.
2. **No rules for what changes between eras.** Only mood is described (STORY.md:21-25). ALTTP, OoA and ALBW all use terrain or route differences as the reason to switch.
3. **Dungeons not assigned to eras, and entrance requirements all TBD** (OVERWORLD.md:172-181; CORRUPTION_MECHANICS.md:431).
4. **Return points from the past not placed**, and travel to the future open (CORRUPTION_MECHANICS.md:158-160).
5. **A third of screens are empty** (21 of 64), with blank south and southwest corners.
6. **Thin rewards:** 15 of 38 checks are currency; no collectible set with an upgrade reward like Secret Seashells or Maiamai.
7. **Regions lack identity:** names only, no landmark, terrain rule or signature content per region (OVERWORLD.md:95-162).
8. **No guidance plan:** no sightlines, cross-screen landmarks, hints or signs beyond the hook landmarks (OVERWORLD.md:310).
9. **Fast travel too sparse for three states:** 4 waystones (OVERWORLD.md:348), and open question 6 (:369).
10. **Entrance shuffle not reflected in the layout:** multi-exit passages and their landing regions and states are not listed (OVERWORLD.md has none; CORRUPTION_MECHANICS.md:311).

Also noted: 8 checks sit behind the River Raft on similar islands; the Heartseed Relic is an item and so a placeholder; the built Dungeon 2 test entrance is on D4, not C2.

## 10. Candidate overworld design rules

Draft rules for Bryce to accept, change or reject. IDs are temporary (OW-). Each notes what it supports or conflicts with.

1. **OW-1. Design all three map states together.** Every screen position gets a present, past and future version, and each version lists its own routes, checks and entrances. *Supports* CORRUPTION_MECHANICS.md:151-156 (same grid, landmark kept per state). *Conflicts* with OVERWORLD.md being single-state (:182 of the corruption doc).
2. **OW-2. Make each era change routes, not only looks.** For each region, at least one route, bridge, terrain feature or entrance differs between eras, so the same grid position plays differently. *Supports* STORY.md:27 (a place seen in more than one period can change meaning). *New* relative to OVERWORLD.md.
3. **OW-3. Give every era-locked place a reason to revisit it in another era.** A blocked spot in one era is open, changed or rewarded in another, and the block is visible. *Supports* R13 and OVERWORLD.md:310. *Extends* retroactive progression (OVERWORLD.md:287-325) to map states.
4. **OW-4. Assign every dungeon, including the final tower, to a map state.** *Supports* CORRUPTION_MECHANICS.md:192 (past dungeons) and answers question 19 (:431). *Conflicts* with OVERWORLD.md:172-181, which has no state column.
5. **OW-5. Give each dungeon entrance a stated vanilla requirement, or state that it is open.** Requirements may use overworld items, dungeon items or travel between states, as logic decides. *Supports* the Dec 30 decision that entrances can require items (OVERWORLD.md:38). *Replaces* "Decided by logic / TBD" at OVERWORLD.md:172-181 for the vanilla seed.
6. **OW-6. Give each region one landmark visible from neighboring screens, one terrain rule and one signature secret.** *Supports* R7 (landmarks) and OVERWORLD.md:325. *New* for OVERWORLD.md:95-162.
7. **OW-7. Keep empty screens rare.** Every screen holds a check, entrance, landmark, NPC, shortcut or deliberate connector role, and connector screens are labeled as such. *Conflicts* with the 21 blank screens in OVERWORLD.md:95-162.
8. **OW-8. Make overworld rewards worth the trip.** Prefer heart pieces, upgrade collectibles and useful items over plain currency, and give any collectible set a reward. *Conflicts* with 15 currency checks in OVERWORLD.md:229-276. Heart-piece ratio stays open (:368).
9. **OW-9. Spread gated checks across items and states.** No single item gates more than about a fifth of overworld checks, and some checks need a map-state change. *Conflicts* with 8 River Raft island checks (OVERWORLD.md:229-276).
10. **OW-10. Plan guidance for the whole map.** Show the next goal or a blocked goal from a distance, use sightlines broken by terrain, and add hints through NPCs or signs. *Supports* I3 (show the gate before the key). *New* for OVERWORLD.md.
11. **OW-11. Offer at least two routes that converge on each main goal where terrain allows.** *Supports* R3 (hide the path in a larger space). *New* for the overworld.
12. **OW-12. Place return points so every reachable past screen has a short path to one.** *Supports* I8 and CORRUPTION_MECHANICS.md:158, :191. *New*.
13. **OW-13. Scale fast travel to the three states.** Put at least one fast-travel point in each major region and make sure each state has usable points, or state why not. *Supports* open question 6 (OVERWORLD.md:369). *Conflicts* with 4 waystones for the whole map (:348).
14. **OW-14. Put loops or fast travel before long one-way paths.** Every one-way glide, drop or passage ends near a loop back or a travel point. *Supports* I8 and OVERWORLD.md:347 (glider landings have a way back).
15. **OW-15. List every passage with two or more exits, with the region and state of each exit.** Entrance shuffle logic treats these as connectors. *Supports* CORRUPTION_MECHANICS.md:311-316. *New* for OVERWORLD.md.
16. **OW-16. Guarantee a way back after any entrance-shuffle landing.** Wherever a shuffled entrance can drop the hero, including across states, the hero can reach a return point or travel point. *Supports* I8. *New*.
17. **OW-17. Keep killed overworld enemies gone until the hero leaves the overworld.** Already decided (OVERWORLD.md:13). Listed because Ittle Dew 2 players complained about respawns after entering buildings. *Supports* decision 3.

## 11. Questions this raises for Bryce (for the parent to ask one at a time)

- Which dungeons are in the present, and which are in the past (question 19)?
- Should the 8x8 grid stay per state, given three states make up to 192 screens?
- Should each era change routes, or mostly looks?
