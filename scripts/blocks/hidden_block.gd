extends StaticBody2D
## Hidden block: invisible until first bump, then behaves like a ? block (spawn item). Per specs/03-levels-world.md §3.2, §4.3.

@export var spawn_item: String = "coin"  # "coin", "mushroom", "fire_flower", "star", or "1up"

@onready var visual: Sprite2D = $Visual

var _used: bool = false
var _revealed: bool = false

const USED_COLOR := Color(0.45, 0.35, 0.25, 1)
const BUMP_SCORE := 50  # Same as ? block: first hit gives 50 (spec 02)
const COIN_SCORE := 200
const MUSHROOM_SCENE := preload("res://scenes/items/mushroom.tscn")
const FIRE_FLOWER_SCENE := preload("res://scenes/items/fire_flower.tscn")
const STAR_SCENE := preload("res://scenes/items/star.tscn")
const ONE_UP_SCENE := preload("res://scenes/items/one_up.tscn")


func _ready() -> void:
	add_to_group("block")
	if visual:
		visual.modulate = Color(1, 1, 1, 0)


func head_bump() -> void:
	if not _revealed:
		_revealed = true
		if visual:
			visual.modulate = Color.WHITE
	if _used:
		return
	_used = true
	GameManager.add_score(BUMP_SCORE)
	if spawn_item == "mushroom":
		_spawn_mushroom()
	elif spawn_item == "fire_flower":
		_spawn_fire_flower()
	elif spawn_item == "star":
		_spawn_star()
	elif spawn_item == "1up":
		_spawn_one_up()
	else:
		AudioManager.play_sfx("coin")
		GameManager.add_coin()
		GameManager.add_score(COIN_SCORE)
	if visual:
		visual.modulate = USED_COLOR


func _spawn_mushroom() -> void:
	var level := get_tree().current_scene
	if not level:
		return
	var mushroom := MUSHROOM_SCENE.instantiate()
	level.add_child(mushroom)
	mushroom.global_position = global_position + Vector2(0, -32)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and mushroom.get("_direction") != null:
		mushroom.set("_direction", 1.0 if player.global_position.x > global_position.x else -1.0)


func _spawn_fire_flower() -> void:
	var level := get_tree().current_scene
	if not level:
		return
	var flower := FIRE_FLOWER_SCENE.instantiate()
	level.add_child(flower)
	flower.global_position = global_position + Vector2(0, -32)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and flower.get("_direction") != null:
		flower.set("_direction", 1.0 if player.global_position.x > global_position.x else -1.0)


func _spawn_star() -> void:
	var level := get_tree().current_scene
	if not level:
		return
	var star := STAR_SCENE.instantiate()
	level.add_child(star)
	star.global_position = global_position + Vector2(0, -32)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and star.get("_direction") != null:
		star.set("_direction", 1.0 if player.global_position.x > global_position.x else -1.0)


func _spawn_one_up() -> void:
	var level := get_tree().current_scene
	if not level:
		return
	var one_up := ONE_UP_SCENE.instantiate()
	level.add_child(one_up)
	one_up.global_position = global_position + Vector2(0, -32)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and one_up.get("_direction") != null:
		one_up.set("_direction", 1.0 if player.global_position.x > global_position.x else -1.0)
