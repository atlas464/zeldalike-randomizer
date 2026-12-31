# Design Research Archive (Dec 30, 2026)

This folder versions the four research tracks conducted on Dec 30, 2026 to rewrite our dungeon design rules (see [../DUNGEON_RULES.md](../DUNGEON_RULES.md)) and prepare for overworld design. No ROMs or copyrighted files were downloaded; all quantitative data comes from public randomizer logic, public room maps, design analyses, and community discussions.

## Tracks

1. **A Link to the Past room-by-room breakdown** — [alttp/ALTTP_DUNGEON_ANALYSIS.md](alttp/ALTTP_DUNGEON_ANALYSIS.md) and [alttp/ALTTP_DUNGEONS.csv](alttp/ALTTP_DUNGEONS.csv)
   - Covers all 13 ALTTP dungeons: supertile rooms, wiki sub-areas, floors, small keys (total and critical), Big Key roles, checks, ratios, growth curve, and structural observations compared against our D1–D6 drafts.
   - Key finding: ALTTP dungeons do not grow steadily (rooms shrink in 6 of 12 steps), Dark World keys plateau at 5–6 (~0.33 keys/supertile), Big Keys often guard the big chest instead of a Boss Door, and space is reused through hubs and one-way drops.

2. **Dungeon design theory** — [dungeon-theory/DUNGEON_DESIGN_PRINCIPLES.md](dungeon-theory/DUNGEON_DESIGN_PRINCIPLES.md)
   - Synthesizes Boss Keys (Mark Brown), Joris Dormans (*Adventures in Level Design* / *Unexplored*), Zelda developer interviews, randomizer logic/tracker docs, and contemporary Zelda-likes (*Tunic*, *Minit*, *Blossom Tales*, *Ittle Dew 2*).
   - Key finding: ranks the exact rules driving our D4–D6 scope creep (step-up wording counting rooms/chain depth, keys frozen at 3, unbounded `R3`/`R8`/`R9`/`R13`, fixed skeleton) and proposes candidate principles.

3. **2D adventure dungeons outside ALTTP** — [2d-dungeons/SURVEY.md](2d-dungeons/SURVEY.md), [2d-dungeons/SENTIMENT.md](2d-dungeons/SENTIMENT.md), and [2d-dungeons/GAP_ANALYSIS.md](2d-dungeons/GAP_ANALYSIS.md)
   - Surveys *Link's Awakening*, *Oracle of Seasons*, *Oracle of Ages*, *The Minish Cap*, *A Link Between Worlds*, and indie Zelda-likes (*Tunic*, *CrossCode*, *Ittle Dew 2*, *Blossom Tales*, *Death's Door*, *Hyper Light Drifter*, *Anodyne*, *Eastward*). (Original NES Zelda excluded per Bryce.)
   - Key finding: beloved dungeons stay compact (~11–18 checks), vary their topological skeletons, and revolve around one dungeon-wide macro-gimmick; *CrossCode* (42–44 room fatigue) and *Death's Door* (repetitive 4-branch switch hunts) warn directly against our D4–D6 trajectory.

4. **Overworld design** — [overworld/SURVEY.md](overworld/SURVEY.md), [overworld/PRINCIPLES.md](overworld/PRINCIPLES.md), and [overworld/GAP_ANALYSIS.md](overworld/GAP_ANALYSIS.md)
   - Surveys 2D Zelda and Zelda-like overworlds, dual/multi-era world design (*ALTTP*, *Oracle of Ages/Seasons*, *ALBW*), landmark guidance, and randomizer overworld routing, and compares them against [../OVERWORLD.md](../OVERWORLD.md).
   - Held as input for the upcoming overworld design rules phase.
