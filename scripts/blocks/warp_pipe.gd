extends Node2D
## Warp pipe: enter (crouch on entrance) to go to sub-world; exit pipe returns to overworld.
## Per specs/01-mechanics-physics.md §5 and specs/03-levels-world.md (warp pipes).

## Scene path of the sub-world to load when player enters (e.g. res://scenes/world/level_1_1_underground.tscn).
@export var target_scene_path: String = ""
## If true, this pipe is the exit in a sub-world; overlapping returns to GameManager.get_return_path().
@export var is_exit_pipe: bool = false
## Optional: overworld pipe (or node) where the player emerges when exiting the subworld. If empty, player emerges from this pipe.
@export var overworld_exit_pipe: NodePath = NodePath("")

var _bodies_in_entrance: int = 0
var _warp_cooldown: float = 0.0

@onready var _entrance: Area2D = $Entrance


func _ready() -> void:
	if _entrance:
		_entrance.body_entered.connect(_on_entrance_body_entered)
		_entrance.body_exited.connect(_on_entrance_body_exited)


func _process(delta: float) -> void:
	if _warp_cooldown > 0:
		_warp_cooldown -= delta
		return
	# Only the pipe that can enter a subworld ticks and enforces the cooldown / one-time block (avoid double-tick from multiple pipes).
	if not is_exit_pipe and not target_scene_path.is_empty():
		GameManager.tick_subworld_exit_cooldown(delta)
		if GameManager.get_subworld_exit_cooldown_remaining() > 0:
			return
		if GameManager.get_has_exited_subworld(target_scene_path):
			return
	if _bodies_in_entrance <= 0:
		return

	var tree := get_tree()
	var player := tree.get_first_node_in_group("player") as Node2D
	if not player or not _entrance.has_overlapping_bodies():
		return
	var overlapping := _entrance.get_overlapping_bodies()
	var player_in := false
	for body in overlapping:
		if body.is_in_group("player"):
			player_in = true
			break
	if not player_in:
		return

	if is_exit_pipe:
		# Exit pipe: require crouch (same as entrance) to leave subworld.
		if not player.has_method("is_crouching") or not player.is_crouching():
			return
		_do_exit()
		return
	# Pipes with no target (e.g. overworld exit pipe) cannot be entered.
	if target_scene_path.is_empty():
		return

	# Enter pipe: need crouch
	if not player.has_method("is_crouching") or not player.is_crouching():
		return
	_do_enter()


func _do_enter() -> void:
	if target_scene_path.is_empty() or not ResourceLoader.exists(target_scene_path):
		return
	# Block re-entry for a short time after returning from the subworld (safety check in case _process order missed it).
	if GameManager.get_subworld_exit_cooldown_remaining() > 0:
		return
	# Block re-entry only to this subworld; the other subworld (e.g. cloud vs underground) stays enterable.
	if GameManager.get_has_exited_subworld(target_scene_path):
		return
	var root: Node = get_tree().current_scene
	GameManager.set_return_path(root.scene_file_path)
	# Store position where player emerges on return: another pipe if overworld_exit_pipe is set, else this pipe.
	var emerge_node: Node2D = null
	if overworld_exit_pipe != NodePath(""):
		emerge_node = root.get_node_or_null(overworld_exit_pipe) as Node2D
	if emerge_node:
		var exit_entrance: Node2D = emerge_node.get_node_or_null("Entrance") as Node2D
		if exit_entrance:
			GameManager.set_return_entrance_position(exit_entrance.global_position + Vector2(24, 16))
		else:
			GameManager.set_return_entrance_position(emerge_node.global_position + Vector2(48, 16))
	else:
		var entrance: Node2D = get_node_or_null("Entrance") as Node2D
		if entrance:
			GameManager.set_return_entrance_position(entrance.global_position + Vector2(24, 16))
	var packed: PackedScene = load(target_scene_path) as PackedScene
	if not packed:
		return
	var sub_instance: Node = packed.instantiate()
	sub_instance.set_meta("skip_spawn_player", true)
	root.add_child(sub_instance)
	GameManager.set_subworld_node(sub_instance)
	GameManager.set_current_level(target_scene_path)
	# Save overworld children visibility and process_mode so we can restore on exit (e.g. PauseMenu stays hidden and keeps PROCESS_MODE_WHEN_PAUSED).
	var visibility_saved: Dictionary = {}
	var process_mode_saved: Dictionary = {}
	for child in root.get_children():
		if child != sub_instance:
			visibility_saved[child.get_instance_id()] = child.visible
			process_mode_saved[child.get_instance_id()] = child.process_mode
	GameManager.set_overworld_visibility_saved(visibility_saved)
	GameManager.set_overworld_process_mode_saved(process_mode_saved)
	# Hide overworld content so only the subworld is visible; state is preserved.
	for child in root.get_children():
		if child != sub_instance:
			child.visible = false
			child.process_mode = Node.PROCESS_MODE_DISABLED
	# Reparent overworld player into subworld so power state (big/fire) is preserved; subworld did not spawn a new player (skip_spawn_player).
	var ow_player: Node2D = root.get_node_or_null("Player") as Node2D
	var sub_spawn: Node2D = sub_instance.get_node_or_null("Spawn") as Node2D
	if ow_player and sub_spawn:
		var root_died := Callable(root, "_on_player_died")
		if ow_player.died.is_connected(root_died):
			ow_player.died.disconnect(root_died)
		root.remove_child(ow_player)
		sub_instance.add_child(ow_player)
		ow_player.visible = true
		ow_player.process_mode = Node.PROCESS_MODE_INHERIT
		ow_player.global_position = sub_spawn.global_position
		ow_player.died.connect(Callable(sub_instance, "_on_player_died"))
		var sub_hud = sub_instance.get_node_or_null("HUD")
		if ow_player.has_signal("power_changed") and sub_hud and sub_hud.has_method("set_power_state"):
			ow_player.power_changed.connect(sub_hud.set_power_state)
			if ow_player.has_method("get_power_state"):
				sub_hud.set_power_state(ow_player.get_power_state())
		var cam: Camera2D = ow_player.get_node_or_null("Camera2D") as Camera2D
		if cam and sub_instance.get("limit_left") != null:
			cam.limit_left = sub_instance.limit_left
			cam.limit_right = sub_instance.limit_right
			cam.limit_top = sub_instance.limit_top
			cam.limit_bottom = sub_instance.limit_bottom
		if cam:
			cam.make_current()
	_warp_cooldown = 1.0


