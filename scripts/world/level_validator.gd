extends RefCounted
class_name LevelValidator
## Validates a level scene against Super Mario–style map rules.
## See specs/03-levels-world.md and project memory (coins on ground, checkpoints on solid ground, etc.).

const GROUND_HEIGHT := 96
const SPAWN_Y_TYPICAL := 864
const PLATFORM_Y_TYPICAL := 768
const GOAL_Y_TYPICAL := 780
const TOLERANCE_X := 20.0
const TOLERANCE_Y := 120.0
const GROUND_TOP_MARGIN := 150.0

enum Severity { ERROR, WARNING }

var errors: Array[Dictionary] = []
var warnings: Array[Dictionary] = []


func _add_error(rule: String, message: String) -> void:
	errors.append({"rule": rule, "message": message})


func _add_warning(rule: String, message: String) -> void:
	warnings.append({"rule": rule, "message": message})


## Run all checks on level root (Node2D from a loaded level scene). Clears errors/warnings first.
func validate(root: Node2D) -> bool:
	errors.clear()
	warnings.clear()

	_check_required_nodes(root)
	if not errors.is_empty():
		return false

	var limit_left: float = root.get("limit_left") if root.get("limit_left") != null else 0
	var limit_right: float = root.get("limit_right") if root.get("limit_right") != null else 0
	var kill_y: float = root.get("kill_y") if root.get("kill_y") != null else 0.0

	_check_level_bounds(root, limit_left, limit_right, kill_y)
	_check_spawn_on_ground(root)
	_check_goal_placement(root, limit_right)
	_check_kill_y_sensible(root, kill_y)
	_check_terrain_floor_visual(root)
	_check_coins_on_ground(root)
	_check_checkpoints_on_ground(root)
	_check_goal_has_collision(root)

	return errors.is_empty()


## Validate from PackedScene state without instantiating (avoids RID leaks in headless). Runs same checks using SceneState.
func validate_from_packed_scene(packed: PackedScene) -> bool:
	errors.clear()
	warnings.clear()
	var state: SceneState = packed.get_state()
	if state == null:
		_add_error("state", "Failed to get scene state.")
		return false

	_check_required_nodes_from_state(state)
	if not errors.is_empty():
		return false

	var limit_left: float = _get_root_prop_float(state, "limit_left")
	var limit_right: float = _get_root_prop_float(state, "limit_right")
	var kill_y: float = _get_root_prop_float(state, "kill_y")

	_check_level_bounds_from_state(state, limit_left, limit_right)
	_check_spawn_goal_placement_from_state(state, limit_right)
	_check_kill_y_from_state(state, kill_y)
	_check_goal_has_collision_from_state(state)
	_check_terrain_floor_visual_from_state(state)
	_check_coins_on_ground_from_state(state)
	_check_checkpoints_on_ground_from_state(state)

	return errors.is_empty()


func _check_required_nodes(root: Node2D) -> void:
	var spawn := root.get_node_or_null("Spawn")
	if not spawn:
		_add_error("required_nodes", "Level must have a node named 'Spawn'.")
		return
	if not spawn is Marker2D:
		_add_error("required_nodes", "Spawn must be a Marker2D.")

	var is_sub_level := root.name.to_lower().contains("underground")
	var goal := root.get_node_or_null("Goal")
	if not goal:
		if not is_sub_level:
			_add_error("required_nodes", "Level must have a node named 'Goal'.")
		return
	if not goal is Area2D:
		_add_error("required_nodes", "Goal must be an Area2D.")
	return


func _check_level_bounds(root: Node2D, limit_left: float, limit_right: float, _kill_y: float) -> void:
	if limit_right <= 0:
		_add_error("level_bounds", "Level must set limit_right > 0 (level width).")
	if limit_left < 0:
		_add_warning("level_bounds", "limit_left is negative; consider 0.")
	return


func _check_goal_has_collision(root: Node2D) -> void:
	var goal := root.get_node_or_null("Goal") as Area2D
	if not goal:
		return
	var has_collision := false
	for child in goal.get_children():
		if child is CollisionShape2D and (child as CollisionShape2D).shape != null:
			has_collision = true
			break
	if not has_collision:
		_add_error("goal_collision", "Goal Area2D must have at least one CollisionShape2D with a shape.")
	return


