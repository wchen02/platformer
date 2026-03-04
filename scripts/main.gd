extends Node2D
## Game root: loads title screen, or first level if no title (specs/04-technical-godot.md §3.1, 05-ui-audio §2.1).

const TITLE_SCREEN_PATH := "res://scenes/ui/title_screen.tscn"
const FIRST_LEVEL_PATH := "res://scenes/world/level_1_1.tscn"


func _ready() -> void:
	if ResourceLoader.exists(TITLE_SCREEN_PATH):
		get_tree().call_deferred("change_scene_to_file", TITLE_SCREEN_PATH)
	elif ResourceLoader.exists(FIRST_LEVEL_PATH):
		get_tree().call_deferred("change_scene_to_file", FIRST_LEVEL_PATH)
