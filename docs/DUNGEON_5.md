# Dungeon 5

**Build status:** not built; layout spec only (0 rooms on `main`); see [README Build status](../README.md#build-status). Designed Dec 30, 2026 under [DUNGEON_RULES.md](DUNGEON_RULES.md). Overworld entrance: clock hour 5, `Door5` on D4, labeled `Dungeon 5`, closed (`Not built yet`).

Purpose: authoritative mechanical layout spec for Dungeon 5 under `DR1`–`DR16`, `C1`/`C2` ([LEVEL_DESIGN.md](LEVEL_DESIGN.md)), and `I1`–`I11` ([ITEM_DESIGN.md](ITEM_DESIGN.md)). Working label only; name, theme, and visual style are deferred (Story Bot).

> **Placeholder:** Barkhide Shell (and every other dungeon item named in this spec) is a placeholder: not final, pending Bryce's item decisions.

---

## Overview

- **Label:** Dungeon 5 (working label only; no theme or art direction assigned).
- **Archetype (`DR13`):** Multi-entrance overworld-linked dungeon (three exterior-linked interior sections A, B, and C, bridged underneath by B1; differs from D4 in: multi-entrance split topology, early-mid item ~35% in, Boss Key opens **Boss Door** in Section C, 1 required distant switch, 1 optional locked vault covered by the 4-key pool).
- **Rooms (`DR1`, `DR3`):** **18 rooms** across **2 interacting floors** (1F: 14 across Sections A/B/C; B1: 4 linking Sections A and B). **2 optional rooms** (11.1%, ≤33.3% per `DR12`).
- **Own item (`DR9`):** **Barkhide Shell** (*Placeholder: not final, pending Bryce's item decisions*) — raises a shield that blocks attacks, reflects seed projectiles back at enemies/switches, and braces against strong gusts and currents. Acquired **early-mid (~35% of critical path)** in `R04 1F A-Item Vault`.
- **Keys & Boss Key (`DR4`, `DR5`):** **4 small keys** (0.22/room, within 0.18–0.30; 3 critical locks + 1 optional locked vault so no optional lock can strand the critical path) + **1 Boss Key** (opens the **Boss Door** between `R13` and `R14` in Section C).
- **Checks (`DR2`):** **15 shuffleable checks** + boss reward. Density: **0.83 checks/room**.
- **Required distant switches (`DR11`):** **1** (`Relay Gate Switch` in `R10`, visibly lowers the exterior overworld barrier linking `R01 Entrance A` directly to `R12 Entrance C` and reverses Section A/C gust flow).
- **C2 hooks (`DR12`):** **3** (Emberseed, Tide Pearl, Galeleaf Fan), all inside existing rooms.
- **Constraints:** **C1**, **C2**, every check shuffleable by default, worst-case small-key logic, all enemies deal 1 damage.
- **§6 Defaults applied:** `#3` small-key ceiling unfrozen to 4, `#4` room budget cap (16–20 for D5), `#5` optional locked room covered by 4th key (cannot strand critical path), `#6` multi-entrance overworld-linked dungeon.

---

## Signature Macro-Gimmick (`DR8`)

**Pressure-current & projectile-relay corridors + exterior section links:** continuous directional hazard emitters (gust vents and seed turrets) fire across linked rooms; bracing or reflecting with Barkhide Shell redirects shots into relay targets that reverse corridor flow across adjacent rooms, while three overworld entrances (A, B, C) and a B1 subterranean tunnel connect the three interior sections.

**Cross-floor physical interactions (`DR3`):**
- `R03 (1,1)` two-way stair descends into `B01 (1,1)`, leading under the exterior gap to `B04 (3,1)` which ascends into `R08 (3,1)` Section B Hub.
- Reflecting a seed projectile in `B02` triggers a relay target that opens the `B02 → B04` gate into Section B.

**Local puzzle types (5):**
1. Directional gust bracing (introduce: walk against steady gust push across narrow walkways).
2. Seed-turret projectile reflection (develop: bounce turret shots into wall switches).
3. Cross-room relay chains (develop: reflect shots down a corridor to reverse adjacent gust direction).
4. Synchronized crossfire + movement timing (twist: brace + reflect while navigating enemies on pit ledges).
5. Multi-angle boss reflection & current bracing (conclude: mini-boss and boss volley returns).

---

## Full Dungeon Map (2 Floors — 18 Rooms)

### ASCII Grid — 1F (14 Rooms across Sections A, B, and C)

Legend: `===` open | `=[K1]=` small-key lock | `=[BK]=` Boss Key | `=[I]=` Barkhide Shell gate | `<~>` shortcut | `~OW~>` overworld exterior link | `[Up/Dn]` aligned B1 stair.

```text
y=3                                   [R12 (2,3) Entrance C] ==[K4]== [R13 (3,3) C-Boss Ante] ==[BK]== [R14 (4,3) C-Boss Room]
                                        ^ (OW-N from R01 [SW])           ^
                                        | (OW-N one-way from R11)        |
y=2  [R05 (0,2) A-NW Vault*] <~ [R04 (1,2) A-Item Vault]              [R11 (3,2) B-Boss Key] ======= [R10 (4,2) B-Relay Switch]
              ||                          ||                                  |                              ||
             [I]                         [K1]                           (shortcut S)                        open
              ||                          ||                                  v                              ||
y=1  [R02 (0,1) Sec A Hub] ==== [R03 (1,1) A-Gust Corr]               [R08 (3,1) Sec B Hub] ==[K3]== [R09 (4,1) B-Mini-Boss]
              ||                   (Dn stairs to B01)                   (Up stairs from B04)
             open                         ||                                  ||
              ||                         open                                open
              ||                          ||                                  ||
y=0  [R01 (0,0) Entrance A]     [R06 (1,0) A-SE Key Rm]               [R07 (3,0) Entrance B]
        +---~OW-E [I]~-------------------------------------------------->+
        +---~OW-N [SW]~--> R12 (2,3) Entrance C

* Optional room (R05).
```

### ASCII Grid — B1 (4 Rooms, aligned under 1F linking Section A to Section B)

```text
y=2                                   [B03 (2,2) B1 Opt Vault*]
                                                 ||
                                                [K2]
                                                 ||
y=1                             [B01 (1,1) B1 West Stair] === [B02 (2,1) B1 Relay Tunnel] ==[I]== [B04 (3,1) B1 East Ascent]
                                  (Up stairs to R03)                                                (Up stairs to R08)

* Optional room (B03; Lock 2 is optional and covered by the 4-key pool).
```

### Mermaid Graph (All 18 Rooms)

```mermaid
graph TD
  R01["R01 1F (0,0) Entrance A"] ---|open| R02["R02 1F (0,1) Section A Hub"]
  R02 ---|open| R03["R03 1F (1,1) A-Gust Corridor"]
  R03 ---|open| R06["R06 1F (1,0) A-SE Key Room"]
  R02 ---|Barkhide Shell| R05["R05 1F (0,2) A-NW Vault (opt)"]
  R03 ---|Lock 1 N: Small Key| R04["R04 1F (1,2) A-Item Vault"]
  R04 -.->|shortcut W| R05
  R03 ---|stairs Dn/Up| B01["B01 B1 (1,1) West Stair Chamber"]
  B01 ---|open| B02["B02 B1 (2,1) Central Relay Tunnel"]
  B02 ---|Lock 2 N: Optional Key| B03["B03 B1 (2,2) Optional Locked Cache (opt)"]
  B02 ---|Barkhide Shell| B04["B04 B1 (3,1) East Ascent Chamber"]
  B04 ---|stairs Up| R08["R08 1F (3,1) Section B Hub"]
  R01 -.->|OW-E: Barkhide Shell| R07["R07 1F (3,0) Entrance B"]
  R07 ---|open| R08
  R08 ---|Lock 3 E: Small Key| R09["R09 1F (4,1) B-Mini-Boss Arena"]
  R09 ---|open| R10["R10 1F (4,2) B-Relay Switch Room"]
  R10 ---|open| R11["R11 1F (3,2) B-Boss Key Exit"]
  R11 -.->|shortcut S| R08
  R11 -->|OW-N one-way ledge| R12["R12 1F (2,3) Entrance C"]
  R01 -.->|OW-N: Relay Gate Switch| R12
  R12 ---|Lock 4 E: Small Key| R13["R13 1F (3,3) C-Boss Antechamber"]
  R13 ---|Boss Door: Boss Key| R14["R14 1F (4,3) C-Boss Room"]
```

---

## Critical Path & Item Timing (`DR6`, `DR9`)

- **Hub & goal preview (`DR6`):** `R02 1F Section A Hub` has 3 exits (S, E, N) and a central gust-relay pylon landmark. From `R02` and `R01` exterior, the player sees the gust-blocked North vault (`R05`), the exterior gust-bridge to Section B, and the sealed North exterior gate to Section C.
- **Vanilla critical path:**
  1. `R01 Entrance A` → `R02` (Dungeon Map) → `R03` (Wayfinder) → `R06` (**Small Key 1**) and descend `R03 → B01 → B02` (**Small Key 3**; climb back via `B01 → R03` stairs).
  2. Open **Lock 1** (`R03 → R04 A-Item Vault`) → **Barkhide Shell** (**~35% in**). Loop W to `R05` (**Small Key 2**).
  3. Cross `B02 → [Barkhide Shell] → B04 → R08 Section B Hub` (**Small Key 4**; also reachable via exterior `R01 → R07`). Player now holds **3 keys** with **Lock 2** (B1 optional), **Lock 3** (Section B), and **Lock 4** (Section C) reachable (**DR4 multi-lock choice**).
  4. Open **Lock 3** → `R09 B-Mini-Boss Arena` (defeat **Dungeon 5 Mini-Boss** using shield reflection/brace) → `R10` (hit **Relay Gate Switch**, opening `R01 → R12` exterior shortcut) → `R11` (**Boss Key**; unlock S shortcut to `R08`).
  5. Take one-way exterior ledge `R11 → R12 Entrance C` → **Lock 4** → `R13` (**2 rooms** from Boss Key to Boss Door, ≤3 per `DR5`) → **Boss Door** → `R14` (**Dungeon 5 Boss**).
- **Pre-item obstacles (`DR9`):** Player passes **3 visible Barkhide Shell obstacles** before pickup (gust corridor `R02→R05`, B1 projectile relay `B02→B04`, exterior gust-bridge `R01→R07`). Acquiring Barkhide Shell reopens **2 critical routes** (`B02→B04`, `R01→R07`) and **1 optional cache** (`R05`).

---

## Keys, Locks & Worst-Case Logic (`DR4`, `DR5`, `DR15`)

- **Small keys:** 4 interchangeable dungeon-local keys (`d5_a_se_key_chest`, `d5_a_nw_vault_chest`, `d5_b1_tunnel_chest`, `d5_b_hub_chest`) for 4 locks (3 critical + 1 optional: `Lock 2`). Because `total keys == total locks (4)`, opening optional `Lock 2` can never strand the critical path (`DR15`).
- **Simultaneous choice structure (`DR4`, `DR15`):** Once Barkhide Shell is held, `Lock 1`, `Lock 2`, `Lock 3`, and `Lock 4` (after Relay Switch) are simultaneously accessible, giving maximum routing freedom while keeping 9 of 15 checks at **0 keys**.
- **Worst-case key cost:**
  - **0 keys:** 9 of 15 checks
  - **4 keys (all keys):** **6 of 15 checks** (40%: `R04`, `B03`, `R09`, `R10`, `R11`, `R13`)
- **Boss Key return (`DR5`):** `R11` → exterior one-way ledge → `R12` → `R13` Boss Door (**2 rooms**, ≤3).

---

## Room-by-Room Table (18 Rooms)

| ID | Floor | Coords | Functional Name | Connections | Regular Enemies | Checks | Mechanical Beat |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `R01` | 1F | `(0,0)` | 1F Entrance A (South) | N: `R02`, OW-E: `R07` (I), OW-N: `R12` (SW) | 0 | — | Exterior hub entry; previews B & C links. |
| `R02` | 1F | `(0,1)` | 1F Section A Hub | S: `R01`, E: `R03`, N: `R05` (I) | 1 Barkguard, 1 Gustwing | `d5_a_hub_chest`, `d5_a_hub_c2_ember` | Central relay pylon; C2 Emberseed vine wall. |
| `R03` | 1F | `(1,1)` | 1F A-Gust Corridor | W: `R02`, S: `R06`, N: `R04` (K1), Dn: `B01` | 1 Lashvine, 1 Cave Bat | `d5_a_gust_chest` | Introduces timed gust corridors + B1 stairs. |
| `R04` | 1F | `(1,2)` | 1F A-Item Vault | S: `R03` (K1), W: `R05` (shortcut) | 0 | `d5_a_item_vault_chest` | Safe Barkhide Shell intro + reflection target. |
| `R05` | 1F | `(0,2)` | 1F A-NW Optional Vault *(opt)* | S: `R02` (I), E: `R04` (shortcut) | 1 Rootbound Husk, 1 Gustwing | `d5_a_nw_vault_chest` | Gust-brace reward + loop back to Hub A. |
| `R06` | 1F | `(1,0)` | 1F A-SE Key Room | N: `R03` | 2 Barkguards | `d5_a_se_key_chest` | Quick-dip combat key room. |
| `R07` | 1F | `(3,0)` | 1F Entrance B (East) | OW-W: `R01` (I), N: `R08` | 0 | — | Second overworld entrance into Section B. |
| `R08` | 1F | `(3,1)` | 1F Section B Hub | S: `R07`, Dn: `B04`, N: `R11` (shortcut), E: `R09` (K3) | 1 Rootbound Husk, 1 Lashvine | `d5_b_hub_chest`, `d5_b_hub_c2_fan` | Section B anchor; C2 Galeleaf Fan wheel. |
| `R09` | 1F | `(4,1)` | 1F B-Mini-Boss Arena | W: `R08` (K3), N: `R10` | Mini-boss: Dungeon 5 Mini-Boss (1) | `d5_b_miniboss_chest` | Post-Shell reflection + brace mini-boss. |
| `R10` | 1F | `(4,2)` | 1F B-Relay Switch Room | S: `R09`, W: `R11` | 1 Barkguard, 1 Lashvine, 1 Gustwing | `d5_b_relay_chest` | Multi-turret relay puzzle → Relay Gate Switch. |
| `R11` | 1F | `(3,2)` | 1F B-Boss Key Exit | E: `R10`, S: `R08` (shortcut), OW-N: `R12` (one-way) | 1 Rootbound Husk, 1 Gustwing | `d5_boss_key_chest` | Boss Key pickup; exits onto exterior ledge to C. |
| `R12` | 1F | `(2,3)` | 1F Entrance C (North) | OW-S: `R01` (SW), OW-in: `R11`, E: `R13` (K4) | 0 | — | Third overworld entrance; final section entry. |
| `R13` | 1F | `(3,3)` | 1F C-Boss Antechamber | W: `R12` (K4), E: `R14` (Boss Door) | 1 Barkguard, 1 Gustwing, 1 Lashvine | `d5_c_antechamber_chest` | Final turret-brace gauntlet before Boss Door. |
| `R14` | 1F | `(4,3)` | 1F C-Boss Room | W: `R13` (Boss Door) | Boss: Dungeon 5 Boss (1) | Boss reward | 3-phase directional brace + volley reflection exam. |
| `B01` | B1 | `(1,1)` | B1 West Stair Chamber | Up: `R03`, E: `B02` | 1 Lashvine, 1 Beetle | — | Two-way stair link under Section A (no soft-lock). |
| `B02` | B1 | `(2,1)` | B1 Central Relay Tunnel | W: `B01`, N: `B03` (K2), E: `B04` (I) | 1 Barkguard, 1 Cave Bat | `d5_b1_tunnel_chest`, `d5_b1_c2_pearl` | Quick-dip key; C2 Tide Pearl basin; Shell relay E. |
| `B03` | B1 | `(2,2)` | B1 Optional Locked Cache *(opt)* | S: `B02` (K2) | 1 Rootbound Husk, 1 Cave Bat | `d5_b1_opt_cache_chest` | Optional reflection mastery vault (Lock 2). |
| `B04` | B1 | `(3,1)` | B1 East Ascent Chamber | W: `B02` (I), Up: `R08` | 2 Gustwings | — | Crossfire walkway leading up to Section B Hub. |

*Regular enemy total: 26 (0–3 per room; all deal 1 damage).*

---

## Check Pool (15 Shuffleable Checks + Boss Reward)

| Check ID | Room | Vanilla Item *(Placeholder)* | Direct Gate | Worst-Case Keys | Quick Dip? | C2? |
| --- | --- | --- | --- | --- | --- | --- |
| `d5_a_hub_chest` | `R02` | Dungeon Map | None | 0 | Yes | — |
| `d5_a_hub_c2_ember` | `R02` | Currency Shard | Emberseed | 0 | — | Yes |
| `d5_a_se_key_chest` | `R06` | Small Key 1 | None | 0 | Yes | — |
| `d5_a_gust_chest` | `R03` | Wayfinder | None | 0 | Yes | — |
| `d5_a_item_vault_chest` | `R04` | Barkhide Shell | Lock 1 | 4 | — | — |
| `d5_a_nw_vault_chest` | `R05` | Small Key 2 | Barkhide Shell | 0 | — | — |
| `d5_b1_tunnel_chest` | `B02` | Small Key 3 | None (via B1 stairs) | 0 | Yes | — |
| `d5_b1_c2_pearl` | `B02` | Currency Shard | Tide Pearl | 0 | — | Yes |
| `d5_b1_opt_cache_chest` | `B03` | Currency Shard | Lock 2 (optional) | 4 | — | — |
| `d5_b_hub_chest` | `R08` | Small Key 4 | Barkhide Shell | 0 | — | — |
| `d5_b_hub_c2_fan` | `R08` | Currency Shard | Barkhide Shell + Galeleaf Fan | 0 | — | Yes |
| `d5_b_miniboss_chest` | `R09` | Currency Shard | Barkhide Shell + Lock 3 | 4 | — | — |
| `d5_b_relay_chest` | `R10` | Currency Shard | Barkhide Shell + Lock 3 | 4 | — | — |
| `d5_boss_key_chest` | `R11` | Boss Key | Barkhide Shell + Lock 3 | 4 | — | — |
| `d5_c_antechamber_chest` | `R13` | Currency Shard | Barkhide Shell + Lock 4 | 4 | — | — |
| *Boss reward* | `R14` | Progression Reward | Barkhide Shell + Lock 4 + Boss Key | 4 | — | — |

---

## Encounters & Difficulty Step-Up vs Dungeon 4 (`DR10`, `DR14`)

- **Mini-boss — Dungeon 5 Mini-Boss (20 HP, 1 damage, 3 phases):** Placed *after* Barkhide Shell in `R09`. Fires seed volleys that must be reflected back to stun its armor, while bracing against phase-2/3 gust charges.
- **Boss — Dungeon 5 Boss (32 HP, 1 damage, 3 phases):** Combines sweeping current pushes with timed multi-shot volleys that must be bounced into moving flank targets before sword strikes.

| DR14 Lever | Dungeon 4 | Dungeon 5 |
| --- | --- | --- |
| Puzzle steps per gate | 3–4-step water-state + dive | 3–4-step timed brace + projectile reflection + cross-room relay |
| Enemy roles & mixes | Trios on narrow water ledges | High-pressure trios backed by synchronized seed turrets & gusts |
| Room hazards | Shifting water, currents | Continuous gust corridors, crossfire turrets, pit walkways |
| Mini-boss / Boss | 18 HP 3-ph / 28 HP 3-ph | 20 HP 3-ph / 32 HP 3-ph |
| Budget check (flat) | 18 rms, 2 sw, 3 C2 | 18 rms (flat! budget 16–20), 1 sw (≤2), 3 C2 (≤3) |

---

## Loops, Shortcuts & Randomizer Pacing (`DR7`, `DR16`)

- **Graph loops:** 21 edges, 18 rooms → `21 - 18 + 1 = 4` loops (≥2).
- **Shortcuts:** `R04→R05`, `R11→R08`, exterior `R01→R07`, exterior `R01→R12` (Relay Gate), exterior `R11→R12`. Max dead-end backtrack: 1 room.
- **Quick-dip checks (`DR16`):** **4 checks** within 2–3 rooms of Entrance A / Hub A.
- **Go-mode run (`DR16`):** `R01 → (OW-N) → R12 → R13 → R14` = **4 rooms** (≤8; or 3 rooms entering directly at Entrance C). All doors, relays, and exterior shortcuts persist.

---

## DR Compliance Checklist

| Rule | Target | This Spec | Pass |
| --- | --- | --- | --- |
| `DR1` Rooms | 16–20 | 18 | Yes |
| `DR2` Checks | 13–16; 0.65–0.90/rm | 15; 0.83/rm | Yes |
| `DR3` Floors | 2–3 (interacting) | 2 (B1 link + projectile relay) | Yes |
| `DR4` Small keys | 2–4; 0.18–0.30/rm; choice | 4 (0.22/rm); multi-lock choice | Yes |
| `DR5` Boss Key | Varied role; return ≤3 rms | Boss Door; 2-rm OW-ledge return | Yes |
| `DR6` Hub & preview | ≥3 exits, landmark, preview | `R02` (3 exits, pylon, N/B/C preview) | Yes |
| `DR7` Loops | ≥2 loops, ≤2-rm dead ends | 4 loops, max 1-rm dead end | Yes |
| `DR8` Macro-gimmick | Physical + ≥4 puzzle types | Current/relay corridors + OW links (5) | Yes |
| `DR9` Item timing | Differs from D4 | Early-mid (~35%) vs D4 late-mid (~65%) | Yes |
| `DR10` Mini-boss | Tests own item | R09 mini-boss after Barkhide Shell | Yes |
| `DR11` Distant switches | 0–2 | 1 (opens exterior C gate) | Yes |
| `DR12` Optional & C2 | ≤1/3 opt; 2–3 C2 | 2/18 (11.1%) opt; 3 C2 in existing | Yes |
| `DR13` Skeleton | Differs ≥3 dims from D4 | Multi-entrance OW-linked (5 dims) | Yes |
| `DR14` Difficulty | Step-up via levers | Timed relays, crossfire trios, 20/32 HP | Yes |
| `DR15` Worst-case keys | Quantified, safe opt lock | 6/15 checks need all 4 keys; opt safe | Yes |
| `DR16` Dip & go-mode | ≥3 dips, ≤8 go-mode | 4 quick dips, 4-rm go-mode | Yes |

---

## Superseded Design (pre-Dec 30, 2026)

The paused scope-test draft (`d514f09`) had 31 rooms (3 floors: 24 main, 3 upper, 4 lower), 3 small keys (0.10/rm), 27 checks + boss reward, 4 required distant switches, and 6 C2 hooks. This redesign cuts 13 rooms, 12 checks, 3 switches, and 3 C2 hooks while raising key density to 0.22/rm.
