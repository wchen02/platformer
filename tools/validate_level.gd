extends Node
## Run by tools/run_validate_level.tscn to validate a level scene against Super Mario map rules.
## Usage: godot --path . --headless res://tools/run_validate_level.tscn
## Set GEN_LEVEL_VALIDATE to the level path (e.g. res://scenes/world/generated_level_7.tscn).


func _ready() -> void:
	call_deferred("_run_and_quit")


func _run_and_quit() -> void:
	var path := OS.get_environment("GEN_LEVEL_VALIDATE")
	if path.is_empty():
		path = _first_arg_level_path()
	if path.is_empty():
		push_error("Set GEN_LEVEL_VALIDATE to the level scene path (e.g. res://scenes/world/generated_level_7.tscn), or pass path as first argument.")
		_print_usage()
		get_tree().quit(1)
		return
	if not path.begins_with("res://"):
		path = "res://" + path
	if not path.ends_with(".tscn"):
		path += ".tscn"

	var res = ResourceLoader.load(path)
	if res == null:
		push_error("Failed to load level: %s" % path)
		get_tree().quit(1)
		return
	if not res is PackedScene:
		push_error("Not a scene: %s" % path)
		get_tree().quit(1)
		return

	var level: Node2D = (res as PackedScene).instantiate()
	var validator := LevelValidator.new()
	var valid := validator.validate(level)
	level.free()

	var report := validator.get_report()
	if report.is_empty():
		report = "OK"
	print(report)
	get_tree().quit(0 if valid else 1)


func _first_arg_level_path() -> String:
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.ends_with(".tscn") and not a.contains("run_validate_level"):
			return a
	return ""


func _print_usage() -> void:
	print("Usage: GEN_LEVEL_VALIDATE=res://scenes/world/generated_level_7.tscn ./tools/validate_level.sh")
	print("   or: ./tools/validate_level.sh res://scenes/world/generated_level_7.tscn")
