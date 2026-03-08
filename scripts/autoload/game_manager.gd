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

## When in a sub-world (e.g. underground), overworld path to return to. Cleared after exiting.
var return_level_path: String = ""

## World position (global) where the player should appear when exiting the subworld (top of entrance pipe). Cleared after exiting.
var _return_entrance_position: Vector2 = Vector2.ZERO

## Overworld children visibility (instance_id -> bool) saved when entering subworld; restored on exit so e.g. PauseMenu stays hidden.
var _overworld_visibility_saved: Dictionary = {}
## Overworld children process_mode (instance_id -> int) saved when entering subworld; restored on exit so e.g. PauseMenu keeps PROCESS_MODE_WHEN_PAUSED.
var _overworld_process_mode_saved: Dictionary = {}

## Seconds remaining before the player can enter a pipe again after exiting the subworld (prevents immediate re-entry).
var _subworld_exit_cooldown_remaining: float = 0.0

## Subworld scene paths the player has already exited this level; re-entry to those is blocked, but the other subworld remains enterable.
var _exited_subworld_paths: Array[String] = []

## When entering a pipe, the subworld node is added as child of overworld; exit pipe removes it so overworld state is preserved.
var _subworld_node: Node = null


func _ready() -> void:
	_ensure_shoot_action()
	_ensure_crouch_action()
	_load_save()


func _ensure_shoot_action() -> void:
	if not InputMap.has_action("shoot"):
		InputMap.add_action("shoot")
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_X
		InputMap.action_add_event("shoot", ev)


func _ensure_crouch_action() -> void:
	if not InputMap.has_action("ui_down"):
		InputMap.add_action("ui_down")
		var ev_down := InputEventKey.new()
		ev_down.physical_keycode = KEY_DOWN
		InputMap.action_add_event("ui_down", ev_down)
		var ev_s := InputEventKey.new()
		ev_s.physical_keycode = KEY_S
		InputMap.action_add_event("ui_down", ev_s)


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


## Store overworld path before entering a sub-level via warp pipe. Caller then change_scene_to_file(sub_level_path).
func set_return_path(overworld_path: String) -> void:
	return_level_path = overworld_path


## Path to return to when exiting sub-level. Empty if not in a sub-level.
func get_return_path() -> String:
	return return_level_path


## Clear return path after exiting sub-level (so it is not reused).
func clear_return_path() -> void:
	return_level_path = ""


## Store overworld entrance pipe position so the player can be placed there when exiting the subworld.
func set_return_entrance_position(pos: Vector2) -> void:
	_return_entrance_position = pos


func get_return_entrance_position() -> Vector2:
	return _return_entrance_position


func clear_return_entrance_position() -> void:
	_return_entrance_position = Vector2.ZERO


func set_overworld_visibility_saved(saved: Dictionary) -> void:
	_overworld_visibility_saved = saved


func get_overworld_visibility_saved() -> Dictionary:
	return _overworld_visibility_saved


func clear_overworld_visibility_saved() -> void:
	_overworld_visibility_saved = {}


func set_overworld_process_mode_saved(saved: Dictionary) -> void:
	_overworld_process_mode_saved = saved


func get_overworld_process_mode_saved() -> Dictionary:
	return _overworld_process_mode_saved


func clear_overworld_process_mode_saved() -> void:
	_overworld_process_mode_saved = {}


func set_subworld_exit_cooldown(seconds: float) -> void:
	_subworld_exit_cooldown_remaining = seconds


func tick_subworld_exit_cooldown(delta: float) -> void:
	if _subworld_exit_cooldown_remaining > 0:
		_subworld_exit_cooldown_remaining = maxf(0.0, _subworld_exit_cooldown_remaining - delta)


func get_subworld_exit_cooldown_remaining() -> float:
	return _subworld_exit_cooldown_remaining


## Record that the player exited this subworld path; re-entry to this path is blocked until level reload. Other subworlds stay enterable.
func set_exited_subworld(subworld_path: String) -> void:
	if subworld_path.is_empty() or subworld_path in _exited_subworld_paths:
		return
	_exited_subworld_paths.append(subworld_path)


## True if the player has already exited this subworld path this level (block re-entry to this one only).
func get_has_exited_subworld(subworld_path: String) -> bool:
	return subworld_path in _exited_subworld_paths


func clear_subworld_already_exited() -> void:
	_exited_subworld_paths.clear()


func set_subworld_node(node: Node) -> void:
	_subworld_node = node


func get_subworld_node() -> Node:
	return _subworld_node


func clear_subworld_node() -> void:
	_subworld_node = null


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
	_reapply_audio_options(
		cfg.get_value("options", "volume_master", 1.0),
		cfg.get_value("options", "volume_music", 1.0),
		cfg.get_value("options", "volume_sfx", 1.0)
	)
	var fullscreen: bool = cfg.get_value("options", "fullscreen", false)
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


## Apply Master, Music, SFX volumes (0..1 linear) to buses. Spec 05 §2.4.
func _reapply_audio_options(vol_master: float, vol_music: float, vol_sfx: float) -> void:
	var set_bus := func(bus_name: String, linear: float) -> void:
		var idx := AudioServer.get_bus_index(bus_name)
		if idx >= 0:
			var db: float = -80.0 if linear <= 0.0 else linear_to_db(clampf(linear, 0.0, 1.0))
			AudioServer.set_bus_volume_db(idx, db)
	set_bus.call("Master", clampf(vol_master, 0.0, 1.0))
	set_bus.call("Music", clampf(vol_music, 0.0, 1.0))
	set_bus.call("SFX", clampf(vol_sfx, 0.0, 1.0))


## Reapply saved volume options to audio buses (e.g. after closing pause so BGM is restored). Spec 05 §4.2.
func reapply_audio_options() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		_reapply_audio_options(1.0, 1.0, 1.0)
		return
	_reapply_audio_options(
		cfg.get_value("options", "volume_master", 1.0),
		cfg.get_value("options", "volume_music", 1.0),
		cfg.get_value("options", "volume_sfx", 1.0)
	)


## Apply volume (Master, Music, SFX 0..1 linear) and fullscreen, then save. For Options menu (specs/05-ui-audio.md §2.4).
func apply_and_save_options(volume_master: float, volume_music: float, volume_sfx: float, fullscreen: bool) -> void:
	_reapply_audio_options(volume_master, volume_music, volume_sfx)
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	save_game()


## Current master volume as linear 0..1 (for Options slider).
func get_volume_linear() -> float:
	var idx := AudioServer.get_bus_index("Master")
	if idx < 0:
		return 1.0
	var db: float = AudioServer.get_bus_volume_db(idx)
	return 0.0 if db <= -80.0 else db_to_linear(db)


## Current music volume as linear 0..1.
func get_volume_music_linear() -> float:
	var idx := AudioServer.get_bus_index("Music")
	if idx < 0:
		return 1.0
	var db: float = AudioServer.get_bus_volume_db(idx)
	return 0.0 if db <= -80.0 else db_to_linear(db)


## Current SFX volume as linear 0..1.
func get_volume_sfx_linear() -> float:
	var idx := AudioServer.get_bus_index("SFX")
	if idx < 0:
		return 1.0
	var db: float = AudioServer.get_bus_volume_db(idx)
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
	var master_linear := get_volume_linear()
	var music_linear := get_volume_music_linear()
	var sfx_linear := get_volume_sfx_linear()
	cfg.set_value("options", "volume_master", master_linear)
	cfg.set_value("options", "volume_music", music_linear)
	cfg.set_value("options", "volume_sfx", sfx_linear)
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
