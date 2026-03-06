extends CharacterBody2D
## Mushroom power-up: moves horizontally, bounces off walls, gravity. Collect → player grows (big) or +score if already big.
## Per specs/02-characters-enemies.md §3.1.

const GRAVITY_AMOUNT := 2700.0
const MOVE_SPEED := 150.0
const COLLECT_SCORE_IF_BIG := 1000

@onready var collect_area: Area2D = $CollectArea

var _direction: float = 1.0  # 1 = right, -1 = left


func _ready() -> void:
	add_to_group("powerup")
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim:
		anim.sprite_frames = PlaceholderAnimations.build_mushroom_frames()
		if anim.sprite_frames.get_animation_names().size() > 0:
			anim.play(&"idle")
	if collect_area:
		collect_area.body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	velocity.y = move_toward(velocity.y, 1200.0, GRAVITY_AMOUNT * delta)
	velocity.x = _direction * MOVE_SPEED
	move_and_slide()
	_turn_at_wall()


func _turn_at_wall() -> void:
	for i in get_slide_collision_count():
		var n := get_slide_collision(i).get_normal()
		if abs(n.x) > 0.5:
			_direction = -sign(n.x)
			break


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if body.has_method("collect_mushroom"):
		body.collect_mushroom(self)
		GameManager.add_score(COLLECT_SCORE_IF_BIG)
		queue_free()