func _get_terrain_segments(root: Node2D) -> Array[Dictionary]:
	var segs: Array[Dictionary] = []
	for child in root.get_children():
		if not child is StaticBody2D:
			continue
		var body: StaticBody2D = child as StaticBody2D
		if body.is_in_group("block"):
			continue
		if body.collision_layer != 2:
			continue
		var col: CollisionShape2D = null
		for c in body.get_children():
			if c is CollisionShape2D:
				col = c as CollisionShape2D
				break
		if not col or not col.shape is RectangleShape2D:
			continue
		var rect: RectangleShape2D = col.shape as RectangleShape2D
		var size := rect.size
		var pos := _node_world_position(root, body)
		var left := pos.x - size.x / 2
		var right := pos.x + size.x / 2
		var top := pos.y - size.y / 2
		var bottom := pos.y + size.y / 2
		segs.append({"left": left, "right": right, "top": top, "bottom": bottom, "body": body})
	return segs


func _point_over_ground(segs: Array[Dictionary], point: Vector2) -> bool:
	for seg in segs:
		if point.x >= seg.left - TOLERANCE_X and point.x <= seg.right + TOLERANCE_X:
			if point.y >= seg.top - GROUND_TOP_MARGIN and point.y <= seg.bottom + TOLERANCE_Y:
				return true
	return false


static func _node_world_position(root: Node2D, node: Node2D) -> Vector2:
	var p := Vector2.ZERO
	var n: Node = node
	while n != null:
		if n is Node2D:
			p += (n as Node2D).position
		if n == root:
			break
		n = n.get_parent()
	return p


func _check_spawn_on_ground(root: Node2D) -> void:
	var spawn := root.get_node_or_null("Spawn") as Node2D
	if not spawn:
		return
	var segs := _get_terrain_segments(root)
	if segs.is_empty():
		_add_error("spawn_on_ground", "Level has no terrain segments (StaticBody2D with collision layer 2); spawn cannot be on ground.")
		return
	var spawn_pos := _node_world_position(root, spawn)
	if not _point_over_ground(segs, spawn_pos):
		_add_error("spawn_on_ground", "Spawn must be over solid ground (no spawn in gaps). Spawn at %s." % [spawn_pos])
	return


func _check_goal_placement(root: Node2D, limit_right: float) -> void:
	var spawn := root.get_node_or_null("Spawn") as Node2D
	var goal := root.get_node_or_null("Goal") as Node2D
	if not spawn or not goal:
		return
	var goal_x: float = _node_world_position(root, goal).x
	var spawn_x: float = _node_world_position(root, spawn).x
	if goal_x <= spawn_x:
		_add_error("goal_placement", "Goal must be to the right of Spawn (goal x=%s, spawn x=%s)." % [goal_x, spawn_x])
	if limit_right > 0 and goal_x > limit_right + 300:
		_add_warning("goal_placement", "Goal x (%s) is far beyond limit_right (%s)." % [goal_x, limit_right])
	return


func _check_kill_y_sensible(root: Node2D, kill_y: float) -> void:
	var spawn := root.get_node_or_null("Spawn") as Node2D
	if not spawn:
		return
	if kill_y <= 0:
		_add_warning("kill_y", "kill_y should be set (player below this Y dies).")
		return
	var spawn_y: float = _node_world_position(root, spawn).y
	if spawn_y >= kill_y:
		_add_error("kill_y", "kill_y (%s) must be below spawn Y (%s) or player dies at spawn." % [kill_y, spawn_y])
	return


func _check_terrain_floor_visual(root: Node2D) -> void:
	for child in root.get_children():
		if not child is StaticBody2D:
			continue
		var body: StaticBody2D = child as StaticBody2D
		if body.is_in_group("block"):
			continue
		if body.collision_layer != 2:
			continue
		var col: CollisionShape2D = null
		var sprite: Sprite2D = null
		for c in body.get_children():
			if c is CollisionShape2D:
				col = c as CollisionShape2D
			elif c is Sprite2D:
				sprite = c as Sprite2D
		if not col or not col.shape is RectangleShape2D:
			continue
		if not sprite:
			_add_warning("floor_visual", "Terrain segment at %s has no Sprite2D (invisible floor)." % [body.position])
			continue
		var rect: RectangleShape2D = col.shape as RectangleShape2D
		var expected_scale_x := rect.size.x / 32.0
		var actual_scale_x: float = sprite.scale.x
		if abs(actual_scale_x - expected_scale_x) > 1.0:
			_add_warning("floor_visual", "Terrain at %s: Sprite scale.x (%s) should match collision width/32 (~%s) per spec 4.5." % [body.position, actual_scale_x, expected_scale_x])
	return


