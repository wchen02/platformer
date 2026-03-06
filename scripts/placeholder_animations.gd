class_name PlaceholderAnimations
extends RefCounted
## Builds SpriteFrames at runtime from placeholder art (player_run.png, goomba_walk.png, etc.).
## Use instead of .tres so animations load reliably. Per specs/02-characters-enemies.md §1.4, §2.2.

const FRAME_W := 48
const FRAME_H := 48


static func build_player_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex_idle: Texture2D = load("res://assets/art/characters/player_idle.png") as Texture2D
	var tex_run: Texture2D = load("res://assets/art/characters/player_run.png") as Texture2D
	var tex_jump: Texture2D = load("res://assets/art/characters/player_jump.png") as Texture2D
	if not tex_idle or not tex_run or not tex_jump:
		return sf
	# idle: 1 frame
	sf.add_animation(&"idle")
	sf.add_frame(&"idle", tex_idle, 1.0)
	sf.set_animation_loop(&"idle", true)
	sf.set_animation_speed(&"idle", 5.0)
	# run: 3 frames from sheet
	sf.add_animation(&"run")
	for i in 3:
		var at := AtlasTexture.new()
		at.atlas = tex_run
		at.region = Rect2(i * FRAME_W, 0, FRAME_W, FRAME_H)
		sf.add_frame(&"run", at, 1.0)
	sf.set_animation_loop(&"run", true)
	sf.set_animation_speed(&"run", 10.0)
	# jump: 1 frame
	sf.add_animation(&"jump")
	sf.add_frame(&"jump", tex_jump, 1.0)
	sf.set_animation_loop(&"jump", false)
	sf.set_animation_speed(&"jump", 5.0)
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
