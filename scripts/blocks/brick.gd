extends StaticBody2D
## Brick block: head bump bounces player. Break when player is big; add score. Per specs/01 §4.1, 02 §1.2.

const BRICK_SCORE := 50

func head_bump() -> void:
	# Bounce is applied by player. If player is big, break and add score (spec 02 §1.2).
	var bumper := _get_bumper()
	if bumper and bumper.has_method("is_big") and bumper.is_big():
		AudioManager.play_sfx("break")
		GameManager.add_score(BRICK_SCORE)
		queue_free()


func _get_bumper() -> Node2D:
	# Head bump is detected by player; we don't get a direct reference. Check for player in group.
	return get_tree().get_first_node_in_group("player") as Node2D
