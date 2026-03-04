# Super Mario Replica — Technical Requirements & Godot Project

## 1. Engine & Version

- **Engine**: Godot 4.x (4.2 or 4.3 recommended; use stable release).
- **Renderer**: Forward+ or Compatibility; 2D does not require 3D features.
- **Language**: GDScript for gameplay and level logic; C# optional for performance-critical or shared code.
- **Project**: Single Godot project; 2D project template.

---

## 2. Project Structure

```
project/
├── project.godot
├── specs/                    # Design specs (this folder)
├── assets/
│   ├── art/
│   │   ├── characters/       # Player, enemies sprites/sheets
│   │   ├── tiles/            # Tilesets (ground, blocks, pipes)
│   │   ├── items/            # Power-ups, coins
│   │   └── ui/               # HUD, buttons, fonts
│   ├── audio/
│   │   ├── sfx/              # Sound effects
│   │   └── music/            # BGM
│   └── fonts/
├── scenes/
│   ├── main.tscn             # Entry (title or level loader)
│   ├── world/                # Level scenes
│   │   ├── level_1_1.tscn
│   │   └── ...
│   ├── player/
│   │   └── player.tscn
│   ├── enemies/
│   │   ├── goomba.tscn
│   │   └── koopa.tscn
│   ├── items/
│   │   ├── mushroom.tscn
│   │   ├── fire_flower.tscn
│   │   ├── star.tscn
│   │   └── coin.tscn
│   ├── blocks/
│   │   ├── question_block.tscn
│   │   ├── brick.tscn
│   │   └── ...
│   ├── ui/
│   │   ├── hud.tscn
│   │   ├── title_screen.tscn
│   │   └── game_over.tscn
│   └── projectiles/
│       └── fireball.tscn
├── scripts/
│   ├── autoload/             # Singletons (optional)
│   │   ├── game_manager.gd   # Lives, score, level flow
│   │   └── audio_manager.gd  # SFX/music (optional)
│   ├── player/
│   │   └── player.gd
│   ├── enemies/
│   ├── items/
│   ├── blocks/
│   └── ui/
└── resources/                # Shared resources if needed
    └── level_list.tres       # Level metadata (optional)
```

---

## 3. Key Nodes & Scenes

### 3.1 Root / Main

- **Main scene**: Either title screen or a “game” root that loads level and HUD.
- **Game flow**: Title → Level Select (or first level) → Level → Goal → Next level or Level Select. Game Over → Title or retry.

### 3.2 Level Scene

- **Root**: Node2D (e.g. `Level`).
- **Children**: TileMapLayer(s), Marker2D (spawn), Area2D (goal), Node2D (enemies), Node2D (blocks), Node2D (collectibles), optional moving platforms.
- **Script**: Level script can set camera limits, kill Y, and notify game manager on goal or death.

### 3.3 Player

- **Type**: CharacterBody2D (Godot 4 2D character controller).
- **Children**: CollisionShape2D, Sprite2D/AnimatedSprite2D, optional RayCast2D for ground/one-way.
- **Script**: Input, velocity, gravity, jump (coyote, buffer), state (small/big/fire), stomp detection, shoot, invincibility timer.
- **Signals**: `died`, `power_changed`, `goal_reached` (or communicate via group/autoload).

### 3.4 Enemies

- **Goomba / Koopa**: CharacterBody2D or Area2D; move with velocity or move_and_slide; turn at edges (RayCast2D or edge check).
- **Script**: Patrol, turn on wall/edge, on_body_entered for player (check if stomp vs side), death handling, optional shell state (Koopa).

### 3.5 Blocks

- **StaticBody2D** or **RigidBody2D** (prefer Static for fixed blocks).
- **Script**: On head collision (from above), bump animation, spawn item (instance scene), change to used state.
- **Item spawn**: Preload item scene; add as child or to level; set position; item’s script handles movement and collection.

### 3.6 Collectibles & Power-ups

- **Area2D** (or RigidBody2D for moving mushroom/star); body_entered → add to player (score, coin, power-up), queue_free.
- **Power-up script**: Apply state to player (e.g. call `player.set_power("fire")` or use signal/group).

### 3.7 Projectiles

- **Fireball**: Area2D or CharacterBody2D; move in direction; on collision with enemy (group) or solid, destroy and apply damage or bounce.

### 3.8 Camera

- **Camera2D** as child of player or of level (follow player position). Set limit_left, limit_right (and optionally top/bottom) from level data.

---

## 4. Physics Layers

Define in Project → Physics → 2D:

| Layer | Name | Use |
|-------|------|-----|
| 0 | player | Player body |
| 1 | world | Terrain, blocks, pipes |
| 2 | one_way | One-way platforms |
| 3 | enemies | Enemy bodies |
| 4 | projectiles | Fireballs |
| 5 | collectibles | Coins, power-ups |

**Collision matrix**: Player collides with world, one_way, enemies, collectibles. Enemies with world, one_way, projectiles. Projectiles with world, enemies. Collectibles with player only (or no collision, use area). Adjust as needed for your setup.

---

## 5. Groups

- **player**: Player node.
- **enemy**: All enemy nodes (for fireball and stomp logic).
- **goal**: Goal area.
- **hazard**: Pits, lava (if any); player checks for death.
- **collectible**: Coins, power-ups (optional, for grouping).

---

## 6. Signals & Communication

- **GameManager (autoload)**:
  - `level_started(level_id)`, `level_completed(level_id)`, `game_over()`, `life_lost()`, `score_changed(new_score)`, `coins_changed(new_count)`, `lives_changed(new_lives)`.
- **Player**:
  - `died`, `power_changed(state)`, `collected_coin`, `collected_power_up(type)`.
- **Goal**:
  - `goal_reached` (or level script listens to area body entered).
- **Blocks**:
  - Emit or call GameManager for score; spawn item by instancing.

Prefer signals for loose coupling; use groups or autoload where a single “source of truth” is needed (lives, score, current level).

---

## 7. Configuration & Constants

- **Constants**: Use a script or autoload for tuning (e.g. `GRAVITY`, `JUMP_VELOCITY`, `RUN_SPEED`, `TILE_SIZE`). Or export vars on player/enemies for designer tuning.
- **Level list**: Array or resource listing level paths and display names; level select and “next level” read from this.

---

## 8. Build & Export

- **Export presets**: Windows, macOS, Linux (and optionally Web).
- **Display**: Fixed size or fullscreen; aspect ratio (e.g. 16:9 or 4:3) with black bars or scale to fit.
- **Input**: Keyboard (arrow/WASD, Z/X or Space for jump); optional gamepad (D-pad, A button).

---

## 9. Performance & Best Practices

- **TileMap**: Use for all static terrain and blocks where possible; single draw call per layer.
- **Off-screen**: Disable or pause enemies far off-screen if needed (optional).
- **Object pooling**: Optional for frequent spawns (e.g. coins, particles); not required for initial scope.
- **No heavy logic in _process**: Prefer _physics_process for movement; use timers or state machines for behavior.

This structure and these nodes form the basis for implementing the mechanics and level design described in the other specs.
