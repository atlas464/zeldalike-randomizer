# Dungeon Scope Comparison: Dungeons 1–6 (Redesigned under DUNGEON_RULES)

> **Authoritative D1–D6 scope summary (Dec 30, 2026).** Compares all six redesigned dungeon specs ([DUNGEON_1.md](DUNGEON_1.md)–[DUNGEON_6.md](DUNGEON_6.md)) against the budgets in [DUNGEON_RULES.md](DUNGEON_RULES.md) (`DR1`–`DR16`) and against the superseded pre-Dec 30 designs.
>
> **Placeholder:** every dungeon item name referenced below is a placeholder: not final, pending Bryce's item decisions.

---

## Redesigned D1–D6 Comparison Table

| Dungeon | Item *(Placeholder)* | Rooms (Budget) | Floors | Small Keys (Density) | Boss Key Role | Checks + Boss (Density) | Req. Distant Switches | C2 Hooks | Item Timing | Macro-Gimmick (Mechanical) | Skeleton Type (`DR13`) | DR14 Difficulty Levers (vs. Previous) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **D1: Ember Crypt** | Emberseed | **13** (12–14) | 1 (1F) | **2** (0.15/rm) | Boss Door | **10** + boss (0.77/rm) | **0** | **2** | Early-mid (~30%) | Linked channel circuit (fire travels floor channels across rooms) | Guided hub-and-spoke | Baseline: 1-step local puzzles, Beetles/Bats (2–3 HP), 0 pits, 8 HP mini-boss / 12 HP 2-phase boss |
| **D2: Hanging Canopy** | Vine Whip | **16** (14–17) | 2 (1F, 2F) | **3** (0.19/rm) | Boss Door | **12** + boss (0.75/rm) | **1** | **2** | Mid (~50%) | Counterweight bridge & 2F→1F aligned drop-hatches | Vertical multi-ledge / drop-loop | 2-step puzzles (switch+bridge, drop alignment), adds Barkguard/Lashvine (4–5 HP), pit hazards, 12 HP 2-ph / 18 HP 3-ph |
| **D3** *(Sunbleached Sky Shrine)* | Galeleaf Fan | **18** (16–20) | 2 (1F, 2F) | **4** (0.22/rm) | Interior Sanctum Gate | **14** + boss (0.78/rm) | **1** | **3** | Early (~22%) | Directional wind-duct network across 1F/2F | Open multi-key hub (early item) | 3-step puzzles (vane+fog+wheel), adds Rootbound Husk (6 HP) + Gustwing (5 HP), wind lanes & fog pits, 16 HP 3-ph / 24 HP 3-ph |
| **D4** | Tide Pearl | **18** (16–20) | 2 (1F, B1) | **4** (0.22/rm) | 1F Hub Big Chest | **14** + boss (0.78/rm) | **2** | **3** | Late-mid (~65%) | Two-state water level (High/Low) shifting between 1F & B1 | Macro-state puzzle box (flood/drain) | 3–4-step cross-floor state+raft+dive chains, mixed trios on water ledges, currents & dive pockets, 18 HP 3-ph / 28 HP 3-ph |
| **D5** | Barkhide Shell | **18** (16–20) | 2 (1F, B1) | **4** (0.22/rm) | Boss Door (Sec. C) | **15** + boss (0.83/rm) | **1** | **3** | Early-mid (~35%) | Pressure-current & projectile-relay corridors + 3 OW-linked sections | Multi-entrance overworld-linked | 3–4-step timed brace+reflection relays, turret-backed mixed trios, gust/crossfire hazards, 20 HP 3-ph / 32 HP 3-ph |
| **D6** | Frostbloom Lantern | **20** (18–22) | 3 (1F, 2F, B1) | **4** (0.20/rm) | 1F Shaft Big Chest | **16** + boss (0.80/rm) | **2** | **3** | Mid (~55%) | Cross-floor thermal shaft (2F vents freeze 1F pools; 1F plugs flood B1 lifts) | Vertical drop-shaft & skylight puzzle box | 4-step timed chains (freeze→snuff→switch→drop), fastest trios + freeze manipulation, melting ice & heated tiles, 22 HP 3-ph / 36 HP 3-ph |

---

## Budget & Rule Validation (`DR1`–`DR16`)

