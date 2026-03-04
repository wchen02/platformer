extends Node2D
## Checkpoint marker: invisible, no collision. Level triggers on progress (player x passes this x).
## Per specs/03-levels-world.md: optional checkpoint for longer levels.

func _ready() -> void:
	add_to_group("checkpoint")
