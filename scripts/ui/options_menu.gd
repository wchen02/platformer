extends CanvasLayer
## Options menu: volume, fullscreen; persist via GameManager. Per specs/05-ui-audio.md §2.4.
## Instance as overlay from title screen or pause menu; Back closes (queue_free).

@onready var volume_slider: HSlider = $PanelContainer/VBox/VolumeRow/VolumeSlider
@onready var fullscreen_check: CheckButton = $PanelContainer/VBox/FullscreenCheck
@onready var back_btn: Button = $PanelContainer/VBox/BackButton


func _ready() -> void:
	# When parent is PauseMenu, inherit PROCESS_MODE_WHEN_PAUSED; else run always (e.g. title)
	process_mode = Node.PROCESS_MODE_INHERIT
	if volume_slider:
		volume_slider.value = (GameManager.get_volume_linear() * 100.0) if GameManager else 100.0
		volume_slider.value_changed.connect(_on_volume_changed)
	if fullscreen_check:
		fullscreen_check.button_pressed = GameManager.is_fullscreen() if GameManager else false
		fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	if back_btn:
		back_btn.pressed.connect(_on_back_pressed)


func _on_volume_changed(value: float) -> void:
	if GameManager:
		var linear := clampf(value / 100.0, 0.0, 1.0)
		GameManager.apply_and_save_options(linear, GameManager.is_fullscreen())


func _on_fullscreen_toggled(on: bool) -> void:
	if GameManager:
		GameManager.apply_and_save_options(GameManager.get_volume_linear(), on)


func _on_back_pressed() -> void:
	queue_free()
