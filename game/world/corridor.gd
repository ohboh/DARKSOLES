extends Node3D

const PsxMaterial = preload("res://game/world/psx_material.gd")

# Unused exit assemblies are removed once, when the streaming system places this tile.
@export var door_variants: Array[PackedScene] = [
	preload("res://game/world/modules/doorway_2.tscn"),
]
@export var portcullis_scene: PackedScene = preload("res://game/world/modules/doorway_3.tscn")
@export var door_scene: PackedScene = preload("res://game/world/modules/doorway.tscn")
@export var stairs_scene: PackedScene = preload("res://game/world/modules/descending_flight.tscn")
@export var junction_sconce_scene: PackedScene = preload("res://game/world/modules/sconce.tscn")
@export var junction_brazier_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_StandingBrazier.glb")
@export_range(0.0, 1.0, 0.05) var junction_foe_prop_chance := 0.45
@export var junction_foe_props: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_SkullPile.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_Cobweb_Corner.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_RubblePile_Small.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_FallenBlocks.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WallChains.glb"),
]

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

@export_group("Sewer Layer")
@export var sewer_channel_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Floor_SewerChannel.glb")
@export var sewer_grate_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Floor_Grate.glb")
@export var sewer_moss_floor_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Floor_Mossy.glb")
@export var sewer_corner_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/03_Tunnels/TUN_Sewer_Corner.glb")
@export var sewer_tjunction_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/03_Tunnels/TUN_Sewer_TJunction.glb")
@export var sewer_wall_variants: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_GrateDrain.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_Mossy.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_Ruined.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_Portcullis.glb"),
]
@export var sewer_floor_props: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WoodenBarrel.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_Bucket.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_Bottles.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_RubblePile_Small.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_FallenBlocks.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_BrokenBeam.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_Sacks.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_SkullPile.glb"),
]
@export var sewer_wall_props: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_DungeonLadder.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WallChains.glb"),
]
@export var sewer_ceiling_props: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_Cobweb_Span.glb"),
]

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
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_Cobweb_Span.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_HangingCage.glb"),
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_IronChandelier.glb"),
]
@export_group("Forest Layer")
@export var tunnel_mouth_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/03_Tunnels/TUN_Wall_TunnelMouth.glb")
@export var forest_dirt_tex: Texture2D = preload("res://art/PSX_Dungeon/PSX_Dungeon/Textures/T_DungeonDirt.png")
@export var mushroom_floor_tex: Texture2D = preload("res://art/PSX_Dungeon/PSX_Dungeon/Textures/T_CavernFloor.png")
@export var cavern_rock_tex: Texture2D = preload("res://art/PSX_Dungeon/PSX_Dungeon/Textures/T_CavernRock.png")
@export var river_water_tex: Texture2D = preload("res://art/PSX_Dungeon/PSX_Dungeon/Textures/T_SewerWater.png")
@export var flagstone_tex: Texture2D = preload("res://art/PSX_Dungeon/PSX_Dungeon/Textures/T_FlagstoneFloor.png")
@export var mossy_stone_tex: Texture2D = preload("res://art/PSX_Dungeon/PSX_Dungeon/Textures/T_MossyStone.png")
@export var forest_trees_near: Array[PackedScene] = [
	preload("res://art/PSX_Trees/Models/psx_pine_small.glb"),
	preload("res://art/PSX_Trees/Models/psx_pine_dead.glb"),
	preload("res://art/PSX_Trees/Models/psx_pine.glb"),
]
@export var forest_trees_far: Array[PackedScene] = [
	preload("res://art/PSX_Trees/Models/psx_pine.glb"),
	preload("res://art/PSX_Trees/Models/psx_spruce.glb"),
	preload("res://art/PSX_Trees/Models/psx_dead.glb"),
	preload("res://art/PSX_Trees/Models/psx_oak_bare.glb"),
]
@export var forest_understory: Array[PackedScene] = [
	preload("res://art/PSX_Grass/Models/fern_woodland_large.glb"),
	preload("res://art/PSX_Trees/Models/psx_fern.glb"),
	preload("res://art/PSX_Grass/Models/bush_bramble.glb"),
	preload("res://art/PSX_Grass/Models/bush_dead_twigs.glb"),
	preload("res://art/PSX_Grass/Models/grass_short_patch.glb"),
	preload("res://art/PSX_Grass/Models/grass_dead_patch.glb"),
	preload("res://art/PSX_Grass/Models/ground_ivy_mat.glb"),
	preload("res://art/PSX_Grass/Models/moss_cushion.glb"),
	preload("res://art/PSX_Trees/Models/psx_stump.glb"),
	preload("res://art/PSX_Trees/Models/psx_log.glb"),
]
@export var river_bank_props: Array[PackedScene] = [
	preload("res://art/PSX_Grass/Models/reed_cattail.glb"),
	preload("res://art/PSX_Grass/Models/water_lily_pads.glb"),
	preload("res://art/PSX_Grass/Models/duckweed_patch.glb"),
]
@export var mushroom_giants_near: Array[PackedScene] = [
	preload("res://art/mushrooms/Mushroom_01/Mushroom_01.glb"),
	preload("res://art/mushrooms/Mushroom_04/Mushroom_04.glb"),
	preload("res://art/mushrooms/Mushroom_05/Mushroom_05.glb"),
	preload("res://art/mushrooms/Mushroom_07/Mushroom_07.glb"),
	preload("res://art/mushrooms/Mushroom_10/Mushroom_10.glb"),
]
@export var mushroom_giants_far: Array[PackedScene] = [
	preload("res://art/mushrooms/Mushroom_02/Mushroom_02.glb"),
	preload("res://art/mushrooms/Mushroom_06/Mushroom_06.glb"),
	preload("res://art/mushrooms/Mushroom_09/Mushroom_09.glb"),
	preload("res://art/mushrooms/Mushroom_05/Mushroom_05.glb"),
]
@export var mushroom_understory: Array[PackedScene] = [
	preload("res://art/PSX_Grass/Models/mushroom_cluster.glb"),
	preload("res://art/mushrooms/Mushroom_11/Mushroom_11.glb"),
	preload("res://art/mushrooms/Mushroom_11.1/Mushroom_11.1.glb"),
	preload("res://art/PSX_Grass/Models/moss_cushion.glb"),
	preload("res://art/PSX_Grass/Models/fern_dry.glb"),
	preload("res://art/PSX_Grass/Models/grass_dead_patch.glb"),
	preload("res://art/PSX_Trees/Models/psx_stump.glb"),
]
var hinge: Node3D
var gate: Node3D
var door_sounded := false
var door_sound := "door"
var light_markers: Array[Marker3D] = []
static var _stair_mesh_cache: Dictionary = {}
static var _forest_mesh_cache: Dictionary = {}

static func clear_static_caches() -> void:
	_stair_mesh_cache.clear()
	_forest_mesh_cache.clear()

