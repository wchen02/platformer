extends Area2D
## Checkpoint area: level script connects body_entered and sets respawn position.
## Per specs/03-levels-world.md: optional checkpoint for longer levels.

func _ready() -> void:
	add_to_group("checkpoint")
