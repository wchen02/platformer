extends Node2D
## Game root: loads the first level when it exists (see specs/04-technical-godot.md §3.1).
## Until level_1_1 is created (step 4), this scene runs as an empty Node2D so headless runs succeed.

const FIRST_LEVEL_PATH := "res://scenes/world/level_1_1.tscn"


func _ready() -> void:
	if ResourceLoader.exists(FIRST_LEVEL_PATH):
		get_tree().call_deferred("change_scene_to_file", FIRST_LEVEL_PATH)
