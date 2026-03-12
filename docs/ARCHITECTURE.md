# Architecture

This document describes the runtime architecture of the platformer: how scenes connect, how data flows, and how the major systems interact.

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        Godot Engine                         │
│                                                             │
│  Autoloads (always in tree):                                │
│  ┌─────────────┐  ┌──────────────┐                          │
│  │ GameManager  │  │ AudioManager │                          │
│  │ (state/flow) │  │ (sfx/bgm)   │                          │
│  └──────┬──────┘  └──────┬───────┘                          │
│         │                │                                  │
│  ┌──────┴────────────────┴──────────────────────────────┐   │
│  │              Current Scene Tree                       │   │
│  │                                                       │   │
│  │  Title Screen  ──or──  Level  ──or──  Game Over      │   │
│  │                         │                             │   │
│  │                    ┌────┴────┐                        │   │
│  │                    │  Level  │                        │   │
│  │                    │  Root   │                        │   │
│  │                    └────┬────┘                        │   │
│  │          ┌──────┬──────┼──────┬──────┐               │   │
│  │        Player  Enemies Blocks Items  UI              │   │
│  │        (body)  (group) (body) (area) (HUD)           │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

## Scene Hierarchy

### Main Scene (`scenes/main.tscn`)

The entry point registered in `project.godot`. Decides what to load first (title screen or a level) and manages top-level scene transitions.

### Level Scene (`scenes/world/level_X_Y.tscn`)

Each level is a self-contained scene with this structure:

```
Level (Node2D, script: level.gd)
├── LevelBackground (instance of level_background.tscn)
├── TileMapLayer(s) (terrain)
├── Spawn (Marker2D) — player spawn position
├── Goal (Area2D) — level end trigger
├── Player (instance of player.tscn)
├── Camera2D (follows player, with limits)
├── Enemies (Node2D container)
│   ├── Goomba, Koopa, Spiny, PiranhaPlant, Lakitu...
├── Blocks (Node2D container)
│   ├── QuestionBlock, Brick, HiddenBlock, WarpPipe, Beanstalk...
├── Items (Node2D container)
│   ├── Coin, Mushroom, FireFlower, Star, OneUp...
├── Checkpoints (Node2D container)
│   ├── Checkpoint (invisible, progress-based)
├── HUD (instance of hud.tscn)
└── PauseMenu (instance of pause_menu.tscn)
```

### UI Scenes

All UI is in `scenes/ui/`. Each screen is a standalone scene loaded by `GameManager` or level scripts:

| Scene | Purpose | Loaded By |
|-------|---------|-----------|
| `title_screen.tscn` | Start menu | `main.gd` on launch |
| `level_select.tscn` | Pick unlocked levels | Title screen, pause menu |
| `hud.tscn` | Lives/score/coins overlay | Level scene (instanced) |
| `pause_menu.tscn` | Pause overlay | Level scene (instanced) |
| `options_menu.tscn` | Volume/fullscreen | Title screen, pause menu |
| `controls_screen.tscn` | Keybinding reference | Options menu |
| `level_complete.tscn` | Victory overlay | Level on goal reached |
| `game_over.tscn` | Game over screen | GameManager when lives = 0 |

## Data Flow

### Signal Architecture

The project uses Godot signals for loose coupling. The two autoloads act as event buses.

```
Player (dies)
    │
    ├──▶ GameManager.subtract_life()
    │        │
    │        ├── lives_changed signal ──▶ HUD updates display
    │        ├── life_lost signal ──▶ Level handles respawn
    │        └── (if lives = 0)
    │             ├── game_over signal ──▶ Load game_over.tscn
    │             └── save_game() ──▶ user://save.cfg
    │
    └──▶ AudioManager.play_sfx("death")

Player (collects coin)
    │
    ├──▶ GameManager.add_coin()
    │        │
    │        ├── coins_changed signal ──▶ HUD updates
    │        └── (if coins >= 100)
    │             ├── lives += 1
    │             ├── lives_changed signal ──▶ HUD updates
    │             └── AudioManager.play_sfx("1up")
    │
    └──▶ AudioManager.play_sfx("coin")

Player (reaches goal)
    │
    └──▶ GameManager.on_level_completed(path)
             │
             ├── Update last_level_unlocked
             ├── level_completed signal
             ├── save_game() ──▶ user://save.cfg
             └── Level shows level_complete overlay
```

### State Ownership

| State | Owner | Persisted? |
|-------|-------|-----------|
| Lives, score, coins | GameManager | No (reset each game) |
| High score | GameManager | Yes (`user://save.cfg`) |
| Last level unlocked | GameManager | Yes |
| Volume/fullscreen | GameManager | Yes |
| Player power state | Player script | No |
| Current checkpoint | Level script | No |
| Enemy alive/dead | Individual enemy | No |

## Player System

### State Machine

The player uses a state-based system for power levels:

```
Small ──(mushroom)──▶ Big ──(fire flower)──▶ Fire
  ▲                    │                       │
  │              (hit by enemy)          (hit by enemy)
  │                    │                       │
  │                    ▼                       ▼
  │                  Small ◀──────────────── Big (or Small)
  │                    │
  │              (hit by enemy)
  │                    │
  │                    ▼
  └─────────────── Death ──▶ Respawn (Small)
```

### Jump Mechanics

The player implements Mario-style jumping with three quality-of-life features:

