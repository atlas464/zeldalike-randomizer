# Dungeon Design Rules

> **Authoritative dungeon design rulebook (Dec 30, 2026).** Read before designing, rebuilding, or reviewing any dungeon. Rule IDs `DR1`–`DR16` are stable; cite them in specs and reviews. Hard constraints `C1` and `C2` carry over unchanged from [LEVEL_DESIGN.md](LEVEL_DESIGN.md). This rulebook supersedes `R3`, `R8`, `R9`, and `R13`, the open-ended "at least two optional hooks" checklist item, and the "more rooms, a longer key chain" step-up wording used in earlier specs.
>
> **Placeholder:** all item names referenced in examples or appendices are placeholders pending Bryce's item decisions. Dungeons 3–10 have no names yet (deferred by Bryce, Dec 27, 2026).

---

## 1. Standing Decisions (Do Not Override)

These decisions by Bryce remain in force across every dungeon:

- **C1 (Own item only inside the dungeon, updated Dec 30, 2026):** Inside a dungeon, the critical path may require only that dungeon's own item, plus dungeon-local keys and switches. Entering or reaching the dungeon can require other items, as logic decides.
- **C2 (Other dungeon items are optional only, updated Dec 30, 2026):** Items from other dungeons may open only optional content inside another dungeon (never the boss route). Overworld items are exempt from C2 for now, though C1 still holds inside every dungeon.
- **Shuffleable by default (Dec 27, 2026):** Every item check is shuffleable by default unless Bryce explicitly names an exception.
- **Worst-case small-key logic (Dec 27, 2026):** Reachability assumes the player may spend small keys on any reachable locked door in any order (no soft-locks, `I8`). A check pool's required-logic column lists each check's direct gate.
- **Each dungeon a bit harder than the previous one:** Kept as a campaign goal, but redefined under `DR14` so room count, key-chain depth, and required switch count are **never** the difficulty measure.
- **Enemy damage (Dec 27, 2026):** All regular enemies deal 1 damage for now; damage tuning comes later.
- **No room randomizer for now:** Item placement is randomized; room connections stay hand-authored.

---

## 2. Room-Unit Conversion (ALTTP Supertiles vs. Our Rooms)

Comparing raw room counts across games can mislead unless the room unit is normalized:

- **Our rooms** are fixed **one-screen viewports (320×180 px)** (`LEVEL_DESIGN.md`).
- **A Link to the Past (ALTTP)** uses **supertiles** (512×512 px, 32×32 tiles = up to 2×2 SNES screens of scrolling area). Multiplying supertiles by 4 overcounts playable space because many supertiles are partly void, narrow corridors, split ledges, or single-screen boss arenas. Across ALTTP's 13 dungeons, the ratio of named wiki sub-areas per supertile has a median of **2.50** (range 1.38–3.23; see [research/alttp/ALTTP_DUNGEONS.csv](research/alttp/ALTTP_DUNGEONS.csv)).
- **Link's Awakening / Oracle of Seasons / Oracle of Ages** use fixed one-screen rooms (Game Boy 160×128 playfield) and run **18–32 rooms** per dungeon for **11–18 checks**. Because our 320×180 widescreen room holds ~1.5–1.8× the playable area of a Game Boy screen, each of our rooms does slightly more work than a Game Boy screen and about **1/1.5 to 1/2** of an active ALTTP supertile.
- **Working conversion:** **1 ALTTP supertile ≈ 1.5–2.0 of our one-screen rooms.**
  - ALTTP Light World (6–12 supertiles: Tower of Hera 6, Desert Palace 10, Eastern Palace 12) ≈ **10–20** of our rooms.
  - ALTTP Dark World core (9–18 supertiles: Skull Woods 9, Thieves' Town 12, Swamp Palace 13, Palace of Darkness 14, Turtle Rock 17, Misery Mire 18) ≈ **15–26** of our rooms (Ice Palace's 21 supertiles are mostly small stacked drop rooms).
  - ALTTP Ganon's Tower (26 supertiles) ≈ **30–36** of our rooms — a finale outlier, not a mid-game target.
