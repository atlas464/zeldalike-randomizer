# Dungeon 1: Ember Crypt

**Build status:** built on `main` (13 rooms) to this Dec 30, 2026 redesign; see [README Build status](../README.md#build-status). Overworld entrance: clock hour 1, `Door1` on D4, labeled `Dungeon 1`. Leaving returns to `FromCave`.

Purpose: authoritative mechanical layout spec for Dungeon 1 under `DR1`–`DR16`, `C1`/`C2` ([LEVEL_DESIGN.md](LEVEL_DESIGN.md)), and `I1`–`I11` ([ITEM_DESIGN.md](ITEM_DESIGN.md)).

> **Placeholder:** Emberseed (and every other dungeon item named in this spec) is a placeholder: not final, pending Bryce's item decisions.

---

## Overview

- **Label:** Dungeon 1: Ember Crypt (existing visual/art reference: [art/THEMES.md](art/THEMES.md), [art/README.md](art/README.md)).
- **Archetype (`DR13`):** Guided hub-and-spoke, single floor.
- **Rooms (`DR1`, `DR3`):** **13 rooms** on **1 floor** (1F). **2 optional rooms** (15.4%, ≤33.3% per `DR12`).
- **Own item (`DR9`):** **Emberseed** (*Placeholder: not final, pending Bryce's item decisions*) — fires a straight-line flame projectile that lights braziers, burns vine curtains, melts ice, and burns foes. Acquired **early-mid (~30% of critical path)** in `R06 North Item Vault` via a local brazier puzzle (no mini-boss gate).
- **Keys & Boss Key (`DR4`, `DR5`):** **2 small keys** (0.15/room, intro tier) + **1 Boss Key** (opens the **Boss Door** between `R12` and `R13`).
- **Checks (`DR2`):** **10 shuffleable checks** + boss reward (Heart Container; final unless Bryce changes it). Density: **0.77 checks/room**.
- **Required distant switches (`DR11`):** **0** (local in-room braziers and linked floor channels only).
- **C2 hooks (`DR12`):** **2** (Vine Whip, Galeleaf Fan), both inside existing rooms.
- **Constraints:** **C1** (only Emberseed + local keys required inside the dungeon; entrance access may require other items), **C2** (other dungeon items open optional checks only), every check shuffleable by default, worst-case small-key logic, all enemies deal 1 damage.
- **§6 Defaults applied:** `#4` room budget cap (12–14 for D1). No non-check optional alcoves, no surplus keys, and standard Boss Door role for the Boss Key.

---

## Signature Macro-Gimmick (`DR8`)

**Linked channel circuit:** lighting a brazier in `R02 Central Hub` (or an adjacent channel room) transmits fire along recessed floor channels into connected rooms, clearing shared vine barriers and lighting dark alcoves across room boundaries.

**Local puzzle types (4):**
1. Local brazier lighting (introduce: straight-line shot onto an unlit brazier).
2. Vine-curtain burning (develop: clear blocked doorways and hidden alcoves).
3. Linked floor-channel routing (twist: light a hub/east brazier to transmit fire through a wall channel to open a remote barrier).
4. Timed/combat brazier clearing (conclude: burn thorn cover during the mini-boss and boss fights).

---

## Full Dungeon Map (1F — 13 Rooms)

### ASCII Grid (1F)

Legend: `===` open door | `=[K1]=` small-key lock | `=[BK]=` Boss Key door | `=[I]=` Emberseed gate | `--v` / `<--` one-way drop | `<~>` unlockable shortcut (from marked side). Coordinates are `(x,y)` with North up.

```text
y=3                    [R12 (1,3) Boss Antechamber] ==[BK]== [R13 (2,3) Boss Room]
                                    ||
                                   [I]
                                    ||
y=2  [R04 (0,2) West Key] <~[I]~ [R06 (1,2) Item Vault] <--(drop)-- [R11 (2,2) Boss Key] ==[K2]== [R10 (3,2) East Channel]
              ||                          ||                                  ^                             ||
             open                   open (brazier)                      (shortcut S)                       open
              ||                          ||                                  v                             ||
y=1  [R03 (0,1) West Brazier] === [R02 (1,1) Central Hub] ==[K1]== [R07 (2,1) East Entry] ===[I]=== [R08 (3,1) Mini-Boss]
              ||                          ||                                                                ||
             open                        open                                                              open
              ||                          ||                                                                ||
y=0  [R05 (0,0) SW Alcove*]       [R01 (1,0) Entrance]                                              [R09 (3,0) SE Vault*]

* Optional room (R05, R09).
```

### Mermaid Graph (All 13 Rooms)

```mermaid
graph TD
  R01["R01 (1,0) Entrance"] ---|open| R02["R02 (1,1) Central Hub"]
  R02 ---|open| R03["R03 (0,1) West Brazier Room"]
  R03 ---|open| R05["R05 (0,0) SW Alcove (opt)"]
  R03 ---|open| R04["R04 (0,2) West Key Room"]
  R04 -.->|shortcut: Emberseed| R06["R06 (1,2) North Item Vault"]
  R02 ---|open: hub brazier| R06
  R02 ---|Lock 1: Small Key| R07["R07 (2,1) East Entry Hall"]
  R07 ---|Emberseed gate| R08["R08 (3,1) Mini-Boss Arena"]
  R08 ---|open| R09["R09 (3,0) SE Optional Vault (opt)"]
  R08 ---|open| R10["R10 (3,2) East Channel Room"]
  R10 ---|Lock 2: Small Key| R11["R11 (2,2) Boss Key Vault"]
  R11 -->|one-way drop W| R06
  R11 -.->|shortcut gate S| R07
  R06 ---|Emberseed gate| R12["R12 (1,3) Boss Antechamber"]
  R12 ---|Boss Door: Boss Key| R13["R13 (2,3) Boss Room"]
```

---

## Critical Path & Item Timing (`DR6`, `DR9`)

- **Hub & goal preview (`DR6`):** `R02 Central Hub` has 4 exits (S, W, N, E) and a central brazier-channel basin landmark. From `R02` looking North, the player sees the sealed `R06 Item Vault` channel and the north vine-curtain leading toward the Boss Wing.
- **Vanilla critical path (10 beats):**
  1. `R01 Entrance` → `R02 Central Hub` (Dungeon Map; see vine obstacles and Lock 1).
  2. `R02` → `R03 West Brazier Room` → `R04 West Key Room` (**Small Key 1**).
  3. Return to `R02` → solve hub brazier circuit → `R06 North Item Vault` (**Emberseed**, **~30% in**).
  4. Reopen `R02` East via **Lock 1** → `R07 East Entry Hall` (**Small Key 2**).
  5. Burn vine barrier → `R08 Mini-Boss Arena` (defeat **Bramble Stalker** using Emberseed + sword).
  6. `R08` → `R10 East Channel Room` (linked channel puzzle) → **Lock 2** → `R11 Boss Key Vault` (**Boss Key**).
  7. Take one-way drop West from `R11` → `R06` (2 rooms to Boss Door, ≤3 per `DR5`), plus unlock South shortcut `R11 → R07`.
  8. `R06` → burn North barrier → `R12 Boss Antechamber` → **Boss Door** → `R13 Boss Room` (**Briarheart**).
- **Pre-item obstacles (`DR9`):** Player passes **3 visible Emberseed obstacles** before pickup: vine barrier on `R04→R06`, vine barrier on `R06→R12`, and unlit channel braziers in `R02`/`R03`. Getting Emberseed reopens **2 return routes** (`R04→R06` loop, `R06→R12` Boss Wing) and **1 optional cache** (`R09 SE Vault` behind `R08`).

---

## Keys, Locks & Worst-Case Logic (`DR4`, `DR5`, `DR15`)

- **Small keys:** 2 interchangeable dungeon-local keys (`d1_west_key_chest`, `d1_east_entry_chest`).
- **Staged lock structure (`DR15`):**
  - **Lock 1** (`R02 → R07`) gates the entire East Wing.
  - **Lock 2** (`R10 → R11`) sits strictly *inside* the East Wing behind Lock 1. Because Lock 2 is unreachable until Lock 1 is open, a player can never waste Key 1 on Lock 2 before opening Lock 1.
- **Worst-case key cost:**
  - **0 keys:** 6 of 10 checks
  - **1 key:** 3 of 10 checks (`R07`, `R08`, `R09`)
  - **2 keys (all keys):** **1 of 10 checks** (10%: `d1_boss_key_chest`)
- **Boss Key return (`DR5`):** `R11` → one-way drop W → `R06` → N → `R12` Boss Door (**2 rooms**, ≤3).

---

## Room-by-Room Table (13 Rooms)

| ID | Coords | Functional Name | Connections | Regular Enemies | Checks | Mechanical Beat |
| --- | --- | --- | --- | --- | --- | --- |
| `R01` | `(1,0)` | Entrance | N: `R02` (open) | 0 | — | Safe entry; shows recessed floor channel leading North. |
| `R02` | `(1,1)` | Central Hub | S: `R01`, W: `R03`, N: `R06` (brazier), E: `R07` (Lock 1) | 2 Beetles | `d1_hub_chest`, `d1_hub_c2_whip` | Central landmark basin; previews N goal; C2 Vine Whip post. |
| `R03` | `(0,1)` | West Brazier Room | E: `R02`, S: `R05`, N: `R04` | 2 Beetles | — | Introduces floor-channel link and local switch gate. |
| `R04` | `(0,2)` | West Key Room | S: `R03`, E: `R06` (Emberseed shortcut) | 1 Beetle, 1 Cave Bat | `d1_west_key_chest`, `d1_west_c2_fan` | Combat-clear key chest; C2 Galeleaf Fan wind-wheel; burnable return loop. |
| `R05` | `(0,0)` | Southwest Alcove *(opt)* | N: `R03` | 1 Cave Bat | `d1_sw_alcove_chest` | Quick-dip optional alcove with simple switch chest. |
| `R06` | `(1,2)` | North Item Vault | S: `R02`, W: `R04` (shortcut), E: `R11` (drop-in), N: `R12` (Emberseed) | 0 | `d1_item_vault_chest` | Safe intro room for Emberseed; immediate target brazier + North vine gate. |
| `R07` | `(2,1)` | East Entry Hall | W: `R02` (Lock 1), N: `R11` (shortcut), E: `R08` (Emberseed) | 2 Beetles | `d1_east_entry_chest` | Develops straight-line Emberseed shot across gap onto brazier. |
| `R08` | `(3,1)` | East Mini-Boss Arena | W: `R07` (Emberseed), S: `R09`, N: `R10` | Mini-boss: Bramble Stalker (1) | `d1_miniboss_chest` | Doors seal; Emberseed burns thorn cover to open charge lane. |
| `R09` | `(3,0)` | Southeast Optional Vault *(opt)* | N: `R08` | 2 Cave Bats | `d1_se_vault_chest` | Optional mastery brazier-timing puzzle. |
| `R10` | `(3,2)` | East Channel Room | S: `R08`, W: `R11` (Lock 2) | 2 Beetles, 1 Cave Bat | — | Twist: light linked channel brazier to clear barrier protecting Lock 2. |
| `R11` | `(2,2)` | Boss Key Vault | E: `R10` (Lock 2), W: `R06` (one-way drop), S: `R07` (shortcut) | 1 Beetle | `d1_boss_key_chest` | Boss Key pickup; opens one-way drop W to `R06` and shortcut S to `R07`. |
| `R12` | `(1,3)` | Boss Antechamber | S: `R06` (Emberseed), E: `R13` (Boss Door) | 0 | — | Safe breather room + refills; Boss Door East. |
| `R13` | `(2,3)` | Boss Room | W: `R12` (Boss Door) | Boss: Briarheart (1) | Boss reward (Heart Container) | Final exam: burn vine armor + stun exposed core in phase 2. |

*Regular enemy total: 14 (10 Beetles, 4 Cave Bats; 0–3 per room; all deal 1 damage).*

---

## Check Pool (10 Shuffleable Checks + Boss Reward)

| Check ID | Room | Vanilla Item *(Placeholder)* | Direct Gate | Worst-Case Keys | Quick Dip? | C2? |
| --- | --- | --- | --- | --- | --- | --- |
| `d1_hub_chest` | `R02` | Dungeon Map | None | 0 | Yes | — |
| `d1_hub_c2_whip` | `R02` | Currency Shard | Vine Whip | 0 | — | Yes |
| `d1_sw_alcove_chest` | `R05` | Wayfinder | None | 0 | Yes | — |
| `d1_west_key_chest` | `R04` | Small Key 1 | None | 0 | Yes | — |
| `d1_west_c2_fan` | `R04` | Currency Shard | Galeleaf Fan | 0 | — | Yes |
| `d1_item_vault_chest` | `R06` | Emberseed | None (local brazier) | 0 | Yes | — |
| `d1_east_entry_chest` | `R07` | Small Key 2 | Lock 1 | 1 | — | — |
| `d1_miniboss_chest` | `R08` | Currency Shard | Lock 1 + Emberseed | 1 | — | — |
| `d1_se_vault_chest` | `R09` | Currency Shard | Lock 1 + Emberseed | 1 | — | — |
| `d1_boss_key_chest` | `R11` | Boss Key | Lock 1 + Lock 2 + Emberseed | 2 | — | — |
| *Boss reward* | `R13` | Heart Container | Emberseed + Boss Key | 0 (via `R06→R12`) | — | — |

---

## Encounters & Difficulty Baseline (`DR10`, `DR14`)

- **Mini-boss — Bramble Stalker (8 HP, 1 damage):** Placed *after* Emberseed in `R08`. Revised so its arena begins with thorn barriers blocking its charge lane; burning them with Emberseed forces a straight charge, exposing its rear to sword hits.
- **Boss — Briarheart (12 HP, 1 damage, 2 phases):** Stationary core behind vine armor. Emberseed burns armor for 6 s; in phase 2, Emberseed stuns the exposed core for 0.8 s while avoiding root sweeps and vine hazards.
- **Difficulty baseline (`DR14`):** Intro tier — 1-step local puzzles, single-role regular enemies (Beetle 3 HP, Cave Bat 2 HP), 0 floor pits, 2-phase boss.

---

## Loops, Shortcuts & Randomizer Pacing (`DR7`, `DR16`)

- **Graph loops:** 15 edges, 13 rooms → `15 - 13 + 1 = 3` loops (≥2): (1) `R02→R03→R04→R06→R02`, (2) `R02→R07→R08→R10→R11→R06→R02`, (3) `R07→R08→R10→R11→R07`.
- **Shortcuts:** `R04→R06` burnable loop, `R11→R06` one-way drop, `R11→R07` unlockable gate. No dead-end backtrack exceeds 1 room.
- **Quick-dip checks (`DR16`):** **4 checks** within 2–3 rooms of Entrance/Hub (`d1_hub_chest`, `d1_sw_alcove_chest`, `d1_west_key_chest`, `d1_item_vault_chest`).
- **Go-mode run (`DR16`):** `R01 → R02 → R06 → R12 → R13` = **5 rooms** (≤8). All unlocked doors, lit channels, and shortcuts persist across re-entries.

---

## DR Compliance Checklist

| Rule | Target | This Spec | Pass |
| --- | --- | --- | --- |
| `DR1` Rooms | 12–14 | 13 | Yes |
| `DR2` Checks | 9–12; 0.65–0.90/rm | 10; 0.77/rm | Yes |
| `DR3` Floors | 1 | 1 | Yes |
| `DR4` Small keys | 2 (intro) | 2 (0.15/rm) | Yes |
| `DR5` Boss Key | Return ≤3 rms | Boss Door; 2-rm drop return | Yes |
| `DR6` Hub & preview | ≥3 exits, landmark, preview | `R02` (4 exits, basin, N preview) | Yes |
| `DR7` Loops | ≥2 loops, ≤2-rm dead ends | 3 loops, max 1-rm dead end | Yes |
| `DR8` Macro-gimmick | Physical + ≥4 puzzle types | Linked channel circuit + 4 types | Yes |
| `DR9` Item timing | Varied; ≥3 seen, ≥2 return | Early-mid (~30%), 3 seen, 2 return | Yes |
| `DR10` Mini-boss | Tests own item | Bramble Stalker after Emberseed | Yes |
| `DR11` Distant switches | 0–1 (D1: 0) | 0 | Yes |
| `DR12` Optional & C2 | ≤1/3 opt; 2–3 C2 | 2/13 (15.4%) opt; 2 C2 in existing | Yes |
| `DR13` Skeleton | Distinct archetype | Guided hub-and-spoke | Yes |
| `DR14` Difficulty | Baseline intro levers | 1-step, 2–3 HP foes, 2-phase boss | Yes |
| `DR15` Worst-case keys | Quantified, staged | 1/10 checks need all 2 keys | Yes |
| `DR16` Dip & go-mode | ≥3 dips, ≤8 go-mode | 4 quick dips, 5-rm go-mode | Yes |

---

## Superseded Design (pre-Dec 30, 2026)

The previous built spec on `main` had 13 rooms (1 floor), 2 small keys, 10 checks + boss reward, 0 distant switches, and 3 C2 hooks (Burrow Form, Galeleaf Fan, Vine Whip). It placed Bramble Stalker *before* Emberseed in `(0,2)` (making it sword-only) and had no cross-room macro-gimmick.