func _collect_descendants(root: Node, type: Variant) -> Array:
	var out: Array = []
	for child in root.get_children():
		if is_instance_of(child, type):
			out.append(child)
		out.append_array(_collect_descendants(child, type))
	return out


func _is_checkpoint_node(node: Node) -> bool:
	var scr: Script = node.get_script()
	if scr == null:
		return false
	return scr.resource_path.contains("checkpoint")


func _is_collectible_coin_node(node: Node) -> bool:
	if not node is Area2D:
		return false
	var scr: Script = node.get_script()
	if scr == null:
		return false
	return scr.resource_path.contains("coin")


func _check_coins_on_ground(root: Node2D) -> void:
	var segs := _get_terrain_segments(root)
	for node in _collect_descendants(root, Node2D):
		if not _is_collectible_coin_node(node):
			continue
		var n: Node2D = node as Node2D
		var pos := _node_world_position(root, n)
		var on_ground := _point_over_ground(segs, pos)
		if not on_ground:
			_add_warning("coins_on_ground", "Collectible at %s should be on ground/terrain." % [pos])
	return


func _check_checkpoints_on_ground(root: Node2D) -> void:
	var segs := _get_terrain_segments(root)
	if segs.is_empty():
		return
	for node in _collect_descendants(root, Node2D):
		if not _is_checkpoint_node(node):
			continue
		var n: Node2D = node as Node2D
		var pos := _node_world_position(root, n)
		if not _point_over_ground(segs, pos):
			_add_error("checkpoints_on_ground", "Checkpoint at %s must have solid ground below (no checkpoint over gaps)." % [pos])
	return


## --- State-based validation (no instantiation) ---

func _state_path_str(state: SceneState, idx: int) -> String:
	return state.get_node_path(idx).get_concatenated_names()

func _state_is_root_direct_child(state: SceneState, idx: int) -> bool:
	var p := _state_path_str(state, idx)
	return not p.contains("/") or (p.begins_with("./") and p.get_slice_count("/") == 1)

func _get_root_prop_float(state: SceneState, prop: StringName) -> float:
	var root_idx := 0
	var n := state.get_node_count()
	for i in n:
		var path_str := _state_path_str(state, i)
		if path_str == "." or path_str == "":
			root_idx = i
			break
	for p in state.get_node_property_count(root_idx):
		if state.get_node_property_name(root_idx, p) == prop:
			var v = state.get_node_property_value(root_idx, p)
			return float(v) if v != null else 0.0
	return 0.0

func _state_get_prop(state: SceneState, idx: int, prop: StringName) -> Variant:
	for p in state.get_node_property_count(idx):
		if state.get_node_property_name(idx, p) == prop:
			return state.get_node_property_value(idx, p)
	return null

func _state_find_node(state: SceneState, path: String) -> int:
	var n := state.get_node_count()
	for i in n:
		var p := _state_path_str(state, i)
		if p == path or p == "./" + path or (path == "." and (p == "." or p == "")):
			return i
		# Match by node name for direct children (root may have empty name; path format can vary)
		if path != "." and not path.contains("/") and state.get_node_name(i) == path:
			return i
	return -1

func _check_required_nodes_from_state(state: SceneState) -> void:
	var spawn_idx := _state_find_node(state, "Spawn")
	if spawn_idx < 0:
		_add_error("required_nodes", "Level must have a node named 'Spawn'.")
		return
	if state.get_node_type(spawn_idx) != &"Marker2D":
		_add_error("required_nodes", "Spawn must be a Marker2D.")

	var root_name := state.get_node_name(0) if state.get_node_count() > 0 else ""
	var is_sub_level := root_name.to_lower().contains("underground")

	var goal_idx := _state_find_node(state, "Goal")
	if goal_idx < 0:
		if not is_sub_level:
			_add_error("required_nodes", "Level must have a node named 'Goal'.")
		return
	if state.get_node_type(goal_idx) != &"Area2D":
		_add_error("required_nodes", "Goal must be an Area2D.")

