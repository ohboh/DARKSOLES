extends SceneTree
# Run with: godot --headless --path . --script res://tests/check_tome_and_cross.gd
var errors := 0

func expect(ok: bool, description: String):
	if not ok:
		errors += 1
		push_error(description)

func _initialize():
	call_deferred("verify")

func verify():
	var enemy_expectations := {
		"res://game/enemies/skeleton.tscn": "undead",
		"res://game/enemies/wraith.tscn": "undead",
		"res://game/enemies/undead.tscn": "undead",
		"res://game/enemies/bandit.tscn": "human",
		"res://game/enemies/spider.tscn": "beast",
		"res://game/enemies/slime.tscn": "ooze",
	}
	for path in enemy_expectations:
		var enemy = load(path).instantiate()
		root.add_child(enemy)
		var expected: String = enemy_expectations[path]
		expect(enemy.enemy_type == expected, "%s enemy_type expected %s got %s" % [path, expected, enemy.enemy_type])
		expect(enemy.is_undead() == (expected == "undead"), "%s is_undead mismatch" % path)
		enemy.queue_free()

	var chest = load("res://game/encounters/treasure_chest.tscn").instantiate()
	for kind in ["sword", "shield", "tome", "cross"]:
		expect(kind in chest.weapon_pool, "treasure_chest weapon_pool missing %s" % kind)
	chest.queue_free()

	var g = load("res://game/scenes/main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.reset_run(false)
	g.weapons.reset_playback()
	g.transitioning = false

	# Dusty Tome pickup into left hand (index 1)
	g.offered_weapon = "tome"
	g.offer = g.weapon_name("tome")
	expect(g.offer == "Dusty Tome", "Tome display name mismatch")
	expect(g.weapon_actions() == ["Fireball", "Mend"], "Tome actions mismatch")
	g.state = "weapon_offer"
	g.pickup_choice(0) # Take
	g.pickup_choice(1) # Left hand
	g.pickup_choice(0) # Fireball
	g.pickup_choice(1) # Mend
	g.pickup_choice(-1) # Confirm
	g.pickup_choice(0) # Slot 0
	g.pickup_choice(2) # Slot 2
	expect(g.equipped == ["sword", "tome"], "Expected [sword, tome], got %s" % [g.equipped])
	expect(g.slots == ["Fireball", "Slash", "Mend"], "Expected Tome slots, got %s" % [g.slots])
	expect(g.slot_hands == [1, 0, 1], "Expected [1, 0, 1] hands, got %s" % [g.slot_hands])
	var sword_ap := g.weapons.rigs[0].players[0] as AnimationPlayer
	var shield_ap := g.weapons.rigs[1].players[1] as AnimationPlayer
	for clip in ["Sword_Draw", "Sword_Idle", "Sword_Parry", "Sword_Slash_1", "Sword_Slash_2", "Sword_Slash_3", "Sword_toIdle"]:
		expect(sword_ap.has_animation(clip), "SwordAnimations missing %s" % clip)
	for clip in ["Shield_Bash", "Shield_Idle", "Shield_Parry", "Shield_Use", "Shield_toIdle"]:
		expect(shield_ap.has_animation(clip), "ShieldAnimations missing %s" % clip)

	expect(is_equal_approx(g.weapons.rigs[1].scale.x, -1.0), "Left-hand tome should be mirrored")
	var rig_node = g.weapons.rigs[1].get_node("Rig")
	var tome_node = rig_node.get_node("Book_armature")
	expect(tome_node.visible, "Book_armature should be visible on LeftHand")
	expect(not rig_node.get_node("Sword_armature").visible, "Sword_armature should be hidden when tome equipped")
	expect(not rig_node.get_node("Shield_armature").visible, "Shield_armature should be hidden when tome equipped")
	expect(rig_node.find_children("*", "Camera3D", true, false).is_empty(), "Rig must strip Camera3D after setup")
	expect(tome_node.find_children("*", "Light3D", true, false).is_empty(), "Book_armature must strip embedded Light3D")
	var tome_meshes: Array = tome_node.find_children("*", "MeshInstance3D", true, false)
	expect(not tome_meshes.is_empty(), "Book_armature should contain animated Book MeshInstance3D")
	var tome_anim := rig_node.get_node_or_null("BookAnimations") as AnimationPlayer
	expect(tome_anim != null and tome_anim.has_animation("OpenBook") and tome_anim.has_animation("CloseBook"), "Rig missing BookAnimations OpenBook/CloseBook")
	var tome_tracked := false
	if not tome_meshes.is_empty():
		var tmat = (tome_meshes[0] as MeshInstance3D).material_override
		for entry in g.weapons.rigs[1].outlined_materials:
			if entry["mat"] == tmat:
				tome_tracked = true
	expect(tome_tracked, "Tome outline material must be tracked in outlined_materials")

	var preview = g.ui.get_node("WeaponPreview")
	preview.show_weapon("tome")
	var prev_meshes: Array = preview.pivot.find_children("*", "MeshInstance3D", true, false)
	expect(not prev_meshes.is_empty(), "Tome preview should render at least 1 MeshInstance3D")
	expect(preview.pivot.find_children("*", "Camera3D", true, false).is_empty(), "Tome preview must strip embedded Camera3D")
	expect(preview.pivot.find_children("*", "Light3D", true, false).is_empty(), "Tome preview must strip embedded Light3D")
	if not prev_meshes.is_empty():
		var pmat := (prev_meshes[0] as MeshInstance3D).material_override as ShaderMaterial
		var patlas = pmat.get_shader_parameter("atlas") if pmat else null
		expect(patlas is Texture2D and "Base_albedo" in patlas.resource_path, "Tome preview material missing Base_albedo texture: %s" % [patlas])

	# Mend test (slot 2)
	g.hp = maxi(1, g.maximum - 2)
	var before_hp: int = g.hp
	g.audio.last_played_event = ""
	g.act(2)
	expect(g.hp == mini(g.maximum, before_hp + g.cam.flask_healing), "Mend did not restore flask_healing")
	expect(g.notice == "Mended", "Mend notice expected 'Mended', got '%s'" % g.notice)
	expect(g.cd[2] > 0.0, "Mend cooldown did not start")
	expect(g.audio.last_played_event == "heal", "Mend should trigger 'heal' SFX, got %s" % g.audio.last_played_event)
	expect(tome_anim != null and tome_anim.is_playing(), "Tome animation should play on Mend cast")

	# Prepare controlled foe tile for Fireball and Banish tests
	var idx: int = int(g.p) + 2
	if not g.tiles.has(idx):
		g.generate()
	var tile = g.tiles[idx]
	if tile.get("obj") != null and is_instance_valid(tile.obj):
		tile.obj.queue_free()
	tile.paths = {}
	tile.kind = "foe"
	tile.dead = false
	var target_foe = load("res://game/enemies/bandit.tscn").instantiate()
	tile.node.add_child(target_foe)
	tile.obj = target_foe
	target_foe.start_encounter(0.0)
	target_foe.hp = 6
	g.near = idx
	g.fight = idx

	# Fireball test (slot 0)
	g.cd[0] = 0.0
	g.audio.last_played_event = ""
	g.act(0)
	expect(g.projectile == idx, "Fireball should target near tile")
	expect(g.audio.last_played_event == "cast", "Fireball should trigger 'cast' SFX, got %s" % g.audio.last_played_event)
	expect(target_foe.hp == 6, "Fireball damage should wait for flight")
	for step in 30:
		g._process(0.016)
		if g.projectile < 0:
			break
	expect(g.projectile < 0, "Fireball flight did not finish")
	expect(target_foe.hp == 6 - g.cam.fireball_damage, "Fireball damage mismatch")
	expect(g.audio.last_played_event == "fire_hit", "Fireball impact should trigger 'fire_hit' SFX, got %s" % g.audio.last_played_event)

	# Stick Cross pickup into right hand (index 0)
	g.offered_weapon = "cross"
	g.offer = g.weapon_name("cross")
	expect(g.offer == "Stick Cross", "Cross display name mismatch")
	expect(g.weapon_actions() == ["Banish"], "Cross actions mismatch")
	g.state = "weapon_offer"
	g.pickup_choice(0) # Take
	g.pickup_choice(0) # Right hand
	g.pickup_choice(0) # Banish
	g.pickup_choice(-1) # Confirm
	g.pickup_choice(1) # Slot 1
	expect(g.equipped == ["cross", "tome"], "Expected [cross, tome], got %s" % [g.equipped])
	expect(g.slots == ["Fireball", "Banish", "Mend"], "Expected [Fireball, Banish, Mend], got %s" % [g.slots])
	expect(g.slot_hands == [1, 0, 1], "Expected [1, 0, 1] hands after cross pickup")
	expect(is_equal_approx(g.weapons.rigs[0].scale.x, 1.0), "Right-hand cross should not be mirrored")
	expect(g.weapons.rigs[0].get_node("CrossPlaceholder").visible, "CrossPlaceholder should be visible on RightHand")

	preview.show_weapon("cross")
	expect(preview.pivot.get_child_count() == 4, "Cross preview should have 4 meshes")

	# Banish with no fight should not trigger cooldown
	g.fight = -1
	g.cd[1] = 0.0
	g.act(1)
	expect(g.cd[1] == 0.0, "Banish with no fight should not start cooldown")

	# Banish against all 6 enemy types
	for path in enemy_expectations:
		if is_instance_valid(tile.obj):
			tile.obj.queue_free()
		var foe = load(path).instantiate()
		tile.node.add_child(foe)
		tile.obj = foe
		tile.kind = "foe"
		tile.dead = false
		foe.start_encounter(0.0)
		foe.hp = 10
		var prev_kills: int = g.kills
		var prev_mode: String = foe.mode
		g.near = idx
		g.fight = idx
		g.cd[1] = 0.0
		g.act(1)
		if foe.is_undead():
			expect(tile.dead and foe.hp <= 0, "Banish should oneshot %s" % path)
			expect(g.kills == prev_kills + 1, "Banish kill count should increment for %s" % path)
			expect(g.notice == "Banished", "Banish undead notice mismatch")
			expect(g.audio.last_played_event == "banish", "Banish undead SFX mismatch: %s" % g.audio.last_played_event)
		else:
			expect(not tile.dead and foe.hp == 10, "Banish should deal 0 damage to %s" % path)
			expect(foe.mode == prev_mode and not foe.was_attacked, "Banish should not alter %s state" % path)
			expect(g.kills == prev_kills, "Banish should not increment kills for %s" % path)
			expect(g.notice == "No effect", "Banish non-undead notice mismatch")
			expect(g.audio.last_played_event == "banish_fail", "Banish non-undead SFX mismatch: %s" % g.audio.last_played_event)
		expect(g.cd[1] > 0.0, "Banish cooldown should start after cast on %s" % path)

	# Sword vs Wooden Shield parry SFX + Shield Raise + Discard Cancel SFX
	g.reset_run(false)
	g.weapons.reset_playback()
	g.transitioning = false
	var p_idx: int = int(g.p) + 1
	if not g.tiles.has(p_idx):
		g.generate()
	var ptile = g.tiles[p_idx]
	if ptile.get("obj") != null and is_instance_valid(ptile.obj):
		ptile.obj.queue_free()
	ptile.paths = {}
	ptile.kind = "foe"
	ptile.dead = false
	var parry_foe = load("res://game/enemies/bandit.tscn").instantiate()
	ptile.node.add_child(parry_foe)
	ptile.obj = parry_foe
	parry_foe.start_encounter(0.0)
	g.near = p_idx
	g.fight = p_idx

	g.cd[0] = 0.0
	g.audio.last_played_event = ""
	g.act(0) # Shield raise in starter layout
	expect(g.audio.last_played_event == "shield_raise", "Shield act should play 'shield_raise', got %s" % g.audio.last_played_event)

	parry_foe.mode = "wind"
	parry_foe.timer = 0.01
	g.cd[2] = 0.0
	g.slots[2] = "Sword Parry"
	g.slot_hands[2] = 0
	g.act(2)
	g.combat(parry_foe, 0.02)
	expect(g.audio.last_played_event == "parry", "Sword Parry should play 'parry', got %s" % g.audio.last_played_event)

	parry_foe.mode = "wind"
	parry_foe.timer = 0.01
	g.cd[2] = 0.0
	g.slots[2] = "Shield Parry"
	g.slot_hands[2] = 1
	g.act(2)
	g.combat(parry_foe, 0.02)
	expect(g.audio.last_played_event == "shield_parry", "Shield Parry should play 'shield_parry', got %s" % g.audio.last_played_event)

	var eq_before: Array = g.equipped.duplicate()
	g.offered_weapon = "cross"
	g.state = "weapon_offer"
	g.audio.last_played_event = ""
	g.pickup_choice(1) # Discard
	expect(g.state == "run" and g.equipped == eq_before, "Discarding offer should preserve equipped weapons")
	expect(g.audio.last_played_event == "ui_cancel", "Discard should play 'ui_cancel', got %s" % g.audio.last_played_event)

	# Arm loss blocks left-hand Tome actions without starting cooldown
	g.equipped = ["cross", "tome"]
	g.slots = ["Fireball", "Banish", "Mend"]
	g.slot_hands = [1, 0, 1]
	g.weapons.configure(g.equipped)
	g.arm = false
	g.cd[0] = 0.0
	g.cd[2] = 0.0
	g.hp = 2
	g.projectile = -1
	g.near = p_idx
	g.fight = p_idx
	g.act(0)
	g.act(2)
	expect(g.projectile == -1 and g.cd[0] == 0.0, "Arm loss should block left-hand Fireball")
	expect(g.hp == 2 and g.cd[2] == 0.0, "Arm loss should block left-hand Mend")

	g.queue_free()
	await process_frame
	print("Tome, Cross, and Enemy Type checks: ", errors, " failures")
	quit(int(errors > 0))
