extends StaticBody2D
## Question block: first hit spawns coin or mushroom (export), then becomes used. Per specs/01 §4.1, 02 §3.

@export var spawn_item: String = "coin"  # "coin" or "mushroom"

@onready var visual: Polygon2D = $Visual

var _used: bool = false

const USED_COLOR := Color(0.45, 0.35, 0.25, 1)
const COIN_SCORE := 200
const MUSHROOM_SCENE := preload("res://scenes/items/mushroom.tscn")


func head_bump() -> void:
	if _used:
		return
	_used = true
	if spawn_item == "mushroom":
		_spawn_mushroom()
	else:
		AudioManager.play_sfx("coin")
		GameManager.add_coin()
		GameManager.add_score(COIN_SCORE)
	if visual:
		visual.color = USED_COLOR


func _spawn_mushroom() -> void:
	var level := get_tree().current_scene
	if not level:
		return
	var mushroom := MUSHROOM_SCENE.instantiate()
	level.add_child(mushroom)
	mushroom.global_position = global_position + Vector2(0, -32)
	# Optionally set initial direction toward player (spec: "e.g. toward player initially")
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and mushroom.get("_direction") != null:
		mushroom.set("_direction", 1.0 if player.global_position.x > global_position.x else -1.0)