func configure(index: int, exits: Dictionary, terrain: String = "hall", drop: float = 1.05, material_cache: Dictionary = {}, encounter_kind: String = "", layer_idx: int = 0, force_sewer_channel: bool = false, sub_biome: int = 0, is_river_end: bool = false):
	if terrain == "river_mouth" or terrain == "river_bridge":
		_build_river_tile(terrain, index, material_cache, is_river_end)
		_finalize_tile(exits, material_cache)
		return
	if layer_idx >= 2:
		_build_forest_tile(index, exits, encounter_kind, sub_biome, material_cache)
		_finalize_tile(exits, material_cache)
		return
	var is_sewer: bool = layer_idx >= 1
	var wall_flat := {-1: false, 1: false}
	var sconce_sides := {-1: false, 1: false}

	for side in [-1, 1]:
		var suffix := "Left" if side < 0 else "Right"
		var opening := exits.has(side)
		discard("Wall" + suffix if opening else "Exit" + suffix)
		if opening:
			get_node("Exit" + suffix).show()
			var exit_kind: String = str(exits[side])
			if exit_kind == "foe":
				# No torch near an enemy turn is the main signifier; occasionally add varied subtle dread.
				discard("Exit" + suffix + "/Sconce")
				_spawn_foe_threshold_detail(float(side), -1.32, material_cache)
			elif exit_kind == "empty":
				# Dark, quiet passage with nothing waiting ahead.
				discard("Exit" + suffix + "/Sconce")
			elif exit_kind == "shrine":
				_randomize_sconce(get_node_or_null("Exit" + suffix + "/Sconce"), "candle")
			else:
				_randomize_sconce(get_node_or_null("Exit" + suffix + "/Sconce"), "lantern" if is_sewer else "torch")
			get_node("Passage%d" % side).show()
			if is_sewer and sewer_channel_scene:
				var pass_floor := get_node_or_null("Passage%d/Deck/Flagstones" % side)
				if pass_floor:
					_replace_child_scene(pass_floor, sewer_channel_scene)
		else:
			discard("Passage%d" % side)
			wall_flat[side] = true

	if exits.is_empty() or exits.has(0):
		discard("EndWall")
	else:
		$EndWall.show()
		if is_sewer and not sewer_wall_variants.is_empty() and randf() < 0.70:
			var end_scene: PackedScene = sewer_wall_variants[0] if randf() < 0.5 else sewer_wall_variants[1]
			_swap_wall($EndWall, end_scene)
		else:
			var end_moss := wall_variants[0] if not wall_variants.is_empty() else null
			if end_moss and end_moss.resource_path.ends_with("DNG_Wall_Mossy.glb") and randf() < 0.35:
				_swap_wall($EndWall, end_moss)

	var is_boss_room: bool = encounter_kind in ["boss_room_entry", "boss", "boss_room_exit"]
	var is_boss_zone: bool = is_boss_room or encounter_kind == "boss_leadup"
	var has_arch := (encounter_kind == "boss_leadup" and index % 2 == 0) or (not is_boss_zone and terrain == "hall" and exits.is_empty() and index > 1 and index % arch_interval == 2 and index % 3 != 0)
	if not has_arch:
		discard("Arch")

	if is_boss_room:
		discard("WallLeft")
		discard("WallRight")
		discard("Deck/Vault")

	if not exits.is_empty() or terrain == "stairs" or is_boss_zone or index % 3 != 0:
		discard("SconceLeft")
		discard("SconceRight")
	else:
		var kept_side := 1 if index % 2 else -1
		var dropped_suffix := "Left" if kept_side > 0 else "Right"
		var kept_suffix := "Right" if kept_side > 0 else "Left"
		discard("Sconce" + dropped_suffix)
		sconce_sides[kept_side] = true
		_randomize_sconce(get_node_or_null("Sconce" + kept_suffix), "lantern" if is_sewer else "")

	if is_boss_room:
		_build_boss_room(encounter_kind, material_cache, layer_idx)
	elif terrain != "stairs":
		if is_sewer:
			if exits.is_empty():
				var froll := randf()
				var sewer_floor: PackedScene = sewer_channel_scene if (force_sewer_channel or froll < 0.72) else (sewer_grate_scene if froll < 0.88 else sewer_moss_floor_scene)
				if sewer_floor:
					_replace_child_scene($Deck/Flagstones, sewer_floor)
			else:
				_apply_sewer_junction_floor(exits)
			for side in [-1, 1]:
				if not exits.has(side) and not sewer_wall_variants.is_empty() and randf() < 0.82:
					var wall_scene: PackedScene = sewer_wall_variants.pick_random()
					var wall_node: Node3D = get_node("Wall" + ("Left" if side < 0 else "Right"))
					_swap_wall(wall_node, wall_scene)
					wall_flat[side] = _is_flat_wall(wall_scene)
		else:
			if exits.is_empty():
				if not floor_variants.is_empty() and randf() < floor_variant_chance:
					var candidates: Array = floor_variants
					if not encounter_kind.is_empty():
						candidates = floor_variants.filter(func(s: PackedScene) -> bool:
							return s != null and not s.resource_path.ends_with("DNG_Floor_Rubble.glb")
						)
					if not candidates.is_empty():
						_replace_child_scene($Deck/Flagstones, candidates.pick_random())
			else:
				var floor_moss := floor_variants[1] if floor_variants.size() > 1 else null
				if floor_moss and floor_moss.resource_path.ends_with("DNG_Floor_Mossy.glb") and randf() < 0.35:
					_replace_child_scene($Deck/Flagstones, floor_moss)
			for side in [-1, 1]:
				if not exits.has(side) and not wall_variants.is_empty() and randf() < wall_variant_chance:
					var wall_scene: PackedScene = wall_variants.pick_random()
					var wall_node: Node3D = get_node("Wall" + ("Left" if side < 0 else "Right"))
					_swap_wall(wall_node, wall_scene)
					wall_flat[side] = _is_flat_wall(wall_scene)
	else:
		# Keep flat stone/mossy walls on stairs so vertical stretching never distorts alcoves or bars.
		var mossy_scene: PackedScene = wall_variants[0] if not wall_variants.is_empty() else null
		var stair_moss_chance: float = 0.85 if is_sewer else 0.35
		if mossy_scene and mossy_scene.resource_path.ends_with("DNG_Wall_Mossy.glb"):
			for side in [-1, 1]:
				if not exits.has(side) and randf() < stair_moss_chance:
					_swap_wall(get_node("Wall" + ("Left" if side < 0 else "Right")), mossy_scene)

	if not exits.is_empty():
		_configure_junction_vault(exits)
		if exits.has(0):
			var fwd_kind: String = str(exits[0])
			var side_pick := -1.0 if randf() < 0.5 else 1.0
			if fwd_kind == "foe":
				_spawn_foe_threshold_detail(side_pick, -1.58, material_cache)
			elif fwd_kind == "relic":
				var bx_side := 1.0 if not exits.has(1) else (-1.0 if not exits.has(-1) else side_pick)
				var brazier := junction_brazier_scene.instantiate() as Node3D
				brazier.position = Vector3(bx_side * 1.34, 0.0, -1.58)
				brazier.rotation.y = randf_range(0.0, TAU)
				brazier.scale = Vector3.ONE * 0.76
				add_child(brazier)
				var b_light := Marker3D.new()
				b_light.position = Vector3(0.0, 1.0, 0.0)
				b_light.add_to_group("torch_sources")
				brazier.add_child(b_light)
				PsxMaterial.apply(brazier, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)
			elif fwd_kind == "shrine":
				var wall_side := -1.0 if not exits.has(-1) else (1.0 if not exits.has(1) else 0.0)
				if wall_side != 0.0:
					var fwd_sconce := junction_sconce_scene.instantiate() as Node3D
					fwd_sconce.position = Vector3(wall_side * 1.70, 1.95, -1.35)
					fwd_sconce.rotation.y = -wall_side * PI * 0.5
					add_child(fwd_sconce)
					_randomize_sconce(fwd_sconce, "candle")

	if terrain == "door":
		var picked_scene: PackedScene
		if is_sewer and portcullis_scene != null:
			picked_scene = portcullis_scene
		else:
			var candidates: Array[PackedScene] = [door_scene]
			candidates.append_array(door_variants)
			picked_scene = candidates.pick_random() as PackedScene
		var doorway := picked_scene.instantiate() as Node3D
		door_sound = "door_iron" if picked_scene.resource_path.ends_with("doorway_2.tscn") else ("door_portcullis" if picked_scene.resource_path.ends_with("doorway_3.tscn") else "door")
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
		flight.get_node("LowerLandingLight").position.y = 1.85 - drop
		for side in [-1, 1]:
			var wall_node := get_node_or_null("Wall" + ("Left" if side < 0 else "Right")) as Node3D
			if wall_node:
				wall_node.position.y = -drop
				wall_node.scale.y = (3.0 + drop) / 3.0
		if is_sewer:
			_randomize_sconce(flight.get_node_or_null("LowerLandingLight"), "lantern")
			_build_slanted_sewage(flight, drop, material_cache)
		else:
			var clean_stairs: MeshInstance3D = _build_clean_stairs(flight, drop)
			PsxMaterial.apply(clean_stairs, material_cache, 0.0, 0.0, 0.04, 1.28)
	else:
		_populate_props(index, exits, terrain, encounter_kind, wall_flat, sconce_sides, has_arch, material_cache, layer_idx)

	_finalize_tile(exits, material_cache)

func _finalize_tile(exits: Dictionary, material_cache: Dictionary):
	# Convert floor surfaces first (ceiling_fade = 0) so full-corridor conversion leaves floors bright.
	var flagstones := get_node_or_null("Deck/Flagstones")
	if flagstones:
		PsxMaterial.apply(flagstones, material_cache, 0.0, 0.0, 0.04, 1.28)
	for side in [-1, 1]:
		if exits.has(side):
			var exit_node := get_node_or_null("Exit" + ("Left" if side < 0 else "Right"))
			if exit_node:
				PsxMaterial.apply(exit_node, material_cache, 0.25, 2.8, 0.10, 1.45, 1.60, 0.35)
		var passage_floor := get_node_or_null("Passage%d/Deck/Flagstones" % side)
		if passage_floor:
			PsxMaterial.apply(passage_floor, material_cache, 0.0, 0.0, 0.05, 1.30, 1.25, 0.0)
		var passage_far := get_node_or_null("Passage%d/FarWall" % side)
		if passage_far:
			PsxMaterial.apply(passage_far, material_cache, 0.75, 0.0, 0.04, 1.25, 1.25, 0.0)
	PsxMaterial.apply(self, material_cache, 1.0, 0.0, 0.03, 1.22)
	var excluded: Array[Node] = []
	if hinge:
		excluded.append(hinge)
	if gate:
		excluded.append(gate)
	for side in [-1, 1]:
		var passage := get_node_or_null("Passage%d" % side) as Node3D
		if passage:
			excluded.append(passage)
			if passage.visible:
				PsxMaterial.merge_static_meshes(passage)
	PsxMaterial.merge_static_meshes(self, excluded)
	light_markers.clear()
	for marker in find_children("*", "Marker3D", true, false):
		if marker is Marker3D and marker.is_in_group("torch_sources"):
			light_markers.append(marker as Marker3D)

func _make_tex_mat(tex: Texture2D, mat_name: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_name = mat_name
	mat.albedo_texture = tex
	return mat

func _add_colored_quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, n0: Vector3, n1: Vector3, n2: Vector3, n3: Vector3, uv0: Vector2, uv1: Vector2, uv2: Vector2, uv3: Vector2, c0: Color, c1: Color, c2: Color, c3: Color):
	var pts: Array[Vector3] = [p0, p1, p2, p0, p2, p3]
	var nrms: Array[Vector3] = [n0, n1, n2, n0, n2, n3]
	var uvs: Array[Vector2] = [uv0, uv1, uv2, uv0, uv2, uv3]
	var cols: Array[Color] = [c0, c1, c2, c0, c2, c3]
	for k in 6:
		st.set_normal(nrms[k])
		st.set_uv(uvs[k])
		st.set_color(cols[k])
		st.add_vertex(pts[k])

func _forest_bank_y(x: float, z: float, open_l: bool, open_r: bool, wide_clearing: bool = false) -> float:
	var flat_w: float = 4.2 if wide_clearing else 1.75
	if (x < -flat_w and open_l) or (x > flat_w and open_r):
		return 0.0
	if absf(x) <= flat_w:
		return 0.0
	var u: float = clampf((absf(x) - flat_w) / (12.0 - flat_w), 0.0, 1.0)
	var base_y: float = u * u * 2.25
	var edge_t: float = 1.0 - clampf(absf(z) / 2.0, 0.0, 1.0)
	var bump: float = 0.16 * sin(absf(x) * 1.15) * edge_t * minf(1.0, u * 3.0)
	return base_y + bump

func _forest_bank_color(x: float, is_mushroom: bool, wide_clearing: bool = false) -> Color:
	var flat_w: float = 4.2 if wide_clearing else 1.75
	var u: float = clampf((absf(x) - flat_w) / (12.0 - flat_w), 0.0, 1.0)
	var trail_col: Color = Color(0.86, 0.82, 0.94) if is_mushroom else Color(0.96, 0.92, 0.86)
	var bank_col: Color = Color(0.60, 0.54, 0.76) if is_mushroom else Color(0.58, 0.70, 0.52)
	return trail_col.lerp(bank_col, smoothstep(0.0, 0.85, u))

func _cavern_arch_y(x: float, open_l: bool, open_r: bool) -> float:
	var ax: float = clampf(absf(x) / 12.0, 0.0, 1.0)
	var y: float = 2.15 + 10.65 * sqrt(maxf(0.0, 1.0 - ax * ax))
	if (x < -2.0 and open_l) or (x > 2.0 and open_r):
		y = maxf(y, 4.6)
	return y

func _river_bank_y(x: float) -> float:
	var ax: float = absf(x)
	if ax <= 5.4:
		return -0.88
	var u: float = clampf((ax - 5.4) / 6.6, 0.0, 1.0)
	return lerpf(-0.88, 2.15, u * u * 0.72 + u * 0.28)

