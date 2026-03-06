extends CharacterBody2D
## Piranha Plant: emerges from pipe on timer; fireball or stomp kills. Damages player on contact when up.
## Four-phase cycle (Super Mario style): HIDDEN -> EMERGING -> UP -> HIDING -> repeat.
## Per specs/02-characters-enemies.md §2.4 (Piranha Plant).

enum State {
	HIDDEN,
	EMERGING,
	UP,
	HIDING
}

@export var emerge_height: float = 32.0
## Seconds the plant stays visible at the top before going down.
@export var up_duration: float = 2.0
## Seconds to stay hidden (in pipe) before each emerge (after first cycle).
@export var hide_duration: float = 0.5
## Seconds to stay hidden before first emerge.
@export var initial_hide_time: float = 0.5
## Duration of the animation from pipe to top.
@export var emerge_anim_duration: float = 0.3
## Duration of the animation from top to pipe.
@export var hide_anim_duration: float = 0.3
@export var stomp_score: int = 100
@export var death_delay: float = 0.3

var _y_hidden: float = 0.0
var _y_emerged: float = 0.0
var _state: State = State.HIDDEN
var _timer: float = 0.0
var _dead: bool = false


func _ready() -> void:
	add_to_group("enemy")
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim:
		anim.sprite_frames = PlaceholderAnimations.build_piranha_frames()
		if anim.sprite_frames.get_animation_names().size() > 0:
			anim.play(&"idle")
	_scale_visual_to_collision()
	_y_emerged = global_position.y
	_y_hidden = _y_emerged + emerge_height
	global_position.y = _y_hidden
	_state = State.HIDDEN
	_timer = initial_hide_time
	_set_collision_enabled(false)


func _scale_visual_to_collision() -> void:
	var vis := get_node_or_null("Visual") as Node2D
	var col := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if not vis or not col or not col.shape is RectangleShape2D:
		return
	var col_size := (col.shape as RectangleShape2D).size
	var frame_size := Vector2(48, 96)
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


func _set_collision_enabled(enabled: bool) -> void:
	set_collision_layer_value(3, enabled)
	set_collision_mask_value(0, enabled)
	set_collision_mask_value(4, enabled)


func _physics_process(delta: float) -> void:
	if _dead:
		return
	velocity = Vector2.ZERO
	_timer -= delta

	match _state:
		State.HIDDEN:
			global_position.y = _y_hidden
			if _timer <= 0:
				_state = State.EMERGING
				_timer = emerge_anim_duration

		State.EMERGING:
			var t_emerge := 1.0 - (_timer / emerge_anim_duration) if emerge_anim_duration > 0 else 1.0
			global_position.y = lerpf(_y_hidden, _y_emerged, t_emerge)
			if _timer <= 0:
				_state = State.UP
				_timer = up_duration
				_set_collision_enabled(true)

		State.UP:
			global_position.y = _y_emerged
			_check_overlap_player()
			if _timer <= 0:
				_state = State.HIDING
				_timer = hide_anim_duration
				_set_collision_enabled(false)

		State.HIDING:
			var t_hide := 1.0 - (_timer / hide_anim_duration) if hide_anim_duration > 0 else 1.0
			global_position.y = lerpf(_y_emerged, _y_hidden, t_hide)
			if _timer <= 0:
				_state = State.HIDDEN
				_timer = hide_duration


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


## Called by player stomp or fireball/shell. Only kill when fully up.
func stomped() -> void:
	if _dead:
		return
	if _state != State.UP:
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
	if _state == State.UP:
		stomped()
