extends CharacterBody2D
## Spiny: patrol like Goomba; stomp does NOT kill (hurts player); only fireball or shell kills.
## Per specs/02-characters-enemies.md §2.4 (Spiny).

@export var speed: float = 165.0
@export var stomp_score: int = 100
@export var death_delay: float = 0.3
@export var wall_turn_nudge: float = 4.0

var _dead: bool = false
var _direction: float = -1.0


func _ready() -> void:
	velocity.x = _direction * speed
	add_to_group("enemy")
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim:
		anim.sprite_frames = PlaceholderAnimations.build_spiny_frames()
		if anim.sprite_frames.get_animation_names().size() > 0:
			anim.play(&"walk")
	_scale_visual_to_collision()


func _scale_visual_to_collision() -> void:
	var vis := get_node_or_null("Visual") as Node2D
	var col := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if not vis or not col or not col.shape is RectangleShape2D:
		return
	var col_size := (col.shape as RectangleShape2D).size
	var frame_size := Vector2(48, 42)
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
	velocity.x = _direction * speed
	velocity.y = move_toward(velocity.y, 1200.0, 2700.0 * delta)
	move_and_slide()
	_check_edges_and_walls()
	velocity.x = _direction * speed
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim:
		anim.flip_h = _direction > 0


func _check_edges_and_walls() -> void:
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


## Spiny cannot be stomped; stomp hurts the player (handled in player _check_stomp).
func is_stomp_proof() -> bool:
	return not _dead


## Called by shell or fireball; kills Spiny.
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
