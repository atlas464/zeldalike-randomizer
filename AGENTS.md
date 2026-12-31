# AGENTS.md

## Project: zeldalike-randomizer

Top-down action-adventure game in the spirit of The Legend of Zelda: A Link to the Past.  
Built from the start so that key item placement can be randomized.  
First playthrough is fixed and identical for every player (seed zero). Subsequent playthroughs support item randomization.

**Engine**: Godot 4.x (2D)  
**Art**: Placeholder shapes and colors until art direction is locked.  
**Primary goal**: Items are data, never hardcoded logic.

## Core Architecture Rule

All key items live in a single data table (Resource, JSON, or Godot Resource).  
Each entry contains:
- Name
- What it enables / unlocks
- Dependency notes (what must be true before this item is useful, and what this item retroactively unlocks in earlier areas)

Items do not store where they live. Vanilla placement is keyed check → item (see Checks and chest placement).

Never hardcode “if player has bow, open this door” inside room scripts. The door checks the item table.

## Checks and chest placement

**Decided by Bryce, Dec 27, 2026.** This is the canonical randomizer data model. The same convention is in [DESIGN.md](DESIGN.md).

- Every check (item location) in the world has its own unique, stable name, for example a Dungeon 1 chest named `d1_emberseed_chest`. A chest's `chest_id` is that check name and must match its dungeon or overworld doc's check pool.
- The data is keyed location → item: each check entry holds the vanilla item mapped to it. Items do not store where they live.
- Each check also carries its access logic: the requirements (progression items, keys, and so on) needed to reach it. Sphere-zero checks have no requirements. Collecting progression items unlocks further checks.
- The randomizer shuffles items across checks using that per-check logic.
- **Every item check is shuffleable by default** (decided Dec 27, 2026). This is a game-wide standard for current and future dungeons and the overworld. Nothing is pinned to its vanilla check unless Bryce explicitly calls out an exception. If he does not say otherwise, the check is shuffleable. Under shuffle, a progression item such as the Emberseed can land in any check that is reachable without that item.
- **Reachability assumes worst-case small-key use** (decided Dec 27, 2026), the way the Palace of Darkness does. A player can spend keys on any door they can reach, in any order. Logic cannot depend on the vanilla layout or route. A check pool's required-logic column lists only that check's direct gate.

`placements/vanilla.tres` is the seed-zero table: check name → item-table entry. Access logic lives on the check, not on the item. Chests look up contents by check name through `Game.placed_item()`. A check missing from the table is an error.

Before pushing, run the placement verifier and make sure it passes:

```
godot --headless --path . res://tools/verify_vanilla_placements.tscn
```

The verifier scans every `rooms/*.tscn` and the sandbox chest in `main.tscn`. The same check also runs with `godot --headless --path . -- --verify-placements`. Placement tests live in `tests/test_placement.gd` and run through `godot --headless --path . --script res://tests/run_tests.gd`.

## Branch & Review Workflow

**Decided by Bryce, Dec 29, 2026.** Grok Build cloud agents working on Bryce's repos run from his `atlas464` account and push directly to `main` without pull requests, matching `.cursor/rules/atlas464-direct-push.mdc`. Bryce reverts anything he doesn't want.

- **atlas464** (Bryce, and tools running under that account, including Grok Build cloud agents, desktop Grok Build, and Coding Bot) pushes directly to `main`. Do not open pull requests under `atlas464`.
- Pull first (see Pull Before Work below). `staging` is unused in this phase.
- The `require-staging-source` check workflow has been removed, so it no longer blocks merges into `main`.

**TODO (later):** Once a stable first product exists, restore the full three-branch protection model:
- **Feature branches** (`bot-*` or descriptive names): unrestricted. Bot may push freely.
- **staging**: Pull requests required. Bryce (repo admin) may push directly. Bot pull requests require Bryce’s approval.
- **main**: Pull requests required. Bryce’s approval required. Admin bypass for Bryce only. Main only accepts merges from `staging`, enforced by the `require-staging-source` required status check (GitHub Actions workflow to be re-added).

