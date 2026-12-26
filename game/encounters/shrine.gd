extends Node3D

@export_range(1,20) var healing := 2
const PATHS = preload("res://game/dialogue/narrative/transitions.tres")
var message: String:
	get: return PATHS.read("shrine")

@onready var wraps_node: Node3D = $Wraps
@onready var base_y := wraps_node.position.y

func animate(dt: float, clock: float):
	if wraps_node != null:
		wraps_node.rotation.y += dt * 0.9
		wraps_node.position.y = base_y + sin(clock * 2.1) * 0.045