func _do_exit() -> void:
	var sub: Node = GameManager.get_subworld_node()
	if not sub or not is_instance_valid(sub):
		# Fallback: no subworld ref (e.g. loaded directly in subworld), do scene change
		var return_path := GameManager.get_return_path()
		if not return_path.is_empty() and ResourceLoader.exists(return_path):
			GameManager.clear_return_path()
			_warp_cooldown = 1.0
			get_tree().change_scene_to_file(return_path)
		return
	var root: Node = sub.get_parent()
	# Reparent player back to overworld before removing sub (player was moved into sub on enter).
	var ow_player: Node2D = sub.get_node_or_null("Player") as Node2D
	if ow_player:
		var sub_died := Callable(sub, "_on_player_died")
		if ow_player.died.is_connected(sub_died):
			ow_player.died.disconnect(sub_died)
		sub.remove_child(ow_player)
		root.add_child(ow_player)
		ow_player.died.connect(Callable(root, "_on_player_died"))
		# Place player at the overworld exit warp pipe so they emerge from that pipe (not spawn or entrance).
		var exit_pos: Vector2 = GameManager.get_return_entrance_position()
		if exit_pos == Vector2.ZERO:
			exit_pos = _get_overworld_exit_pipe_position(root)
		if exit_pos != Vector2.ZERO:
			# So big/fire player (taller collision) doesn't drop: put feet on pipe top, not center of entrance.
			var pipe_top_y: float = exit_pos.y - 16.0  # stored pos used entrance center (48x32): center y = top + 16
			var collision_h: float = 16.0
			var shape_node: CollisionShape2D = ow_player.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if shape_node and shape_node.shape is RectangleShape2D:
				collision_h = (shape_node.shape as RectangleShape2D).size.y
			ow_player.global_position = Vector2(exit_pos.x, pipe_top_y - (collision_h / 2.0))
		GameManager.clear_return_entrance_position()
		var ow_cam: Camera2D = ow_player.get_node_or_null("Camera2D") as Camera2D
		if ow_cam and root.get("limit_left") != null:
			ow_cam.limit_left = root.limit_left
			ow_cam.limit_right = root.limit_right
			ow_cam.limit_top = root.limit_top
			ow_cam.limit_bottom = root.limit_bottom
		if ow_cam:
			ow_cam.make_current()
	root.remove_child(sub)
	sub.queue_free()
	GameManager.clear_subworld_node()
	var return_path := GameManager.get_return_path()
	var subworld_path := GameManager.current_level_path
	GameManager.clear_return_path()
	if not return_path.is_empty():
		GameManager.set_current_level(return_path)
	# Restore overworld visibility and process_mode so e.g. PauseMenu stays hidden and keeps PROCESS_MODE_WHEN_PAUSED (options menu works when paused).
	var visibility_saved: Dictionary = GameManager.get_overworld_visibility_saved()
	var process_mode_saved: Dictionary = GameManager.get_overworld_process_mode_saved()
	for child in root.get_children():
		child.visible = visibility_saved.get(child.get_instance_id(), true)
		if process_mode_saved.has(child.get_instance_id()):
			child.process_mode = process_mode_saved[child.get_instance_id()]
		else:
			child.process_mode = Node.PROCESS_MODE_INHERIT
	GameManager.clear_overworld_visibility_saved()
	GameManager.clear_overworld_process_mode_saved()
	# Block re-entry into this subworld only; other subworld (e.g. beanstalk/cloud) stays enterable.
	GameManager.set_subworld_exit_cooldown(2.5)
	GameManager.set_exited_subworld(subworld_path)
	_warp_cooldown = 1.0


## Fallback when no stored return position: find an overworld pipe that is exit-only (no target_scene_path) and return its emergence position.
func _get_overworld_exit_pipe_position(level_root: Node) -> Vector2:
	for child in level_root.get_children():
		if child.get("target_scene_path") != null and child.get("target_scene_path") == "":
			var pipe: Node2D = child as Node2D
			if pipe:
				var entrance: Node2D = pipe.get_node_or_null("Entrance") as Node2D
				if entrance:
					return entrance.global_position + Vector2(24, 16)
				return pipe.global_position + Vector2(48, 16)
	return Vector2.ZERO


func _on_entrance_body_entered(_body: Node2D) -> void:
	_bodies_in_entrance += 1


func _on_entrance_body_exited(_body: Node2D) -> void:
	_bodies_in_entrance = maxi(0, _bodies_in_entrance - 1)
