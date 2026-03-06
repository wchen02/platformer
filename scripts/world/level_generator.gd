extends RefCounted
class_name LevelGenerator
## Builds a playable level node from LevelGeneratorConfig at runtime.
## Per specs/03-levels-world.md, 04-technical-godot.md; generates terrain, spawn, goal,
## blocks, enemies, coins, and checkpoints.

const BLOCK_SIZE := 96
const GROUND_HEIGHT := 96
const GROUND_CENTER_Y := 960
const SPAWN_Y := 864
const PLATFORM_BLOCK_Y := 768
const GOAL_Y := 780
const ENEMY_GROUND_Y := 891
const SPAWN_X := 192
const GOAL_MARGIN := 200
const MIN_BLOCK_SPACING := 120
const MIN_ENEMY_SPACING := 200
const MIN_COIN_SPACING := 150

# Scene paths (preloaded when building)
const LEVEL_SCRIPT := preload("res://scripts/world/level.gd")
const LEVEL_BG_SCENE := preload("res://scenes/world/level_background.tscn")
const QUESTION_BLOCK_SCENE := preload("res://scenes/blocks/question_block.tscn")
const BRICK_SCENE := preload("res://scenes/blocks/brick.tscn")
const HIDDEN_BLOCK_SCENE := preload("res://scenes/blocks/hidden_block.tscn")
const GOOMBA_SCENE := preload("res://scenes/enemies/goomba.tscn")
const KOOPA_SCENE := preload("res://scenes/enemies/koopa.tscn")
const SPINY_SCENE := preload("res://scenes/enemies/spiny.tscn")
const PIRANHA_SCENE := preload("res://scenes/enemies/piranha_plant.tscn")
const COIN_SCENE := preload("res://scenes/items/coin.tscn")
const CHECKPOINT_SCENE := preload("res://scenes/world/checkpoint.tscn")
const GROUND_TEXTURE := preload("res://assets/art/tiles/ground.png")
const PIPE_TEXTURE := preload("res://assets/art/tiles/pipe.png")
const GOAL_TEXTURE := preload("res://assets/art/tiles/goal_flag.png")

const POWER_UP_ITEMS := ["mushroom", "fire_flower", "1up", "star"]
const COIN_ITEM := "coin"


static func _spacing_can_place(used_x: Array, x: float, spacing: float) -> bool:
	for u in used_x:
		if abs(u - x) < spacing:
			return false
	return true


static func _spacing_reserve(used_x: Array, x: float) -> void:
	used_x.append(x)


## Build a full level Node2D (with level.gd) from config. Caller must add to tree.
## If rng is null, a new one is created using config.seed_value (0 = random).
static func build_level(config: LevelGeneratorConfig, rng: RandomNumberGenerator = null) -> Node2D:
	var r: RandomNumberGenerator = rng if rng else RandomNumberGenerator.new()
	if config.seed_value != 0:
		r.seed = config.seed_value
	else:
		r.randomize()

	var level := Node2D.new()
	level.set_script(LEVEL_SCRIPT)
	level.set("limit_left", 0)
	level.set("limit_right", config.level_width_px)
	level.set("limit_top", 0)
	level.set("limit_bottom", 2160)
	level.set("kill_y", GROUND_CENTER_Y + 300.0)

	var bg := LEVEL_BG_SCENE.instantiate()
	level.add_child(bg)

	var terrain_segments := _build_terrain(level, config, r)
	_build_spawn_and_goal(level, config)
	_build_blocks(level, config, r)
	_build_enemies(level, config, r)
	_build_coins(level, config, r, terrain_segments)
	_build_checkpoints(level, config, r)

	return level


