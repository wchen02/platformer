# Super Mario Replica — Specifications

This folder contains the full design and technical specifications for a Super Mario–style 2D platformer built in **Godot 4.x**. Use these docs as the single source of truth for mechanics, content, and implementation.

## Document Index

| File | Description |
|------|-------------|
| **[00-overview.md](00-overview.md)** | Vision, scope, core loop, feature list, and doc index |
| **[01-mechanics-physics.md](01-mechanics-physics.md)** | Movement, jump, gravity, camera, blocks, pipes, projectiles, goal, death/respawn |
| **[02-characters-enemies.md](02-characters-enemies.md)** | Player states, controls, animations; enemies (Goomba, Koopa); power-ups and items; scoring and lives |
| **[03-levels-world.md](03-levels-world.md)** | Level structure, tiles/layers, objects, design guidelines, example 1-1 layout |
| **[04-technical-godot.md](04-technical-godot.md)** | Godot version, project structure, scenes, physics layers, groups, signals, export |
| **[05-ui-audio.md](05-ui-audio.md)** | HUD, menus (title, pause, game over, level complete), SFX, BGM, persistence |
| **[06-implementation-next.md](06-implementation-next.md)** | Mapping of /next command steps to spec sections; path and naming conventions |
| **[07-quality-gate.md](07-quality-gate.md)** | Quality Gate audit: acceptance checklist (A), QA plan (B), fun rubric (C), tuning targets (D), red flags and fixes (E), build hygiene (F). Use with /next to fix issues. |

## How to Use

1. **Before coding**: Read 00 (overview) and 04 (technical) to understand scope and project layout.
2. **Using /next**: Use 06 (implementation-next) to see which spec sections apply to each step and the canonical paths (e.g. `scenes/main.tscn`, `scenes/world/level_1_1.tscn`). Use 07 (quality-gate) to fix red flags and meet acceptance criteria.
3. **Implementing gameplay**: Follow 01 (mechanics) and 02 (characters/enemies) for movement, collisions, and behavior.
4. **Building levels**: Use 03 (levels/world) for tile layers, object placement, and design rules. Level scenes live under `scenes/world/` (e.g. `level_1_1.tscn`).
5. **Polish**: Use 05 (UI/audio) for HUD, menus, sounds, and music.

When the design or tech approach changes, update the relevant spec and keep the rest in sync.

## Version

- **Spec version**: 1.0
- **Target engine**: Godot 4.2+
- **Last updated**: March 2025
