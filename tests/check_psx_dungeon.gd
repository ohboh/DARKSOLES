extends SceneTree
# Run with: godot --headless --path . --script res://tests/check_psx_dungeon.gd
var failures := 0

func check(ok: bool, detail: String):
	if not ok:
		failures += 1
		push_error(detail)

func _initialize():
	call_deferred("verify")

func verify():
	var module_paths := [
		"res://game/world/modules/deck.tscn",
		"res://game/world/modules/wall.tscn",
		"res://game/world/modules/arch.tscn",
		"res://game/world/modules/jamb.tscn",
		"res://game/world/modules/sconce.tscn",
		"res://game/world/modules/doorway.tscn",
		"res://game/world/modules/doorway_2.tscn",
		"res://game/world/modules/doorway_3.tscn",
		"res://game/world/modules/descending_flight.tscn",
		"res://game/world/corridor.tscn",
	]
	for path in module_paths:
		var packed := load(path) as PackedScene
		check(packed != null, "Failed to load module: %s" % path)
		if packed:
			var inst := packed.instantiate()
			check(inst != null, "Failed to instantiate module: %s" % path)
			if inst:
				inst.free()

	var cache: Dictionary = {}
	var psx_shader := preload("res://game/rendering/shaders/psx_dungeon.gdshader")
	var omen_shader := preload("res://game/rendering/shaders/route_omen.gdshader")

	# Straight hall + PsxMaterial coverage + AnimationPlayer loops
	var hall := preload("res://game/world/corridor.tscn").instantiate()
	root.add_child(hall)
	hall.configure(0, {}, "hall", 1.05, cache, "")
	var anim_count := 0
	for player in hall.find_children("*", "AnimationPlayer", true, false):
		anim_count += 1
		check(player.is_playing(), "Sconce/prop AnimationPlayer is not playing")
	check(anim_count > 0, "Expected at least one AnimationPlayer in lit corridor")
	for mi in hall.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		if mi.material_override is ShaderMaterial and mi.material_override.shader == omen_shader:
			continue
		for s in mi.mesh.get_surface_count():
			var mat = mi.get_active_material(s)
			check(mat is ShaderMaterial and mat.shader == psx_shader, "Surface on %s missing psx_dungeon shader" % mi.name)
	check(cache.size() > 0, "Expected PsxMaterial cache to be populated")
	check(hall.get_node_or_null("MergedStatic") != null, "Expected MergedStatic batch on configured corridor")
	hall.queue_free()

	# All 6 junction topologies
	var exit_cases := [
		{-1: "foe"},
		{1: "shrine"},
		{-1: "relic", 1: "foe"},
		{-1: "foe", 0: "relic"},
		{0: "shrine", 1: "foe"},
		{-1: "foe", 0: "shrine", 1: "relic"},
	]
	for exits in exit_cases:
		var j := preload("res://game/world/corridor.tscn").instantiate()
		root.add_child(j)
		j.configure(1, exits, "hall", 1.05, cache, "")
		check(j.get_node("Deck/Vault").get_child_count() == 1, "Junction vault missing for %s" % [exits])
		j.queue_free()

	# Audio bank validation + Doorway variants + update_door() distinct SFX
	var audio_probe := preload("res://game/audio/game_audio.gd").new()
	root.add_child(audio_probe)
	for event_name in audio_probe.SOUNDS:
		var entry = audio_probe.SOUNDS[event_name]
		if entry is Array:
			check(not entry.is_empty(), "Empty audio pool for event: %s" % event_name)
			for item in entry:
				check(item is AudioStream, "Invalid stream in pool for event: %s" % event_name)
		else:
			check(entry is AudioStream, "Invalid stream for event: %s" % event_name)

	var door_cases := [
		{"scene": preload("res://game/world/modules/doorway.tscn"), "expected_sfx": "door"},
		{"scene": preload("res://game/world/modules/doorway_2.tscn"), "expected_sfx": "door_iron"},
		{"scene": preload("res://game/world/modules/doorway_3.tscn"), "expected_sfx": "door_portcullis"},
	]
	for idx_case in door_cases.size():
		var dc: Dictionary = door_cases[idx_case]
		var d_corridor := preload("res://game/world/corridor.tscn").instantiate()
		d_corridor.door_scene = dc["scene"]
		d_corridor.door_variants.clear()
		root.add_child(d_corridor)
		d_corridor.configure(20 + idx_case, {}, "door", 1.05, cache, "")
		check(d_corridor.hinge != null, "Doorway missing hinge")
		check(d_corridor.door_sound == dc["expected_sfx"], "Doorway SFX mismatch: expected %s got %s" % [dc["expected_sfx"], d_corridor.door_sound])
		audio_probe.last_played_event = ""
		d_corridor.update_door(0.5)
		check(d_corridor.hinge.rotation.y < -1.5, "Doorway hinge did not swing open")
		check(audio_probe.last_played_event == dc["expected_sfx"], "update_door played %s instead of %s" % [audio_probe.last_played_event, dc["expected_sfx"]])
		if dc["expected_sfx"] == "door_portcullis":
			check(d_corridor.gate != null and d_corridor.gate.position.y > 1.5, "Portcullis gate did not lift")
		d_corridor.queue_free()
	audio_probe.queue_free()

	# Descending stairs
	var flight_probe := preload("res://game/world/modules/descending_flight.tscn").instantiate()
	var step_cap := flight_probe.get_node("CeilingStepCap") as Node3D
	var cap_aabb := AABB()
	var has_cap_aabb := false
	for mi in step_cap.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var rel: Transform3D = mi.transform
		var anc := mi.get_parent() as Node3D
		while anc and anc != step_cap:
			rel = anc.transform * rel
			anc = anc.get_parent() as Node3D
		var box: AABB = rel * mi.get_aabb()
		cap_aabb = box if not has_cap_aabb else cap_aabb.merge(box)
		has_cap_aabb = true
	check(has_cap_aabb, "CeilingStepCap missing MeshInstance3D bounds")
	if has_cap_aabb:
		check(cap_aabb.position.x <= -1.99 and cap_aabb.end.x >= 1.99, "CeilingStepCap width insufficient to seal stair vault: %s" % [cap_aabb])
		check(cap_aabb.position.y <= 0.01 and cap_aabb.size.y >= 2.95, "CeilingStepCap height insufficient to cover max stair drop without ceiling void: %s" % [cap_aabb])
	flight_probe.free()

	var stair_corridor := preload("res://game/world/corridor.tscn").instantiate()
	root.add_child(stair_corridor)
	stair_corridor.configure(4, {}, "stairs", 1.05, cache, "")
	var flight := stair_corridor.get_node("DescendingFlight")
	check(is_equal_approx(flight.get_node("Stairs").scale.y, 1.05 / 3.0), "Stairs scale.y mismatch")
	check(is_equal_approx(stair_corridor.get_node("WallLeft").position.y, -1.05), "Stair WallLeft position.y mismatch")
	stair_corridor.queue_free()

	# Cache reuse across 24+24 tiles (plateaus once variants are cached)
	for k in 24:
		var extra := preload("res://game/world/corridor.tscn").instantiate()
		root.add_child(extra)
		extra.configure(k, {}, "hall", 1.05, cache, "")
		extra.queue_free()
	var mid_cache := cache.size()
	for k in 24:
		var extra2 := preload("res://game/world/corridor.tscn").instantiate()
		root.add_child(extra2)
		extra2.configure(k, {}, "hall", 1.05, cache, "")
		extra2.queue_free()
	check(cache.size() <= 80 and cache.size() - mid_cache <= 10, "PsxMaterial cache failed to plateau: mid=%d final=%d" % [mid_cache, cache.size()])

	# Seeded run traversal checking 4.0m spacing, stairs, doors, omens, and prop lane clearance
	seed(47)
	var run = preload("res://game/scenes/main.tscn").instantiate()
	root.add_child(run)
	run.reset_run(false)
	run.weapons.reset_playback()
	run.transitioning = false
	run.set_process(false)
	run.set_visual_mode(run.VisualMode.DARK_FANTASY)
	check(run.dither_rect.visible and not run.palette_rect.visible and run.composite_copy.copy_mode == BackBufferCopy.COPY_MODE_DISABLED, "Dark Fantasy mode overlay/copy mismatch")
	run.set_visual_mode(run.VisualMode.INK_1BIT)
	check(run.dither_rect.visible and run.palette_rect.visible and run.composite_copy.copy_mode == BackBufferCopy.COPY_MODE_VIEWPORT, "1-Bit Ink mode overlay/copy mismatch")
	run.set_visual_mode(run.VisualMode.RAW)
	check(not run.dither_rect.visible and not run.palette_rect.visible and run.composite_copy.copy_mode == BackBufferCopy.COPY_MODE_DISABLED, "Raw mode overlay/copy mismatch")
	run.set_visual_mode(run.VisualMode.DARK_FANTASY)
	var prev_height := 0.0
	var checked_index := -1
	var stairs := 0
	var doors := 0
	var turns := 0
	var cues := 0
	var props_checked := 0
	var prev_tile_pos := Vector3.ZERO
	var prev_tile_rot := 0.0
	var prev_tile_terrain := ""
	var has_prev_tile := false
	var spacing_checks := 0
	var merchants := 0
	var first_merchant_tile := -1
	var core_children := ["MergedStatic", "Deck", "Arch", "EndWall", "WallLeft", "SconceLeft", "ExitLeft", "Passage-1", "WallRight", "SconceRight", "ExitRight", "Passage1", "Doorway", "DescendingFlight"]

	for frame in 28000:
		if run.hp < 3:
			run.hp = run.maximum
			run.arm = true
		if run.state == "treasure":
			run.decide_treasure(false)
		if run.state == "merchant":
			var m_idx: int = run.merchant_index
			merchants += 1
			if first_merchant_tile < 0:
				first_merchant_tile = m_idx
			var m_tile = run.tiles.get(m_idx)
			check(m_tile != null and m_tile.terrain == "hall" and m_tile.paths.is_empty(), "Merchant spawned on unsafe terrain/junction at tile %d" % m_idx)
			for off in range(-3, 4):
				if off == 0:
					continue
				var nt = run.tiles.get(m_idx + off)
				if nt != null:
					check(nt.kind != "foe", "Foe spawned too close (%d) to merchant at tile %d" % [m_idx + off, m_idx])
			run.leave_merchant()
		if run.choices().size():
			run.choose(run.choices()[0])
		if run.fight >= 0:
			if run.cd[1] <= 0.0:
				run.act(1) # Slash in starter layout
				run.resolve_weapon_strike(&"sword", 0)
			var foe = run.tiles[run.fight].obj if run.fight >= 0 else null
			if foe and foe.mode == "wind" and foe.timer < 0.15:
				run.act(2) # Shield Parry
				run.act(0) # Shield fallback
		run._process(0.016)
		var n := int(run.p)
		var tile = run.tiles[n]
		var h: float = run.world.walking_height(run.p)
		check(h <= prev_height + 0.001, "Route climbed")
		check(prev_height - h < 0.15, "Vertical discontinuity")
		prev_height = h

		if n != checked_index:
			checked_index = n
			if has_prev_tile and prev_tile_terrain != "stairs" and tile.terrain != "stairs" and is_equal_approx(prev_tile_rot, tile.node.rotation.y) and is_equal_approx(prev_tile_pos.y, tile.node.position.y):
				var dist := prev_tile_pos.distance_to(tile.node.position)
				check(is_equal_approx(dist, 4.0), "Expected 4.0m tile spacing, got %.3f" % dist)
				spacing_checks += 1
			prev_tile_pos = tile.node.position
			prev_tile_rot = tile.node.rotation.y
			prev_tile_terrain = tile.terrain
			has_prev_tile = true

			if tile.terrain == "door":
				doors += 1
			if tile.terrain == "stairs":
				stairs += 1
			if tile.paths.size():
				for back in range(1, 4):
					var pt = run.tiles.get(n - back)
					check(pt == null or pt.terrain != "door", "Junction %d too close to door at %d" % [n, n - back])
				for direction in tile.paths:
					var axis := Vector3(direction, 0, 0) if direction != 0 else Vector3.FORWARD
					var found := false
					for hint in tile.node.get_children():
						if hint.scene_file_path.ends_with("route_omen.tscn") and hint.position.distance_to(axis) < 0.1:
							var expected: int = {"relic": 0, "shrine": 1, "foe": 2}[tile.paths[direction]]
							found = hint.material_override.get_shader_parameter("omen") == expected
					check(found, "Branch cue mismatch at tile %d" % n)
					cues += 1
			var has_arch := tile.node.get_node_or_null("Arch") != null
			if has_arch:
				check(tile.node.get_node_or_null("SconceLeft") == null and tile.node.get_node_or_null("SconceRight") == null, "Arch tile %d also spawned a sconce" % n)
			if tile.kind.is_empty():
				for prop_info in tile.node.prop_aabbs:
					check(not has_arch, "Arch tile %d spawned prop %s" % [n, prop_info["file"]])
					var pa: AABB = prop_info["aabb"]
					props_checked += 1
					var min_abs_x := minf(absf(pa.position.x), absf(pa.end.x))
					if pa.position.x <= 0.0 and pa.end.x >= 0.0:
						min_abs_x = 0.0
					check(min_abs_x >= 0.55, "Floor/wall prop %s intrudes into center lane (x=%.2f..%.2f, y=%.2f..%.2f)" % [prop_info["file"], pa.position.x, pa.end.x, pa.position.y, pa.end.y])
				var inv_corridor: Transform3D = tile.node.global_transform.affine_inverse()
				for child in tile.node.get_children():
					if child.name in core_children or child.scene_file_path.ends_with("route_omen.tscn"):
						continue
					if tile.has("obj") and child == tile.obj:
						continue
					check(not has_arch, "Arch tile %d spawned prop %s" % [n, child.name])
					for mi in child.find_children("*", "MeshInstance3D", true, false):
						if mi.mesh == null:
							continue
						var local_xform: Transform3D = inv_corridor * mi.global_transform
						var aabb: AABB = local_xform * mi.get_aabb()
						if not tile.paths.is_empty() and aabb.position.z < -0.9:
							continue
						if aabb.position.y < 2.2 and aabb.position.y < 0.5:
							props_checked += 1
							var min_abs_x := minf(absf(aabb.position.x), absf(aabb.end.x))
							if aabb.position.x <= 0.0 and aabb.end.x >= 0.0:
								min_abs_x = 0.0
							check(min_abs_x >= 0.55, "Floor/wall prop %s intrudes into center lane (x=%.2f..%.2f, y=%.2f..%.2f)" % [child.scene_file_path.get_file(), aabb.position.x, aabb.end.x, aabb.position.y, aabb.end.y])
		if tile.terrain == "door" and run.p - n > 0.25:
			check(tile.node.hinge.rotation.y < -1.5, "Door blocks passage")
		if run.state == "turn":
			turns += 1
		if run.state == "dead" or run.p >= 180.0:
			break

	check(stairs > 0 and doors > 0 and turns > 0 and cues > 0 and spacing_checks > 10, "Incomplete route coverage: stairs=%d doors=%d turns=%d cues=%d spacing=%d" % [stairs, doors, turns, cues, spacing_checks])
	check(props_checked > 0, "Expected procedural floor/wall props to spawn during run")
	check(merchants >= 1 and first_merchant_tile >= 144 and first_merchant_tile <= 165, "Expected merchant around 300m mark (tile 144..165), got count=%d first=%d" % [merchants, first_merchant_tile])

	var summary := "state=%s p=%.2f hp=%d fight=%d jt=%d stairs=%d doors=%d turns=%d cues=%d spacing=%d props=%d merchants=%d@%d cached_mats=%d" % [run.state, run.p, run.hp, run.fight, run.jt, stairs, doors, turns, cues, spacing_checks, props_checked, merchants, first_merchant_tile, cache.size()]
	run.queue_free()
	await process_frame
	print("PSX Dungeon checks: ", failures, " failures; ", summary)
	quit(int(failures > 0))
