# Contributing to the Platformer

Thank you for contributing to this Super Mario-style 2D platformer built in Godot 4. This guide covers everything you need to get started and keep the project healthy.

## Quick Start

1. Clone the repo and open the project in **Godot 4.2+**
2. Read the relevant spec in `specs/` before making changes
3. Create a feature branch, implement, test headless, open a PR

## Specs-First Workflow

This project follows a **specs-first** development model. Design documents in `specs/` are the source of truth for all gameplay, technical, and UI decisions.

**Before writing any code:**

1. Identify which spec covers your change (see [Spec Index](#spec-index) below)
2. Read the relevant section(s)
3. Implement to match the spec
4. If the spec is wrong or incomplete, update the spec first (in the same PR or a preceding one)

### Spec Index

| Spec | Covers |
|------|--------|
| `specs/00-overview.md` | Vision, scope, core loop, feature list |
| `specs/01-mechanics-physics.md` | Movement, jump, gravity, camera, blocks, goal, death |
| `specs/02-characters-enemies.md` | Player states, enemies, power-ups, scoring |
| `specs/03-levels-world.md` | Level structure, tiles, objects, design guidelines |
| `specs/04-technical-godot.md` | Project structure, scenes, physics layers, groups, signals |
| `specs/05-ui-audio.md` | HUD, menus, SFX, BGM, persistence |
| `specs/06-implementation-next.md` | Implementation step order and path conventions |
| `specs/07-quality-gate.md` | Acceptance criteria, QA plan, tuning targets |

## Branching Strategy

| Branch | Purpose |
|--------|---------|
| `main` | Stable, playable build. Always passes headless tests. |
| `feature/<name>` | New feature or content (e.g. `feature/lakitu-enemy`) |
| `fix/<name>` | Bug fix (e.g. `fix/koopa-shell-stuck`) |
| `level/<name>` | New or revised level (e.g. `level/1-7`) |
| `art/<name>` | Asset additions or updates (e.g. `art/player-fire-sprites`) |

**Rules:**
- Branch from `main`
- Keep branches short-lived (merge within a few days)
- Rebase onto `main` before opening a PR to avoid merge conflicts in `.tscn` files

## Pull Requests

### Before Opening a PR

1. **Headless test passes**: Run `./scripts/run_headless.sh` — exit code must be 0
2. **No script errors**: Check Godot console output for errors/warnings
3. **Spec compliance**: Your changes match the relevant spec section(s)
4. **No unrelated changes**: Keep PRs focused on one feature or fix

### PR Template

```markdown
## What

Brief description of the change.

## Why

Link to spec section, issue, or motivation.

## Spec Reference

Which spec(s) and section(s) this implements or modifies.

## Testing

- [ ] Headless test passes (`./scripts/run_headless.sh`)
- [ ] Manual playtest (describe what you tested)
- [ ] Level validation passes (if level was changed)

## Screenshots / Video

(If visual changes, attach before/after)
```

### Review Checklist

Reviewers should verify:
- [ ] Code follows the [Style Guide](docs/STYLE_GUIDE.md)
- [ ] Changes match the referenced spec
- [ ] Headless test passes
- [ ] No new script errors or warnings
- [ ] Scene files (`.tscn`) are not unnecessarily large or contain stale data
- [ ] Physics layers and groups are correct per `specs/04-technical-godot.md` section 4-5

## Commit Messages

Use clear, imperative-mood messages:

```
Add Lakitu enemy with throw behavior

Implement Lakitu per specs/02-characters-enemies.md §2.4:
- Floats and patrols above player
- Throws spike projectiles on timer
- Stomp and fireball both kill
- Added to level 1-6
```

**Format:**
- First line: short summary (50 chars or less)
- Blank line, then details if needed
- Reference spec sections when implementing features

## What to Avoid

- **Don't commit `.godot/` or `.import` files** — they are gitignored and auto-generated
- **Don't commit `*.uid` files** — Godot regenerates these
- **Don't commit `.cursor/memory/*.db`** — local development memory
- **Don't add mechanics that contradict specs** — update the spec first
- **Don't merge `.tscn` files manually** — scene files are fragile; coordinate with teammates or regenerate
- **Don't hard-code file paths** — use `res://` paths for Godot resources, `user://` for save data

## Adding Content

### Adding an Enemy

1. Read `specs/02-characters-enemies.md` for behavior rules
2. Create scene in `scenes/enemies/<name>.tscn`
3. Create script in `scripts/enemies/<name>.gd`
4. Add to the `enemy` group
5. Set physics layer to 3 (enemies), mask to 1 (world) + 2 (one_way)
6. Place in at least one level
7. Run headless test
8. Update `codebase-map.mdc` if you have access

### Adding a Level

1. Read `specs/03-levels-world.md` for layout rules
2. Create scene in `scenes/world/level_X_Y.tscn`
3. Include required nodes: Spawn (Marker2D), Goal (Area2D)
4. Add the level path to `GameManager.LEVEL_LIST`
5. Run `./tools/validate_level.sh res://scenes/world/level_X_Y.tscn`
6. Run headless test

### Adding a Block/Item

1. Read the relevant spec (`specs/01-mechanics-physics.md` for blocks, `specs/02-characters-enemies.md` for items)
2. Follow the existing pattern: scene in `scenes/blocks/` or `scenes/items/`, script in the matching `scripts/` subfolder
3. Set correct physics layers per `specs/04-technical-godot.md` section 4

## Tools

The project includes CLI tools in `tools/`. See `tools/README.md` for details.

| Tool | Purpose |
|------|---------|
| `tools/generate_level.sh` | Generate a random level `.tscn` |
| `tools/validate_level.sh` | Validate a level against spec rules |
| `tools/generate_placeholder_art.py` | Generate placeholder sprite PNGs |
| `tools/generate_placeholder_sfx.py` | Generate placeholder audio files |
| `tools/verify_placeholder_variants.sh` | Verify art variant completeness |

## Communication

- **Specs are the source of truth** — if you disagree with a spec, propose a change
- **Update the codebase map** (`.cursor/rules/codebase-map.mdc`) when adding new scenes or scripts
- **Write clear PR descriptions** — future contributors will read them
- **Ask before large refactors** — coordinate architectural changes with the team

## License

Check the repository root for license information. If no license is present, treat all code as proprietary until one is added.
