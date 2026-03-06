extends Node
## AudioManager autoload: SFX and BGM playback. Plays only if assets exist (no crash when missing).
## Per specs/05-ui-audio.md §3.2, §4.2.

const SFX_PATH := "res://assets/audio/sfx/"
const MUSIC_PATH := "res://assets/audio/music/"
const SFX_POOL_SIZE := 6
const BUS_MASTER := "Master"
const BUS_MUSIC := "Music"
const BUS_SFX := "SFX"

var _sfx_pool: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer
var _current_bgm_path: String = ""
var _bgm_ducked: bool = false

## Skip loading/playing audio when GODOT_HEADLESS env is set (CI) to avoid resource leaks on exit.
func _is_headless() -> bool:
	return OS.get_environment("GODOT_HEADLESS").is_empty() == false


func _ready() -> void:
	_ensure_audio_buses()
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = BUS_MUSIC
	_bgm_player.finished.connect(_on_bgm_finished)
	add_child(_bgm_player)
	for i in SFX_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = BUS_SFX
		add_child(p)
		_sfx_pool.append(p)


## Ensure Music and SFX buses exist (spec 05 §2.4: Master, Music, SFX sliders).
func _ensure_audio_buses() -> void:
	if _is_headless():
		return
	if AudioServer.get_bus_index(BUS_MUSIC) < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, BUS_MUSIC)
	if AudioServer.get_bus_index(BUS_SFX) < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, BUS_SFX)


## Duck or restore BGM (e.g. during pause). Spec 05 §4.2: duck or mute during pause.
## When restoring (duck=false), caller should call GameManager.reapply_audio_options() to set Music bus volume.
func set_bgm_ducked(duck: bool) -> void:
	if _is_headless():
		return
	var idx := AudioServer.get_bus_index(BUS_MUSIC)
	if idx < 0:
		return
	if duck and not _bgm_ducked:
		AudioServer.set_bus_volume_db(idx, -80.0)
		_bgm_ducked = true
	elif not duck and _bgm_ducked:
		_bgm_ducked = false
		# Volume is restored by GameManager.reapply_audio_options() when pause closes


## Play a one-shot SFX by name (e.g. "jump", "stomp"). Tries .ogg then .wav. If file missing, plays fallback beep.
func play_sfx(name: String) -> void:
	if name.is_empty() or _is_headless():
		return
	var path_ogg := SFX_PATH + name + ".ogg"
	var path_wav := SFX_PATH + name + ".wav"
	var stream: AudioStream = null
	if ResourceLoader.exists(path_ogg):
		stream = load(path_ogg) as AudioStream
	elif ResourceLoader.exists(path_wav):
		stream = load(path_wav) as AudioStream
	if stream == null:
		stream = _make_fallback_beep(440.0, 0.08)
	var player := _get_idle_sfx_player()
	if player and stream:
		player.stream = stream
		player.play()


## Play BGM by filename (e.g. "overworld"). Tries .ogg then .wav. Stops current BGM first. No-op if file missing.
func play_bgm(name: String) -> void:
	if name.is_empty() or _is_headless():
		return
	var path_ogg := MUSIC_PATH + name + ".ogg"
	var path_wav := MUSIC_PATH + name + ".wav"
	var path_to_use := ""
	if ResourceLoader.exists(path_ogg):
		path_to_use = path_ogg
	elif ResourceLoader.exists(path_wav):
		path_to_use = path_wav
	if path_to_use.is_empty():
		return
	stop_bgm()
	var stream := load(path_to_use) as AudioStream
	if stream == null:
		return
	_current_bgm_path = path_to_use
	_bgm_player.stream = stream
	_bgm_player.play()


func stop_bgm() -> void:
	_bgm_player.stop()
	_bgm_player.stream = null
	_current_bgm_path = ""


func _on_bgm_finished() -> void:
	# Loop BGM: restart playback when track ends (import may have loop disabled).
	if _current_bgm_path.is_empty() == false and _bgm_player.stream != null:
		_bgm_player.play()


## Release all stream references on exit so headless/CI exits without resource leaks.
func _exit_tree() -> void:
	stop_bgm()
	for p in _sfx_pool:
		p.stop()
		p.stream = null


func _get_idle_sfx_player() -> AudioStreamPlayer:
	for p in _sfx_pool:
		if not p.playing:
			return p
	return _sfx_pool[0]


## Generate a short fallback beep when SFX file is missing. 16-bit mono, 44100 Hz.
func _make_fallback_beep(freq_hz: float, duration_sec: float) -> AudioStreamWAV:
	var mix_rate := 44100
	var num_samples := int(mix_rate * duration_sec)
	var data := PackedByteArray()
	data.resize(num_samples * 2)
	var amplitude := 0.25 * 32767
	for i in num_samples:
		var t := float(i) / float(mix_rate)
		var s := sin(TAU * freq_hz * t) * amplitude
		var sample := clampi(int(s), -32768, 32767)
		var idx := i * 2
		data[idx] = sample & 0xFF
		data[idx + 1] = (sample >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.data = data
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = mix_rate
	wav.stereo = false
	return wav