func _build_cavern_arch_mesh(drop: float, sloped: bool, open_l: bool, open_r: bool, rock_mat: Material) -> ArrayMesh:
	var roof_mesh := ArrayMesh.new()
	var st_r := SurfaceTool.new()
	st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x_segs: int = 10
	var z_segs: int = 2
	var col_low := Color(0.62, 0.62, 0.62)
	var col_top := Color(0.32, 0.34, 0.38)
	for iz in z_segs:
		var tz0: float = float(iz) / float(z_segs)
		var tz1: float = float(iz + 1) / float(z_segs)
		var z0: float = lerpf(2.0, -2.0, tz0)
		var z1: float = lerpf(2.0, -2.0, tz1)
		var sy0: float = -drop * tz0 if sloped else 0.0
		var sy1: float = -drop * tz1 if sloped else 0.0
		for ix in x_segs:
			var x0: float = lerpf(-12.0, 12.0, float(ix) / float(x_segs))
			var x1: float = lerpf(-12.0, 12.0, float(ix + 1) / float(x_segs))
			var y0: float = _cavern_arch_y(x0, open_l, open_r)
			var y1: float = _cavern_arch_y(x1, open_l, open_r)
			var p0 := Vector3(x0, y0 + sy0, z0)
			var p1 := Vector3(x1, y1 + sy0, z0)
			var p2 := Vector3(x1, y1 + sy1, z1)
			var p3 := Vector3(x0, y0 + sy1, z1)
			var n0 := Vector3(-x0 * 0.65, -(y0 - 2.15), 0.0).normalized()
			var n1 := Vector3(-x1 * 0.65, -(y1 - 2.15), 0.0).normalized()
			var c0: Color = col_low.lerp(col_top, clampf((y0 - 2.15) / 10.65, 0.0, 1.0))
			var c1: Color = col_low.lerp(col_top, clampf((y1 - 2.15) / 10.65, 0.0, 1.0))
			_add_colored_quad(
				st_r, p0, p3, p2, p1,
				n0, n0, n1, n1,
				Vector2(x0 * 0.25, z0 * 0.25),
				Vector2(x0 * 0.25, z1 * 0.25),
				Vector2(x1 * 0.25, z1 * 0.25),
				Vector2(x1 * 0.25, z0 * 0.25),
				c0, c0, c1, c1
			)
	st_r.set_material(rock_mat)
	st_r.commit(roof_mesh)
	return roof_mesh

func _get_forest_slab_meshes(open_l: bool, open_r: bool, is_mushroom: bool, wide_clearing: bool) -> Dictionary:
	var key := "forest_v3_%d_%d_%d_%d" % [1 if open_l else 0, 1 if open_r else 0, 1 if is_mushroom else 0, 1 if wide_clearing else 0]
	var cached = _forest_mesh_cache.get(key)
	if cached != null:
		return cached
	var ground_mat := _make_tex_mat(forest_dirt_tex, "M_MushroomFloor" if is_mushroom else "M_ForestDirt")
	var rock_mat := _make_tex_mat(cavern_rock_tex, "M_CavernRock")

	var x_min: float = -2.0 if open_l else -12.0
	var x_max: float = 2.0 if open_r else 12.0
	var xs: Array[float] = []
	var candidate_xs: Array[float] = [-12.0, -9.0, -6.5, -4.5, -2.9, -2.0, -1.75, 0.0, 1.75, 2.0, 2.9, 4.5, 6.5, 9.0, 12.0]
	for cx in candidate_xs:
		if cx >= x_min - 0.001 and cx <= x_max + 0.001:
			xs.append(cx)
	var z_segs: int = 4
	var floor_mesh := ArrayMesh.new()
	var st_f := SurfaceTool.new()
	st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
	var eps: float = 0.25
	for iz in z_segs:
		var tz0: float = float(iz) / float(z_segs)
		var tz1: float = float(iz + 1) / float(z_segs)
		var z0: float = lerpf(2.0, -2.0, tz0)
		var z1: float = lerpf(2.0, -2.0, tz1)
		for ix in range(xs.size() - 1):
			var x0: float = xs[ix]
			var x1: float = xs[ix + 1]
			var p0 := Vector3(x0, _forest_bank_y(x0, z0, open_l, open_r, wide_clearing), z0)
			var p1 := Vector3(x1, _forest_bank_y(x1, z0, open_l, open_r, wide_clearing), z0)
			var p2 := Vector3(x1, _forest_bank_y(x1, z1, open_l, open_r, wide_clearing), z1)
			var p3 := Vector3(x0, _forest_bank_y(x0, z1, open_l, open_r, wide_clearing), z1)
			var n0 := Vector3(-(_forest_bank_y(x0 + eps, z0, open_l, open_r, wide_clearing) - _forest_bank_y(x0 - eps, z0, open_l, open_r, wide_clearing)) / (2.0 * eps), 1.0, 0.0).normalized()
			var n1 := Vector3(-(_forest_bank_y(x1 + eps, z0, open_l, open_r, wide_clearing) - _forest_bank_y(x1 - eps, z0, open_l, open_r, wide_clearing)) / (2.0 * eps), 1.0, 0.0).normalized()
			var n2 := Vector3(-(_forest_bank_y(x1 + eps, z1, open_l, open_r, wide_clearing) - _forest_bank_y(x1 - eps, z1, open_l, open_r, wide_clearing)) / (2.0 * eps), 1.0, 0.0).normalized()
			var n3 := Vector3(-(_forest_bank_y(x0 + eps, z1, open_l, open_r, wide_clearing) - _forest_bank_y(x0 - eps, z1, open_l, open_r, wide_clearing)) / (2.0 * eps), 1.0, 0.0).normalized()
			var c0: Color = _forest_bank_color(x0, is_mushroom, wide_clearing)
			var c1: Color = _forest_bank_color(x1, is_mushroom, wide_clearing)
			_add_colored_quad(
				st_f, p0, p1, p2, p3,
				n0, n1, n2, n3,
				Vector2(x0 * 0.35, z0 * 0.35),
				Vector2(x1 * 0.35, z0 * 0.35),
				Vector2(x1 * 0.35, z1 * 0.35),
				Vector2(x0 * 0.35, z1 * 0.35),
				c0, c1, c1, c0
			)
	st_f.set_material(ground_mat)
	st_f.commit(floor_mesh)

	var roof_mesh: ArrayMesh = _build_cavern_arch_mesh(0.0, false, open_l, open_r, rock_mat)
	var data := {"floor": floor_mesh, "roof": roof_mesh}
	_forest_mesh_cache[key] = data
	return data

func _get_forest_passage_meshes(is_mushroom: bool) -> Dictionary:
	var key := "forest_passage_v3_%d" % (1 if is_mushroom else 0)
	var cached = _forest_mesh_cache.get(key)
	if cached != null:
		return cached
	var ground_mat := _make_tex_mat(forest_dirt_tex, "M_MushroomFloor" if is_mushroom else "M_ForestDirt")
	var rock_mat := _make_tex_mat(cavern_rock_tex, "M_CavernRock")
	var col: Color = Color(0.86, 0.82, 0.94) if is_mushroom else Color(0.96, 0.92, 0.86)
	var floor_mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Local span x in [0, 12], z in [-2, 2]; flipped for side = -1 via position/rotation.
	_add_colored_quad(
		st,
		Vector3(0.0, 0.0, 2.0), Vector3(12.0, 0.0, 2.0), Vector3(12.0, 0.0, -2.0), Vector3(0.0, 0.0, -2.0),
		Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP,
		Vector2(0.0, 0.7), Vector2(4.2, 0.7), Vector2(4.2, -0.7), Vector2(0.0, -0.7),
		col, col, col, col
	)
	st.set_material(ground_mat)
	st.commit(floor_mesh)

	var roof_mesh := ArrayMesh.new()
	var st_r := SurfaceTool.new()
	st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rc := Color(0.36, 0.38, 0.42)
	_add_colored_quad(
		st_r,
		Vector3(0.0, 10.6, -2.0), Vector3(12.0, 10.6, -2.0), Vector3(12.0, 10.6, 2.0), Vector3(0.0, 10.6, 2.0),
		Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN,
		Vector2(0.0, -0.5), Vector2(3.0, -0.5), Vector2(3.0, 0.5), Vector2(0.0, 0.5),
		rc, rc, rc, rc
	)
	st_r.set_material(rock_mat)
	st_r.commit(roof_mesh)

	var data := {"floor": floor_mesh, "roof": roof_mesh}
	_forest_mesh_cache[key] = data
	return data

func _get_forest_deadend_meshes(is_mushroom: bool) -> Dictionary:
	var key := "forest_deadend_v3_%d" % (1 if is_mushroom else 0)
	var cached = _forest_mesh_cache.get(key)
	if cached != null:
		return cached
	var ground_mat := _make_tex_mat(forest_dirt_tex, "M_MushroomFloor" if is_mushroom else "M_ForestDirt")
	var rock_mat := _make_tex_mat(cavern_rock_tex, "M_CavernRock")
	var xs: Array[float] = [-12.0, -8.5, -5.0, -2.0, 0.0, 2.0, 5.0, 8.5, 12.0]
	var floor_mesh := ArrayMesh.new()
	var st_f := SurfaceTool.new()
	st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
	var far_bank_col: Color = Color(0.48, 0.44, 0.62) if is_mushroom else Color(0.46, 0.56, 0.42)
	for ix in range(xs.size() - 1):
		var x0: float = xs[ix]
		var x1: float = xs[ix + 1]
		var y0: float = _forest_bank_y(x0, -2.0, false, false, false)
		var y1: float = _forest_bank_y(x1, -2.0, false, false, false)
		var c0: Color = _forest_bank_color(x0, is_mushroom, false)
		var c1: Color = _forest_bank_color(x1, is_mushroom, false)
		_add_colored_quad(
			st_f,
			Vector3(x0, y0, -2.0), Vector3(x1, y1, -2.0), Vector3(x1, 2.6, -9.5), Vector3(x0, 2.6, -9.5),
			Vector3(0.0, 0.94, 0.34), Vector3(0.0, 0.94, 0.34), Vector3(0.0, 0.94, 0.34), Vector3(0.0, 0.94, 0.34),
			Vector2(x0 * 0.35, -0.7), Vector2(x1 * 0.35, -0.7), Vector2(x1 * 0.35, -3.3), Vector2(x0 * 0.35, -3.3),
			c0, c1, far_bank_col, far_bank_col
		)
	st_f.set_material(ground_mat)
	st_f.commit(floor_mesh)

	var rock_mesh := ArrayMesh.new()
	var st_r := SurfaceTool.new()
	st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
	var col_low := Color(0.56, 0.56, 0.58)
	var col_top := Color(0.32, 0.34, 0.38)
	for ix in range(xs.size() - 1):
		var x0: float = xs[ix]
		var x1: float = xs[ix + 1]
		var ry0: float = _cavern_arch_y(x0, false, false)
		var ry1: float = _cavern_arch_y(x1, false, false)
		var rc0: Color = col_low.lerp(col_top, clampf((ry0 - 2.15) / 10.65, 0.0, 1.0))
		var rc1: Color = col_low.lerp(col_top, clampf((ry1 - 2.15) / 10.65, 0.0, 1.0))
		# Far curved cavern back wall
		_add_colored_quad(
			st_r,
			Vector3(x0, 2.6, -9.5), Vector3(x1, 2.6, -9.5), Vector3(x1, ry1, -9.5), Vector3(x0, ry0, -9.5),
			Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK,
			Vector2(x0 * 0.25, 0.7), Vector2(x1 * 0.25, 0.7), Vector2(x1 * 0.25, 3.0), Vector2(x0 * 0.25, 3.0),
			col_low, col_low, rc1, rc0
		)
		# Roof bridging z = -2.0 to -9.5
		_add_colored_quad(
			st_r,
			Vector3(x0, ry0, -2.0), Vector3(x0, ry0, -9.5), Vector3(x1, ry1, -9.5), Vector3(x1, ry1, -2.0),
			Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN,
			Vector2(x0 * 0.25, -0.5), Vector2(x0 * 0.25, -2.4), Vector2(x1 * 0.25, -2.4), Vector2(x1 * 0.25, -0.5),
			rc0, rc0, rc1, rc1
		)
	st_r.set_material(rock_mat)
	st_r.commit(rock_mesh)

	var data := {"floor": floor_mesh, "rock": rock_mesh}
	_forest_mesh_cache[key] = data
	return data

