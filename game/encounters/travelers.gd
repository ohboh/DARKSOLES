extends Node

# Each regular visit consumes one slot. Promises and contracts have their own slots.
@export_range(1, 2) var visits_per_layer := 2
@export_range(0.0, 1.0) var wandering_chance := 0.35
## Earliest regular visitor in each layer. Merchants normally arrive around tile 94.
@export_range(1, 150) var first_visit_tile := 70
@export var gaol: Array[String] = ["rogue", "blind", "knight", "bandit"]
@export var sump: Array[String] = ["doctor", "flesh"]
@export var underwood: Array[String] = ["ogre", "tree", "guide"]
@export var undergloom: Array[String] = ["spore", "mushroom"]
@export var wandering: Array[String] = ["kalabasa", "statue", "vampire", "peddler"]
@export_range(1, 12) var guide_price := 4
@export_range(1, 12) var healer_price := 3
@export_range(1, 20) var shortcut_tiles := 12
@export_range(1, 5) var poison_ticks := 3
@export_range(0.2, 2.0) var poison_interval := 0.8

const BOOKS := {
	"rogue": preload("res://game/dialogue/npcs/crossbow_rogue.tres"),
	"blind": preload("res://game/dialogue/npcs/blind_sister.tres"),
	"knight": preload("res://game/dialogue/npcs/friendly_knight.tres"),
	"knight_sump": preload("res://game/dialogue/npcs/friendly_knight.tres"),
	"knight_fallen": preload("res://game/dialogue/npcs/friendly_knight.tres"),
	"sister": preload("res://game/dialogue/npcs/lost_sister.tres"),
	"doctor": preload("res://game/dialogue/npcs/plague_doctor.tres"),
	"flesh": preload("res://game/dialogue/npcs/flesh_beggar.tres"),
	"kalabasa": preload("res://game/dialogue/npcs/kalabasa.tres"),
	"guide": preload("res://game/dialogue/npcs/lamplighter.tres"),
	"statue": preload("res://game/dialogue/npcs/moai.tres"),
	"ogre": preload("res://game/dialogue/npcs/ogre.tres"),
	"vampire": preload("res://game/dialogue/npcs/pale_lady.tres"),
	"peddler": preload("res://game/dialogue/npcs/stranger.tres"),
	"tree": preload("res://game/dialogue/npcs/crimson_tree.tres"),
	"spore": preload("res://game/dialogue/npcs/spore.tres"),
	"mushroom": preload("res://game/dialogue/npcs/mushroom.tres"),
	"bandit": preload("res://game/dialogue/npcs/highwayman.tres"),
}
const SPEAKERS := {"knight": "gaol_speaker", "knight_sump": "sump_speaker", "knight_fallen": "undergloom_speaker"}
const FACES := {"bandit":"res://game/enemies/bandit.tscn", "mushroom":"res://game/enemies/fungi.tscn"}
const FOLLOWUPS := ["knight_sump","knight_fallen","sister","collector","return_visit","quarry"]
static var club_save := "user://ogre_club.cfg"

static func club_unlocked() -> bool:
	var save := ConfigFile.new()
	return save.load(club_save) == OK and save.get_value("unlocks","branch",false)

@onready var run = get_parent()
var seen := {}
var visits := [0,0,0,0]
var reserved := -1
var bell := false
var knight := 0
var crimson := false
var poison := false
var guided := false
var cursed := [false,false]
var contract := ""
var contracts_done := 0
var collector := false
var target_idx := -1
var contract_start := -1
var next_visit := -1
var offered_job := ""
var current := ""
var index := -1
var speaker := ""
var line := ""
var age := 0.0
var labels: Array = []
var choices: Array = []
var gift := ""
var trade_hand := -1
var _last_visit := -100

func reset():
	visits = [0,0,0,0]
	seen.clear()
	reserved = -1
	bell = false
	knight = 0
	crimson = false
	poison = false
	guided = false
	cursed = [false,false]
	contract = ""
	contracts_done = 0
	collector = false
	target_idx = -1
	next_visit = -1
	_last_visit = -100
	current = ""
	index = -1
	clear_offer()

