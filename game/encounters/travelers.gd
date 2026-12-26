extends Node

# Each regular visit consumes one slot. Promises and contracts have their own slots.
@export_range(1, 2) var visits_per_layer := 2
@export_range(0.0, 1.0) var wandering_chance := 0.35
@export_range(1, 40) var first_visit_tile := 14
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

const NAMES := {
	"rogue":"Crossbow Rogue", "blind":"The Blind Swordswoman", "knight":"A Friendly Knight",
	"knight_sump":"A Familiar Knight", "knight_fallen":"The Crimson Knight",
	"sister":"The Lost Sister", "doctor":"Plague Doctor", "flesh":"The Beggar",
	"kalabasa":"Kalabasa", "guide":"The Lamplighter", "statue":"The Moai",
	"ogre":"The Ogre", "vampire":"The Pale Lady", "peddler":"The Stranger",
	"tree":"The Crimson Tree", "spore":"The Spore", "mushroom":"A Friendly Mushroom",
	"bandit":"Highwayman"
}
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
	return pool.filter(func(id): return NAMES.has(id) and not seen.has(id))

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
	elif layer == 2 and bell and local >= int(span * 0.29):
		id = "sister"
	elif layer == 3 and knight == 2 and local >= int(span * 0.29):
		id = "knight_fallen"
	elif next_visit >= 0 and layer >= next_visit and not seen.has("return_visit") and (layer == 3 or (n < w.next_merchant_tile - 14 and w.next_merchant_tile < w.next_boss_tile)):
		id = "return_visit"
	elif visits[layer] < visits_per_layer and local >= (first_visit_tile if visits[layer] == 0 else int(span * 0.63)):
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
	speaker = NAMES[current]
	run.release_shield(false)
	run.audio.play_enemy(tile.obj,"emerge")
	match id:
		"rogue":
			var offers := {}
			for h in [1,0]:
				if can_trade(h):
					offers[("Left" if h else "Right") + "\n" + run.held_weapon_name(h)] = "trade%d" % h
			offers["Leave"] = "leave"
			ask("Bolts are scarce. Trade me a blade or a club for my crossbow?", offers)
		"blind":
			ask("I can defend myself. My sister wore a bell like this. Listen for it beneath the trees.", {"Take bell":"bell","Decline":"leave"})
		"knight":
			knight = 1
			ask("Another soul heading down? Here. I've more than I can carry.", {"Sword":"sword","Tome":"tome","Heal":"heal"})
		"knight_sump":
			knight = 2
			ask("The CRIMSON... I put my hands in the water. It burns even beneath the water.", {"Reach out":"vanish"})
		"knight_fallen":
			knight = 3
			tile.obj.defeat_farewells = PackedStringArray(["I've... more than I can carry."])
			fight(true)
			run.say("The Crimson Knight")
		"sister":
			bell = false
			fight(true)
			run.say("A little bell answers yours.")
		"doctor":
			ask("One measure of blood for a gift. Or I can take a gift and mend you.", {"Give 1 HP":"improve","Restore HP":"restore","Leave":"leave"})
		"flesh","quarry":
			fight(true)
		"kalabasa","return_visit":
			# Little Belle flees. Never promise a bounty the player cannot claim.
			offered_job = "human" if contracts_done == 0 or tile.layer == 3 else "merchant"
			ask("Kill the next %s you face. Twelve Dregs. Break our pact and I collect in person." % offered_job, {"Accept":"contract","Decline":"leave"})
		"collector":
			collector = false
			ask("A life was promised. Yours will do.", {"Fight":"fight"})
		"guide":
			ask("Follow my light at the forks. You'll reach the trader and the old roots sooner.", {"%d Dregs"%guide_price:"guide","Leave":"leave"})
		"bandit":
			mark_target(idx)
			ask("Every last Dreg. Drop them and walk.", {"Pay all":"rob","Fight":"fight"})
		"statue":
			ask("A stone face listens.", {"Talk":"statue","Destroy":"destroy","Leave":"leave"})
		"ogre":
			fight(true)
			run.say("hmm a human?")
		"vampire":
			ask("One sip. Refuse and I shall take the rest.", {"Give 1 HP":"blood","Refuse":"fight"})
		"peddler":
			ask("A sword for nothing. The hilt remembers the hand that takes it.", {"Inspect":"curse","Leave":"leave"})
		"tree":
			ask("One blow fells lesser foes. Bosses bleed thrice as much. One wound ends you.", {"Accept":"crimson","Leave":"leave"})
		"spore":
			ask("Your strikes will poison. Each kill costs 1 HP unless my venom finishes it.", {"Accept":"spore","Leave":"leave"})
		"mushroom":
			ask("A warm broth bubbles in its cap. Restore 3 HP?", {"%d Dregs"%healer_price:"broth","Leave":"leave"})

func ask(text: String, options: Dictionary):
	run.state = "visitor"
	line = text
	age = 0.0
	labels = options.keys()
	choices = options.values()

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
	return not cursed[h] and (h == 0 or run.arm) and run.equipped[h] in ["sword","branch"]

