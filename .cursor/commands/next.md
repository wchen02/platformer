# Do the next step (repeatable)

You are helping someone who has **never made a game before**. They will run this command repeatedly. Each time:

1. **Assess** — Check what already exists in the project (files and folders). Look for: `project.godot`, `scenes/`, `scripts/`, `assets/`, and key files like `scenes/player/player.tscn`, `scenes/world/level_1_1.tscn`, `scenes/main.tscn`, GameManager autoload, etc.
2. **Decide** — Using the priority list below, pick the **single next step** that is not yet done. Always choose the first incomplete item.
3. **Implement** — Do that one step fully (create files, wire scenes, follow `specs/`). Keep the step small enough to complete in one go.
4. **Report** — At the end, say exactly what you did and: **"Run /next again to do the next step."**

## Priority list (in order — do the first that’s missing)

1. **Godot project** — `project.godot` exists with 2D defaults and main scene set; folders exist: `scenes/`, `scripts/`, `assets/` (with subfolders per `specs/04-technical-godot.md`). If nothing exists, create the minimal project and folder structure.
2. **Main scene** — `scenes/main.tscn` exists and is set as main in `project.godot`. It should load the first level (or a simple test level) when the game runs. If no level exists yet, main can be a Node2D that loads a level scene you will create in step 4.
3. **Player** — `scenes/player/player.tscn` (CharacterBody2D) and `scripts/player/player.gd` with: left/right movement, jump (coyote time optional for v1), gravity, and collision with the world. Use placeholder shapes/sprites if no art. Per `specs/01-mechanics-physics.md` and `specs/02-characters-enemies.md`.
4. **First level** — `scenes/world/level_1_1.tscn` with: a TileMapLayer or simple StaticBody2D ground, a spawn Marker2D, a goal Area2D. Level script or main sets camera limits. Per `specs/03-levels-world.md` and `specs/04-technical-godot.md`.
5. **Spawn player in level** — When the level loads, the player scene is instanced and placed at the spawn point. Either main or the level scene parents the player and sets position from the spawn marker.
6. **Camera** — Camera2D follows the player (e.g. as child of player or level with position updated to player). Set limit_left/limit_right from level size.
7. **Goal** — When player enters the goal Area2D, level complete: show a simple message or load next level / restart. Use a signal or direct call to a small game-flow script.
8. **Death** — If player goes below a kill Y (e.g. below level), respawn at spawn point or lose a life and respawn. Per `specs/01-mechanics-physics.md`.
9. **Lives and GameManager** — GameManager autoload: lives, score, coins; subtract life on death, game over when lives = 0. Per `specs/04-technical-godot.md` and `specs/05-ui-audio.md`.
10. **HUD** — Simple HUD (lives, score, coins) that reads from GameManager. Per `specs/05-ui-audio.md`.
11. **Blocks** — Question block and/or brick in level; head bump from below (bounce player, spawn coin or mushroom). Per `specs/01-mechanics-physics.md` and `specs/02-characters-enemies.md`.
12. **Goomba** — Add Goomba enemy scene; patrol and stomp to kill. Per `specs/02-characters-enemies.md` and `/add-enemy`.
13. **More content** — More levels, Koopa, power-ups, sound, title screen — continue in spec order.

## Rules

- Do **only one** numbered step per run. If the user says "do 2 steps" or "continue", you may do two in one run; otherwise stick to one.
- Prefer **minimal but runnable**: placeholder art (colored rectangles or built-in shapes) is fine so the user can press F5 and see something move.
- Always **read the relevant spec** before implementing (e.g. mechanics for player/gravity, technical for project structure).
- After implementing, **always** end with: **"Run /next again to do the next step."**

## If the project is already playable

If steps 1–8 are done and the user can run the game, move to 9 (GameManager), then 10 (HUD), then 11 (blocks), then 12 (enemies). Keep advancing down the list each time `/next` is run.
