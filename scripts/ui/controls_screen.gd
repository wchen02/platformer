extends CanvasLayer
## Read-only keyboard mapping screen. Lists action names and their bound keys from InputMap.
## Opened from Pause or Options; Back closes (queue_free). Per specs/05-ui-audio.md §2.4 Controls.

const ACTIONS: Array[Dictionary] = [
	{"action": "ui_left", "label": "Move Left"},
	{"action": "ui_right", "label": "Move Right"},
	{"action": "ui_up", "label": "Move Up / Jump"},
	{"action": "ui_accept", "label": "Jump / Accept"},
	{"action": "ui_cancel", "label": "Pause / Back"},
	{"action": "shoot", "label": "Shoot (Fire)"},
]

@onready var list_container: VBoxContainer = $PanelContainer/VBox/ScrollContainer/KeyList
@onready var back_btn: Button = $PanelContainer/VBox/BackButton


func _ready() -> void:
	_populate_list()
	if back_btn:
		back_btn.pressed.connect(_on_back_pressed)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()


func _populate_list() -> void:
	if not list_container:
		return
	for c in list_container.get_children():
		c.queue_free()
	for item in ACTIONS:
		var action_name: String = item.action
		var display_name: String = item.get("label", action_name)
		if not InputMap.has_action(action_name):
			continue
		var keys_text := _format_action_keys(action_name)
		var row := HBoxContainer.new()
		row.set_meta("_skip_save", true)
		var action_label := Label.new()
		action_label.set_meta("_skip_save", true)
		action_label.text = display_name
		action_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var keys_label := Label.new()
		keys_label.set_meta("_skip_save", true)
		keys_label.text = keys_text
		keys_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(action_label)
		row.add_child(keys_label)
		list_container.add_child(row)


func _format_action_keys(action_name: String) -> String:
	var events: Array = InputMap.action_get_events(action_name)
	var parts: Array[String] = []
	for ev in events:
		if ev is InputEventKey:
			parts.append(ev.as_text())
		elif ev is InputEventJoypadButton:
			parts.append("Gamepad " + str(ev.button_index))
		elif ev is InputEventJoypadMotion:
			parts.append("Joy " + str(ev.axis))
	if parts.is_empty():
		return "—"
	return ", ".join(parts)


func _on_back_pressed() -> void:
	queue_free()
