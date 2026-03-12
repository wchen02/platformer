# GDScript Style Guide

Coding conventions for GDScript in this project. Follows [Godot's official GDScript style guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html) with project-specific additions.

## File Organization

### Script Structure

Order sections within a script as follows:

```gdscript
extends CharacterBody2D

# 1. Signals
signal died
signal power_changed(state: String)

# 2. Constants
const RUN_SPEED := 600.0
const JUMP_VELOCITY := -900.0

# 3. Exported variables (inspector-tunable)
@export var patrol_speed: float = 100.0
@export var item_type: String = "coin"

# 4. Public variables
var is_alive: bool = true

# 5. Private variables (prefixed with _)
var _current_state: String = "small"
var _invincibility_timer: float = 0.0

# 6. @onready variables
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

# 7. Lifecycle methods
func _ready() -> void:
    pass

func _physics_process(delta: float) -> void:
    pass

# 8. Public methods
func take_damage() -> void:
    pass

# 9. Private methods
func _handle_movement(delta: float) -> void:
    pass
```

### Spec References

When implementing a spec section, add a brief comment at the top of the script:

```gdscript
extends Node
## GameManager autoload: lives, score, coins; level flow and game over.
## Per specs/04-technical-godot.md §6 and specs/05-ui-audio.md §2.5, §6 Persistence.
```

## Naming Conventions

### Files

| Type | Convention | Example |
|------|-----------|---------|
| Scripts | `snake_case.gd` | `piranha_plant.gd` |
| Scenes | `snake_case.tscn` | `question_block.tscn` |
| Resources | `snake_case.tres` | `player_frames.tres` |
| Art assets | `snake_case.png` | `ground_underground.png` |
| Audio | `snake_case.ogg`/`.wav` | `jump.ogg` |

### Code

| Element | Convention | Example |
|---------|-----------|---------|
| Variables | `snake_case` | `patrol_speed` |
| Private variables | `_snake_case` | `_current_state` |
| Constants | `UPPER_SNAKE_CASE` | `DEFAULT_LIVES` |
| Functions | `snake_case` | `subtract_life()` |
| Private functions | `_snake_case` | `_handle_movement()` |
| Signals | `snake_case` | `level_completed` |
| Enums | `PascalCase` | `PowerState` |
| Enum values | `UPPER_SNAKE_CASE` | `PowerState.FIRE` |
| Classes | `PascalCase` | `LevelGenerator` |
| Nodes (in editor) | `PascalCase` | `AnimatedSprite2D` |
| Groups | `snake_case` | `enemy`, `player` |

### Scene ↔ Script Pairing

Scenes and their scripts live in parallel folder structures:

```
scenes/enemies/goomba.tscn  →  scripts/enemies/goomba.gd
scenes/ui/hud.tscn          →  scripts/ui/hud.gd
```

Always keep this symmetry. Do not put scripts in the scenes folder or vice versa.

## Type Hints

Always use type hints for function parameters, return types, and variable declarations where the type isn't obvious:

```gdscript
# Good
func add_score(value: int) -> void:
    score += value

func get_next_level_path(current_path: String) -> String:
    return ""

var lives: int = 3
var is_alive: bool = true
const LEVEL_LIST: Array[String] = ["res://scenes/world/level_1_1.tscn"]

# Acceptable (type is obvious from literal)
var speed := 600.0
var name := "Mario"

# Avoid (no type information)
func add_score(value):
    score += value

var lives = 3
```

## Signals

### Declaration

Use typed signal parameters:

```gdscript
signal score_changed(new_score: int)
signal level_completed(level_id: String)
signal power_changed(state: String)
```

### Connection

Prefer `signal.connect()` over the editor's signal dialog for logic that belongs in code:

```gdscript
func _ready() -> void:
    GameManager.score_changed.connect(_on_score_changed)

func _on_score_changed(new_score: int) -> void:
    score_label.text = str(new_score)
```

### Emission

```gdscript
level_completed.emit(level_id)
```

## Physics

### Use `_physics_process` for Movement

All movement, velocity changes, and collision checks go in `_physics_process()`, not `_process()`:

```gdscript
func _physics_process(delta: float) -> void:
    velocity.y += GRAVITY * delta
    velocity.x = direction * RUN_SPEED
    move_and_slide()
```

### Layer and Mask Setup

Set collision layers and masks in the scene editor, not in code (unless dynamically changed). Reference the layer table:

| Layer | Name |
|-------|------|
| 0 | player |
| 1 | world |
| 2 | one_way |
| 3 | enemies |
| 4 | projectiles |
| 5 | collectibles |

## Common Patterns

### Accessing Autoloads

Autoloads are global; access directly by name:

```gdscript
GameManager.add_score(100)
AudioManager.play_sfx("coin")
```

### Group Checks

Use groups for type detection in collisions:

```gdscript
func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("enemy"):
        take_damage()
    elif body.is_in_group("player"):
        collect()
```

### Deferred Scene Changes

Always use `call_deferred` for scene transitions to avoid mid-frame issues:

```gdscript
get_tree().call_deferred("change_scene_to_file", "res://scenes/ui/game_over.tscn")
```

### Export Variables for Designer Tuning

Use `@export` for values that level designers or playtesters should be able to tweak in the editor:

```gdscript
@export var patrol_speed: float = 100.0
@export var item_type: String = "coin"
@export var move_vertical: bool = false
```

### Preloading Scenes

Preload scenes you'll instance frequently:

```gdscript
const FireballScene := preload("res://scenes/projectiles/fireball.tscn")

func shoot() -> void:
    var fireball := FireballScene.instantiate()
    fireball.global_position = global_position
    get_tree().current_scene.add_child(fireball)
```

## Error Handling

### Null Checks

Check for null when accessing nodes that might not exist (especially in headless mode):

```gdscript
var sprite := get_node_or_null("AnimatedSprite2D")
if sprite:
    sprite.play("idle")
```

### Audio Graceful Degradation

AudioManager handles missing files gracefully (fallback beep). Don't wrap `play_sfx()` calls in file-existence checks.

### Headless Awareness

For code that only makes sense with a display:

```gdscript
if OS.has_environment("GODOT_HEADLESS"):
    return
```

## Comments

### When to Comment

- Non-obvious business logic or game design decisions
- Spec references (which section a behavior implements)
- Workarounds with an explanation of why
- Complex math (physics formulas, procedural generation)

### When Not to Comment

- Obvious code (`# Increment score` before `score += 1`)
- Narrating what the code does step by step
- Commented-out code (remove it; use version control)

### Format

```gdscript
## Doc comment for the class or function (shows in Godot docs)
## Per specs/02-characters-enemies.md §2.2.
func head_bump(bumper_is_big: bool) -> void:
    # Crack on first small hit; break when bumper is big
    if bumper_is_big:
        _break_brick()
    else:
        _crack_brick()
```

## Scene File Conventions

### Node Naming

Use PascalCase for node names in the editor:

```
Level
├── LevelBackground
├── Spawn
├── Goal
├── Player
├── Enemies
│   ├── Goomba
│   ├── Goomba2
│   └── Koopa
└── HUD
```

### Instance Naming

When instancing scenes multiple times, use the default name with a numeric suffix (Godot does this automatically):

```
Goomba, Goomba2, Goomba3
```

Or use descriptive names if placement matters:

```
PiranhaPlant_Pipe1, PiranhaPlant_Pipe2
```

### Resource Paths

Always use `res://` for project resources and `user://` for save data:

```gdscript
# Good
const SAVE_PATH := "user://save.cfg"
preload("res://scenes/enemies/goomba.tscn")

# Bad (will break on export)
preload("scenes/enemies/goomba.tscn")
```