- **Why D4–D6 failed:** Our paused D4–D6 drafts reached **27, 31, and 34 rooms** with **30 checks** and only **3 small keys** by Dungeon 6 — larger than ALTTP's core Dark World dungeons and marching into *CrossCode*'s 42–44 room burnout zone while starving key density (1 key per 11.3 rooms).

---

## 3. Rules (`DR1`–`DR16`)

Each rule gives an imperative statement, a one-line rationale with research evidence, and a concrete check a designer runs before calling a layout done.

### Scope & Budgets

#### **DR1. Room budget & growth cap**
Assign every dungeon a room budget in one-screen rooms before layout starts: **D1: 12–14, D2: 14–17, D3–D5: 16–20, D6–D9: 18–22, D10 (finale): 22–26**, counting all floors. Room count stays roughly flat after early dungeons and must never exceed **22 rooms** in D3–D9 (or **26** in D10) without Bryce's written exception.
- *Rationale:* ALTTP's median is 13 supertiles (range 6–26) and rooms shrink in 6 of 12 steps (Tower of Hera is 6 rooms yet hardest in Light World); *CrossCode*'s 42–44 room temples caused widespread burnout and were cut to 21–25 rooms in later temples.
- *Check:* Count every room scene across all floors (entrance through boss). Total ≤ tier max; if above, cut or merge rooms that add no distinct beat.

#### **DR2. Check budget & density**
Keep shuffleable checks (excluding the boss reward) within **9–12 (D1), 11–14 (D2), 12–16 (D3–D5), 14–18 (D6–D9), and 16–22 (D10)**, targeting **0.65–0.90 checks per room** so checks do not scale 1:1 with room count.
- *Rationale:* *Oracle of Seasons* holds 11–15 checks across all 8 dungeons, *Oracle of Ages* holds 12–17, ALTTP plateaus at 11–16 across Palace of Darkness through Turtle Rock, and *Link's Awakening*'s Eagle's Tower has only 16 checks; our D6 draft bloated to 30 checks.
- *Check:* Count all shuffleable checks in the spec's check pool (excluding boss reward). Verify count is inside tier range and `checks / rooms` is between 0.65 and 0.90.

#### **DR3. Floor budget & true verticality** *(supersedes R8)*
Limit floors to **1–2 floors in D1–D3** and **2–4 floors in D4–D10** (all extra-floor rooms count toward `DR1`). Add a floor only when floors physically interact—drop-through holes landing on specific lower ledges, bombed skylights lighting lower switches, stacked central shafts, or cross-floor puzzles—never as a disconnected annex just to hold a switch or chest.
- *Rationale:* ALTTP's Tower of Hera (6F in 6 supertiles), ALBW's Ice Ruins (6F central shaft), and LA's Eagle's Tower (4F collapse) make floors talk to each other; our D4–D6 drafts bolted on 4-room lower annexes merely to hold extra switches.
- *Check:* For every floor beyond 1F, list at least one cross-floor physical interaction (drop, skylight, shaft, or state change affecting another floor). Confirm all rooms across all floors fit inside `DR1`.

### Keys & Locks

#### **DR4. Key economy & real key-routing choices** *(sharpens R2)*
Flex small-key counts to fit each dungeon's shape: **2 in D1, 2–4 in D2–D5, 3–5 in D6–D9, 4–6 in D10** (rare 1-key macro-puzzle dungeons like ALBW's Thieves' Hideout are allowed in D2–D9). Target **0.18–0.30 small keys per room** (roughly 1 key per 3.5–5.5 rooms). From D2 onward, every dungeon with ≥2 small keys must include at least one genuine choice point where the player can hold ≥2 keys (or see ≥2 locked doors simultaneously) and choose which to open first. Optional surplus keys (`total keys > critical-path locks`) are permitted when verified under `DR15`.
- *Rationale:* ALTTP averages 0.33 keys/supertile (Dark World plateaus at 5–6 keys) and ALBW varies 1–5 keys per dungeon; freezing our D4–D6 drafts at 3 keys across 34 rooms dropped density to 0.09 keys/room and eliminated routing tension.
- *Check:* Compute `small_keys / rooms` (target 0.18–0.30, or document a 1-key macro-puzzle exception). Mark the exact room/state where a player can choose between ≥2 locked doors.

