extends CharacterBody2D
## Player controller: movement, jump, gravity, world collision, stomp, enemy damage, small/big state.
## See specs/01-mechanics-physics.md and specs/02-characters-enemies.md.

signal died
signal power_changed(state: String)

# Movement (spec 01; 3x scale: run/gravity/jump scaled so gameplay matches 3x world)
@export var run_speed: float = 600.0
@export var acceleration: float = 3600.0
@export var air_acceleration_factor: float = 0.75
@export var gravity_amount: float = 3000.0
@export var jump_velocity: float = -900.0
@export var terminal_velocity: float = 1350.0
@export var coyote_time: float = 0.12
## Jump buffer: if jump pressed slightly before landing, queue one jump (spec 01 §2.2; quality gate E#1).
@export var jump_buffer_time: float = 0.1
## Invincibility duration after respawn or power-down (spec 01 §9; quality gate E#2).
@export var invincibility_duration: float = 2.5
## Head bump upward speed when hitting block from below (spec 01 §4.2).
@export var head_bump_velocity: float = -360.0
## Bounce upward when stomping an enemy (spec 02 §2.1).
@export var stomp_bounce_velocity: float = -660.0
## World Y the camera stays at (view does not move up/down when jumping). Kept below spawn so player and map stay visible below center. Level can override.
@export var camera_fixed_world_y: float = 720.0
## Horizontal dead zone: camera only follows when player is this many pixels from camera center (spec 01 §3).
@export var camera_dead_zone_x: float = 40.0

var _coyote_timer: float = 0.0
## Camera center X in world space; only updated when player leaves dead zone.
var _camera_world_x: float = 0.0
var _camera_world_x_initialized: bool = false
var _jump_buffer_timer: float = 0.0
## When > 0, enemy contact does not damage (respawn/hit invincibility; quality gate E#2).
var _invincibility_timer: float = 0.0
## Blink toggle for post-hit/spawn invincibility (star-like yellowish flash); 0.2 s per flip.
var _invincibility_blink_timer: float = 0.0
var _facing_right: bool = true
## "small", "big", or "fire" per spec 02 §1.2; fire can shoot fireballs.
var _power_state: String = "small"
## Star invincibility duration (spec 02 §3.3: 10–15 s); when > 0, enemy contact hurts enemy.
const STAR_DURATION := 15.0
var _star_timer: float = 0.0
var _star_flash_timer: float = 0.0
## Max fireballs on screen (spec 01 §5).
const MAX_FIREBALLS := 2
var _fireball_count: int = 0
var _fireball_scene: PackedScene = preload("res://scenes/projectiles/fireball.tscn")
## Last collider we triggered head_bump on; prevents re-triggering every frame while stuck under block (Super Mario: one bounce per hit).
var _last_head_bump_collider: Object = null
## Crouch on ground for pipes (spec 01 §2.1, 02 §1.3). When true, horizontal movement disabled; warp pipes use is_crouching().
var _crouching: bool = false
## Climbing beanstalk/vine: when true, up/down moves on vine and gravity is disabled (Super Mario–style beanstalk).
var _climbing: bool = false
var _climb_speed: float = 280.0
var _climb_vine_x: float = 0.0
## After jumping off the vine, beanstalk must not re-apply climbing for this long (seconds).
var _jump_off_vine_cooldown: float = 0.0


func _ready() -> void:
	_update_visual_for_state()


