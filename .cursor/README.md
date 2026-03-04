# Cursor configuration for Platformer

This folder configures Cursor for the Godot Super Mario–style platformer project.

## Contents

| Path | Purpose |
|------|--------|
| **rules/** | Project and file-specific rules (.mdc). Always-apply project overview + Godot/platformer + memory rules. |
| **commands/** | Chat commands (type `/` in Composer). **next** (do next step, repeatable), run-game, follow-specs, add-level, add-enemy, **generate-assets**, **generate-audio**, explore-codebase. |
| **memory/** | Long-term memory (SQLite): `memory.py` for read/write; used by /next to persist context across runs. See memory/README.md. |
| **skills/** | Project skill: godot-platformer-specs (specs-first implementation). |
| **agents/** | Subagents: platformer-developer (implement/fix), godot-explorer (explore/find). |

## Quick reference

- **Specs**: All design is in repo root `specs/` — see `specs/README.md`.
- **Build step by step (no game dev experience)**: Run `/next` in chat; it does one step and says "Run /next again." Repeat.
- **Run game**: `/run-game` or open project in Godot and press F5.
- **Implement**: Follow specs; use platformer-developer or `/follow-specs` when starting a feature.
- **Explore**: Use godot-explorer or `/explore-codebase`.
- **Art / audio (no experience)**: `/generate-assets` — AI-generated placeholder sprites and tiles into `assets/art/`. `/generate-audio` — list of SFX/BGM to generate with external AI tools and where to put files.

Full agent and workflow overview: **AGENTS.md** in project root.
