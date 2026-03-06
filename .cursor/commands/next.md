# Do the next step (repeatable)

You are helping someone who has **never made a game before**. They will run this command repeatedly. Each time you run in the **vibe coding environment**: use long-term memory, specs, and the step→spec mapping so each assignment is completed effectively. When a step needs graphics or audio, use the asset/audio workflows below so the game gets placeholder art and (where applicable) sound without the user having to create assets by hand.

## Vibe coding environment

- **Memory**: `.cursor/memory/` — At start, read last 15 entries; at end, write step_completed (and optional bug_fix). Keeps context across runs so you don’t redo steps.
- **Codebase map**: `.cursor/rules/codebase-map.mdc` — Up-to-date list of **implemented** scenes, scripts, and assets (enemies, levels, blocks, UI, projectiles). Use it when assessing what exists and when editing so you don't assume only spec-minimum content (e.g. 5 enemy types, 6 levels, level generator, checkpoints).
- **Specs**: `specs/` — Single source of truth. **specs/06-implementation-next.md** maps each step to spec sections and path conventions (e.g. `scenes/main.tscn`, `scenes/world/level_1_1.tscn`, `assets/art/`, `assets/audio/`). Read the listed sections before implementing.
- **Companion commands** (use their workflows inside /next when relevant; you don’t need the user to run them separately):
  - **generate-assets** (`.cursor/commands/generate-assets.md`): When a step needs sprites or tiles and `assets/art/` has nothing suitable, generate placeholder art with image generation and save to `assets/art/characters/`, `assets/art/tiles/`, `assets/art/items/`, or `assets/art/ui/` per 04-technical-godot; then implement the step using those assets. If art already exists, use it.
  - **generate-audio** (`.cursor/commands/generate-audio.md`): When a step introduces or expects SFX/BGM (e.g. jump, stomp, coin, goal, BGM), use the same workflow: list required files and paths from 05-ui-audio, provide short AI prompts for external tools if the user will add files, and wire up any files already in `assets/audio/sfx/` or `assets/audio/music/` (AudioStreamPlayer or AudioManager).
  - **add-level**, **add-enemy**: Follow their workflows when the step is “first level”, “more levels”, or “Goomba” (read specs, then implement).

0. **Load memory** — Run `python .cursor/memory/memory.py read --last 15` from the project root. Use the output to see: which step was last completed, recent bugs/decisions, and which files were touched. Let this inform your Assess and Decide (e.g. don’t redo a step that’s already in memory as completed).
1. **Assess** — Check what already exists in the project (files and folders). Use **.cursor/rules/codebase-map.mdc** for the current list of implemented scenes/scripts. Look for: `project.godot`, `scenes/`, `scripts/`, `assets/`, and key files (player, levels, GameManager, etc.). Cross-check with memory: if memory says step N was completed, the corresponding files should exist.
2. **Decide** — Using the priority list below, pick the **single next step** that is not yet done. The first step that is **not** already recorded as completed in memory and not yet present in the project. Always choose the first incomplete item.
3. **Implement** — Do that one step fully (create files, wire scenes, follow `specs/`). For which spec sections apply and path conventions, use **specs/06-implementation-next.md**. Use the vibe coding environment effectively:
   - **Graphics**: If this step needs sprites or tiles (player, level, blocks, HUD, enemies) and there is no suitable art in `assets/art/`, follow **.cursor/commands/generate-assets.md**: generate placeholder images (pixel-style, 16×16 or 32×32 as per spec), save to the correct `assets/art/` subfolder, then build the scene/script to use those textures. If art already exists, use it.
   - **Audio**: If this step introduces or expects sound (SFX like jump/stomp/coin or BGM), follow **.cursor/commands/generate-audio.md**: ensure required files are listed with paths and AI prompts; if files already exist in `assets/audio/sfx/` or `assets/audio/music/`, add and wire AudioStreamPlayer nodes (or AudioManager) per specs/05-ui-audio.
   Keep the step small enough to complete in one go.
4. **Add tests (prevent drift)** — Before running any tests, add or update **runnable tests** that encode this step’s acceptance criteria so future runs can detect regression. Prefer one or more of:
   - **Headless run** as a test: a script or CI step that runs `godot --path . --headless --quit-after 3` and asserts exit code 0 (and optionally no errors in stderr).
   - **Step-specific acceptance tests**: automated checks (e.g. GUT unit/integration tests, or a small test scene that runs in headless) that verify the row for this step in the Blackbox section below (e.g. “main scene path is set”, “level has spawn and goal”). If the project does not yet use GUT or a test scene, add the minimal runnable check (e.g. headless run script) and document the step acceptance so it can be automated later.
   - Ensure tests are **run in step 5 and 6**; do not run them yet — only add them here.
