class_name PlaceholderAnimations
extends RefCounted
## Builds SpriteFrames at runtime from placeholder art (player_run.png, goomba_walk.png, etc.).
## Use instead of .tres so animations load reliably. Per specs/02-characters-enemies.md §1.4, §2.2.

const FRAME_W := 48
const FRAME_H := 48
const FRAME_BIG := 96


## Returns SpriteFrames for the given power state: "small" (48x48), "big" or "fire" (96x96, 2x size). Spec 02 §1.2.
static func build_player_frames(state: String = "small") -> SpriteFrames:
	match state:
		"big":
			return _build_player_frames_big()
		"fire":
			return _build_player_frames_fire()
		_:
			return _build_player_frames_small()


static func _build_player_frames_small() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex_idle: Texture2D = load("res://assets/art/characters/player_idle.png") as Texture2D
	var tex_run: Texture2D = load("res://assets/art/characters/player_run.png") as Texture2D
	var tex_jump: Texture2D = load("res://assets/art/characters/player_jump.png") as Texture2D
	var tex_crouch: Texture2D = load("res://assets/art/characters/player_crouch.png") as Texture2D
	if not tex_idle or not tex_run or not tex_jump:
		return sf
	sf.add_animation(&"idle")
	sf.add_frame(&"idle", tex_idle, 1.0)
	sf.set_animation_loop(&"idle", true)
	sf.set_animation_speed(&"idle", 5.0)
	sf.add_animation(&"run")
	for i in 3:
		var at := AtlasTexture.new()
		at.atlas = tex_run
		at.region = Rect2(i * FRAME_W, 0, FRAME_W, FRAME_H)
		sf.add_frame(&"run", at, 1.0)
	sf.set_animation_loop(&"run", true)
	sf.set_animation_speed(&"run", 10.0)
	sf.add_animation(&"jump")
	sf.add_frame(&"jump", tex_jump, 1.0)
	sf.set_animation_loop(&"jump", false)
	sf.set_animation_speed(&"jump", 5.0)
	if tex_crouch:
		sf.add_animation(&"crouch")
		sf.add_frame(&"crouch", tex_crouch, 1.0)
		sf.set_animation_loop(&"crouch", true)
		sf.set_animation_speed(&"crouch", 5.0)
	return sf


static func _build_player_frames_big() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex_idle: Texture2D = load("res://assets/art/characters/player_big_idle.png") as Texture2D
	var tex_run: Texture2D = load("res://assets/art/characters/player_big_run.png") as Texture2D
	var tex_jump: Texture2D = load("res://assets/art/characters/player_big_jump.png") as Texture2D
	var tex_crouch: Texture2D = load("res://assets/art/characters/player_big_crouch.png") as Texture2D
	if not tex_idle or not tex_run or not tex_jump:
		return sf
	sf.add_animation(&"idle")
	sf.add_frame(&"idle", tex_idle, 1.0)
	sf.set_animation_loop(&"idle", true)
	sf.set_animation_speed(&"idle", 5.0)
	sf.add_animation(&"run")
	for i in 3:
		var at := AtlasTexture.new()
		at.atlas = tex_run
		at.region = Rect2(i * FRAME_BIG, 0, FRAME_BIG, FRAME_BIG)
		sf.add_frame(&"run", at, 1.0)
	sf.set_animation_loop(&"run", true)
	sf.set_animation_speed(&"run", 10.0)
	sf.add_animation(&"jump")
	sf.add_frame(&"jump", tex_jump, 1.0)
	sf.set_animation_loop(&"jump", false)
	sf.set_animation_speed(&"jump", 5.0)
	if tex_crouch:
		sf.add_animation(&"crouch")
		sf.add_frame(&"crouch", tex_crouch, 1.0)
		sf.set_animation_loop(&"crouch", true)
		sf.set_animation_speed(&"crouch", 5.0)
	return sf


