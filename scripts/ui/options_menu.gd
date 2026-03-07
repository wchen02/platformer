extends CanvasLayer
## Options menu: volume, fullscreen; persist via GameManager. Per specs/05-ui-audio.md §2.4.
## Instance as overlay from title screen or pause menu; Back closes (queue_free).

const CONTROLS_SCENE := preload("res://scenes/ui/controls_screen.tscn")

@onready var volume_slider: HSlider = $PanelContainer/VBox/VolumeRow/VolumeSlider
@onready var music_slider: HSlider = $PanelContainer/VBox/MusicRow/MusicSlider
@onready var sfx_slider: HSlider = $PanelContainer/VBox/SFXRow/SFXSlider
@onready var fullscreen_check: CheckButton = $PanelContainer/VBox/FullscreenCheck
@onready var sound_test_btn: Button = $PanelContainer/VBox/SoundTestButton
@onready var controls_btn: Button = $PanelContainer/VBox/ControlsButton
@onready var back_btn: Button = $PanelContainer/VBox/BackButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	if volume_slider:
		volume_slider.value = (GameManager.get_volume_linear() * 100.0) if GameManager else 100.0
		volume_slider.value_changed.connect(_on_volume_changed)
	if music_slider:
		music_slider.value = (GameManager.get_volume_music_linear() * 100.0) if GameManager else 100.0
		music_slider.value_changed.connect(_on_volume_changed)
	if sfx_slider:
		sfx_slider.value = (GameManager.get_volume_sfx_linear() * 100.0) if GameManager else 100.0
		sfx_slider.value_changed.connect(_on_volume_changed)
	if fullscreen_check:
		fullscreen_check.button_pressed = GameManager.is_fullscreen() if GameManager else false
		fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	if sound_test_btn:
		sound_test_btn.pressed.connect(_on_sound_test_pressed)
	if controls_btn:
		controls_btn.pressed.connect(_on_controls_pressed)
	if back_btn:
		back_btn.pressed.connect(_on_back_pressed)


func _apply_and_save() -> void:
	if not GameManager:
		return
	var m := clampf(volume_slider.value / 100.0, 0.0, 1.0)
	var mus := clampf(music_slider.value / 100.0, 0.0, 1.0)
	var s := clampf(sfx_slider.value / 100.0, 0.0, 1.0)
	GameManager.apply_and_save_options(m, mus, s, GameManager.is_fullscreen())


func _on_volume_changed(_value: float) -> void:
	_apply_and_save()


func _on_fullscreen_toggled(on: bool) -> void:
	if GameManager:
		GameManager.apply_and_save_options(GameManager.get_volume_linear(), GameManager.get_volume_music_linear(), GameManager.get_volume_sfx_linear(), on)


func _on_sound_test_pressed() -> void:
	if AudioManager:
		AudioManager.play_sfx("coin")


func _on_controls_pressed() -> void:
	var ctrl: Node = CONTROLS_SCENE.instantiate()
	ctrl.process_mode = Node.PROCESS_MODE_INHERIT
	add_child(ctrl)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		for c in get_children():
			if c.name == "ControlsScreen":
				return
		_on_back_pressed()
		get_viewport().set_input_as_handled()

func _on_back_pressed() -> void:
	queue_free()