func _check_level_bounds_from_state(_state: SceneState, limit_left: float, limit_right: float) -> void:
	if limit_right <= 0:
		_add_error("level_bounds", "Level must set limit_right > 0 (level width).")
	if limit_left < 0:
		_add_warning("level_bounds", "limit_left is negative; consider 0.")

func _check_spawn_goal_placement_from_state(state: SceneState, limit_right: float) -> void:
	var spawn_idx := _state_find_node(state, "Spawn")
	var goal_idx := _state_find_node(state, "Goal")
	if spawn_idx < 0 or goal_idx < 0:
		return
	var spawn_pos: Vector2 = _state_get_prop(state, spawn_idx, &"position")
	var goal_pos: Vector2 = _state_get_prop(state, goal_idx, &"position")
	if spawn_pos == null:
		spawn_pos = Vector2.ZERO
	if goal_pos == null:
		goal_pos = Vector2.ZERO
	if goal_pos.x <= spawn_pos.x:
		_add_error("goal_placement", "Goal must be to the right of Spawn (goal x=%s, spawn x=%s)." % [goal_pos.x, spawn_pos.x])
	if limit_right > 0 and goal_pos.x > limit_right + 300:
		_add_warning("goal_placement", "Goal x (%s) is far beyond limit_right (%s)." % [goal_pos.x, limit_right])

func _check_kill_y_from_state(state: SceneState, kill_y: float) -> void:
	if kill_y <= 0:
		_add_warning("kill_y", "kill_y should be set (player below this Y dies).")
		return
	var spawn_idx := _state_find_node(state, "Spawn")
	if spawn_idx < 0:
		return
	var spawn_pos: Vector2 = _state_get_prop(state, spawn_idx, &"position")
	if spawn_pos != null and spawn_pos.y >= kill_y:
		_add_error("kill_y", "kill_y (%s) must be below spawn Y (%s) or player dies at spawn." % [kill_y, spawn_pos.y])

func _check_goal_has_collision_from_state(state: SceneState) -> void:
	var goal_idx := _state_find_node(state, "Goal")
	if goal_idx < 0:
		return
	var n := state.get_node_count()
	var has_collision := false
	for i in n:
		var path_str := _state_path_str(state, i)
		if not path_str.begins_with("Goal/"):
			continue
		if state.get_node_type(i) != &"CollisionShape2D":
			continue
		var shape: Variant = _state_get_prop(state, i, &"shape")
		if shape != null:
			has_collision = true
			break
	if not has_collision:
		_add_error("goal_collision", "Goal Area2D must have at least one CollisionShape2D with a shape.")

func _get_terrain_segments_from_state(state: SceneState) -> Array[Dictionary]:
	var segs: Array[Dictionary] = []
	var n := state.get_node_count()
	for i in n:
		if state.get_node_type(i) != &"StaticBody2D":
			continue
		if not _state_is_root_direct_child(state, i):
			continue
		var path_str := _state_path_str(state, i)
		var groups: PackedStringArray = state.get_node_groups(i)
		if groups.has(&"block"):
			continue
		var layer_var: Variant = _state_get_prop(state, i, &"collision_layer")
		if int(layer_var) != 2:
			continue
		var pos: Vector2 = _state_get_prop(state, i, &"position")
		if pos == null:
			pos = Vector2.ZERO
		var size := Vector2.ZERO
		for j in n:
			if not _state_path_str(state, j).begins_with(path_str + "/"):
				continue
			if state.get_node_type(j) != &"CollisionShape2D":
				continue
			var shape: Variant = _state_get_prop(state, j, &"shape")
			if shape is RectangleShape2D:
				size = (shape as RectangleShape2D).size
				break
		if size == Vector2.ZERO:
			continue
		segs.append({
			"left": pos.x - size.x / 2, "right": pos.x + size.x / 2,
			"top": pos.y - size.y / 2, "bottom": pos.y + size.y / 2
		})
	return segs

func _point_over_ground_state(segs: Array[Dictionary], point: Vector2) -> bool:
	for seg in segs:
		if point.x >= seg.left - TOLERANCE_X and point.x <= seg.right + TOLERANCE_X:
			if point.y >= seg.top - GROUND_TOP_MARGIN and point.y <= seg.bottom + TOLERANCE_Y:
				return true
	return false

