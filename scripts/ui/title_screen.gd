extends Control
## Title screen. Press any key or Start → first level. Per specs/05-ui-audio.md §2.1.


func _ready() -> void:
	if AudioManager:
		AudioManager.play_bgm("title")


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		_start_game()
		get_viewport().set_input_as_handled()
	if event is InputEventJoypadButton and event.pressed:
		_start_game()
		get_viewport().set_input_as_handled()


func _start_game() -> void:
	GameManager.reset_for_new_game()
	var path: String = GameManager.LEVEL_LIST[0] if GameManager.LEVEL_LIST.size() > 0 else "res://scenes/world/level_1_1.tscn"
	get_tree().change_scene_to_file(path)