func _get_river_meshes() -> Dictionary:
	var key := "river_meshes_v2"
	var cached = _forest_mesh_cache.get(key)
	if cached != null:
		return cached
	var water_mat := _make_tex_mat(river_water_tex, "M_RiverWater")
	var dirt_mat := _make_tex_mat(forest_dirt_tex, "M_ForestDirt")
	var rock_mat := _make_tex_mat(cavern_rock_tex, "M_CavernRock")
	var flag_mat := _make_tex_mat(flagstone_tex, "M_FlagstoneFloor")
	var moss_stone_mat := _make_tex_mat(mossy_stone_tex, "M_MossyStone")

	# Clean procedural stone causeway bridge (exact y = 0.0 deck, low curbs, stone piers into river).
	var bridge_mesh := ArrayMesh.new()
	var st_deck := SurfaceTool.new()
	st_deck.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_quad(st_deck, Vector3(-1.52, 0.0, 2.0), Vector3(1.52, 0.0, 2.0), Vector3(1.52, 0.0, -2.0), Vector3(-1.52, 0.0, -2.0), Vector3.UP, Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.3), Vector2(0.0, 1.3))
	st_deck.set_material(flag_mat)
	st_deck.commit(bridge_mesh)

	var st_curb := SurfaceTool.new()
	st_curb.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ch: float = 0.14
	for side in [-1.0, 1.0]:
		var x_in: float = side * 1.52
		var x_out: float = side * 1.70
		var xa: float = minf(x_in, x_out)
		var xb: float = maxf(x_in, x_out)
		# Curb top
		_add_quad(st_curb, Vector3(xa, ch, 2.0), Vector3(xb, ch, 2.0), Vector3(xb, ch, -2.0), Vector3(xa, ch, -2.0), Vector3.UP, Vector2(0.0, 0.0), Vector2(0.15, 0.0), Vector2(0.15, 1.3), Vector2(0.0, 1.3))
		# Curb inner face
		_add_quad(st_curb, Vector3(x_in, 0.0, 2.0), Vector3(x_in, ch, 2.0), Vector3(x_in, ch, -2.0), Vector3(x_in, 0.0, -2.0), Vector3(-side, 0.0, 0.0), Vector2(0.0, 0.0), Vector2(0.1, 0.0), Vector2(0.1, 1.3), Vector2(0.0, 1.3))
		# Outer bridge wall dropping into the river
		_add_quad(st_curb, Vector3(x_out, ch, 2.0), Vector3(x_out, -1.05, 2.0), Vector3(x_out, -1.05, -2.0), Vector3(x_out, ch, -2.0), Vector3(side, 0.0, 0.0), Vector2(0.0, 0.0), Vector2(0.5, 0.0), Vector2(0.5, 1.3), Vector2(0.0, 1.3))
	st_curb.set_material(moss_stone_mat)
	st_curb.commit(bridge_mesh)

	# Wide flowing subterranean river between the embankments.
	var water_mesh := ArrayMesh.new()
	var st_w := SurfaceTool.new()
	st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_quad(st_w, Vector3(-6.2, -0.82, 2.0), Vector3(6.2, -0.82, 2.0), Vector3(6.2, -0.82, -2.0), Vector3(-6.2, -0.82, -2.0), Vector3.UP, Vector2(0.0, 0.0), Vector2(3.5, 0.0), Vector2(3.5, 1.2), Vector2(0.0, 1.2))
	st_w.set_material(water_mat)
	st_w.commit(water_mesh)

	# Sculpted sloping riverbanks rising seamlessly from water's edge to cavern arch base (x = +-12, y = 2.15).
	var bank_mesh := ArrayMesh.new()
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wet_col := Color(0.42, 0.48, 0.40)
	var high_col := Color(0.58, 0.70, 0.52)
	var bank_xs: Array[float] = [5.4, 6.6, 8.2, 10.0, 12.0]
	for side in [-1.0, 1.0]:
		for i in range(bank_xs.size() - 1):
			var xa: float = side * bank_xs[i]
			var xb: float = side * bank_xs[i + 1]
			var x0: float = minf(xa, xb)
			var x1: float = maxf(xa, xb)
			var y0: float = _river_bank_y(x0)
			var y1: float = _river_bank_y(x1)
			var n0 := Vector3(-side * (y1 - y0), absf(x1 - x0), 0.0).normalized()
			var t0: float = float(i) / float(bank_xs.size() - 1)
			var t1: float = float(i + 1) / float(bank_xs.size() - 1)
			var c0: Color = wet_col.lerp(high_col, t0 if side > 0.0 else t1)
			var c1: Color = wet_col.lerp(high_col, t1 if side > 0.0 else t0)
			_add_colored_quad(
				st_b,
				Vector3(x0, y0, 2.0), Vector3(x1, y1, 2.0), Vector3(x1, y1, -2.0), Vector3(x0, y0, -2.0),
				n0, n0, n0, n0,
				Vector2(x0 * 0.35, 0.7), Vector2(x1 * 0.35, 0.7), Vector2(x1 * 0.35, -0.7), Vector2(x0 * 0.35, -0.7),
				c0, c1, c1, c0
			)
	st_b.set_material(dirt_mat)
	st_b.commit(bank_mesh)

	var roof_mesh: ArrayMesh = _build_cavern_arch_mesh(0.0, false, false, false, rock_mat)

	# Watertight cavern bulkhead around the sewer tunnel mouth at z = +2.0.
	var mouth_wall := ArrayMesh.new()
	var st_mw := SurfaceTool.new()
	st_mw.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mw_col := Color(0.55, 0.56, 0.58)
	_add_colored_quad(st_mw, Vector3(-12.0, -0.95, 2.0), Vector3(-1.95, -0.95, 2.0), Vector3(-1.95, 12.85, 2.0), Vector3(-12.0, 12.85, 2.0), Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector2(0.0, 3.6), Vector2(2.8, 3.6), Vector2(2.8, 0.0), Vector2(0.0, 0.0), mw_col, mw_col, mw_col, mw_col)
	_add_colored_quad(st_mw, Vector3(1.95, -0.95, 2.0), Vector3(12.0, -0.95, 2.0), Vector3(12.0, 12.85, 2.0), Vector3(1.95, 12.85, 2.0), Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector2(0.0, 3.6), Vector2(2.8, 3.6), Vector2(2.8, 0.0), Vector2(0.0, 0.0), mw_col, mw_col, mw_col, mw_col)
	_add_colored_quad(st_mw, Vector3(-1.95, 2.92, 2.0), Vector3(1.95, 2.92, 2.0), Vector3(1.95, 12.85, 2.0), Vector3(-1.95, 12.85, 2.0), Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector2(0.0, 2.8), Vector2(1.1, 2.8), Vector2(1.1, 0.0), Vector2(0.0, 0.0), mw_col, mw_col, mw_col, mw_col)
	st_mw.set_material(rock_mat)
	st_mw.commit(mouth_wall)

	# Slanted sewage outflow chute/waterfall pouring from the tunnel mouth into the river.
	var waterfall := ArrayMesh.new()
	var st_wf := SurfaceTool.new()
	st_wf.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wf_nrm := Vector3(0.0, 1.5, -0.54).normalized()
	_add_quad(st_wf, Vector3(-0.90, -0.30, 2.0), Vector3(0.90, -0.30, 2.0), Vector3(0.90, -0.84, 0.5), Vector3(-0.90, -0.84, 0.5), wf_nrm, Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.6), Vector2(0.0, 1.6))
	st_wf.set_material(water_mat)
	st_wf.commit(waterfall)

	var data := {"bridge": bridge_mesh, "water": water_mesh, "bank": bank_mesh, "roof": roof_mesh, "mouth_wall": mouth_wall, "waterfall": waterfall}
	_forest_mesh_cache[key] = data
	return data

func _spawn_forest_prop(scene: PackedScene, pos: Vector3, scale_val: float, rot_y: float, material_cache: Dictionary, parent_node: Node = null, boost: float = 1.25) -> Node3D:
	if scene == null:
		return null
	var inst := scene.instantiate() as Node3D
	if inst == null:
		return null
	inst.position = pos
	inst.rotation.y = rot_y
	inst.scale = Vector3.ONE * scale_val
	(parent_node if parent_node != null else self).add_child(inst)
	PsxMaterial.apply(inst, material_cache, 0.0, 0.0, 0.05, 1.22, boost, 0.12)
	return inst

func _spawn_brazier_at(pos: Vector3, scale_val: float, material_cache: Dictionary, parent_node: Node = null):
	var brazier := junction_brazier_scene.instantiate() as Node3D
	brazier.position = pos
	brazier.scale = Vector3.ONE * scale_val
	(parent_node if parent_node != null else self).add_child(brazier)
	var b_light := Marker3D.new()
	b_light.position = Vector3(0.0, 1.0, 0.0)
	b_light.add_to_group("torch_sources")
	brazier.add_child(b_light)
	PsxMaterial.apply(brazier, material_cache, 0.0, 0.0, 0.08, 1.38, 1.45, 0.30)