func _physics_process(delta: float) -> void:
	# Jump-off-vine cooldown: beanstalk must not re-attach during this time
	if _jump_off_vine_cooldown > 0:
		_jump_off_vine_cooldown -= delta
		if _jump_off_vine_cooldown < 0:
			_jump_off_vine_cooldown = 0
	# Jump buffer consume: decrement each frame (quality gate E#1)
	if _jump_buffer_timer > 0:
		_jump_buffer_timer -= delta
		if _jump_buffer_timer < 0:
			_jump_buffer_timer = 0
	# Invincibility timer (quality gate E#2)
	if _invincibility_timer > 0:
		_invincibility_timer -= delta
		if _invincibility_timer < 0:
			_invincibility_timer = 0
		# Blink during post-hit/spawn invincibility like star so user knows they're invincible (spec 02)
		_invincibility_blink_timer -= delta
		if _invincibility_blink_timer <= 0:
			_invincibility_blink_timer = 0.2  # Same interval as star flash
			var vis := get_node_or_null("Visual") as CanvasItem
			if vis and _star_timer <= 0:
				# Same yellowish flash as star (1.2, 1.2, 0.5) vs WHITE
				vis.modulate = Color(1.2, 1.2, 0.5) if is_equal_approx(vis.modulate.g, 1.0) else Color.WHITE
	else:
		# Restore normal modulate when not in star flash and not in post-hit invincibility blink
		if _star_timer <= 0 and _invincibility_timer <= 0:
			var vis := get_node_or_null("Visual") as CanvasItem
			if vis and vis.modulate != Color.WHITE:
				vis.modulate = Color.WHITE

	# Climbing beanstalk/vine: up/down = climb (ui_up = climb up), jump action (ui_accept) = jump off.
	if _climbing:
		if Input.is_action_just_pressed("ui_accept"):
			set_climbing(false)
			velocity.y = jump_velocity
			_jump_off_vine_cooldown = 0.25
			AudioManager.play_sfx("jump")
		else:
			var climb_dir := Input.get_axis("ui_down", "ui_up")  # ui_up = -1 (climb up), ui_down = +1 (climb down)
			velocity.y = -climb_dir * _climb_speed if climb_dir != 0 else 0.0
			velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
			global_position.x = move_toward(global_position.x, _climb_vine_x, _climb_speed * delta)
			move_and_slide()
			var anim := get_node_or_null("Visual") as AnimatedSprite2D
			if anim and anim.sprite_frames and anim.sprite_frames.get_animation_names().size() > 0:
				anim.flip_h = not _facing_right
				anim.play("idle" if abs(velocity.y) < 1.0 else "run")
			var cam := get_node_or_null("Camera2D") as Node2D
			if cam:
				if not _camera_world_x_initialized:
					_camera_world_x = global_position.x
					_camera_world_x_initialized = true
				if abs(global_position.x - _camera_world_x) > camera_dead_zone_x:
					_camera_world_x = global_position.x
				cam.position.x = _camera_world_x - global_position.x
				cam.position.y = camera_fixed_world_y - global_position.y
			return

	# Gravity (spec 01 §2.3); variable jump height: reduced gravity while rising and jump held (spec 01 §2.2; quality gate E#3)
	var grav_scale := 1.0
	if not is_on_floor() and velocity.y < 0 and (Input.is_action_pressed("ui_accept") or Input.is_action_pressed("ui_up")):
		grav_scale = 0.5
	if not is_on_floor():
		velocity.y = move_toward(velocity.y, terminal_velocity, gravity_amount * grav_scale * delta)
	else:
		_coyote_timer = coyote_time

	# Crouch (spec 01 §5, 02 §1.3): hold down on ground for pipes; release or in air clears.
	if is_on_floor():
		if Input.is_action_pressed("ui_down"):
			_crouching = true
		else:
			_crouching = false
	else:
		_crouching = false

	# Horizontal input (disabled while crouching — spec "disable run")
	var direction := 0.0 if _crouching else Input.get_axis("ui_left", "ui_right")
	var accel := acceleration if is_on_floor() else acceleration * air_acceleration_factor
	if direction != 0:
		velocity.x = move_toward(velocity.x, direction * run_speed, accel * delta)
		_facing_right = direction > 0
	else:
		velocity.x = move_toward(velocity.x, 0, accel * delta)

	# Jump (spec 01 §2.2; coyote time + jump buffer — quality gate E#1)
	if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_up"):
		if is_on_floor():
			velocity.y = jump_velocity
			AudioManager.play_sfx("jump")
		elif _coyote_timer > 0:
			velocity.y = jump_velocity
			_coyote_timer = 0
			AudioManager.play_sfx("jump")
		else:
			_jump_buffer_timer = jump_buffer_time
	# Consume jump buffer when landing
	if is_on_floor() and _jump_buffer_timer > 0:
		velocity.y = jump_velocity
		_jump_buffer_timer = 0
		AudioManager.play_sfx("jump")

	if not is_on_floor() and _coyote_timer > 0:
		_coyote_timer -= delta

	# Shoot (spec 02 §1.3, §3.2): fire state only, limit 2
	if _power_state == "fire" and Input.is_action_just_pressed("shoot"):
		_try_shoot()
	# Star invincibility timer (spec 02 §3.3)
	if _star_timer > 0:
		_star_timer -= delta
		_star_flash_timer -= delta
		if _star_flash_timer <= 0:
			_star_flash_timer = 0.2
			var vis := get_node_or_null("Visual") as CanvasItem
			if vis:
				vis.modulate = Color(1.2, 1.2, 0.5) if is_equal_approx(vis.modulate.g, 1.0) else Color.WHITE
	else:
		# Only restore WHITE when not in post-hit invincibility (that block owns the blink)
		var vis := get_node_or_null("Visual") as CanvasItem
		if vis and vis.modulate != Color.WHITE and _invincibility_timer <= 0:
			vis.modulate = Color.WHITE
	move_and_slide()
	# Update animation when using AnimatedSprite2D (spec 02 §1.4: idle, run, jump, crouch)
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim and anim.sprite_frames and anim.sprite_frames.get_animation_names().size() > 0:
		anim.flip_h = not _facing_right
		if not is_on_floor():
			anim.play("jump")
		elif _crouching and anim.sprite_frames.has_animation("crouch"):
			anim.play("crouch")
		elif abs(velocity.x) > 10.0:
			anim.play("run")
		else:
			anim.play("idle")
	# Flip Sprite2D when using static texture
	var spr := get_node_or_null("Visual") as Sprite2D
	if spr and not anim:
		spr.flip_h = not _facing_right
	# Keep camera world Y fixed; horizontal dead zone so small movements don't jitter (spec 01 §3)
	var cam := get_node_or_null("Camera2D") as Node2D
	if cam:
		if not _camera_world_x_initialized:
			_camera_world_x = global_position.x
			_camera_world_x_initialized = true
		if abs(global_position.x - _camera_world_x) > camera_dead_zone_x:
			_camera_world_x = global_position.x
		cam.position.x = _camera_world_x - global_position.x
		cam.position.y = camera_fixed_world_y - global_position.y
	_check_stomp()
	_check_head_bump()
	_check_enemy_damage()


