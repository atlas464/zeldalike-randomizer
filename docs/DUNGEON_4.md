# Dungeon 4

**Build status:** not built; layout spec only (0 rooms on `main`); see [README Build status](../README.md#build-status). Designed Dec 30, 2026 under [DUNGEON_RULES.md](DUNGEON_RULES.md). Overworld entrance: clock hour 4, `Door4` on D4, labeled `Dungeon 4`, closed (`Not built yet`).

Purpose: authoritative mechanical layout spec for Dungeon 4 under `DR1`–`DR16`, `C1`/`C2` ([LEVEL_DESIGN.md](LEVEL_DESIGN.md)), and `I1`–`I11` ([ITEM_DESIGN.md](ITEM_DESIGN.md)). Working label only; name, theme, and visual style are deferred (Story Bot).

> **Placeholder:** Tide Pearl (and every other dungeon item named in this spec) is a placeholder: not final, pending Bryce's item decisions.

---

## Overview

- **Label:** Dungeon 4 (working label only; no theme or art direction assigned).
- **Archetype (`DR13`):** Macro-state puzzle box (two-state flood/drain across 1F and B1; differs from D3 in: macro water-level state, late-mid item ~65% in, Boss Key opens **1F Hub Big Chest** rather than a Boss Door or Interior Gate, 2 required distant switches, 1F/B1 basement topology).
- **Rooms (`DR1`, `DR3`):** **18 rooms** across **2 interacting floors** (1F: 11, B1: 7). **3 optional rooms** (16.7%, ≤33.3% per `DR12`).
- **Own item (`DR9`):** **Tide Pearl** (*Placeholder: not final, pending Bryce's item decisions*) — lets the player swim and dive in deep water (every dive has a return path per `I8`). Acquired **late-mid (~65% of critical path)** from the **1F Hub Big Chest** in `R02`, opened by the Boss Key.
- **Keys & Boss Key (`DR4`, `DR5`):** **4 small keys** (0.22/room, within 0.18–0.30) + **1 Boss Key** (opens the **Big Chest** in `R02 1F Central Basin Hub` holding Tide Pearl; Boss Room opens via the dual-sluice seal—no Boss Door key needed).
- **Checks (`DR2`):** **14 shuffleable checks** + boss reward. Density: **0.78 checks/room**.
- **Required distant switches (`DR11`):** **2** (`Sluice Valve A` in `R04` and `Sluice Valve B` in `B03`, both visibly changing water height in the `R02`/`B02` central basin shaft and unsealing `R09 → R10`).
- **C2 hooks (`DR12`):** **3** (Vine Whip, Galeleaf Fan, Frostbloom Lantern), all inside existing rooms.
- **Constraints:** **C1**, **C2**, every check shuffleable by default, worst-case small-key logic, all enemies deal 1 damage.
- **§6 Defaults applied:** `#2` Boss Key guards the Big Chest, `#3` small-key ceiling unfrozen to 4, `#4` room budget cap (16–20 for D4).

---

## Signature Macro-Gimmick (`DR8`)

**Two-state water level (High / Low):** activating Sluice Valves shifts water between 1F and B1. **High** floods 1F channels (floating rafts to high ledges and submerging B1 for Tide Pearl diving); **Low** drains B1 (exposing walkable floor paths and pressure plates while lowering 1F water).

**Cross-floor physical interactions (`DR3`):**
- `R06 (2,1)` locked stairwell descends to `B01 (2,1)`.
- `B02 (1,1)` rising-water platform lifts directly up into `R02 (1,1)` 1F Central Basin Hub.
- `B07 (1,3)` one-way dive-shaft ascends directly into `R10 (1,3)` 1F Boss Antechamber.
- Sluice Valves A (`R04`) and B (`B03`) alter water height across both 1F and B1 rooms simultaneously.

**Local puzzle types (5):**
1. Raft & water-height positioning (introduce: float rafts to ledges before Tide Pearl).
2. Dual-state floor plate routing (develop: drain B1 to walk plates, flood B1 to float platforms).
3. Surface swimming & current navigation (develop: cross deep-water channels with Tide Pearl).
4. Dive-under grate traversal with return pockets (twist: dive beneath submerged walls with guaranteed `I8` return).
5. Underwater combat & timed surfacing (conclude: mini-boss shockwave dives + boss state-shift weak points).

---

## Full Dungeon Map (2 Floors — 18 Rooms)

### ASCII Grid — 1F (11 Rooms)

Legend: `===` open | `=[K1]=` small-key lock | `=[I]=` Tide Pearl gate | `=[SW]=` Sluice A+B seal | `<~>` shortcut | `[Up/Dn]` aligned B1 stair/lift.

```text
y=3                                   [R10 (1,3) 1F Boss Antechamber] === [R11 (2,3) 1F Boss Room]
                                        (ascent-in from B07)
                                                 ||
                                                [SW]
                                                 ||
y=2  [R04 (0,2) 1F Valve A] ~[I]~> [R09 (1,2) 1F North Dive Gate]
              ||                                 ||
             open                               [I]
              ||                                 ||
y=1  [R03 (0,1) 1F West Ch] === [R02 (1,1) 1F Basin Hub (Big Chest: BK)] === [R06 (2,1) 1F East Descent] ==[I]== [R08 (3,1) 1F Far East*]
              ||                   (lift-in Up from B02)                        (Dn [K1] to B01)
             open                         ||                                          ||
              ||                         open                                        open
              ||                          ||                                          ||
y=0  [R05 (0,0) 1F SW Pool*]      [R01 (1,0) 1F Entrance]                    [R07 (2,0) 1F SE Key Alcove]

* Optional room (R05, R08).
```

### ASCII Grid — B1 (7 Rooms, aligned under 1F)

```text
y=3                                   [B07 (1,3) B1 Mini-Boss Arena]
                                        (one-way ascent Up to R10)
                                                 ||
                                              [K4 + I]
                                                 ||
y=2                                   [B06 (1,2) B1 Boss Key] ======= [B04 (2,2) B1 East Channel] ==[I]== [B05 (3,2) B1 Subm. Vault*]
                                                 |                                ||
                                            (shortcut S)                         [K3]
                                                 v                                ||
y=1  [B03 (0,1) B1 Valve B] ======= [B02 (1,1) B1 Under-Hub] ==[K2]== [B01 (2,1) B1 Split Basin]
                                      (lift Up shortcut to R02)          (Up [K1] to R06)

* Optional room (B05).
```

### Mermaid Graph (All 18 Rooms)

```mermaid
graph TD
  R01["R01 1F (1,0) Entrance"] ---|open| R02["R02 1F (1,1) Central Basin Hub (Big Chest: BK)"]
  R02 ---|open| R03["R03 1F (0,1) West Channel"]
  R03 ---|open| R05["R05 1F (0,0) SW Pool (opt)"]
  R03 ---|open| R04["R04 1F (0,2) West Valve Room (Sluice A)"]
  R04 -.->|shortcut E: Tide Pearl| R09["R09 1F (1,2) North Dive Gate"]
  R02 ---|open| R06["R06 1F (2,1) East Descent Hall"]
  R06 ---|open| R07["R07 1F (2,0) SE Key Alcove"]
  R06 ---|Tide Pearl| R08["R08 1F (3,1) Far East Cache (opt)"]
  R02 ---|Tide Pearl| R09
  R09 ---|Sluice A + B Seal| R10["R10 1F (1,3) Boss Antechamber"]
  R10 ---|open: no Boss Door key| R11["R11 1F (2,3) Boss Room"]
  R06 ---|Lock 1 Dn: Small Key| B01["B01 B1 (2,1) Split Basin"]
  B01 ---|Lock 2 W: Small Key| B02["B02 B1 (1,1) Under-Hub Shaft"]
  B02 ---|open: low water| B03["B03 B1 (0,1) West Valve Room (Sluice B)"]
  B02 -.->|rising-water lift Up| R02
  B01 ---|Lock 3 N: Small Key| B04["B04 B1 (2,2) East Channel"]
  B04 ---|Tide Pearl| B05["B05 B1 (3,2) Submerged Vault (opt)"]
  B04 ---|open| B06["B06 B1 (1,2) Boss Key Chamber"]
  B06 -.->|shortcut S| B02
  B06 ---|Lock 4 N + Tide Pearl| B07["B07 B1 (1,3) Mini-Boss Arena"]
  B07 -->|one-way dive ascent Up| R10
```

---

## Critical Path & Item Timing (`DR6`, `DR9`)

- **Hub & goal preview (`DR6`):** `R02 1F Central Basin Hub` has 4 exits, a central water-level gauge landmark, and the **Big Chest** (holding Tide Pearl) visibly perched on its center island from room 2, plus a clear sightline North to the deep-water Boss Gate.
- **Vanilla critical path:**
  1. `R01` → `R02` (Dungeon Map; see Big Chest & North dive gate) → `R03` → `R04` (**Sluice Valve A**, **Small Key 2**) and `R06` → `R07` (**Small Key 1**).
  2. Open **Lock 1** (`R06 → B01 B1 Split Basin`, **Small Key 3**). Player holds **2 keys** facing **Lock 2 (W)** and **Lock 3 (N)** simultaneously (**DR4 real key choice**).
  3. Open **Lock 2** → `B02` → `B03` (**Sluice Valve B**, **Small Key 4**).
  4. Open **Lock 3** → `B04` → `B06` (**Boss Key**) → unlock S shortcut to `B02` → ride rising-water lift Up directly to `R02` (**2 rooms** to Big Chest, ≤3 per `DR5`).
  5. Open **1F Hub Big Chest** with Boss Key → **Tide Pearl** (**~65% in**).
  6. Reopen `R02 → R09` dive gate (or `B06 → Lock 4 → B07 Mini-Boss Arena` → one-way dive ascent Up to `R10`) → `R10` → `R11` (**Dungeon 4 Boss**).
- **Pre-item obstacles (`DR9`):** Player passes **4 visible deep-water obstacles** before pickup (`R02→R09`, `R06→R08`, `B04→B05`, `B06→B07`). Acquiring Tide Pearl reopens **3 critical/loop routes** (`R02→R09`, `R04→R09`, `B06→B07`) and **2 optional vaults** (`R08`, `B05`).

---

## Keys, Locks & Worst-Case Logic (`DR4`, `DR5`, `DR15`)

- **Small keys:** 4 interchangeable dungeon-local keys (`d4_se_key_chest`, `d4_west_valve_chest`, `d4_b1_split_chest`, `d4_b1_west_valve_chest`).
- **Staged + choice lock structure (`DR4`, `DR15`):**
  - **Lock 1** (`R06 → B01`) is strictly staged (1 key worst-case).
  - **Lock 2** (`B01 → B02`) and **Lock 3** (`B01 → B04`) sit simultaneously in `B01`; because `B06 → B02` is an unlockable shortcut, `B02`/`B03` are guaranteed with 2 keys in either order, while `B04`/`B05`/`B06` require 3 keys worst-case.
  - **Lock 4** (`B06 → B07`) is staged inside B1 behind Lock 3 + Tide Pearl (4 keys worst-case).
- **Worst-case key cost:**
  - **0 keys:** 8 of 14 checks
  - **1 key:** 1 of 14 checks (`d4_b1_split_chest`)
  - **2 keys:** 1 of 14 checks (`d4_b1_west_valve_chest`)
  - **3 keys:** 3 of 14 checks (`B04`, `B05`, `B06`)
  - **4 keys (all keys):** **1 of 14 checks** (7.1%: `d4_miniboss_chest`)
- **Boss Key return (`DR5`):** `B06` → shortcut S → `B02` → lift Up → `R02` Big Chest (**2 rooms**, ≤3).

---

## Room-by-Room Table (18 Rooms)

| ID | Floor | Coords | Functional Name | Connections | Regular Enemies | Checks | Mechanical Beat |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `R01` | 1F | `(1,0)` | 1F Entrance | N: `R02` | 0 | — | Entry breather; sightline to Hub water gauge. |
| `R02` | 1F | `(1,1)` | 1F Central Basin Hub | S: `R01`, W: `R03`, E: `R06`, N: `R09` (I), Dn-lift: `B02` | 1 Barkguard, 1 Gustwing | `d4_hub_chest`, `d4_hub_c2_whip`, `d4_hub_big_chest` | Landmark basin + Big Chest preview; C2 Vine Whip post. |
| `R03` | 1F | `(0,1)` | 1F West Channel | E: `R02`, S: `R05`, N: `R04` | 1 Lashvine, 1 Cave Bat | — | Raft positioning over water-current lane. |
| `R04` | 1F | `(0,2)` | 1F West Valve Room | S: `R03`, E: `R09` (I shortcut) | 1 Rootbound Husk, 1 Gustwing | `d4_west_valve_chest` | Houses Sluice Valve A + quick-dip key. |
| `R05` | 1F | `(0,0)` | 1F Southwest Pool *(opt)* | N: `R03` | 2 Beetles | `d4_sw_pool_chest` | Quick-dip shallow-pool switch chest. |
| `R06` | 1F | `(2,1)` | 1F East Descent Hall | W: `R02`, S: `R07`, E: `R08` (I), Dn: `B01` (K1) | 1 Barkguard, 1 Lashvine | `d4_east_c2_fan` | Lock 1 descent; C2 Galeleaf Fan wheel. |
| `R07` | 1F | `(2,0)` | 1F Southeast Key Alcove | N: `R06` | 2 Gustwings | `d4_se_key_chest` | Quick-dip current-lane key chest. |
| `R08` | 1F | `(3,1)` | 1F Far East Cache *(opt)* | W: `R06` (I) | 1 Rootbound Husk, 1 Gustwing | `d4_far_east_chest` | Optional Tide Pearl dive-grate reward. |
| `R09` | 1F | `(1,2)` | 1F North Dive Gate | S: `R02` (I), W: `R04` (I shortcut), N: `R10` (SW) | 1 Barkguard, 1 Lashvine, 1 Cave Bat | — | Deep-water approach + dual-sluice Boss seal. |
| `R10` | 1F | `(1,3)` | 1F Boss Antechamber | S: `R09` (SW), Dn-in: `B07`, E: `R11` | 0 | — | Breather room; direct entry to Boss Room. |
| `R11` | 1F | `(2,3)` | 1F Boss Room | W: `R10` | Boss: Dungeon 4 Boss (1) | Boss reward | 3-phase water-level + dive final exam. |
| `B01` | B1 | `(2,1)` | B1 Split Basin | Up: `R06` (K1), W: `B02` (K2), N: `B04` (K3) | 1 Barkguard, 1 Gustwing | `d4_b1_split_chest` | Simultaneous K2/K3 choice; water-state split. |
| `B02` | B1 | `(1,1)` | B1 Under-Hub Shaft | E: `B01` (K2), W: `B03`, N: `B06` (shortcut), Up: `R02` (lift) | 1 Rootbound Husk | — | Rising-water platform shaft to 1F Hub. |
| `B03` | B1 | `(0,1)` | B1 West Valve Room | E: `B02` | 1 Lashvine, 1 Barkguard, 1 Beetle | `d4_b1_west_valve_chest` | Houses Sluice Valve B + Low-water plate puzzle. |
| `B04` | B1 | `(2,2)` | B1 East Channel | S: `B01` (K3), E: `B05` (I), W: `B06` | 1 Rootbound Husk, 1 Gustwing | `d4_b1_east_c2_lantern` | Dual-state raft puzzle; C2 Frostbloom Lantern channel. |
| `B05` | B1 | `(3,2)` | B1 Submerged Vault *(opt)* | W: `B04` (I) | 2 Cave Bats, 1 Lashvine | `d4_b1_submerged_chest` | Optional timed-surfacing dive mastery room. |
| `B06` | B1 | `(1,2)` | B1 Boss Key Chamber | E: `B04`, S: `B02` (shortcut), N: `B07` (K4+I) | 1 Barkguard, 1 Gustwing | `d4_boss_key_chest` | Boss Key pickup + S floodgate shortcut to `B02`. |
| `B07` | B1 | `(1,3)` | B1 Mini-Boss Arena | S: `B06` (K4+I), Up: `R10` (one-way ascent) | Mini-boss: Dungeon 4 Mini-Boss (1) | `d4_miniboss_chest` | Post-Tide Pearl dive arena; ascends directly to `R10`. |

*Regular enemy total: 26 (0–3 per room; all deal 1 damage).*

---

## Check Pool (14 Shuffleable Checks + Boss Reward)

| Check ID | Room | Vanilla Item *(Placeholder)* | Direct Gate | Worst-Case Keys | Quick Dip? | C2? |
| --- | --- | --- | --- | --- | --- | --- |
| `d4_hub_chest` | `R02` | Dungeon Map | None | 0 | Yes | — |
| `d4_hub_c2_whip` | `R02` | Currency Shard | Vine Whip | 0 | — | Yes |
| `d4_hub_big_chest` | `R02` | Tide Pearl | Boss Key (Big Chest) | 0 | — | — |
| `d4_sw_pool_chest` | `R05` | Wayfinder | None | 0 | Yes | — |
| `d4_se_key_chest` | `R07` | Small Key 1 | None | 0 | Yes | — |
| `d4_west_valve_chest` | `R04` | Small Key 2 | None (raft puzzle) | 0 | Yes | — |
| `d4_east_c2_fan` | `R06` | Currency Shard | Galeleaf Fan | 0 | — | Yes |
| `d4_far_east_chest` | `R08` | Currency Shard | Tide Pearl | 0 | — | — |
| `d4_b1_split_chest` | `B01` | Small Key 3 | Lock 1 | 1 | — | — |
| `d4_b1_west_valve_chest` | `B03` | Small Key 4 | Lock 1 + Lock 2 (or K3 shortcut) | 2 | — | — |
| `d4_b1_east_c2_lantern` | `B04` | Currency Shard | Lock 1 + Lock 3 + Frostbloom Lantern | 3 | — | Yes |
| `d4_b1_submerged_chest` | `B05` | Currency Shard | Lock 1 + Lock 3 + Tide Pearl | 3 | — | — |
| `d4_boss_key_chest` | `B06` | Boss Key | Lock 1 + Lock 3 | 3 | — | — |
| `d4_miniboss_chest` | `B07` | Currency Shard | Lock 1 + Lock 3 + Lock 4 + Tide Pearl | 4 | — | — |
| *Boss reward* | `R11` | Progression Reward | Tide Pearl + Sluice A + Sluice B | 2 (for B03) | — | — |

---

## Encounters & Difficulty Step-Up vs Dungeon 3 (`DR10`, `DR14`)

- **Mini-boss — Dungeon 4 Mini-Boss (18 HP, 1 damage, 3 phases):** Placed *after* Tide Pearl in `B07`. Emits expanding surface shockwave rings that require diving beneath them with Tide Pearl to surface behind its guard.
- **Boss — Dungeon 4 Boss (28 HP, 1 damage, 3 phases):** Alternates High and Low water phases; requires swimming/diving past surface currents to hit submerged weak points before surfacing on safe ledges.

| DR14 Lever | Dungeon 3 | Dungeon 4 |
| --- | --- | --- |
| Puzzle steps per gate | 3-step (vane + fog + wheel) | 3–4-step cross-floor water-state + raft + dive chains |
| Enemy roles & mixes | Husk + Gustwing + D2 foes | Mixed trios on narrow ledges over water currents |
| Room hazards | Wind push, fog pits | Shifting water levels, current push lanes, timed dive pockets |
| Mini-boss / Boss | 16 HP 3-ph / 24 HP 3-ph | 18 HP 3-ph / 28 HP 3-ph |
| Budget check (flat) | 18 rms, 1 sw, 3 C2 | 18 rms (flat! budget 16–20), 2 sw (≤2), 3 C2 (≤3) |

---

## Loops, Shortcuts & Randomizer Pacing (`DR7`, `DR16`)

- **Graph loops:** 21 edges, 18 rooms → `21 - 18 + 1 = 4` loops (≥2).
- **Shortcuts:** `B02→R02` rising-water lift, `B06→B02` floodgate, `R04→R09` swim shortcut, `B07→R10` one-way dive ascent. Max dead-end backtrack: 1 room.
- **Quick-dip checks (`DR16`):** **4 checks** within 2–3 rooms of Entrance/Hub.
- **Go-mode run (`DR16`):** `R01 → R02 → R09 → R10 → R11` = **5 rooms** (≤8). Water state, doors, valves, and shortcuts persist.

---

## DR Compliance Checklist

| Rule | Target | This Spec | Pass |
| --- | --- | --- | --- |
| `DR1` Rooms | 16–20 | 18 | Yes |
| `DR2` Checks | 12–16; 0.65–0.90/rm | 14; 0.78/rm | Yes |
| `DR3` Floors | 2 (interacting) | 2 (shared water level + lift + dive shaft) | Yes |
| `DR4` Small keys | 3–4; 0.18–0.30/rm; choice | 4 (0.22/rm); `B01` K2/K3 choice | Yes |
| `DR5` Boss Key | Varied role; return ≤3 rms | Hub Big Chest; 2-rm lift return | Yes |
| `DR6` Hub & preview | ≥3 exits, landmark, preview | `R02` (4 exits, gauge, Big Chest + N gate) | Yes |
| `DR7` Loops | ≥2 loops, ≤2-rm dead ends | 4 loops, max 1-rm dead end | Yes |
| `DR8` Macro-gimmick | Physical + ≥4 puzzle types | High/Low water level + 5 types | Yes |
| `DR9` Item timing | Differs from D3 | Late-mid (~65%) vs D3 early (~22%) | Yes |
| `DR10` Mini-boss | Tests own item | B07 mini-boss after Tide Pearl | Yes |
| `DR11` Distant switches | 0–2 | 2 (Sluice A + B visibly shift Hub water) | Yes |
| `DR12` Optional & C2 | ≤1/3 opt; 2–3 C2 | 3/18 (16.7%) opt; 3 C2 in existing | Yes |
| `DR13` Skeleton | Differs ≥3 dims from D3 | Macro-state puzzle box (differs in 5 dims) | Yes |
| `DR14` Difficulty | Step-up via levers | 3–4-step state, currents, 18/28 HP | Yes |
| `DR15` Worst-case keys | Quantified, staged | 1/14 checks need all 4 keys | Yes |
| `DR16` Dip & go-mode | ≥3 dips, ≤8 go-mode | 4 quick dips, 5-rm go-mode | Yes |

---

## Superseded Design (pre-Dec 30, 2026)

The paused scope-test draft (`d514f09`) had 27 rooms (3 floors: 20 main, 3 upper, 4 lower), 3 small keys (0.11/rm), 22 checks + boss reward, 3 required distant switches, and 5 C2 hooks. This redesign cuts 9 rooms, 8 checks, 1 switch, and 2 C2 hooks while raising key density to 0.22/rm.