func hand_locked(h: int) -> bool:
	if run.offered_weapon == "branch": return true in cursed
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
	ask("You don't have enough Dregs.",{"Leave":"leave"})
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
			finish("You take the little bell.")
		"sword","tome": offer(action,"knight")
		"heal":
			run.hp = run.maximum
			finish("Wounds mended.")
		"vanish":
			ask("His gauntlets are empty before you touch them.", {"Continue":"leave"})
		"improve","restore":
			var opts := {}
			for stat in ["ATK","SPD","CHARM","LUCK"]:
				if action == "improve" or run.get(stat_key(stat)) > 0:
					opts[stat] = action + stat
			if action == "improve" or opts.size() > 2:
				ask("Give 1 HP for a skill." if action=="improve" else "Give a skill point to restore all HP.",{"Body":action+"_body","Fortune":action+"_fortune","Leave":"leave"})
				return
			opts["Leave"] = "leave"
			ask("No spare skills to trade." if opts.size()==1 else "Lose one skill point to restore all HP.",opts)
		"improve_body","improve_fortune","restore_body","restore_fortune":
			var parts := action.split("_")
			var opts := {}
			for stat in (["ATK","SPD"] if parts[1]=="body" else ["CHARM","LUCK"]):
				if parts[0]=="improve" or run.get(stat_key(stat))>0: opts[stat]=parts[0]+stat
			opts["Back"]=parts[0]
			ask("Which skill?" if opts.size()>1 else "You have nothing here to trade.",opts)
		"contract":
			contract = offered_job
			contract_start = index
			finish("Pact sealed. Next %s."%contract)
		"guide":
			if pay(guide_price):
				guided = true
				finish("Follow the golden light.")
		"rob":
			settle(index,false)
			run.dregs = 0
			finish("You pass with empty pockets.")
		"statue": ask("The stone waits for your words.", {"Plead":"SPD","Reason":"CHARM","Threaten":"ATK"})
		"destroy": finish("Something far below opens its eyes.")
		"SPD","CHARM","ATK":
			boost(action,1)
			finish("+1 "+action)
		"blood":
			finish("The lady drinks.")
			run.damage(1)
		"curse": offer("sword","curse")
		"crimson":
			crimson = true
			finish("CRIMSON runs through you.")
		"spore":
			poison = true
			finish("The spores take root.")
		"broth":
			if run.hp == run.maximum:
				finish("Already healthy.")
			elif pay(healer_price):
				run.hp = mini(run.maximum,run.hp+3)
				run.audio.play("heal")
				finish("Warmth returns.")
		"listen": ask("End... it... end... me.",{"End it":"mercy","Spare":"spare"})
		"mercy":
			run.hit(index,run.tiles[index].obj.hp)
			if run.state == "visitor": run.state = "run"
		"spare": finish("It falls silent.")
		"pass_ogre": finish("The ogre steps aside.")
		"reason_ogre":
			var save := ConfigFile.new()
			save.set_value("unlocks","branch",true)
			var result := save.save(club_save)
			ask("They expect a brute. I prefer verse. Take my club. I have a recital to attend.", {"Take club":"club","Leave":"leave"})
			speaker = "Heavy Branch unlocked" if result == OK else "Unlock failed to save"
		"club": offer("branch","ogre")
		"reason_sister":
			run.grant_dregs(8)
			run.charm += 1
			ask("She still looks for me? Tell her I died before the forest.", {"Continue":"sister_done"})
		"sister_done": finish("+1 CHARM   +8 Dregs")
		"remember":
			ask("I've... more than I can carry.", {"Fight":"fight"})
		"improveATK","improveSPD","improveCHARM","improveLUCK","restoreATK","restoreSPD","restoreCHARM","restoreLUCK":
			var gain := action.begins_with("improve")
			var stat := action.trim_prefix("improve").trim_prefix("restore")
			if gain and (run.hp<=1 or crimson):
				ask("That would kill you.",{"Leave":"leave"})
				return
			boost(stat,1 if gain else -1)
			if gain: run.damage(1)
			else: run.hp=run.maximum
			finish(("+1 " if gain else "-1 ")+stat)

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
	speaker = NAMES[id]
	run.release_shield(false)
	tile.obj.mode = "idle"
	tile.obj.timer = 1.2
	tile.obj.talking = true
	run.projectile = -1
	run.clear_bolts()
	match id:
		"flesh": ask("Don't... deal...",{"Listen":"listen"})
		"ogre": ask("I know what they say about my kind. Do you believe them?",{"Plead":"pass_ogre","Reason":"reason_ogre","Threaten":"fight"})
		"sister": ask("The heads snap at the sound of the bell.",{"Plead":"fight","Reason":"reason_sister","Threaten":"fight"})
		"knight_fallen": ask("Crimson leaks through his visor. He lowers his sword.",{"Speak":"remember"})
	return true


func mark_target(idx: int):
	if contract.is_empty() or target_idx >= 0: return
	var tile = run.tiles[idx]
	if contract == "merchant" and tile.kind == "merchant":
		target_idx = idx
	elif contract == "human" and (tile.kind == "foe" or tile.get("visitor","") == "bandit") and tile.obj.enemy_type == "human":
		target_idx = idx
	if target_idx == idx: run.say("Kalabasa's mark")

func settle(idx: int, slain: bool):
	if idx < 0 or idx != target_idx or contract.is_empty(): return
	target_idx = -1
	contract = ""
	if slain:
		run.grant_dregs(12)
		contracts_done += 1
		if contracts_done == 1:
			next_visit = run.active_layer
		run.say("Pact fulfilled. +12 Dregs")
	else:
		collector = true
		run.say("Kalabasa will collect.")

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
	if tile.obj.hp > 0: run.say("Poison -1")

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
	run.say("A shorter path")
