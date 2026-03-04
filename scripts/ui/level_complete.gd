extends CanvasLayer
## Level complete overlay: "WORLD X-X CLEAR", score, Next button. Per specs/05-ui-audio.md §2.6.

@onready var title_label: Label = $PanelContainer/VBox/TitleLabel
@onready var score_label: Label = $PanelContainer/VBox/ScoreLabel
@onready var next_button: Button = $PanelContainer/VBox/NextButton

## Display name for the level (e.g. "1-1" for "WORLD 1-1 CLEAR").
var world_name: String = ""
## Scene path to load when Next is pressed; if empty, reload current scene.
var next_path: String = ""
## Current level scene path (for reload when there is no next level).
var current_path: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	if title_label:
		if world_name.is_empty():
			title_label.text = "LEVEL CLEAR"
		else:
			title_label.text = "WORLD %s CLEAR" % world_name
	if score_label:
		score_label.text = "SCORE %d" % GameManager.score
	if next_button:
		next_button.pressed.connect(_on_next_pressed)


func _on_next_pressed() -> void:
	if next_path.is_empty():
		if not current_path.is_empty():
			get_tree().change_scene_to_file(current_path)
	else:
		get_tree().change_scene_to_file(next_path)
