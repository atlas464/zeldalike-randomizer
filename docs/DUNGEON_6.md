# Dungeon 6

**Build status:** not built; layout spec only (0 rooms on `main`); see [README Build status](../README.md#build-status). Designed Dec 30, 2026 under [DUNGEON_RULES.md](DUNGEON_RULES.md). Overworld entrance: clock hour 6, `Door6` on D4, labeled `Dungeon 6`, closed (`Not built yet`).

Purpose: authoritative mechanical layout spec for Dungeon 6 under `DR1`–`DR16`, `C1`/`C2` ([LEVEL_DESIGN.md](LEVEL_DESIGN.md)), and `I1`–`I11` ([ITEM_DESIGN.md](ITEM_DESIGN.md)). Working label only; name, theme, and visual style are deferred (Story Bot).

> **Placeholder:** Frostbloom Lantern (and every other dungeon item named in this spec) is a placeholder: not final, pending Bryce's item decisions.

---

## Overview

- **Label:** Dungeon 6 (working label only; no theme or art direction assigned).
- **Archetype (`DR13`):** Vertical drop-shaft & skylight puzzle box (3 vertically stacked interacting floors around one central shaft; differs from D5 in: single-entrance 3-floor vertical stack, mid item ~55% in, Boss Key opens **1F Central Shaft Big Chest**, 2 required distant switches, staged 2F key-choice rim).
- **Rooms (`DR1`, `DR3`):** **20 rooms** across **3 interacting floors** (1F: 8, 2F: 7, B1: 5). **3 optional rooms** (15.0%, ≤33.3% per `DR12`).
- **Own item (`DR9`):** **Frostbloom Lantern** (*Placeholder: not final, pending Bryce's item decisions*) — freezes water into timed ice platforms, snuffs flame jets, and briefly freezes enemies. Acquired **mid (~55% of critical path)** from the **1F Central Shaft Big Chest** in `R02`, opened by the Boss Key.
- **Keys & Boss Key (`DR4`, `DR5`):** **4 small keys** (0.20/room, within 0.18–0.30) + **1 Boss Key** (opens the **Big Chest** in `R02 1F Central Thermal Shaft`; Boss Room opens once both thermal seals on the central shaft are activated—no Boss Door key needed).
- **Checks (`DR2`):** **16 shuffleable checks** + boss reward. Density: **0.80 checks/room**.
- **Required distant switches (`DR11`):** **2** (`Thermal Valve A` in `U04` on 2F and `Thermal Valve B` in `B05` on B1, both visibly transforming the central 1F/2F/B1 shaft and unsealing `R02 → R07`).
- **C2 hooks (`DR12`):** **3** (Emberseed, Vine Whip, Barkhide Shell), all inside existing rooms. Plus 2 non-check healing/currency alcoves (`R03` side nook and `U07` skylight side nook) per §6 `#1` default.
- **Constraints:** **C1**, **C2**, every check shuffleable by default, worst-case small-key logic, all enemies deal 1 damage.
- **§6 Defaults applied:** `#1` non-check optional caches, `#2` Boss Key guards the Big Chest, `#3` small-key ceiling unfrozen to 4, `#4` room budget cap (18–22 for D6).

---

## Signature Macro-Gimmick (`DR8`)

**Cross-floor thermal shaft:** opening 2F cold vents drops drafts straight down the central shaft onto 1F water pools to freeze solid bridges, while opening 1F floor plugs drains water into B1 channels to float B1 platforms up to 1F ledges.

**Cross-floor physical interactions (`DR3`):**
- `U02 (1,1)` central shaft drop-hole lands directly in `R02 (1,1)` 1F Central Thermal Shaft (beside the Big Chest).
- `U03 (0,1)` drop-hole lands directly onto `R03 (0,1)` 1F West Pool ledge.
- `R02 (1,1)` central shaft descends to `B01 (1,1)` once Frostbloom Lantern clears the shaft plug, and B1's rising-water platform returns directly up to `R02`.
- `U04` (2F) and `B05` (B1) Thermal Valves visibly freeze/flood the central shaft column across all 3 floors.

**Local puzzle types (6):**
1. Timed ice-platform bridging (introduce: freeze water pool and cross before melt timer expires).
2. Flame-jet snuffing & timing (develop: extinguish periodic flame jets to open walkways).
3. Cross-floor skylight & vent drops (develop: crack 2F vents to freeze 1F pools below).
4. Enemy freezing as combat/puzzle tool (twist: freeze foes mid-dive or on pressure plates).
5. Heated-floor footing creation (twist: freeze B1 molten/heated tiles during mini-boss combat).
6. Multi-layer timed state chains (conclude: freeze + snuff + switch + drop before ice melts).

---

## Full Dungeon Map (3 Floors — 20 Rooms)

### ASCII Grid — 1F (8 Rooms)

Legend: `===` open | `=[K1]=` small-key lock | `=[I]=` Frostbloom Lantern gate | `=[SW]=` Thermal Valve A+B seal | `[Up/Dn]` aligned 2F/B1 shaft or stair.

```text
y=3                                   [R08 (1,3) 1F Boss Room]
                                                 ||
                                                open
                                                 ||
y=2                                   [R07 (1,2) 1F Boss Antechamber]
                                                 ||
                                                [SW]
                                                 ||
y=1  [R03 (0,1) 1F West Pool] === [R02 (1,1) 1F Thermal Shaft (Big Chest: BK)] === [R05 (2,1) 1F East Ascent]
       (drop-in from U03)           (drop-in U02; Dn [I] to B01)                     (Up [K1] to U01)
              ||                                 ||                                         ||
             open                               open                                       open
              ||                                 ||                                         ||
y=0  [R04 (0,0) 1F SW Alcove*]        [R01 (1,0) 1F Entrance]                      [R06 (2,0) 1F SE Key Vault]

* Optional room (R04).
```

### ASCII Grid — 2F (7 Rooms, aligned over 1F)

```text
y=2  [U04 (0,2) 2F Valve A]       [U06 (1,2) 2F Boss Key Skylight] === [U05 (2,2) 2F NE Vent Hall]
              ||                                 |                                  ||
             open                          (shortcut S)                            [K3]
              ||                                 v                                  ||
y=1  [U03 (0,1) 2F West Vent] ==[K2]== [U02 (1,1) 2F Central Rim] === [U01 (2,1) 2F East Rim]
       (drop Dn to R03)                  (drop Dn to R02)               (Dn [K1] to R05)
                                                                                    ||
                                                                                   open
                                                                                    ||
y=0                                                                    [U07 (2,0) 2F SE Skylight*]

* Optional room (U07).
```

### ASCII Grid — B1 (5 Rooms, aligned under 1F)

```text
y=2                                   [B05 (1,2) B1 Valve B] ======== [B04 (2,2) B1 Mini-Boss Arena]
                                                 |                                  ||
                                           (shortcut S)                            open
                                                 v                                  ||
y=1  [B02 (0,1) B1 West Ch*] ==[I]== [B01 (1,1) B1 Lower Shaft] ==[K4]== [B03 (2,1) B1 East Lock Hall]
                                       (Up [I] to R02)

* Optional room (B02).
```

### Mermaid Graph (All 20 Rooms)

```mermaid
graph TD
  R01["R01 1F (1,0) Entrance"] ---|open| R02["R02 1F (1,1) Central Thermal Shaft (Big Chest: BK)"]
  R02 ---|open| R03["R03 1F (0,1) West Pool Hall"]
  R03 ---|open| R04["R04 1F (0,0) SW Alcove (opt)"]
  R02 ---|open| R05["R05 1F (2,1) East Ascent Room"]
  R05 ---|open| R06["R06 1F (2,0) SE Key Vault"]
  R02 ---|Thermal Valve A + B Seal| R07["R07 1F (1,2) Boss Antechamber"]
  R07 ---|open: no Boss Door key| R08["R08 1F (1,3) Boss Room"]
  R05 ---|Lock 1 Up: Small Key| U01["U01 2F (2,1) East Shaft Rim"]
  U01 ---|open| U07["U07 2F (2,0) SE Skylight (opt)"]
  U01 ---|open| U02["U02 2F (1,1) Central Shaft Rim"]
  U02 ---|Lock 2 W: Small Key| U03["U03 2F (0,1) West Vent Gallery"]
  U03 ---|open| U04["U04 2F (0,2) Thermal Valve A Room"]
  U03 -->|one-way drop Dn| R03
  U01 ---|Lock 3 N: Small Key| U05["U05 2F (2,2) NE Vent Hall"]
  U05 ---|open| U06["U06 2F (1,2) Boss Key Skylight"]
  U06 -.->|shortcut S| U02
  U02 -->|one-way drop Dn| R02
  R02 ---|Frostbloom Lantern Dn/Up| B01["B01 B1 (1,1) Lower Shaft Basin"]
  B01 ---|Frostbloom Lantern| B02["B02 B1 (0,1) West Channel (opt)"]
  B01 ---|Lock 4 E: Small Key| B03["B03 B1 (2,1) East Lock Hall"]
  B03 ---|open| B04["B04 B1 (2,2) Mini-Boss Arena"]
  B04 ---|open| B05["B05 B1 (1,2) Thermal Valve B Room"]
  B05 -.->|shortcut S| B01
```

---

## Critical Path & Item Timing (`DR6`, `DR9`)

- **Hub & goal preview (`DR6`):** `R02 1F Central Thermal Shaft` has 4 exits plus vertical shaft connections to 2F and B1, a central thermal column landmark, the **Big Chest** (Frostbloom Lantern) visible from room 2, and the dual-sealed North Boss Antechamber directly in sight.
- **Vanilla critical path:**
  1. `R01` → `R02` (Dungeon Map; see Big Chest & North seal) → `R05` (**Small Key 2**) and `R06` (**Small Key 1**).
  2. Open **Lock 1** (`R05 → U01 2F East Rim`) → `U02` (**Small Key 3**). Player now holds **2 keys** facing **Lock 2** (`U02 → U03`) and **Lock 3** (`U01 → U05`) simultaneously (**DR4 real key choice**).
  3. Open **Lock 2** → `U03` → `U04` (**Thermal Valve A**, **Small Key 4**; drop `U03→R03` or return).
  4. Open **Lock 3** → `U05` → `U06` (**Boss Key**) → shortcut S to `U02` → drop Dn straight into `R02` (**2 rooms** to Big Chest, ≤3 per `DR5`).
  5. Open **1F Central Shaft Big Chest** with Boss Key → **Frostbloom Lantern** (**~55% in**).
  6. Use Frostbloom Lantern on `R02` shaft → descend to `B01` → open **Lock 4** → `B03` → `B04 B1 Mini-Boss Arena` (freeze heated floor to fight **Dungeon 6 Mini-Boss**) → `B05` (**Thermal Valve B**) → shortcut S to `B01` → ascend to `R02` → `R07` → `R08` (**Dungeon 6 Boss**).
- **Pre-item obstacles (`DR9`):** Player passes **4 visible Frostbloom Lantern obstacles** before pickup (1F shaft plug `R02→B01`, 1F West pool/jet in `R03`, 2F flame-jet alcove in `U05`, 2F rim freeze-bridge in `U02`). Acquiring Frostbloom Lantern reopens **3 hub/shaft routes** (`R02→B01`, `R03`, `B01→B03`) and **1 optional cache** (`B02`).

---

## Keys, Locks & Worst-Case Logic (`DR4`, `DR5`, `DR15`)

- **Small keys:** 4 interchangeable dungeon-local keys (`d6_se_key_chest`, `d6_east_ascent_chest`, `d6_2f_rim_chest`, `d6_2f_valve_a_chest`).
- **Staged + choice lock structure (`DR4`, `DR15`):**
  - **Lock 1** (`R05 → U01`) gates 2F (1 key without Frostbloom Lantern; **2 keys worst-case** when Frostbloom Lantern is already held because `Lock 4` on B1 is also reachable).
  - **Lock 2** (`U02 → U03`) and **Lock 3** (`U01 → U05`) sit simultaneously on 2F (real 2-door choice; 4 keys worst-case).
  - **Lock 4** (`B01 → B03`) is staged behind Frostbloom Lantern on B1 (4 keys worst-case).
- **Worst-case key cost:**
  - **0 keys:** 8 of 16 checks
  - **2 keys:** 3 of 16 checks (`U02`, `U07` — 1 key without Lantern)
  - **4 keys (all keys):** **5 of 16 checks** (31.3%: `U04`, `U05`, `U06`, `B04`, `B05`)
- **Boss Key return (`DR5`):** `U06` → shortcut S → `U02` → drop Dn → `R02` Big Chest (**2 rooms**, ≤3).

---

## Room-by-Room Table (20 Rooms)

| ID | Floor | Coords | Functional Name | Connections | Regular Enemies | Checks | Mechanical Beat |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `R01` | 1F | `(1,0)` | 1F Entrance | N: `R02` | 0 | — | Entry breather; sightline to Central Shaft. |
| `R02` | 1F | `(1,1)` | 1F Central Thermal Shaft | S: `R01`, W: `R03`, E: `R05`, N: `R07` (SW), Up-drop: `U02`, Dn: `B01` (I) | 1 Barkguard, 1 Gustwing | `d6_hub_chest`, `d6_hub_big_chest` | 3-floor shaft landmark + Big Chest + N Boss preview. |
| `R03` | 1F | `(0,1)` | 1F West Pool Hall | E: `R02`, S: `R04`, Up-drop: `U03` | 1 Rootbound Husk, 1 Lashvine | `d6_west_c2_ember` *(+ non-check supply nook)* | Previews pool/flame jet; C2 Emberseed ice-wall. |
| `R04` | 1F | `(0,0)` | 1F Southwest Alcove *(opt)* | N: `R03` | 2 Cave Bats | `d6_sw_alcove_chest` | Quick-dip switch alcove. |
| `R05` | 1F | `(2,1)` | 1F East Ascent Room | W: `R02`, S: `R06`, Up: `U01` (K1) | 1 Barkguard, 1 Lashvine, 1 Gustwing | `d6_east_ascent_chest` | Enemy-clear quick-dip key; Lock 1 stairwell Up. |
| `R06` | 1F | `(2,0)` | 1F Southeast Key Vault | N: `R05` | 1 Rootbound Husk, 1 Beetle | `d6_se_key_chest` | Quick-dip flame-jet timing key chest. |
| `R07` | 1F | `(1,2)` | 1F Boss Antechamber | S: `R02` (SW), N: `R08` | 0 | — | Breather room; refills; open Boss Room N. |
| `R08` | 1F | `(1,3)` | 1F Boss Room | S: `R07` | Boss: Dungeon 6 Boss (1) | Boss reward | 3-phase timed freeze + jet-snuff final exam. |
| `U01` | 2F | `(2,1)` | 2F East Shaft Rim | Dn: `R05` (K1), S: `U07`, W: `U02`, N: `U05` (K3) | 1 Barkguard, 1 Gustwing | — | 2F entry; previews K3 N and K2 W via `U02`. |
| `U02` | 2F | `(1,1)` | 2F Central Shaft Rim | E: `U01`, W: `U03` (K2), N: `U06` (shortcut), Dn: `R02` (drop) | 1 Rootbound Husk, 1 Cave Bat | `d6_2f_rim_chest`, `d6_2f_rim_c2_whip` | Central drop to `R02`; C2 Vine Whip post; K2 choice. |
| `U03` | 2F | `(0,1)` | 2F West Vent Gallery | E: `U02` (K2), N: `U04`, Dn: `R03` (drop) | 1 Lashvine, 2 Gustwings | — | Crack 2F vents to freeze 1F West pool below. |
| `U04` | 2F | `(0,2)` | 2F Thermal Valve A Room | S: `U03` | 1 Rootbound Husk, 1 Barkguard | `d6_2f_valve_a_chest` | Houses Thermal Valve A + Small Key 4. |
| `U05` | 2F | `(2,2)` | 2F Northeast Vent Hall | S: `U01` (K3), W: `U06` | 1 Barkguard, 1 Lashvine, 1 Gustwing | `d6_2f_ne_vent_chest` | Alternating flame-jet + enemy trio gauntlet. |
| `U06` | 2F | `(1,2)` | 2F Boss Key Skylight | E: `U05`, S: `U02` (shortcut) | 1 Rootbound Husk, 1 Gustwing | `d6_boss_key_chest` | Boss Key pickup + S shortcut to `U02` drop. |
| `U07` | 2F | `(2,0)` | 2F SE Optional Skylight *(opt)* | N: `U01` | 2 Cave Bats | `d6_2f_se_skylight_chest` *(+ non-check supply nook)* | Optional skylight vent puzzle (§6 #1 default). |
| `B01` | B1 | `(1,1)` | B1 Lower Shaft Basin | Up: `R02` (I), W: `B02` (I), E: `B03` (K4), N: `B05` (shortcut) | 1 Barkguard, 1 Lashvine | `d6_b1_c2_shell` | Post-Lantern B1 hub; C2 Barkhide Shell brace; rising lift. |
| `B02` | B1 | `(0,1)` | B1 West Channel *(opt)* | E: `B01` (I) | 2 Gustwings | `d6_b1_west_chest` | Optional timed ice-bridge mastery room. |
| `B03` | B1 | `(2,1)` | B1 East Lock Hall | W: `B01` (K4), N: `B04` | 1 Rootbound Husk, 1 Lashvine, 1 Cave Bat | — | Timed ice-platform + flame-jet chain before mini-boss. |
| `B04` | B1 | `(2,2)` | B1 Mini-Boss Arena | S: `B03`, W: `B05` | Mini-boss: Dungeon 6 Mini-Boss (1) | `d6_miniboss_chest` | Post-Lantern arena; freeze heated floor for footing. |
| `B05` | B1 | `(1,2)` | B1 Thermal Valve B Room | E: `B04`, S: `B01` (shortcut) | 1 Barkguard, 1 Gustwing | `d6_b1_valve_b_chest` | Houses Thermal Valve B + S rising-platform loop to `B01`. |

*Regular enemy total: 31 (0–3 per room; all deal 1 damage).*

---

## Check Pool (16 Shuffleable Checks + Boss Reward)

| Check ID | Room | Vanilla Item *(Placeholder)* | Direct Gate | Worst-Case Keys | Quick Dip? | C2? |
| --- | --- | --- | --- | --- | --- | --- |
| `d6_hub_chest` | `R02` | Dungeon Map | None | 0 | Yes | — |
| `d6_hub_big_chest` | `R02` | Frostbloom Lantern | Boss Key (Big Chest) | 0 | — | — |
| `d6_west_c2_ember` | `R03` | Currency Shard | Emberseed | 0 | — | Yes |
| `d6_sw_alcove_chest` | `R04` | Wayfinder | None | 0 | Yes | — |
| `d6_se_key_chest` | `R06` | Small Key 1 | None | 0 | Yes | — |
| `d6_east_ascent_chest` | `R05` | Small Key 2 | None (enemy clear) | 0 | Yes | — |
| `d6_2f_rim_chest` | `U02` | Small Key 3 | Lock 1 | 2 *(1 w/o Lantern)* | — | — |
| `d6_2f_rim_c2_whip` | `U02` | Currency Shard | Lock 1 + Vine Whip | 2 *(1 w/o Lantern)* | — | Yes |
| `d6_2f_se_skylight_chest` | `U07` | Currency Shard | Lock 1 | 2 *(1 w/o Lantern)* | — | — |
| `d6_2f_valve_a_chest` | `U04` | Small Key 4 | Lock 1 + Lock 2 | 4 | — | — |
| `d6_2f_ne_vent_chest` | `U05` | Currency Shard | Lock 1 + Lock 3 | 4 | — | — |
| `d6_boss_key_chest` | `U06` | Boss Key | Lock 1 + Lock 3 | 4 | — | — |
| `d6_b1_west_chest` | `B02` | Currency Shard | Frostbloom Lantern | 0 | — | — |
| `d6_b1_c2_shell` | `B01` | Currency Shard | Frostbloom Lantern + Barkhide Shell | 0 | — | Yes |
| `d6_miniboss_chest` | `B04` | Currency Shard | Frostbloom Lantern + Lock 4 | 4 | — | — |
| `d6_b1_valve_b_chest` | `B05` | Currency Shard | Frostbloom Lantern + Lock 4 | 4 | — | — |
| *Boss reward* | `R08` | Progression Reward | Thermal Valve A + B (+ Lantern) | 4 | — | — |

---

## Encounters & Difficulty Step-Up vs Dungeon 5 (`DR10`, `DR14`)

- **Mini-boss — Dungeon 6 Mini-Boss (22 HP, 1 damage, 3 phases):** Placed on B1 *after* Frostbloom Lantern in `B04`. Periodically heats floor tiles into hazards; player must freeze temporary ice footing while snuffing sweeping flame jets and freezing adds.
- **Boss — Dungeon 6 Boss (36 HP, 1 damage, 3 phases):** Multi-layered final exam combining timed ice-bridge creation over liquid hazards, flame-jet snuffing, and freezing fast-moving phase-3 attacks to open sword windows.

| DR14 Lever | Dungeon 5 | Dungeon 6 |
| --- | --- | --- |
| Puzzle steps per gate | 3–4-step brace + reflection relay | 4-step timed state chains (freeze → snuff → switch → drop before melt) |
| Enemy roles & mixes | Turret-backed mixed trios | Fastest mixed trios + freeze-state manipulation on plates/hazards |
| Room hazards | Gust corridors, seed crossfire | Timed melting ice bridges, alternating flame jets, heated floor tiles |
| Mini-boss / Boss | 20 HP 3-ph / 32 HP 3-ph | 22 HP 3-ph / 36 HP 3-ph |
| Budget check (flat) | 18 rms, 1 sw, 3 C2 | 20 rms (budget 18–22, ≤22 cap), 2 sw (≤2), 3 C2 (≤3) |

---

## Loops, Shortcuts & Randomizer Pacing (`DR7`, `DR16`)

- **Graph loops:** 23 edges, 20 rooms → `23 - 20 + 1 = 4` loops (≥2).
- **Shortcuts:** `U06→U02`, `U02→R02` central shaft drop, `U03→R03` west drop, `B05→B01` rising-platform loop back to `R02`. Max dead-end backtrack: 1 room.
- **Quick-dip checks (`DR16`):** **4 checks** within 2–3 rooms of 1F Entrance/Hub.
- **Go-mode run (`DR16`):** `R01 → R02 → R07 → R08` = **4 rooms** (≤8). All unlocked doors, thermal valves, and shaft states persist.

---

## DR Compliance Checklist

| Rule | Target | This Spec | Pass |
| --- | --- | --- | --- |
| `DR1` Rooms | 18–22 | 20 | Yes |
| `DR2` Checks | 14–18; 0.65–0.90/rm | 16; 0.80/rm | Yes |
| `DR3` Floors | 2–3 (interacting) | 3 (2F vents/drops + 1F/B1 shaft) | Yes |
| `DR4` Small keys | 3–5; 0.18–0.30/rm; choice | 4 (0.20/rm); 2F K2/K3 choice | Yes |
| `DR5` Boss Key | Varied role; return ≤3 rms | Hub Big Chest; 2-rm drop return | Yes |
| `DR6` Hub & preview | ≥3 exits, landmark, preview | `R02` (4 exits+shaft, Big Chest+N seal) | Yes |
| `DR7` Loops | ≥2 loops, ≤2-rm dead ends | 4 loops, max 1-rm dead end | Yes |
| `DR8` Macro-gimmick | Physical + ≥4 puzzle types | Cross-floor thermal shaft + 6 types | Yes |
| `DR9` Item timing | Differs from D5 | Mid (~55%) vs D5 early-mid (~35%) | Yes |
| `DR10` Mini-boss | Tests own item | B04 mini-boss after Frostbloom Lantern | Yes |
| `DR11` Distant switches | 0–2 | 2 (Thermal Valves A + B) | Yes |
| `DR12` Optional & C2 | ≤1/3 opt; 2–3 C2 | 3/20 (15.0%) opt; 3 C2 in existing | Yes |
| `DR13` Skeleton | Differs ≥3 dims from D5 | Vertical drop-shaft/skylight (5 dims) | Yes |
| `DR14` Difficulty | Step-up via levers | 4-step timed freeze/jet, 22/36 HP | Yes |
| `DR15` Worst-case keys | Quantified, staged | 5/16 checks need all 4 keys | Yes |
| `DR16` Dip & go-mode | ≥3 dips, ≤8 go-mode | 4 quick dips, 4-rm go-mode | Yes |

---

## Superseded Design (pre-Dec 30, 2026)

The paused scope-test draft (`d514f09`) had 34 rooms (3 floors: 26 main, 4 upper, 4 lower), 3 small keys (0.09/rm), 30 checks + boss reward, 5 required distant switches, and 7 C2 hooks. This redesign cuts 14 rooms, 14 checks, 3 switches, and 4 C2 hooks while raising key density to 0.20/rm.