5. **Test and fix (self-feedback loop)** — Run the tests added in step 4 and verify the step works; fix any bugs:
   - **Run the tests added in step 4**: Execute the headless run (or test script) and any automated tests (e.g. GUT). They must pass; if not, fix the implementation or the tests and re-run until they pass.
   - **Run the project** if `project.godot` exists: run `godot --path . --headless --quit-after 2` (or `godot4` / full path to Godot executable). If the command is not found, skip the run but still do the checks below.
   - **Check lints**: Run ReadLints on any new or edited `.gd` and `.tscn` files (and their scripts). Fix reported errors and warnings.
   - **Sanity-check**: For the files you added or changed, quickly verify: scene node paths and script references exist; no typos in signal names or group names; exported variables match what the spec expects.
   - If the headless run **fails** (non-zero exit or errors in output): read the error, fix the cause (missing scene, script error, wrong path), then **run again**. Repeat until the run succeeds or no further fix is obvious (then report what's left).
   - If **lints** report issues: fix them and re-check lints until clean or no more fixable issues.
6. **Blackbox test and fix** — After the self-feedback loop, run **blackbox tests** (behavior from the outside, no code inspection) and fix any issues before saving memory or reporting:
   - **Run the game**: Execute `godot --path . --headless --quit-after 3` (or `godot4`). The game must start and run for a few seconds without crash or errors in stderr. If it fails, fix the cause and re-run until it passes or the failure is documented.
   - **Step-specific acceptance** (verify from observable behavior or project state; use the row that matches the step you just did):
     - **Step 1**: `project.godot` exists; main scene path in `project.godot` is set and that scene file exists; headless run exits 0.
     - **Step 2**: Main scene loads; headless run shows no "failed to load" or missing node errors in output.
     - **Step 3**: Player scene and script exist; if a level exists that uses the player, headless run succeeds (no script/scene errors).
     - **Step 4**: Level scene exists; it has spawn and goal (grep or quick read); headless run succeeds when main loads this level.
     - **Step 5**: Running the game (headless) reaches the level and does not error on spawning the player at the spawn point.
     - **Step 6**: Camera limits are set (in level or main); headless run succeeds.
     - **Step 7**: Goal area is present; headless run succeeds (goal trigger not required to fire in headless).
     - **Step 8**: Kill Y or death zone is implemented; headless run succeeds.
     - **Steps 9+**: Headless run succeeds; any new scenes/scripts referenced by main or level exist and load without error.
   - **Run the tests added in step 4** again (headless run and any automated tests). They must pass; fix failures before proceeding.
   - If any blackbox check **fails**: fix the underlying issue (scene path, missing node, script error, etc.), then **re-run blackbox** (headless + step acceptance). Repeat until all blackbox checks pass or you document what could not be fixed.
   - Only after blackbox passes (or is documented as blocked) proceed to step 7 Save memory and Report.
7. **Save memory** — Run a write command so the next run remembers this step. Example (adjust step number and summary to what you did):
   ```bash
   python .cursor/memory/memory.py write --type step_completed --summary "Created Godot project and folder structure" --step 1 --files "project.godot" --spec "specs/04-technical-godot.md"
   ```
   If you fixed bugs during test-and-fix or blackbox, you can also add a second write with `--type bug_fix` and a short summary. Ensure the script is run from the **project root** (workspace path).
8. **Report** — Only after add-tests, test-and-fix, blackbox test-and-fix, and saving memory: say exactly what you did, what you verified (e.g. "Tests added", "Headless run OK", "Lints clean", "Blackbox: step acceptance passed"), and: **"Run /next again to do the next step."** If something could not be fixed (e.g. Godot not in PATH), say so and still save memory and tell the user to run `/next` again.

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

**When to use asset/audio workflows during Implement**: Steps 3 (player), 4 (level), 10 (HUD), 11 (blocks), 12 (Goomba) often need graphics—use generate-assets workflow if `assets/art/` has no suitable art. Steps that add sound (e.g. 9+ for UI feedback, 13 for full SFX/BGM) — use generate-audio workflow and wire files from `assets/audio/` when present.

## Rules

- **Use long-term memory**: At start, run `python .cursor/memory/memory.py read --last 15`. After test-and-fix and blackbox, run `python .cursor/memory/memory.py write ...` for the step you completed (see step 7 above). This keeps context across runs so the next /next knows where we are.
- Do **only one** numbered step per run. If the user says "do 2 steps" or "continue", you may do two in one run; otherwise stick to one.
- **Use the vibe coding environment**: Rely on specs (and 06-implementation-next) and on the generate-assets / generate-audio workflows when a step needs graphics or audio. Prefer **AI-generated placeholder art** when a step needs sprites/tiles and none exist—follow generate-assets to create and save images, then implement. For sound, follow generate-audio (list + paths + wire if files exist). Fallback: minimal runnable (colored rectangles or built-in shapes) is fine so the user can press F5 and see something move.
- Always **read the relevant spec** before implementing (e.g. mechanics for player/gravity, technical for project structure).
- **Never skip adding tests (step 4).** For each step, add runnable tests that encode acceptance before running them; this prevents drift and regression.
- **Never skip the test-and-fix loop.** Always run the tests added in step 4 (and lints) after implementing, fix any failures, then run blackbox.
- **Never skip the blackbox test-and-fix loop.** After test-and-fix, run headless and step-specific acceptance; fix any failures and re-run until blackbox passes (or document what's blocked). Only then save memory and report.
- Only say "Run /next again" after add-tests, test-and-fix, blackbox, and saving memory. After that, **always** end with: **"Run /next again to do the next step."**

## If the project is already playable

If steps 1–8 are done and the user can run the game, move to 9 (GameManager), then 10 (HUD), then 11 (blocks), then 12 (enemies). Keep advancing down the list each time `/next` is run.
