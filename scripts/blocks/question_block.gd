extends StaticBody2D
## Question block: first hit spawns coin and score, then becomes used. Per specs/01 §4.1, 02 §3.5.

@onready var visual: Polygon2D = $Visual

var _used: bool = false

const USED_COLOR := Color(0.45, 0.35, 0.25, 1)
const COIN_SCORE := 200


func head_bump() -> void:
	if _used:
		return
	_used = true
	GameManager.add_coin()
	GameManager.add_score(COIN_SCORE)
	if visual:
		visual.color = USED_COLOR
