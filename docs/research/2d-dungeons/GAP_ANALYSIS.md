# Gap Analysis: Our D1–D6 Dungeons vs. Beloved 2D Adventure Dungeons

*Prepared Dec 30, 2026. Compares our current specs (`/workspace/zeldalike-randomizer/docs/LEVEL_DESIGN.md`, `ITEM_DESIGN.md`, `ENEMY_DESIGN.md`, `DUNGEON_1.md`–`DUNGEON_3.md`, `AGENTS.md`) and paused layout drafts (`/workspace/zr-d456/docs/DUNGEON_4.md`–`DUNGEON_6.md`, `DUNGEON_SCOPE_COMPARISON.md`) against the 2D Zelda and Zelda-like corpus in `SURVEY.md` and `SENTIMENT.md`.*

---

## Executive Diagnosis (Blunt Summary)

**We accidentally engineered a dungeon factory that stamps out the exact same dungeon six times, just 25% longer each time.**

Every single dungeon from D1 to D6 uses the **exact same 15-beat skeleton** (documented verbatim in `DUNGEON_SCOPE_COMPARISON.md` Flag #9, L64):
> Entrance -> Guard Room (Key 1) -> Map Alcove -> Preview Room -> Hub -> West Gallery -> Lock 1 -> Mini-boss (Own Item) -> Safe-Intro Room (Key 2) -> East Wing (Key 3 + Wayfinder) -> Split Court (Lock 2 & Lock 3) -> Boss Key Room -> N Switch Rooms -> One-way drop to Antechamber -> Boss.

By Dungeon 6, that factory produces a **34-room, 30-check, 5-switch, 3-floor** behemoth with only **3 small keys**—more than double the check count of Oracle of Seasons' final dungeon (Sword & Shield Maze: 15 checks) and larger than Eagle's Tower (16 checks), while having **none** of their macro-gimmicks or structural variety. Worse, it repeats the exact flaw players roasted in *Death's Door* ("hit N switches at the end of N branches, rinse and repeat") and marches straight into *CrossCode*'s 30–40 room fatigue zone.

---

## Top 10 Gaps (Ranked by Impact, With Doc Citations)

### Gap 1: Cookie-Cutter Skeleton Across All 6 Dungeons (Zero Structural Variety)
- **What beloved dungeons do:** Every dungeon has a distinct topological silhouette. In ALBW, Tower of Hera is 13 tiny vertical floors (2 keys), Thieves' Hideout is a 1-key co-op heist, Dark Palace is a 3-floor skylight puzzle, and Ice Ruins is a 6-floor drop-shaft. In Minish Cap, Deepwood Shrine revolves around a rotating barrel while Temple of Droplets revolves around thawing a frozen central skylight.
- **What our docs do:** `DUNGEON_1.md` (L23–41), `DUNGEON_2.md` (L28–47), `DUNGEON_3.md` (L34–58), and `DUNGEON_4.md`–`DUNGEON_6.md` all follow the identical coordinate-grid skeleton (`DUNGEON_SCOPE_COMPARISON.md` L64). In every single dungeon, Key 1 is west of the entrance, Lock 1 leads north to the mini-boss who drops the dungeon item, the safe-intro room gives Key 2, and a Split Court offers Lock 2 and Lock 3.
- **Root cause:** Over-literal compliance with the `LEVEL_DESIGN.md` checklist (L38–50) + copying D1's layout forward as a template instead of designing each dungeon's topology around a unique macro-gimmick.

### Gap 2: No Dungeon-Wide Macro-Gimmick (Only "Item-Themed Doors")
- **What beloved dungeons do:** The dungeon *itself* is a physical toy: smashing 4 pillars to collapse Eagle's Tower's 4th floor (LA), altering the Past to change the Present in Mermaid's Cave (OoA), raising/lowering water across 3 floors (OoA D7, ALBW Swamp Palace), bombing ceiling windows to light lower floors (ALBW Dark Palace), rotating a giant barrel hub (Minish Cap D1).
- **What our docs do:** Our dungeons treat **R6 ("Let one theme drive the dungeon", `LEVEL_DESIGN.md` L24)** as cosmetic flavor + item-gated doors. Burning vine curtains (`DUNGEON_1.md` L49–52), swinging across gaps (`DUNGEON_2.md` L52–60), and blowing wind fans (`DUNGEON_3.md` L60–68) are **room-local obstacles**, not a dungeon-wide spatial transformation. Even D4–D6's "Sluice Switches A–C", "Brace Switches A–D", and "Frost Switches A–E" are just abstract counters that unlock a gate in front of the Boss Door.
- **Root cause:** `LEVEL_DESIGN.md` R6 & R9 (L24, L27) don't distinguish between a *room obstacle* (hit switch -> open door) and a *dungeon-wide macro-state* (change water level, collapse floor, rotate hub, alter lighting).

### Gap 3: Runaway Room & Check Bloat (27–34 Rooms, 22–30 Checks) Caused by Linear Escalation
- **What beloved dungeons do:** Oracle of Seasons holds steady at **11–15 checks** from D1 to D8. Oracle of Ages holds at **12–17 checks**. Link's Awakening's Eagle's Tower has **16 checks**. CrossCode's 42–44 room early temples caused widespread player burnout, forcing the devs to cut mid-game temples down to **21–25 rooms**.
- **What our docs do:** Rooms grow monotonically: **13 -> 18 -> 22 -> 27 -> 31 -> 34**; checks grow **10 -> 15 -> 17 -> 22 -> 27 -> 30** (`DUNGEON_SCOPE_COMPARISON.md` L11–37).
- **Root cause:** Treating Bryce's "each dungeon a bit harder" note (`ENEMY_DESIGN.md` L222; `DUNGEON_2.md` L62; `DUNGEON_SCOPE_COMPARISON.md` Flag #1, L43) as **add +4–5 rooms, +1 required switch, +1 floor, and +1 C2 hook every dungeon**.

### Gap 4: Escalating "Hit N Distant Switches" Pad-Loop (0 -> 1 -> 2 -> 3 -> 4 -> 5 Switches)
- **What beloved dungeons do:** Distant switches are memorable when there are 1–2 dramatic, visible world-changes (raising the bridge, thawing the Boss Key). When a game repeats "walk down 4 branches and press 4 switches to open the big door," players immediately call it out as tedious padding (see *Death's Door* critique in `SENTIMENT.md`).
- **What our docs do:** Required switches increase by +1 every dungeon: D1 = 0, D2 = 1 (Canopy Switch), D3 = 2 (Gale Switch + Vane Wheel), D4 = 3 (Sluice A–C), D5 = 4 (Brace A–D), D6 = 5 (Frost A–E) (`DUNGEON_SCOPE_COMPARISON.md` L25, L45–50). That drives key-chain depth from 6 to **13**, making late dungeons miserable "go-mode taxes" in randomizer runs.
- **Root cause:** Misreading `LEVEL_DESIGN.md` R9 ("Let distant actions change distant rooms", L27) as a linear difficulty knob once small keys were capped at 3.

### Gap 5: Frozen, Stretched Key Economy (3 Small Keys Across 34 Rooms)
- **What beloved dungeons do:** Small key counts flex freely to serve the dungeon's shape—**1 to 7** in ALBW/Oracles/LA (e.g., Thieves' Hideout = 1, Cave of Flames = 2, Eagle's Tower = 3, Dancing Dragon = 5, Sword & Shield Maze = 7). Ratios stay near **1 key per 4–6 rooms**.
- **What our docs do:** After Bryce trimmed D3 from 4 keys to 3, D2–D6 all froze at **exactly 3 small keys** (`DUNGEON_SCOPE_COMPARISON.md` L14–18, L43), stretching 3 keys across 34 rooms (1 key per 11+ rooms!) and always placing Lock 1 before the item and Locks 2–3 in a "Split Court" (`DUNGEON_SCOPE_COMPARISON.md` L60). Under worst-case key logic (`AGENTS.md` L34), that creates **zero real key routing variety** across five consecutive dungeons.
- **Root cause:** Treating D3's 3-key trim as a permanent global ceiling while still inflating room counts, AND keeping the exact same Lock 1 / Split Court (Lock 2+3) lock topology so worst-case logic stays easy to verify.

### Gap 6: Overbuilt C2 Hooks Inflating Check Pools (5–7 Hooks per Dungeon)
- **What beloved dungeons do:** Optional backtrack hooks are sparse, high-impact secrets (1–3 per dungeon, like a heart piece or Master Ore behind a visible barrier), not 7 separate item-check alcoves bolted onto every late dungeon.
- **What our docs do:** `LEVEL_DESIGN.md` checklist (L41) asks for *at least two* C2 hooks, but D4–D6 ballooned to **5, 6, and 7 C2 hooks** (`DUNGEON_SCOPE_COMPARISON.md` L16–18, L56). Combined with `AGENTS.md` L33 ("Every item check is shuffleable by default"), every extra hook adds another shuffleable check to a 30-check dungeon, diluting progression density and forcing excessive re-visits in rando.
- **Root cause:** Trying to include a hook for nearly every item in the growing Wildroot item set (`ITEM_DESIGN.md` L118–142) instead of capping at 2–3 memorable hooks per dungeon.

### Gap 7: Shallow Verticality (Floors as Extra Hallways, Not 3D Puzzle Space)
- **What beloved dungeons do:** ALBW's Ice Ruins, ALBW's Dark Palace, LA's Eagle's Tower, and OoS's Poison Moth's Lair make floors **talk to each other**—dropping through holes onto specific lower-floor ledges, shining light from 2F to 1F, bouncing up through ceilings via trampolines, or collapsing 4F onto 3F.
- **What our docs do:** D2 has 2 upper rooms, D3 has 3 upper-terrace rooms, and D4–D6 add both an upper floor (3–4 rooms) and a lower floor (4 rooms) (`DUNGEON_SCOPE_COMPARISON.md` L14–18, L52). But in the layouts, these floors mostly act as **extra side wings** holding an extra switch or optional chest rather than interlocking vertically with the main floor.
- **Root cause:** Mechanical box-checking of `LEVEL_DESIGN.md` R8 ("Use height as a puzzle, not decoration", L26) by bolting on 3–4 room upper/lower annexes instead of designing a vertical cross-section.

### Gap 8: Weak Item Reframing & Late-Only Item Acquisition
- **What beloved dungeons do:** Either (a) the item is obtained *before* or *very early* in the dungeon (ALBW) so 90% of rooms test creative variations of it, OR (b) when obtained mid-dungeon, it **dramatically transforms earlier hub/central rooms** you already walked through (e.g., Hookshot opening shortcuts across the hub, Roc's Cape turning earlier pits into expressways).
- **What our docs do:** Every dungeon locks its own item behind **Lock 1 + Mini-boss** in the exact same northwest corner `(0,2)` (`DUNGEON_1.md` L32–33, `DUNGEON_2.md` L38–39, `DUNGEON_SCOPE_COMPARISON.md` L64). And "reframing earlier rooms" (R4) is reduced to putting **1–2 preview doors** (e.g. a vine curtain at `(2,0)` and `(-1,1)` in `DUNGEON_1.md` L49) rather than transforming how you traverse the central hub itself.
- **Root cause:** Hardcoding the "Mini-boss behind Lock 1 holds the dungeon item" rhythm into every single dungeon instead of varying when the item appears (early, mid, or even split/non-mini-boss).

### Gap 9: Mini-Bosses Don't Test Mechanics, and Combat Variety Lags Room Count
- **What beloved dungeons do:** Mini-bosses introduce a memorable spatial/mechanical twist (chasing Master Stalfos across 4 rooms in LA's Catfish's Maw; fighting Grim Creeper on a narrow ledge in Eagle's Tower; Madderpillar in Minish Cap) and bosses escalate the dungeon's core toy into a multi-stage spectacle (Gyorg Pair sky-riding in Palace of Winds).
- **What our docs do:** Our bosses (`briarheart.gd`, `boughmother.gd`, Stormcrown Roc in `DUNGEON_3.md` L313–329) actually **do** follow R11 well—they're one of the strongest parts of our specs! **However**, our mini-bosses (Bramble Stalker, Canopy Snapper, Vane Sentinel — `ENEMY_DESIGN.md` L29, L80, L96) are **all sword-only arena fights** placed *before* the dungeon item in room `(0,2)`. Meanwhile, regular enemies are 1-damage basic archetypes stretched across 18–34 rooms (`ENEMY_DESIGN.md` L117–244; `DUNGEON_SCOPE_COMPARISON.md` L27), so pacing flattens out in 25+ room drafts.
- **Root cause:** Always placing the mini-boss *before* the dungeon item forces every mini-boss to be a basic sword-only fight (because of C1), wasting a prime opportunity for mid-dungeon mechanical tests.

### Gap 10: Single-Screen 320x180 Readability & Hub Landmark Friction
- **What beloved dungeons do:** Classic 2D Zelda games with 1-screen rooms (Link's Awakening, Oracles) keep dungeons visually readable by giving the **central hub an unmistakable focal landmark** (a frozen skylight, a giant barrel, a 4-pillar chamber, a statue room) and limiting rooms to ~18–25 screens with generous one-way shortcuts/warps back to the entrance.
- **What our docs do:** Per `LEVEL_DESIGN.md` L58, every room is a single **320x180 screen**. At 13 rooms (D1), a 1-screen grid is crisp and readable. At **31–34 single-screen rooms across 3 floors** (D5–D6) with only one one-way drop (Boss Key -> Antechamber) and no entrance warp or central hub shortcuts, a 320x180 grid becomes a disorienting maze of visually similar tiny boxes—recreating the exact hub-less disorientation players hated in OoA's Jabu-Jabu's Belly.
- **Root cause:** Scaling room count 2.6x while keeping 1-screen room granularity and only 1 one-way shortcut per dungeon (`DUNGEON_1.md` L39, `DUNGEON_2.md` L46).

---

## Summary Table: Missing vs. Overbuilt vs. Causing Rule

| Dimension | What's Missing | What's Overbuilt | Rule / Habit Causing It |
| --- | --- | --- | --- |
| **Topology & Identity** | Distinct dungeon silhouettes; dungeon-wide macro-gimmicks (flooding, collapsing floor, light/dark, rotating hub) | Identical 15-beat Guard->Hub->Mini-boss->Split Court skeleton repeated 6x | Literal template copying + `LEVEL_DESIGN.md` checklist (L38–50) |
| **Scope & Pacing** | Tight 14–22 room cap; difficulty via puzzle/enemy/hazard layering | Monotonic room growth (13 -> 34) and check growth (10 -> 30) | "Each dungeon a bit harder" (`ENEMY_DESIGN.md` L222) met via +rooms/+floors |
| **Switches (R9)** | 1–2 dramatic, physically visible dungeon transformations | Linear +1 required switch per dungeon (0 -> 1 -> 2 -> 3 -> 4 -> 5) | R9 (`LEVEL_DESIGN.md` L27) used as difficulty filler after keys capped at 3 |
| **Key Economy (R2)** | Flexible key counts (1–5) & varied lock topologies per dungeon | Frozen 3 small keys across 34 rooms; identical Lock 1 + Split Court | D3 3-key trim treated as global constant; worst-case logic (`AGENTS.md` L34) avoided by freezing lock shape |
| **C2 Hooks & Checks** | 2–3 iconic, memorable come-back-later hooks per dungeon | 5–7 C2 hooks per dungeon inflating check pool to 30 checks | `ITEM_DESIGN.md` hook matrix (L118–142) + `AGENTS.md` L33 (every check shuffleable) |
| **Floors & Height (R8)** | True vertical interplay (drop-throughs, skylights, stacked central shaft) | Separate 3–4 room upper/lower annexes holding extra switches | Mechanical box-checking of R8 (`LEVEL_DESIGN.md` L26) |
| **Shortcuts & Loops (R1)** | Mid-dungeon hub shortcuts & entrance warp tiles for rando dipping | Only 1 one-way drop (Boss Key -> Antechamber) across 34 rooms | Narrow reading of R1 (`LEVEL_DESIGN.md` L19) |
| **Item & Mini-Boss Timing** | Varied item timing (early/mid/non-miniboss); item-testing mini-bosses | Every dungeon item locked behind Lock 1 + sword-only mini-boss in `(0,2)` | Hardcoded D1 skeleton + C1 applied before mini-boss |

---

## Concrete Rule Changes to Fix This Before Rebuilding Dungeons

1. **Cap Dungeon Size & Checks (Hard Budget):** Set a target budget of **12–22 rooms** and **10–18 checks** for *all* dungeons (early = 12–15 rooms, late = 16–22 rooms, final dungeon = max ~24 rooms). **Ban** growing difficulty by adding rooms or switches.
2. **Mandate a Unique Macro-Gimmick & Silhouette (Strengthen R6, Ban the Fixed Skeleton):** Every dungeon spec must state in 1 sentence: *(a) What whole-dungeon physical transformation or spatial toy defines this dungeon?* and *(b) How does its topology differ from every previous dungeon?* Explicitly **forbid** reusing the Guard Room -> Lock 1 -> `(0,2)` Mini-boss -> Split Court skeleton.
3. **Cap Required Distant Switches at 0–2 (Revise R9):** Replace "add +1 switch per dungeon" with 0–2 high-impact physical state changes (flood/drain, collapse floor, rotate hub, open skylight) that visibly alter navigation—never 3–5 abstract gate switches.
4. **Unfreeze Small Keys (1–5) & Vary Lock Topology (Revise R2):** Let small key counts vary between **1 and 5** based on the dungeon's gimmick (e.g., a 1-key macro-puzzle dungeon, a 2-key vertical tower, a 4–5 key non-linear hub). Keep key-to-room density around **1 key per 4–6 rooms**.
5. **Cap C2 Hooks at 2–3 Per Dungeon (Tighten R13):** Stop trying to hook every item in the game into every dungeon. Pick **2–3** high-contrast, memorable hooks visible near the entrance/hub so randomizer re-dips are fast and rewarding.
6. **Add Randomizer "Dip-Friendliness" as a Core Rule (New R15):** Every dungeon must have (a) **3–5 front-loaded checks** reachable within 2–3 rooms of the entrance/hub, (b) **persistent** doors/switches/bridges, and (c) at least **two** loop shortcuts or a mid-dungeon warp back to the entrance/hub.
7. **Vary Dungeon Item & Mini-Boss Placement:** Don't always put the own item behind Lock 1 + a sword-only mini-boss. In some dungeons, give the item early (sphere 0/1 inside the dungeon) and let the mini-boss test it; in others, put the item behind a macro-puzzle with no mini-boss gate at all.