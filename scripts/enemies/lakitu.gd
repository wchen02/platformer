extends CharacterBody2D
## Lakitu: floats and patrols, throws projectiles (spikes) on timer. Stomp and fireball kill.
## Per specs/02-characters-enemies.md §2.4 (Lakitu).

@export var move_speed: float = 80.0
@export var left_limit: float = -1.0
@export var right_limit: float = -1.0
@export var throw_interval: float = 2.0
@export var stomp_score: int = 100
@export var death_delay: float = 0.3
@export var wall_turn_nudge: float = 4.0

var _spike_scene: PackedScene = preload("res://scenes/projectiles/lakitu_spike.tscn")
var _dead: bool = false
var _direction: float = -1.0
var _throw_timer: float = 0.0
var _use_limits: bool = false


func _ready() -> void:
	add_to_group("enemy")
	# CharacterBody2D has no gravity_scale; we keep Lakitu floating by setting velocity.y = 0 in _physics_process
	velocity.x = _direction * move_speed
	_use_limits = left_limit >= 0 and right_limit >= 0 and right_limit > left_limit
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim:
		anim.sprite_frames = PlaceholderAnimations.build_lakitu_frames()
		if anim.sprite_frames.get_animation_names().size() > 0:
			anim.play(&"idle")
	_scale_visual_to_collision()


func _scale_visual_to_collision() -> void:
	var vis := get_node_or_null("Visual") as Node2D
	var col := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if not vis or not col or not col.shape is RectangleShape2D:
		return
	var col_size := (col.shape as RectangleShape2D).size
	var frame_size := Vector2(48, 48)
	var spr := vis as Sprite2D
	if spr and spr.texture:
		frame_size = spr.texture.get_size()
	var anim := vis as AnimatedSprite2D
	if anim and anim.sprite_frames:
		var names: PackedStringArray = anim.sprite_frames.get_animation_names()
		if names.size() > 0:
			var fr: Texture2D = anim.sprite_frames.get_frame_texture(names[0], 0)
			if fr:
				frame_size = fr.get_size()
	if frame_size.x > 0 and frame_size.y > 0:
		vis.scale = col_size / frame_size


func _physics_process(delta: float) -> void:
	if _dead:
		return
	velocity.y = 0
	velocity.x = _direction * move_speed
	move_and_slide()
	_check_limits_and_walls()
	velocity.x = _direction * move_speed
	_throw_timer -= delta
	if _throw_timer <= 0.0:
		_throw_timer = throw_interval
		_throw_spike()
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim:
		anim.flip_h = _direction > 0


func _check_limits_and_walls() -> void:
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider != null and collider.is_in_group("player"):
			if collider.has_method("take_damage_from_enemy"):
				collider.take_damage_from_enemy(self)
			return
		var n := col.get_normal()
		if abs(n.x) > 0.5:
			_direction = -_direction
			global_position.x += _direction * wall_turn_nudge
			return
	if _use_limits:
		if global_position.x <= left_limit:
			_direction = 1.0
		elif global_position.x >= right_limit:
			_direction = -1.0
	else:
		var check_right: bool = _direction > 0
		var edge := _get_edge_ray(check_right)
		if edge and not edge.is_colliding():
			_direction = -_direction


func _get_edge_ray(want_right: bool) -> RayCast2D:
	var right := get_node_or_null("RightEdge") as RayCast2D
	var left := get_node_or_null("LeftEdge") as RayCast2D
	if want_right and right:
		return right
	if not want_right and left:
		return left
	return null


func _throw_spike() -> void:
	var root := get_parent()
	var spike: Area2D = _spike_scene.instantiate() as Area2D
	if not spike:
		return
	root.add_child(spike)
	spike.global_position = global_position + Vector2(0, 24)
	if spike.has_method("setup"):
		spike.setup(self)


func stomped() -> void:
	if _dead:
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
	stomped()
