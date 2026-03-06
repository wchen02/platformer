extends Node2D
## Warp pipe: enter (crouch on entrance) to go to sub-world; exit pipe returns to overworld.
## Per specs/01-mechanics-physics.md §5 and specs/03-levels-world.md (warp pipes).

## Scene path of the sub-world to load when player enters (e.g. res://scenes/world/level_1_1_underground.tscn).
@export var target_scene_path: String = ""
## If true, this pipe is the exit in a sub-world; overlapping returns to GameManager.get_return_path().
@export var is_exit_pipe: bool = false

var _bodies_in_entrance: int = 0
var _warp_cooldown: float = 0.0

@onready var _entrance: Area2D = $Entrance


func _ready() -> void:
	if _entrance:
		_entrance.body_entered.connect(_on_entrance_body_entered)
		_entrance.body_exited.connect(_on_entrance_body_exited)


func _process(delta: float) -> void:
	if _warp_cooldown > 0:
		_warp_cooldown -= delta
		return
	if _bodies_in_entrance <= 0:
		return

	var tree := get_tree()
	var player := tree.get_first_node_in_group("player") as Node2D
	if not player or not _entrance.has_overlapping_bodies():
		return
	var overlapping := _entrance.get_overlapping_bodies()
	var player_in := false
	for body in overlapping:
		if body.is_in_group("player"):
			player_in = true
			break
	if not player_in:
		return

	if is_exit_pipe:
		_do_exit()
		return

	# Enter pipe: need crouch
	if not player.has_method("is_crouching") or not player.is_crouching():
		return
	_do_enter()


func _do_enter() -> void:
	if target_scene_path.is_empty() or not ResourceLoader.exists(target_scene_path):
		return
	var current_path := get_tree().current_scene.scene_file_path
	GameManager.set_return_path(current_path)
	_warp_cooldown = 1.0
	get_tree().change_scene_to_file(target_scene_path)


func _do_exit() -> void:
	var return_path := GameManager.get_return_path()
	if return_path.is_empty() or not ResourceLoader.exists(return_path):
		return
	GameManager.clear_return_path()
	_warp_cooldown = 1.0
	get_tree().change_scene_to_file(return_path)


func _on_entrance_body_entered(_body: Node2D) -> void:
	_bodies_in_entrance += 1


func _on_entrance_body_exited(_body: Node2D) -> void:
	_bodies_in_entrance = maxi(0, _bodies_in_entrance - 1)