#### **DR5. Boss Key role & return payoff**
The Boss Key does not have to open a Boss Door in every dungeon; it may guard **the big chest** (holding the dungeon's own item or a major progression item), **an interior mid-dungeon gate**, or **the Boss Door** (or both a chest and a gate, as in ALTTP). Wherever the Boss Key sits, acquiring it must unlock a loop or one-way shortcut back toward its lock so carrying it back is short and exciting.
- *Rationale:* In ALTTP, Swamp Palace and Skull Woods have no Boss Door—the Big Key opens the big chest—and Eastern Palace uses it for both the big chest and a gate, creating motivated backtracking instead of a long walk back.
- *Check:* State the Boss Key's lock target in the spec header and trace the return path from Boss Key pickup to its lock; the return must be ≤3 rooms via a loop or shortcut.

### Space, Navigation & Macro-Gimmicks

#### **DR6. Central hub, focal landmark & goal preview** *(sharpens R7)*
Anchor every dungeon (except an intentional compact linear gauntlet/tower) with one readable **hub room** connected to **≥3 wings** and bearing an unmistakable visual landmark. From the hub or an adjacent room, the player must be able to see at least one later goal (Boss Door, big chest, or locked wing) before they can reach it. Dungeon Map and Wayfinder remain optional pickups, and the Wayfinder marks unopened chests and the boss.
- *Rationale:* ALTTP's Palace of Darkness (hub crossed 3×), Swamp Palace, and Misery Mire orient players around a central anchor, while *Oracle of Ages*' Jabu-Jabu's Belly is widely hated specifically for lacking a central hub.
- *Check:* Verify the hub has ≥3 distinct exits, a named visual landmark, and a visible preview of at least one later goal reachable from the entrance/hub within 2 rooms.

#### **DR7. Loops, shortcuts & one-way drops** *(sharpens R1)*
Every wing ending in a key, Boss Key, own item, or required switch must return to the hub or critical path via a **loop, one-way drop, unlockable shortcut, or persistent warp**—never a dead-end backtrack longer than **2 rooms**. Include at least **2 loops** in the room graph (`edges - rooms + 1 ≥ 2`, counting one-way drops as closing edges) plus at least **1 mid-dungeon shortcut or entrance warp** back to the hub/entrance.
- *Rationale:* ALTTP's Tower of Hera, Ice Palace, and Swamp Palace use one-way drops to create loops without adding rooms, and *Tunic*/*Unexplored* rely on cyclic loops; our D4–D6 drafts had only 1 one-way drop across 34 rooms.
- *Check:* Compute `edges - rooms + 1` (must be ≥2). Trace every key/item/switch wing: no return walk exceeds 2 repeated rooms without a shortcut, drop, or warp.

#### **DR8. Signature macro-gimmick & puzzle layering** *(strengthens R5, R6, R14)*
Give every dungeon **one dungeon-wide macro-gimmick** that physically transforms or reshapes the space (e.g., flooding/draining channels, collapsing a floor, rotating a hub, bombing skylights to light lower rooms, shifting time/temperature state)—never just cosmetic theming plus item-colored doors. Layer **4–6 distinct local puzzle types** across the dungeon following the introduce → develop → twist → conclude arc, targeting **~1 meaningful beat per 1–2 critical-path rooms** and cutting filler rooms that hold no beat, landmark, or reward.
- *Rationale:* Beloved dungeons are remembered for whole-dungeon toys—LA's Eagle's Tower (4F collapse), OoA's Mermaid's Cave (Past/Present), ALBW's Dark Palace (skylights), ALTTP's Swamp Palace (flooding)—and ALTTP averages 5–7 puzzle types per dungeon.
- *Check:* State the macro-gimmick in one sentence in the spec ("Changing X physically alters rooms Y and Z"). List ≥4 distinct local puzzle types and confirm no 2 consecutive critical-path rooms are empty connectors.

### Items, Combat & Switches

#### **DR9. Varied item timing & obstacle reopening** *(sharpens R4, R12)*
Vary when the dungeon's own item is acquired across dungeons instead of always locking it behind Lock 1 + mini-boss: use **early (~15–30% in, sphere 0/1 inside the dungeon)**, **mid (~45–60%)**, or **late-mid (~65–75%)** placements via puzzle chests, macro-state reveals, or mini-bosses. Before finding the own item, the player must pass **≥3 visible obstacles** only that item solves (≥2 in early-item dungeons). After finding it, **≥2 of those obstacles** must sit on routes the player returns through (reopening the hub or earlier wings), and **≥1** must open an optional reward.
- *Rationale:* ALTTP's own-item timing spans ~50% (Bow) to ~80% (Moon Pearl/Titan's Mitt), LA's Catfish's Maw uses the item to reopen earlier rooms "like a mini Metroidvania", and ALBW gives items early so most rooms test creative item uses.
- *Check:* Record item timing (% of critical path) and confirm it differs from the previous dungeon's timing/source. List the ≥3 pre-item obstacles (≥2 if early) and verify ≥2 lie on return routes and ≥1 guards an optional reward.

