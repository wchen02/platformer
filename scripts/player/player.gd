extends CharacterBody2D
## Player controller: movement, jump, gravity, world collision, stomp, enemy damage.
## Small state only for v1. See specs/01-mechanics-physics.md and specs/02-characters-enemies.md.

signal died

# Movement (spec 01: run 180-220, gravity 900-1100, jump -280 to -320, terminal 400-500)
@export var run_speed: float = 200.0
@export var acceleration: float = 1200.0
@export var air_acceleration_factor: float = 0.75
@export var gravity_amount: float = 1000.0
@export var jump_velocity: float = -300.0
@export var terminal_velocity: float = 450.0
@export var coyote_time: float = 0.12
## Head bump upward speed when hitting block from below (spec 01 §4.2).
@export var head_bump_velocity: float = -120.0
## Bounce upward when stomping an enemy (spec 02 §2.1).
@export var stomp_bounce_velocity: float = -220.0

var _coyote_timer: float = 0.0
var _facing_right: bool = true


func _physics_process(delta: float) -> void:
	# Gravity (spec 01 §2.3)
	if not is_on_floor():
		velocity.y = move_toward(velocity.y, terminal_velocity, gravity_amount * delta)
	else:
		_coyote_timer = coyote_time

	# Horizontal input
	var direction := Input.get_axis("ui_left", "ui_right")
	var accel := acceleration if is_on_floor() else acceleration * air_acceleration_factor
	if direction != 0:
		velocity.x = move_toward(velocity.x, direction * run_speed, accel * delta)
		_facing_right = direction > 0
	else:
		velocity.x = move_toward(velocity.x, 0, accel * delta)

	# Jump (spec 01 §2.2; coyote time for v1)
	if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_up"):
		if is_on_floor():
			velocity.y = jump_velocity
		elif _coyote_timer > 0:
			velocity.y = jump_velocity
			_coyote_timer = 0

	if not is_on_floor() and _coyote_timer > 0:
		_coyote_timer -= delta

	move_and_slide()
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
		if collider.has_method("stomped"):
			collider.stomped()
			velocity.y = stomp_bounce_velocity
		return
	return


func _check_head_bump() -> void:
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var n := col.get_normal()
		if n.y <= 0:
			continue
		var collider := col.get_collider()
		if collider != null and collider.has_method("head_bump"):
			collider.head_bump()
			velocity.y = head_bump_velocity
			break


func _check_enemy_damage() -> void:
	for i in get_slide_collision_count():
		var collider := get_slide_collision(i).get_collider()
		if collider == null or not collider.is_in_group("enemy"):
			continue
		if collider.has_method("is_defeated") and collider.is_defeated():
			continue
		# Koopa shell idle: kick shell instead of taking damage (spec 02 §2.3)
		if collider.has_method("is_shell_idle") and collider.is_shell_idle():
			if collider.has_method("kick_shell"):
				collider.kick_shell(self)
			return
		# Side contact with living enemy -> damage (spec 02 §2.1)
		died.emit()
		return
