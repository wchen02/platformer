extends Node2D
## Level root: spawn, goal, and camera bounds. See specs/03-levels-world.md and 04-technical-godot.md §3.2.
## Instances player at Spawn on ready. Step 6 will use limit_left/limit_right when camera is added.

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")

@export var limit_left: int = 0
@export var limit_right: int = 800
@export var limit_top: int = 0
@export var limit_bottom: int = 360


func _ready() -> void:
	var spawn := get_node_or_null("Spawn")
	if spawn:
		var player := PLAYER_SCENE.instantiate()
		add_child(player)
		player.global_position = spawn.global_position
		var camera := player.get_node_or_null("Camera2D")
		if camera:
			camera.limit_left = limit_left
			camera.limit_right = limit_right
			camera.limit_top = limit_top
			camera.limit_bottom = limit_bottom
	var goal := get_node_or_null("Goal")
	if goal and goal is Area2D:
		goal.body_entered.connect(_on_goal_body_entered)


func _on_goal_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		# Level complete: restart level (step 9 will add GameManager/next level)
		get_tree().reload_current_scene()