1. **Coyote time** (~0.1s): Can jump briefly after walking off a platform
2. **Jump buffer** (~0.1s): Pre-land jump input is queued
3. **Variable height**: Hold jump for full arc; release early for short hop (reduced gravity while rising + held)

### Invincibility

Triggers:
- After respawn: 2-3 seconds
- After power-down hit: 2-3 seconds
- Star power-up: 10-15 seconds

During invincibility, the player flashes and cannot take damage.

## Enemy System

### Common Behavior

All enemies share:
- Belong to the `enemy` group
- Physics layer 3, mask includes world (1) and one_way (2)
- Patrol movement with edge/wall turning
- Stomp detection (player feet from above)
- Fireball vulnerability (most enemies)

### Enemy Types

| Enemy | Behavior | Stomp | Fireball | Special |
|-------|----------|-------|----------|---------|
| **Goomba** | Walk, turn at edges/walls | Kill | Kill | Simplest enemy |
| **Koopa** | Walk, turn at edges/walls | Shell state | Kill | Shell can be kicked, kills others |
| **Piranha Plant** | Emerge from pipe on timer | Kill (when exposed) | Kill | Hides briefly before emerging |
| **Spiny** | Walk, turn at edges/walls | Hurts player (no stomp) | Kill | Only fireball/shell kills |
| **Lakitu** | Float above, throw spikes | Kill | Kill | Projectile spawner (lakitu_spike) |

## Subworld System (Warp Pipes & Beanstalks)

The game supports transitioning to subworlds (underground, cloud) and back:

```
Overworld (level_1_1)
    │
    ├── WarpPipe (crouch to enter)
    │       │
    │       └──▶ Underground (level_1_1_underground)
    │                │
    │                └── Exit WarpPipe ──▶ Back to Overworld
    │
    └── Beanstalk (climb to top)
            │
            └──▶ Cloud World (level_1_1_cloud)
                     │
                     └── Exit WarpPipe ──▶ Back to Overworld
```

**State management:**
- `GameManager.return_level_path` stores the overworld path
- `GameManager._return_entrance_position` stores where to place the player on return
- Overworld node visibility/process_mode is saved and restored
- A cooldown prevents immediate re-entry after exiting
- Each subworld can only be visited once per level load

## Level System

### Level Script (`scripts/world/level.gd`)

Handles:
- Player spawning at Spawn marker (or last checkpoint)
- Camera limit setup from level bounds
- Kill Y detection (player falls below level)
- Goal trigger → level complete flow
- BGM selection based on scene path (underground/cloud/overworld)
- Checkpoint tracking (progress-based: player X > checkpoint X)
- Respawn logic (death → restart at checkpoint or spawn)

### Level Generator (`scripts/world/level_generator.gd`)

Procedurally generates levels using `LevelGeneratorConfig`:
- Terrain segments (ground, gaps, platforms)
- Enemy placement (scaled by difficulty)
- Block and coin placement
- Spawn and Goal positioning

### Level Validator (`scripts/world/level_validator.gd`)

Checks levels against `specs/03-levels-world.md` rules:
- Required nodes (Spawn, Goal) exist
- Spawn/checkpoints/coins are on solid ground
- Goal is placed correctly
- Kill Y is set
- Terrain has visual representation

## Block System

### Hit Detection

Blocks detect hits from below using collision:
1. Player jumps upward, head hits block bottom
2. Block script runs `head_bump()` (or equivalent)
3. Block-specific behavior triggers (spawn item, break, crack)
4. Player receives brief downward velocity (bounce off)

### Block Types

| Block | Hit by Small | Hit by Big |
|-------|-------------|------------|
| **Question** | Spawn item, become used | Same |
| **Brick** | Crack texture | Break (queue_free), add score |
| **Hidden** | Become visible, spawn item | Same |

### Item Spawning

Blocks preload item scenes and instance them:
1. Block determines item type (coin, mushroom, fire flower, star, 1-up)
2. Item scene is instantiated and added to the level tree
3. Item script handles its own movement (mushroom moves horizontally, star bounces)
4. Item's Area2D detects player overlap → apply effect

## Audio Architecture

```
AudioServer
├── Master bus ──▶ speakers
│   ├── Music bus (BGM)
│   └── SFX bus (effects)
│
AudioManager (singleton)
├── bgm_player (AudioStreamPlayer, bus: Music)
└── sfx_pool[6] (AudioStreamPlayer pool, bus: SFX)
```

- **SFX**: Pool of 6 players; `play_sfx()` picks the next free one
- **BGM**: Single player; `play_bgm()` stops current and starts new
- **File lookup**: Tries `.ogg` first, then `.wav`, then generates a fallback beep
- **Pause ducking**: `set_bgm_ducked(true)` lowers BGM; restored on resume

## Persistence

Save/load uses Godot's `ConfigFile` format at `user://save.cfg`:

```
[game]
high_score=12500
last_level_unlocked=3

[options]
volume_master=0.8
volume_music=0.6
volume_sfx=1.0
fullscreen=false
```

- **Loaded** in `GameManager._ready()`
- **Saved** on level complete, game over, and options change
- **Reset**: Delete `user://save.cfg` to start fresh

## Performance Considerations

- **TileMap**: All static terrain uses TileMapLayer for batched rendering
- **Enemy pooling**: Not implemented; enemies are instanced per-level and freed on death
- **Off-screen**: No automatic enemy disable; levels are short enough that this isn't needed
- **Physics**: All movement in `_physics_process()`; timers for non-physics behavior
- **Audio pool**: 6 SFX players prevent allocation spikes
