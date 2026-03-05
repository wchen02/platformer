extends StaticBody2D
## Brick block: head bump bounces player. Small Mario: brick cracks visually (Super Mario style).
## Big Mario: break and add score. Per specs/01 §4.1, 02 §1.2.
## Visual variant (0=default, 1=dark, 2=cracked) for level variety; -1 = random at runtime.

const BRICK_SCORE := 50

@export_range(-1, 2) var variant: int = -1  ## -1 = random, 0 = default, 1 = dark, 2 = cracked

const _TEX_DEFAULT := preload("res://assets/art/tiles/brick.png")
const _TEX_DARK := preload("res://assets/art/tiles/brick_dark.png")
const _TEX_CRACKED := preload("res://assets/art/tiles/brick_cracked.png")

var _cracked := false  ## True after small Mario has head-bumped once (show cracked texture).

func _ready() -> void:
	var v := variant
	if v < 0:
		v = randi() % 3
	_apply_variant(v)


func _apply_variant(v: int) -> void:
	var tex: Texture2D = _TEX_DEFAULT
	match v:
		1: tex = _TEX_DARK
		2: tex = _TEX_CRACKED
	var vis: Sprite2D = get_node_or_null("Visual")
	if vis:
		vis.texture = tex


func head_bump() -> void:
	# Bounce is applied by player. Big: break and add score. Small: crack visually (spec 02 §1.2).
	var bumper := _get_bumper()
	if bumper and bumper.has_method("is_big") and bumper.is_big():
		AudioManager.play_sfx("break")
		GameManager.add_score(BRICK_SCORE)
		queue_free()
		return
	# Small Mario: switch to cracked texture on first bump (Super Mario style).
	if not _cracked:
		_cracked = true
		var vis: Sprite2D = get_node_or_null("Visual")
		if vis:
			vis.texture = _TEX_CRACKED


func _get_bumper() -> Node2D:
	# Head bump is detected by player; we don't get a direct reference. Check for player in group.
	return get_tree().get_first_node_in_group("player") as Node2D
