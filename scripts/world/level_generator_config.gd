extends Resource
class_name LevelGeneratorConfig
## Configuration for procedural level generation. Tune difficulty and density of
## enemies, blocks, power-ups, and coins. Per specs/03-levels-world.md and 02-characters-enemies.md.

## 0 = easiest, 1 = hardest. Scales densities and variety.
@export_range(0.0, 1.0) var difficulty: float = 0.5

## Level width in pixels (camera limit_right). Min ~2400 for playable level.
@export_range(2400, 12000) var level_width_px: int = 4800

## Random seed for reproducible generation. 0 = randomize each time.
@export var seed_value: int = 0

# --- Enemies ---
## Overall enemy count scale (0 = none, 1 = many). Actual count depends on level width.
@export_range(0.0, 1.0) var enemy_density: float = 0.5
## Relative weight for Goomba (walking). 0 = disabled.
@export_range(0.0, 1.0) var enemy_weight_goomba: float = 1.0
## Relative weight for Koopa (shell). 0 = disabled.
@export_range(0.0, 1.0) var enemy_weight_koopa: float = 0.5
## Relative weight for Spiny (stomp-proof). 0 = disabled.
@export_range(0.0, 1.0) var enemy_weight_spiny: float = 0.25
## Relative weight for Piranha Plant (pipe enemy). 0 = disabled. Requires pipes in level.
@export_range(0.0, 1.0) var enemy_weight_piranha: float = 0.0

# --- Blocks ---
## Brick count scale (0 = none, 1 = many).
@export_range(0.0, 1.0) var brick_density: float = 0.4
## Question block count scale (0 = none, 1 = many).
@export_range(0.0, 1.0) var question_block_density: float = 0.5
## Hidden block count scale (0 = none, 1 = a few).
@export_range(0.0, 1.0) var hidden_block_density: float = 0.2

# --- Power-ups (in ? and hidden blocks) ---
## Chance that a ?/hidden block contains a power-up instead of coin (0 = all coins, 1 = more mushrooms/flowers).
@export_range(0.0, 1.0) var power_up_ratio: float = 0.3
## Among power-up blocks: weight for mushroom.
@export_range(0.0, 1.0) var power_up_weight_mushroom: float = 1.0
## Among power-up blocks: weight for fire flower.
@export_range(0.0, 1.0) var power_up_weight_fire_flower: float = 0.5
## Among power-up blocks: weight for 1-up.
@export_range(0.0, 1.0) var power_up_weight_1up: float = 0.2
## Among power-up blocks: weight for star.
@export_range(0.0, 1.0) var power_up_weight_star: float = 0.2

# --- Collectibles ---
## Coin count scale (0 = none, 1 = many).
@export_range(0.0, 1.0) var coin_density: float = 0.5

# --- Terrain ---
## Whether to add gaps in ground (pit sections).
@export var gaps_enabled: bool = true
## Number of gaps (0–4). More = harder.
@export_range(0, 4) var gap_count: int = 1
## Whether to add elevated platforms above ground.
@export var platforms_enabled: bool = true
## Whether to add pipes (for looks / Piranha placement).
@export var pipes_enabled: bool = true
## Approx number of pipes (0–6).
@export_range(0, 6) var pipe_count: int = 2

# --- Checkpoints ---
## Place checkpoints along the level (for long levels).
@export var checkpoints_enabled: bool = true
## Number of checkpoints (0–3).
@export_range(0, 3) var checkpoint_count: int = 1


func _init() -> void:
	resource_name = "LevelGeneratorConfig"
