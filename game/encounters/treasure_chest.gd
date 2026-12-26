extends Node3D

## Probability that opening this chest triggers a Bloody Bone ambush.
@export_range(0.0, 1.0, 0.01) var ambush_chance := 0.14
## Probability that a non-mimic chest grants Worn Wraps instead of a weapon or prosthetic.
@export_range(0.0, 1.0, 0.05) var heal_chance := 0.28
## Probability that a chest contains an iron prosthetic after the player loses their left arm.
@export_range(0.0, 1.0, 0.01) var prosthetic_chance := 0.15
@export_range(1, 10) var heal_amount := 2

const LOOT = preload("res://game/dialogue/narrative/treasure.tres")
var heal_message: String:
	get: return LOOT.wrap_notice.format({"amount":heal_amount})

## Rolled only when the chest awards a weapon.
@export_range(0.0, 1.0, 0.005) var greatsword_chance := 0.04
@export var weapon_pool: Array[String] = ["sword", "shield", "tome", "cross", "crossbow", "branch"]

func roll_weapon() -> String:
	if randf() < greatsword_chance: return "greatsword"
	return "sword" if weapon_pool.is_empty() else weapon_pool.pick_random()