- **Overruns:** **None.** Every dungeon sits squarely inside its `DR1` room range, `DR2` check range and density (0.75–0.83/rm, target 0.65–0.90), `DR3` floor range, `DR4` key range and density (0.19–0.22/rm in D2–D6, target 0.18–0.30; D1 intro 0.15/rm), `DR11` distant-switch cap (0–1 in D1–D3, 1–2 in D4–D6), and `DR12` optional-room cap (11.1%–18.8%, all ≤33.3%) and C2 hook cap (2–3, 100% placed in existing rooms).
- **Loops, dips & go-mode (`DR5`, `DR7`, `DR16`):**
  - Loops (`edges - rooms + 1`): D1 = **3**, D2 = **4**, D3 = **4**, D4 = **4**, D5 = **4**, D6 = **4** (all ≥2).
  - Boss Key return: D1 = **2**, D2 = **2**, D3 = **1**, D4 = **2**, D5 = **2**, D6 = **2** rooms (all ≤3).
  - Quick-dip checks (within 2–3 rooms of Entrance/Hub): **4** in every dungeon (all ≥3).
  - Go-mode run (Entrance to Boss Room): D1 = **5**, D2 = **5**, D3 = **5** (warp) / **8** (direct), D4 = **5**, D5 = **4**, D6 = **4** rooms (all ≤8).
- **Worst-case key cost (`DR15`):** Fraction of checks requiring all `N` small keys stays low across the board: D1 **1/10** (10%), D2 **2/12** (17%), D3 **2/14** (14%), D4 **1/14** (7%), D5 **6/15** (40%, open multi-entrance choice), D6 **5/16** (31%). No optional lock can strand the critical path.
- **Skeleton rotation (`DR13`):** Every consecutive pair differs in ≥4 of the 5 tracked dimensions (hub shape, item timing, Boss Key role, floor topology, key-lock structure). Every mini-boss is placed *after* its dungeon's own item (`DR10`).

---

## Before vs. After Redesign (Scope Reduction)

| Dungeon | Old Rooms → New | Old Keys → New | Old Checks → New | Old Switches → New | Old C2 Hooks → New |
| --- | --- | --- | --- | --- | --- |
| **D1** | 13 → **13** (0) | 2 → **2** | 10 → **10** (0) | 0 → **0** | 3 → **2** (-1) |
| **D2** | 18 → **16** (-2) | 3 → **3** | 15 → **12** (-3) | 1 → **1** | 4 → **2** (-2) |
| **D3** | 22 → **18** (-4) | 3 → **4** (+1) | 17 → **14** (-3) | 2 → **1** (-1) | 4 → **3** (-1) |
| **D4** | 27 → **18** (-9) | 3 → **4** (+1) | 22 → **14** (-8) | 3 → **2** (-1) | 5 → **3** (-2) |
| **D5** | 31 → **18** (-13) | 3 → **4** (+1) | 27 → **15** (-12) | 4 → **1** (-3) | 6 → **3** (-3) |
| **D6** | 34 → **20** (-14) | 3 → **4** (+1) | 30 → **16** (-14) | 5 → **2** (-3) | 7 → **3** (-4) |
| **Total (D1–D6)** | **145 → 103 (-42 rooms, -29%)** | **17 → 21 (+4 keys)** | **121 → 81 (-40 checks, -33%)** | **15 → 7 (-8 switches)** | **29 → 16 (-13 hooks)** |

---

## §6 Defaults Applied (Pending Bryce's Confirmation)

1. **`#1` Non-check optional rewards (`DR12`):** Applied in D2 (`U03`) and D6 (`R03`, `U07` side nooks) for healing/currency caches.
2. **`#2` Varied Boss Key roles (`DR5`):** Applied in D3 (Interior Sanctum Gate), D4 (1F Hub Big Chest), and D6 (1F Shaft Big Chest). D1, D2, and D5 use the Boss Key on the Boss Door.
3. **`#3` Small-key ceiling unfrozen to 4–5 (`DR4`):** Applied in D3–D6 (4 small keys each, raising density from 0.09–0.14/rm to 0.20–0.22/rm).
4. **`#4` Hard room cap of 22 for D3–D9 (`DR1`):** All of D3–D6 sit at 18–20 rooms.
5. **`#5` Optional locked room covered by key pool (`DR4`, `DR15`):** Applied in D5 (`Lock 2` gates optional `B03`, safely covered by 4 keys for 4 locks).
6. **`#6` Multi-entrance overworld-linked dungeon (`DR13`):** Applied in D5 (Entrances A, B, and C linked by exterior overworld paths and a B1 tunnel).
7. **`#7` Rebuild order:** Still open for Bryce — rebuild D1–D2 on `main` first, or build D3 under the new spec first and revisit D1–D2 after.