func reset_distance():
	reserved = -1
	_last_visit = -100
	contract_start = 0
	target_idx = -1

func clear_offer():
	gift = ""
	trade_hand = -1

func _available(pool: Array) -> Array:
	return pool.filter(func(id): return BOOKS.has(id) and not seen.has(id))

func schedule(w, n: int) -> String:
	var layer: int = w.gen_layer
	var local: int = n - w.layer_start_tile
	if local < 7 or n < _last_visit + 9 or n < w.safe_until_tile or n <= w.last_foe + 3:
		return ""
	if n >= w.next_boss_tile - w.boss_leadup_tiles - 6 or absi(n - w.next_merchant_tile) < 6:
		return ""
	if w.tiles.has(reserved) and not w.tiles[reserved].get("met",false) and w.tiles[reserved].has("visitor"):
		return ""
	var span: int = w.layer_span(layer)
	var id := ""
	if collector:
		id = "collector"
	elif contract == "human" and target_idx < 0 and n >= contract_start + 15:
		id = "quarry"
	elif layer == 1 and knight == 1 and n >= w.next_boss_tile - 38:
		id = "knight_sump"
	elif layer == 2 and bell and local > first_visit_tile and local >= int(span * 0.29):
		id = "sister"
	elif layer == 3 and knight == 2 and local > first_visit_tile and local >= int(span * 0.29):
		id = "knight_fallen"
	elif next_visit >= 0 and layer >= next_visit and local > first_visit_tile and not seen.has("return_visit") and (layer == 3 or (n < w.next_merchant_tile - 8 and w.next_merchant_tile < w.next_boss_tile)):
		id = "return_visit"
	elif visits[layer] < visits_per_layer and local >= (first_visit_tile + 1 if visits[layer] == 0 else int(span * 0.63)):
		var locals := _available([gaol,sump,underwood,undergloom][layer])
		if w.next_merchant_tile > w.next_boss_tile: locals.erase("guide")
		var others := _available(wandering)
		if not contract.is_empty() or w.next_boss_tile-n < 48: others.erase("kalabasa")
		if not others.is_empty() and (locals.is_empty() or randf() < wandering_chance):
			id = others.pick_random()
		elif not locals.is_empty():
			id = locals.pick_random()
	if not id.is_empty(): reserved = n
	return id

func spawn(id: String, tile, depth: float):
	var face := id
	if id in ["collector","return_visit"]: face = "kalabasa"
	if id == "quarry": face = "bandit"
	var path: String = FACES.get(face, "res://game/encounters/travelers/%s.tscn" % face)
	var body = load(path).instantiate()
	tile.node.add_child(body)
	body.position.x = tile.trail_mid_x
	body.start_encounter(depth)
	body.talking = true
	tile.obj = body
	tile.visitor = id

