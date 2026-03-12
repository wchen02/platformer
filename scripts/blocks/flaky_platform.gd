extends StaticBody2D
## Platform that collapses shortly after the player steps on it.
## Uses a child Area2D (StepDetector) to detect when the player lands on top; then starts a timer and removes collision.

## Seconds after step before the platform collapses (collision disabled and pieces fall).
@export var collapse_delay: float = 0.1

var _collapse_timer: float = -1.0


func _ready() -> void:
	var area := _get_step_detector()
	if area:
		area.body_entered.connect(_on_body_entered)


func _get_step_detector() -> Area2D:
	for child in get_children():
		if child is Area2D:
			return child
	return null


func _on_body_entered(body: Node2D) -> void:
	if _collapse_timer >= 0.0:
		return
	if not body.is_in_group("player"):
		return
	_collapse_timer = 0.0


func _physics_process(delta: float) -> void:
	if _collapse_timer < 0.0:
		return
	_collapse_timer += delta
	if _collapse_timer >= collapse_delay:
		_collapse()
		set_physics_process(false)


func _collapse() -> void:
	collision_layer = 0
	collision_mask = 0
	var visual := _get_visual()
	if not visual or not visual.texture:
		queue_free()
		return
	var tex: Texture2D = visual.texture
	var piece_w := 48
	var piece_h := 48
	var num_pieces := 4
	var fall_duration := 0.45
	var piece_centers := [ -72, -24, 24, 72 ]
	visual.visible = false
	for i in num_pieces:
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2i(i * piece_w, 0, piece_w, piece_h)
		var piece := Sprite2D.new()
		piece.texture = atlas
		piece.centered = true
		piece.scale = visual.scale
		piece.position = Vector2(piece_centers[i], 0)
		add_child(piece)
		var drift := randf_range(-25, 25)
		var drop_y := randf_range(80, 130)
		var rot := randf_range(-PI * 0.6, PI * 0.6)
		var t := create_tween()
		t.set_ease(Tween.EASE_IN)
		t.set_trans(Tween.TRANS_QUAD)
		t.tween_property(piece, "position", piece.position + Vector2(drift, drop_y), fall_duration)
		t.parallel().tween_property(piece, "rotation", rot, fall_duration)
		t.parallel().tween_property(piece, "modulate:a", 0.0, fall_duration * 0.7).set_delay(fall_duration * 0.3)
	var finish_tween := create_tween()
	finish_tween.tween_interval(fall_duration + 0.05)
	finish_tween.tween_callback(queue_free)


func _get_visual() -> Sprite2D:
	for child in get_children():
		if child is Sprite2D:
			return child
	return null