func _check_terrain_floor_visual_from_state(state: SceneState) -> void:
	var segs := _get_terrain_segments_from_state(state)
	for i in state.get_node_count():
		if state.get_node_type(i) != &"StaticBody2D":
			continue
		if not _state_is_root_direct_child(state, i) or state.get_node_groups(i).has(&"block"):
			continue
		var path_str := _state_path_str(state, i)
		if int(_state_get_prop(state, i, &"collision_layer")) != 2:
			continue
		var pos: Vector2 = _state_get_prop(state, i, &"position")
		if pos == null:
			pos = Vector2.ZERO
		var has_sprite := false
		var col_size_x := 0.0
		var scale_x := 1.0
		for j in state.get_node_count():
			var pstr := _state_path_str(state, j)
			if not pstr.begins_with(path_str + "/"):
				continue
			if state.get_node_type(j) == &"CollisionShape2D":
				var shape: Variant = _state_get_prop(state, j, &"shape")
				if shape is RectangleShape2D:
					col_size_x = (shape as RectangleShape2D).size.x
			elif state.get_node_type(j) == &"Sprite2D":
				has_sprite = true
				var s: Variant = _state_get_prop(state, j, &"scale")
				if s is Vector2:
					scale_x = (s as Vector2).x
		if not has_sprite:
			_add_warning("floor_visual", "Terrain segment at %s has no Sprite2D (invisible floor)." % [pos])
			continue
		if col_size_x > 0 and abs(scale_x - col_size_x / 32.0) > 1.0:
			_add_warning("floor_visual", "Terrain at %s: Sprite scale.x (%s) should match collision width/32 (~%s) per spec 4.5." % [pos, scale_x, col_size_x / 32.0])

func _check_coins_on_ground_from_state(state: SceneState) -> void:
	var segs := _get_terrain_segments_from_state(state)
	for i in state.get_node_count():
		if state.get_node_type(i) != &"Area2D":
			continue
		var script_path := ""
		for p in state.get_node_property_count(i):
			if state.get_node_property_name(i, p) == &"script":
				var v = state.get_node_property_value(i, p)
				if v is Script:
					script_path = (v as Script).resource_path
				elif v is RefCounted:
					script_path = str(v)
				break
		if not script_path.contains("coin"):
			continue
		var pos: Vector2 = _state_get_prop(state, i, &"position")
		if pos == null:
			pos = Vector2.ZERO
		var world_pos := _state_world_position(state, i, pos)
		if not _point_over_ground_state(segs, world_pos):
			_add_warning("coins_on_ground", "Collectible at %s should be on ground/terrain." % [world_pos])

func _state_world_position(state: SceneState, node_idx: int, local_pos: Vector2) -> Vector2:
	var path_str := _state_path_str(state, node_idx)
	var parts := path_str.split("/")
	if parts.is_empty() or (parts.size() == 1 and parts[0].is_empty()):
		return local_pos
	var acc := Vector2.ZERO
	for k in range(parts.size() - 1):
		var seg_path := "/".join(parts.slice(0, k + 1))
		var idx := _state_find_node(state, seg_path)
		if idx >= 0:
			var p: Variant = _state_get_prop(state, idx, &"position")
			if p is Vector2:
				acc += p
	return acc + local_pos

func _check_checkpoints_on_ground_from_state(state: SceneState) -> void:
	var segs := _get_terrain_segments_from_state(state)
	for i in state.get_node_count():
		var script_path := ""
		for p in state.get_node_property_count(i):
			if state.get_node_property_name(i, p) == &"script":
				var v = state.get_node_property_value(i, p)
				if v is Script:
					script_path = (v as Script).resource_path
				break
		if not script_path.contains("checkpoint"):
			continue
		var pos: Vector2 = _state_get_prop(state, i, &"position")
		if pos == null:
			pos = Vector2.ZERO
		var world_pos := _state_world_position(state, i, pos)
		if not _point_over_ground_state(segs, world_pos):
			_add_error("checkpoints_on_ground", "Checkpoint at %s must have solid ground below (no checkpoint over gaps)." % [world_pos])

func get_report() -> String:
	var lines: PackedStringArray = []
	if errors.is_empty() and warnings.is_empty():
		return "OK"
	for e in errors:
		lines.append("[ERROR] %s: %s" % [e.rule, e.message])
	for w in warnings:
		lines.append("[WARNING] %s: %s" % [w.rule, w.message])
	return "\n".join(lines)