func _build_river_tile(terrain: String, index: int, material_cache: Dictionary, is_river_end: bool = false):
	for node_name in ["WallLeft", "WallRight", "ExitLeft", "ExitRight", "Passage-1", "Passage1", "EndWall", "Arch", "SconceLeft", "SconceRight", "Deck/Vault", "Deck/Flagstones"]:
		discard(node_name)
	var meshes := _get_river_meshes()

	var bridge_mi := MeshInstance3D.new()
	bridge_mi.name = "RiverBridge"
	bridge_mi.mesh = meshes["bridge"]
	add_child(bridge_mi)
	PsxMaterial.apply(bridge_mi, material_cache, 0.0, 0.0, 0.04, 1.26)

	var water_mi := MeshInstance3D.new()
	water_mi.name = "RiverWater"
	water_mi.mesh = meshes["water"]
	add_child(water_mi)
	PsxMaterial.apply(water_mi, material_cache, 0.0, 0.0, 0.05, 1.20, 1.12, 0.0, Vector2(0.0, -0.40))

	var bank_mi := MeshInstance3D.new()
	bank_mi.name = "RiverBanks"
	bank_mi.mesh = meshes["bank"]
	add_child(bank_mi)
	PsxMaterial.apply(bank_mi, material_cache, 0.0, 0.0, 0.06, 1.22, 1.12)

	var roof_mi := MeshInstance3D.new()
	roof_mi.name = "CavernArch"
	roof_mi.mesh = meshes["roof"]
	add_child(roof_mi)
	PsxMaterial.apply(roof_mi, material_cache, 0.35, 0.0, 0.03, 1.18, 1.0, 0.0, Vector2.ZERO, 1.0)

	if is_river_end:
		var skirt_mesh := ArrayMesh.new()
		var st_sk := SurfaceTool.new()
		st_sk.begin(Mesh.PRIMITIVE_TRIANGLES)
		var sk_mat := _make_tex_mat(forest_dirt_tex, "M_ForestDirt")
		var sk_col := Color(0.55, 0.62, 0.48)
		_add_colored_quad(st_sk, Vector3(-6.2, -0.88, -2.0), Vector3(6.2, -0.88, -2.0), Vector3(6.2, 0.02, -2.0), Vector3(-6.2, 0.02, -2.0), Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector2(0.0, 0.0), Vector2(4.0, 0.0), Vector2(4.0, 0.4), Vector2(0.0, 0.4), sk_col, sk_col, sk_col, sk_col)
		st_sk.set_material(sk_mat)
		st_sk.commit(skirt_mesh)
		var sk_mi := MeshInstance3D.new()
		sk_mi.name = "ForestShoreSkirt"
		sk_mi.mesh = skirt_mesh
		add_child(sk_mi)
		PsxMaterial.apply(sk_mi, material_cache, 0.0, 0.0, 0.06, 1.22, 1.12)

	for side in [-1, 1]:
		if terrain == "river_mouth" or index % 2 == 0:
			_spawn_brazier_at(Vector3(float(side) * 1.61, 0.14, 1.2 if terrain == "river_mouth" else 0.0), 0.78, material_cache)

	if terrain == "river_mouth":
		var mw_mi := MeshInstance3D.new()
		mw_mi.name = "MouthBulkhead"
		mw_mi.mesh = meshes["mouth_wall"]
		add_child(mw_mi)
		PsxMaterial.apply(mw_mi, material_cache, 0.25, 0.0, 0.04, 1.20)

		var wf_mi := MeshInstance3D.new()
		wf_mi.name = "SewerOutflow"
		wf_mi.mesh = meshes["waterfall"]
		add_child(wf_mi)
		PsxMaterial.apply(wf_mi, material_cache, 0.0, 0.0, 0.05, 1.20, 1.16, 0.0, Vector2(0.0, -1.10))

		if tunnel_mouth_scene != null:
			var mouth := tunnel_mouth_scene.instantiate() as Node3D
			mouth.position = Vector3(0.0, 0.0, 1.98)
			add_child(mouth)
			PsxMaterial.apply(mouth, material_cache, 0.15, 0.0, 0.04, 1.24)
	else:
		for side in [-1, 1]:
			if not river_bank_props.is_empty():
				var rp1: PackedScene = river_bank_props.pick_random()
				_spawn_forest_prop(rp1, Vector3(float(side) * randf_range(2.4, 5.2), -0.80, randf_range(-1.4, 1.4)), randf_range(0.95, 1.40), randf_range(0.0, TAU), material_cache)
				var rp2: PackedScene = river_bank_props.pick_random()
				_spawn_forest_prop(rp2, Vector3(float(side) * randf_range(2.8, 5.2), -0.80, randf_range(-1.4, 1.4)), randf_range(0.90, 1.30), randf_range(0.0, TAU), material_cache)
			if not forest_trees_far.is_empty():
				var tx: float = float(side) * randf_range(6.8, 9.2)
				var tz: float = randf_range(-1.1, 1.1)
				_spawn_forest_prop(forest_trees_far.pick_random(), Vector3(tx, _river_bank_y(tx) - 0.15, tz), randf_range(0.82, 1.12), randf_range(0.0, TAU), material_cache)

func _build_forest_tile(index: int, exits: Dictionary, encounter_kind: String, sub_biome: int, material_cache: Dictionary):
	var is_mushroom: bool = sub_biome >= 1
	var is_boss_room: bool = encounter_kind in ["boss_room_entry", "boss", "boss_room_exit"]
	var open_l: bool = exits.has(-1)
	var open_r: bool = exits.has(1)
	for node_name in ["WallLeft", "WallRight", "ExitLeft", "ExitRight", "EndWall", "Arch", "SconceLeft", "SconceRight", "Deck/Vault", "Deck/Flagstones"]:
		discard(node_name)

	var p_meshes := _get_forest_passage_meshes(is_mushroom)
	var near_pool: Array[PackedScene] = mushroom_giants_near if is_mushroom else forest_trees_near
	var far_pool: Array[PackedScene] = mushroom_giants_far if is_mushroom else forest_trees_far
	var under_pool: Array[PackedScene] = mushroom_understory if is_mushroom else forest_understory

	for side in [-1, 1]:
		if not exits.has(side):
			discard("Passage%d" % side)
		else:
			var p_node := get_node_or_null("Passage%d" % side) as Node3D
			if p_node:
				p_node.show()
				for p_child in ["FarWall", "NearWall", "Deck/Vault", "Deck/Flagstones"]:
					var n := p_node.get_node_or_null(p_child)
					if n:
						n.get_parent().remove_child(n)
						n.queue_free()
				var p_floor := MeshInstance3D.new()
				p_floor.name = "ForestPassageFloor"
				p_floor.mesh = p_meshes["floor"]
				p_floor.position = Vector3(float(side) * 2.0, 0.0, 0.0)
				if side < 0:
					p_floor.rotation.y = PI
				p_node.add_child(p_floor)
				PsxMaterial.apply(p_floor, material_cache, 0.0, 0.0, 0.07, 1.20, 1.15)
				var p_roof := MeshInstance3D.new()
				p_roof.name = "ForestPassageRoof"
				p_roof.mesh = p_meshes["roof"]
				p_roof.position = Vector3(float(side) * 2.0, 0.0, 0.0)
				if side < 0:
					p_roof.rotation.y = PI
				p_node.add_child(p_roof)
				PsxMaterial.apply(p_roof, material_cache, 0.35, 0.0, 0.03, 1.18, 1.0, 0.0, Vector2.ZERO, 1.0)
				if not near_pool.is_empty():
					for off_z in [-2.6, 2.6]:
						_spawn_forest_prop(near_pool.pick_random(), Vector3(float(side) * 4.4, -0.10, off_z), randf_range(0.88, 1.20) if is_mushroom else randf_range(0.75, 1.00), randf_range(0.0, TAU), material_cache, p_node, 1.35 if is_mushroom else 1.25)
				var exit_kind: String = str(exits[side])
				if exit_kind == "relic" or exit_kind == "shrine":
					_spawn_brazier_at(Vector3(float(side) * 2.15, 0.0, -1.55), 0.78, material_cache, p_node)

	var slab := _get_forest_slab_meshes(open_l, open_r, is_mushroom, is_boss_room)
	var fl_mi := MeshInstance3D.new()
	fl_mi.name = "ForestFloor"
	fl_mi.mesh = slab["floor"]
	add_child(fl_mi)
	PsxMaterial.apply(fl_mi, material_cache, 0.0, 0.0, 0.07, 1.20, 1.15)

	var roof_mi := MeshInstance3D.new()
	roof_mi.name = "CavernArch"
	roof_mi.mesh = slab["roof"]
	add_child(roof_mi)
	PsxMaterial.apply(roof_mi, material_cache, 0.35, 0.0, 0.03, 1.18, 1.0, 0.0, Vector2.ZERO, 1.0)

	if is_boss_room:
		for side in [-1, 1]:
			var bx_z: float = 0.6 if encounter_kind == "boss" else 0.0
			_spawn_brazier_at(Vector3(float(side) * 3.1, 0.0, bx_z), 0.96, material_cache)
			if not mushroom_giants_far.is_empty():
				var mx: float = float(side) * 5.6
				_spawn_forest_prop(mushroom_giants_far.pick_random(), Vector3(mx, _forest_bank_y(mx, -0.8, false, false, true) - 0.14, -0.8), randf_range(1.30, 1.65), randf_range(0.0, TAU), material_cache, null, 1.35)
			if not forest_trees_far.is_empty():
				var tx: float = float(side) * 8.2
				_spawn_forest_prop(forest_trees_far.pick_random(), Vector3(tx, _forest_bank_y(tx, 0.9, false, false, true) - 0.22, 0.9), randf_range(0.95, 1.20), randf_range(0.0, TAU), material_cache)
			var skulls := preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_SkullPile.glb").instantiate() as Node3D
			skulls.position = Vector3(float(side) * 3.9, 0.0, 0.9)
			skulls.rotation.y = randf_range(0.0, TAU)
			skulls.scale = Vector3.ONE * 1.18
			add_child(skulls)
			PsxMaterial.apply(skulls, material_cache, 0.0, 0.0, 0.08, 1.38, 1.40, 0.30)
		return

	for side in [-1, 1]:
		if exits.has(side):
			continue
		var near_z: float = randf_range(-1.1, 1.1)
		var far_z: float = clampf(-near_z * 0.7 + randf_range(-0.4, 0.4), -1.35, 1.35)
		if not near_pool.is_empty():
			var nx: float = float(side) * (randf_range(3.4, 4.5) if is_mushroom else randf_range(4.2, 5.2))
			var n_y: float = _forest_bank_y(nx, near_z, open_l, open_r) - 0.16
			var n_sc: float = randf_range(0.95, 1.35) if is_mushroom else randf_range(0.76, 1.04)
			var n_scene: PackedScene = near_pool.pick_random()
			if is_mushroom and randf() < 0.22 and not forest_trees_near.is_empty():
				n_scene = forest_trees_near[1] # gnarled dead pine accent in mushroom woods
				n_sc = randf_range(0.72, 0.96)
			_spawn_forest_prop(n_scene, Vector3(nx, n_y, near_z), n_sc, randf_range(0.0, TAU), material_cache, null, 1.35 if is_mushroom else 1.25)
		if not far_pool.is_empty():
			var fx: float = float(side) * (randf_range(5.8, 8.0) if is_mushroom else randf_range(6.8, 8.8))
			var f_y: float = _forest_bank_y(fx, far_z, open_l, open_r) - 0.22
			var f_sc: float = randf_range(1.05, 1.48) if is_mushroom else randf_range(0.84, 1.18)
			_spawn_forest_prop(far_pool.pick_random(), Vector3(fx, f_y, far_z), f_sc, randf_range(0.0, TAU), material_cache, null, 1.35 if is_mushroom else 1.25)
		if not under_pool.is_empty():
			var n_small: int = 3 if is_mushroom else 2
			for k in n_small:
				var ux: float = float(side) * randf_range(1.85, 3.3)
				var uz: float = randf_range(-1.65, 1.65)
				var u_y: float = _forest_bank_y(ux, uz, open_l, open_r) - 0.03
				var u_sc: float = randf_range(0.92, 1.35) if is_mushroom else randf_range(0.82, 1.20)
				_spawn_forest_prop(under_pool.pick_random(), Vector3(ux, u_y, uz), u_sc, randf_range(0.0, TAU), material_cache)

	if not exits.is_empty() and not exits.has(0):
		var de := _get_forest_deadend_meshes(is_mushroom)
		var de_fl := MeshInstance3D.new()
		de_fl.name = "ForestDeadEndFloor"
		de_fl.mesh = de["floor"]
		add_child(de_fl)
		PsxMaterial.apply(de_fl, material_cache, 0.0, 0.0, 0.07, 1.20, 1.15)
		var de_rk := MeshInstance3D.new()
		de_rk.name = "ForestDeadEndRock"
		de_rk.mesh = de["rock"]
		add_child(de_rk)
		PsxMaterial.apply(de_rk, material_cache, 0.35, 0.0, 0.03, 1.18, 1.0, 0.0, Vector2.ZERO, 1.0)
		if not near_pool.is_empty():
			var stop_xs: Array[float] = [-2.4, 0.0, 2.4]
			for sx in stop_xs:
				var sz: float = -3.4 if absf(sx) > 0.1 else -4.6
				var t_slope: float = clampf((-2.0 - sz) / 7.5, 0.0, 1.0)
				var base_y: float = lerpf(_forest_bank_y(sx, -2.0, open_l, open_r), 2.6, t_slope) - 0.18
				var sc: float = randf_range(1.10, 1.48) if is_mushroom else randf_range(0.85, 1.14)
				_spawn_forest_prop(near_pool.pick_random(), Vector3(sx, base_y, sz), sc, randf_range(0.0, TAU), material_cache, null, 1.35 if is_mushroom else 1.25)

	if exits.is_empty() and index % 4 == 0:
		var l_side: float = 1.0 if index % 8 == 0 else -1.0
		if is_mushroom:
			var mx: float = l_side * 2.55
			var my: float = _forest_bank_y(mx, 0.0, open_l, open_r) - 0.08
			var glow_shroom := _spawn_forest_prop(mushroom_giants_near[0] if not mushroom_giants_near.is_empty() else null, Vector3(mx, my, 0.0), 1.25, randf_range(0.0, TAU), material_cache, null, 1.50)
			if glow_shroom != null:
				var ml := Marker3D.new()
				ml.position = Vector3(0.0, 1.65, 0.0)
				ml.add_to_group("torch_sources")
				glow_shroom.add_child(ml)
		else:
			var bx: float = l_side * 2.1
			var by: float = _forest_bank_y(bx, 0.0, open_l, open_r) - 0.02
			_spawn_brazier_at(Vector3(bx, by, 0.0), 0.80, material_cache)

	if encounter_kind == "boss_leadup":
		for side in [-1, 1]:
			var bx: float = float(side) * 2.15
			_spawn_brazier_at(Vector3(bx, _forest_bank_y(bx, 0.0, open_l, open_r) - 0.02, 0.0), 0.88, material_cache)

