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

## How to Use

1. **Before coding**: Read 00 (overview) and 04 (technical) to understand scope and project layout.
2. **Implementing gameplay**: Follow 01 (mechanics) and 02 (characters/enemies) for movement, collisions, and behavior.
3. **Building levels**: Use 03 (levels/world) for tile layers, object placement, and design rules.
4. **Polish**: Use 05 (UI/audio) for HUD, menus, sounds, and music.

When the design or tech approach changes, update the relevant spec and keep the rest in sync.

## Version

- **Spec version**: 1.0
- **Target engine**: Godot 4.2+
- **Last updated**: March 2025
