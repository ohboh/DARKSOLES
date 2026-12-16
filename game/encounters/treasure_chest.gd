extends Node3D

## Probability that opening this chest reveals a hostile slime.
@export_range(0.0, 1.0, 0.01) var slime_ambush_chance := 0.12
## Probability that a non-mimic chest grants a healing tonic instead of a weapon.
@export_range(0.0, 1.0, 0.05) var heal_chance := 0.28
@export_range(1, 10) var heal_amount := 2
@export var heal_message := "Found tonic (+%d HP)"

@export var weapon_pool: Array[String] = ["sword", "shield", "tome", "cross"]
