extends Node3D

const PsxMaterial = preload("res://game/world/psx_material.gd")

# Unused exit assemblies are removed once, when the streaming system places this tile.
@export var door_variants: Array[PackedScene] = [
	preload("res://game/world/modules/doorway_2.tscn"),
	preload("res://game/world/modules/doorway_3.tscn"),
]
@export var door_scene: PackedScene = preload("res://game/world/modules/doorway.tscn")
@export var stairs_scene: PackedScene = preload("res://game/world/modules/descending_flight.tscn")
@export var omen_scene: PackedScene = preload("res://game/world/modules/route_omen.tscn")

@export_group("Modular Variants")
@export_range(2, 12) var arch_interval := 5
@export_range(0.0, 1.0, 0.05) var floor_variant_chance := 0.38
@export_range(0.0, 1.0, 0.05) var wall_variant_chance := 0.45
@export var floor_variants: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Floor_Flagstone.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Floor_Mossy.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Floor_Grate.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Floor_Rubble.glb"),
]
@export var wall_variants: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_Mossy.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_Cracked.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_Alcove.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_CellBars.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_GrateDrain.glb"),
]
@export var sconce_variants: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WallSconce_Torch.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WallSconce_Candle.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WallSconce_CageLantern.glb"),
]
@export var vault_corner_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/03_Tunnels/TUN_Vault_Corner.glb")
@export var vault_tjunction_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/03_Tunnels/TUN_Vault_TJunction.glb")
@export var vault_cross_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/03_Tunnels/TUN_Vault_Cross.glb")

@export_group("Procedural Props")
@export_range(0.0, 1.0, 0.05) var floor_prop_chance := 0.38
@export_range(0.0, 1.0, 0.05) var wall_prop_chance := 0.26
@export_range(0.0, 1.0, 0.05) var ceiling_prop_chance := 0.18
@export var floor_props: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WoodenBarrel.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_SupplyCrate.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_Urns.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_Sacks.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_SkullPile.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_Bucket.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_RubblePile_Small.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_FallenBlocks.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_StandingBrazier.glb"),
]
@export var wall_props: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WallBanner.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WallChains.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WeaponRack.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_Bookshelf.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_DungeonLadder.glb"),
]
@export var ceiling_props: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_Cobweb_Corner.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_HangingCage.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_IronChandelier.glb"),
]
@export var endwall_props: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_StoneAltar.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_StoneSarcophagus.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_StandingBrazier.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_SkullPile.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WoodenBarrel.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_SupplyCrate.glb"),
]

var hinge: Node3D
var gate: Node3D
var door_sounded := false