### Bypass Policy

- **atlas464 (Bryce, repo admin)** bypasses the pull request, approval, required status check and conversation-resolution requirements on `main`. This works through admin bypass (`enforce_admins` is off). GitHub did not accept an explicit per-user pull request bypass allowance on this personal repo, so admin status is the only bypass mechanism. Tools running under `atlas464`, including Grok Build cloud agents, desktop Grok Build, and Coding Bot, use that same bypass and push directly to `main` without pull requests. Bryce reverts anything he doesn't want.
- **Everyone else** must follow branch protection on `main`, which requires pull requests.

## Commit Style

Batch related changes into fewer, larger commits, ideally one commit per task or logical group of changes (see Commit Pacing and Humanized Activity below).  
Message format: `type: short description`  
Examples: `feat: add player 8-direction controller`, `fix: door gate checks item table`, `docs: update AGENTS.md`

## Naming Conventions

- Audio files use a category prefix plus a functional name: `sfx_` for sound effects, `music_` for music tracks (e.g. `sfx_swing_light.ogg`, `music_dungeon_01.ogg`).
- No trademarked or franchise names in any filename.
- Describe mood or function instead of referencing source material or inspiration.
- Use version numbers (`_01`, `_02`) only for genuine variants of the same asset.

## Art Assets and Repo Size

Git keeps every committed version of a file forever, even after it is replaced or deleted. To keep the repo small and within GitHub's free Git LFS quota (10 GiB storage and 10 GiB download per month), follow these rules for art and audio:

- **Commit only approved finals.** Drafts, takes, iterations and alternate versions stay out of the repo. Keep them in an ignored local folder or in shared storage such as Google Drive, and commit an asset only after Bryce approves it.
- **Replace sparingly.** Overwrite a committed asset only for a real change, not for small re-exports. Each new version adds its full size to history.
- **No source files.** Layered or working files (for example `.psd`, `.kra`, `.aseprite`, `.blend`), raw renders, video references and uncompressed audio (`.wav`) stay out of the repo. Commit only the exported game asset (`.png`, `.ogg`).
- **Git LFS is enabled (Dec 30, 2026).** `.gitattributes` tracks `.png`, `.jpg`, `.jpeg`, `.webp`, `.ogg`, `.wav`, `.mp3`, `.ttf` and `.otf` with Git LFS. Every machine that clones the repo needs Git LFS installed and initialized (`git lfs install`) before cloning or pulling; without it, assets check out as small text pointer files and Godot fails to load them. Never bypass LFS for a tracked type. Older versions of these files committed before Dec 30 remain in normal Git history.
- **Watch the download quota.** Every fresh full clone downloads all LFS files and counts against the monthly download allowance. Prefer pulling into an existing local checkout over fresh clones when possible.
- **Never rewrite history to shrink the repo** without Bryce's explicit approval, because it requires a force push.

## Open Decisions

- Seed validity: strict logic (guaranteed completable) vs allow unwinnable seeds.
- Whether dungeon layouts themselves ever randomize, or only item placement.
- **Decided (Dec 27, 2026):** seed-zero / vanilla placement is keyed check → item. Each check has a unique stable name, holds its vanilla item, and carries its own access logic. Items do not store where they live. See Checks and chest placement.
- **Decided (Dec 27, 2026):** every item check is shuffleable by default, in current and future dungeons and the overworld. An exception exists only if Bryce explicitly calls one out.
- **Decided (Dec 27, 2026):** reachability assumes worst-case small-key use. Required logic lists only each check's direct gate.
- **Decided (Dec 30, 2026):** Continue after save-and-quit never returns the hero to where they quit. **Planned (design):** Continue loads at a predetermined spawn point, such as the hero's house or the starting area, plus possibly a few others added during development. Spawn points, including their map states and how one is picked, will be decided as the map is developed (see [docs/CORRUPTION_MECHANICS.md](docs/CORRUPTION_MECHANICS.md)). **Currently built:** Continue starts the player at the default spawn in the center of the overworld grid; predetermined continue points are not built yet. The earlier Dec 27 decision noted that predetermined continue points would let players save-warp, for example save and quit inside a dungeon and continue outside it. **Placeholder:** Continue spawn points are not final.
- **Decided (Dec 27, 2026):** Dungeon 1 is **Ember Crypt** and Dungeon 2 is **Hanging Canopy**. Emberseed is the Dungeon 1 item, not the dungeon name.
- **Decided (Dec 27, 2026):** the Dungeon 1 progression reward is the Heart Container, a max-life increase. That reward is final unless Bryce changes it.
- **Decided (Dec 30, 2026):** the art standard is native 1920x1080 pixel art with 96x96 tiles and a hero about 120 px tall. It replaces the old 320x180 viewport with 16x16 tiles. See docs/art/README.md.

