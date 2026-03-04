extends Node2D
## Level root: spawn, goal, and camera bounds. See specs/03-levels-world.md and 04-technical-godot.md §3.2.
## Step 6 will use limit_left/limit_right when camera is added.

@export var limit_left: int = 0
@export var limit_right: int = 800
@export var limit_top: int = 0
@export var limit_bottom: int = 360
