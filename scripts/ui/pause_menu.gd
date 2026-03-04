extends CanvasLayer
## Pause menu. Resume / Restart Level / Quit to Title. Per specs/05-ui-audio.md §2.3.
## Root has process_mode = PROCESS_MODE_WHEN_PAUSED so it receives input while tree is paused.

const TITLE_SCREEN_PATH := "res://scenes/ui/title_screen.tscn"

@onready var resume_btn: Button = $PanelContainer/VBox/ResumeButton
@onready var restart_btn: Button = $PanelContainer/VBox/RestartButton
@onready var quit_btn: Button = $PanelContainer/VBox/QuitButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	visible = false
	if resume_btn:
		resume_btn.pressed.connect(_on_resume_pressed)
	if restart_btn:
		restart_btn.pressed.connect(_on_restart_pressed)
	if quit_btn:
		quit_btn.pressed.connect(_on_quit_pressed)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_resume_pressed()
		get_viewport().set_input_as_handled()


func _on_resume_pressed() -> void:
	get_tree().paused = false
	visible = false


func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCREEN_PATH)
