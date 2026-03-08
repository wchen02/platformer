extends Node2D
## Beanstalk (bean tree): climb zone lets the player climb up/down; at the top, enter cloud world (Super Mario–style).
## Uses same subworld flow as warp_pipe (GameManager return path, hide overworld, reparent player).

## Scene path of the cloud world to load when the player reaches the top (e.g. res://scenes/world/level_1_1_cloud.tscn).
@export var target_cloud_scene_path: String = ""
## When true, this beanstalk is the exit in the cloud world: player touches vine to return to overworld (no climbing).
@export var is_exit_only: bool = false
## Climb speed in px/s when moving up/down on the vine.
@export var climb_speed: float = 280.0
## World X to snap the player to while climbing (usually the center of the vine).
@export var vine_center_x: float = 0.0
## Height of the vine in pixels (overworld beanstalk uses 520; cloud exit uses e.g. 96 = big player height).
@export var vine_height: float = 520.0

var _bodies_in_climb_zone: int = 0
var _transition_cooldown: float = 0.0
var _exit_cooldown: float = 0.0

@onready var _climb_zone: Area2D = $ClimbZone
@onready var _top_trigger: Area2D = $TopTrigger
@onready var _visual: ColorRect = $Visual


func _ready() -> void:
	_apply_vine_height()
	if _climb_zone:
		_climb_zone.body_entered.connect(_on_climb_zone_body_entered)
		_climb_zone.body_exited.connect(_on_climb_zone_body_exited)
	if _top_trigger:
		_top_trigger.body_entered.connect(_on_top_trigger_body_entered)
	if vine_center_x == 0.0:
		vine_center_x = global_position.x


func _apply_vine_height() -> void:
	if vine_height <= 0:
		return
	# ClimbZone: center at half height, shape size (32, vine_height)
	var climb_shape: CollisionShape2D = _climb_zone.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if climb_shape:
		var rect := RectangleShape2D.new()
		rect.size = Vector2(32, vine_height)
		climb_shape.shape = rect
	_climb_zone.position = Vector2(0, -vine_height / 2.0)
	# TopTrigger: at top of vine, small box
	var top_shape: CollisionShape2D = _top_trigger.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if top_shape:
		var rect := RectangleShape2D.new()
		rect.size = Vector2(48, minf(40.0, vine_height * 0.4))
		top_shape.shape = rect
	_top_trigger.position = Vector2(0, -vine_height)
	if _top_trigger.get_node_or_null("CollisionShape2D"):
		(_top_trigger.get_node("CollisionShape2D") as CollisionShape2D).position = Vector2(0, -minf(20, vine_height * 0.2))
	# Visual vine
	if _visual:
		_visual.offset_top = -vine_height
		_visual.offset_bottom = 0


func _process(delta: float) -> void:
	if _transition_cooldown > 0:
		_transition_cooldown -= delta
		return
	if _exit_cooldown > 0:
		_exit_cooldown -= delta
		return
	if is_exit_only:
		# Exit beanstalk: when player climbs down to bottom of vine, exit cloud world.
		if _bodies_in_climb_zone > 0:
			var tree := get_tree()
			var player := tree.get_first_node_in_group("player") as Node2D
			if player and _climb_zone.has_overlapping_bodies():
				var overlapping := _climb_zone.get_overlapping_bodies()
				for body in overlapping:
					if body.is_in_group("player") and body.has_method("is_climbing") and body.is_climbing():
						if body.global_position.y >= global_position.y - 20:
							call_deferred("_do_exit_cloud_world")
						break
	else:
		# Same one-time subworld rule as warp pipe: don't allow re-entry after exiting.
		if not target_cloud_scene_path.is_empty():
			GameManager.tick_subworld_exit_cooldown(delta)
			if GameManager.get_subworld_exit_cooldown_remaining() > 0:
				return
			if GameManager.get_has_exited_subworld(target_cloud_scene_path):
				return
	if _bodies_in_climb_zone <= 0:
		return
	var tree := get_tree()
	var player := tree.get_first_node_in_group("player") as Node2D
	if not player or not _climb_zone.has_overlapping_bodies():
		return
	var overlapping := _climb_zone.get_overlapping_bodies()
	var player_in := false
	for body in overlapping:
		if body.is_in_group("player"):
			player_in = true
			break
	if not player_in:
		return
	if player.has_method("get_jump_off_vine_cooldown") and player.get_jump_off_vine_cooldown() > 0:
		return
	var vine_x: float = vine_center_x if vine_center_x != 0.0 else global_position.x
	if player.has_method("set_climbing"):
		player.set_climbing(true, climb_speed, vine_x)


func _on_climb_zone_body_entered(body: Node2D) -> void:
	_bodies_in_climb_zone += 1
	if body.is_in_group("player") and body.has_method("set_climbing"):
		if body.has_method("get_jump_off_vine_cooldown") and body.get_jump_off_vine_cooldown() > 0:
			return
		var vine_x: float = vine_center_x if vine_center_x != 0.0 else global_position.x
		body.set_climbing(true, climb_speed, vine_x)


