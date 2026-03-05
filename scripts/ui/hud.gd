extends CanvasLayer
## In-game HUD: lives, score, coins (and optional world) from GameManager.
## Per specs/05-ui-audio.md §1.

@onready var lives_label: Label = $MarginContainer/VBox/LivesLabel
@onready var score_label: Label = $MarginContainer/VBox/ScoreLabel
@onready var coins_label: Label = $MarginContainer/VBox/CoinsLabel
@onready var world_label: Label = $MarginContainer/VBox/WorldLabel
@onready var power_icon: Label = $MarginContainer/VBox/PowerStateRow/PowerIcon
@onready var shoot_hint: Label = $MarginContainer/VBox/PowerStateRow/ShootHint


func _ready() -> void:
	_update_lives(GameManager.lives)
	_update_score(GameManager.score)
	_update_coins(GameManager.coins)
	_update_world()
	GameManager.lives_changed.connect(_update_lives)
	GameManager.score_changed.connect(_update_score)
	GameManager.coins_changed.connect(_update_coins)


func _update_lives(value: int) -> void:
	if lives_label:
		lives_label.text = "LIVES × %d" % value


func _update_score(value: int) -> void:
	if score_label:
		score_label.text = "SCORE %d" % value


func _update_coins(value: int) -> void:
	if coins_label:
		coins_label.text = "COINS × %02d" % value


func _update_world() -> void:
	if world_label:
		var path := GameManager.current_level_path
		if path.is_empty():
			world_label.text = ""
			return
		var name_part := path.get_file().get_basename()
		if name_part.begins_with("level_"):
			var rest := name_part.substr(6)
			world_label.text = "WORLD %s" % rest.replace("_", "-")
		else:
			world_label.text = "LEVEL %s" % name_part


## Called when player power state changes (small/big/fire). Shows power icon and shoot hint when fire.
func set_power_state(state: String) -> void:
	if power_icon:
		match state:
			"small":
				power_icon.text = "POWER: Small"
			"big":
				power_icon.text = "POWER: Big"
			"fire":
				power_icon.text = "POWER: Fire"
			_:
				power_icon.text = "POWER: %s" % state
	if shoot_hint:
		shoot_hint.visible = (state == "fire")