func _spawn_foe_threshold_detail(side: float, z_pos: float, material_cache: Dictionary):
	if junction_foe_props.is_empty() or randf() >= junction_foe_prop_chance:
		return
	var prop_scene: PackedScene = junction_foe_props.pick_random()
	if prop_scene == null:
		return
	var prop := prop_scene.instantiate() as Node3D
	var prop_path := prop_scene.resource_path
	if prop_path.ends_with("PROP_Cobweb_Corner.glb"):
		prop.position = Vector3(side * 1.68, 0.01, z_pos)
		prop.rotation = Vector3(PI, 0.0 if side < 0.0 else PI, 0.0)
		prop.scale = Vector3.ONE * 0.90
		add_child(prop)
		PsxMaterial.apply(prop, material_cache, 0.15, 0.0, 0.09, 1.45, 1.40, 0.20)
	elif prop_path.ends_with("PROP_WallChains.glb"):
		prop.position = Vector3(side * 1.66, 2.05, z_pos)
		prop.rotation.y = -side * PI * 0.5
		add_child(prop)
		PsxMaterial.apply(prop, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)
	else:
		var s := 0.66 if prop_path.ends_with("PROP_SkullPile.glb") else 0.60
		prop.position = Vector3(side * 1.42, 0.0, z_pos)
		prop.rotation.y = randf_range(0.0, TAU)
		prop.scale = Vector3.ONE * s
		add_child(prop)
		PsxMaterial.apply(prop, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)

func _add_quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, nrm: Vector3, uv0: Vector2, uv1: Vector2, uv2: Vector2, uv3: Vector2):
	var pts := [p0, p1, p2, p0, p2, p3]
	var uvs := [uv0, uv1, uv2, uv0, uv2, uv3]
	for k in 6:
		st.set_normal(nrm)
		st.set_uv(uvs[k])
		st.set_color(Color.WHITE)
		st.add_vertex(pts[k])

func _build_clean_stairs(flight: Node3D, drop: float) -> MeshInstance3D:
	var tread_mat: Material = null
	var riser_mat: Material = null
	var raw_stairs: Node3D = flight.get_node_or_null("Stairs") as Node3D
	if raw_stairs:
		for child in raw_stairs.find_children("*", "MeshInstance3D", true, false):
			var mi := child as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			for s in mi.mesh.get_surface_count():
				var mat: Material = mi.get_active_material(s)
				var mat_name: String = mat.resource_name if mat else ""
				if mat_name == "M_FlagstoneFloor" and tread_mat == null:
					tread_mat = mat
				elif mat_name == "M_DungeonStone" and riser_mat == null:
					riser_mat = mat
		raw_stairs.get_parent().remove_child(raw_stairs)
		raw_stairs.queue_free()

	var key := "%.3f" % drop
	var cached = _stair_mesh_cache.get(key)
	var stairs_mesh: ArrayMesh
	var cap_mesh: ArrayMesh
	if cached != null:
		stairs_mesh = cached["stairs"]
		cap_mesh = cached["cap"]
	else:
		stairs_mesh = ArrayMesh.new()
		var steps := 12
		var half_w := 1.74
		var step_d := 4.0 / float(steps)
		var step_h := drop / float(steps)

		var st_tread := SurfaceTool.new()
		st_tread.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in steps:
			var z0 := 2.0 - float(i) * step_d
			var z1 := 2.0 - float(i + 1) * step_d
			var y_bot := -float(i + 1) * step_h
			var va := float(i) / float(steps)
			var vb := float(i + 1) / float(steps)
			_add_quad(
				st_tread,
				Vector3(-half_w, y_bot, z0),
				Vector3(half_w, y_bot, z0),
				Vector3(half_w, y_bot, z1),
				Vector3(-half_w, y_bot, z1),
				Vector3.UP,
				Vector2(0.0, va),
				Vector2(1.0, va),
				Vector2(1.0, vb),
				Vector2(0.0, vb)
			)
		if tread_mat:
			st_tread.set_material(tread_mat)
		st_tread.commit(stairs_mesh)

		var st_riser := SurfaceTool.new()
		st_riser.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in steps:
			var z0 := 2.0 - float(i) * step_d
			var y_top := -float(i) * step_h
			var y_bot := -float(i + 1) * step_h
			var ra := float(i) * step_h / 3.0
			var rb := float(i + 1) * step_h / 3.0
			_add_quad(
				st_riser,
				Vector3(-half_w, y_bot, z0),
				Vector3(half_w, y_bot, z0),
				Vector3(half_w, y_top, z0),
				Vector3(-half_w, y_top, z0),
				Vector3(0.0, 0.0, 1.0),
				Vector2(0.0, rb),
				Vector2(1.0, rb),
				Vector2(1.0, ra),
				Vector2(0.0, ra)
			)
		if riser_mat:
			st_riser.set_material(riser_mat)
		st_riser.commit(stairs_mesh)

		cap_mesh = ArrayMesh.new()
		var st_cap := SurfaceTool.new()
		st_cap.begin(Mesh.PRIMITIVE_TRIANGLES)
		var cap_w := 1.98
		var cap_y0 := 3.0 - drop
		var cap_y1 := 4.45
		var cap_v := (cap_y1 - cap_y0) / 3.0
		_add_quad(
			st_cap,
			Vector3(-cap_w, cap_y0, -1.99),
			Vector3(cap_w, cap_y0, -1.99),
			Vector3(cap_w, cap_y1, -1.99),
			Vector3(-cap_w, cap_y1, -1.99),
			Vector3(0.0, 0.0, 1.0),
			Vector2(0.0, cap_v),
			Vector2(1.0, cap_v),
			Vector2(1.0, 0.0),
			Vector2(0.0, 0.0)
		)
		if riser_mat:
			st_cap.set_material(riser_mat)
		st_cap.commit(cap_mesh)
		_stair_mesh_cache[key] = {"stairs": stairs_mesh, "cap": cap_mesh}

	var clean := MeshInstance3D.new()
	clean.name = "CleanStairs"
	clean.mesh = stairs_mesh
	flight.add_child(clean)

	var cap := MeshInstance3D.new()
	cap.name = "CeilingStepCap"
	cap.mesh = cap_mesh
	flight.add_child(cap)
	return clean