func _on_climb_zone_body_exited(body: Node2D) -> void:
	_bodies_in_climb_zone = maxi(0, _bodies_in_climb_zone - 1)
	if body.is_in_group("player") and body.has_method("set_climbing"):
		body.set_climbing(false)


func _on_top_trigger_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if is_exit_only:
		return
	if target_cloud_scene_path.is_empty() or not ResourceLoader.exists(target_cloud_scene_path):
		return
	if GameManager.get_subworld_exit_cooldown_remaining() > 0:
		return
	if GameManager.get_has_exited_subworld(target_cloud_scene_path):
		return
	# Defer so transition runs after physics (like warp_pipe which runs from _process).
	call_deferred("_do_enter_cloud_world")


func _do_enter_cloud_world() -> void:
	if target_cloud_scene_path.is_empty() or not ResourceLoader.exists(target_cloud_scene_path):
		return
	if GameManager.get_subworld_exit_cooldown_remaining() > 0:
		return
	if GameManager.get_has_exited_subworld(target_cloud_scene_path):
		return
	var root: Node = get_tree().current_scene
	GameManager.set_return_path(root.scene_file_path)
	GameManager.set_return_entrance_position(_top_trigger.global_position)
	var packed: PackedScene = load(target_cloud_scene_path) as PackedScene
	if not packed:
		return
	var sub_instance: Node = packed.instantiate()
	sub_instance.set_meta("skip_spawn_player", true)
	root.add_child(sub_instance)
	GameManager.set_subworld_node(sub_instance)
	GameManager.set_current_level(target_cloud_scene_path)
	# Same order as warp_pipe: save/hide overworld first, then reparent player.
	var visibility_saved: Dictionary = {}
	var process_mode_saved: Dictionary = {}
	for child in root.get_children():
		if child != sub_instance:
			visibility_saved[child.get_instance_id()] = child.visible
			process_mode_saved[child.get_instance_id()] = child.process_mode
	GameManager.set_overworld_visibility_saved(visibility_saved)
	GameManager.set_overworld_process_mode_saved(process_mode_saved)
	for child in root.get_children():
		if child != sub_instance:
			child.visible = false
			child.process_mode = Node.PROCESS_MODE_DISABLED
	var ow_player: Node2D = root.get_node_or_null("Player") as Node2D
	var sub_spawn: Node2D = sub_instance.get_node_or_null("Spawn") as Node2D
	if ow_player and sub_spawn:
		if ow_player.has_method("set_climbing"):
			ow_player.set_climbing(false)
		var root_died := Callable(root, "_on_player_died")
		if ow_player.died.is_connected(root_died):
			ow_player.died.disconnect(root_died)
		root.remove_child(ow_player)
		sub_instance.add_child(ow_player)
		ow_player.visible = true
		ow_player.process_mode = Node.PROCESS_MODE_INHERIT
		ow_player.global_position = sub_spawn.global_position
		# Keep player climbing at the top of the cloud beanstalk so they can climb down or get off.
		var exit_beanstalk = sub_instance.get_node_or_null("ExitBeanstalk")
		if exit_beanstalk and exit_beanstalk.get("climb_speed") != null:
			var eb_x: float = exit_beanstalk.global_position.x
			ow_player.set_climbing(true, exit_beanstalk.climb_speed, eb_x)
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
	_transition_cooldown = 1.0


func _do_exit_cloud_world() -> void:
	if _exit_cooldown > 0:
		return
	var sub: Node = GameManager.get_subworld_node()
	if not sub or not is_instance_valid(sub):
		var return_path := GameManager.get_return_path()
		if not return_path.is_empty() and ResourceLoader.exists(return_path):
			GameManager.clear_return_path()
			_exit_cooldown = 1.0
			get_tree().change_scene_to_file(return_path)
		return
	var root: Node = sub.get_parent()
	var ow_player: Node2D = sub.get_node_or_null("Player") as Node2D
	if ow_player:
		var sub_died := Callable(sub, "_on_player_died")
		if ow_player.died.is_connected(sub_died):
			ow_player.died.disconnect(sub_died)
		sub.remove_child(ow_player)
		root.add_child(ow_player)
		ow_player.died.connect(Callable(root, "_on_player_died"))
		if ow_player.has_method("set_climbing"):
			ow_player.set_climbing(false)
		var exit_pos: Vector2 = GameManager.get_return_entrance_position()
		if exit_pos != Vector2.ZERO:
			var top_y: float = exit_pos.y - 16.0
			var collision_h: float = 16.0
			var shape_node: CollisionShape2D = ow_player.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if shape_node and shape_node.shape is RectangleShape2D:
				collision_h = (shape_node.shape as RectangleShape2D).size.y
			ow_player.global_position = Vector2(exit_pos.x, top_y - (collision_h / 2.0))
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
	GameManager.set_subworld_exit_cooldown(2.5)
	GameManager.set_exited_subworld(subworld_path)
	_exit_cooldown = 1.0
