extends Node
## AudioManager autoload: SFX and BGM playback. Plays only if assets exist (no crash when missing).
## Per specs/05-ui-audio.md §3.2, §4.2.

const SFX_PATH := "res://assets/audio/sfx/"
const MUSIC_PATH := "res://assets/audio/music/"
const SFX_POOL_SIZE := 6

var _sfx_pool: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer
var _current_bgm_path: String = ""


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	add_child(_bgm_player)
	for i in SFX_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx_pool.append(p)


## Play a one-shot SFX by name (e.g. "jump", "stomp"). Tries .ogg then .wav. No-op if file missing.
func play_sfx(name: String) -> void:
	if name.is_empty():
		return
	var path_ogg := SFX_PATH + name + ".ogg"
	var path_wav := SFX_PATH + name + ".wav"
	var stream: AudioStream = null
	if ResourceLoader.exists(path_ogg):
		stream = load(path_ogg) as AudioStream
	elif ResourceLoader.exists(path_wav):
		stream = load(path_wav) as AudioStream
	if stream == null:
		return
	var player := _get_idle_sfx_player()
	if player:
		player.stream = stream
		player.play()


## Play BGM by filename (e.g. "overworld"). Stops current BGM first. No-op if file missing.
func play_bgm(name: String) -> void:
	if name.is_empty():
		return
	var path_ogg := MUSIC_PATH + name + ".ogg"
	if not ResourceLoader.exists(path_ogg):
		return
	stop_bgm()
	var stream := load(path_ogg) as AudioStream
	if stream == null:
		return
	_current_bgm_path = path_ogg
	_bgm_player.stream = stream
	_bgm_player.play()


func stop_bgm() -> void:
	_bgm_player.stop()
	_bgm_player.stream = null
	_current_bgm_path = ""


func _get_idle_sfx_player() -> AudioStreamPlayer:
	for p in _sfx_pool:
		if not p.playing:
			return p
	return _sfx_pool[0]
