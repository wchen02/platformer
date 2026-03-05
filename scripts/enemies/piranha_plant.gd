extends CharacterBody2D
## Piranha Plant: emerges from pipe on timer; fireball or stomp kills. Damages player on contact when emerged.
## Per specs/02-characters-enemies.md §2.4 (Piranha Plant).

@export var emerge_height: float = 32.0
@export var emerge_duration: float = 2.0
@export var hide_duration: float = 2.0
@export var stomp_score: int = 100
@export var death_delay: float = 0.3

var _y_hidden: float = 0.0
var _y_emerged: float = 0.0
var _emerged: bool = false
var _timer: float = 0.0
var _dead: bool = false


func _ready() -> void:
	add_to_group("enemy")
	_scale_visual_to_collision()
	# Level position = where plant should be when surfaced above ground (emerged).
	_y_emerged = global_position.y
	_y_hidden = _y_emerged + emerge_height  # Hidden = inside pipe (below)
	# Start hidden (inside pipe); wait then emerge
	global_position.y = _y_hidden
	_timer = hide_duration * 0.5
	# Collision off until first emerge
	set_collision_layer_value(3, false)
	set_collision_mask_value(0, false)
	set_collision_mask_value(4, false)


func _scale_visual_to_collision() -> void:
	var vis := get_node_or_null("Visual") as Sprite2D
	if vis and vis.texture:
		var tex_size := vis.texture.get_size()
		if tex_size.x > 0 and tex_size.y > 0:
			vis.scale = Vector2(16, 32) / tex_size


func _physics_process(delta: float) -> void:
	if _dead:
		return
	velocity = Vector2.ZERO
	_timer -= delta
	if _emerged:
		if _timer <= 0:
			_emerged = false
			_timer = hide_duration
	else:
		if _timer <= 0:
			_emerged = true
			_timer = emerge_duration
	# Lerp position for smooth emerge/hide
	var t: float
	if _emerged:
		t = 1.0 - (_timer / emerge_duration) if emerge_duration > 0 else 1.0
	else:
		t = 1.0 - (_timer / hide_duration) if hide_duration > 0 else 0.0
	global_position.y = lerpf(_y_hidden, _y_emerged, t)
	# Only collide when emerged so player can pass when it's down
	set_collision_layer_value(3, _emerged)
	set_collision_mask_value(0, _emerged)
	set_collision_mask_value(4, _emerged)
	if _emerged:
		_check_overlap_player()


func _check_overlap_player() -> void:
	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if not shape_node or not shape_node.shape:
		return
	var space := get_world_2d().direct_space_state
	var params := PhysicsShapeQueryParameters2D.new()
	params.shape = shape_node.shape
	params.transform = global_transform
	params.exclude = [get_rid()]
	var results := space.intersect_shape(params)
	for dict in results:
		var collider = dict.get("collider")
		if collider and collider.is_in_group("player") and collider.has_method("take_damage_from_enemy"):
			collider.take_damage_from_enemy(self)
			return


## Called by player stomp or fireball/shell.
func stomped() -> void:
	if _dead:
		return
	if not _emerged:
		return
	_dead = true
	GameManager.add_score(stomp_score)
	collision_layer = 0
	collision_mask = 0
	var vis := get_node_or_null("Visual")
	if vis:
		vis.visible = false
	await get_tree().create_timer(death_delay).timeout
	queue_free()


func is_defeated() -> bool:
	return _dead


func hit_by_fireball() -> void:
	if _emerged:
		stomped()