#### **DR10. Mini-bosses & bosses as mechanical tests** *(extends R11)*
Where item timing allows (especially early- and mid-item dungeons), place the **mini-boss after the dungeon's own item**—or as a recurring multi-room encounter—so the mini-boss tests the dungeon's own item or macro-gimmick instead of always being a sword-only arena fight. The **boss** remains the final exam requiring the dungeon's own item and the skills taught in the rooms (`R11`).
- *Rationale:* LA's Catfish's Maw (4-room Master Stalfos chase) and Minish Cap's Palace of Winds (aerial Gyorg Pair) make encounters memorable; placing all of our D1–D6 mini-bosses before the item in `(0,2)` forced every mini-boss to be sword-only.
- *Check:* In every dungeon where the own item is acquired before the final third, confirm the mini-boss either uses/tests the own item or interacts with the dungeon's macro-gimmick (or note why a pre-item mini-boss fits that dungeon's skeleton).

#### **DR11. Distant switch cap & local puzzle switches** *(supersedes R9)*
Cap required dungeon-local **distant switches at 0–2 per dungeon** (0–1 in D1–D3, max 2 in D4–D10). Prefer **local in-room puzzle switches** (crystal switches, pressure plates, star tiles, floor levers) over distant gate counters. Every required distant switch must visibly or audibly alter a room the player can see or has already visited. Any switch beyond 2 must be optional.
- *Rationale:* ALTTP builds puzzle depth from local room switches rather than escalating distant counters; *Death's Door* drew criticism for repetitive "4 branches, 4 switches" padding, and our D1–D6 drafts stacked 0→1→2→3→4→5 required switches.
- *Check:* Count required distant switches on the critical path (must be ≤2; ≤1 in D1–D3). For each one, name the already-seen room it visibly transforms.

### Optional Content, Variety & Difficulty

#### **DR12. Optional room cap, C2 hook cap & non-check rewards** *(supersedes R3, R13)*
Cap **optional rooms at ≤1/3 of total rooms** (roughly 2–6 rooms) so critical paths stay dense. Cap **C2 come-back-later hooks at 2–3 per dungeon** (replacing the open-ended "at least two" checklist item) and place them inside **existing hub or critical-path rooms** whenever possible so hooks do not spawn extra rooms. **Non-check rewards** (consumables, currency caches, healing springs, shortcut unlocks) are permitted in optional spots that do not need a shuffleable check *(pending Bryce's confirmation in Decisions for Bryce #1)*.
- *Rationale:* ALTTP's critical paths cover ~80–100% of rooms (Eastern 11/12, Hera 6/6, Skull Woods 8/9) and optional spots often hold supplies (Swamp 4/16, Ganon's Tower 19/31); our D4–D6 drafts ballooned to 5–7 C2 hooks and 30 checks.
- *Check:* Verify `optional_rooms / total_rooms ≤ 0.34` and `C2_hooks` is 2–3 (at least half in existing rooms). Confirm total shuffleable checks stay within `DR2`.

