extends SceneTree
# Run with: godot --headless --path . --script res://tests/check_dregs_and_merchant.gd
var errors := 0

func expect(ok: bool, description: String):
	if not ok:
		errors += 1
		push_error(description)

func _initialize():
	call_deferred("verify")

func verify():
	seed(101)
	var g = load("res://game/scenes/main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.reset_run(false)
	g.weapons.reset_playback()
	g.transitioning = false

	expect(g.dregs == 0, "Dregs must start at 0, got %d" % g.dregs)
	expect(not g.prosthetic_arm and g.bonus_damage == 0, "Run modifiers must start clean")

	# Prepare a controlled tile ahead of player for enemy, chest, and dialogue rewards
	var idx: int = int(g.p) + 2
	if not g.tiles.has(idx):
		g.generate()
	var tile = g.tiles[idx]
	tile.paths = {}

	# 1. Per-enemy Dregs rewards and popup verification
	var expected_rewards := {
		"res://game/enemies/skeleton.tscn": 1,
		"res://game/enemies/spider.tscn": 1,
		"res://game/enemies/wraith.tscn": 2,
		"res://game/enemies/bandit.tscn": 2,
		"res://game/enemies/undead.tscn": 3,
		"res://game/enemies/slime.tscn": 3,
	}
	for path in expected_rewards:
		if tile.get("obj") != null and is_instance_valid(tile.obj):
			tile.obj.queue_free()
		var foe = load(path).instantiate()
		tile.node.add_child(foe)
		tile.obj = foe
		tile.kind = "foe"
		tile.dead = false
		foe.start_encounter(0.0)
		var reward: int = expected_rewards[path]
		expect(foe.dregs_reward == reward, "%s dregs_reward expected %d got %d" % [path, reward, foe.dregs_reward])
		var before: int = g.dregs
		g.near = idx
		g.fight = idx
		g.hit(idx, foe.hp + 10)
		expect(g.dregs == before + reward, "Killing %s should grant +%d Dregs" % [path, reward])
		expect(g.dregs_popup == "+%d Dregs" % reward and g.dregs_popup_t > 0.0, "Killing %s did not set Dregs popup" % path)

	# 2. Chest scrap (+2 Dregs) vs non-chest discard
	if tile.get("obj") != null and is_instance_valid(tile.obj):
		tile.obj.queue_free()
	var chest = preload("res://game/encounters/treasure_chest.tscn").instantiate()
	chest.slime_ambush_chance = 0.0
	tile.node.add_child(chest)
	tile.obj = chest
	tile.kind = "relic"
	tile.dead = false
	g.treasure_index = idx
	g.state = "treasure"
	g.decide_treasure(true)
	expect(g.state == "weapon_offer" and g.offer_from_chest, "Opening chest should mark offer_from_chest = true")
	g.ui.refresh()
	expect(g.ui.get_node("Relic/BottomRow/Slot2").text == "Scrap (+2)", "Chest offer discard button should read 'Scrap (+2)'")
	var dregs_before_scrap: int = g.dregs
	g.pickup_choice(1) # Scrap
	expect(g.state == "run" and g.dregs == dregs_before_scrap + 2, "Scrapping chest weapon should grant +2 Dregs")
	expect(g.dregs_popup == "+2 Dregs", "Scrapping chest weapon should show '+2 Dregs' popup")

	# 3. Dialogue rewards: Bandit ("human") Threaten = +1..2 Dregs; Skeleton/Spider do not grant; Plead/Reason on human do not grant
	if tile.get("obj") != null and is_instance_valid(tile.obj):
		tile.obj.queue_free()
	var bandit = load("res://game/enemies/bandit.tscn").instantiate()
	tile.node.add_child(bandit)
	tile.obj = bandit
	tile.kind = "foe"
	tile.dead = false
	bandit.start_encounter(0.0)
	bandit.talk_chances = Vector3(1.0, 1.0, 1.0)
	bandit.wounded_chances = Vector3(1.0, 1.0, 1.0)

	g.talk_enemy = idx
	var dregs_before_plead: int = g.dregs
	g.talk_choice(0) # Plead
	expect(g.talk_spared and g.dregs == dregs_before_plead, "Plead should not grant Dregs")

	g.talk_choice(2) # Threaten on human
	expect(g.talk_spared and g.dregs >= dregs_before_plead + 1 and g.dregs <= dregs_before_plead + 2, "Successful Threaten on human should grant +1..2 Dregs")

	bandit.queue_free()
	var skel = load("res://game/enemies/skeleton.tscn").instantiate()
	tile.node.add_child(skel)
	tile.obj = skel
	skel.start_encounter(0.0)
	skel.talk_chances = Vector3(1.0, 1.0, 1.0)
	g.talk_enemy = idx
	var dregs_before_skel: int = g.dregs
	g.talk_choice(2) # Threaten on non-human
	expect(g.talk_spared and g.dregs == dregs_before_skel, "Threaten on non-human should not grant Dregs")

	# 4. Prophet Merchant tests (including guaranteed Iron Prosthetic when arm missing)
	if tile.get("obj") != null and is_instance_valid(tile.obj):
		tile.obj.queue_free()
	var prophet = preload("res://game/encounters/prophet_merchant.tscn").instantiate()
	tile.node.add_child(prophet)
	tile.obj = prophet
	tile.kind = "merchant"
	tile.dead = false
	expect(prophet.merchant_name == "The Prophet", "Prophet merchant_name mismatch")
	var mat := prophet.get_node("Illustration").material_override as ShaderMaterial
	var tex = mat.get_shader_parameter("illustration") if mat else null
	expect(tex is Texture2D and tex.resource_path.ends_with("Prophet.jpg"), "Prophet illustration missing Prophet.jpg")

	g.arm = false
	g.state = "run"
	g.dregs = 1 # Insufficient for any item (min cost = 2)
	g.open_merchant(idx)
	expect(g.state == "merchant" and g.active_merchant == prophet, "open_merchant should enter merchant state")
	expect(prophet.stock.size() == 3, "Prophet must roll 3 items, got %d" % prophet.stock.size())
	var w_count := 0
	var s_count := 0
	var prosth_slot := -1
	var weapon_slot := -1
	for i in prophet.stock.size():
		var item: Dictionary = prophet.stock[i]
		if item["kind"] == "weapon":
			w_count += 1
			weapon_slot = i
		else:
			s_count += 1
			if item["supply_id"] == "prosthetic":
				prosth_slot = i
	expect(w_count >= 1 and w_count <= 2 and s_count >= 1 and s_count <= 2, "Expected 1-2 weapons & 1-2 supplies, got %dw / %ds" % [w_count, s_count])
	expect(prosth_slot >= 0, "Expected Iron Prosthetic guaranteed when left arm is missing")

	# Insufficient Dregs rejection
	g.buy_merchant_item(prosth_slot)
	expect(g.dregs == 1 and not prophet.stock[prosth_slot]["sold"] and not g.arm, "Should reject purchase when Dregs insufficient")
	expect(g.merchant_line in prophet.broke_lines, "Insufficient Dregs should show Prophet broke dialogue")

	# Purchase Iron Prosthetic with enough Dregs -> restores left arm & slows left-hand cooldown
	var prosth_cost: int = int(prophet.stock[prosth_slot]["cost"])
	g.dregs = 15
	g.buy_merchant_item(prosth_slot)
	expect(g.arm and g.prosthetic_arm, "Buying Iron Prosthetic must restore arm and set prosthetic_arm = true")
	expect(g.dregs == 15 - prosth_cost and prophet.stock[prosth_slot]["sold"], "Iron Prosthetic purchase did not deduct cost or mark sold")
	var base_left_cd: float = g.cam.action_cooldown(g.slots[0]) # Shield · L in starter layout
	var base_right_cd: float = g.cam.action_cooldown(g.slots[1]) # Slash · R
	expect(is_equal_approx(g.slot_cooldown(0), base_left_cd * 1.45), "Prosthetic should slow left-hand cooldown to 1.45x")
	expect(is_equal_approx(g.slot_cooldown(1), base_right_cd), "Prosthetic should not slow right-hand cooldown")

	# Purchase weapon -> Back refunds Dregs; completing purchase returns to merchant
	var w_cost: int = int(prophet.stock[weapon_slot]["cost"])
	var dregs_before_w: int = g.dregs
	g.buy_merchant_item(weapon_slot)
	expect(g.state == "weapon_hand" and g.dregs == dregs_before_w - w_cost, "Buying weapon should deduct Dregs and open hand selection")
	g.pickup_choice(-1) # Back -> refund
	expect(g.state == "merchant" and g.dregs == dregs_before_w and not prophet.stock[weapon_slot]["sold"], "Backing out of merchant weapon hand choice should refund Dregs")

	g.buy_merchant_item(weapon_slot)
	g.pickup_choice(0) # Right hand
	var act_count: int = g.weapon_actions().size()
	for ai in act_count:
		g.pickup_choice(ai)
	g.pickup_choice(-1) # Confirm
	for si in act_count:
		g.pickup_choice(si)
	expect(g.state == "merchant" and prophet.stock[weapon_slot]["sold"], "Completing merchant weapon purchase should return to merchant shop")

	# Test other supply effects directly
	prophet.stock.assign([
		{"kind": "supply", "supply_id": "heal", "name": "Tallow Draught", "subtitle": "Heal +2 HP", "cost": 2, "sold": false},
		{"kind": "supply", "supply_id": "max_hp", "name": "Vitality Salve", "subtitle": "+1 Max HP", "cost": 5, "sold": false},
		{"kind": "supply", "supply_id": "whetstone", "name": "Whetstone Ash", "subtitle": "+1 Damage", "cost": 4, "sold": false},
	])
	g.hp = 2
	g.dregs = 20
	g.buy_merchant_item(0) # heal +2
	expect(g.hp == 4 and g.dregs == 18, "Tallow Draught should heal +2 HP and cost 2 Dregs")
	var prev_max: int = g.maximum
	g.buy_merchant_item(1) # max_hp +1
	expect(g.maximum == prev_max + 1 and g.hp == 5 and g.dregs == 13, "Vitality Salve should add +1 Max HP")
	g.buy_merchant_item(2) # whetstone +1 dmg
	expect(g.bonus_damage == 1 and g.dregs == 9, "Whetstone Ash should add +1 bonus_damage")

	g.leave_merchant()
	expect(g.state == "run" and tile.dead and not prophet.visible, "leave_merchant should resume run and mark merchant dead")

	# 5. Death / reset_run clears Dregs and run bonuses
	g.reset_run(false)
	expect(g.dregs == 0 and g.bonus_damage == 0 and not g.prosthetic_arm, "reset_run should reset dregs, bonus_damage, and prosthetic_arm")

	g.queue_free()
	await process_frame
	print("Dregs and Merchant checks: ", errors, " failures")
	quit(int(errors > 0))