static func _build_player_frames_fire() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex_idle: Texture2D = load("res://assets/art/characters/player_fire_idle.png") as Texture2D
	var tex_run: Texture2D = load("res://assets/art/characters/player_fire_run.png") as Texture2D
	var tex_jump: Texture2D = load("res://assets/art/characters/player_fire_jump.png") as Texture2D
	var tex_crouch: Texture2D = load("res://assets/art/characters/player_fire_crouch.png") as Texture2D
	if not tex_idle or not tex_run or not tex_jump:
		return sf
	sf.add_animation(&"idle")
	sf.add_frame(&"idle", tex_idle, 1.0)
	sf.set_animation_loop(&"idle", true)
	sf.set_animation_speed(&"idle", 5.0)
	sf.add_animation(&"run")
	for i in 3:
		var at := AtlasTexture.new()
		at.atlas = tex_run
		at.region = Rect2(i * FRAME_BIG, 0, FRAME_BIG, FRAME_BIG)
		sf.add_frame(&"run", at, 1.0)
	sf.set_animation_loop(&"run", true)
	sf.set_animation_speed(&"run", 10.0)
	sf.add_animation(&"jump")
	sf.add_frame(&"jump", tex_jump, 1.0)
	sf.set_animation_loop(&"jump", false)
	sf.set_animation_speed(&"jump", 5.0)
	if tex_crouch:
		sf.add_animation(&"crouch")
		sf.add_frame(&"crouch", tex_crouch, 1.0)
		sf.set_animation_loop(&"crouch", true)
		sf.set_animation_speed(&"crouch", 5.0)
	return sf


static func build_goomba_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex_walk: Texture2D = load("res://assets/art/characters/goomba_walk.png") as Texture2D
	var tex_squished: Texture2D = load("res://assets/art/characters/goomba_squished.png") as Texture2D
	if not tex_walk or not tex_squished:
		return sf
	# walk: 2 frames
	sf.add_animation(&"walk")
	for i in 2:
		var at := AtlasTexture.new()
		at.atlas = tex_walk
		at.region = Rect2(i * FRAME_W, 0, FRAME_W, FRAME_H)
		sf.add_frame(&"walk", at, 1.0)
	sf.set_animation_loop(&"walk", true)
	sf.set_animation_speed(&"walk", 6.0)
	# squished: 1 frame (48x24)
	sf.add_animation(&"squished")
	var at_sq := AtlasTexture.new()
	at_sq.atlas = tex_squished
	at_sq.region = Rect2(0, 0, 48, 24)
	sf.add_frame(&"squished", at_sq, 1.0)
	sf.set_animation_loop(&"squished", false)
	sf.set_animation_speed(&"squished", 5.0)
	return sf


static func build_koopa_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex_walk: Texture2D = load("res://assets/art/characters/koopa_walk.png") as Texture2D
	var tex_shell: Texture2D = load("res://assets/art/characters/koopa_shell.png") as Texture2D
	if not tex_walk or not tex_shell:
		return sf
	sf.add_animation(&"walk")
	for i in 2:
		var at := AtlasTexture.new()
		at.atlas = tex_walk
		at.region = Rect2(i * FRAME_W, 0, FRAME_W, 60)
		sf.add_frame(&"walk", at, 1.0)
	sf.set_animation_loop(&"walk", true)
	sf.set_animation_speed(&"walk", 5.0)
	sf.add_animation(&"shell")
	sf.add_frame(&"shell", tex_shell, 1.0)
	sf.set_animation_loop(&"shell", true)
	sf.set_animation_speed(&"shell", 5.0)
	return sf


static func build_spiny_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex_walk: Texture2D = load("res://assets/art/characters/spiny_walk.png") as Texture2D
	if not tex_walk:
		return sf
	sf.add_animation(&"walk")
	for i in 2:
		var at := AtlasTexture.new()
		at.atlas = tex_walk
		at.region = Rect2(i * FRAME_W, 0, FRAME_W, 42)
		sf.add_frame(&"walk", at, 1.0)
	sf.set_animation_loop(&"walk", true)
	sf.set_animation_speed(&"walk", 6.0)
	return sf


static func build_piranha_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex_idle: Texture2D = load("res://assets/art/characters/piranha_idle.png") as Texture2D
	if not tex_idle:
		return sf
	sf.add_animation(&"idle")
	for i in 2:
		var at := AtlasTexture.new()
		at.atlas = tex_idle
		at.region = Rect2(i * FRAME_W, 0, FRAME_W, 96)
		sf.add_frame(&"idle", at, 1.0)
	sf.set_animation_loop(&"idle", true)
	sf.set_animation_speed(&"idle", 3.0)
	return sf


