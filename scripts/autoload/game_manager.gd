extends Node
## GameManager autoload: lives, score, coins; level flow and game over.
## Per specs/04-technical-godot.md §6 and specs/05-ui-audio.md §2.5.

signal level_started(level_id: String)
signal level_completed(level_id: String)
signal game_over()
signal life_lost()
signal score_changed(new_score: int)
signal coins_changed(new_count: int)
signal lives_changed(new_lives: int)

const DEFAULT_LIVES := 3

## Ordered level scene paths for progression (specs/03-levels-world.md §1.2).
const LEVEL_LIST: Array[String] = [
	"res://scenes/world/level_1_1.tscn",
	"res://scenes/world/level_1_2.tscn",
]

var lives: int = DEFAULT_LIVES:
	set(v):
		lives = maxi(0, v)
		lives_changed.emit(lives)

var score: int = 0:
	set(v):
		score = maxi(0, v)
		score_changed.emit(score)

var coins: int = 0:
	set(v):
		coins = maxi(0, v)
		coins_changed.emit(coins)

## Current level scene path (e.g. for "Try Again" on game over).
var current_level_path: String = ""


func _ready() -> void:
	pass


## Call when player dies. Returns false if game over (lives reached 0), true if respawn allowed.
func subtract_life() -> bool:
	if lives <= 0:
		return false
	lives -= 1
	life_lost.emit()
	lives_changed.emit(lives)
	if lives <= 0:
		game_over.emit()
		if get_tree():
			get_tree().call_deferred("change_scene_to_file", "res://scenes/ui/game_over.tscn")
		return false
	return true


func add_score(value: int) -> void:
	score += value


func add_coin() -> void:
	coins += 1
	if coins >= 100:
		coins = 0
		lives += 1
		AudioManager.play_sfx("1up")
		lives_changed.emit(lives)


## Reset lives/score/coins for new game or try again. Keeps current_level_path if set.
func reset_for_new_game() -> void:
	lives = DEFAULT_LIVES
	score = 0
	coins = 0
	lives_changed.emit(lives)
	score_changed.emit(score)
	coins_changed.emit(coins)


## Set current level path when entering a level (so game over can retry).
func set_current_level(path: String) -> void:
	current_level_path = path


## Returns the next level path in LEVEL_LIST, or empty string if current is last or not in list.
func get_next_level_path(current_path: String) -> String:
	var idx := -1
	for i in LEVEL_LIST.size():
		if LEVEL_LIST[i] == current_path:
			idx = i
			break
	if idx < 0 or idx >= LEVEL_LIST.size() - 1:
		return ""
	return LEVEL_LIST[idx + 1]
