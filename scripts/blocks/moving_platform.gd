extends AnimatableBody2D
## Super Mario–style moving platform: moves between two points and carries the player.
## Place in level; set position to start. Uses offset_left/offset_right from that position.
## When move_vertical is true, moves up/down instead of left/right (offset_left = up, offset_right = down).
## Per specs/03-levels-world.md: moving platforms — path or script; solid when touched.

## If true, platform moves vertically (up/down); otherwise moves horizontally (left/right).
@export var move_vertical: bool = false
## Distance to travel left (or up when vertical) from start position (pixels).
@export var offset_left: float = 96.0
## Distance to travel right (or down when vertical) from start position (pixels).
@export var offset_right: float = 96.0
## Speed in pixels per second.
@export var speed: float = 120.0

var _start_x: float = 0.0
var _start_y: float = 0.0
var _direction: float = 1.0


func _ready() -> void:
	_start_x = global_position.x
	_start_y = global_position.y


func _physics_process(delta: float) -> void:
	if move_vertical:
		var top := _start_y - offset_left
		var bottom := _start_y + offset_right
		var y := global_position.y
		y += _direction * speed * delta
		if _direction > 0 and y >= bottom:
			y = bottom
			_direction = -1.0
		elif _direction < 0 and y <= top:
			y = top
			_direction = 1.0
		global_position.y = y
	else:
		var left := _start_x - offset_left
		var right := _start_x + offset_right
		var x := global_position.x
		x += _direction * speed * delta
		if _direction > 0 and x >= right:
			x = right
			_direction = -1.0
		elif _direction < 0 and x <= left:
			x = left
			_direction = 1.0
		global_position.x = x
