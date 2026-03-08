extends Node2D
## Level root: spawn, goal, and camera bounds. See specs/03-levels-world.md and 04-technical-godot.md §3.2.
## Instances player at Spawn on ready. Step 6 will use limit_left/limit_right when camera is added.

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const HUD_SCENE := preload("res://scenes/ui/hud.tscn")
const PAUSE_MENU_SCENE := preload("res://scenes/ui/pause_menu.tscn")
const LEVEL_COMPLETE_SCENE := preload("res://scenes/ui/level_complete.tscn")

@export var limit_left: int = 0
@export var limit_right: int = 800
@export var limit_top: int = 0
@export var limit_bottom: int = 720
## Y threshold: player below this (higher Y) dies and respawns at Spawn. Per spec 01 §9.
@export var kill_y: float = 400.0

var _pause_menu: CanvasLayer
var _hud: CanvasLayer
var _has_checkpoint: bool = false
var _last_checkpoint_position: Vector2 = Vector2.ZERO
## Rightmost checkpoint x we've passed; progress-based (no collision).
var _max_checkpoint_x: float = -INF
## True when player was below kill_y last frame; avoids re-triggering pit death every frame.
var _was_below_kill_y: bool = false
## True after goal has been triggered once; prevents double level-complete (body_entered can re-fire if body stays in area).
var _goal_triggered: bool = false


func _ready() -> void:
	# Use this level's scene path (works when level is main scene or subworld child)
	var path := scene_file_path if scene_file_path else get_tree().current_scene.scene_file_path
	GameManager.set_current_level(path)
	# Only clear exited-subworld list when this is the overworld (main level). Subworlds have skip_spawn_player;
	# if we clear when entering a subworld, we wipe the record of the other subworld already exited.
	if not get_meta("skip_spawn_player", false):
		GameManager.clear_subworld_already_exited()
	var hud := HUD_SCENE.instantiate()
	_hud = hud
	add_child(hud)
	_pause_menu = PAUSE_MENU_SCENE.instantiate()
	add_child(_pause_menu)
	var spawn := get_node_or_null("Spawn")
	# When used as pipe subworld, warp_pipe reparents the overworld player here; skip creating a new one.
	if spawn and not get_meta("skip_spawn_player", false):
		var player := PLAYER_SCENE.instantiate()
		add_child(player)
		player.global_position = spawn.global_position
		if player.has_signal("died"):
			player.died.connect(_on_player_died)
		if player.has_signal("power_changed") and _hud.has_method("set_power_state"):
			player.power_changed.connect(_hud.set_power_state)
			_hud.set_power_state("small")
		var camera := player.get_node_or_null("Camera2D")
		if camera:
			camera.limit_left = limit_left
			camera.limit_right = limit_right
			camera.limit_top = limit_top
			camera.limit_bottom = limit_bottom
	var goal := get_node_or_null("Goal")
	if goal and goal is Area2D:
		goal.body_entered.connect(_on_goal_body_entered)
	# Cloud world: ensure no hills are visible (this level's background or cached overworld)
	if "cloud" in path:
		_hide_hills_in_background()
	var bgm := "overworld"
	if "underground" in path:
		bgm = "underground"
	elif "cloud" in path:
		bgm = "cloud"
	AudioManager.play_bgm(bgm)


func _hide_hills_in_background() -> void:
	# Hide any Hills/HillsLayer in this level's background (and in root scene when we're a subworld child)
	var bg := get_node_or_null("LevelBackground")
	if bg:
		_hide_hills_under(bg)
	var root := get_tree().current_scene
	if root and root != self:
		_hide_hills_under(root)


func _hide_hills_under(node: Node) -> void:
	if node.name == "Hills" or node.name == "HillsLayer":
		node.visible = false
	for child in node.get_children():
		_hide_hills_under(child)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not get_tree().paused:
		if _pause_menu and not _pause_menu.visible:
			_pause_menu.visible = true
			get_tree().paused = true
			if AudioManager:
				AudioManager.set_bgm_ducked(true)
			get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	var player := _get_player()
	var spawn := get_node_or_null("Spawn")
	var below_kill_y := player != null and spawn != null and player.global_position.y > kill_y
	if below_kill_y and not _was_below_kill_y:
		_was_below_kill_y = true
		_handle_player_death()
	if not below_kill_y:
		_was_below_kill_y = false
	_update_checkpoint_from_progress(player)


## Player that belongs to this level (direct child added in _ready). Use this so subworld and overworld each check only their own player (get_first_node_in_group would return the overworld player first and trigger false pit death in subworld).
func _get_player() -> Node2D:
	return get_node_or_null("Player") as Node2D


## Single place for death: play SFX once, subtract life, respawn (pit or enemy). Quality gate: no double death SFX.
func _handle_player_death() -> void:
	AudioManager.play_sfx("death")
	if not GameManager.subtract_life():
		return
	_respawn_player()


func _on_player_died() -> void:
	_handle_player_death()


## Progress-based: when player's x passes a checkpoint's x, set respawn (invisible, full-height logic).
func _update_checkpoint_from_progress(player: Node2D) -> void:
	if not player or not player.is_in_group("player"):
		return
	var player_x: float = player.global_position.x
	var best_x: float = _max_checkpoint_x
	var best_pos: Vector2 = _last_checkpoint_position
	for node in get_tree().get_nodes_in_group("checkpoint"):
		if not (node is Node2D):
			continue
		var cp: Node2D = node as Node2D
		var cp_x: float = cp.global_position.x
		if cp_x <= player_x and cp_x > best_x:
			best_x = cp_x
			best_pos = cp.global_position
	if best_x > _max_checkpoint_x:
		_max_checkpoint_x = best_x
		_has_checkpoint = true
		_last_checkpoint_position = best_pos
		AudioManager.play_sfx("checkpoint")


func _respawn_player() -> void:
	var player := _get_player()
	var spawn := get_node_or_null("Spawn")
	if not player or not spawn:
		return
	if _has_checkpoint:
		player.global_position = _last_checkpoint_position
	else:
		player.global_position = spawn.global_position
	if player is CharacterBody2D:
		player.velocity = Vector2.ZERO
	if player.has_method("reset_to_small"):
		player.reset_to_small()
	if player.has_method("start_invincibility"):
		player.start_invincibility()


func _on_goal_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or _goal_triggered:
		return
	_goal_triggered = true
	AudioManager.play_sfx("goal")
	var current_path := get_tree().current_scene.scene_file_path
	GameManager.on_level_completed(current_path)
	var next_path := GameManager.get_next_level_path(current_path)
	var screen := LEVEL_COMPLETE_SCENE.instantiate()
	var name_part := current_path.get_file().get_basename()
	screen.world_name = (name_part.substr(6).replace("_", "-") if name_part.begins_with("level_") else name_part)
	screen.next_path = next_path
	screen.current_path = current_path
	add_child(screen)
	get_tree().paused = true
