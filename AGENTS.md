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
- Starting location in the fixed (seed-zero) playthrough
- Dependency notes (what must be true before this item is useful, and what this item retroactively unlocks in earlier areas)

Never hardcode “if player has bow, open this door” inside room scripts. The door checks the item table.

## Branch & Review Workflow

**Current phase: main-only.** All work happens directly on `main`.

- Commit and push straight to `main` (pull first; see Pull Before Work below).
- Feature branches and the `staging` branch are optional and unused during this phase.
- The `require-staging-source` check workflow has been removed, so it no longer blocks merges into `main`.

**TODO (later):** Once a stable first product exists, restore the full three-branch protection model:
- **Feature branches** (`bot-*` or descriptive names): unrestricted. Bot may push freely.
- **staging**: Pull requests required. Bryce (repo admin) may push directly. Bot pull requests require Bryce’s approval.
- **main**: Pull requests required. Bryce’s approval required. Admin bypass for Bryce only. Main only accepts merges from `staging`, enforced by the `require-staging-source` required status check (GitHub Actions workflow to be re-added).

### Bypass Policy

- **atlas464 (Bryce, repo admin)** bypasses the pull request, approval, required status check and conversation-resolution requirements on both `main` and `staging`. This works through admin bypass (`enforce_admins` is off). GitHub did not accept an explicit per-user pull request bypass allowance on this personal repo, so admin status is the only bypass mechanism.
- **All other collaborators, including bot accounts**, must follow the rules. Bot pull requests into `staging` need Bryce’s approval, and bots never push to `main` or `staging` directly.

## Commit Style

Batch related changes into fewer, larger commits, ideally one commit per task or logical group of changes (see Commit Pacing and Humanized Activity below).  
Message format: `type: short description`  
Examples: `feat: add player 8-direction controller`, `fix: door gate checks item table`, `docs: update AGENTS.md`

## Naming Conventions

- Audio files use a category prefix plus a functional name: `sfx_` for sound effects, `music_` for music tracks (e.g. `sfx_swing_light.ogg`, `music_dungeon_01.ogg`).
- No trademarked or franchise names in any filename.
- Describe mood or function instead of referencing source material or inspiration.
- Use version numbers (`_01`, `_02`) only for genuine variants of the same asset.

## Open Decisions

- Seed validity: strict logic (guaranteed completable) vs allow unwinnable seeds.
- Whether dungeon layouts themselves ever randomize, or only item placement.

## Agent Behavior

- Grok agents handle all work on the repo, including dependency-graph and seed-validator reasoning. Confirm seed logic with headless tests. Bryce's own playtesting backs this up.
- Always read this file at the start of a session.
- During the main-only phase, commit directly to `main`. Once the three-branch model is restored, never push directly to `main` or `staging` unless you are Bryce.
- When uncertain about a design decision, stop and ask rather than inventing logic.

## Commit Pacing and Humanized Activity

- Batch related changes into fewer, larger commits rather than many small rapid-fire commits. Aim for at most one push per task or logical group of changes.
- When multiple tasks are pending, space out separate push operations by at least a few minutes rather than pushing everything back-to-back.
- Do not re-run device-flow or token re-authentication more than once per session unless the token has actually expired.
- Prefer completing a full task (code + tests + docs) in one commit over splitting it across several.
- If GitHub shows a CAPTCHA or rate-limit warning, stop all pushes immediately and wait for manual review before continuing.

## Pull Before Work

- Before starting any new task or commit, always pull the latest changes from the remote branch you are working on (`git pull`) so your local copy is current and you avoid conflicts with other agents' work.
