extends Control
## Game over screen. Try Again = restart current level with default lives; Back to Title = main scene.
## Per specs/05-ui-audio.md §2.5.

@onready var try_again_btn: Button = $VBoxContainer/TryAgainButton
@onready var title_btn: Button = $VBoxContainer/TitleButton
@onready var high_score_label: Label = $VBoxContainer/HighScoreLabel


func _ready() -> void:
	if AudioManager:
		AudioManager.play_bgm("game_over")
	if high_score_label:
		high_score_label.text = "High Score: %d" % GameManager.high_score
	if try_again_btn:
		try_again_btn.pressed.connect(_on_try_again_pressed)
	if title_btn:
		title_btn.pressed.connect(_on_title_pressed)


func _on_try_again_pressed() -> void:
	GameManager.reset_for_new_game()
	var path := GameManager.current_level_path
	if path.is_empty():
		path = "res://scenes/world/level_1_1.tscn"
	get_tree().change_scene_to_file(path)


func _on_title_pressed() -> void:
	GameManager.reset_for_new_game()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