## Agent Behavior

- Grok agents handle all work on the repo, including dependency-graph and seed-validator reasoning. Confirm seed logic with headless tests. Bryce's own playtesting backs this up.
- Always read this file at the start of a session. Also read `README.md`, `DESIGN.md`, and every file under `docs/` before starting work.
- Do not edit spec or design docs (`DESIGN.md`, `docs/*`) unless Bryce asks, with one exception: agents (Coding Bot, Grok Build) may and must update factual build-status statements in any doc when their work lands, including what exists in code, room counts, built enemies and bosses, file paths, and resolved-by-build notes. Do not change design intent, rules, or open design decisions unless Bryce asks; list those proposed changes for him instead.
- Grok Build cloud agents working on Bryce's repos run from his `atlas464` account and push directly to `main` without pull requests. Bryce reverts anything he doesn't want. Once the three-branch model is restored, follow that model.
- When uncertain about a design decision, stop and ask rather than inventing logic.

## Docs map

- [DESIGN.md](DESIGN.md): read for the high-level randomizer concept, the check → item placement convention, item-table fields, and open design questions. Current code and [docs/DUNGEON_1.md](docs/DUNGEON_1.md) are authoritative where this file is stale.
- [docs/DUNGEON_RULES.md](docs/DUNGEON_RULES.md): **authoritative dungeon design rulebook** (`DR1`–`DR16`), per-dungeon D1–D10 budgets, and open decisions for Bryce. Read before designing or rebuilding any dungeon; supersedes `R3`, `R8`, `R9`, `R13`, the open-ended "at least two optional hooks" checklist item, and the "more rooms, a longer key chain" step-up wording.
- [docs/LEVEL_DESIGN.md](docs/LEVEL_DESIGN.md): read alongside [docs/DUNGEON_RULES.md](docs/DUNGEON_RULES.md) for hard constraints `C1`/`C2`, legacy rule IDs `R1`–`R14`, and repo conventions.
- [docs/research/README.md](docs/research/README.md): index of the four Dec 30, 2026 design research tracks (ALTTP, dungeon theory, non-ALTTP 2D dungeons, and overworld design).
- [docs/ITEM_DESIGN.md](docs/ITEM_DESIGN.md): read before designing, adding, or changing items. Rule IDs `I1`–`I11` and the Wildroot item set live here.
- [docs/DUNGEON_1.md](docs/DUNGEON_1.md): read before building or changing any Dungeon 1 room, gate, chest, or check. This spec is authoritative for Dungeon 1.
- [docs/DUNGEON_2.md](docs/DUNGEON_2.md): read before building or changing any Dungeon 2 room, gate, chest, or check.
- [docs/DUNGEON_3.md](docs/DUNGEON_3.md): read before building or changing any Dungeon 3 room, gate, chest, or check.
- [docs/DUNGEON_4.md](docs/DUNGEON_4.md): read before building or changing any Dungeon 4 room, gate, chest, or check.
- [docs/DUNGEON_5.md](docs/DUNGEON_5.md): read before building or changing any Dungeon 5 room, gate, chest, or check.
- [docs/DUNGEON_6.md](docs/DUNGEON_6.md): read before building or changing any Dungeon 6 room, gate, chest, or check.
- [docs/DUNGEON_SCOPE_COMPARISON.md](docs/DUNGEON_SCOPE_COMPARISON.md): D1–D6 scope comparison, budget validation, and before/after redesign summary.
- [docs/OVERWORLD.md](docs/OVERWORLD.md): read before planning or building overworld screens, dungeon entrances, or overworld checks, including the draft overworld design rules (`OW1`–`OW26`, with item placement, Dec 30, 2026, not final) and rough three-state concepts. See also [docs/UNDERWAYS.md](docs/UNDERWAYS.md), the draft rulebook for small interiors (`UW1`–`UW22`).
- [docs/ENEMY_DESIGN.md](docs/ENEMY_DESIGN.md): read before adding or changing enemies or placing them in rooms.
- [docs/art/THEMES.md](docs/art/THEMES.md): read when reviewing Dungeon 1 or Dungeon 2 visual direction.
- [docs/art/dungeon3/THEMES_D3.md](docs/art/dungeon3/THEMES_D3.md): read when reviewing Dungeon 3 visual direction. Take A (Sunbleached Sky Shrine) is the chosen direction.
- [docs/art/README.md](docs/art/README.md): read before any art, sprite, tileset, or visual-style work. It indexes the art direction guides, starter assets, and hero sprite sheet, and lists the steps for applying them.
- [docs/art/SPRITE_CRAFT_GUIDE.md](docs/art/SPRITE_CRAFT_GUIDE.md): read before making or animating any sprite sheet. Research on frame counts, timing, walk cycles, readable sword swings and production pipelines. Owned by Story Bot. Its recommended standard is a proposal, not decided.
- [assets/audio/README.md](assets/audio/README.md): read before adding or replacing sound effects or music.
- [docs/DEBUG_TOOLS.md](docs/DEBUG_TOOLS.md): read before changing the debug menu, warp tools, or the debug flag.
- [docs/STORY.md](docs/STORY.md): read before writing or changing any story, lore, or narrative content. Owned by Story Bot. Draft content is not final.
- [docs/CHARACTERS.md](docs/CHARACTERS.md): read before writing character dialogue or making character art. Owned by Story Bot. Contains the hero's only visual reference.
- [docs/CORRUPTION_MECHANICS.md](docs/CORRUPTION_MECHANICS.md): read before working on corruption tiers, resets, cross-run unlocks, boss shuffle, or the enemy randomizer. Owned by Coding Bot. Draft content is not final.