func _check_stomp() -> void:
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var n := col.get_normal()
		# Stomp: hit from above (surface normal points up), moving down
		if n.y >= 0:
			continue
		var collider := col.get_collider()
		if collider == null or not collider.is_in_group("enemy"):
			continue
		if collider.has_method("is_defeated") and collider.is_defeated():
			continue
		# Spiny and similar: stomp does not kill, hurts player (spec 02 §2.4)
		if collider.has_method("is_stomp_proof") and collider.is_stomp_proof():
			continue
		if collider.has_method("stomped"):
			collider.stomped()
			velocity.y = stomp_bounce_velocity
			AudioManager.play_sfx("stomp")
		return
	return


func _check_head_bump() -> void:
	var found_ceiling_head_bump := false
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var n := col.get_normal()
		var collider := col.get_collider()
		if n.y <= 0:
			continue
		if collider != null and collider.has_method("head_bump"):
			found_ceiling_head_bump = true
			if collider == _last_head_bump_collider:
				break
			_last_head_bump_collider = collider
			collider.head_bump()
			velocity.y = head_bump_velocity
			AudioManager.play_sfx("bump")
			break
	if not found_ceiling_head_bump:
		_last_head_bump_collider = null


func _check_enemy_damage() -> void:
	for i in get_slide_collision_count():
		var collider := get_slide_collision(i).get_collider()
		if collider == null or not collider.is_in_group("enemy"):
			continue
		take_damage_from_enemy(collider)
		return
	return


## Called when an enemy contacts the player (from player slide or from enemy slide). Handles invincibility, star, shell kick, power-down, death.
func take_damage_from_enemy(enemy: Node) -> void:
	if enemy == null or not enemy.is_in_group("enemy"):
		return
	if enemy.has_method("is_defeated") and enemy.is_defeated():
		return
	# Star invincibility: enemy contact hurts enemy (spec 02 §3.3)
	if _star_timer > 0:
		if enemy.has_method("hit_by_fireball"):
			enemy.hit_by_fireball()
		return
	# Respawn/hit invincibility: no damage (quality gate E#2)
	if _invincibility_timer > 0:
		return
	# Koopa shell idle: kick shell instead of taking damage (spec 02 §2.3)
	if enemy.has_method("is_shell_idle") and enemy.is_shell_idle():
		if enemy.has_method("kick_shell"):
			enemy.kick_shell(self)
		return
	# Side contact with living enemy -> damage or power-down (spec 02 §2.1; quality gate E#2)
	if is_big() or is_fire():
		_power_down()
		return
	died.emit()


func is_big() -> bool:
	return _power_state == "big" or _power_state == "fire"


func is_fire() -> bool:
	return _power_state == "fire"


## Current power state for HUD/subworld (e.g. when reparenting into pipe subworld).
func get_power_state() -> String:
	return _power_state


## True when player is holding down on ground (for warp pipe entrance). Spec 01 §5, 02 §1.3.
func is_crouching() -> bool:
	return _crouching


