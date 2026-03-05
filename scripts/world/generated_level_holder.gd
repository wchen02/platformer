extends Node2D
## Holder for procedurally generated levels. In _ready, builds a level from
## LevelGeneratorConfig and adds it as a child so level.gd runs (spawn, goal, HUD, etc.).
## Set config_resource to a saved .tres or leave empty to use default config.

@export var config: LevelGeneratorConfig
const HOLDER_SCENE_PATH := "res://scenes/world/generated_level_holder.tscn"


func _ready() -> void:
	var cfg: LevelGeneratorConfig = config
	if not cfg:
		cfg = _default_config()
	var level: Node2D = LevelGenerator.build_level(cfg)
	add_child(level)
	if GameManager:
		GameManager.set_current_level(HOLDER_SCENE_PATH)


func _default_config() -> LevelGeneratorConfig:
	var c := LevelGeneratorConfig.new()
	c.difficulty = 0.5
	c.level_width_px = 4800
	c.seed_value = 0
	c.enemy_density = 0.5
	c.enemy_weight_goomba = 1.0
	c.enemy_weight_koopa = 0.5
	c.enemy_weight_spiny = 0.25
	c.enemy_weight_piranha = 0.0
	c.brick_density = 0.4
	c.question_block_density = 0.5
	c.hidden_block_density = 0.2
	c.power_up_ratio = 0.3
	c.coin_density = 0.5
	c.gaps_enabled = true
	c.gap_count = 1
	c.platforms_enabled = true
	c.pipes_enabled = true
	c.pipe_count = 2
	c.checkpoints_enabled = true
	c.checkpoint_count = 1
	return c