func configure(index: int, exits: Dictionary, terrain: String = "hall", drop: float = 1.05, material_cache: Dictionary = {}, encounter_kind: String = ""):
	var wall_flat := {-1: false, 1: false}
	var sconce_sides := {-1: false, 1: false}

	for side in [-1, 1]:
		var suffix := "Left" if side < 0 else "Right"
		var opening := exits.has(side)
		discard("Wall" + suffix if opening else "Exit" + suffix)
		if opening:
			get_node("Exit" + suffix).show()
			if exits[side] == "foe":
				# The unlit doorway still has a frame to navigate by.
				discard("Exit" + suffix + "/Sconce")
			else:
				_randomize_sconce(get_node_or_null("Exit" + suffix + "/Sconce"))
			get_node("Passage%d" % side).show()
		else:
			discard("Passage%d" % side)
			wall_flat[side] = true

	if exits.is_empty() or exits.has(0):
		discard("EndWall")
	else:
		$EndWall.show()
		if not wall_variants.is_empty() and randf() < wall_variant_chance:
			_swap_wall($EndWall, wall_variants.pick_random())

	var has_arch := terrain == "hall" and exits.is_empty() and index > 1 and index % arch_interval == 2
	if not has_arch:
		discard("Arch")

	if not exits.is_empty() or index % 3 != 0:
		discard("SconceLeft")
		discard("SconceRight")
	else:
		var kept_side := 1 if index % 2 else -1
		var dropped_suffix := "Left" if kept_side > 0 else "Right"
		var kept_suffix := "Right" if kept_side > 0 else "Left"
		discard("Sconce" + dropped_suffix)
		sconce_sides[kept_side] = true
		_randomize_sconce(get_node_or_null("Sconce" + kept_suffix))

	if terrain != "stairs":
		if not floor_variants.is_empty() and randf() < floor_variant_chance:
			_replace_child_scene($Deck/Flagstones, floor_variants.pick_random())
		for side in [-1, 1]:
			if not exits.has(side) and not wall_variants.is_empty() and randf() < wall_variant_chance:
				var wall_scene: PackedScene = wall_variants.pick_random()
				var wall_node: Node3D = get_node("Wall" + ("Left" if side < 0 else "Right"))
				_swap_wall(wall_node, wall_scene)
				wall_flat[side] = _is_flat_wall(wall_scene)
	else:
		# Keep flat stone/mossy walls on stairs so vertical stretching never distorts alcoves or bars.
		var mossy_scene: PackedScene = wall_variants[0] if not wall_variants.is_empty() else null
		if mossy_scene and mossy_scene.resource_path.ends_with("DNG_Wall_Mossy.glb"):
			for side in [-1, 1]:
				if not exits.has(side) and randf() < 0.35:
					_swap_wall(get_node("Wall" + ("Left" if side < 0 else "Right")), mossy_scene)

	if not exits.is_empty():
		_configure_junction_vault(exits)

	for direction in exits:
		var axis := Vector3(direction, 0, 0) if direction != 0 else Vector3.FORWARD
		var hint := omen_scene.instantiate()
		add_child(hint)
		hint.position = axis * 1.0 + Vector3.UP * 0.018
		hint.rotation.y = -direction * PI * 0.5
		var kind = exits[direction]
		hint.material_override.set_shader_parameter("omen", 2 if kind == "foe" else (1 if kind == "shrine" else 0))

	if terrain == "door":
		var candidates: Array[PackedScene] = [door_scene]
		candidates.append_array(door_variants)
		var doorway := (candidates.pick_random() as PackedScene).instantiate() as Node3D
		add_child(doorway)
		hinge = doorway.get_node("Hinge")
		gate = doorway.get_node_or_null("Gate")
		PsxMaterial.apply(hinge, material_cache, 0.30, 3.5, 0.09, 1.45, 1.45, 0.22)
		if gate:
			PsxMaterial.apply(gate, material_cache, 0.30, 3.5, 0.09, 1.45, 1.45, 0.22)
	elif terrain == "stairs":
		discard("Deck/Flagstones")
		var flight := stairs_scene.instantiate()
		add_child(flight)
		var stairs_root := flight.get_node("Stairs") as Node3D
		stairs_root.scale.y = drop / 3.0
		stairs_root.position.y = -drop
		flight.get_node("CeilingStepCap").position.y = 3.0 - drop
		flight.get_node("LowerLandingLight").position.y = 1.85 - drop
		for side in [-1, 1]:
			var wall_node := get_node_or_null("Wall" + ("Left" if side < 0 else "Right")) as Node3D
			if wall_node:
				wall_node.position.y = -drop
				wall_node.scale.y = (3.0 + drop) / 3.0
		PsxMaterial.apply(stairs_root, material_cache, 0.0, 0.0, 0.04, 1.28)
	else:
		_populate_props(exits, terrain, encounter_kind, wall_flat, sconce_sides, has_arch, material_cache)

	# Convert floor surfaces first (ceiling_fade = 0) so full-corridor conversion leaves floors bright.
	var flagstones := get_node_or_null("Deck/Flagstones")
	if flagstones:
		PsxMaterial.apply(flagstones, material_cache, 0.0, 0.0, 0.04, 1.28)
	for side in [-1, 1]:
		var passage_floor := get_node_or_null("Passage%d/Deck/Flagstones" % side)
		if passage_floor:
			PsxMaterial.apply(passage_floor, material_cache, 0.0, 0.0, 0.04, 1.28)
	PsxMaterial.apply(self, material_cache, 1.0, 0.0, 0.03, 1.22)

func _configure_junction_vault(exits: Dictionary):
	var vault := get_node_or_null("Deck/Vault") as Node3D
	if vault == null:
		return
	var scene: PackedScene = null
	var yaw := 0.0
	var has_l := exits.has(-1)
	var has_f := exits.has(0)
	var has_r := exits.has(1)
	if has_l and has_f and has_r:
		scene = vault_cross_scene
	elif has_l and has_r:
		scene = vault_tjunction_scene
	elif has_l and has_f:
		scene = vault_tjunction_scene
		yaw = -PI * 0.5
	elif has_f and has_r:
		scene = vault_tjunction_scene
		yaw = PI * 0.5
	elif has_r:
		scene = vault_corner_scene
	elif has_l:
		scene = vault_corner_scene
		yaw = -PI * 0.5
	if scene:
		var cap := _replace_child_scene(vault, scene)
		if cap:
			cap.rotation.y = yaw