func arrive(idx: int):
	var tile = run.tiles[idx]
	var id: String = tile.visitor
	tile.met = true
	reserved = -1
	_last_visit = idx
	if id not in FOLLOWUPS: visits[int(tile.layer)] += 1
	seen[id] = true
	index = idx
	current = id
	if id in ["collector","return_visit"]: current = "kalabasa"
	if id == "quarry": current = "bandit"
	speaker = words(SPEAKERS.get(current, "speaker"))
	run.release_shield(false)
	run.audio.play_enemy(tile.obj,"emerge")
	match id:
		"rogue":
			var offers := []
			for h in [1,0]:
				if can_trade(h):
					offers.append("trade%d" % h)
			offers.append("leave")
			ask("offer", offers, offers.map(func(code): return trade_label(code)))
		"blind":
			ask("greeting", ["bell", "leave"])
		"knight":
			knight = 1
			ask("gaol_offer", ["sword", "tome", "heal"])
		"knight_sump":
			knight = 2
			ask("sump_greeting", ["vanish"])
		"knight_fallen":
			knight = 3
			tile.obj.farewell_override = words("undergloom_farewell")
			fight(true)
			run.say(BOOKS["knight_fallen"].read("approach", context()))
		"sister":
			bell = false
			fight(true)
			run.say(BOOKS["sister"].read("approach", context()))
		"doctor":
			ask("greeting", ["improve", "restore", "leave"])
		"flesh","quarry":
			fight(true)
		"kalabasa","return_visit":
			# Little Belle flees. Never promise a bounty the player cannot claim.
			offered_job = "human" if contracts_done == 0 or tile.layer == 3 else "merchant"
			ask("offer", ["contract", "leave"])
		"collector":
			collector = false
			ask("collection", ["fight"])
		"guide":
			ask("offer", ["guide", "leave"])
		"bandit":
			mark_target(idx)
			ask("demand", ["rob", "fight"])
		"statue":
			ask("approach", ["statue", "destroy", "leave"])
		"ogre":
			fight(true)
			run.say(BOOKS["ogre"].read("approach", context()))
		"vampire":
			ask("demand", ["blood", "fight"])
		"peddler":
			ask("offer", ["curse", "leave"])
		"tree":
			ask("offer", ["crimson", "leave"])
		"spore":
			ask("offer", ["spore", "leave"])
		"mushroom":
			ask("offer", ["broth", "leave"])

func context() -> Dictionary:
	var price := guide_price if current == "guide" else healer_price
	return {"price":price, "target":offered_job, "damage":1, "dregs":run.dregs,
		"weapon":run.held_weapon_name(0), "hp":run.hp}

func words(cue: String, values := {}) -> String:
	return BOOKS[current].read(cue, context().merged(values, true))

func trade_label(code: String) -> String:
	if code == "leave": return words("leave")
	var hand := int(code.right(1))
	return words("trade_left" if hand else "trade_right", {"weapon":run.held_weapon_name(hand)})

# Stable action IDs stay separate from the captions, even when two captions match.
func ask(cue: String, actions: Array, captions := []):
	run.state = "visitor"
	line = run.start_pages(words(cue))
	age = 0.0
	choices = actions
	labels = captions
	if labels.is_empty():
		for i in choices.size():
			labels.append(words(cue + "_choice_" + str(i+1)))

func finish(message := ""):
	var tile = run.tiles[index]
	tile.dead = true
	var body = tile.obj
	var fade = body.create_tween()
	fade.tween_method(func(a): body.sprite.material_override.set_shader_parameter("retreat_fade", a),0.0,1.0,0.55)
	fade.tween_callback(body.hide)
	if run.near == index: run.near = -1
	if run.fight == index: run.fight = -1
	run.state = "run"
	if not message.is_empty(): run.say(message)

func fight(talkable := false):
	var tile = run.tiles[index]
	tile.kind = "foe"
	tile.obj.talking = false
	tile.obj.can_talk = talkable
	tile.obj.timer = maxf(tile.obj.timer, 1.0)
	run.near = index
	run.fight = index
	run.state = "run"
	mark_target(index)

func can_trade(h: int) -> bool:
	return not cursed[h] and (h == 0 or run.arm) and run.equipped[h] in ["sword","branch","greatsword"]

func hand_locked(h: int) -> bool:
	if run.offered_weapon in run.TWO_HANDED: return true in cursed
	return cursed[h] or (trade_hand >= 0 and h != trade_hand)

func offer(kind: String, source: String, h := -1):
	finish()
	gift = source
	trade_hand = h
	run._offer_weapon(kind)
	run.offer_from_chest = false
	run.pending_merchant_item = -1
	run.state = "weapon_offer"

func pay(price: int) -> bool:
	if run.spend_dregs(price): return true
	ask("broke", ["leave"])
	return false

