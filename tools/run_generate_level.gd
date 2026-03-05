extends Node
## Run by tools/run_generate_level.tscn so the project (and autoloads) is loaded.
## Then runs level generation and saves .tscn. Use:
##   godot --path . --headless res://tools/run_generate_level.tscn
## With optional env: GEN_LEVEL_SEED, GEN_LEVEL_DIFFICULTY, GEN_LEVEL_WIDTH, GEN_LEVEL_OUTPUT.


func _ready() -> void:
	call_deferred("_run_and_quit")


func _run_and_quit() -> void:
	var config := _config_from_env()
	var level: Node2D = LevelGenerator.build_level(config)
	# Pack() only includes nodes that have owner set (Godot 4). Root cannot own itself.
	for child in level.get_children():
		_set_owner_recursive(child, level)
	var packed := PackedScene.new()
	var err := packed.pack(level)
	if err != OK:
		push_error("Level generation: pack failed: " + error_string(err))
		get_tree().quit(1)
		return
	var out_path: String = _output_path_from_env(config.seed_value)
	err = ResourceSaver.save(packed, out_path)
	if err != OK:
		push_error("Level generation: save failed to %s: %s" % [out_path, error_string(err)])
		get_tree().quit(1)
		return
	print("Level saved: ", out_path)
	level.free()
	get_tree().quit(0)


func _config_from_env() -> LevelGeneratorConfig:
	var c := LevelGeneratorConfig.new()
	var seed_str := OS.get_environment("GEN_LEVEL_SEED")
	if seed_str.is_valid_int():
		c.seed_value = seed_str.to_int()
	var diff_str := OS.get_environment("GEN_LEVEL_DIFFICULTY")
	if diff_str.is_valid_float():
		c.difficulty = clampf(diff_str.to_float(), 0.0, 1.0)
	var width_str := OS.get_environment("GEN_LEVEL_WIDTH")
	if width_str.is_valid_int():
		c.level_width_px = clampi(width_str.to_int(), 2400, 12000)
	return c


func _set_owner_recursive(node: Node, root: Node) -> void:
	node.owner = root
	for child in node.get_children():
		_set_owner_recursive(child, root)


func _output_path_from_env(used_seed: int) -> String:
	var custom := OS.get_environment("GEN_LEVEL_OUTPUT")
	if custom.length() > 0:
		if not custom.begins_with("res://"):
			custom = "res://" + custom
		if not custom.ends_with(".tscn"):
			custom += ".tscn"
		return custom
	if used_seed != 0:
		return "res://scenes/world/generated_level_%d.tscn" % used_seed
	return "res://scenes/world/generated_level.tscn"
