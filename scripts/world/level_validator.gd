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


func _check_required_nodes(root: Node2D) -> void:
	var spawn := root.get_node_or_null("Spawn")
	if not spawn:
		_add_error("required_nodes", "Level must have a node named 'Spawn'.")
		return
	if not spawn is Marker2D:
		_add_error("required_nodes", "Spawn must be a Marker2D.")

	var goal := root.get_node_or_null("Goal")
	if not goal:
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


func get_report() -> String:
	var lines: PackedStringArray = []
	if errors.is_empty() and warnings.is_empty():
		return "OK"
	for e in errors:
		lines.append("[ERROR] %s: %s" % [e.rule, e.message])
	for w in warnings:
		lines.append("[WARNING] %s: %s" % [w.rule, w.message])
	return "\n".join(lines)
