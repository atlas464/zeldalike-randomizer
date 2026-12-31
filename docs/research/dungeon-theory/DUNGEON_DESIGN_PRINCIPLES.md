# Dungeon design principles: research for the dungeon rules rewrite

> **Research draft, Dec 30, 2026.** Input for rewriting the dungeon design rules. It changes nothing in the repo. Item names are **placeholders** pending Bryce's item decisions. Per Bryce's scope change, the original Zelda (Zelda 1) is not used as a reference.

Read against: \`zeldalike-randomizer\` \`main\` at \`09a0f6e\` (AGENTS.md, docs/LEVEL_DESIGN.md, docs/ITEM_DESIGN.md, docs/DUNGEON_1.md to DUNGEON_3.md) and \`zr-d456\` at \`d514f09\` (DUNGEON_4.md to DUNGEON_6.md, DUNGEON_SCOPE_COMPARISON.md).

Our current rules, for cross-reference: **C1** (inside a dungeon, the critical path may need only the dungeon's own item plus keys; reaching the dungeon can need other items), **C2** (other dungeon items only open optional content), **R1** loop not dead end, **R2** key choice, **R3** hide the critical path in a larger space, **R4** own item changes earlier rooms, **R5** introduce/develop/twist/conclude, **R6** one theme, **R7** hub and landmarks, **R8** height as a puzzle, **R9** distant actions change distant rooms, **R10** mastery off the critical path, **R11** boss as final exam, **R12** design for the own item, **R13** visible come-back-later hooks, **R14** pace in waves. Checklist: "at least two optional hooks".

---

## 1. Summary

**Why A Link to the Past's dungeons feel good to move through.** The sources agree on a few points:

1. **They are compact and self-contained.** Parish: ALTTP's dungeons are "challenging, yes; complex, definitely. But reasonable in size", and "fully self-contained. If you can reach a dungeon, you can complete it, because you'll find everything you need to triumph within." Later Zelda dungeons "simply became larger and more intricate... bloating up". [VG247]
2. **A guided path is dressed up as exploration.** In the Eastern Palace "there is only one path you can take", yet it "feels less linear" because of optional rooms, keys that "force you off the critical path", and a path that "crisscrosses over the entire dungeon". [Boss Keys ALTTP]
3. **Choice comes from keys, not from size.** From the Palace of Darkness on, the player holds "more than one key" and can pick between locked doors, which gives "the real sense that you're making decisions" and "fewer dead ends". [Boss Keys ALTTP]
4. **Surplus keys and optional rooms make a dungeon feel bigger and harder than it is.** Misery Mire has five keys but "you can actually solve the entire dungeon with just two"; optional rooms are "there to make the dungeon feel bigger and tougher than it truly is". [Boss Keys ALTTP]
5. **Backtracking is motivated.** In ALTTP the Big Key opens the chest holding the dungeon item, which gives "meaningful and motivated backtracking. You're excited to return to the chest." Link's Awakening moved that payoff onto the dungeon item, which reopens many earlier obstacles at once, "like it's a mini Metroidvania". [Boss Keys LA]
6. **The dungeon is a building.** Multi-floor drops (Tower of Hera, Dark Palace) make the player think about how the space fits together. [Boss Keys ALTTP; VG247]

**Why our D4–D6 drafts grew.** Nothing in the sources treats room count as the way to make a dungeon harder. Our drafts grew because our own rules and specs reward adding rooms:
- the step-up tables list **Rooms** and **Key chain depth** as difficulty measures;
- **R3** and **R13** plus the checklist's "at least two optional hooks" add optional rooms and checks;
- **R8** and **R9** were applied as "add a floor" and "add one more required distant switch per dungeon";
- the fixed D1–D3 skeleton is copied forward.

Small keys stayed at 3 after Bryce cut Dungeon 3 from 4 to 3, so every step-up had to come from somewhere else. See section 4.

---

## 2. Evidence: how big ALTTP's dungeons are, and how many keys they use

### 2.1 Small keys per dungeon (vanilla ALTTP)

From Zelda Wiki's Small Key page, which quotes the counts [ZeldaWiki Small Key]. The "chest keys" column is the count the ALttP Door Randomizer puts in each dungeon's small-key list; the rest are under pots or dropped by enemies [DoorRando Dungeons.py].

| ALTTP dungeon | Position | Small keys (all sources) | Of which in chests |
| --- | --- | --- | --- |
| Eastern Palace | Light World 1 | 2 | 0 |
| Desert Palace | Light World 2 | 4 | 1 |
| Tower of Hera | Light World 3 | 1 | 1 |
| Palace of Darkness | Dark World 1 | 6 | 6 |
| Swamp Palace | Dark World 2 | 6 | 1 |
| Skull Woods | Dark World 3 | 5 | 3 |
| Thieves' Town | Dark World 4 | 3 | 1 |
| Ice Palace | Dark World 5 | 6 | 2 |
| Misery Mire | Dark World 6 | 6 | 3 |
| Turtle Rock | Dark World 7 | 6 | 4 |
| Ganon's Tower | Final | 8 | 4 |

What this shows:
- **Key count does not climb steadily.** It jumps at the Dark World (1–4 keys, then mostly 5–6) and then stays flat at 6 for most of the late game.
- **Many ALTTP keys are hidden under pots or dropped by enemies,** not placed in chests. Our game puts every key in a chest check, so each key costs a chest and usually a room.

### 2.2 Size

A fan measurement on the Zelda Dungeon forums counted each dungeon in "large room" squares [ZD Forums]. These are approximate, and one large square can hold more than one of our one-screen rooms, so treat them as relative sizes only:

| Dungeon | Size (large squares) |
| --- | --- |
| Tower of Hera | 5 (6 with boss room) |
| Skull Woods | 7.5 |
| Eastern Palace | 8 |
| Desert Palace | 8.25 |
| Ice Palace | 8.5 |
| Thieves' Town | 9.25 |
| Palace of Darkness | 10 |
| Swamp Palace | 11.5 |
| Misery Mire | 13.5 |
| Turtle Rock | 18.5 |
| Ganon's Tower | 23.5 |

The poster notes that "the last three dungeons in the game are also the largest", but also that "Ice Palace certainly feels bigger, because of the many floors, but also because of the backtracking." Size and felt difficulty are related but not the same thing. Skull Woods is small yet is Dark World 3.

For comparison, our rooms are one screen each: D1 13, D2 18, D3 22, and the drafts D4 27, D5 31, D6 34.

### 2.3 Minimum keys versus available keys

- Misery Mire holds 6 small keys, but Brown says "you can actually solve the entire dungeon with just two if you know what you're doing" [Boss Keys ALTTP].
- The ALTTPR logic reflects this. In the open-source randomizer, Misery Mire's Compass and Big Key chests need 2 keys if the Big Key is in one of those two chests, otherwise 3 [ALTTPR MiseryMire.php]. The boss needs more.
- Link's Awakening's Key Cavern has "nine keys for eight locks", with a room of four locked doors and one key, where three doors lead to single rooms and the key comes back. Brown calls it "a fun way of making the dungeon look more complex than it really is" [Boss Keys LA].

So in the classics, **keys in the dungeon ≥ keys needed on the critical path**, and the surplus is what creates choice and the feeling of a bigger puzzle.

---

## 3. Principles, with candidate rules

Each principle gives a **candidate rule** phrased for LEVEL_DESIGN.md, and says how it relates to our current rules. Numbers in candidate rules are starting proposals for Bryce to tune, not findings.

### P1. Set a room budget per dungeon, and keep it roughly flat after the early dungeons

**Evidence.** ALTTP dungeons are praised as "reasonable in size" (section 1). Dormans, on Unexplored: "it's pretty boring to generate a sprawling dungeon... It's more interesting to have smaller dungeons that are more strongly themed" [RPS Unexplored]. Minit's designers: "a really dense game without any filler... every screen brings something new" [Game Developer Minit]. Blossom Tales, a close Zelda-like, is criticised because "some areas drag on... There are definitely a lot of switches to activate and doors to unlock as well and environments aren't always laid out as efficiently as they could be" [Nintendo Life Blossom Tales].

**Candidate rule (R15. Room budget).** Give each dungeon a room budget before layout starts. Proposed: D1 12–14, D2 15–18, D3 onward 16–22 rooms, counting all floors. A dungeon may exceed its budget only with a written reason in its spec. Later dungeons get harder inside the budget, not by growing it.

**Relation.** Conflicts with how the step-up tables in DUNGEON_2.md, DUNGEON_3.md and the D4–D6 drafts use "more rooms" as a difficulty measure. Limits R3, R8 and R13 (see P6, P8, P9).

### P2. Pace by meaningful beats, not by rooms ("rooms per minute")

**Evidence.** Brown on ALTTP's Desert Palace: it starts open, then "turns into a straightforward path to the boss. This gives a sort of ramping tension." The return to Hyrule Castle is a linear gauntlet that "fits the tone" [Boss Keys ALTTP]. R14 already asks for waves and a tightening run before the boss. Minit spaces content so each minute holds a decision [Game Developer Minit].

**Candidate rule (R16. Beat budget).** Describe each dungeon as a sequence of beats: a new gate, key, puzzle, fight, reveal or shortcut. Target roughly one beat per 1–2 rooms on the critical path. A room that adds no beat, no landmark and no optional reward is cut or merged. Keep the short tightening run before the Boss Door (R14).

**Relation.** Supports R14. Adds a check that catches padding rooms that R3 and R13 can encourage.

### P3. Keys are pacing and choice; keep keys proportional to the dungeon, and allow surplus keys

**Evidence.** "keys force you off the critical path... Nintendo can modulate difficulty by moving the key further away from the door." Holding several keys and choosing doors gives agency [Boss Keys ALTTP]. Brown sorts Zelda keys as: small keys "many keys, for many locks"; the nightmare key "one key for one lock"; the item "one key for many locks" [Boss Keys LA]. Surplus keys make a dungeon "feel bigger and tougher than it truly is" (section 2.3). In OoT, by contrast, "at no point... can you choose where to spend a small key", which Brown treats as a weakness [Boss Keys OoT].

**Candidate rule (R17. Key economy).**
- Small keys: 2 in D1, then 3–5. Keys may rise with the dungeon but never past 5 without Bryce's decision.
- Small-key locks on the critical path ≤ small keys in the dungeon.
- From D2 on, at least one point where the player holds 2 or more keys and can see 2 or more locked doors.
- Optional: one surplus key or one locked optional room is allowed, so a wrong-door spend costs a reward rather than progress. Under worst-case logic this must be checked (see P10).

**Relation.** Supports R2. Pushes back on the D3 decision's side effect: keys frozen at 3 while rooms grew, which lowered keys per room (D3 about 1 key per 7 rooms, D6 draft about 1 per 11).

### P4. Give the Boss Key a clear role, and make the trip back to it or to the item a payoff

**Evidence.** In ALTTP the Big Key opens the big chest with the dungeon item, and sometimes "one door... which would normally reveal the second half of the palace". From Link's Awakening on, it opens the boss door [Boss Keys LA]. Our game follows the later pattern: the Boss Key opens the Boss Door.

**Candidate rule (R18. Boss Key payoff).** The Boss Key sits where getting it opens a loop or one-way shortcut back toward the Boss Door, so carrying it back is short and shows the player the way. Do not add rooms just to lengthen the Boss Key trip.

**Relation.** Supports R1 and R14.

### P5. Build loops and shortcuts; don't extend the dungeon in a line

**Evidence.** Unexplored's cyclic generator builds each level on "a large circular loop", with two arcs between entrance and goal, and it is "easy to arrange for a one way door to cut down on player backtracking, a common trick used in hand authored dungeons" [Boris Unexplored]. Dormans separates the **mission** (task order) from the **space** (room layout): "A linear mission... can be mapped onto a non-linear spatial configuration" [Dormans 2010]. Brown: "making the decision to go back is the fun bit, actually schlepping back through the dungeon is often less enjoyable" [Boss Keys ALBW]. Tunic builds loops from one-way terrain locks such as dropped bridges and ladders [GCORES Tunic].

**Candidate rule (R19. Loop ratio).** Every wing that ends in a key, the Boss Key or a required switch returns to the hub by a loop or a one-way shortcut. Count loops in the room graph (edges − rooms + 1, ignoring one-way drops as edges that still close loops). Target at least 2 loops per dungeon, and no critical-path dead end longer than 2 rooms without a shortcut back.

**Relation.** Supports and sharpens R1, which asks for loops but sets no measure.

### P6. Let the dungeon's own item reopen earlier rooms, and do it with obstacles already seen

**Evidence.** Link's Awakening "opens up a second phase... using the dungeon's key item": obstacles are "littered" through the rooms, and once the item is found "the dungeon changes in an instant". Brown contrasts ALTTP, where the hookshot "you need to use... precisely twice, in the same room", with LA's Catfish's Maw, where it collects keys, reaches the boss and opens optional items [Boss Keys LA]. Parish describes ALTTP's Dark Palace the same way: hammer barriers "limit and redirect your movement until you can acquire that tool" [VG247].

**Candidate rule (R20. Item payoff spread).** Before the own item is found, the player must pass at least 3 visible obstacles that only the own item opens. After finding it, at least 2 of those must lie on routes the player returns through, and at least 1 must open an optional reward.

**Relation.** Supports and makes R4 measurable. Supports R5.

### P7. Anchor the dungeon with a hub and landmarks, and use the map and compass to support memory

**Evidence.** Dormans on the Forest Temple: "Its basic layout follows a hub-and-spoke layout that provides easy access to many parts of the temple" [Dormans 2010]. Brown: the central-room style "helps orientate the player and is especially useful in dungeons with puzzles that affect the whole dungeon" [Boss Keys Oracle]. Link's Awakening's compass "shows the location of treasure chests on your map and plays a chime when you enter a room containing a key", which cuts "the frustration of hunting down a lost key" [Boss Keys LA]. Aonuma put "teases and baits" in OoT dungeons, "such as showing the boss door near the beginning of the dungeon and then having players eventually loop back to that point" [Legendary Adventures, citing developer interviews].

**Candidate rule (R21. Hub and preview).** Each dungeon has one hub room connected to at least 3 wings. From the hub or a room next to it, the player can see at least one later goal (the Boss Door, the own-item chest, or a locked wing) before they can reach it. The Dungeon Map and Wayfinder stay optional pickups, and the Wayfinder marks unopened chests and the boss.

**Relation.** Supports R7. Adds the preview idea, which our D1–D3 skeleton already uses ("preview room").

### P8. Ramp difficulty through puzzle depth, enemy combinations and layered mechanics, not room count

**Evidence.** Parish: a trick from an early dungeon "will often appear, in a far more subtle manner, sometime later", so the player needs "cumulative experience" [VG247]. Aonuma: design starts from "what sort of gameplay do we want the player to engage with", then the theme, then "how a player might use a particular item" [Kotaku]. Minish Cap builds a motif across the game: splitting into two, then three, then four [Boss Keys Minish Cap]. Dormans describes the teaching sequence: learn, repeat, combine, then the boss tests it [Dormans 2010]. ALBW shows the opposite risk: dungeons that must work in any order give "a difficulty curve... pretty flat" [Boss Keys ALBW]. Ittle Dew 2 scaled bosses by how many dungeons were finished, not by which dungeon it was [Siliconera Ittle Dew 2].

**Candidate rule (R22. Step-up measures).** "Each dungeon a bit harder" is measured by: puzzle steps per gate, new enemy roles and mixed groups, hazards, mechanic combinations (own item plus a switch or hazard), and mini-boss and boss phases. Room count, key chain depth and the number of required switches are **not** step-up measures. Each step-up table lists these measures and shows rooms staying within budget (R15).

**Relation.** Replaces the "layout (more rooms, a longer key chain...)" wording in the D2 and D3 step-up notes. Supports R5 and R6.

### P9. Cap required distant switches, and make each one change the dungeon in a way the player can see

**Evidence.** Puzzle-box switches work because a switch "has an effect somewhere else in the dungeon", which forces a mental map [GMTK Puzzle Box]. But each required switch is another condition before the Boss Door, and in our drafts each added switch brought rooms with it (scope comparison flag 2).

**Candidate rule (R23. Switch cap).** At most 2 required dungeon-local switches per dungeon. A switch counts toward difficulty only if its effect is visible or audible from where the player stands, or changes a room the player has already seen. Extra switches beyond the cap must be optional.

**Relation.** Limits R9, which our drafts applied as "+1 required switch per dungeon" (0, 1, 2, 3, 4, 5 across D1–D6).

### P10. Keep worst-case key logic from inflating requirements, and design lock layouts that keep it cheap

**Evidence.**
- Our rule: "Reachability assumes worst-case small-key use" (D1–D3 specs). D3's key logic rule (Bryce, Dec 29) says checks behind Lock 2 or Lock 3 need the own item **and all 3 small keys**.
- The ALTTPR tracker separates a best case ("max") from a worst case ("min") per dungeon, and notes that dungeons "that have multiple options for key use are the most complicated" [Tracker logic notes].
- The Door Randomizer offers key-logic levels: "Partial Protection: Assumes you always have full inventory and worse case usage"; "Strict... Small keys door require all small keys"; "Dangerous: Assumes you never use keys out of logic" [DoorRando README].
- ALTTP itself often needs fewer keys than it holds (section 2.3), and its logic uses conditional counts.

The scope comparison found worst-case logic "constrains placement, not size" in the D4–D6 drafts. That holds for rooms. The cost shows up in **logic and routing**: with all locks reachable at once, every check behind a lock needs every key, so keys found late or outside the dungeon gate large parts of it. Surplus keys and optional locked rooms (P3) make this worse unless the logic tracks them.

**Candidate rule (R24. Key-logic cost).** Before adding a small-key lock or a surplus key, write down the worst-case key count each affected check will need. Prefer layouts where locks are reached in stages, so a check behind the first lock needs fewer keys. Any optional locked room must give its key back or hold a spare key, so it cannot eat a key the critical path needs. Keep the worst-case guarantee (no soft-locks, I8).

**Relation.** Supports I8 and the D3 key logic rule. Adds a cost check that the current rules lack.

### P11. Control check density: optional rooms don't each need a check

**Evidence.** "Every item check is shuffleable by default" (CORRUPTION_MECHANICS.md, Bryce, Dec 27). So every optional chest is a full check with its own logic. Checks grew 10 → 15 → 17 → 22 → 27 → 30 across D1–D6. In ALTTP, optional rooms often hold rupees or the map [Boss Keys ALTTP]. ALBW's optional rooms work because "You never know if a puzzle will lead to a key, or just some rupees", and rupees matter there [Boss Keys ALBW].

**Candidate rule (R25. Check budget).** Set a check budget per dungeon, proposed at about 0.7–0.9 checks per room. An optional room may hold a non-check reward (currency, hearts, refill) instead of a check. Checks are added for a reason (a hook, a key, a reward for mastery), not one per room.

**Relation.** Limits the side effect of "every check shuffleable" combined with R3 and R13. Does not change the shuffle decision.

### P12. Cap optional hooks and optional rooms; make them share rooms

**Evidence.** Optional rooms help a guided path "feel less linear" [Boss Keys ALTTP], so some are good. But our drafts added hooks as the item set grew (3 → 4 → 4 → 5 → 6 → 7), and most added rooms after D3 were optional side or hook rooms (scope comparison flags 4 and 5). Tunic hides optional paths behind knowledge and terrain, often without new rooms [GCORES Tunic].

**Candidate rule (R26. Optional budget).** Each dungeon has 2–4 C2 hooks, not one per other item. Hooks sit in rooms that already exist (an alcove, a side door, a ledge in a critical-path room) unless the hook needs its own puzzle. Optional rooms are at most about one third of the dungeon's rooms.

**Relation.** Supports R10 and R13, but caps them. Changes the checklist only by keeping "at least two"; adds an upper bound.

### P13. Use floors to add puzzle depth, not rooms

**Evidence.** Tower of Hera's drop puzzle "will get you to think about these dungeons as actual 3D spaces"; Brown wished "there aren't more dungeons that really make you think about how they're put together" [Boss Keys ALTTP]. Eagle's Tower uses floors and one-way paths so "you need to understand the space and make deliberate choices" [Boss Keys LA].

**Candidate rule (R27. Floor budget).** A second or third floor is allowed when it creates a drop, ledge or cross-floor puzzle. Rooms on extra floors count toward the room budget (R15). An extra floor is not added just to hold a required switch or an optional check.

**Relation.** Limits R8 as applied in the drafts, where D4–D6 added a lower floor holding a required switch (scope comparison flag 3).

### P14. Vary the skeleton between dungeons

**Evidence.** Brown sorts Zelda dungeons into lock-and-key, puzzle box and gauntlet, and says "the best games have a real mix of dungeons" [Boss Keys ALBW; GMTK Puzzle Box]. ALTTP mixes styles: Eastern Palace is guided, Palace of Darkness is open with key choice, Desert Palace starts open and ends as a gauntlet, Skull Woods spans overground and underground [Boss Keys ALTTP]. Our D4–D6 drafts repeat one skeleton of about 20 rooms (scope comparison flag 9).

**Candidate rule (R28. Skeleton variety).** No two consecutive dungeons share the same skeleton. Vary which comes first (own item, keys, switches), where the hub sits, and whether the dungeon is mostly lock-and-key, switch-driven or a gauntlet. Keep C1 and C2.

**Relation.** New. Supports R6.

### P15. Keep each dungeon finishable with what it gives you, once entered

**Evidence.** Parish: ALTTP dungeons are "fully self-contained. If you can reach a dungeon, you can complete it" [VG247]. ALBW moved items outside dungeons, and Brown argues this "harmed the dungeons themselves", because the item-and-lock puzzle inside mostly disappeared [Boss Keys ALBW].

**Candidate rule.** No new rule needed. This matches C1 as Bryce restated it on Dec 30: inside a dungeon, only its own item plus keys; reaching the dungeon can need other items.

**Relation.** Supports C1 and R12.

---

## 4. Which of our current rules most likely cause the scope creep

Ranked by how directly each one added rooms, checks or chain steps in the D4–D6 drafts.

1. **The step-up convention, "Each dungeon should be a bit harder than the one before", as written in the D2 and D3 specs.** The D2 note says the step up comes from "the layout (more rooms, a longer key chain...)", and D3 repeats "more rooms, a longer key chain, two distant switches instead of one". Once room count and chain depth are listed as difficulty measures, each later dungeon has to beat the last on them. This is the main driver. See P1 and P8.
2. **Small keys capped at 3 from D3 on** (Bryce cut D3 from 4 to 3, Dec 29). With keys fixed, the step-up had to come from rooms, switches and checks. In ALTTP, key count and key choice carry much of the later difficulty, and surplus keys add felt complexity without rooms. See P3.
3. **R9, distant switches, applied as "+1 required switch per dungeon".** Required switches went 0 → 5, and each new switch needed a place to stand, sometimes on a new floor. Key chain depth went from 10 (D3) to 13 (D6). See P9.
4. **R3, "hide the critical path in a larger space", with no upper bound.** It asks for optional rooms and detours, and nothing says when there are enough. See P1 and P12.
5. **R13 plus the checklist's "at least two optional hooks", with C2 hooks growing with the item set.** Hooks went up to 7. Most shared rooms, so they added checks more than rooms, but one hook room was added in D6. See P12.
6. **R8, height as a puzzle, applied as "add a floor".** D4–D6 added a lower floor of 4 rooms each, and in D4–D6 it holds a required switch. See P13.
7. **"Every item check is shuffleable by default".** It adds no rooms, but it turns every optional chest into a check with logic, so checks grow with optional rooms. See P11.
8. **The fixed skeleton copied from D1–D3** (about 20 rooms by D3). It sets a high base before any growth. See P14.

**Not causes, on the evidence:**
- **Worst-case key logic** constrains where keys and checks go, not how many rooms there are (scope comparison flag 7). Its cost is in logic requirements and routing (P10).
- **The C1 change** leaves the D4–D6 critical paths unchanged (scope comparison flag 8).
- **C1 and C2 themselves** don't require extra rooms. C2 only requires that other items stay optional.

---

## 5. Top 10 principles (short list)

| # | Principle | Candidate rule | Relation to current rules |
| --- | --- | --- | --- |
| 1 | Room budget, flat after the early dungeons | R15: budget per dungeon, e.g. 16–22 rooms from D3 on, all floors | Limits R3, R8, R13; conflicts with step-up tables |
| 2 | Step-up by puzzle depth, enemies, hazards, layering | R22: rooms, chain depth and switch count are not step-up measures | Replaces "more rooms, a longer key chain" wording; supports R5, R6 |
| 3 | Keys give pacing and choice; allow surplus | R17: 3–5 keys from D2, locks ≤ keys, a 2-key/2-door choice point | Supports R2 |
| 4 | Loops and shortcuts over linear extension | R19: loop or shortcut back from every wing; ≥ 2 loops | Sharpens R1 |
| 5 | Own item reopens several earlier obstacles | R20: ≥ 3 seen obstacles before the item, ≥ 2 on return routes | Makes R4 measurable |
| 6 | Hub, landmarks, preview of later goals | R21: hub with ≥ 3 wings, one later goal visible early | Supports R7 |
| 7 | Cap required distant switches | R23: ≤ 2 required switches, each with a visible effect | Limits R9 |
| 8 | Cap optional rooms and hooks | R26: 2–4 C2 hooks, shared rooms, optional rooms ≤ ~1/3 | Caps R13 and checklist hooks; supports R10 |
| 9 | Check budget | R25: ~0.7–0.9 checks per room; non-check rewards allowed | Limits side effect of "every check shuffleable" |
| 10 | Count the worst-case key-logic cost | R24: record key counts per check; staged locks; optional locks return their key | Supports I8 and D3 key logic rule |

Also proposed: R16 beat budget (supports R14), R18 Boss Key payoff (supports R1, R14), R27 floor budget (limits R8), R28 skeleton variety (supports R6).

---

## 6. Sources

Boss Keys and GMTK (Mark Brown), from video captions:
- A Link to the Past's dungeon design: https://www.youtube.com/watch?v=ouO1R6vFDBo
- Link's Awakening's dungeon design: https://www.youtube.com/watch?v=AezAN2RcO8Y
- Oracle of Ages and Seasons' dungeon design: https://www.youtube.com/watch?v=fqKGl6exyyY
- Ocarina of Time's dungeon design: https://www.youtube.com/watch?v=6LO8Z1DkDqc
- A Link Between Worlds' dungeon design: https://www.youtube.com/watch?v=E7sm-0nGV34
- The Minish Cap's dungeon design: https://www.youtube.com/watch?v=KEVJXqV7XMc
- How puzzle box dungeons work: https://www.youtube.com/watch?v=pwHqY_4nsJ4
- How my Boss Key dungeon graphs work: https://www.patreon.com/GameMakersToolkit/posts/how-my-boss-key-13801754

Developers and interviews:
- Kotaku, "How a Zelda Dungeon is Made" (Aonuma, 2015): https://kotaku.com/how-a-zelda-dungeon-is-made-1686291960
- Legendary Adventures podcast, "How Zelda Dungeons Are Made" (covers the Kotaku interview and Aonuma's OoT design notes): https://www.youtube.com/watch?v=ethof83TJYY
- GlitterBerri, Miyamoto 1991 development interview for ALTTP (mostly controls and goals; little on dungeon layout): https://glitterberri.com/a-link-to-the-past/development-interview/

Analysis and generation:
- VG247 / Jeremy Parish, "Why A Link to the Past's Dungeons Were Perfect": https://www.vg247.com/a-link-to-the-past-deep-dive-part-4-why-a-link-to-the-pasts-dungeons-were-perfect
- Boris the Brave, "Lock and Key Dungeons": https://www.boristhebrave.com/2021/02/27/lock-and-key-dungeons
- Boris the Brave, "Dungeon Generation in Unexplored": https://www.boristhebrave.com/2021/04/10/dungeon-generation-in-unexplored/
- Rock Paper Shotgun, "How Unexplored generates great roguelike dungeons": https://www.rockpapershotgun.com/how-unexplored-generates-great-roguelike-dungeons
- Game Developer, "Unexplored's Secret: Cyclic Dungeon Generation": https://www.gamedeveloper.com/design/unexplored-s-secret-cyclic-dungeon-generation-
- Joris Dormans, "Adventures in Level Design: Generating Missions and Spaces" (2010): https://www.pcgworkshop.com/archive/dormans2010adventures.pdf

Data:
- Zelda Wiki, Small Key (ALTTP counts): https://zeldawiki.wiki/wiki/Small_Key
- Zelda Dungeon forums, "A Link to the Past Dungeons by Size!": https://www.zeldadungeon.net/forum/threads/dungeons-by-size.76454/
- ALttP Door Randomizer source, Dungeons.py (chest key lists) and README (key logic levels): https://github.com/aerinon/ALttPDoorRandomizer
- ALTTPR source, Misery Mire logic: https://github.com/sporchia/alttp_vt_randomizer
- ALTTPR Tracker, logic notes: https://raw.githubusercontent.com/ItsSupercar/alttpr-Tracker/master/logic_readme.txt
- ALTTPR Tracker, Key Drop Logic: https://github-wiki-see.page/m/hutchch/ALTTPR-Tracker/wiki/Key-Drop-Logic

Contemporary Zelda-likes:
- GCORES, Tunic flow and lock design (Chinese): https://www.gcores.com/articles/203236
- Rock Paper Shotgun, Tunic interview with Andrew Shouldice: https://www.rockpapershotgun.com/how-tunic-was-born-from-a-lifelong-obsession-with-zelda-secrets-and-hidden-object-games
- Game Developer, "In It To Minit": https://www.gamedeveloper.com/design/in-it-to-i-minit-i-designing-a-world-of-one-minute-adventures
- Nintendo Life, Blossom Tales review: https://www.nintendolife.com/reviews/switch-eshop/blossom_tales_the_sleeping_king
- Siliconera, Ittle Dew 2 developer interview: https://www.siliconera.com/ittle-dew-2-developer-talks-complex-dungeon-system/

**Gaps.**
- I found no developer interview where Miyamoto or Aonuma discusses ALTTP dungeon layout in detail. The Miyamoto interview covers controls and goals.
- I found little randomizer-community writing specifically on why some dungeons feel bad in rando. The randomizer points above come from logic code, tracker notes and option docs.
- The ALTTP size figures are a fan measurement in "large squares", not one-screen room counts.
- Zelda 1 is excluded as a reference, per Bryce.