func _replace_child_scene(parent_node: Node, scene: PackedScene) -> Node3D:
	if parent_node == null or scene == null:
		return null
	for child in parent_node.get_children():
		parent_node.remove_child(child)
		child.queue_free()
	var inst := scene.instantiate() as Node3D
	parent_node.add_child(inst)
	return inst

func _swap_wall(wall_node: Node3D, scene: PackedScene):
	_replace_child_scene(wall_node, scene)

func _is_flat_wall(scene: PackedScene) -> bool:
	if scene == null:
		return true
	var path := scene.resource_path
	return path.ends_with("DNG_Wall_Stone.glb") or path.ends_with("DNG_Wall_Mossy.glb")

func _randomize_sconce(sconce: Node):
	if sconce == null or sconce_variants.is_empty():
		return
	var scene: PackedScene = sconce_variants.pick_random()
	var old_fixture := sconce.get_node_or_null("Fixture")
	if old_fixture:
		sconce.remove_child(old_fixture)
		old_fixture.queue_free()
	var fixture := scene.instantiate()
	fixture.name = "Fixture"
	sconce.add_child(fixture)
	var light_pos := Vector3(0.0, 0.39, 0.375)
	if scene.resource_path.ends_with("PROP_WallSconce_Candle.glb"):
		light_pos = Vector3(0.0, 0.278, 0.270)
	elif scene.resource_path.ends_with("PROP_WallSconce_CageLantern.glb"):
		light_pos = Vector3(0.0, -0.142, 0.400)
	var halo := sconce.get_node_or_null("Halo") as Node3D
	if halo:
		halo.position = light_pos
	var light_marker := sconce.get_node_or_null("LightSource") as Node3D
	if light_marker:
		light_marker.position = light_pos

