extends CharacterBody2D
## Fire flower power-up: moves like mushroom, collect → player fire state (big if small); if already fire → 1-up or score.
## Per specs/02-characters-enemies.md §3.2.

const GRAVITY_AMOUNT := 2700.0
const MOVE_SPEED := 150.0

@onready var collect_area: Area2D = $CollectArea

var _direction: float = 1.0


func _ready() -> void:
	add_to_group("powerup")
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
	if body.has_method("collect_fire_flower"):
		body.collect_fire_flower(self)
		queue_free()