func _build_slanted_sewage(flight: Node3D, drop: float, material_cache: Dictionary) -> void:
	var tread_mat: Material = null
	var riser_mat: Material = null
	var raw_stairs: Node3D = flight.get_node_or_null("Stairs") as Node3D
	if raw_stairs:
		for child in raw_stairs.find_children("*", "MeshInstance3D", true, false):
			var mi := child as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			for s in mi.mesh.get_surface_count():
				var mat: Material = mi.get_active_material(s)
				var mat_name: String = mat.resource_name if mat else ""
				if mat_name == "M_FlagstoneFloor" and tread_mat == null:
					tread_mat = mat
				elif mat_name == "M_DungeonStone" and riser_mat == null:
					riser_mat = mat
		raw_stairs.get_parent().remove_child(raw_stairs)
		raw_stairs.queue_free()

	var key := "sewer_%.3f" % drop
	var cached = _stair_mesh_cache.get(key)
	var stone_mesh: ArrayMesh
	var water_mesh: ArrayMesh
	var cap_mesh: ArrayMesh
	if cached != null:
		stone_mesh = cached["stone"]
		water_mesh = cached["water"]
		cap_mesh = cached["cap"]
	else:
		var flag_mat: Material = tread_mat
		var trim_mat: Material = null
		var mossy_mat: Material = null
		var water_mat: Material = null
		if sewer_channel_scene != null:
			var temp_ch := sewer_channel_scene.instantiate() as Node3D
			if temp_ch != null:
				for child in temp_ch.find_children("*", "MeshInstance3D", true, false):
					var mi := child as MeshInstance3D
					if mi == null or mi.mesh == null:
						continue
					for s in mi.mesh.get_surface_count():
						var mat: Material = mi.get_active_material(s)
						var mat_name: String = mat.resource_name if mat else ""
						if mat_name == "M_FlagstoneFloor":
							flag_mat = mat
						elif mat_name == "M_CarvedTrim":
							trim_mat = mat
						elif mat_name == "M_MossyStone":
							mossy_mat = mat
						elif mat_name == "M_SewerWater":
							water_mat = mat
				temp_ch.free()
		if trim_mat == null:
			trim_mat = flag_mat
		if mossy_mat == null:
			mossy_mat = riser_mat
		if water_mat == null:
			water_mat = mossy_mat

		stone_mesh = ArrayMesh.new()
		var segs: int = 4
		var slope_nrm := Vector3(0.0, 4.0, drop).normalized()

		# Left and right slanted walkways (x in [-1.76, -0.90] and [0.90, 1.76]).
		var st_walk := SurfaceTool.new()
		st_walk.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in segs:
			var t0: float = float(i) / float(segs)
			var t1: float = float(i + 1) / float(segs)
			var z0: float = 2.0 - 4.0 * t0
			var z1: float = 2.0 - 4.0 * t1
			var y0: float = -drop * t0
			var y1: float = -drop * t1
			_add_quad(st_walk, Vector3(-1.76, y0, z0), Vector3(-0.90, y0, z0), Vector3(-0.90, y1, z1), Vector3(-1.76, y1, z1), slope_nrm, Vector2(0.0, t0), Vector2(0.45, t0), Vector2(0.45, t1), Vector2(0.0, t1))
			_add_quad(st_walk, Vector3(0.90, y0, z0), Vector3(1.76, y0, z0), Vector3(1.76, y1, z1), Vector3(0.90, y1, z1), slope_nrm, Vector2(0.55, t0), Vector2(1.0, t0), Vector2(1.0, t1), Vector2(0.55, t1))
		if flag_mat:
			st_walk.set_material(flag_mat)
		st_walk.commit(stone_mesh)

		# Raised slanted curbs along channel edges.
		var st_curb := SurfaceTool.new()
		st_curb.begin(Mesh.PRIMITIVE_TRIANGLES)
		var curb_h: float = 0.06
		for i in segs:
			var t0: float = float(i) / float(segs)
			var t1: float = float(i + 1) / float(segs)
			var z0: float = 2.0 - 4.0 * t0
			var z1: float = 2.0 - 4.0 * t1
			var y0: float = -drop * t0
			var y1: float = -drop * t1
			# Left curb top and outer side.
			_add_quad(st_curb, Vector3(-1.02, y0 + curb_h, z0), Vector3(-0.90, y0 + curb_h, z0), Vector3(-0.90, y1 + curb_h, z1), Vector3(-1.02, y1 + curb_h, z1), slope_nrm, Vector2(0.0, t0), Vector2(0.12, t0), Vector2(0.12, t1), Vector2(0.0, t1))
			_add_quad(st_curb, Vector3(-1.02, y0, z0), Vector3(-1.02, y0 + curb_h, z0), Vector3(-1.02, y1 + curb_h, z1), Vector3(-1.02, y1, z1), Vector3(-1.0, 0.0, 0.0), Vector2(0.0, t0), Vector2(0.1, t0), Vector2(0.1, t1), Vector2(0.0, t1))
			# Right curb top and outer side.
			_add_quad(st_curb, Vector3(0.90, y0 + curb_h, z0), Vector3(1.02, y0 + curb_h, z0), Vector3(1.02, y1 + curb_h, z1), Vector3(0.90, y1 + curb_h, z1), slope_nrm, Vector2(0.0, t0), Vector2(0.12, t0), Vector2(0.12, t1), Vector2(0.0, t1))
			_add_quad(st_curb, Vector3(1.02, y0 + curb_h, z0), Vector3(1.02, y0, z0), Vector3(1.02, y1, z1), Vector3(1.02, y1 + curb_h, z1), Vector3(1.0, 0.0, 0.0), Vector2(0.0, t0), Vector2(0.1, t0), Vector2(0.1, t1), Vector2(0.0, t1))
		if trim_mat:
			st_curb.set_material(trim_mat)
		st_curb.commit(stone_mesh)

		# Wet inner trough walls flanking the recessed sewage stream.
		var st_inner := SurfaceTool.new()
		st_inner.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in segs:
			var t0: float = float(i) / float(segs)
			var t1: float = float(i + 1) / float(segs)
			var z0: float = 2.0 - 4.0 * t0
			var z1: float = 2.0 - 4.0 * t1
			var y0: float = -drop * t0
			var y1: float = -drop * t1
			_add_quad(st_inner, Vector3(-0.90, y0 - 0.34, z0), Vector3(-0.90, y0 + curb_h, z0), Vector3(-0.90, y1 + curb_h, z1), Vector3(-0.90, y1 - 0.34, z1), Vector3(1.0, 0.0, 0.0), Vector2(t0, 0.3), Vector2(t0, 0.0), Vector2(t1, 0.0), Vector2(t1, 0.3))
			_add_quad(st_inner, Vector3(0.90, y0 + curb_h, z0), Vector3(0.90, y0 - 0.34, z0), Vector3(0.90, y1 - 0.34, z1), Vector3(0.90, y1 + curb_h, z1), Vector3(-1.0, 0.0, 0.0), Vector2(t0, 0.0), Vector2(t0, 0.3), Vector2(t1, 0.3), Vector2(t1, 0.0))
		if mossy_mat:
			st_inner.set_material(mossy_mat)
		st_inner.commit(stone_mesh)

		# Recessed slanted flowing sewage surface (v goes 0 -> 2 downhill so uv_scroll.y = -0.45 flows down).
		water_mesh = ArrayMesh.new()
		var st_water := SurfaceTool.new()
		st_water.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in segs:
			var t0: float = float(i) / float(segs)
			var t1: float = float(i + 1) / float(segs)
			var z0: float = 2.0 - 4.0 * t0
			var z1: float = 2.0 - 4.0 * t1
			var y0: float = -drop * t0 - 0.30
			var y1: float = -drop * t1 - 0.30
			_add_quad(st_water, Vector3(-0.90, y0, z0), Vector3(0.90, y0, z0), Vector3(0.90, y1, z1), Vector3(-0.90, y1, z1), slope_nrm, Vector2(0.0, t0 * 2.0), Vector2(1.0, t0 * 2.0), Vector2(1.0, t1 * 2.0), Vector2(0.0, t1 * 2.0))
		if water_mat:
			st_water.set_material(water_mat)
		st_water.commit(water_mesh)

		cap_mesh = ArrayMesh.new()
		var st_cap := SurfaceTool.new()
		st_cap.begin(Mesh.PRIMITIVE_TRIANGLES)
		var cap_w: float = 1.98
		var cap_y0: float = 3.0 - drop
		var cap_y1: float = 4.45
		var cap_v: float = (cap_y1 - cap_y0) / 3.0
		_add_quad(
			st_cap,
			Vector3(-cap_w, cap_y0, -1.99),
			Vector3(cap_w, cap_y0, -1.99),
			Vector3(cap_w, cap_y1, -1.99),
			Vector3(-cap_w, cap_y1, -1.99),
			Vector3(0.0, 0.0, 1.0),
			Vector2(0.0, cap_v),
			Vector2(1.0, cap_v),
			Vector2(1.0, 0.0),
			Vector2(0.0, 0.0)
		)
		if mossy_mat:
			st_cap.set_material(mossy_mat)
		st_cap.commit(cap_mesh)
		_stair_mesh_cache[key] = {"stone": stone_mesh, "water": water_mesh, "cap": cap_mesh}

	var stone_mi := MeshInstance3D.new()
	stone_mi.name = "SlantedSewageStone"
	stone_mi.mesh = stone_mesh
	flight.add_child(stone_mi)

	var water_mi := MeshInstance3D.new()
	water_mi.name = "SlantedSewageWater"
	water_mi.mesh = water_mesh
	flight.add_child(water_mi)

	var cap := MeshInstance3D.new()
	cap.name = "CeilingStepCap"
	cap.mesh = cap_mesh
	flight.add_child(cap)

	PsxMaterial.apply(stone_mi, material_cache, 0.0, 0.0, 0.04, 1.28)
	PsxMaterial.apply(water_mi, material_cache, 0.0, 0.0, 0.05, 1.20, 1.08, 0.0, Vector2(0.0, -0.45))

func _apply_sewer_junction_floor(exits: Dictionary):
	var has_l: bool = exits.has(-1)
	var has_f: bool = exits.has(0)
	var has_r: bool = exits.has(1)
	var scene: PackedScene = sewer_moss_floor_scene
	var yaw: float = 0.0
	if has_l and has_f and has_r:
		scene = sewer_grate_scene
	elif has_l and has_r:
		scene = sewer_tjunction_scene
	elif has_l and has_f:
		scene = sewer_tjunction_scene
		yaw = -PI * 0.5
	elif has_f and has_r:
		scene = sewer_tjunction_scene
		yaw = PI * 0.5
	elif has_r:
		scene = sewer_corner_scene
	elif has_l:
		scene = sewer_corner_scene
		yaw = -PI * 0.5
	if scene:
		var floor_inst := _replace_child_scene($Deck/Flagstones, scene)
		if floor_inst:
			floor_inst.rotation.y = yaw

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

func _randomize_sconce(sconce: Node, preferred: String = ""):
	if sconce == null or sconce_variants.is_empty():
		return
	var pool: Array = sconce_variants
	if preferred == "candle":
		var candle_list: Array = sconce_variants.filter(func(s: PackedScene) -> bool: return s != null and s.resource_path.ends_with("PROP_WallSconce_Candle.glb"))
		if not candle_list.is_empty():
			pool = candle_list
	elif preferred == "torch":
		var torch_list: Array = sconce_variants.filter(func(s: PackedScene) -> bool: return s != null and not s.resource_path.ends_with("PROP_WallSconce_Candle.glb"))
		if not torch_list.is_empty():
			pool = torch_list
	elif preferred == "lantern":
		var lantern_list: Array = sconce_variants.filter(func(s: PackedScene) -> bool: return s != null and s.resource_path.ends_with("PROP_WallSconce_CageLantern.glb"))
		if not lantern_list.is_empty():
			pool = lantern_list
	var scene: PackedScene = pool.pick_random()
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

func _spawn_boss_brazier(pos: Vector3, material_cache: Dictionary):
	var brazier: Node3D = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_StandingBrazier.glb").instantiate() as Node3D
	brazier.position = pos
	brazier.rotation.y = randf_range(0.0, TAU)
	brazier.scale = Vector3.ONE * 0.92
	add_child(brazier)
	var light_marker := Marker3D.new()
	light_marker.position = Vector3(0.0, 1.0, 0.0)
	light_marker.add_to_group("torch_sources")
	brazier.add_child(light_marker)
	PsxMaterial.apply(brazier, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)

func _populate_boss_props(index: int, encounter_kind: String, wall_flat: Dictionary, has_arch: bool, material_cache: Dictionary):
	var is_boss_tile: bool = encounter_kind == "boss"
	for side in [-1, 1]:
		if is_boss_tile or index % 2 == 1:
			_spawn_boss_brazier(Vector3(float(side) * 1.34, 0.0, 0.65 if is_boss_tile else 0.0), material_cache)
		var skulls: Node3D = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_SkullPile.glb").instantiate() as Node3D
		skulls.position = Vector3(float(side) * 1.24, 0.0, -0.75 if is_boss_tile else randf_range(-1.1, 1.1))
		skulls.rotation.y = randf_range(0.0, TAU)
		skulls.scale = Vector3.ONE * (1.15 if is_boss_tile else 1.05)
		add_child(skulls)
		PsxMaterial.apply(skulls, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)
		if wall_flat.get(side, false):
			var wall_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WallChains.glb") if (index + side) % 2 == 0 else preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WallBanner.glb")
			var hanging: Node3D = wall_scene.instantiate() as Node3D
			hanging.position = Vector3(float(side) * 1.68, 2.15, 0.0)
			hanging.rotation.y = -float(side) * PI * 0.5
			add_child(hanging)
			PsxMaterial.apply(hanging, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)
	if not is_boss_tile and not has_arch:
		var cage: Node3D = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_HangingCage.glb").instantiate() as Node3D
		cage.position = Vector3((1.0 if index % 2 == 1 else -1.0) * 0.72, 4.30, 0.0)
		cage.scale = Vector3.ONE * 0.74
		add_child(cage)
		PsxMaterial.apply(cage, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)