## Returns array of {left, right} for each main terrain segment (so coins can be placed on ground only).
static func _build_terrain(root: Node2D, config: LevelGeneratorConfig, r: RandomNumberGenerator) -> Array:
	var segment_ranges: Array[Dictionary] = []
	var w := config.level_width_px
	var gap_count := config.gap_count if config.gaps_enabled else 0
	var gap_positions: Array[float] = []
	if gap_count > 0:
		var step := w / (gap_count + 1)
		for i in gap_count:
			var gx := step * (i + 1) + r.randf_range(-200, 200)
			gx = clampf(gx, 400, w - 400)
			gap_positions.append(gx)
	gap_positions.sort()

	var segment_start := 0.0
	var gap_idx := 0
	var gap_width := 180.0 + config.difficulty * 120.0

	while segment_start < w:
		var segment_end: float
		if gap_idx < gap_positions.size():
			var gx := gap_positions[gap_idx]
			if segment_start < gx - gap_width / 2:
				segment_end = gx - gap_width / 2
			else:
				segment_start = gx + gap_width / 2
				gap_idx += 1
				continue
		else:
			segment_end = w

		if segment_end - segment_start > 50:
			var seg_width := segment_end - segment_start
			var shape := RectangleShape2D.new()
			shape.size = Vector2(seg_width, GROUND_HEIGHT)
			var body := StaticBody2D.new()
			body.collision_layer = 2
			body.collision_mask = 0
			body.position = Vector2(segment_start + seg_width / 2, GROUND_CENTER_Y)
			var col := CollisionShape2D.new()
			col.shape = shape
			body.add_child(col)
			var vis := Sprite2D.new()
			vis.texture = GROUND_TEXTURE
			vis.centered = true
			vis.scale = Vector2(seg_width / 32.0, 1.0)
			body.add_child(vis)
			root.add_child(body)
			segment_ranges.append({"left": segment_start, "right": segment_end})

		segment_start = segment_end

	# Optional elevated platform(s)
	if config.platforms_enabled and config.difficulty > 0.2:
		var num_platforms := 1 + int(config.difficulty * 2)
		num_platforms = mini(num_platforms, 3)
		for _i in num_platforms:
			var px := SPAWN_X + 400 + r.randi_range(0, maxi(0, w / 2 - 800))
			var plen := 400.0 + r.randf_range(0, 300)
			if px + plen / 2 > w - 600:
				continue
			var shape := RectangleShape2D.new()
			shape.size = Vector2(plen, GROUND_HEIGHT)
			var body := StaticBody2D.new()
			body.collision_layer = 2
			body.collision_mask = 0
			body.position = Vector2(px, PLATFORM_BLOCK_Y - BLOCK_SIZE / 2 + GROUND_HEIGHT / 2)
			var col := CollisionShape2D.new()
			col.shape = shape
			body.add_child(col)
			var vis := Sprite2D.new()
			vis.texture = GROUND_TEXTURE
			vis.centered = true
			vis.scale = Vector2(plen / 32.0, 1.0)
			body.add_child(vis)
			root.add_child(body)

	# Pipes (scale per spec 4.5: sprite scale matches collision size / 32)
	if config.pipes_enabled and config.pipe_count > 0:
		var pipe_x_step := (w - 600) / (config.pipe_count + 1)
		for i in config.pipe_count:
			var px := 400 + pipe_x_step * (i + 1) + r.randf_range(-80, 80)
			px = clampf(px, 400, w - 500)
			var shape := RectangleShape2D.new()
			shape.size = Vector2(96, 192)
			var body := StaticBody2D.new()
			body.collision_layer = 2
			body.collision_mask = 0
			body.position = Vector2(px, GROUND_CENTER_Y - 48)
			var col := CollisionShape2D.new()
			col.shape = shape
			body.add_child(col)
			var vis := Sprite2D.new()
			vis.texture = PIPE_TEXTURE
			vis.centered = true
			vis.scale = Vector2(96.0 / 32.0, 192.0 / 32.0)
			body.add_child(vis)
			root.add_child(body)

	return segment_ranges


static func _build_spawn_and_goal(root: Node2D, config: LevelGeneratorConfig) -> void:
	var spawn := Marker2D.new()
	spawn.name = "Spawn"
	spawn.position = Vector2(SPAWN_X, SPAWN_Y)
	root.add_child(spawn)

	var goal := Area2D.new()
	goal.name = "Goal"
	goal.position = Vector2(config.level_width_px - GOAL_MARGIN, GOAL_Y)
	goal.collision_layer = 0
	goal.collision_mask = 1
	var goal_shape := RectangleShape2D.new()
	goal_shape.size = Vector2(96, 360)
	var goal_col := CollisionShape2D.new()
	goal_col.shape = goal_shape
	goal.add_child(goal_col)
	var goal_vis := Sprite2D.new()
	goal_vis.name = "Visual"
	goal_vis.texture = GOAL_TEXTURE
	goal_vis.centered = true
	goal_vis.scale = Vector2(1, 1.875)
	goal.add_child(goal_vis)
	root.add_child(goal)


static func _pick_power_up(config: LevelGeneratorConfig, r: RandomNumberGenerator) -> String:
	var total := config.power_up_weight_mushroom + config.power_up_weight_fire_flower + config.power_up_weight_1up + config.power_up_weight_star
	if total <= 0:
		return COIN_ITEM
	var t := r.randf() * total
	t -= config.power_up_weight_mushroom
	if t <= 0: return "mushroom"
	t -= config.power_up_weight_fire_flower
	if t <= 0: return "fire_flower"
	t -= config.power_up_weight_1up
	if t <= 0: return "1up"
	return "star"