## Save data

**Decided by Bryce, Dec 30, 2026.** **Planned (design):** one local save file holds four profiles, switchable from the main menu. Each profile holds its unlocks plus one active or suspended run. Starting a new run ends that profile's current run and keeps the profile's unlocks. The player can delete all progress on a profile or delete the profile. The old per-run save slots are retired. See [docs/CORRUPTION_MECHANICS.md](docs/CORRUPTION_MECHANICS.md).

**Currently built:** three save slots. Save format is defined in `save_data.gd`. Files live under `user://saves/` as JSON slots (`slot_0.json` … `slot_2.json`). Version 1 stores every run field `Game` keeps in memory. The fields below describe this current format.

- `room_flags`: per-room flag dictionary.
- `opened_chests`: opened chest IDs.
- `unlocked_doors`: unlocked door IDs.
- `defeated`: defeated enemies, keyed by room scene and node name.
- Per-dungeon keys, maps, wayfinders, and boss keys: `small_keys_by_dungeon`, `dungeon_maps`, `wayfinders`, `boss_keys`.
- `seed` and `shuffle_mode`: reserved for the randomizer (`seed` defaults to `0`, `shuffle_mode` defaults to `"fixed"`).
- Reserved overworld fields: `overworld_screen`, `player_x`, `player_y`. `overworld_screen` is the planned grid id (for example `"D4"`). `player_x` / `player_y` may store the hero position, but Continue does not restore that position (see the Dec 30, 2026 Continue decision).
- `extras`: unknown keys from a newer build, kept so later overworld or randomizer fields can land without a format break.

