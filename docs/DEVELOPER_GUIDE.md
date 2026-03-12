# Developer Guide

Complete setup and development guide for the Super Mario-style 2D platformer.

## Prerequisites

| Requirement | Version | Notes |
|-------------|---------|-------|
| **Godot Engine** | 4.2+ (4.6 stable recommended) | Standard build, not .NET |
| **Python 3** | 3.8+ | For placeholder art/SFX generation scripts |
| **Git** | Any recent | For version control |
| **OS** | Windows, macOS, or Linux | macOS/Linux preferred for shell scripts |

### Installing Godot

Download from [godotengine.org](https://godotengine.org/download). Ensure the `godot` (or `godot4`) binary is on your PATH for CLI tools:

```bash
# macOS (Homebrew)
brew install godot

# Verify
godot --version
```

## Project Setup

```bash
# Clone the repository
git clone <repo-url> platformer
cd platformer

# Open in Godot
godot --editor --path .
# Or: open Godot, click "Import", select the project.godot file
```

On first open, Godot will import all assets (textures, audio, scenes). This takes a few seconds and generates the `.godot/` and `.import` caches (both gitignored).

## Running the Game

### From the Godot Editor

Press **F5** (or the Play button). The main scene (`scenes/main.tscn`) loads the title screen.

### From the Command Line

```bash
godot --path .
```

### Headless Mode (CI / Testing)

```bash
./scripts/run_headless.sh
# Or manually:
GODOT_HEADLESS=1 godot --path . --headless --quit-after 3
```

Exit code 0 means success. The `GODOT_HEADLESS=1` environment variable tells autoloads to skip audio loading and title screen interaction.

## Project Structure

```
platformer/
├── project.godot            # Godot project config (main scene, autoloads, input, physics layers)
├── AGENTS.md                # AI agent and Cursor IDE configuration
├── CONTRIBUTING.md          # How to contribute
├── specs/                   # Design specifications (source of truth)
├── docs/                    # Developer documentation (this folder)
│
├── scenes/                  # Godot scene files (.tscn)
│   ├── main.tscn            # Entry point: loads title or level
│   ├── player/              # Player character scene
│   ├── enemies/             # Enemy scenes (goomba, koopa, piranha, spiny, lakitu)
│   ├── blocks/              # Interactive blocks (question, brick, pipes, platforms)
│   ├── items/               # Collectibles (mushroom, fire flower, star, coin, 1-up)
│   ├── projectiles/         # Fireball, lakitu spike
│   ├── world/               # Level scenes, backgrounds, checkpoints
│   └── ui/                  # HUD, menus, overlays
│
├── scripts/                 # GDScript files (.gd), mirrors scenes/ structure
│   ├── autoload/            # Singletons: GameManager, AudioManager
│   ├── player/
│   ├── enemies/
│   ├── blocks/
│   ├── items/
│   ├── projectiles/
│   ├── world/               # Level logic, generator, validator
│   ├── ui/
│   └── main.gd
│
├── assets/                  # Art, audio, fonts, themes
│   ├── art/characters/      # Player and enemy sprites
│   ├── art/tiles/           # Ground, brick, pipe, hills, platforms
│   ├── art/items/           # Power-up sprites
│   ├── art/ui/              # HUD and menu art
│   ├── audio/sfx/           # Sound effects
│   ├── audio/music/         # Background music
│   └── theme/               # Godot UI theme resource
│
├── tools/                   # CLI tools (level gen, validation, art gen)
│
└── .cursor/                 # Cursor IDE configuration (rules, commands, agents, memory)
```

### Scene ↔ Script Convention

Every scene has a matching script in the parallel `scripts/` folder:

```
scenes/enemies/goomba.tscn  →  scripts/enemies/goomba.gd
scenes/blocks/brick.tscn    →  scripts/blocks/brick.gd
scenes/ui/hud.tscn          →  scripts/ui/hud.gd
```

## Autoloads (Singletons)

Two scripts are registered as autoloads in `project.godot` and are available globally:

### GameManager (`scripts/autoload/game_manager.gd`)

Central game state — lives, score, coins, level progression, persistence.

**Key properties:**
- `lives`, `score`, `coins` — current run state (emit signals on change)
- `high_score`, `last_level_unlocked` — persisted to `user://save.cfg`
- `current_level_path` — which level is loaded
- `LEVEL_LIST` — ordered array of level scene paths

**Key methods:**
- `subtract_life()` → returns `false` if game over (loads game over scene)
- `add_score(value)` / `add_coin()` — update state and emit signals
- `reset_for_new_game()` — reset lives/score/coins to defaults
- `get_next_level_path(current)` — next level in LEVEL_LIST
- `on_level_completed(path)` — update unlock, save, emit signal
- `save_game()` / `_load_save()` — persist to `user://save.cfg`
- `apply_and_save_options(...)` — volume and fullscreen settings

**Signals:**
- `level_started`, `level_completed`, `game_over`, `life_lost`
- `score_changed`, `coins_changed`, `lives_changed`, `high_score_changed`

### AudioManager (`scripts/autoload/audio_manager.gd`)

SFX and BGM playback with bus routing.

**Audio buses:** Master, Music, SFX (created at startup if missing)

**Key methods:**
- `play_sfx(name)` — plays from `assets/audio/sfx/<name>.ogg` (fallback `.wav`, then beep)
- `play_bgm(name)` — plays from `assets/audio/music/<name>.ogg` (fallback `.wav`)
- `stop_bgm()` — stop current BGM
- `set_bgm_ducked(duck)` — lower BGM volume when paused

**Headless:** When `GODOT_HEADLESS=1` is set, audio calls are no-ops to avoid resource warnings.

## Physics Layers & Groups

### Collision Layers (defined in project.godot)

| Layer | Name | Used By |
|-------|------|---------|
| 0 | player | Player body |
| 1 | world | Terrain, blocks, pipes |
| 2 | one_way | One-way and moving platforms |
| 3 | enemies | Enemy bodies |
| 4 | projectiles | Fireballs, lakitu spikes |
| 5 | collectibles | Coins, power-ups |

### Groups

| Group | Members | Used For |
|-------|---------|----------|
| `player` | Player node | Enemy/item detection |
| `enemy` | All enemies | Stomp and fireball kill logic |
| `goal` | Goal areas | Level completion trigger |
| `hazard` | Pits, death zones | Player death detection |
| `collectible` | Coins, items | Collection logic |
| `checkpoint` | Checkpoint nodes | Respawn tracking |

## Input Actions

Defined in `project.godot` and supplemented by `GameManager._ready()`:

| Action | Keys | Purpose |
|--------|------|---------|
| `ui_left` | Left Arrow, A | Move left |
| `ui_right` | Right Arrow, D | Move right |
| `ui_up` | Up Arrow, W | Jump (also used for climbing) |
| `ui_down` | Down Arrow, S | Crouch / enter pipe |
| `ui_accept` | Enter, Space | Jump / confirm in menus |
| `shoot` | X | Fire projectile (fire state) |
| `ui_cancel` | Escape | Pause / back |

## Game Flow

```
Title Screen
    │
    ├── Start Game → Level 1-1
    ├── Level Select → Choose unlocked level
    └── Options → Volume, fullscreen
         │
    Level (gameplay)
    ├── Pause (Escape) → Resume / Restart / Quit
    ├── Death → Respawn (if lives > 0)
    │          → Game Over screen (if lives = 0)
    ├── Goal reached → Level Complete overlay
    │                   → Next Level / Level Select
    └── Warp Pipe → Subworld (underground / cloud)
                     → Exit pipe → Back to overworld
```

## Common Tasks

### Tweaking Player Physics

Edit `scripts/player/player.gd`. Key constants (at 3x world scale):
- Run speed: ~600 px/s
- Jump velocity: ~-900 px/s
- Gravity: ~3000 px/s^2

See `specs/01-mechanics-physics.md` section 10 for tuning reference (multiply by 3 for code values).

### Adding a New Level

1. Duplicate an existing level scene (e.g. `level_1_1.tscn`)
2. Edit terrain, enemies, blocks, items in the Godot editor
3. Ensure it has `Spawn` (Marker2D) and `Goal` (Area2D) nodes
4. Add the path to `GameManager.LEVEL_LIST`
5. Validate: `./tools/validate_level.sh res://scenes/world/your_level.tscn`

### Generating a Random Level

```bash
GEN_LEVEL_SEED=42 GEN_LEVEL_DIFFICULTY=0.5 ./tools/generate_level.sh
```

Output: `scenes/world/generated_level_42.tscn`. See `tools/README.md` for all options.

### Generating Placeholder Art

```bash
python tools/generate_placeholder_art.py
```

Generates colored-rectangle sprites in `assets/art/` for all game objects.

### Adding a Sound Effect

1. Place the audio file in `assets/audio/sfx/<name>.ogg` (or `.wav`)
2. Call `AudioManager.play_sfx("<name>")` from your script
3. If the file is missing, AudioManager plays a fallback beep (no crash)

### Adding Background Music

1. Place the audio file in `assets/audio/music/<name>.ogg` (or `.wav`)
2. Level scripts call `AudioManager.play_bgm("<name>")` in `_ready()`
3. BGM is determined by scene path: `underground`, `cloud`, or `overworld`

## Save Data

Persistence uses `user://save.cfg` (Godot's user data directory):

| Key | Section | Type | Purpose |
|-----|---------|------|---------|
| `high_score` | game | int | Best score across all runs |
| `last_level_unlocked` | game | int | Index into LEVEL_LIST (0-based) |
| `volume_master` | options | float | Master bus volume (0.0-1.0) |
| `volume_music` | options | float | Music bus volume |
| `volume_sfx` | options | float | SFX bus volume |
| `fullscreen` | options | bool | Fullscreen mode |

**Location by OS:**
- Windows: `%APPDATA%/Godot/app_userdata/<project>/save.cfg`
- macOS: `~/Library/Application Support/Godot/app_userdata/<project>/save.cfg`
- Linux: `~/.local/share/godot/app_userdata/<project>/save.cfg`

## Troubleshooting

### Headless test fails with exit code 1

- Check for missing scenes: look for "Failed to load" in output
- Check for script errors: look for "SCRIPT ERROR" in output
- Ensure `project.godot` main scene path is valid

### Scene file (.tscn) merge conflicts

Scene files are plain text but fragile. Prefer:
1. Only one person edits a given scene at a time
2. If conflicts happen, take one version and re-apply the other's changes manually
3. Use the level generator for procedural levels to avoid hand-editing

### Audio not playing

- AudioManager silently handles missing files (fallback beep)
- Check that the file exists at the expected path in `assets/audio/`
- In headless mode (`GODOT_HEADLESS=1`), audio is intentionally disabled

### Godot version mismatch

- The project targets Godot 4.2+; opening in older versions may cause errors
- `project.godot` specifies `config_version=5` and `features=["4.6"]`
- If you see import errors, ensure you're using a compatible Godot version
