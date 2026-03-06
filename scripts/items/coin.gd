extends Area2D
## Static coin: overlap to collect; add score and coin. Per specs/03-levels-world.md §3.1.

const COIN_SCORE := 200

func _ready() -> void:
	add_to_group("collectible")
	body_entered.connect(_on_body_entered)
	var anim := get_node_or_null("Visual") as AnimatedSprite2D
	if anim:
		anim.sprite_frames = PlaceholderAnimations.build_coin_frames()
		if anim.sprite_frames.get_animation_names().size() > 0:
			anim.play(&"spin")


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	GameManager.add_coin()
	GameManager.add_score(COIN_SCORE)
	AudioManager.play_sfx("coin")
	queue_free()
