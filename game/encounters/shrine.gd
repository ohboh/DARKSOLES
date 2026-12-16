extends Node3D

@export_range(1,20) var healing := 2
@export var message := "The potion mends you"

@onready var potion_node: Node3D = $Potion
var base_y := 0.68

func animate(dt: float, clock: float):
	if potion_node != null:
		potion_node.rotation.y += dt * 0.9
		potion_node.position.y = base_y + sin(clock * 2.1) * 0.045