#### **DR13. Skeleton variety (no consecutive repeats)**
No two consecutive dungeons may share the same topological skeleton. Across D1–D10, rotate structural archetypes: **guided hub-and-spoke**, **open multi-key hub**, **vertical tower / drop-shaft**, **macro-state puzzle box** (water/light/era), **multi-entrance overworld-linked dungeon** (like ALTTP's Skull Woods or Desert Palace), and **compact gauntlet**. Explicitly forbid reusing the pre-rewrite D1–D6 template (`Guard Room → Lock 1 → (0,2) Mini-boss → Safe-Intro → Split Court`).
- *Rationale:* ALBW jumps from 13F Tower of Hera to 1-key Thieves' Hideout to 3F Dark Palace, and ALTTP mixes Eastern, PoD, Hera, Skull Woods, and Castle Tower; repeating one 15-beat template across D1–D6 made all six feel identical.
- *Check:* Name the dungeon's archetype and confirm it differs from the previous dungeon in at least 3 of: hub shape, item timing, Boss Key role, floor topology, and key-lock structure.

#### **DR14. Difficulty ramp levers (what grows vs. what stays flat)** *(supersedes D2/D3 step-up wording)*
"Each dungeon a bit harder than the previous one" is delivered **only** through:
- **What grows:** puzzle steps per gate, mechanic layering (own item + local switch + hazard + enemy), new enemy roles and mixed pairs/trios (keeping 0–3 regulars/room and 1 damage for now), room hazards, tighter tells/speed/HP (per [ENEMY_DESIGN.md](ENEMY_DESIGN.md)), and multi-phase mini-boss/boss complexity.
- **What stays flat (NOT difficulty measures):** room count (capped by `DR1`), key-chain depth, required distant switch count (capped at 0–2 by `DR11`), and C2 hook count (capped at 2–3 by `DR12`).
- *Rationale:* ALTTP's Light World shrinks 12→10→6 supertiles while getting harder (Hera is hardest), and *Oracle of Seasons* holds 11–15 checks flat across 8 dungeons while escalating mechanics and enemy mixes.
- *Check:* Every dungeon spec's step-up table must list the growing levers above and explicitly verify that room count, required switches, and C2 hooks stay within budget.

### Randomizer Concerns

#### **DR15. Worst-case key logic cost & staged locks**
Keep Bryce's worst-case small-key reachability guarantee (`I8`, no soft-locks). Before adding any small-key lock or surplus key, quantify its **worst-case logic cost** in the spec's check table (how many checks jump to requiring all `N` small keys). The D3 approach (checks behind simultaneous locks require own item + all `N` keys) remains a valid option, but prefer **staged locks** (e.g., Lock 1 gates a wing containing Locks 2–3, or a lock sits behind the own item) so early checks need fewer keys. Any optional locked room must either return a key or be paired with a surplus key tracked in logic so it cannot strand the critical path.
- *Rationale:* ALTTP's Misery Mire uses conditional 2–3 key logic despite holding 6 keys, and ALTTPR Door Randomizer separates Strict from staged protection; quantifying cost prevents key count from being artificially frozen at 3 out of logic fear.
- *Check:* In the check table, list each check's worst-case key requirement and report the fraction of checks requiring all `N` keys. Verify no optional lock can consume a critical-path key.

#### **DR16. Randomizer dip-friendliness & go-mode tax limit**
Every dungeon must play well when dipped into 2–3 times under global shuffle:
- **Quick dips:** at least **3–5 checks** reachable within **2–3 rooms** of the entrance/hub (without needing the Boss Key or distant switches).
- **Go-mode tax limit:** once the player holds the required items and keys, the direct run from entrance to Boss Room (or via opened shortcuts) must be **≤8 rooms** (**≤10** in D10)—never a 12-step switch gauntlet.
- **Persistence:** unlocked doors, activated switches, opened shortcuts, and macro-state changes persist across re-entries.
- *Rationale:* Randomizer communities (LADXR, Oracles, ALBW) praise front-loaded hubs (ALBW Swamp Palace, LA Catfish's Maw) and dread deep linear switch-gauntlets as "go-mode taxes"; Eagle's Tower's ball-reset friction shows why persistence matters.
- *Check:* Count checks within 2–3 rooms of entrance/hub (≥3). Trace the post-shortcut go-mode run from entrance to Boss Room (≤8 rooms; ≤10 in D10). Confirm all doors, switches, shortcuts, and macro-states save persistently.

---

## 4. Per-Dungeon Budget Table (D1–D10, Proposed Ranges)

All counts are **proposed ranges** in our one-screen rooms (320×180). Checks exclude the boss reward. Item names remain placeholders; Dungeons 3–10 remain unnamed.

| Dungeon | Tier | Rooms (all floors) | Floors | Small Keys | Shuffleable Checks (+ boss) | Required Distant Switches | C2 Hooks | Suggested Archetype / Skeleton Variety |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **D1** | Intro | 12–14 | 1 | 2 | 9–12 | 0 | 2 | Guided hub-and-spoke; early-mid item |
| **D2** | Early | 14–17 | 1–2 | 2–3 | 11–14 | 0–1 | 2–3 | Vertical canopy / ledge drops; mid item |
| **D3** | Early-Mid | 16–20 | 1–2 | 3–4 | 12–16 | 1 | 2–3 | Open multi-key hub; early item + item-testing mini-boss |
| **D4** | Mid | 16–20 | 2 | 3–4 | 12–16 | 1–2 | 2–3 | Macro-state puzzle box (e.g., flood/drain); Boss Key → big chest |
| **D5** | Mid | 16–20 | 2–3 | 2–4 | 13–16 | 1–2 | 2–3 | Multi-entrance overworld-linked (Skull Woods / Desert Palace style) |
| **D6** | Mid-Late | 18–22 | 2–3 | 3–5 | 14–18 | 1–2 | 2–3 | Vertical drop-shaft / skylight puzzle (Hera / ALBW Dark Palace style) |
| **D7** | Late | 18–22 | 2–3 | 1–3 | 14–18 | 1–2 | 2–3 | Low-key macro-puzzle heist or rotating-hub puzzle box |
| **D8** | Late | 18–22 | 2–4 | 4–5 | 14–18 | 1–2 | 2–3 | Multi-floor interconnected hub with surplus key & real routing choice |
| **D9** | Late | 18–22 | 2–3 | 3–5 | 15–18 | 1–2 | 2–3 | Era/state-split dungeon (Mermaid's Cave style) or tight combat-puzzle gauntlet |
| **D10** | Finale | 22–26 | 2–4 | 4–6 | 16–22 | 1–2 | 2–3 | Grand finale sampler (two-wing hub + boss ascent; Ganon's Tower spirit, trimmed) |

*Note:* Totals across D1–D10 stay disciplined (~175–210 dungeon rooms, ~130–168 dungeon checks) instead of exploding past 300+ rooms under monotonic growth.

---

## 5. Cross-Reference: Legacy `LEVEL_DESIGN.md` Rules

| Legacy Rule | Status (Dec 30, 2026) | Replacement / Relationship |
| --- | --- | --- |
| **C1, C2** | Active (unchanged) | Kept as Hard Constraints in Section 1 |
| **R1** (loop not dead end) | Sharpened | `DR7` (≥2 loops, ≤2-room dead ends, one-way drops, mid-dungeon shortcut) |
| **R2** (key choices) | Sharpened | `DR4` (0.18–0.30 keys/room, ≥2-key/≥2-door choice from D2), `DR15` |
| **R3** (hide critical path in larger space) | **Superseded** | `DR1`, `DR12` (optional rooms ≤1/3 of budget; no unbounded padding) |
| **R4** (item changes earlier rooms) | Sharpened | `DR9` (varied timing, ≥3 seen obstacles before item, ≥2 on return routes) |
| **R5** (introduce/develop/twist/conclude) | Kept & layered | `DR8` (4–6 puzzle types, ~1 beat per 1–2 rooms) |
| **R6** (one theme) | Strengthened | `DR8` (requires a dungeon-wide physical macro-gimmick, not just themed doors) |
| **R7** (hub and landmarks) | Sharpened | `DR6` (hub with ≥3 wings, focal landmark, early preview of later goal) |
| **R8** (height as a puzzle) | **Superseded** | `DR3` (floor budget; extra floors count in `DR1` and must physically interact) |
| **R9** (distant actions change distant rooms) | **Superseded** | `DR11` (0–2 required distant switches max; prefer local puzzle switches) |
| **R10** (mastery off critical path) | Kept (bounded) | `DR12` (within ≤1/3 optional room cap) |
| **R11** (boss as final exam) | Extended | `DR10` (boss stays final exam; mini-boss also tests item where timing allows) |
| **R12** (design for own item) | Kept | `C1`, `DR9` |
| **R13** (visible come-back-later hooks) | **Superseded** | `DR12` (capped at 2–3 C2 hooks, placed in existing rooms where possible) |
| **R14** (pace in waves) | Kept & measured | `DR8`, `DR14`, `DR16` |
| Checklist: "At least two optional hooks" | **Superseded** | `DR12` (2–3 C2 hooks, bounded) |
| D2/D3 step-up: "more rooms, a longer key chain" | **Superseded** | `DR14` (difficulty via puzzles, enemies, hazards, layering—not rooms/switches) |

---

## 6. Decisions for Bryce

Defaults are set above so dungeon rebuilds can start immediately. Please confirm or adjust each choice:

1. **Non-check optional rewards (`DR12`):** Default allows optional rooms/alcoves to hold non-check rewards (consumables, currency caches, healing springs, shortcut unlocks) without adding a shuffleable check. Confirm this is okay alongside "every item check is shuffleable by default" (meaning every *check* is shuffleable, but not every optional alcove must be a check).
2. **Boss Key guarding the big chest (`DR5`):** Default allows some dungeons to have no Boss Door and use the Boss Key to open the big chest (like ALTTP's Swamp Palace and Skull Woods) or an interior gate. Confirm you want Boss Key roles to vary across dungeons rather than always opening a Boss Door.
3. **Small-key ceiling raised from 3 to 4–5 (6 in D10) (`DR4`):** You trimmed D3 from 4 keys to 3 on Dec 29. Default unfreezes keys to 2–5 (4–6 in D10) so later dungeons have real key routing choices without growing room count. Confirm you're okay with 4–5 small keys in mid/late dungeons.
4. **Hard room cap of 22 for D3–D9 and 26 for D10 (`DR1`):** Confirm these one-screen room ceilings feel right for your target session length (~15–25 min per mid/late dungeon).
5. **Surplus keys under worst-case logic (`DR4`, `DR15`):** Default allows an optional surplus key (more keys than critical-path locks, like ALTTP's Misery Mire) when logic tracks it cleanly. Confirm whether you want surplus keys allowed or prefer `small keys == small-key locks` strictly.
6. **Multi-entrance overworld-linked dungeons (`DR13`):** Default includes 1–2 dungeons that exit to the overworld and re-enter via another door (like ALTTP's Desert Palace and Skull Woods). Confirm this fits your overworld plan before we schedule one in D4–D10.
7. **Rebuild order:** When we rebuild under these rules, should we rebuild **D1 and D2** first (already built on `main`) or spec and build **D3** under the new rules first and revisit D1–D2 after?

---

## Appendix A: Sanity Test — D1 and D6 Under the New Rules

Quick layout sketches verifying that both an intro dungeon (D1) and a late dungeon (D6) hit every budget cleanly. All item names are **placeholders**.

### Sketch 1: Dungeon 1 (Ember Crypt — Rebuild Sketch)
- **Archetype (`DR13`):** Guided hub-and-spoke, single floor.
- **Rooms (`DR1`):** **13 rooms** (budget 12–14), **1 floor** (`DR3`), **3 optional rooms** (23%, ≤1/3 per `DR12`).
- **Keys (`DR4`, `DR5`):** **2 small keys** (0.15/room, intro tier) + **1 Boss Key** (opens Boss Door). Staged locks: Lock 1 gates the East Crypt; Lock 2 sits inside the hub's north wing (reachable after the Emberseed), so early checks need 0–1 keys under `DR15`.
- **Checks (`DR2`):** **10 shuffleable checks** + boss reward (0.77 checks/room; budget 9–12). **4 quick-dip checks** within 2 rooms of the entrance/hub (`DR16`).
- **Macro-gimmick (`DR8`):** **Linked cinder channels** — lighting central hub braziers sends fire along stone troughs into adjacent rooms, burning away shared root curtains and illuminating darkened crypt alcoves.
- **Item timing & mini-boss (`DR9`, `DR10`):** **Early-mid (~30% in)** — Emberseed sits in a puzzle vault off the hub (no mini-boss gate). Player passes 3 vine/brazier obstacles before getting it; returning through the hub reopens 2 critical routes + 1 optional cache. Mini-boss (Bramble Stalker) sits *after* Lock 1 and is revised to test Emberseed (burn thorn cover to expose its charge lane).
- **Switches & hooks (`DR11`, `DR12`):** **0 required distant switches** (local brazier puzzles only); **2 C2 hooks** inside existing hub/wing rooms.
- **Loops & go-mode (`DR7`, `DR16`):** **2 loops** (west wing loops to hub; Boss Key vault drops one-way to Boss Antechamber); **go-mode run = 5 rooms** (≤8).
- **Verdict:** All budgets hold; fixes D1's sword-only mini-boss and adds a true macro-gimmick without adding a single room.

### Sketch 2: Dungeon 6 (Unnamed Late Dungeon — Rebuild Sketch)
*Compare against the paused D6 draft: 34 rooms, 30 checks, 3 keys, 5 required switches, 7 C2 hooks.*
- **Archetype (`DR13`):** Vertical drop-shaft & skylight puzzle box (inspired by ALBW Dark Palace / ALTTP Tower of Hera).
- **Rooms (`DR1`):** **20 rooms** (budget 18–22) across **3 interacting floors** (1F: 8, 2F: 7, B1: 5; `DR3`). **5 optional rooms** (25%, ≤1/3 per `DR12`).
- **Keys (`DR4`, `DR5`):** **4 small keys** (0.20/room; budget 3–5) + **1 Boss Key** (guards the **big chest** holding the Frostbloom Lantern in the 1F central shaft; Boss Door opens once the shaft's 2 thermal seals thaw—no Boss Door key needed). Real key-choice hub on 2F with 2 simultaneous locked doors while holding 2 keys.
- **Checks (`DR2`):** **16 shuffleable checks** + boss reward (0.80 checks/room; budget 14–18). **4 quick-dip checks** reachable within 2–3 rooms of 1F entrance/hub (`DR16`).
- **Macro-gimmick (`DR8`):** **Cross-floor thermal shaft** — cracking 2F vents drops cold drafts onto 1F water pools to freeze walkable bridges, while melting 1F ice plugs floods B1 channels to float platforms up to 1F ledges.
- **Item timing & mini-boss (`DR9`, `DR10`):** **Mid (~55% in)** — Frostbloom Lantern sits in the 1F hub's big chest (previewed from room 2, opened by the Boss Key). Player passes 4 water/flame-jet obstacles before finding it; getting it reopens 3 earlier hub/shaft routes + 1 optional waterfall cache. Mini-boss waits on B1 *after* the Lantern and requires freezing its molten floor to create footing.
- **Switches & hooks (`DR11`, `DR12`):** **2 required distant switches** (the 2 thermal shaft valves, both visibly freezing/flooding the central hub shaft; down from 5); **3 C2 hooks** placed inside existing 1F/2F/B1 rooms (down from 7). Two optional alcoves hold non-check healing/currency caches.
- **Loops & go-mode (`DR7`, `DR16`):** **3 loops** (2F drop-holes onto 1F ledges, B1 rising-platform loop to 1F hub, entrance warp tile unlocked at 2F); **go-mode run = 7 rooms** (≤8).
- **Worst-case key cost (`DR15`):** Staged locks — Lock 1 gates 2F access (1 key max); Locks 2–3 sit on 2F (2–3 keys); Lock 4 gates the B1 mini-boss wing (4 keys). Only 4 of 16 checks require all 4 keys.
- **Verdict:** Cuts **14 rooms** (34→20), **14 checks** (30→16), **3 required switches** (5→2), and **4 C2 hooks** (7→3), while *raising* key density (0.09→0.20/room), verticality payoff, item-testing combat, and randomizer dip speed.
