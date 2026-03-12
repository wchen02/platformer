# Agent and Cursor setup for Platformer

This project is a **Super Mario–style 2D platformer** in **Godot 4**. All design lives in **specs/**; Cursor is configured so agents follow those specs and use the right tools.

## Specs (source of truth)

- **specs/README.md** — Index of all specs
- **specs/00-overview.md** — Vision, scope, core loop
- **specs/01-mechanics-physics.md** — Movement, jump, camera, blocks, goal
- **specs/02-characters-enemies.md** — Player, enemies, power-ups, scoring
- **specs/03-levels-world.md** — Levels, tiles, objects
- **specs/04-technical-godot.md** — Project structure, nodes, signals
- **specs/05-ui-audio.md** — HUD, menus, audio, save

When implementing or changing gameplay, **read the relevant spec first** and implement to match.

## Cursor configuration

### Rules (`.cursor/rules/`)

- **project-overview.mdc** — Always on; points to specs and conventions
- **godot-gdscript.mdc** — Godot 4 / GDScript when editing `.gd`, `.tscn`, `.tres`
- **platformer-mechanics.mdc** — Mechanics and spec adherence for scenes/scripts/specs
- **memory.mdc** — Long-term memory (SQLite): load at start of /next, save at end; see `.cursor/memory/`

### Commands (type `/` in chat)

- **/next** — **Start here if you're new.** Decide the next step, implement it, then tell you to run `/next` again. Repeat until the game is playable and beyond.
- **/run-game** — How to run the game (Godot F5 or CLI)
- **/follow-specs** — Reminder to use specs before implementing
- **/add-level** — Workflow to add or edit a level
- **/add-enemy** — Workflow to add or edit an enemy
- **/generate-assets** — AI-generated placeholder sprites and tiles into `assets/art/`
- **/generate-audio** — List of SFX/BGM to generate with external AI tools and where to put files
- **/explore-codebase** — Explore structure and find behavior

### Skills (`.cursor/skills/`)

- **godot-platformer-specs** — Specs-first implementation; when to read which spec and how to stay consistent

### Agents (`.cursor/agents/`)

- **platformer-developer** — Implements and fixes the game following specs; use for building/fixing features
- **quality-gate-game-director** — Runs quality audits and game-director checks; produces acceptance checklist, QA plan, fun audit rubric, tuning targets, red-flag fixes, and build-hygiene policy. Use before release or when assessing feel and polish.
- **godot-explorer** — Explores the codebase and answers “where is X?” / “how does Y work?”; use for discovery and onboarding

## Suggested usage

- **New to game dev / build step by step** → Run **/next** in chat. It does one step, then says "Run /next again." Keep running **/next** until you have a playable game.
- **Implement a feature** → Use **platformer-developer** or say “follow the specs” and use **/follow-specs**.
- **Find something** → Use **godot-explorer** or **/explore-codebase**.
- **Add a level** → **/add-level** (or ask to add a level; agent will use the spec).
- **Need art but never drew** → **/generate-assets** for AI placeholder sprites/tiles; **/generate-audio** for prompts and paths for SFX/BGM.
- **Run the game** → **/run-game** or open in Godot and press F5.
- **Quality audit / pre-release check** → Use **quality-gate-game-director** (or "run quality gate") to get the full checklist and fix list.

## Team Documentation

For team collaboration, see the `docs/` folder:

- **[CONTRIBUTING.md](CONTRIBUTING.md)** — Branching, PRs, code style, spec-first workflow
- **[docs/DEVELOPER_GUIDE.md](docs/DEVELOPER_GUIDE.md)** — Setup, project structure, autoloads, common tasks
- **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** — Scene flow, signals, data flow, system diagrams
- **[docs/TESTING.md](docs/TESTING.md)** — Headless tests, level validation, acceptance criteria, manual checklist
- **[docs/STYLE_GUIDE.md](docs/STYLE_GUIDE.md)** — GDScript conventions, naming, scene patterns

## Tech stack

- **Engine**: Godot 4.x (4.2+)
- **Language**: GDScript
- **Project layout**: See `specs/04-technical-godot.md`
