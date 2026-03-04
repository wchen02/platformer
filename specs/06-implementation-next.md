# Implementation Guide — /next Command

This document maps the **/next** command’s priority steps to the specs so each step has a single source of truth. When implementing via `/next`, read the listed spec sections before coding.

## Path and naming conventions

Use these paths and names so project structure, levels, and the /next command stay aligned:

| What | Path or name |
|------|----------------|
| Main scene | `scenes/main.tscn` |
| First level | `scenes/world/level_1_1.tscn` |
| Other levels | `scenes/world/level_1_2.tscn`, … |
| Player | `scenes/player/player.tscn`, `scripts/player/player.gd` |
| Level list | Level scene paths in order, e.g. `res://scenes/world/level_1_1.tscn`, … |

Level list can live in GameManager, a resource, or config; scene paths should follow the `scenes/world/level_X_Y.tscn` pattern.

---

## Step → Spec mapping

Before implementing each step, read the referenced sections. Implement exactly one step per `/next` run.

| Step | Name | Specs to read | Sections (main focus) |
|------|------|----------------|------------------------|
| 1 | Godot project | 04 | §1 Engine, §2 Project structure; create `project.godot`, folders under `scenes/`, `scripts/`, `assets/` per 04; set main scene when created. |
| 2 | Main scene | 04 | §2 Project structure, §3.1 Root/Main; `scenes/main.tscn` loads first level or a placeholder until step 4. |
| 3 | Player | 01, 02 | 01: §2 Movement, §2.3 Gravity, §2.5 Collision; 02: §1.2 Size states (small only for v1), §1.3 Controls, §1.4 Animations (placeholder OK). CharacterBody2D, move, jump (coyote optional v1), gravity, world collision. |
| 4 | First level | 03, 04 | 03: §1.1 Single level, §2 Tiles & layers, §3.1 Placed nodes (spawn, goal), §6 File & scene organization; 04: §3.2 Level scene. TileMap or StaticBody2D ground, Marker2D spawn, Area2D goal, camera limits from level. |
| 5 | Spawn player in level | 04 | §3.2 Level scene, §3.3 Player; main or level instances player and sets position from spawn Marker2D. |
| 6 | Camera | 01, 04 | 01: §3 Camera (follow, dead zone, bounds); 04: §3.8 Camera. Camera2D follows player, limit_left/limit_right from level. |
| 7 | Goal | 01, 04 | 01: §8 Goal / win condition; 04: §3.2 Level scene, §6 Signals. Goal Area2D body_entered → level complete (message or next level). |
| 8 | Death | 01 | §9 Death & respawn (kill Y, respawn at spawn, invincibility optional v1). |
| 9 | Lives and GameManager | 04, 05 | 04: §3.1 Main/game flow, §6 Signals (GameManager); 05: §6 Persistence (high score optional). Autoload: lives, score, coins; subtract life on death, game over at 0. |
| 10 | HUD | 05 | §1 HUD (lives, score, coins); read from GameManager. |
| 11 | Blocks | 01, 02 | 01: §4 Blocks & interactables (§4.1 types, §4.2 hit response); 02: §3 Power-ups (mushroom from ? block). Question block and/or brick; head bump bounces player, spawns coin or mushroom. |
| 12 | Goomba | 02, 04 | 02: §2.1 General rules, §2.2 Goomba; 04: §3.4 Enemies, §4 Physics layers, §5 Groups (`enemy`). Patrol, turn at edges, stomp to kill. |
| 13 | More content | All as needed | More levels (03, 04), Koopa (02 §2.3, 04), power-ups (02 §3), sound (05 §3–4), title screen (05 §2.1). Continue in spec order. |

---

## Acceptance and tests

- **Runnable tests**: For each step, add or update tests that encode that step’s acceptance (e.g. headless run, or checks that main scene path is set, level has spawn and goal). See `.cursor/commands/next.md` §4 Add tests and §6 Blackbox test and fix.
- **Step-specific acceptance**: The same command file defines blackbox acceptance per step (e.g. “project.godot exists; main scene path set; headless run exits 0” for step 1). Run those after test-and-fix before saving memory and reporting.

---

## Spec index (quick reference)

| File | Use for |
|------|--------|
| 00-overview.md | Vision, scope, core loop |
| 01-mechanics-physics.md | Movement, gravity, camera, blocks, goal, death |
| 02-characters-enemies.md | Player states, controls, enemies, power-ups, scoring, lives |
| 03-levels-world.md | Level structure, tiles, layers, objects, design guidelines |
| 04-technical-godot.md | Project structure, scenes, nodes, physics layers, groups, signals |
| 05-ui-audio.md | HUD, menus, SFX, BGM, persistence |
| 06-implementation-next.md | This file — /next step → spec mapping and path conventions |
