extends CharacterBody2D
## Koopa: patrol like Goomba; first stomp → shell; shell can sit, be kicked, or kill when moving.
## Per specs/02-characters-enemies.md §2.3 and specs/04-technical-godot.md §3.4.

enum State { WALKING, SHELL_IDLE, SHELL_MOVING }

@export var walk_speed: float = 150.0
@export var shell_speed: float = 840.0
@export var stomp_score: int = 100
@export var shell_kill_score: int = 100
@export var death_delay: float = 0.3
## Pixels to nudge when turning at wall to avoid getting stuck.
@export var wall_turn_nudge: float = 4.0

var _state: State = State.WALKING
var _direction: float = -1.0
var _dead: bool = false


func _ready() -> void:
	add_to_group("enemy")
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim:
		anim.sprite_frames = PlaceholderAnimations.build_koopa_frames()
		if anim.sprite_frames.get_animation_names().size() > 0:
			anim.play(&"walk")
	_scale_visual_to_collision()
	velocity.x = _direction * walk_speed


func _scale_visual_to_collision() -> void:
	var vis := get_node_or_null("Visual") as Node2D
	var col := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if not vis or not col or not col.shape is RectangleShape2D:
		return
	var col_size := (col.shape as RectangleShape2D).size
	var frame_size := Vector2(48, 60)
	var spr := vis as Sprite2D
	if spr and spr.texture:
		frame_size = spr.texture.get_size()
	var anim := vis as AnimatedSprite2D
	if anim and anim.sprite_frames:
		var names: PackedStringArray = anim.sprite_frames.get_animation_names()
		if names.size() > 0:
			var fr: Texture2D = anim.sprite_frames.get_frame_texture(anim.animation if anim.animation else names[0], 0)
			if fr:
				frame_size = fr.get_size()
	if frame_size.x > 0 and frame_size.y > 0:
		vis.scale = col_size / frame_size


func _physics_process(delta: float) -> void:
	if _dead:
		return
	velocity.y = move_toward(velocity.y, 1200.0, 2700.0 * delta)
	match _state:
		State.WALKING:
			velocity.x = _direction * walk_speed
		State.SHELL_IDLE:
			velocity.x = 0
		State.SHELL_MOVING:
			velocity.x = _direction * shell_speed
	move_and_slide()
	# Update animation by state
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim and anim.sprite_frames:
		if _state == State.WALKING:
			if anim.animation != "walk":
				anim.play(&"walk")
			anim.flip_h = _direction > 0
		else:
			if anim.animation != "shell":
				anim.play(&"shell")
	# After move_and_slide so we use this frame's collisions; then set velocity for next frame.
	match _state:
		State.WALKING:
			_check_edges_and_walls()
			velocity.x = _direction * walk_speed
		State.SHELL_IDLE:
			velocity.x = 0
		State.SHELL_MOVING:
			_check_shell_collisions()
			for i in get_slide_collision_count():
				var col := get_slide_collision(i)
				var collider := col.get_collider()
				if collider != null and collider.is_in_group("player"):
					if collider.has_method("take_damage_from_enemy"):
						collider.take_damage_from_enemy(self)
					break
				var n := col.get_normal()
				if abs(n.x) > 0.5:
					_direction = -_direction
					global_position.x += _direction * wall_turn_nudge
					break
			velocity.x = _direction * shell_speed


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


func _check_shell_collisions() -> void:
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider == null or collider == self:
			continue
		if collider.is_in_group("enemy"):
			if collider.has_method("stomped") and (not collider.has_method("is_defeated") or not collider.is_defeated()):
				collider.stomped()
			continue
		if collider.is_in_group("player"):
			if collider.has_method("take_damage_from_enemy"):
				collider.take_damage_from_enemy(self)
			continue


## Called by player when stomped from above.
func stomped() -> void:
	if _dead:
		return
	match _state:
		State.WALKING:
			_state = State.SHELL_IDLE
			velocity.x = 0
			GameManager.add_score(stomp_score)
			_shrink_visual_to_shell()
		State.SHELL_IDLE:
			_die()
		State.SHELL_MOVING:
			_state = State.SHELL_IDLE
			velocity.x = 0
			GameManager.add_score(shell_kill_score)


## Called when player touches idle shell from the side (kick).
func kick_shell(from_body: Node2D) -> void:
	if _state != State.SHELL_IDLE or _dead:
		return
	_state = State.SHELL_MOVING
	var to_koopa := global_position - from_body.global_position
	_direction = 1.0 if to_koopa.x > 0 else -1.0
	velocity.x = _direction * shell_speed


func is_shell_idle() -> bool:
	return _state == State.SHELL_IDLE


func is_defeated() -> bool:
	return _dead


## Called when hit by fireball (spec 02 §2.1). Kills Koopa (walking or shell).
func hit_by_fireball() -> void:
	_die()


func _shrink_visual_to_shell() -> void:
	var vis := get_node_or_null("Visual")
	if vis:
		vis.scale = Vector2(1.0, 0.5)
		vis.position.y = 4


func _die() -> void:
	_dead = true
	GameManager.add_score(shell_kill_score)
	collision_layer = 0
	collision_mask = 0
	var vis := get_node_or_null("Visual")
	if vis:
		vis.visible = false
	await get_tree().create_timer(death_delay).timeout
	queue_free()
