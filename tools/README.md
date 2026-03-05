# Platformer tools

## Level generation

Generate a playable level `.tscn` from the command line using `LevelGenerator` and `LevelGeneratorConfig`.

**Run from project root:**

```bash
./tools/generate_level.sh
```

Saves to `scenes/world/generated_level.tscn` (random seed) or `scenes/world/generated_level_<seed>.tscn` when a seed is set.

**Optional environment variables:**

| Variable | Description |
|----------|--------------|
| `GEN_LEVEL_SEED` | Integer seed for reproducible generation. 0 = random. |
| `GEN_LEVEL_DIFFICULTY` | 0.0–1.0. Higher = more enemies, blocks, gaps. |
| `GEN_LEVEL_WIDTH` | Level width in pixels (2400–12000). |
| `GEN_LEVEL_OUTPUT` | Output path (e.g. `scenes/world/my_level.tscn`). |

**Examples:**

```bash
GEN_LEVEL_SEED=42 ./tools/generate_level.sh
GEN_LEVEL_DIFFICULTY=0.8 GEN_LEVEL_SEED=1 ./tools/generate_level.sh
GEN_LEVEL_OUTPUT=scenes/world/custom.tscn ./tools/generate_level.sh
```

**Implementation:** The script runs `res://tools/run_generate_level.tscn` so the project (and autoloads) loads; that scene’s script builds the level, sets node owners for packing, and saves the `.tscn`. Config is in `scripts/world/level_generator_config.gd`; generator in `scripts/world/level_generator.gd`.

## Level validation

Validate a generated (or any) level scene against Super Mario–style map rules (specs/03-levels-world.md): required nodes (Spawn, Goal), spawn/checkpoints/coins on solid ground, goal placement, kill Y, terrain floor visual, etc.

**Run from project root:**

```bash
./tools/validate_level.sh res://scenes/world/generated_level_7.tscn
```

Or set the path via env:

```bash
GEN_LEVEL_VALIDATE=res://scenes/world/generated_level_7.tscn ./tools/validate_level.sh
```

Exit code 0 = valid, 1 = invalid or error. Output is a line-per-issue report (`[ERROR]` / `[WARNING]`) or `OK`.

**Implementation:** `scripts/world/level_validator.gd` (LevelValidator class); `tools/validate_level.gd` and `tools/run_validate_level.tscn` run it headless.

## Other tools

- **generate_placeholder_art.py** – Generate placeholder PNG sprites (run from project root).
- **generate_placeholder_sfx.py** – Placeholder audio workflow.
