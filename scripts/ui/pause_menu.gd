extends CanvasLayer
## Pause menu. Resume / Restart Level / Options / Quit to Title. Per specs/05-ui-audio.md §2.3, §2.4.

const TITLE_SCREEN_PATH := "res://scenes/ui/title_screen.tscn"
const LEVEL_SELECT_PATH := "res://scenes/ui/level_select.tscn"
const OPTIONS_SCENE := preload("res://scenes/ui/options_menu.tscn")
const CONTROLS_SCENE := preload("res://scenes/ui/controls_screen.tscn")

@onready var resume_btn: Button = $PanelContainer/VBox/ResumeButton
@onready var restart_btn: Button = $PanelContainer/VBox/RestartButton
@onready var level_select_btn: Button = $PanelContainer/VBox/LevelSelectButton
@onready var options_btn: Button = $PanelContainer/VBox/OptionsButton
@onready var controls_btn: Button = $PanelContainer/VBox/ControlsButton
@onready var quit_btn: Button = $PanelContainer/VBox/QuitButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	visible = false
	if resume_btn:
		resume_btn.pressed.connect(_on_resume_pressed)
	if restart_btn:
		restart_btn.pressed.connect(_on_restart_pressed)
	if level_select_btn:
		level_select_btn.pressed.connect(_on_level_select_pressed)
	if options_btn:
		options_btn.pressed.connect(_on_options_pressed)
	if controls_btn:
		controls_btn.pressed.connect(_on_controls_pressed)
	if quit_btn:
		quit_btn.pressed.connect(_on_quit_pressed)


func _has_submenu_open() -> bool:
	for c in get_children():
		if c is CanvasLayer and c.name in ["OptionsMenu", "ControlsScreen"]:
			return true
	return false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _has_submenu_open():
			return
		_on_resume_pressed()
		get_viewport().set_input_as_handled()


func _on_resume_pressed() -> void:
	if AudioManager:
		AudioManager.set_bgm_ducked(false)
	if GameManager:
		GameManager.reapply_audio_options()
	get_tree().paused = false
	visible = false


func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_level_select_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(LEVEL_SELECT_PATH)


func _on_options_pressed() -> void:
	var opt: Node = OPTIONS_SCENE.instantiate()
	opt.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	add_child(opt)


func _on_controls_pressed() -> void:
	var ctrl: Node = CONTROLS_SCENE.instantiate()
	ctrl.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	add_child(ctrl)


func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCREEN_PATH)
