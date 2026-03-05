extends Control
## Title screen. Press any key or Start → first level; Options → options menu. Per specs/05-ui-audio.md §2.1, §2.4.


const OPTIONS_SCENE := preload("res://scenes/ui/options_menu.tscn")
const LEVEL_SELECT_PATH := "res://scenes/ui/level_select.tscn"


func _ready() -> void:
	if AudioManager:
		AudioManager.play_bgm("title")
	var level_btn: Button = $VBoxContainer/LevelSelectButton
	if level_btn:
		level_btn.pressed.connect(_on_level_select_pressed)
	var opts_btn: Button = $VBoxContainer/OptionsButton
	if opts_btn:
		opts_btn.pressed.connect(_on_options_pressed)


func _on_level_select_pressed() -> void:
	get_tree().change_scene_to_file(LEVEL_SELECT_PATH)


func _input(event: InputEvent) -> void:
	if has_node("OptionsMenu"):
		return
	var viewport := get_viewport()
	if not viewport:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		_start_game()
		viewport.set_input_as_handled()
	if event is InputEventJoypadButton and event.pressed:
		_start_game()
		viewport.set_input_as_handled()


func _on_options_pressed() -> void:
	var opt: Node = OPTIONS_SCENE.instantiate()
	add_child(opt)


func _start_game() -> void:
	GameManager.reset_for_new_game()
	var path: String = GameManager.LEVEL_LIST[0] if GameManager.LEVEL_LIST.size() > 0 else "res://scenes/world/level_1_1.tscn"
	get_tree().change_scene_to_file(path)
