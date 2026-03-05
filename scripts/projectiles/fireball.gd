extends Area2D
## Fireball: moves horizontally, kills enemies on contact, removed on world hit.
## Per specs/01-mechanics-physics.md §5 and specs/02-characters-enemies.md §2.1.

@export var speed: float = 960.0
@export var fireball_score: int = 100

var _direction: float = 1.0  # 1 = right, -1 = left


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position.x += _direction * speed * delta


func setup(dir: float) -> void:
	_direction = 1.0 if dir >= 0 else -1.0


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		if body.has_method("is_defeated") and body.is_defeated():
			pass
		elif body.has_method("hit_by_fireball"):
			body.hit_by_fireball()
			GameManager.add_score(fireball_score)
		elif body.has_method("stomped"):
			body.stomped()
			GameManager.add_score(fireball_score)
	# Hit world or enemy: remove fireball
	queue_free()
