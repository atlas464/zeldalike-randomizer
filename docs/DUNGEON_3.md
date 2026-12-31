# Dungeon 3

**Build status:** not on `main`; spec and art only (0 rooms on `main`); see [README Build status](../README.md#build-status). Redesigned Dec 30, 2026 under [DUNGEON_RULES.md](DUNGEON_RULES.md); the code on the unmerged `dungeon-3` branch predates this redesign and needs a rebuild.

Purpose: authoritative mechanical layout spec for Dungeon 3 under `DR1`–`DR16`, `C1`/`C2` ([LEVEL_DESIGN.md](LEVEL_DESIGN.md)), and `I1`–`I11` ([ITEM_DESIGN.md](ITEM_DESIGN.md)). Dungeon 3 has no final name yet (deferred by Bryce, Dec 27, 2026).

> **Placeholder:** Galeleaf Fan (and every other dungeon item named in this spec) is a placeholder: not final, pending Bryce's item decisions.

---

## Overview

- **Label:** Dungeon 3 (existing visual/art reference: Take A, Sunbleached Sky Shrine, in [art/dungeon3/THEMES_D3.md](art/dungeon3/THEMES_D3.md) and [art/README.md](art/README.md)).
- **Archetype (`DR13`):** Open multi-key hub with early item (differs from D2 in: open 4-wing hub with immediate 2-door key choice off 1F Hub, early item ~22% in, Boss Key opens an **Interior Sanctum Gate** rather than a Boss Door, 4 small keys).
- **Rooms (`DR1`, `DR3`):** **18 rooms** across **2 interacting floors** (1F: 13, 2F: 5). **3 optional rooms** (16.7%, ≤33.3% per `DR12`).
- **Own item (`DR9`):** **Galeleaf Fan** (*Placeholder: not final, pending Bryce's item decisions*) — blows directional wind to spin wheels, clear fog, push light blocks/enemies, and reflect light projectiles. Acquired **early (~22% of critical path)** in `R04 1F West Item Vault` (0 small keys).
- **Keys & Boss Key (`DR4`, `DR5`):** **4 small keys** (0.22/room, within 0.18–0.30) + **1 Boss Key** (opens the **Interior Sanctum Gate** between `U03` and `U05`; Boss Room itself has no separate Boss Door lock).
- **Checks (`DR2`):** **14 shuffleable checks** + boss reward (Heart Container; progression reward planned). Density: **0.78 checks/room**.
- **Required distant switches (`DR11`):** **1** (`Upper Vane Switch` in `U02`, visibly rotates the central wind-duct ring in `R02 1F Central Vane Hub` and powers the 2F Sanctum wind-bridge).
- **C2 hooks (`DR12`):** **3** (Tide Pearl, Emberseed, Vine Whip), all inside existing rooms.
- **Constraints:** **C1**, **C2**, every check shuffleable by default, worst-case small-key logic, all enemies deal 1 damage.
- **§6 Defaults applied:** `#2` Boss Key role variation (Interior Sanctum Gate), `#3` small-key ceiling unfrozen to 4, `#4` room budget cap (16–20 for D3).

---

## Signature Macro-Gimmick (`DR8`)

**Directional wind-duct network:** rotating the central vane mechanism in `R02 1F Central Vane Hub` (and its linked `U02 Upper Vane Switch`) redirects continuous airflow across connected 1F and 2F rooms—clearing fog banks, powering cross-room wind bridges, and activating the `R12 → U01` updraft lift.

**Cross-floor physical interactions (`DR3`):**
- `R12 (1,3)` updraft lift carries the player directly up to `U01 (1,3)`.
- `U02 (1,2)` drop-chute lands directly in `R11 (1,2)` 1F North Fog Hall, and its Upper Vane Switch physically turns the central wind-duct ring visible in `R02` and `R11`.

**Local puzzle types (5):**
1. Local block push (introduce: pre-item entry puzzle in `R04`).
2. Wind-wheel gate spinning (introduce/develop: spin single and paired wheels with Galeleaf Fan).
3. Fog-clearing navigation (develop: disperse fog obscuring pits and doorways in `R11`/`R13`).
4. Wind-lane combat & projectile reflection (twist: push Gustwings off lanes and reflect light shots).
5. Cross-floor vane alignment & boss grounding (conclude: rotate hub duct + spin arena side wheels).

---

## Full Dungeon Map (2 Floors — 18 Rooms)

### ASCII Grid — 1F (13 Rooms)

Legend: `===` open | `=[K1]=` small-key lock | `=[I]=` Galeleaf Fan gate | `<~>` unlockable shortcut | `[Up/Dn]` aligned 2F lift/drop.

```text
y=3  [R13 (0,3) 1F NW Cache*] ==[I]== [R12 (1,3) 1F North Updraft]
                                        (Up open lift to U01)
                                                 ||
                                                [I]
                                                 ||
y=2  [R04 (0,2) 1F Item Vault] <~[I]~ [R11 (1,2) 1F North Fog]     [R10 (2,2) 1F NE Vault] ==[K3]== [R09 (3,2) 1F NE Turbine]
              ||                       (drop-in from U02)                    ^                             ||
             open                             ||                       (shortcut S)                       open
              ||                             [K2]                            v                             ||
y=1  [R03 (0,1) 1F West Wind] ======= [R02 (1,1) 1F Vane Hub] ==[K1]== [R06 (2,1) 1F East Lock] ==[I]== [R07 (3,1) 1F Mini-Boss]
              ||                              ||                             ||
             open                            open                           open
              ||                              ||                             ||
y=0  [R05 (0,0) 1F SW Basin*]         [R01 (1,0) 1F Entrance]       [R08 (2,0) 1F SE Chamber*]

* Optional room (R05, R08, R13).
```

### ASCII Grid — 2F (5 Rooms, aligned over 1F)

```text
y=3                                   [U01 (1,3) 2F Updraft Landing] ==[K4]== [U04 (2,3) 2F Boss Key]
                                        (Dn lift to R12; warp->R02)                    |
                                                 ||                              (shortcut S)
                                                open                                   v
y=2                                   [U02 (1,2) 2F Upper Vane Sw] ==[SW]== [U03 (2,2) 2F Sanctum Gate] ==[BK]== [U05 (3,2) 2F Boss Room]
                                        (drop Dn to R11)
```

### Mermaid Graph (All 18 Rooms)

```mermaid
graph TD
  R01["R01 1F (1,0) Entrance"] ---|open| R02["R02 1F (1,1) Central Vane Hub"]
  R02 ---|open| R03["R03 1F (0,1) West Wind Corridor"]
  R03 ---|open| R05["R05 1F (0,0) SW Basin (opt)"]
  R03 ---|open: block puzzle| R04["R04 1F (0,2) West Item Vault"]
  R02 ---|Lock 1 E: Small Key| R06["R06 1F (2,1) East Lock Hall"]
  R02 ---|Lock 2 N: Small Key| R11["R11 1F (1,2) North Fog Hall"]
  R06 ---|open| R08["R08 1F (2,0) SE Chamber (opt)"]
  R06 ---|Galeleaf Fan| R07["R07 1F (3,1) Mini-Boss Arena"]
  R07 ---|open| R09["R09 1F (3,2) NE Turbine Room"]
  R09 ---|Lock 3 W: Small Key| R10["R10 1F (2,2) NE Key Vault"]
  R10 -.->|shortcut S| R06
  R11 -.->|shortcut W: Galeleaf Fan| R04
  R11 ---|Galeleaf Fan| R12["R12 1F (1,3) North Updraft Lift"]
  R12 ---|Galeleaf Fan| R13["R13 1F (0,3) NW Cache (opt)"]
  R12 ---|Updraft Lift Up| U01["U01 2F (1,3) Updraft Landing"]
  U01 ---|open| U02["U02 2F (1,2) Upper Vane Switch"]
  U02 -->|one-way drop Dn| R11
  U02 ---|Upper Vane Switch| U03["U03 2F (2,2) Sanctum Gate Hall"]
  U01 ---|Lock 4 E: Small Key| U04["U04 2F (2,3) Boss Key Terrace"]
  U04 -.->|shortcut S| U03
  U03 ---|Interior Sanctum Gate: Boss Key| U05["U05 2F (3,2) Boss Room"]
```

---

## Critical Path & Item Timing (`DR6`, `DR9`)

- **Hub & goal preview (`DR6`):** `R02 1F Central Vane Hub` has 4 exits (S, W, E, N) and a rotating central wind-vane landmark. From `R02`, the player sees both simultaneous locked doors (Lock 1 E, Lock 2 N) and the fogged North updraft shaft leading to 2F.
- **Vanilla critical path:**
  1. `R01` → `R02` (Dungeon Map) → `R03` (**Small Key 1**) → `R04 1F West Item Vault` (**Galeleaf Fan**, **~22% in**, 0 keys).
  2. Return to `R02` facing **Lock 1 (E)** and **Lock 2 (N)** simultaneously (**DR4 real key choice**).
  3. Open **Lock 1** → `R06` (**Small Key 2**) → spin wheel → `R07 Mini-Boss Arena` (defeat **Vane Sentinel** with Galeleaf Fan + sword → **Small Key 3**) → `R09` (optional **Lock 3** → `R10`, shortcut S to `R06`).
  4. Open **Lock 2** → `R11` (**Small Key 4**; unlock W fog shortcut to `R04`) → `R12` → updraft Up to `U01 2F Updraft Landing` (activates return warp tile to `R02`).
  5. `U01` → `U02` (trigger **Upper Vane Switch**) and open **Lock 4** → `U04` (**Boss Key**) → shortcut S to `U03` (**1 room** to Sanctum Gate, ≤3 per `DR5`).
  6. Open **Interior Sanctum Gate** (Boss Key) → `U05 2F Boss Room` (**Stormcrown Roc**).
- **Pre-item obstacles (`DR9`):** Player passes **2 visible Galeleaf Fan obstacles** before early pickup (fog wall on `R04→R11`, wind wheel on `R02`/`R06`, meeting `DR9`'s ≥2 rule for early-item dungeons). Acquiring Galeleaf Fan reopens **3 critical routes** (`R06→R07`, `R11→R12`, `R11→R04` loop) and **1 optional cache** (`R13`).

---

## Keys, Locks & Worst-Case Logic (`DR4`, `DR5`, `DR15`)

- **Small keys:** 4 interchangeable dungeon-local keys (`d3_west_key_chest`, `d3_east_lock_chest`, `d3_miniboss_chest`, `d3_north_fog_chest`).
- **Staged + choice lock structure (`DR4`, `DR15`):**
  - **Lock 1** (`R02 → R06`) and **Lock 2** (`R02 → R11`) are simultaneously reachable from the Hub.
  - **Lock 3** (`R09 → R10`) is staged behind Lock 1; **Lock 4** (`U01 → U04`) is staged behind Lock 2.
  - Because opening one branch exposes its inner lock (2 locks per branch), worst-case key cost for Lock 1 or Lock 2 entry is **3 keys** (spending 2 on the opposite branch + 1 to enter this branch), and only checks behind Lock 3 or Lock 4 require **all 4 keys**.
- **Worst-case key cost:**
  - **0 keys:** 5 of 14 checks
  - **3 keys:** 7 of 14 checks
  - **4 keys (all keys):** **2 of 14 checks** (14.3%: `d3_ne_vault_chest`, `d3_boss_key_chest`)
- **Boss Key return (`DR5`):** `U04` → shortcut S → `U03` Interior Sanctum Gate (**1 room**, ≤3).

---

## Room-by-Room Table (18 Rooms)

| ID | Floor | Coords | Functional Name | Connections | Regular Enemies | Checks | Mechanical Beat |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `R01` | 1F | `(1,0)` | 1F Entrance | N: `R02` | 0 | — | Entry breather; sightline to Hub vane. |
| `R02` | 1F | `(1,1)` | 1F Central Vane Hub | S: `R01`, W: `R03`, E: `R06` (K1), N: `R11` (K2) | 1 Gustwing, 1 Beetle | `d3_hub_chest` | Landmark rotating vane; simultaneous K1/K2 choice. |
| `R03` | 1F | `(0,1)` | 1F West Wind Corridor | E: `R02`, S: `R05`, N: `R04` | 1 Barkguard, 1 Cave Bat | `d3_west_key_chest` | Quick-dip key; introduces wind push lanes. |
| `R04` | 1F | `(0,2)` | 1F West Item Vault | S: `R03`, E: `R11` (I shortcut) | 0 | `d3_item_vault_chest` | Push-block puzzle → early Galeleaf Fan; immediate target wheel. |
| `R05` | 1F | `(0,0)` | 1F Southwest Basin *(opt)* | N: `R03` | 1 Lashvine, 1 Beetle | `d3_sw_basin_chest`, `d3_sw_c2_pearl` | Quick-dip chest + C2 Tide Pearl dive basin. |
| `R06` | 1F | `(2,1)` | 1F East Lock Hall | W: `R02` (K1), S: `R08`, N: `R10` (shortcut), E: `R07` (I) | 1 Rootbound Husk, 1 Gustwing | `d3_east_lock_chest` | Develops Fan wind-wheel + enemy stagger. |
| `R07` | 1F | `(3,1)` | 1F East Mini-Boss Arena | W: `R06` (I), N: `R09` | Mini-boss: Vane Sentinel (1) | `d3_miniboss_chest` | Post-Fan mini-boss; gusts stall spinning blades. |
| `R08` | 1F | `(2,0)` | 1F Southeast Chamber *(opt)* | N: `R06` | 1 Barkguard, 1 Lashvine | `d3_se_c2_ember` | C2 Emberseed brazier cache + optional combat. |
| `R09` | 1F | `(3,2)` | 1F Northeast Turbine Room | S: `R07`, W: `R10` (K3) | 2 Gustwings, 1 Beetle | — | Twist: paired wind-wheels + active wind lanes. |
| `R10` | 1F | `(2,2)` | 1F North-East Key Vault | E: `R09` (K3), S: `R06` (shortcut) | 1 Rootbound Husk | `d3_ne_vault_chest` | Locked vault; opens S shortcut back to `R06`. |
| `R11` | 1F | `(1,2)` | 1F North Fog Hall | S: `R02` (K2), W: `R04` (I shortcut), N: `R12` (I), Up-drop: `U02` | 1 Gustwing, 1 Lashvine | `d3_north_fog_chest` | Fan clears fog over pits; opens loop to `R04`. |
| `R12` | 1F | `(1,3)` | 1F North Updraft Lift | S: `R11` (I), W: `R13` (I), Up: `U01` | 1 Rootbound Husk, 1 Cave Bat | — | Wind-bridge crossing to 2F updraft lift. |
| `R13` | 1F | `(0,3)` | 1F Northwest Cache *(opt)* | E: `R12` (I) | 2 Gustwings | `d3_nw_cache_chest` | Optional fog + wind-lane mastery room. |
| `U01` | 2F | `(1,3)` | 2F Updraft Landing | Dn: `R12`, S: `U02`, E: `U04` (K4) | 1 Barkguard, 1 Gustwing | `d3_2f_terrace_c2_whip` | Unlocks 2F↔`R02` warp tile; C2 Vine Whip post. |
| `U02` | 2F | `(1,2)` | 2F Upper Vane Switch Room | N: `U01`, E: `U03` (SW), Dn: `R11` (drop) | 1 Rootbound Husk, 1 Lashvine | `d3_2f_vane_chest` | Houses Upper Vane Switch (rotates Hub duct). |
| `U03` | 2F | `(2,2)` | 2F Sanctum Gate Hall | W: `U02` (SW), N: `U04` (shortcut), E: `U05` (BK) | 0 | — | Breather room; Interior Sanctum Gate (Boss Key) East. |
| `U04` | 2F | `(2,3)` | 2F Boss Key Terrace | W: `U01` (K4), S: `U03` (shortcut) | 1 Gustwing, 1 Barkguard | `d3_boss_key_chest` | Wind-push combat + Boss Key + S shortcut to `U03`. |
| `U05` | 2F | `(3,2)` | 2F Boss Room | W: `U03` (BK) | Boss: Stormcrown Roc (1) | Boss reward (Heart Container) | 3-phase Galeleaf Fan final exam. |

*Regular enemy total: 24 (7 Gustwings, 4 Rootbound Husks, 4 Barkguards, 4 Lashvines, 3 Beetles, 2 Cave Bats; 0–3 per room; all deal 1 damage).*

---

## Check Pool (14 Shuffleable Checks + Boss Reward)

| Check ID | Room | Vanilla Item *(Placeholder)* | Direct Gate | Worst-Case Keys | Quick Dip? | C2? |
| --- | --- | --- | --- | --- | --- | --- |
| `d3_hub_chest` | `R02` | Dungeon Map | None | 0 | Yes | — |
| `d3_west_key_chest` | `R03` | Small Key 1 | None | 0 | Yes | — |
| `d3_sw_basin_chest` | `R05` | Wayfinder | None | 0 | Yes | — |
| `d3_sw_c2_pearl` | `R05` | Currency Shard | Tide Pearl | 0 | — | Yes |
| `d3_item_vault_chest` | `R04` | Galeleaf Fan | None (block puzzle) | 0 | Yes | — |
| `d3_east_lock_chest` | `R06` | Small Key 2 | Lock 1 | 3 | — | — |
| `d3_se_c2_ember` | `R08` | Currency Shard | Lock 1 + Emberseed | 3 | — | Yes |
| `d3_miniboss_chest` | `R07` | Small Key 3 | Lock 1 + Galeleaf Fan | 3 | — | — |
| `d3_ne_vault_chest` | `R10` | Currency Shard | Lock 1 + Lock 3 + Galeleaf Fan | 4 | — | — |
| `d3_north_fog_chest` | `R11` | Small Key 4 | Lock 2 | 3 | — | — |
| `d3_nw_cache_chest` | `R13` | Currency Shard | Lock 2 + Galeleaf Fan | 3 | — | — |
| `d3_2f_vane_chest` | `U02` | Currency Shard | Lock 2 + Galeleaf Fan | 3 | — | — |
| `d3_2f_terrace_c2_whip` | `U01` | Currency Shard | Lock 2 + Galeleaf Fan + Vine Whip | 3 | — | Yes |
| `d3_boss_key_chest` | `U04` | Boss Key | Lock 2 + Lock 4 + Galeleaf Fan | 4 | — | — |
| *Boss reward* | `U05` | Heart Container | Lock 2 + Galeleaf Fan + Upper Vane + Boss Key | 3 | — | — |

---

## Encounters & Difficulty Step-Up vs Dungeon 2 (`DR10`, `DR14`)

- **Mini-boss — Vane Sentinel (16 HP, 1 damage, 3 phases):** Placed *after* Galeleaf Fan in `R07`. Revised so Galeleaf Fan gusts stall its spinning vane blades to open sword windows alongside gust claps, vane sweeps, and a phase-3 spinning charge.
- **Boss — Stormcrown Roc (24 HP, 1 damage, 3 phases):** Grounded by spinning side wind-wheels with Galeleaf Fan; adds feather-shot reflection, dives, and summoned Gustwings.

| DR14 Lever | Dungeon 2 | Dungeon 3 |
| --- | --- | --- |
| Puzzle steps per gate | 2-step (switch + bridge) | 3-step (hub vane + fog clear + wind wheel/bridge) |
| Enemy roles & mixes | Barkguard (4), Lashvine (5), Beetle, Bat | Adds Rootbound Husk (6 HP shockwave) + Gustwing (5 HP dive); trios |
| Room hazards | Pit gaps, drop holes | Directional wind push lanes, fog-obscured pits, reflected shots |
| Mini-boss / Boss | 12 HP 2-ph / 18 HP 3-ph | 16 HP 3-ph / 24 HP 3-ph |
| Budget check (flat) | 16 rms, 1 sw, 2 C2 | 18 rms (budget 16–20), 1 sw (≤1), 3 C2 (≤3) |

---

## Loops, Shortcuts & Randomizer Pacing (`DR7`, `DR16`)

- **Graph loops:** 21 edges, 18 rooms → `21 - 18 + 1 = 4` loops (≥2).
- **Shortcuts:** `R10→R06`, `R11→R04`, `U02→R11` drop, `U04→U03`, plus unlockable 2F warp tile `U01↔R02`. Max dead-end backtrack: 1 room.
- **Quick-dip checks (`DR16`):** **4 checks** within 2–3 rooms of Entrance/Hub.
- **Go-mode run (`DR16`):** Direct walk `R01 → R02 → R11 → R12 → U01 → U02 → U03 → U05` = **8 rooms** (≤8); via unlocked `R02→U01` warp tile = **5 rooms**. All doors, vane states, and shortcuts persist.

---

## DR Compliance Checklist

| Rule | Target | This Spec | Pass |
| --- | --- | --- | --- |
| `DR1` Rooms | 16–20 | 18 | Yes |
| `DR2` Checks | 12–16; 0.65–0.90/rm | 14; 0.78/rm | Yes |
| `DR3` Floors | 1–2 (interacting) | 2 (updraft + drop + vane link) | Yes |
| `DR4` Small keys | 3–4; 0.18–0.30/rm; choice | 4 (0.22/rm); `R02` K1/K2 choice | Yes |
| `DR5` Boss Key | Varied role; return ≤3 rms | Interior Sanctum Gate; 1-rm return | Yes |
| `DR6` Hub & preview | ≥3 exits, landmark, preview | `R02` (4 exits, vane, N preview) | Yes |
| `DR7` Loops | ≥2 loops, ≤2-rm dead ends | 4 loops, max 1-rm dead end | Yes |
| `DR8` Macro-gimmick | Physical + ≥4 puzzle types | Directional wind-duct network + 5 types | Yes |
| `DR9` Item timing | Differs from D2 | Early (~22%) vs D2 mid (~50%) | Yes |
| `DR10` Mini-boss | Tests own item | Vane Sentinel after Galeleaf Fan | Yes |
| `DR11` Distant switches | 0–1 | 1 (visibly rotates `R02` duct) | Yes |
| `DR12` Optional & C2 | ≤1/3 opt; 2–3 C2 | 3/18 (16.7%) opt; 3 C2 in existing | Yes |
| `DR13` Skeleton | Differs ≥3 dims from D2 | Open multi-key hub (differs in 4 dims) | Yes |
| `DR14` Difficulty | Step-up via levers | 3-step, Husk+Gustwing, wind/fog, 16/24 HP | Yes |
| `DR15` Worst-case keys | Quantified, staged | 2/14 checks need all 4 keys | Yes |
| `DR16` Dip & go-mode | ≥3 dips, ≤8 go-mode | 4 quick dips, 5–8-rm go-mode | Yes |

---

## Superseded Design (pre-Dec 30, 2026)

The previous spec (and unmerged `dungeon-3` branch build) had 22 rooms (19 main + 3 upper), 3 small keys, 17 checks + boss reward, 2 required distant switches (Gale Switch + Vane Wheel), and 4 C2 hooks. It placed Vane Sentinel *before* Galeleaf Fan in `(0,2)` (sword-only) and repeated the D1–D2 linear template.