func _spawn_boss_part(scene: PackedScene, pos: Vector3, rot_y: float = 0.0, scale_vec: Vector3 = Vector3.ONE) -> Node3D:
	var inst: Node3D = scene.instantiate() as Node3D
	inst.position = pos
	inst.rotation.y = rot_y
	inst.scale = scale_vec
	add_child(inst)
	return inst

func _build_boss_room(encounter_kind: String, material_cache: Dictionary, layer_idx: int = 0):
	var is_sewer: bool = layer_idx >= 1
	var floor_scene: PackedScene = sewer_moss_floor_scene if is_sewer else preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Floor_Flagstone.glb")
	var ceil_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Ceiling_Flat.glb")
	var wall_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_Mossy.glb") if is_sewer else preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_Stone.glb")
	var alt_wall_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_GrateDrain.glb") if is_sewer else wall_scene
	var arch_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Wall_Archway.glb")
	var pillar_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Pillar_Broken.glb") if is_sewer else preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/01_Buildings/DNG_Pillar_Column.glb")
	var skull_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_SkullPile.glb")
	var banner_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WallBanner.glb")
	var chain_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_WallChains.glb")
	var chandelier_scene: PackedScene = preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_IronChandelier.glb")

	# Wide 12m floor (center Deck/Flagstones stays at x = 0)
	if is_sewer and sewer_grate_scene:
		_replace_child_scene($Deck/Flagstones, sewer_grate_scene)
	for side in [-1, 1]:
		var fl: Node3D = _spawn_boss_part(floor_scene, Vector3(float(side) * 4.0, 0.0, 0.0))
		PsxMaterial.apply(fl, material_cache, 0.0, 0.0, 0.04, 1.28)
		# Wide 6m-tall side walls at x = +/-6 facing inward
		var rot: float = PI * 0.5 if side < 0 else -PI * 0.5
		_spawn_boss_part(alt_wall_scene if (is_sewer and encounter_kind == "boss") else wall_scene, Vector3(float(side) * 6.0, 0.0, 0.0), rot)
		_spawn_boss_part(wall_scene, Vector3(float(side) * 6.0, 3.0, 0.0), rot)

	# High 6m flat ceiling across the 12m span
	for cx in [-4.0, 0.0, 4.0]:
		_spawn_boss_part(ceil_scene, Vector3(cx, 6.0, 0.0))

	if encounter_kind == "boss_room_entry" or encounter_kind == "boss_room_exit":
		var is_entry: bool = encounter_kind == "boss_room_entry"
		var z_wall: float = 2.0 if is_entry else -2.0
		var end_rot: float = PI if is_entry else 0.0
		for side in [-1, 1]:
			_spawn_boss_part(wall_scene, Vector3(float(side) * 4.0, 0.0, z_wall), end_rot)
			_spawn_boss_part(wall_scene, Vector3(float(side) * 4.0, 3.0, z_wall), end_rot)
			var pillar: Node3D = _spawn_boss_part(pillar_scene, Vector3(float(side) * 3.2, 0.0, 0.0), 0.0, Vector3(1.15, 2.0, 1.15))
			PsxMaterial.apply(pillar, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)
			_spawn_boss_brazier(Vector3(float(side) * 2.6, 0.0, 0.0), material_cache)
			var skulls: Node3D = _spawn_boss_part(skull_scene, Vector3(float(side) * 4.8, 0.0, 0.0), randf_range(0.0, TAU), Vector3.ONE * 1.15)
			PsxMaterial.apply(skulls, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)
		# Seal upper 3m->6m transition and frame the doorway
		_spawn_boss_part(wall_scene, Vector3(0.0, 3.0, z_wall), end_rot)
		_spawn_boss_part(arch_scene, Vector3(0.0, 0.0, z_wall), end_rot)
	else:
		# Center boss arena: open floor around boss with dramatic side lighting
		for side in [-1, 1]:
			_spawn_boss_brazier(Vector3(float(side) * 2.7, 0.0, 0.6), material_cache)
			var pillar: Node3D = _spawn_boss_part(pillar_scene, Vector3(float(side) * 4.4, 0.0, -0.8), 0.0, Vector3(1.15, 2.0, 1.15))
			PsxMaterial.apply(pillar, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)
			var skulls: Node3D = _spawn_boss_part(skull_scene, Vector3(float(side) * 3.8, 0.0, 0.8), randf_range(0.0, TAU), Vector3.ONE * 1.2)
			PsxMaterial.apply(skulls, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)
			var decor: PackedScene = chain_scene if is_sewer else (banner_scene if side < 0 else chain_scene)
			var hanging: Node3D = _spawn_boss_part(decor, Vector3(float(side) * 5.65, 3.0, 0.0), -float(side) * PI * 0.5, Vector3.ONE * 1.15)
			PsxMaterial.apply(hanging, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)
		var chandelier: Node3D = _spawn_boss_part(chandelier_scene, Vector3(0.0, 5.75, 0.0), 0.0, Vector3.ONE * 1.15)
		var ch_light := Marker3D.new()
		ch_light.position = Vector3(0.0, -1.6, 0.0)
		ch_light.add_to_group("torch_sources")
		chandelier.add_child(ch_light)
		PsxMaterial.apply(chandelier, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)

func _populate_props(index: int, exits: Dictionary, terrain: String, encounter_kind: String, wall_flat: Dictionary, sconce_sides: Dictionary, has_arch: bool, material_cache: Dictionary, layer_idx: int = 0):
	if terrain != "hall" or not exits.is_empty():
		return
	if encounter_kind in ["boss_room_entry", "boss", "boss_room_exit"]:
		return
	if encounter_kind == "boss_leadup":
		_populate_boss_props(index, encounter_kind, wall_flat, has_arch, material_cache)
		return
	if has_arch:
		return

	var is_sewer: bool = layer_idx >= 1
	var active_floor_props: Array[PackedScene] = sewer_floor_props if (is_sewer and not sewer_floor_props.is_empty()) else floor_props
	var active_wall_props: Array[PackedScene] = sewer_wall_props if (is_sewer and not sewer_wall_props.is_empty()) else wall_props
	var active_ceiling_props: Array[PackedScene] = sewer_ceiling_props if (is_sewer and not sewer_ceiling_props.is_empty()) else ceiling_props

	var floor_sides_used := {-1: false, 1: false}
	if encounter_kind.is_empty() and not active_floor_props.is_empty() and randf() < floor_prop_chance:
		var sides := [-1, 1]
		sides.shuffle()
		var count := 2 if randf() < 0.18 else 1
		for i in count:
			var side: int = sides[i]
			var prop_scene: PackedScene = active_floor_props.pick_random()
			var prop := prop_scene.instantiate() as Node3D
			var prop_path := prop_scene.resource_path
			var prop_scale := 0.95
			var x_offset := randf_range(1.26, 1.38) if is_sewer else randf_range(1.16, 1.26)
			if prop_path.ends_with("PROP_RubblePile_Small.glb") or prop_path.ends_with("PROP_FallenBlocks.glb"):
				prop_scale = 0.70
				x_offset = randf_range(1.26, 1.36)
			elif prop_path.ends_with("PROP_SupplyCrate.glb"):
				prop_scale = 0.80
				x_offset = randf_range(1.18, 1.28)
			elif prop_path.ends_with("PROP_Sacks.glb"):
				prop_scale = 0.85
				x_offset = randf_range(1.22, 1.32)
			elif prop_path.ends_with("PROP_SkullPile.glb"):
				prop_scale = 0.95
				x_offset = randf_range(1.26, 1.36) if is_sewer else randf_range(1.12, 1.24)
			elif prop_path.ends_with("PROP_Urns.glb"):
				prop_scale = 0.95
				x_offset = randf_range(1.14, 1.24)
			elif prop_path.ends_with("PROP_StandingBrazier.glb"):
				prop_scale = 0.90
				x_offset = randf_range(1.14, 1.24)
			elif prop_path.ends_with("PROP_Bucket.glb"):
				prop_scale = 1.0
				x_offset = randf_range(1.24, 1.36) if is_sewer else randf_range(1.08, 1.22)
			elif prop_path.ends_with("PROP_Bottles.glb") or prop_path.ends_with("PROP_BrokenBeam.glb"):
				prop_scale = 0.88
				x_offset = randf_range(1.28, 1.38)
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

	if not active_wall_props.is_empty():
		for side in [-1, 1]:
			if not wall_flat[side] or sconce_sides[side] or floor_sides_used[side] or randf() >= wall_prop_chance:
				continue
			var prop_scene: PackedScene = active_wall_props.pick_random()
			var prop_path := prop_scene.resource_path
			var is_hanging := prop_path.ends_with("PROP_WallBanner.glb") or prop_path.ends_with("PROP_WallChains.glb")
			if not is_hanging and not encounter_kind.is_empty():
				continue
			var prop := prop_scene.instantiate() as Node3D
			prop.rotation.y = -side * PI * 0.5
			if is_hanging:
				prop.position = Vector3(side * 1.68, 2.15, randf_range(-0.6, 0.6))
			else:
				prop.position = Vector3(side * 1.66, 0.0, randf_range(-0.45, 0.45))
				if prop_path.ends_with("PROP_DungeonLadder.glb"):
					prop.scale = Vector3.ONE * 0.86
			add_child(prop)
			PsxMaterial.apply(prop, material_cache, 0.0, 3.0, 0.09, 1.45, 1.55, 0.38)

	if not has_arch and not active_ceiling_props.is_empty() and randf() < ceiling_prop_chance:
		var prop_scene: PackedScene = active_ceiling_props.pick_random()
		var prop_path := prop_scene.resource_path
		var prop := prop_scene.instantiate() as Node3D
		if prop_path.ends_with("PROP_Cobweb_Span.glb"):
			prop.position = Vector3(0.0, 3.98, randf_range(-1.0, 1.0))
			prop.scale = Vector3(1.65, 1.0, 1.0)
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
		if prop_path.ends_with("PROP_Cobweb_Span.glb") or prop_path.ends_with("PROP_Cobweb_Corner.glb"):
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
		get_tree().call_group("game_audio", "play", door_sound)

func discard(child_name: String):
	var child = get_node(child_name)
	child.get_parent().remove_child(child)
	child.queue_free()

func append_lights(lights: Array[Vector3]):
	for marker in light_markers:
		if is_instance_valid(marker):
			lights.append(marker.global_position)
