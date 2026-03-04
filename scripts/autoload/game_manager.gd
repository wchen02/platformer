extends Node
## GameManager autoload: lives, score, coins; level flow and game over.
## Per specs/04-technical-godot.md §6 and specs/05-ui-audio.md §2.5, §6 Persistence.

signal level_started(level_id: String)
signal level_completed(level_id: String)
signal game_over()
signal life_lost()
signal score_changed(new_score: int)
signal coins_changed(new_count: int)
signal lives_changed(new_lives: int)
signal high_score_changed(new_high_score: int)

const DEFAULT_LIVES := 3
const SAVE_PATH := "user://save.cfg"

## Ordered level scene paths for progression (specs/03-levels-world.md §1.2).
const LEVEL_LIST: Array[String] = [
	"res://scenes/world/level_1_1.tscn",
	"res://scenes/world/level_1_2.tscn",
	"res://scenes/world/level_1_3.tscn",
	"res://scenes/world/level_1_4.tscn",
	"res://scenes/world/level_1_5.tscn",
	"res://scenes/world/level_1_6.tscn",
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

## Persistent best score (saved to user://save.cfg). Per specs/05-ui-audio.md §6.
var _high_score_storage: int = 0
var high_score: int:
	get:
		return _high_score_storage
	set(v):
		var val := maxi(0, v)
		if _high_score_storage != val:
			_high_score_storage = val
			high_score_changed.emit(_high_score_storage)

## Last level index unlocked (0-based) for level select. Saved optionally.
var last_level_unlocked: int = 0

## Current level scene path (e.g. for "Try Again" on game over).
var current_level_path: String = ""


func _ready() -> void:
	_ensure_shoot_action()
	_load_save()


func _ensure_shoot_action() -> void:
	if not InputMap.has_action("shoot"):
		InputMap.add_action("shoot")
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_X
		InputMap.action_add_event("shoot", ev)


## Call when player dies. Returns false if game over (lives reached 0), true if respawn allowed.
func subtract_life() -> bool:
	if lives <= 0:
		return false
	lives -= 1
	life_lost.emit()
	if lives <= 0:
		save_game()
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


## ----- Persistence (specs/05-ui-audio.md §6) -----

func _load_save() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SAVE_PATH)
	if err != OK:
		return
	_high_score_storage = cfg.get_value("game", "high_score", 0)
	last_level_unlocked = cfg.get_value("game", "last_level_unlocked", 0)
	_apply_options(cfg)


func _apply_options(cfg: ConfigFile) -> void:
	# Volume: apply to Master bus (index 0) if key exists
	var vol: float = cfg.get_value("options", "volume_master", -1.0)
	if vol >= 0.0 and vol <= 1.0:
		var db: float = -80.0 if vol <= 0.0 else linear_to_db(vol)
		if AudioServer.bus_count > 0:
			AudioServer.set_bus_volume_db(0, db)
	# Fullscreen
	var fullscreen: bool = cfg.get_value("options", "fullscreen", false)
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


## Apply volume (0..1 linear) and fullscreen, then save. For Options menu (specs/05-ui-audio.md §2.4).
func apply_and_save_options(volume_linear: float, fullscreen: bool) -> void:
	if AudioServer.bus_count > 0:
		var db: float = -80.0 if volume_linear <= 0.0 else linear_to_db(clampf(volume_linear, 0.0, 1.0))
		AudioServer.set_bus_volume_db(0, db)
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	save_game()


## Current master volume as linear 0..1 (for Options slider).
func get_volume_linear() -> float:
	if AudioServer.bus_count <= 0:
		return 1.0
	var db: float = AudioServer.get_bus_volume_db(0)
	return 0.0 if db <= -80.0 else db_to_linear(db)


## Whether window is fullscreen (for Options toggle).
func is_fullscreen() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN


## Call on level complete or game over. Writes high_score, last_level_unlocked, and optional options.
func save_game() -> void:
	# Update high score from current run
	if score > _high_score_storage:
		_high_score_storage = score
		high_score_changed.emit(_high_score_storage)
	var cfg := ConfigFile.new()
	cfg.set_value("game", "high_score", _high_score_storage)
	cfg.set_value("game", "last_level_unlocked", last_level_unlocked)
	# Persist current options so load can reapply (volume/fullscreen from options menu)
	var vol_db := 0.0
	if AudioServer.bus_count > 0:
		vol_db = AudioServer.get_bus_volume_db(0)
	cfg.set_value("options", "volume_master", db_to_linear(vol_db) if vol_db > -80.0 else 0.0)
	cfg.set_value("options", "fullscreen", DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)
	cfg.save(SAVE_PATH)


## Call when level is completed (goal reached). Updates high score and last unlocked, then saves.
func on_level_completed(completed_level_path: String) -> void:
	if score > _high_score_storage:
		_high_score_storage = score
		high_score_changed.emit(_high_score_storage)
	var idx := -1
	for i in LEVEL_LIST.size():
		if LEVEL_LIST[i] == completed_level_path:
			idx = i
			break
	if idx >= 0 and idx + 1 > last_level_unlocked:
		last_level_unlocked = idx + 1
	level_completed.emit(completed_level_path.get_file().get_basename())
	save_game()