Other version-1 fields include `version`, `saved_at`, `scene_path`, `current_room_id`, `current_dungeon_id`, `equipped_path`, `collected_paths`, `owned_paths`, `switch_smashed`, `visited_rooms`, `player_max_health`, `player_health`, and `currency`.

Rules:

- Any new persistent state (for example Dungeon 2's Canopy Switch) must be a `Game` field captured by the save, with a save/load test.
- Every room in a new dungeon must set its own `dungeon_id`. `room.gd` defaults to `"dungeon_1"`.
- Continue after save-and-quit does not restore the saved scene or pixel position. **Planned (design):** it loads at a predetermined spawn point, such as the hero's house or the starting area, plus possibly a few others added during development. **Currently built:** it starts the player at the default spawn in the center of the overworld grid. Predetermined continue points are not built yet.

## When a dungeon, enemy, item or system lands

Before the work lands, check each doc below, update affected factual build status, and skip sections the change does not affect:

- [ ] **Dungeon spec** (or the relevant enemy, item, or system spec): update its build status and factual details. For each open question the build answered, add "Built as: …", not "approved"; the decision is still Bryce's.
- [ ] **[README Build status](README.md#build-status)**: update the single source of truth from the code.
- [ ] **[docs/OVERWORLD.md](docs/OVERWORLD.md)**: update dungeon entrances and whether each dungeon is planned or built.
- [ ] **[docs/ENEMY_DESIGN.md](docs/ENEMY_DESIGN.md)**: update the current enemy audit.
- [ ] **[docs/art/README.md](docs/art/README.md)**: update which art exists and which art is applied in the game.
- [ ] **Repo conventions** in [docs/LEVEL_DESIGN.md](docs/LEVEL_DESIGN.md#repo-conventions) and [docs/ITEM_DESIGN.md](docs/ITEM_DESIGN.md#repo-conventions): update the factual descriptions of existing files and implemented features.
- [ ] **Docs map** in this file: add an entry for every new doc.
- [ ] **Stale code comments**: list them, with file and line, for Coding Bot.

Item entries stay marked as placeholders until Bryce decides on items. Send story changes to Story Bot; [docs/STORY.md](docs/STORY.md) is owned by Story Bot.

Every implementation brief for Grok Build must include this checklist.

## Debug tools

Dev-only menu for warping, granting items, and play cheats. See [docs/DEBUG_TOOLS.md](docs/DEBUG_TOOLS.md). Debug builds enable it by default. Release exports keep it off unless `--debug-tools` or `ZELDALIKE_DEBUG=1` is set. Open with F1, backtick, or LB+RB+Start.

## Testing

Before pushing, run:

```
godot --headless --path . --script res://tests/run_tests.gd
```

and make sure it passes. CI (`.github/workflows/tests.yml`) runs the same command on every push and pull request, after installing Godot 4.6.3 and importing the project.

New systems and dungeons add suites as `tests/test_<name>.gd`. The runner only discovers files in `tests/` whose names begin with `test_` and end with `.gd`. Methods on those suites must also begin with `test_`.

## Commit Pacing and Humanized Activity

- Batch related changes into fewer, larger commits rather than many small rapid-fire commits. Aim for at most one push per task or logical group of changes.
- When multiple tasks are pending, space out separate push operations by at least a few minutes rather than pushing everything back-to-back.
- Do not re-run device-flow or token re-authentication more than once per session unless the token has actually expired.
- Prefer completing a full task (code + tests + docs) in one commit over splitting it across several.
- If GitHub shows a CAPTCHA or rate-limit warning, stop all pushes immediately and wait for manual review before continuing.

## Pull Before Work

- Before starting any new task or commit, always pull the latest changes from the remote branch you are working on (`git pull`) so your local copy is current and you avoid conflicts with other agents' work.
