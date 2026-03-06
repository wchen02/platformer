extends CharacterBody2D
## Goomba: patrol, turn at edges/walls, stomp kills, add score.
## Per specs/02-characters-enemies.md §2.2 and specs/04-technical-godot.md §3.4.

@export var speed: float = 180.0
@export var stomp_score: int = 100
## Seconds before removing body after squish.
@export var death_delay: float = 0.4
## Pixels to nudge when turning at wall to avoid getting stuck (spec 01 §2.5 corner correction).
@export var wall_turn_nudge: float = 4.0

var _dead: bool = false
var _direction: float = -1.0  # -1 = left, 1 = right


func _ready() -> void:
	velocity.x = _direction * speed
	add_to_group("enemy")
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim:
		anim.sprite_frames = PlaceholderAnimations.build_goomba_frames()
		if anim.sprite_frames.get_animation_names().size() > 0:
			anim.play(&"walk")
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
	velocity.x = _direction * speed
	velocity.y = move_toward(velocity.y, 1200.0, 2700.0 * delta)
	move_and_slide()
	_check_edges_and_walls()
	# Apply new direction to velocity so next frame we move the right way (avoids 1-frame stick).
	velocity.x = _direction * speed
	# Face movement direction
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim:
		anim.flip_h = _direction > 0
	else:
		var spr := get_node_or_null("Visual") as Sprite2D
		if spr:
			spr.flip_h = _direction > 0


func _check_edges_and_walls() -> void:
	# Turn at walls (use collisions from move_and_slide we just called).
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider != null and collider.is_in_group("player"):
			if collider.has_method("take_damage_from_enemy"):
				collider.take_damage_from_enemy(self)
			return
		var n := col.get_normal()
		# Only turn if we're hitting a vertical surface (wall); ignore floors/ceilings.
		if abs(n.x) > 0.5:
			_direction = -_direction
			# Nudge away from wall so we don't stay wedged and oscillate.
			global_position.x += _direction * wall_turn_nudge
			return
	# Turn at edges: no ground ahead in movement direction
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


## Called by player when stomped from above. Bounce is applied in player.
func stomped() -> void:
	if _dead:
		return
	_dead = true
	GameManager.add_score(stomp_score)
	# Squish: disable collision, play squished animation; remove after delay
	collision_layer = 0
	collision_mask = 0
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim and anim.sprite_frames.has_animation(&"squished"):
		anim.play(&"squished")
		anim.position.y = 6
	else:
		var vis := get_node_or_null("Visual")
		if vis:
			vis.scale.y = 0.3
			vis.position.y = 6
	await get_tree().create_timer(death_delay).timeout
	queue_free()


## Returns true if this enemy is dead (so player doesn't double-score or double-bounce).
func is_defeated() -> bool:
	return _dead


## Called when hit by fireball (spec 02 §2.1). Same effect as stomp; no player bounce.
func hit_by_fireball() -> void:
	stomped()