func pick(i: int):
	if run.state != "visitor" or run.paused or i < 0 or i >= choices.size(): return
	run.audio.play("ui_hover")
	var action: String = choices[i]
	match action:
		"leave": finish()
		"fight": fight()
		"trade0","trade1": offer("crossbow","trade",int(action.right(1)))
		"bell":
			bell = true
			finish(BOOKS["blind"].read("received", context()))
		"sword","tome": offer(action,"knight")
		"heal":
			run.hp = run.maximum
			finish(BOOKS["knight"].read("healed", context()))
		"vanish":
			ask("sump_vanish", ["leave"])
		"improve","restore":
			var opts := []
			var buttons := []
			for stat in ["ATK","SPD","CHARM","LUCK"]:
				if action == "improve" or run.get(stat_key(stat)) > 0:
					opts.append(action + stat)
					buttons.append(words("label_" + stat.to_lower()))
			if action == "improve" or opts.size() > 2:
				ask(action, [action+"_body", action+"_fortune", "leave"], [words("label_body"), words("label_fortune"), words("label_leave")])
				return
			opts.append("leave")
			buttons.append(words("label_leave"))
			ask("no_skills" if opts.size()==1 else "one_skill", opts, buttons)
		"improve_body","improve_fortune","restore_body","restore_fortune":
			var parts := action.split("_")
			var opts := []
			var buttons := []
			for stat in (["ATK","SPD"] if parts[1]=="body" else ["CHARM","LUCK"]):
				if parts[0]=="improve" or run.get(stat_key(stat))>0:
					opts.append(parts[0]+stat)
					buttons.append(words("label_" + stat.to_lower()))
			opts.append(parts[0])
			buttons.append(words("label_back"))
			ask("pick_skill" if opts.size()>1 else "empty", opts, buttons)
		"contract":
			contract = offered_job
			contract_start = index
			finish(BOOKS["kalabasa"].read("accepted", context()))
		"guide":
			if pay(guide_price):
				guided = true
				finish(BOOKS["guide"].read("hired", context()))
		"rob":
			settle(index,false)
			run.dregs = 0
			finish(BOOKS["bandit"].read("paid", context()))
		"statue": ask("listen", ["SPD", "CHARM", "ATK"])
		"destroy": finish(BOOKS["statue"].read("destroyed", context()))
		"SPD","CHARM","ATK":
			boost(action,1)
			finish(words("reward", {"stat":action}))
		"blood":
			finish(BOOKS["vampire"].read("paid", context()))
			run.damage(1)
		"curse": offer("sword","curse")
		"crimson":
			crimson = true
			finish(BOOKS["tree"].read("accepted", context()))
		"spore":
			poison = true
			finish(BOOKS["spore"].read("accepted", context()))
		"broth":
			if run.hp == run.maximum:
				finish(BOOKS["mushroom"].read("full_health", context()))
			elif pay(healer_price):
				run.hp = mini(run.maximum,run.hp+3)
				run.audio.play("heal")
				finish(BOOKS["mushroom"].read("healed", context()))
		"listen": ask("plea", ["mercy", "spare"])
		"mercy":
			run.hit(index,run.tiles[index].obj.hp)
			if run.state == "visitor": run.state = "run"
		"spare": finish(BOOKS["flesh"].read("spared", context()))
		"pass_ogre": finish(BOOKS["ogre"].read("pleaded", context()))
		"reason_ogre":
			var save := ConfigFile.new()
			save.set_value("unlocks","branch",true)
			var result := save.save(club_save)
			ask("reason", ["club", "leave"])
			speaker = words("unlock" if result == OK else "save_error")
		"club": offer("branch","ogre")
		"reason_sister":
			run.grant_dregs(8)
			run.charm += 1
			ask("reason", ["sister_done"])
		"sister_done": finish(BOOKS["sister"].read("reward", context()))
		"remember":
			ask("last_words", ["fight"])
		"improveATK","improveSPD","improveCHARM","improveLUCK","restoreATK","restoreSPD","restoreCHARM","restoreLUCK":
			var gain := action.begins_with("improve")
			var stat := action.trim_prefix("improve").trim_prefix("restore")
			if gain and (run.hp<=1 or crimson):
				ask("fatal_trade", ["leave"])
				return
			boost(stat,1 if gain else -1)
			if gain: run.damage(1)
			else: run.hp=run.maximum
			finish(words("result", {"change":"+1" if gain else "-1", "stat":stat}))