func _populate_props(exits: Dictionary, terrain: String, encounter_kind: String, wall_flat: Dictionary, sconce_sides: Dictionary, has_arch: bool, material_cache: Dictionary):
	if terrain != "hall":
		return
	if not exits.is_empty():
		if not exits.has(0):
			var hanging: Array[PackedScene] = []
			for wp in wall_props:
				if wp.resource_path.ends_with("PROP_WallBanner.glb") or wp.resource_path.ends_with("PROP_WallChains.glb"):
					hanging.append(wp)
			if not hanging.is_empty() and randf() < 0.45:
				var wall_hang := (hanging.pick_random() as PackedScene).instantiate() as Node3D
				wall_hang.position = Vector3(0.0, 2.15, -1.68)
				add_child(wall_hang)
				PsxMaterial.apply(wall_hang, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)
			if not endwall_props.is_empty() and randf() < 0.50:
				var center_scene := endwall_props.pick_random() as PackedScene
				var center_prop := center_scene.instantiate() as Node3D
				center_prop.position = Vector3(randf_range(-0.35, 0.35), 0.0, -1.32)
				if center_scene.resource_path.ends_with("PROP_StoneSarcophagus.glb"):
					center_prop.rotation.y = PI * 0.5
				add_child(center_prop)
				if center_scene.resource_path.ends_with("PROP_StandingBrazier.glb"):
					var light_marker := Marker3D.new()
					light_marker.position = Vector3(0.0, 1.0, 0.0)
					light_marker.add_to_group("torch_sources")
					center_prop.add_child(light_marker)
				PsxMaterial.apply(center_prop, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)
		return

	var floor_sides_used := {-1: false, 1: false}
	if encounter_kind.is_empty() and not floor_props.is_empty() and randf() < floor_prop_chance:
		var sides := [-1, 1]
		sides.shuffle()
		var count := 2 if randf() < 0.18 else 1
		for i in count:
			var side: int = sides[i]
			var prop_scene: PackedScene = floor_props.pick_random()
			var prop := prop_scene.instantiate() as Node3D
			var prop_path := prop_scene.resource_path
			var prop_scale := 0.95
			var x_offset := randf_range(1.16, 1.26)
			if prop_path.ends_with("PROP_RubblePile_Small.glb") or prop_path.ends_with("PROP_FallenBlocks.glb"):
				prop_scale = 0.70
				x_offset = randf_range(1.22, 1.32)
			elif prop_path.ends_with("PROP_SupplyCrate.glb"):
				prop_scale = 0.80
				x_offset = randf_range(1.18, 1.28)
			elif prop_path.ends_with("PROP_Sacks.glb"):
				prop_scale = 0.85
				x_offset = randf_range(1.22, 1.32)
			elif prop_path.ends_with("PROP_SkullPile.glb"):
				prop_scale = 0.95
				x_offset = randf_range(1.12, 1.24)
			elif prop_path.ends_with("PROP_Urns.glb"):
				prop_scale = 0.95
				x_offset = randf_range(1.14, 1.24)
			elif prop_path.ends_with("PROP_StandingBrazier.glb"):
				prop_scale = 0.90
				x_offset = randf_range(1.14, 1.24)
			elif prop_path.ends_with("PROP_Bucket.glb"):
				prop_scale = 1.0
				x_offset = randf_range(1.08, 1.22)
			prop.position = Vector3(side * x_offset, 0.0, randf_range(-1.15, 1.15))
			prop.rotation.y = randf_range(0.0, TAU)
			prop.scale = Vector3.ONE * prop_scale
			add_child(prop)
			floor_sides_used[side] = true
			if prop_path.ends_with("PROP_StandingBrazier.glb"):
				var light_marker := Marker3D.new()
				light_marker.position = Vector3(0.0, 1.0, 0.0)
				light_marker.add_to_group("torch_sources")
				prop.add_child(light_marker)
			PsxMaterial.apply(prop, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)

	if not wall_props.is_empty():
		for side in [-1, 1]:
			if not wall_flat[side] or sconce_sides[side] or randf() >= wall_prop_chance:
				continue
			var prop_scene: PackedScene = wall_props.pick_random()
			var prop_path := prop_scene.resource_path
			var is_hanging := prop_path.ends_with("PROP_WallBanner.glb") or prop_path.ends_with("PROP_WallChains.glb")
			if not is_hanging and (not encounter_kind.is_empty() or floor_sides_used[side]):
				continue
			var prop := prop_scene.instantiate() as Node3D
			prop.rotation.y = -side * PI * 0.5
			if is_hanging:
				prop.position = Vector3(side * 1.68, 2.15, randf_range(-0.6, 0.6))
			else:
				prop.position = Vector3(side * 1.56, 0.0, randf_range(-0.6, 0.6))
			add_child(prop)
			PsxMaterial.apply(prop, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)

	if not has_arch and not ceiling_props.is_empty() and randf() < ceiling_prop_chance:
		var prop_scene: PackedScene = ceiling_props.pick_random()
		var prop_path := prop_scene.resource_path
		var prop := prop_scene.instantiate() as Node3D
		if prop_path.ends_with("PROP_Cobweb_Corner.glb"):
			var side := -1 if randf() < 0.5 else 1
			prop.position = Vector3(side * 1.68, 2.95, randf_range(-1.0, 1.0))
			prop.rotation.y = 0.0 if side < 0 else PI
		elif prop_path.ends_with("PROP_HangingCage.glb"):
			var side := -1 if randf() < 0.5 else 1
			prop.position = Vector3(side * 0.75, 4.32, randf_range(-0.5, 0.5))
			prop.scale = Vector3.ONE * 0.68
		else:
			prop.position = Vector3(0.0, 4.35, 0.0)
			prop.scale = Vector3.ONE * 0.85
			var light_marker := Marker3D.new()
			light_marker.position = Vector3(0.0, -1.5, 0.0)
			light_marker.add_to_group("torch_sources")
			prop.add_child(light_marker)
		add_child(prop)
		if prop_path.ends_with("PROP_Cobweb_Corner.glb"):
			PsxMaterial.apply(prop, material_cache, 0.15, 0.0, 0.09, 1.45, 1.40, 0.20)
		else:
			PsxMaterial.apply(prop, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)

func update_door(local_progress: float):
	var opening := smoothstep(-0.65, 0.22, local_progress)
	hinge.rotation.y = -PI * 0.51 * opening
	if gate:
		gate.position.y = 2.35 * opening
	if not door_sounded and opening > 0.01:
		door_sounded = true
		get_tree().call_group("game_audio", "play", "door")

func discard(child_name: String):
	var child = get_node(child_name)
	child.get_parent().remove_child(child)
	child.queue_free()

func append_lights(lights: Array[Vector3]):
	for marker in find_children("*", "Marker3D", true, false):
		if marker.is_in_group("torch_sources"):
			lights.append(marker.global_position)
