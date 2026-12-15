@tool
extends Node3D

@export var merchant_name := "The Prophet"
@export var layer_index := 0
@export var weapon_pool: Array[String] = ["sword", "shield", "tome", "cross"]

@export_group("Eccentric Dialogue")
@export var greetings := PackedStringArray([
	"Aha! The candles whispered your footsteps, pilgrim. Three oddities, fresh from the dark!",
	"Your pockets rattle with cold soot... dregs, yes! Show the Prophet what survived!",
	"Do not mind the whispering mortar. It only asks if you brought spare coin.",
	"Still in one piece? Or mostly? Let us bargain before the walls forget your name!"
])
@export var buy_lines := PackedStringArray([
	"Heh! The bargain binds—may it outlast your bones!",
	"A fair omen! Take it before the dark grows jealous.",
	"Soul for weight, soot for steel. Good, good!"
])
@export var broke_lines := PackedStringArray([
	"Empty palms, pilgrim! Bring more dregs from the waking dead.",
	"Even prophets cannot eat promises! Come back heavier with dregs."
])
@export var leave_lines := PackedStringArray([
	"Walk softly! The next shadow always counts your teeth.",
	"Until another bell tolls below, wanderer!"
])

var stock: Array[Dictionary] = []
var stock_rolled := false

@onready var sprite: MeshInstance3D = $Illustration
@onready var rest_pose: Transform3D = sprite.transform if sprite else Transform3D.IDENTITY

const WEAPON_META := {
	"sword": {"name": "Broken Sword", "subtitle": "Slash / Parry", "cost": 3},
	"shield": {"name": "Shield", "subtitle": "Guard / Bash / Parry", "cost": 3},
	"tome": {"name": "Dusty Tome", "subtitle": "Fireball / Mend", "cost": 4},
	"cross": {"name": "Stick Cross", "subtitle": "Banish undead", "cost": 4},
}

const SUPPLY_POOL := [
	{"kind": "supply", "supply_id": "heal", "name": "Tallow Draught", "subtitle": "Heal +2 HP", "cost": 2, "sold": false},
	{"kind": "supply", "supply_id": "prosthetic", "name": "Iron Prosthetic", "subtitle": "Left Arm (Slow)", "cost": 4, "sold": false},
	{"kind": "supply", "supply_id": "max_hp", "name": "Vitality Salve", "subtitle": "+1 Max HP", "cost": 5, "sold": false},
	{"kind": "supply", "supply_id": "whetstone", "name": "Whetstone Ash", "subtitle": "+1 Damage", "cost": 4, "sold": false},
]

func roll_stock(missing_left_arm: bool):
	if stock_rolled:
		return
	stock_rolled = true
	stock.clear()

	var weapon_count := 1 if randf() < 0.5 else 2
	var supply_count := 3 - weapon_count

	var weapons := weapon_pool.duplicate()
	weapons.shuffle()
	for i in mini(weapon_count, weapons.size()):
		var kind: String = weapons[i]
		var meta: Dictionary = WEAPON_META.get(kind, WEAPON_META["sword"])
		stock.append({
			"kind": "weapon",
			"weapon_kind": kind,
			"name": meta["name"],
			"subtitle": meta["subtitle"],
			"cost": int(meta["cost"]),
			"sold": false,
		})

	var supplies: Array[Dictionary] = []
	for entry in SUPPLY_POOL:
		supplies.append(entry.duplicate())
	supplies.shuffle()

	var picked_supplies: Array[Dictionary] = []
	if missing_left_arm:
		for i in supplies.size():
			if supplies[i]["supply_id"] == "prosthetic":
				picked_supplies.append(supplies[i])
				supplies.remove_at(i)
				break
	for s in supplies:
		if picked_supplies.size() >= supply_count:
			break
		if s["supply_id"] == "prosthetic" and not missing_left_arm and randf() < 0.55:
			continue
		picked_supplies.append(s)
	for s in supplies:
		if picked_supplies.size() >= supply_count:
			break
		if not picked_supplies.any(func(p): return p["supply_id"] == s["supply_id"]):
			picked_supplies.append(s)

	for s in picked_supplies:
		stock.append(s)

	if stock.size() > 3:
		stock.resize(3)

func pick_greeting() -> String:
	return greetings[randi_range(0, greetings.size() - 1)] if not greetings.is_empty() else "Bargains in the dark..."

func pick_buy_line() -> String:
	return buy_lines[randi_range(0, buy_lines.size() - 1)] if not buy_lines.is_empty() else "Sold."

func pick_broke_line() -> String:
	return broke_lines[randi_range(0, broke_lines.size() - 1)] if not broke_lines.is_empty() else "Not enough dregs."

func pick_leave_line() -> String:
	return leave_lines[randi_range(0, leave_lines.size() - 1)] if not leave_lines.is_empty() else "Farewell."

func animate(_dt: float, clock: float):
	if sprite == null:
		return
	sprite.transform = rest_pose
	sprite.rotate_z(0.018 * sin(clock * 2.3))
	sprite.position.y += 0.014 * sin(clock * 1.7)