static func _build_blocks(root: Node2D, config: LevelGeneratorConfig, r: RandomNumberGenerator) -> void:
	var w := config.level_width_px
	var safe_left := SPAWN_X + 300
	var safe_right := w - 400

	var n_question := maxi(0, int(8 + config.question_block_density * 15 + config.difficulty * 5))
	var n_brick := maxi(0, int(4 + config.brick_density * 12 + config.difficulty * 4))
	var n_hidden := maxi(0, int(config.hidden_block_density * 4))

	var used_x: Array = []

	# Question blocks
	for i in n_question:
		var x := safe_left + r.randf_range(0, maxf(0, safe_right - safe_left))
		x = roundf(x / BLOCK_SIZE) * BLOCK_SIZE
		if x < safe_left or x > safe_right or not _spacing_can_place(used_x, x, MIN_BLOCK_SPACING):
			continue
		var use_power_up := r.randf() < config.power_up_ratio
		var item := COIN_ITEM
		if use_power_up:
			item = _pick_power_up(config, r)
		var block := QUESTION_BLOCK_SCENE.instantiate()
		block.position = Vector2(x, SPAWN_Y)
		if block.get("spawn_item") != null:
			block.set("spawn_item", item)
		root.add_child(block)
		_spacing_reserve(used_x, x)

	# Bricks
	for i in n_brick:
		var x := safe_left + r.randf_range(0, maxf(0, safe_right - safe_left))
		x = roundf(x / BLOCK_SIZE) * BLOCK_SIZE
		if not _spacing_can_place(used_x, x, MIN_BLOCK_SPACING):
			continue
		var block := BRICK_SCENE.instantiate()
		block.position = Vector2(x, PLATFORM_BLOCK_Y if r.randf() > 0.5 else SPAWN_Y)
		root.add_child(block)
		_spacing_reserve(used_x, x)

	# Hidden blocks
	for i in n_hidden:
		var x := safe_left + r.randf_range(0, maxf(0, safe_right - safe_left))
		x = roundf(x / BLOCK_SIZE) * BLOCK_SIZE
		if not _spacing_can_place(used_x, x, MIN_BLOCK_SPACING):
			continue
		var item := COIN_ITEM
		if r.randf() < config.power_up_ratio:
			item = _pick_power_up(config, r)
		var block := HIDDEN_BLOCK_SCENE.instantiate()
		block.position = Vector2(x, PLATFORM_BLOCK_Y)
		if block.get("spawn_item") != null:
			block.set("spawn_item", item)
		root.add_child(block)
		_spacing_reserve(used_x, x)


static func _build_enemies(root: Node2D, config: LevelGeneratorConfig, r: RandomNumberGenerator) -> void:
	var w := config.level_width_px
	var total_weight := config.enemy_weight_goomba + config.enemy_weight_koopa + config.enemy_weight_spiny + config.enemy_weight_piranha
	if total_weight <= 0 or config.enemy_density <= 0:
		return

	var count := maxi(0, int(3 + config.enemy_density * (w / 400) + config.difficulty * 5))
	var used_x: Array = []
	var safe_left := SPAWN_X + 350
	var safe_right := w - 350

	for i in count:
		var x := safe_left + r.randf_range(0, maxf(0, safe_right - safe_left))
		if not _spacing_can_place(used_x, x, MIN_ENEMY_SPACING):
			continue
		var roll := r.randf() * total_weight
		var scene: PackedScene
		var enemy_y := ENEMY_GROUND_Y
		if roll < config.enemy_weight_goomba:
			scene = GOOMBA_SCENE
		elif roll < config.enemy_weight_goomba + config.enemy_weight_koopa:
			scene = KOOPA_SCENE
		elif roll < config.enemy_weight_goomba + config.enemy_weight_koopa + config.enemy_weight_spiny:
			scene = SPINY_SCENE
		else:
			scene = PIRANHA_SCENE
			enemy_y = GROUND_CENTER_Y - 96
		var enemy := scene.instantiate()
		enemy.position = Vector2(x, enemy_y)
		root.add_child(enemy)
		_spacing_reserve(used_x, x)


static func _build_coins(root: Node2D, config: LevelGeneratorConfig, r: RandomNumberGenerator, segment_ranges: Array) -> void:
	if config.coin_density <= 0:
		return
	if segment_ranges.is_empty():
		return
	var w := config.level_width_px
	var count := maxi(0, int(2 + config.coin_density * (w / 200)))
	var safe_left := SPAWN_X + 200
	var safe_right := w - 300
	var used_x: Array[float] = []
	var placed := 0
	var max_attempts := count * 8
	for attempt in max_attempts:
		if placed >= count:
			break
		var x := safe_left + r.randf_range(0, maxf(0, safe_right - safe_left))
		var on_ground := false
		for seg in segment_ranges:
			if x >= seg.left and x <= seg.right:
				on_ground = true
				break
		if not on_ground:
			continue
		var ok := true
		for u in used_x:
			if abs(u - x) < MIN_COIN_SPACING:
				ok = false
				break
		if not ok:
			continue
		var coin := COIN_SCENE.instantiate()
		coin.position = Vector2(x, ENEMY_GROUND_Y)
		root.add_child(coin)
		used_x.append(x)
		placed += 1


static func _build_checkpoints(root: Node2D, config: LevelGeneratorConfig, r: RandomNumberGenerator) -> void:
	if not config.checkpoints_enabled or config.checkpoint_count <= 0:
		return
	var w := config.level_width_px
	var step := (w - 600) / (config.checkpoint_count + 1)
	for i in config.checkpoint_count:
		var cx := 400 + step * (i + 1) + r.randf_range(-60, 60)
		cx = clampf(cx, 500, w - 400)
		var cp := CHECKPOINT_SCENE.instantiate()
		cp.position = Vector2(cx, SPAWN_Y)
		root.add_child(cp)
