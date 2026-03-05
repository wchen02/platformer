extends Control
## Level select screen. Grid/list of levels; locked vs unlocked from GameManager.
## Per specs/05-ui-audio.md §2.2: click level → load level and start; Back → title.

const TITLE_SCENE := "res://scenes/ui/title_screen.tscn"
const GENERATED_LEVEL_HOLDER := "res://scenes/world/generated_level_holder.tscn"


func _ready() -> void:
	_build_level_buttons()
	var back_btn: Button = $VBoxContainer/BackButton
	if back_btn:
		back_btn.pressed.connect(_on_back_pressed)


func _build_level_buttons() -> void:
	var list: Control = $VBoxContainer/LevelList
	if not list:
		return
	# Button to play a procedurally generated level (random each time)
	var gen_btn: Button = Button.new()
	gen_btn.text = "Generated level (random)"
	gen_btn.pressed.connect(_on_generated_level_pressed)
	list.add_child(gen_btn)
	# Buttons for saved generated levels (e.g. from tools/generate_level.sh)
	var generated_paths: Array[String] = _get_generated_level_paths()
	for path in generated_paths:
		var btn: Button = Button.new()
		var name_for_label: String = path.get_file().get_basename()
		# generated_level_100 -> "Generated 100", generated_level -> "Generated"
		if name_for_label.begins_with("generated_level_"):
			btn.text = "Generated " + name_for_label.substr(16)
		else:
			btn.text = name_for_label
		btn.pressed.connect(_on_level_pressed.bind(path))
		list.add_child(btn)
	var unlocked: int = GameManager.last_level_unlocked if GameManager else 0
	var levels: Array = GameManager.LEVEL_LIST if GameManager else []
	for i in levels.size():
		var path: String = levels[i]
		var label: String = _path_to_level_name(path)
		var btn: Button = Button.new()
		btn.text = label if i <= unlocked else label + " (Locked)"
		btn.disabled = (i > unlocked)
		btn.pressed.connect(_on_level_pressed.bind(path))
		list.add_child(btn)


func _get_generated_level_paths() -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open("res://scenes/world/")
	if not dir:
		return out
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.begins_with("generated_level") and file_name.ends_with(".tscn"):
			out.append("res://scenes/world/" + file_name)
		file_name = dir.get_next()
	dir.list_dir_end()
	out.sort()
	return out


func _path_to_level_name(path: String) -> String:
	# res://scenes/world/level_1_1.tscn -> "1-1"
	var base: String = path.get_file().get_basename()
	if base.begins_with("level_"):
		return base.replace("level_", "").replace("_", "-")
	return base


func _on_generated_level_pressed() -> void:
	if GameManager:
		GameManager.reset_for_new_game()
	call_deferred("_do_change_scene", GENERATED_LEVEL_HOLDER)


func _on_level_pressed(level_path: String) -> void:
	if GameManager:
		GameManager.reset_for_new_game()
	call_deferred("_do_change_scene", level_path)


func _do_change_scene(level_path: String) -> void:
	get_tree().change_scene_to_file(level_path)


func _on_back_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file", TITLE_SCENE)
