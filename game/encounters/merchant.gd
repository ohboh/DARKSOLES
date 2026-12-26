@tool
extends Node3D

const MerchantBook = preload("res://game/dialogue/types/merchant.gd")
@export var dialogue_book: MerchantBook = preload("res://game/dialogue/merchants/prophet.tres")
var merchant_name: String:
	get: return dialogue_book.merchant_name
@export_enum("none", "warrior", "beast") var voice_profile := "warrior"
@export_range(0.5, 1.5, 0.02) var voice_pitch := 1.0
@export var layer_index := 0
@export var hostile_scene: PackedScene = preload("res://game/enemies/prophet_enemy.tscn")
@export var flees_when_threatened := false
@export var weapon_pool: Array[String] = ["sword", "shield", "tome", "cross", "crossbow", "branch"]

var stock: Array[Dictionary] = []
var stock_rolled := false
var _talk_idx := 0

@onready var sprite: MeshInstance3D = $Illustration
@onready var rest_pose: Transform3D = sprite.transform if sprite else Transform3D.IDENTITY

const WEAPON_META := {
	"sword": {"name": "Sword", "subtitle": "Slash / Parry", "cost": 10},
	"shield": {"name": "Shield", "subtitle": "Guard / Bash / Parry", "cost": 10},
	"tome": {"name": "Dusty Tome", "subtitle": "Fireball / Mend", "cost": 12},
	"crossbow": {"name": "Crossbow", "subtitle": "Fire / Heavy Bolt", "cost": 14},
	"branch": {"name": "Heavy Branch", "subtitle": "Two hands / Swing / Crush / Brace", "cost": 14},
	"cross": {"name": "Stick Cross", "subtitle": "Banish / Prayer", "cost": 12},
}

const SUPPLY_POOL := [
	{"kind": "supply", "supply_id": "heal", "name": "Worn Wraps", "subtitle": "Heal +2 HP", "cost": 8, "sold": false},
	{"kind": "supply", "supply_id": "prosthetic", "name": "Iron Prosthetic", "subtitle": "Left Arm (Slow)", "cost": 11, "sold": false},
	{"kind": "supply", "supply_id": "max_hp", "name": "Vitality Salve", "subtitle": "+1 Max HP", "cost": 11, "sold": false},
	{"kind": "supply", "supply_id": "whetstone", "name": "Whetstone Ash", "subtitle": "+1 ATK", "cost": 10, "sold": false},
	{"kind": "supply", "supply_id": "speed", "name": "Quicksilver Vial", "subtitle": "+1 SPD (Atk/Run/CD)", "cost": 10, "sold": false},
	{"kind": "supply", "supply_id": "charm", "name": "Silver Tongue", "subtitle": "+1 Charm (Talk)", "cost": 9, "sold": false},
	{"kind": "supply", "supply_id": "luck", "name": "Bone Die", "subtitle": "+1 Luck (Loot/Crit)", "cost": 9, "sold": false},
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
	return dialogue_book.read("greetings")

func pick_talk_line() -> String:
	var line := dialogue_book.read("talk_lines", {}, _talk_idx)
	_talk_idx += 1
	return line

func pick_buy_line() -> String:
	return dialogue_book.read("buy_lines")

func pick_broke_line() -> String:
	return dialogue_book.read("broke_lines")

func pick_leave_line(bought: bool = false) -> String:
	return dialogue_book.read("leave_bought_lines" if bought else "leave_empty_lines")

func animate(_dt: float, clock: float):
	if sprite == null:
		return
	sprite.transform = rest_pose
	sprite.rotate_z(0.018 * sin(clock * 2.3))
	sprite.position.y += 0.014 * sin(clock * 1.7)
