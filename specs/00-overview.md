# Super Mario Replica — Game Overview

## 1. Vision & Scope

A 2D side-scrolling platformer that replicates the core feel and mechanics of classic Super Mario Bros. (NES, 1985). The game should be recognizable as a Mario-style experience while using original or placeholder assets to avoid IP issues.

### 1.1 Goals

- **Faithful feel**: Run, jump, stomp, and power-up mechanics that match the original’s responsiveness and “game feel.”
- **Replayable**: Multiple levels with increasing difficulty, secrets, and optional challenges.
- **Polished**: Clear feedback (animations, sound, particles), consistent controls, and stable performance.
- **Extensible**: Clean architecture so levels, enemies, and power-ups can be added without major refactors.

### 1.2 Non-Goals (Out of Scope for Initial Spec)

- 3D or isometric views.
- Multiplayer (local or online).
- Full world map (overworld); can be added later.
- Exact asset or level clones of Nintendo IP; use original or generic placeholders.

### 1.3 Target Platforms

- **Primary**: Desktop (Windows, macOS, Linux) via Godot export.
- **Optional later**: Web (HTML5) and/or mobile, if export targets are enabled.

---

## 2. Core Loop

1. **Start level** → Player spawns at start; goal is to reach the end (flag/pipe/trigger).
2. **Traverse** → Run and jump through platforms, avoid or defeat enemies, break blocks, collect coins and power-ups.
3. **Win condition** → Reach goal → brief celebration → next level or level select.
4. **Lose condition** → Lose all lives (e.g. fall in pit, hit enemy, time out) → game over or retry.

---

## 3. High-Level Features

| Feature | Description |
|--------|-------------|
| **Player (Mario)** | Run, jump, crouch (optional), fireball when powered up; size states (small / big). |
| **Enemies** | Goomba, Koopa (shell kick), etc.; stomp or fireball to defeat. |
| **Blocks** | Breakable (brick), question (item), solid (ground), hidden (secret). |
| **Power-ups** | Mushroom (grow), Fire Flower (shoot), Star (temporary invincibility). |
| **Collectibles** | Coins (100 = 1-up), 1-up mushrooms, score items. |
| **Level elements** | Pipes, pits, moving platforms, flag/goal. |
| **Lives & score** | Lives decrease on death; score from coins, enemies, blocks; high score persistent. |
| **World/levels** | Multiple levels (e.g. 1-1, 1-2, …); level select or linear progression. |

---

## 4. Reference & Inspirations

- **Super Mario Bros. (NES)** — Primary reference for movement, jump arcs, enemy behavior, and level structure.
- **Super Mario Bros. 3** — Optional inspiration for overworld and variety; not required for initial spec.
- **Super Mario World** — Optional reference for spin jump and extra mechanics; not required for initial spec.

---

## 5. Document Index

Specifications are split into the following files:

| Document | Purpose |
|----------|---------|
| `00-overview.md` | This file — vision, scope, core loop. |
| `01-mechanics-physics.md` | Movement, jump, gravity, collision, camera. |
| `02-characters-enemies.md` | Player states, enemy types, AI, damage rules. |
| `03-levels-world.md` | Level layout, tiles, objects, goals, secrets. |
| `04-technical-godot.md` | Godot version, project structure, nodes, signals. |
| `05-ui-audio.md` | HUD, menus, sound effects, music, accessibility. |
| `06-implementation-next.md` | Mapping of /next steps to spec sections; path and naming conventions. |

All specs live under `specs/` and should be updated when the design or technical approach changes.
