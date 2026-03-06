extends StaticBody2D
## Question block: first hit spawns coin or mushroom (export), then becomes used. Per specs/01 §4.1, 02 §3.

@export var spawn_item: String = "coin"  # "coin", "mushroom", "fire_flower", "star", or "1up"

@onready var visual: CanvasItem = $Visual

var _used: bool = false

func _ready() -> void:
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim:
		anim.sprite_frames = PlaceholderAnimations.build_question_block_frames()
		if anim.sprite_frames.get_animation_names().size() > 0:
			anim.play(&"normal")

const USED_COLOR := Color(0.45, 0.35, 0.25, 1)
const BUMP_SCORE := 50  # Spec 02: ? block hit gives 50
const COIN_SCORE := 200
const MUSHROOM_SCENE := preload("res://scenes/items/mushroom.tscn")
const FIRE_FLOWER_SCENE := preload("res://scenes/items/fire_flower.tscn")
const STAR_SCENE := preload("res://scenes/items/star.tscn")
const ONE_UP_SCENE := preload("res://scenes/items/one_up.tscn")


func head_bump() -> void:
	if _used:
		return
	_used = true
	GameManager.add_score(BUMP_SCORE)
	var anim := visual as AnimatedSprite2D
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation(&"hit"):
		anim.play(&"hit")
		if anim.animation_finished.is_connected(_on_question_hit_finished):
			anim.animation_finished.disconnect(_on_question_hit_finished)
		anim.animation_finished.connect(_on_question_hit_finished)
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
	if visual and not anim:
		visual.modulate = USED_COLOR


func _on_question_hit_finished() -> void:
	var anim := visual as AnimatedSprite2D
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation(&"used"):
		if anim.animation_finished.is_connected(_on_question_hit_finished):
			anim.animation_finished.disconnect(_on_question_hit_finished)
		anim.play(&"used")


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