static func build_lakitu_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex_idle: Texture2D = load("res://assets/art/characters/lakitu_idle.png") as Texture2D
	if not tex_idle:
		return sf
	sf.add_animation(&"idle")
	for i in 2:
		var at := AtlasTexture.new()
		at.atlas = tex_idle
		at.region = Rect2(i * FRAME_W, 0, FRAME_W, FRAME_H)
		sf.add_frame(&"idle", at, 1.0)
	sf.set_animation_loop(&"idle", true)
	sf.set_animation_speed(&"idle", 4.0)
	return sf


static func build_coin_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex_spin: Texture2D = load("res://assets/art/items/coin_spin.png") as Texture2D
	if not tex_spin:
		return sf
	sf.add_animation(&"spin")
	for i in 4:
		var at := AtlasTexture.new()
		at.atlas = tex_spin
		at.region = Rect2(i * FRAME_W, 0, FRAME_W, FRAME_H)
		sf.add_frame(&"spin", at, 1.0)
	sf.set_animation_loop(&"spin", true)
	sf.set_animation_speed(&"spin", 8.0)
	return sf


const TILE_96 := 96


static func build_question_block_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex: Texture2D = load("res://assets/art/tiles/question_block_anim.png") as Texture2D
	if not tex:
		return sf
	for anim_name in [&"normal", &"hit", &"used"]:
		sf.add_animation(anim_name)
	var at0 := AtlasTexture.new()
	at0.atlas = tex
	at0.region = Rect2(0, 0, TILE_96, TILE_96)
	sf.add_frame(&"normal", at0, 1.0)
	var at1 := AtlasTexture.new()
	at1.atlas = tex
	at1.region = Rect2(TILE_96, 0, TILE_96, TILE_96)
	sf.add_frame(&"hit", at1, 0.15)
	var at2 := AtlasTexture.new()
	at2.atlas = tex
	at2.region = Rect2(TILE_96 * 2, 0, TILE_96, TILE_96)
	sf.add_frame(&"used", at2, 1.0)
	sf.set_animation_loop(&"normal", true)
	sf.set_animation_loop(&"hit", false)
	sf.set_animation_loop(&"used", true)
	sf.set_animation_speed(&"normal", 5.0)
	sf.set_animation_speed(&"hit", 12.0)
	sf.set_animation_speed(&"used", 5.0)
	return sf


static func build_brick_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex: Texture2D = load("res://assets/art/tiles/brick_anim.png") as Texture2D
	if not tex:
		return sf
	sf.add_animation(&"normal")
	var at0 := AtlasTexture.new()
	at0.atlas = tex
	at0.region = Rect2(0, 0, TILE_96, TILE_96)
	sf.add_frame(&"normal", at0, 1.0)
	sf.add_animation(&"cracked")
	var at1 := AtlasTexture.new()
	at1.atlas = tex
	at1.region = Rect2(TILE_96, 0, TILE_96, TILE_96)
	sf.add_frame(&"cracked", at1, 1.0)
	sf.set_animation_loop(&"normal", true)
	sf.set_animation_loop(&"cracked", true)
	sf.set_animation_speed(&"normal", 5.0)
	sf.set_animation_speed(&"cracked", 5.0)
	return sf


static func build_goal_flag_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex: Texture2D = load("res://assets/art/tiles/goal_flag_wave.png") as Texture2D
	if not tex:
		return sf
	sf.add_animation(&"wave")
	for i in 2:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * 96, 0, 96, 192)
		sf.add_frame(&"wave", at, 1.0)
	sf.set_animation_loop(&"wave", true)
	sf.set_animation_speed(&"wave", 4.0)
	return sf


static func build_mushroom_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex: Texture2D = load("res://assets/art/items/mushroom_idle.png") as Texture2D
	if not tex:
		return sf
	sf.add_animation(&"idle")
	for i in 2:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * FRAME_W, 0, FRAME_W, FRAME_H)
		sf.add_frame(&"idle", at, 1.0)
	sf.set_animation_loop(&"idle", true)
	sf.set_animation_speed(&"idle", 4.0)
	return sf


static func build_star_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex: Texture2D = load("res://assets/art/items/star_idle.png") as Texture2D
	if not tex:
		return sf
	sf.add_animation(&"idle")
	for i in 2:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * FRAME_W, 0, FRAME_W, FRAME_H)
		sf.add_frame(&"idle", at, 1.0)
	sf.set_animation_loop(&"idle", true)
	sf.set_animation_speed(&"idle", 4.0)
	return sf