func stat_key(stat: String) -> String:
	return {"ATK":"bonus_damage","SPD":"speed","CHARM":"charm","LUCK":"luck"}[stat]

func boost(stat: String, amount: int):
	var key := stat_key(stat)
	run.set(key,run.get(key)+amount)

func special_talk(idx: int) -> bool:
	var tile = run.tiles[idx]
	var id: String = tile.get("visitor","")
	if id not in ["flesh","ogre","sister","knight_fallen"]: return false
	index = idx
	current = id
	speaker = words(SPEAKERS.get(current, "speaker"))
	run.release_shield(false)
	tile.obj.mode = "idle"
	tile.obj.timer = 1.2
	tile.obj.talking = true
	run.projectile = -1
	run.clear_bolts()
	match id:
		"flesh": ask("greeting", ["listen"])
		"ogre": ask("greeting", ["pass_ogre", "reason_ogre", "fight"])
		"sister": ask("greeting", ["fight", "reason_sister", "fight"])
		"knight_fallen": ask("confrontation", ["remember"])
	return true


func mark_target(idx: int):
	if contract.is_empty() or target_idx >= 0: return
	var tile = run.tiles[idx]
	if contract == "merchant" and tile.kind == "merchant":
		target_idx = idx
	elif contract == "human" and (tile.kind == "foe" or tile.get("visitor","") == "bandit") and tile.obj.enemy_type == "human":
		target_idx = idx
	if target_idx == idx: run.say(BOOKS["kalabasa"].read("marked", context()))

func settle(idx: int, slain: bool):
	if idx < 0 or idx != target_idx or contract.is_empty(): return
	target_idx = -1
	contract = ""
	if slain:
		run.grant_dregs(12)
		contracts_done += 1
		if contracts_done == 1:
			next_visit = run.active_layer
		run.say(BOOKS["kalabasa"].read("fulfilled", context()))
	else:
		collector = true
		run.say(BOOKS["kalabasa"].read("broken", context()))

func on_strike(tile):
	if not poison or tile.obj.hp <= 0: return
	if not tile.get("venom",0): tile.venom_time = poison_interval
	tile.venom = poison_ticks
	tile.obj.sprite.material_override.set_shader_parameter("poisoned",true)

func tick_poison(idx: int, tile, dt: float):
	tile.venom_time -= dt
	if tile.venom_time > 0: return
	tile.venom -= 1
	tile.venom_time += poison_interval
	if tile.venom == 0:
		tile.obj.sprite.material_override.set_shader_parameter("poisoned",false)
	run.hit(idx,1,0.0,false,true)
	if tile.obj.hp > 0: run.say(BOOKS["spore"].read("poison_damage", context()))

func guide_direction(junction: int) -> int:
	if not guided or run.active_layer != 2 or not run.tiles.has(junction): return 9
	var tile = run.tiles[junction]
	if tile.paths.size() < 2: return 9
	if not tile.has("wisp"):
		tile.wisp = tile.paths.keys().pick_random()
	return tile.wisp

func follow(junction: int, direction: int):
	if direction == 9 or guide_direction(junction) != direction: return
	var w = run.world
	# Move only future landmarks. Never skip generated rooms or a boss lead-up.
	var earliest: int = w.tail + 5
	if w.next_merchant_tile > earliest and w.next_merchant_tile < w.next_boss_tile:
		w.next_merchant_tile = maxi(earliest, w.next_merchant_tile - shortcut_tiles)
	if w.next_boss_tile > earliest + 20 and w.next_boss_tile <= w.layer_start_tile + w.layer_span(2) + 5:
		var limit := earliest + 20
		if w.next_merchant_tile < w.next_boss_tile:
			limit = maxi(limit,w.next_merchant_tile+24)
		w.next_boss_tile = mini(w.next_boss_tile,maxi(limit,w.next_boss_tile-shortcut_tiles))
	run.say(BOOKS["guide"].read("shortcut", context()))