## Beanstalk/vine climbing: when enabled, up/down moves on vine and gravity is disabled. vine_x centers the player on the vine.
func set_climbing(enabled: bool, climb_speed: float = 280.0, vine_x: float = 0.0) -> void:
	_climbing = enabled
	_climb_speed = climb_speed
	_climb_vine_x = vine_x
	if not enabled:
		velocity.y = 0.0


func is_climbing() -> bool:
	return _climbing


func get_jump_off_vine_cooldown() -> float:
	return _jump_off_vine_cooldown


## Called by fire flower when collected. Fire state (big if small); if already fire → 1-up (spec 02 §3.2).
func collect_fire_flower(_flower: Node) -> void:
	if _power_state == "fire":
		GameManager.lives += 1
		AudioManager.play_sfx("1up")
		return
	GameManager.add_score(1000)  # First fire flower collect (quality gate; spec 02 power-up 1000)
	AudioManager.play_sfx("powerup")
	if _power_state == "small":
		_apply_big_collision_and_visual()
	_power_state = "fire"
	_update_visual_for_state()
	power_changed.emit("fire")


func _try_shoot() -> void:
	if _fireball_count >= MAX_FIREBALLS:
		return
	var level := get_tree().current_scene
	if not level:
		return
	var ball: Node2D = _fireball_scene.instantiate()
	level.add_child(ball)
	ball.global_position = global_position + Vector2(12 * (1 if _facing_right else -1), 0)
	if ball.has_method("setup"):
		ball.setup(1.0 if _facing_right else -1.0, is_big())
	_fireball_count += 1
	ball.tree_exiting.connect(_on_fireball_gone)
	AudioManager.play_sfx("shoot")


func _on_fireball_gone() -> void:
	_fireball_count = maxi(0, _fireball_count - 1)


## Called by star when collected. Temporary invincibility; enemy contact hurts enemy (spec 02 §3.3).
func collect_star(_star_node: Node) -> void:
	_star_timer = STAR_DURATION
	_star_flash_timer = 0.0
	AudioManager.play_sfx("powerup")


## Called by mushroom when collected. Grow to big if small; if already big, caller gives score (spec 02 §3.1).
func collect_mushroom(_mushroom: Node) -> void:
	AudioManager.play_sfx("powerup")
	if _power_state == "big":
		return
	_power_state = "big"
	_apply_big_collision_and_visual()
	power_changed.emit("big")


## Updates AnimatedSprite2D to match _power_state: small (48x48), big/fire (96x96, 2x size). Spec 02 §1.2.
## Offsets Visual so sprite feet align with collision bottom (uses actual collision shape height).
func _update_visual_for_state() -> void:
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if not anim:
		return
	anim.sprite_frames = PlaceholderAnimations.build_player_frames(_power_state)
	if anim.sprite_frames.get_animation_names().size() > 0:
		anim.play(&"idle")
	anim.scale = Vector2(1.0, 1.0)
	# Align sprite bottom with collision bottom: offset so sprite bottom = collision bottom.
	var collision_h: float = 48.0
	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node and shape_node.shape is RectangleShape2D:
		collision_h = (shape_node.shape as RectangleShape2D).size.y
	var sprite_h: float = 48.0 if _power_state == "small" else 96.0
	anim.position.y = (collision_h / 2.0) - (sprite_h / 2.0)


func _apply_big_collision_and_visual() -> void:
	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node and shape_node.shape is RectangleShape2D:
		(shape_node.shape as RectangleShape2D).size = Vector2(14, 32)
	_update_visual_for_state()


## Called on respawn; reset to small state (spec 02 §1.5).
func reset_to_small() -> void:
	_star_timer = 0.0
	var vis := get_node_or_null("Visual") as CanvasItem
	if vis:
		vis.modulate = Color.WHITE
	if _power_state == "small":
		return
	_power_state = "small"
	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node and shape_node.shape is RectangleShape2D:
		(shape_node.shape as RectangleShape2D).size = Vector2(14, 16)
	_update_visual_for_state()
	power_changed.emit("small")


## Start invincibility after respawn or power-down (spec 01 §9; quality gate E#2).
func start_invincibility() -> void:
	_invincibility_timer = invincibility_duration
	_invincibility_blink_timer = 0.0  # Start star-like blink on next frame


## Power-down on hit when big/fire: become small and brief invincibility (spec 02 §1.2; quality gate E#7).
func _power_down() -> void:
	start_invincibility()
	reset_to_small()
