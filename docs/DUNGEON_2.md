# Dungeon 2: Hanging Canopy

**Build status:** built on `main` (16 rooms) to this Dec 30, 2026 redesign; see [README Build status](../README.md#build-status). Overworld entrance: clock hour 2, `Door2` on D4, labeled `Dungeon 2`. Leaving returns to `FromCanopy`.

Purpose: authoritative mechanical layout spec for Dungeon 2 under `DR1`–`DR16`, `C1`/`C2` ([LEVEL_DESIGN.md](LEVEL_DESIGN.md)), and `I1`–`I11` ([ITEM_DESIGN.md](ITEM_DESIGN.md)).

> **Placeholder:** Vine Whip (and every other dungeon item named in this spec) is a placeholder: not final, pending Bryce's item decisions.

---

## Overview

- **Label:** Dungeon 2: Hanging Canopy (existing visual/art reference: [art/THEMES.md](art/THEMES.md), [art/README.md](art/README.md)).
- **Archetype (`DR13`):** Vertical multi-ledge / drop-loop dungeon (differs from D1 in: 2 interacting floors, mid item timing, simultaneous 2-door key-choice landing on 2F, 1 required distant switch).
- **Rooms (`DR1`, `DR3`):** **16 rooms** across **2 interacting floors** (1F: 11, 2F: 5). **3 optional rooms** (18.8%, ≤33.3% per `DR12`).
- **Own item (`DR9`):** **Vine Whip** (*Placeholder: not final, pending Bryce's item decisions*) — swings from posts across pits, pulls items/switches/enemy shields, and lashes foes. Acquired **mid (~50% of critical path)** in `U02 2F Item Chamber`.
- **Keys & Boss Key (`DR4`, `DR5`):** **3 small keys** (0.19/room, within 0.18–0.30) + **1 Boss Key** (opens the **Boss Door** between `R10` and `R11`).
- **Checks (`DR2`):** **12 shuffleable checks** + boss reward (Heart Container; progression reward planned). Density: **0.75 checks/room**.
- **Required distant switches (`DR11`):** **1** (`Counterweight Switch` in `U04`, visibly lowers the central bridge in `R02 1F Central Hub`).
- **C2 hooks (`DR12`):** **2** (Emberseed, Galeleaf Fan), both inside existing rooms.
- **Constraints:** **C1**, **C2**, every check shuffleable by default, worst-case small-key logic, all enemies deal 1 damage.
- **§6 Defaults applied:** `#1` non-check optional reward (1 healing/currency alcove in `U03 2F West Drop Room`), `#4` room budget cap (14–17 for D2).

---

## Signature Macro-Gimmick (`DR8`)

**Counterweight bridge & drop-hatch system:** pulling the 2F counterweight mechanism in `U04` lowers the suspended bridge across `R02 1F Central Hub` and opens 2F floor drop-hatches (`U02`, `U03`, `U05`) that land directly onto isolated 1F ledges aligned below them.

**Cross-floor physical interactions (`DR3`):**
- `U02 (1,1)` drops directly onto `R02 (1,1)` 1F Central Hub.
- `U03 (0,1)` drops directly onto `R03 (0,1)` 1F West isolated ledge.
- `U05 (1,2)` drops directly onto `R09 (1,2)` 1F North Mini-Boss Arena.
- `U04 (2,2)` counterweight switch physically lowers the `R02 → R09` bridge on 1F.

**Local puzzle types (5):**
1. Single-post pit swing (introduce: 1 post over a short pit).
2. Shield-pull combat puzzle (develop: whip Barkguard's front shield to expose it).
3. Multi-post grapple chain (develop: consecutive swings over pits in `R08`/`U05`).
4. Cross-floor drop alignment (twist: choose 2F drop-hole to land on specific 1F ledge).
5. Counterweight + whip switch activation (conclude: pull distant lever + boss pod-pulls).

---

## Full Dungeon Map (2 Floors — 16 Rooms)

### ASCII Grid — 1F (11 Rooms)

Legend: `===` open | `=[K1]=` small-key lock | `=[BK]=` Boss Key | `=[I]=` Vine Whip gate | `=[SW+I]=` Counterweight + Vine Whip | `<~>` shortcut | `[Up/Dn]` aligned 2F stair/drop.

```text
y=3                                              [R11 (2,3) 1F Boss Room]
                                                           ||
                                                          [BK]
                                                           ||
y=2  [R04 (0,2) 1F NW Ledge]      [R09 (1,2) 1F Mini-Boss] === [R10 (2,2) 1F Boss Antechamber]
              ||                      (drop-in from U05)                   ^
             [I]                            ||                       (shortcut S)
              ||                         [SW+I]                            v
y=1  [R03 (0,1) 1F West Pit] === [R02 (1,1) 1F Central Hub] === [R06 (2,1) 1F East Ascent] ==[I]== [R08 (3,1) 1F Far East*]
       (drop-in from U03)           (drop-in from U02)             (Up [K1] to U01)
              ||                            ||                             ||
             open                          open                           open
              ||                            ||                             ||
y=0  [R05 (0,0) 1F SW Nook*]      [R01 (1,0) 1F Entrance]       [R07 (2,0) 1F SE Key Room]

* Optional room (R05, R08).
```

### ASCII Grid — 2F (5 Rooms, aligned over 1F)

```text
y=2                               [U05 (1,2) 2F Boss Key] ==[I]== [U04 (2,2) 2F Counterweight]
                                     (drop Dn to R09)                         ||
                                                                             [K3]
                                                                              ||
y=1  [U03 (0,1) 2F West Drop*] ==[I]== [U02 (1,1) 2F Item Chamber] ==[K2]== [U01 (2,1) 2F Split Landing]
        (drop Dn to R03)                   (drop Dn to R02)                  (Dn [K1] to R06)

* Optional room (U03; holds non-check supply cache per §6 #1 default).
```

### Mermaid Graph (All 16 Rooms)

```mermaid
graph TD
  R01["R01 1F (1,0) Entrance"] ---|open| R02["R02 1F (1,1) Central Hub"]
  R02 ---|open| R03["R03 1F (0,1) West Pit Hall"]
  R03 ---|open| R05["R05 1F (0,0) SW Nook (opt)"]
  R03 ---|Vine Whip| R04["R04 1F (0,2) NW Ledge"]
  R02 ---|open| R06["R06 1F (2,1) East Ascent"]
  R06 ---|open| R07["R07 1F (2,0) SE Key Room"]
  R06 ---|Vine Whip| R08["R08 1F (3,1) Far East Cache (opt)"]
  R02 ---|Counterweight + Vine Whip| R09["R09 1F (1,2) Mini-Boss Arena"]
  R09 ---|open| R10["R10 1F (2,2) Boss Antechamber"]
  R10 -.->|shortcut gate S| R06
  R10 ---|Boss Door: Boss Key| R11["R11 1F (2,3) Boss Room"]
  R06 ---|Lock 1 Up: Small Key| U01["U01 2F (2,1) Split Landing"]
  U01 ---|Lock 2 W: Small Key| U02["U02 2F (1,1) Item Chamber"]
  U02 ---|Vine Whip| U03["U03 2F (0,1) West Drop (opt)"]
  U03 -->|one-way drop Dn| R03
  U02 -->|one-way drop Dn| R02
  U01 ---|Lock 3 N: Small Key| U04["U04 2F (2,2) Counterweight Room"]
  U04 ---|Vine Whip| U05["U05 2F (1,2) Boss Key Perch"]
  U05 -->|one-way drop Dn| R09
```

---

## Critical Path & Item Timing (`DR6`, `DR9`)

- **Hub & goal preview (`DR6`):** `R02 1F Central Hub` has 4 exits and a central suspended counterweight bridge landmark. From `R02` looking North, the player sees the raised bridge leading to `R09` and the Boss Wing beyond.
- **Vanilla critical path:**
  1. `R01` → `R02` (Dungeon Map) → `R06` (**Small Key 2**) and `R07` (**Small Key 1**).
  2. Open **Lock 1** (`R06 → U01 2F Split Landing`, **Small Key 3**). Player now holds **2 keys** facing **Lock 2 (W)** and **Lock 3 (N)** simultaneously (**DR4 real key choice**).
  3. Open **Lock 2** → `U02 2F Item Chamber` (**Vine Whip**, **~50% in**). Drop to `R02` (or swing to `U03` and drop to `R03`).
  4. Return to `U01` → open **Lock 3** → `U04 2F Counterweight Room` (pull **Counterweight Switch**, visibly lowering `R02` bridge) → swing W to `U05 2F Boss Key Perch` (**Boss Key**).
  5. Drop from `U05` → `R09 1F Mini-Boss Arena` (defeat **Canopy Snapper** using Vine Whip + sword) → `R10` (unlock S shortcut to `R06`) → **Boss Door** → `R11` (**Boughmother**).
- **Pre-item obstacles (`DR9`):** Player passes **4 visible Vine Whip posts** before pickup (`R03→R04`, `R06→R08`, `R02→R09`, `U04→U05`). Acquiring Vine Whip reopens **2 critical return routes** (`R02→R09`, `U04→U05`) and **2 optional caches** (`R04`, `R08`).

---

## Keys, Locks & Worst-Case Logic (`DR4`, `DR5`, `DR15`)

- **Small keys:** 3 interchangeable dungeon-local keys (`d2_se_key_chest`, `d2_east_ascent_chest`, `d2_2f_landing_chest`).
- **Staged + choice lock structure (`DR4`, `DR15`):**
  - **Lock 1** (`R06 → U01`) is staged: Locks 2 and 3 are unreachable until Lock 1 is open (worst-case 1 key).
  - **Lock 2** (`U01 → U02`) and **Lock 3** (`U01 → U04`) sit simultaneously off `U01` (real 2-door choice; worst-case 3 keys).
- **Worst-case key cost:**
  - **0 keys:** 8 of 12 checks
  - **1 key:** 2 of 12 checks (`U01` chests)
  - **3 keys (all keys):** **2 of 12 checks** (16.7%: `d2_item_chamber_chest`, `d2_boss_key_chest`)
- **Boss Key return (`DR5`):** `U05` → drop Down → `R09` → E → `R10` Boss Door (**2 rooms**, ≤3).

---

## Room-by-Room Table (16 Rooms)

| ID | Floor | Coords | Functional Name | Connections | Regular Enemies | Checks | Mechanical Beat |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `R01` | 1F | `(1,0)` | 1F Entrance | N: `R02` | 0 | — | Entry breather; sightline to Hub bridge. |
| `R02` | 1F | `(1,1)` | 1F Central Hub | S: `R01`, W: `R03`, E: `R06`, N: `R09` (SW+I), Up-drop: `U02` | 1 Barkguard, 1 Beetle | `d2_hub_chest` | Landmark counterweight bridge; previews N route. |
| `R03` | 1F | `(0,1)` | 1F West Pit Hall | E: `R02`, S: `R05`, N: `R04` (I), Up-drop: `U03` | 1 Lashvine, 1 Cave Bat | `d2_west_c2_ember` | Previews whip post N; C2 Emberseed vine cache. |
| `R04` | 1F | `(0,2)` | 1F Northwest Ledge | S: `R03` (I) | 1 Barkguard, 1 Lashvine | `d2_nw_ledge_chest` | Post-whip single-post swing reward. |
| `R05` | 1F | `(0,0)` | 1F Southwest Nook *(opt)* | N: `R03` | 2 Beetles | `d2_sw_nook_chest` | Quick-dip combat alcove. |
| `R06` | 1F | `(2,1)` | 1F East Ascent Hall | W: `R02`, S: `R07`, E: `R08` (I), N: `R10` (shortcut), Up: `U01` (K1) | 2 Barkguards | `d2_east_ascent_chest` | Enemy-clear key chest; Lock 1 stairwell Up. |
| `R07` | 1F | `(2,0)` | 1F Southeast Key Room | N: `R06` | 1 Lashvine, 1 Beetle | `d2_se_key_chest` | Quick-dip pit + reach-enemy key puzzle. |
| `R08` | 1F | `(3,1)` | 1F Far East Cache *(opt)* | W: `R06` (I) | 2 Cave Bats, 1 Lashvine | `d2_far_east_chest` | Optional multi-post grapple chain mastery. |
| `R09` | 1F | `(1,2)` | 1F North Mini-Boss Arena | S: `R02` (SW+I), E: `R10`, Up-drop: `U05` | Mini-boss: Canopy Snapper (1) | `d2_miniboss_chest` | Post-whip mini-boss arena; drop-in from `U05`. |
| `R10` | 1F | `(2,2)` | 1F Boss Antechamber | W: `R09`, S: `R06` (shortcut), N: `R11` (Boss Door) | 0 | — | Breather room; unlocks S shortcut to `R06`. |
| `R11` | 1F | `(2,3)` | 1F Boss Room | S: `R10` (Boss Door) | Boss: Boughmother (1) | Boss reward (Heart Container) | 3-phase Vine Whip final exam. |
| `U01` | 2F | `(2,1)` | 2F Split Landing | Dn: `R06` (K1), W: `U02` (K2), N: `U04` (K3) | 1 Barkguard, 1 Cave Bat | `d2_2f_landing_chest`, `d2_2f_landing_c2_fan` | Simultaneous Lock 2 / Lock 3 choice; C2 Galeleaf Fan wheel. |
| `U02` | 2F | `(1,1)` | 2F Item Chamber | E: `U01` (K2), W: `U03` (I), Dn: `R02` (drop) | 0 | `d2_item_chamber_chest` | Safe Vine Whip intro + drop-hatch to Hub. |
| `U03` | 2F | `(0,1)` | 2F West Drop Room *(opt)* | E: `U02` (I), Dn: `R03` (drop) | 1 Lashvine | *(Non-check refill/currency)* | Optional drop alignment to `R03` ledge (§6 #1 default). |
| `U04` | 2F | `(2,2)` | 2F Counterweight Room | S: `U01` (K3), W: `U05` (I) | 1 Barkguard, 1 Lashvine | — | Houses Counterweight Switch (visibly lowers `R02` bridge). |
| `U05` | 2F | `(1,2)` | 2F Boss Key Perch | E: `U04` (I), Dn: `R09` (drop) | 2 Cave Bats | `d2_boss_key_chest` | Multi-post whip crossing; Boss Key + drop to `R09`. |

*Regular enemy total: 21 (6 Barkguards, 5 Lashvines, 4 Beetles, 6 Cave Bats; 0–3 per room; all deal 1 damage).*

---

## Check Pool (12 Shuffleable Checks + Boss Reward)

| Check ID | Room | Vanilla Item *(Placeholder)* | Direct Gate | Worst-Case Keys | Quick Dip? | C2? |
| --- | --- | --- | --- | --- | --- | --- |
| `d2_hub_chest` | `R02` | Dungeon Map | None | 0 | Yes | — |
| `d2_west_c2_ember` | `R03` | Currency Shard | Emberseed | 0 | — | Yes |
| `d2_sw_nook_chest` | `R05` | Wayfinder | None | 0 | Yes | — |
| `d2_se_key_chest` | `R07` | Small Key 1 | None | 0 | Yes | — |
| `d2_east_ascent_chest` | `R06` | Small Key 2 | None (enemy clear) | 0 | Yes | — |
| `d2_nw_ledge_chest` | `R04` | Currency Shard | Vine Whip | 0 | — | — |
| `d2_far_east_chest` | `R08` | Currency Shard | Vine Whip | 0 | — | — |
| `d2_2f_landing_chest` | `U01` | Small Key 3 | Lock 1 | 1 | — | — |
| `d2_2f_landing_c2_fan` | `U01` | Currency Shard | Lock 1 + Galeleaf Fan | 1 | — | Yes |
| `d2_item_chamber_chest` | `U02` | Vine Whip | Lock 1 + Lock 2 | 3 | — | — |
| `d2_miniboss_chest` | `R09` | Currency Shard | Counterweight + Vine Whip | 0 (or 3 via `U05`) | — | — |
| `d2_boss_key_chest` | `U05` | Boss Key | Lock 1 + Lock 3 + Vine Whip | 3 | — | — |
| *Boss reward* | `R11` | Heart Container | Counterweight + Vine Whip + Boss Key | 0 (post-switch) | — | — |

---

## Encounters & Difficulty Step-Up vs Dungeon 1 (`DR10`, `DR14`)

- **Mini-boss — Canopy Snapper (12 HP, 1 damage, 2 phases):** Placed *after* Vine Whip in `R09`. Frontal hits deflect; Vine Whip pulls its anchor/shell during recovery or phase 2 grab windups to expose weak points.
- **Boss — Boughmother (18 HP, 1 damage, 3 phases):** Pulling seed pods with Vine Whip opens the core for 5 s (6.5 s when whipped below 12 HP); phase 2 widens sweeps and retracts branches; phase 3 adds a hero pull.

| DR14 Lever | Dungeon 1 | Dungeon 2 |
| --- | --- | --- |
| Puzzle steps per gate | 1-step (single brazier) | 2-step (2F switch + 1F bridge; drop alignment) |
| Enemy roles & mixes | Beetles (3 HP), Bats (2 HP) | Adds Barkguard (4 HP shield) + Lashvine (5 HP reach); mixed pairs |
| Room hazards | Static vine curtains | Pit gaps on both floors, drop-hole landings |
| Mini-boss / Boss | 8 HP 1-phase / 12 HP 2-phase | 12 HP 2-phase / 18 HP 3-phase |
| Budget check (flat) | 13 rms, 0 sw, 2 C2 | 16 rms (budget 14–17), 1 sw (≤1), 2 C2 (≤3) |

---

## Loops, Shortcuts & Randomizer Pacing (`DR7`, `DR16`)

- **Graph loops:** 19 edges, 16 rooms → `19 - 16 + 1 = 4` loops (≥2).
- **Shortcuts:** 3 cross-floor one-way drops (`U02→R02`, `U03→R03`, `U05→R09`) plus unlockable 1F gate `R10→R06`. Max dead-end backtrack: 1 room.
- **Quick-dip checks (`DR16`):** **4 checks** within 2–3 rooms of Entrance/Hub.
- **Go-mode run (`DR16`):** `R01 → R02 → R09 → R10 → R11` = **5 rooms** (≤8). All unlocked doors, switches, and shortcuts persist.

---

## DR Compliance Checklist

| Rule | Target | This Spec | Pass |
| --- | --- | --- | --- |
| `DR1` Rooms | 14–17 | 16 | Yes |
| `DR2` Checks | 11–14; 0.65–0.90/rm | 12; 0.75/rm | Yes |
| `DR3` Floors | 1–2 (interacting) | 2 (3 drops + 2F→1F bridge) | Yes |
| `DR4` Small keys | 2–3; 0.18–0.30/rm; choice | 3 (0.19/rm); `U01` 2-door choice | Yes |
| `DR5` Boss Key | Return ≤3 rms | Boss Door; 2-rm drop return | Yes |
| `DR6` Hub & preview | ≥3 exits, landmark, preview | `R02` (4 exits, bridge, N preview) | Yes |
| `DR7` Loops | ≥2 loops, ≤2-rm dead ends | 4 loops, max 1-rm dead end | Yes |
| `DR8` Macro-gimmick | Physical + ≥4 puzzle types | Counterweight bridges/hatches + 5 types | Yes |
| `DR9` Item timing | Differs from D1 | Mid (~50%) vs D1 early-mid (~30%) | Yes |
| `DR10` Mini-boss | Tests own item | Canopy Snapper after Vine Whip | Yes |
| `DR11` Distant switches | 0–1 | 1 (visibly lowers `R02` bridge) | Yes |
| `DR12` Optional & C2 | ≤1/3 opt; 2–3 C2 | 3/16 (18.8%) opt; 2 C2 in existing | Yes |
| `DR13` Skeleton | Differs ≥3 dims from D1 | Vertical drop-loop (differs in 4 dims) | Yes |
| `DR14` Difficulty | Step-up via levers | 2-step, shields/reach, pits, 3-ph boss | Yes |
| `DR15` Worst-case keys | Quantified, staged | 2/12 checks need all 3 keys | Yes |
| `DR16` Dip & go-mode | ≥3 dips, ≤8 go-mode | 4 quick dips, 5-rm go-mode | Yes |

---

## Superseded Design (pre-Dec 30, 2026)

The previous built spec on `main` had 18 rooms (16 main + 2 upper), 3 small keys, 15 checks + boss reward, 1 required switch, and 4 C2 hooks. It placed Canopy Snapper *before* Vine Whip in `(0,2)` (sword-only) and followed the same linear template as D1.
