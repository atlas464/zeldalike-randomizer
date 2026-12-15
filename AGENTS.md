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

Three branches with asymmetric rules:

- **Feature branches** (`bot-*` or descriptive names): unrestricted. Bot may push freely.
- **staging**: Pull requests required. Bryce (repo admin) may push directly. Bot pull requests require Bryce’s approval.
- **main**: Pull requests required. Bryce’s approval required. Admin bypass enabled for Bryce only.  
  Main only accepts merges that originate from the `staging` branch (enforced via required status check / GitHub Actions).

**Rule of thumb**:
- Small internal fixes (typos, numbers, crashes already reproduced) may go feature → main with Bryce’s approval.
- Anything touching progression, the item table, dungeon gates, or the randomizer logic must go through staging → main.

## Commit Style

Small, frequent commits.  
Message format: `type: short description`  
Examples: `feat: add player 8-direction controller`, `fix: door gate checks item table`, `docs: update AGENTS.md`

## Open Decisions

- Seed validity: strict logic (guaranteed completable) vs allow unwinnable seeds.
- Whether dungeon layouts themselves ever randomize, or only item placement.

## Agent Behavior

- Prefer Grok models for routine scaffolding and GDScript.
- Escalate to Claude Sonnet (via prepaid credits) for dependency-graph or seed-validator reasoning.
- Always read this file at the start of a session.
- Never push directly to `main` or `staging` unless you are Bryce.
- When uncertain about a design decision, stop and ask rather than inventing logic.
