extends Area2D
## Lakitu's thrown projectile: falls downward, damages player on contact.
## Per specs/02-characters-enemies.md §2.4 (Lakitu).

@export var fall_speed: float = 420.0

var _owner_enemy: Node = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta


func setup(owner_enemy: Node) -> void:
	_owner_enemy = owner_enemy


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("take_damage_from_enemy") and _owner_enemy != null:
			body.take_damage_from_enemy(_owner_enemy)
	queue_free()
