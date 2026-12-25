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
@export_range(0.0, 1.0, 0.05) var junction_foe_prop_chance := 0.35
@export var junction_foe_props: Array[PackedScene] = [
	preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_Cobweb_Corner.glb"),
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
@export var starkcrafts_collection_scene: PackedScene = preload("res://art/PSX_Forest_Level_byStarkCrafts/PSX_Forest_AssetCollection_byStarkCrafts.fbx")
@export var forest_grass_tex: Texture2D = preload("res://art/PSX_Forest_Level_byStarkCrafts/PSX_ForestGround_Tex/PSX_Seamless_WildForestGrass_128px.png")
@export var forest_trail_tex: Texture2D = preload("res://art/PSX_Forest_Level_byStarkCrafts/PSX_ForestGround_Tex/PSX_Seamless_ForestEarthGround_128px.png")
@export var mushroom_grass_tex: Texture2D = preload("res://art/PSX_Forest_Level_byStarkCrafts/PSX_ForestGround_Tex/PSX_Seamless_WildForestClover_128px.png")
@export var mushroom_trail_tex: Texture2D = preload("res://art/PSX_Forest_Level_byStarkCrafts/PSX_ForestGround_Tex/PSX_Seamless_ForestWildGround_128px.png")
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
]
@export var forest_ground_cover: Array[PackedScene] = [
	preload("res://art/PSX_Grass/Models/fern_woodland_large.glb"),
	preload("res://art/PSX_Grass/Models/fern_woodland.glb"),
	preload("res://art/PSX_Grass/Models/grass_medium_dense.glb"),
	preload("res://art/PSX_Grass/Models/ground_clover.glb"),
	preload("res://art/PSX_Grass/Models/flower_bluebell.glb"),
]
@export var forest_shrubs: Array[PackedScene] = [
	preload("res://art/PSX_Grass/Models/bush_low_wild.glb"),
	preload("res://art/PSX_Grass/Models/bush_bramble.glb"),
	preload("res://art/PSX_Trees/Models/psx_bush.glb"),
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
@export var mushroom_ground_cover: Array[PackedScene] = [
	preload("res://art/PSX_Grass/Models/mushroom_cluster.glb"),
	preload("res://art/mushrooms/Mushroom_11/Mushroom_11.glb"),
	preload("res://art/PSX_Grass/Models/moss_cushion.glb"),
	preload("res://art/PSX_Grass/Models/fern_woodland.glb"),
	preload("res://art/PSX_Grass/Models/flower_lavender.glb"),
]
@export var mushroom_shrubs: Array[PackedScene] = [
	preload("res://art/PSX_Grass/Models/mushroom_cluster.glb"),
	preload("res://art/PSX_Grass/Models/bush_bramble.glb"),
	preload("res://art/PSX_Trees/Models/psx_stump.glb"),
	preload("res://art/PSX_Grass/Models/fern_woodland_large.glb"),
]
var hinge: Node3D
var gate: Node3D
var door_sounded := false
var door_sound := "door"
var step_surface: String = "stone"
# Floor meshes and props are merged once and survive hall reuse.
var encounter_floor := false
var light_markers: Array[Marker3D] = []
const GAOL_STEPS_PER_SECTION := 6
static var _stair_mesh_cache: Dictionary = {}
static var _forest_mesh_cache: Dictionary = {}
static var _starkcrafts_parts: Dictionary = {}
static var _starkcrafts_loaded: bool = false
static var _prop_parts_cache: Dictionary = {}

const FOREST_PROP_LIFT := 0.05
const FOREST_PROP_CONTRAST := 1.22
const FOREST_PROP_BOOST := 1.26
const FOREST_PROP_RIM := 0.10
const MUSHROOM_PROP_BOOST := 1.35

const STARKCRAFTS_SCALES := {
	"PSX_Tree1": 0.56,
	"PSX_Tree2": 0.40,
	"PSX_Tree3": 0.24,
	"PSX_Tree4": 0.25,
	"PSX_Treetrunk": 0.72,
	"PSX_Rock": 0.44,
	"PSX_Grass": 1.05,
	"PSX_Reed": 0.88,
	"PSX_Lavender": 0.52,
	"PSX_Dandelion": 0.82,
}

static func clear_static_caches() -> void:
	_stair_mesh_cache.clear()
	_forest_mesh_cache.clear()
	_starkcrafts_parts.clear()
	_starkcrafts_loaded = false
	_prop_parts_cache.clear()

func configure(index: int, exits: Dictionary, terrain: String = "hall", drop: float = 1.05, material_cache: Dictionary = {}, encounter_kind: String = "", layer_idx: int = 0, force_sewer_channel: bool = false, sub_biome: int = 0, is_river_end: bool = false, trail_data: Dictionary = {}):
	encounter_floor = not encounter_kind.is_empty()
	step_surface = "stone"
	if terrain == "river_mouth" or terrain == "river_bridge":
		_build_river_tile(terrain, index, material_cache, is_river_end)
		_finalize_tile(exits, material_cache)
		return
	if layer_idx >= 2:
		_build_forest_tile(index, exits, encounter_kind, 1 if (layer_idx >= 3 or sub_biome >= 1) else 0, material_cache, trail_data)
		_finalize_tile(exits, material_cache, true)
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
				step_surface = "wet" if sewer_floor == sewer_channel_scene else "stone"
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
					if encounter_floor:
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
			step_surface = "wet"
			_randomize_sconce(flight.get_node_or_null("LowerLandingLight"), "lantern")
			_build_slanted_sewage(flight, drop, material_cache)
		else:
			step_surface = "stone"
			var clean_stairs: MeshInstance3D = _build_clean_stairs(flight, drop)
			PsxMaterial.apply(clean_stairs, material_cache, 0.0, 0.0, 0.04, 1.28)
	else:
		_populate_props(index, exits, terrain, encounter_kind, wall_flat, sconce_sides, has_arch, material_cache, layer_idx)

	_finalize_tile(exits, material_cache)

func _finalize_tile(exits: Dictionary, material_cache: Dictionary, skip_merge: bool = false):
	if not skip_merge:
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

func _ensure_starkcrafts_parts() -> void:
	if _starkcrafts_loaded:
		return
	_starkcrafts_loaded = true
	if starkcrafts_collection_scene == null:
		return
	var root := starkcrafts_collection_scene.instantiate() as Node3D
	if root == null:
		return
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			if mi.mesh == null:
				continue
			var part_key: String = mi.name.strip_edges()
			if not STARKCRAFTS_SCALES.has(part_key):
				continue
			var xf: Transform3D = mi.transform
			var p: Node = mi.get_parent()
			while p != null and p is Node3D and p != root:
				xf = (p as Node3D).transform * xf
				p = p.get_parent()
			var base_sc: float = float(STARKCRAFTS_SCALES[part_key])
			var scaled_basis: Basis = Basis.IDENTITY.scaled(Vector3.ONE * base_sc) * xf.basis
			var aabb: AABB = mi.mesh.get_aabb()
			var corners := [
				Vector3(aabb.position.x, aabb.position.y, aabb.position.z),
				Vector3(aabb.end.x, aabb.position.y, aabb.position.z),
				Vector3(aabb.position.x, aabb.end.y, aabb.position.z),
				Vector3(aabb.end.x, aabb.end.y, aabb.position.z),
				Vector3(aabb.position.x, aabb.position.y, aabb.end.z),
				Vector3(aabb.end.x, aabb.position.y, aabb.end.z),
				Vector3(aabb.position.x, aabb.end.y, aabb.end.z),
				Vector3(aabb.end.x, aabb.end.y, aabb.end.z),
			]
			var min_v := Vector3(INF, INF, INF)
			var max_v := Vector3(-INF, -INF, -INF)
			for c in corners:
				var tc: Vector3 = scaled_basis * c
				min_v.x = minf(min_v.x, tc.x)
				min_v.y = minf(min_v.y, tc.y)
				min_v.z = minf(min_v.z, tc.z)
				max_v.x = maxf(max_v.x, tc.x)
				max_v.y = maxf(max_v.y, tc.y)
				max_v.z = maxf(max_v.z, tc.z)
			var offset := Vector3(-(min_v.x + max_v.x) * 0.5, -min_v.y, -(min_v.z + max_v.z) * 0.5)
			_starkcrafts_parts[part_key] = {
				"mesh": mi.mesh,
				"xform": Transform3D(scaled_basis, offset),
			}
	root.free()

func _get_prop_parts(scene: PackedScene, material_cache: Dictionary, boost: float) -> Array:
	if scene == null:
		return []
	var key := "%s|%.2f" % [scene.resource_path, boost]
	var cached = _prop_parts_cache.get(key)
	if cached != null:
		return cached as Array
	var inst := scene.instantiate() as Node3D
	if inst == null:
		return []
	PsxMaterial.apply(inst, material_cache, 0.0, 0.0, FOREST_PROP_LIFT, FOREST_PROP_CONTRAST, boost, FOREST_PROP_RIM)
	var parts: Array = []
	var stack: Array[Node] = [inst]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			if mi.mesh == null:
				continue
			var rel: Transform3D = mi.transform
			var anc: Node = mi.get_parent()
			while anc != null and anc != inst:
				if anc is Node3D:
					rel = (anc as Node3D).transform * rel
				anc = anc.get_parent()
			for s in mi.mesh.get_surface_count():
				var mat := mi.get_active_material(s)
				if mat is ShaderMaterial:
					parts.append({"mesh": mi.mesh, "surface": s, "xform": rel, "mat": mat})
	inst.free()
	_prop_parts_cache[key] = parts
	return parts

func _get_starkcrafts_parts(part_key: String, material_cache: Dictionary) -> Array:
	_ensure_starkcrafts_parts()
	var cache_key := "_sc_%s" % part_key
	var cached = _prop_parts_cache.get(cache_key)
	if cached != null:
		return cached as Array
	var part = _starkcrafts_parts.get(part_key)
	if part == null:
		return []
	var mi := MeshInstance3D.new()
	mi.mesh = part["mesh"]
	mi.transform = part["xform"]
	PsxMaterial.apply(mi, material_cache, 0.0, 0.0, FOREST_PROP_LIFT, FOREST_PROP_CONTRAST, FOREST_PROP_BOOST, FOREST_PROP_RIM)
	var parts: Array = []
	for s in mi.mesh.get_surface_count():
		var mat := mi.get_active_material(s)
		if mat is ShaderMaterial:
			parts.append({"mesh": mi.mesh, "surface": s, "xform": part["xform"], "mat": mat})
	mi.free()
	_prop_parts_cache[cache_key] = parts
	return parts

func _append_parts_to_batch(batches: Dictionary, parts: Array, pos: Vector3, scale_val: float, rot_y: float) -> void:
	if parts.is_empty():
		return
	var xf := Transform3D(Basis(Vector3.UP, rot_y).scaled(Vector3.ONE * scale_val), pos)
	for p in parts:
		var mat: Material = p["mat"]
		if not batches.has(mat):
			batches[mat] = []
		(batches[mat] as Array).append({"mesh": p["mesh"], "surface": p["surface"], "xform": xf * (p["xform"] as Transform3D)})

func _append_mesh_to_batch(batches: Dictionary, mesh: ArrayMesh, xform: Transform3D, material_cache: Dictionary, ceiling_fade: float, lift_override: float, contrast_override: float, light_boost: float, cave_stars: float = 0.0, detail_tex: Texture2D = null) -> void:
	if mesh == null:
		return
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	PsxMaterial.apply(mi, material_cache, ceiling_fade, 0.0, lift_override, contrast_override, light_boost, 0.0, Vector2.ZERO, cave_stars, detail_tex)
	for s in mesh.get_surface_count():
		var mat := mi.get_active_material(s)
		if mat is ShaderMaterial:
			if not batches.has(mat):
				batches[mat] = []
			(batches[mat] as Array).append({"mesh": mesh, "surface": s, "xform": xform})
	mi.free()

func _commit_batch_mesh(parent_node: Node3D, batches: Dictionary, node_name: String = "MergedStatic") -> MeshInstance3D:
	if batches.is_empty():
		return null
	var merged := ArrayMesh.new()
	for mat in batches:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for item in batches[mat]:
			st.append_from(item["mesh"], item["surface"], item["xform"])
		st.set_material(mat)
		st.commit(merged)
	var batch := MeshInstance3D.new()
	batch.name = node_name
	batch.mesh = merged
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent_node.add_child(batch)
	return batch

func _spawn_starkcrafts_part(part_key: String, pos: Vector3, scale_val: float, rot_y: float, material_cache: Dictionary, parent_node: Node = null, boost: float = 1.25) -> Node3D:
	_ensure_starkcrafts_parts()
	var part = _starkcrafts_parts.get(part_key)
	if part == null:
		return null
	var pivot := Node3D.new()
	pivot.position = pos
	pivot.rotation.y = rot_y
	pivot.scale = Vector3.ONE * scale_val
	var mi := MeshInstance3D.new()
	mi.mesh = part["mesh"]
	mi.transform = part["xform"]
	pivot.add_child(mi)
	(parent_node if parent_node != null else self).add_child(pivot)
	PsxMaterial.apply(pivot, material_cache, 0.0, 0.0, FOREST_PROP_LIFT, FOREST_PROP_CONTRAST, boost, FOREST_PROP_RIM)
	return pivot

func _trail_x_at_z(z: float, trail_data: Dictionary) -> float:
	if trail_data.is_empty():
		return 0.0
	var u: float = clampf((2.0 - z) / 4.0, 0.0, 1.0)
	var u2: float = u * u
	var u3: float = u2 * u
	var x0: float = float(trail_data.get("in_x", 0.0))
	var x1: float = float(trail_data.get("out_x", 0.0))
	var m0: float = float(trail_data.get("in_slope", 0.0))
	var m1: float = float(trail_data.get("out_slope", 0.0))
	return (2.0 * u3 - 3.0 * u2 + 1.0) * x0 + (u3 - 2.0 * u2 + u) * m0 + (-2.0 * u3 + 3.0 * u2) * x1 + (u3 - u2) * m1

func _forest_ground_color(is_mushroom: bool, trail_blend: float, dist_from_center: float) -> Color:
	var depth_fade: float = clampf((dist_from_center - 4.5) / 8.0, 0.0, 1.0)
	var grass_col: Color = Color(0.62, 0.70, 0.88) if is_mushroom else Color(0.84, 0.94, 0.80)
	var deep_col: Color = Color(0.42, 0.46, 0.66) if is_mushroom else Color(0.56, 0.66, 0.54)
	var path_col: Color = Color(0.76, 0.70, 0.88) if is_mushroom else Color(0.92, 0.86, 0.78)
	var carpet: Color = grass_col.lerp(deep_col, depth_fade * 0.65)
	var out: Color = carpet.lerp(path_col, clampf(trail_blend, 0.0, 1.0))
	out.a = clampf(trail_blend, 0.0, 1.0)
	return out

func _cavern_arch_y(x: float, _open_l: bool, _open_r: bool) -> float:
	var ax: float = clampf(absf(x) / 18.0, 0.0, 1.0)
	return 7.6 + 5.2 * sqrt(maxf(0.0, 1.0 - ax * ax))

func _river_bank_y(x: float) -> float:
	var ax: float = absf(x)
	if ax <= 5.4:
		return -0.88
	var u: float = clampf((ax - 5.4) / 10.6, 0.0, 1.0)
	return lerpf(-0.88, 0.0, u * u * 0.65 + u * 0.35)

func _build_cavern_arch_mesh(drop: float, sloped: bool, open_l: bool, open_r: bool, rock_mat: Material) -> ArrayMesh:
	var roof_mesh := ArrayMesh.new()
	var st_r := SurfaceTool.new()
	st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x_segs: int = 12
	var z_segs: int = 2
	var col_low := Color(0.56, 0.56, 0.58)
	var col_top := Color(0.30, 0.32, 0.36)
	for iz in z_segs:
		var tz0: float = float(iz) / float(z_segs)
		var tz1: float = float(iz + 1) / float(z_segs)
		var z0: float = lerpf(2.0, -2.0, tz0)
		var z1: float = lerpf(2.0, -2.0, tz1)
		var sy0: float = -drop * tz0 if sloped else 0.0
		var sy1: float = -drop * tz1 if sloped else 0.0
		for ix in x_segs:
			var x0: float = lerpf(-18.0, 18.0, float(ix) / float(x_segs))
			var x1: float = lerpf(-18.0, 18.0, float(ix + 1) / float(x_segs))
			var y0: float = _cavern_arch_y(x0, open_l, open_r)
			var y1: float = _cavern_arch_y(x1, open_l, open_r)
			var p0 := Vector3(x0, y0 + sy0, z0)
			var p1 := Vector3(x1, y1 + sy0, z0)
			var p2 := Vector3(x1, y1 + sy1, z1)
			var p3 := Vector3(x0, y0 + sy1, z1)
			var n0 := Vector3(-x0 * 0.22, -maxf(1.0, y0 - 5.0), 0.0).normalized()
			var n1 := Vector3(-x1 * 0.22, -maxf(1.0, y1 - 5.0), 0.0).normalized()
			var c0: Color = col_low.lerp(col_top, clampf((y0 - 7.6) / 5.2, 0.0, 1.0))
			var c1: Color = col_low.lerp(col_top, clampf((y1 - 7.6) / 5.2, 0.0, 1.0))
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

func _build_forest_floor_mesh(index: int, open_l: bool, open_r: bool, has_fwd: bool, is_mushroom: bool, wide_clearing: bool, trail_data: Dictionary) -> ArrayMesh:
	var grass_tex: Texture2D = mushroom_grass_tex if is_mushroom else forest_grass_tex
	var ground_mat := _make_tex_mat(grass_tex, "M_MushroomGrass" if is_mushroom else "M_ForestGrass")
	var floor_mesh := ArrayMesh.new()
	var st_f := SurfaceTool.new()
	st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z_segs: int = 4
	var tile_z_off: float = -float(index) * 4.0
	var uv_s: float = 0.45

	if not open_l and not open_r and not wide_clearing:
		for iz in z_segs:
			var z0: float = lerpf(2.0, -2.0, float(iz) / float(z_segs))
			var z1: float = lerpf(2.0, -2.0, float(iz + 1) / float(z_segs))
			var cx0: float = _trail_x_at_z(z0, trail_data)
			var cx1: float = _trail_x_at_z(z1, trail_data)
			var wz0: float = tile_z_off + z0
			var wz1: float = tile_z_off + z1
			var wobble0: float = 0.14 * sin(wz0 * 0.72) + 0.08 * cos(wz0 * 1.45)
			var wobble1: float = 0.14 * sin(wz1 * 0.72) + 0.08 * cos(wz1 * 1.45)
			var offs: Array[float] = [-16.0, -12.0, -8.5, -5.5, -2.35, -1.55, -0.88, 0.0, 0.88, 1.55, 2.35, 5.5, 8.5, 12.0, 16.0]
			for ix in range(offs.size() - 1):
				var is_edge_l: bool = (ix == 0)
				var is_edge_r: bool = (ix == offs.size() - 2)
				var ox0: float = offs[ix]
				var ox1: float = offs[ix + 1]
				var x00: float = -16.0 if is_edge_l else clampf(cx0 + ox0, -15.8, 15.8)
				var x10: float = 16.0 if is_edge_r else clampf(cx0 + ox1, -15.8, 15.8)
				var x01: float = -16.0 if is_edge_l else clampf(cx1 + ox0, -15.8, 15.8)
				var x11: float = 16.0 if is_edge_r else clampf(cx1 + ox1, -15.8, 15.8)
				if absf(ox0) > 4.0 and absf(ox1) > 4.0:
					x00 = ox0 if ix < 4 else x00
					x01 = ox0 if ix < 4 else x01
					x10 = ox1 if ix >= 10 else x10
					x11 = ox1 if ix >= 10 else x11
				var d00: float = absf(x00 - cx0) + wobble0 * 0.35
				var d10: float = absf(x10 - cx0) + wobble0 * 0.35
				var d01: float = absf(x01 - cx1) + wobble1 * 0.35
				var d11: float = absf(x11 - cx1) + wobble1 * 0.35
				var b00: float = 1.0 - smoothstep(0.86, 1.58, d00)
				var b10: float = 1.0 - smoothstep(0.86, 1.58, d10)
				var b01: float = 1.0 - smoothstep(0.86, 1.58, d01)
				var b11: float = 1.0 - smoothstep(0.86, 1.58, d11)
				_add_colored_quad(
					st_f,
					Vector3(x00, 0.0, z0), Vector3(x10, 0.0, z0), Vector3(x11, 0.0, z1), Vector3(x01, 0.0, z1),
					Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP,
					Vector2(x00 * uv_s, wz0 * uv_s),
					Vector2(x10 * uv_s, wz0 * uv_s),
					Vector2(x11 * uv_s, wz1 * uv_s),
					Vector2(x01 * uv_s, wz1 * uv_s),
					_forest_ground_color(is_mushroom, b00, absf(x00)),
					_forest_ground_color(is_mushroom, b10, absf(x10)),
					_forest_ground_color(is_mushroom, b11, absf(x11)),
					_forest_ground_color(is_mushroom, b01, absf(x01))
				)
	else:
		var x_min: float = -2.0 if open_l else -16.0
		var x_max: float = 2.0 if open_r else 16.0
		var candidate_xs: Array[float] = [-16.0, -12.5, -9.2, -6.2, -4.8, -3.6, -2.5, -2.0, -1.55, -0.88, 0.0, 0.88, 1.55, 2.0, 2.5, 3.6, 4.8, 6.2, 9.2, 12.5, 16.0]
		var xs: Array[float] = []
		for cx in candidate_xs:
			if cx >= x_min - 0.001 and cx <= x_max + 0.001:
				xs.append(cx)
		var zs: Array[float] = [2.0, 1.55, 0.88, 0.0, -0.88, -1.55, -2.0]
		for iz in range(zs.size() - 1):
			var z0: float = zs[iz]
			var z1: float = zs[iz + 1]
			var wz0: float = tile_z_off + z0
			var wz1: float = tile_z_off + z1
			for ix in range(xs.size() - 1):
				var x0: float = xs[ix]
				var x1: float = xs[ix + 1]
				var pts_xz := [Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]
				var cols: Array[Color] = []
				for pt in pts_xz:
					var b: float = 0.0
					if wide_clearing:
						b = 1.0 - smoothstep(3.4, 4.9, absf(pt.x))
					else:
						# Back path (z >= 0, x ~ 0)
						var d_back: float = Vector2(pt.x, minf(0.0, pt.y)).length()
						b = maxf(b, 1.0 - smoothstep(0.86, 1.58, d_back))
						if has_fwd:
							b = maxf(b, 1.0 - smoothstep(0.86, 1.58, absf(pt.x)))
						if open_l:
							var d_l: float = Vector2(maxf(0.0, pt.x), pt.y).length()
							b = maxf(b, 1.0 - smoothstep(0.86, 1.58, d_l))
						if open_r:
							var d_r: float = Vector2(minf(0.0, pt.x), pt.y).length()
							b = maxf(b, 1.0 - smoothstep(0.86, 1.58, d_r))
					cols.append(_forest_ground_color(is_mushroom, b, absf(pt.x)))
				_add_colored_quad(
					st_f,
					Vector3(x0, 0.0, z0), Vector3(x1, 0.0, z0), Vector3(x1, 0.0, z1), Vector3(x0, 0.0, z1),
					Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP,
					Vector2(x0 * uv_s, wz0 * uv_s),
					Vector2(x1 * uv_s, wz0 * uv_s),
					Vector2(x1 * uv_s, wz1 * uv_s),
					Vector2(x0 * uv_s, wz1 * uv_s),
					cols[0], cols[1], cols[2], cols[3]
				)
	st_f.set_material(ground_mat)
	st_f.commit(floor_mesh)
	return floor_mesh

func _get_forest_roof_mesh(open_l: bool, open_r: bool) -> ArrayMesh:
	var key := "forest_roof_v5_%d_%d" % [1 if open_l else 0, 1 if open_r else 0]
	var cached = _forest_mesh_cache.get(key)
	if cached != null:
		return cached
	var rock_mat := _make_tex_mat(cavern_rock_tex, "M_CavernRock")
	var roof_mesh: ArrayMesh = _build_cavern_arch_mesh(0.0, false, open_l, open_r, rock_mat)
	_forest_mesh_cache[key] = roof_mesh
	return roof_mesh

func _get_forest_passage_meshes(is_mushroom: bool) -> Dictionary:
	var key := "forest_passage_v5_%d" % (1 if is_mushroom else 0)
	var cached = _forest_mesh_cache.get(key)
	if cached != null:
		return cached
	var grass_tex: Texture2D = mushroom_grass_tex if is_mushroom else forest_grass_tex
	var ground_mat := _make_tex_mat(grass_tex, "M_MushroomGrass" if is_mushroom else "M_ForestGrass")
	var rock_mat := _make_tex_mat(cavern_rock_tex, "M_CavernRock")
	var uv_s: float = 0.45
	var floor_mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Flat side passage spanning x in [0, 16], z in [-2, 2] with central trail blended into grass/clover.
	var zs: Array[float] = [2.0, 1.55, 0.88, -0.88, -1.55, -2.0]
	for iz in range(zs.size() - 1):
		var z0: float = zs[iz]
		var z1: float = zs[iz + 1]
		var b0: float = 1.0 - smoothstep(0.86, 1.58, absf(z0))
		var b1: float = 1.0 - smoothstep(0.86, 1.58, absf(z1))
		var c0: Color = _forest_ground_color(is_mushroom, b0, absf(z0))
		var c1: Color = _forest_ground_color(is_mushroom, b1, absf(z1))
		_add_colored_quad(
			st,
			Vector3(0.0, 0.0, z0), Vector3(16.0, 0.0, z0), Vector3(16.0, 0.0, z1), Vector3(0.0, 0.0, z1),
			Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP,
			Vector2(0.0, z0 * uv_s), Vector2(16.0 * uv_s, z0 * uv_s), Vector2(16.0 * uv_s, z1 * uv_s), Vector2(0.0, z1 * uv_s),
			c0, c0, c1, c1
		)
	st.set_material(ground_mat)
	st.commit(floor_mesh)

	var roof_mesh := ArrayMesh.new()
	var st_r := SurfaceTool.new()
	st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rc := Color(0.36, 0.38, 0.42)
	_add_colored_quad(
		st_r,
		Vector3(0.0, 10.6, -2.0), Vector3(16.0, 10.6, -2.0), Vector3(16.0, 10.6, 2.0), Vector3(0.0, 10.6, 2.0),
		Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN,
		Vector2(0.0, -0.5), Vector2(4.0, -0.5), Vector2(4.0, 0.5), Vector2(0.0, 0.5),
		rc, rc, rc, rc
	)
	st_r.set_material(rock_mat)
	st_r.commit(roof_mesh)

	var data := {"floor": floor_mesh, "roof": roof_mesh}
	_forest_mesh_cache[key] = data
	return data

func _get_forest_deadend_meshes(is_mushroom: bool) -> Dictionary:
	var key := "forest_deadend_v5_%d" % (1 if is_mushroom else 0)
	var cached = _forest_mesh_cache.get(key)
	if cached != null:
		return cached
	var grass_tex: Texture2D = mushroom_grass_tex if is_mushroom else forest_grass_tex
	var ground_mat := _make_tex_mat(grass_tex, "M_MushroomGrass" if is_mushroom else "M_ForestGrass")
	var rock_mat := _make_tex_mat(cavern_rock_tex, "M_CavernRock")
	var xs: Array[float] = [-16.0, -12.0, -8.5, -5.0, -2.0, 0.0, 2.0, 5.0, 8.5, 12.0, 16.0]
	var uv_s: float = 0.45
	var floor_mesh := ArrayMesh.new()
	var st_f := SurfaceTool.new()
	st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ix in range(xs.size() - 1):
		var x0: float = xs[ix]
		var x1: float = xs[ix + 1]
		var c0: Color = _forest_ground_color(is_mushroom, 0.0, absf(x0))
		var c1: Color = _forest_ground_color(is_mushroom, 0.0, absf(x1))
		var far0: Color = _forest_ground_color(is_mushroom, 0.0, maxf(absf(x0), 11.0))
		var far1: Color = _forest_ground_color(is_mushroom, 0.0, maxf(absf(x1), 11.0))
		_add_colored_quad(
			st_f,
			Vector3(x0, 0.0, -2.0), Vector3(x1, 0.0, -2.0), Vector3(x1, 0.0, -18.0), Vector3(x0, 0.0, -18.0),
			Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP,
			Vector2(x0 * uv_s, -2.0 * uv_s), Vector2(x1 * uv_s, -2.0 * uv_s), Vector2(x1 * uv_s, -18.0 * uv_s), Vector2(x0 * uv_s, -18.0 * uv_s),
			c0, c1, far1, far0
		)
	st_f.set_material(ground_mat)
	st_f.commit(floor_mesh)

	var rock_mesh := ArrayMesh.new()
	var st_r := SurfaceTool.new()
	st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
	var col_low := Color(0.56, 0.56, 0.58)
	var col_top := Color(0.30, 0.32, 0.36)
	for ix in range(xs.size() - 1):
		var x0: float = xs[ix]
		var x1: float = xs[ix + 1]
		var ry0: float = _cavern_arch_y(x0, false, false)
		var ry1: float = _cavern_arch_y(x1, false, false)
		var rc0: Color = col_low.lerp(col_top, clampf((ry0 - 7.6) / 5.2, 0.0, 1.0))
		var rc1: Color = col_low.lerp(col_top, clampf((ry1 - 7.6) / 5.2, 0.0, 1.0))
		# Overhead starry cavern ceiling only (no vertical stone back wall behind dead-end woods).
		_add_colored_quad(
			st_r,
			Vector3(x0, ry0, -2.0), Vector3(x0, ry0, -18.0), Vector3(x1, ry1, -18.0), Vector3(x1, ry1, -2.0),
			Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN,
			Vector2(x0 * 0.25, -0.5), Vector2(x0 * 0.25, -4.5), Vector2(x1 * 0.25, -4.5), Vector2(x1 * 0.25, -0.5),
			rc0, rc0, rc1, rc1
		)
	st_r.set_material(rock_mat)
	st_r.commit(rock_mesh)

	var data := {"floor": floor_mesh, "rock": rock_mesh}
	_forest_mesh_cache[key] = data
	return data

func _get_river_meshes() -> Dictionary:
	var key := "river_meshes_v5"
	var cached = _forest_mesh_cache.get(key)
	if cached != null:
		return cached
	var water_mat := _make_tex_mat(river_water_tex, "M_RiverWater")
	var grass_mat := _make_tex_mat(forest_grass_tex, "M_ForestGrass")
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
		_add_quad(st_curb, Vector3(xa, ch, 2.0), Vector3(xb, ch, 2.0), Vector3(xb, ch, -2.0), Vector3(xa, ch, -2.0), Vector3.UP, Vector2(0.0, 0.0), Vector2(0.15, 0.0), Vector2(0.15, 1.3), Vector2(0.0, 1.3))
		_add_quad(st_curb, Vector3(x_in, 0.0, 2.0), Vector3(x_in, ch, 2.0), Vector3(x_in, ch, -2.0), Vector3(x_in, 0.0, -2.0), Vector3(-side, 0.0, 0.0), Vector2(0.0, 0.0), Vector2(0.1, 0.0), Vector2(0.1, 1.3), Vector2(0.0, 1.3))
		_add_quad(st_curb, Vector3(x_out, ch, 2.0), Vector3(x_out, -1.05, 2.0), Vector3(x_out, -1.05, -2.0), Vector3(x_out, ch, -2.0), Vector3(side, 0.0, 0.0), Vector2(0.0, 0.0), Vector2(0.5, 0.0), Vector2(0.5, 1.3), Vector2(0.0, 1.3))
	st_curb.set_material(moss_stone_mat)
	st_curb.commit(bridge_mesh)

	var water_mesh := ArrayMesh.new()
	var st_w := SurfaceTool.new()
	st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_quad(st_w, Vector3(-6.2, -0.82, 2.0), Vector3(6.2, -0.82, 2.0), Vector3(6.2, -0.82, -2.0), Vector3(-6.2, -0.82, -2.0), Vector3.UP, Vector2(0.0, 0.0), Vector2(3.5, 0.0), Vector2(3.5, 1.2), Vector2(0.0, 1.2))
	st_w.set_material(water_mat)
	st_w.commit(water_mesh)

	# Sculpted sloping riverbanks rising cleanly from water's edge to flat y = 0.0 at x = +-16.0.
	var bank_mesh := ArrayMesh.new()
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wet_col := Color(0.56, 0.66, 0.54)
	var high_col := Color(0.76, 0.88, 0.72)
	var bank_xs: Array[float] = [5.4, 7.6, 10.2, 13.0, 16.0]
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
				Vector2(x0 * 0.45, 0.9), Vector2(x1 * 0.45, 0.9), Vector2(x1 * 0.45, -0.9), Vector2(x0 * 0.45, -0.9),
				c0, c1, c1, c0
			)
	st_b.set_material(grass_mat)
	st_b.commit(bank_mesh)

	var roof_mesh: ArrayMesh = _build_cavern_arch_mesh(0.0, false, false, false, rock_mat)

	var mouth_wall := ArrayMesh.new()
	var st_mw := SurfaceTool.new()
	st_mw.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mw_col := Color(0.55, 0.56, 0.58)
	_add_colored_quad(st_mw, Vector3(-18.0, -0.95, 2.0), Vector3(-1.95, -0.95, 2.0), Vector3(-1.95, 12.85, 2.0), Vector3(-18.0, 12.85, 2.0), Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector2(0.0, 3.6), Vector2(4.0, 3.6), Vector2(4.0, 0.0), Vector2(0.0, 0.0), mw_col, mw_col, mw_col, mw_col)
	_add_colored_quad(st_mw, Vector3(1.95, -0.95, 2.0), Vector3(18.0, -0.95, 2.0), Vector3(18.0, 12.85, 2.0), Vector3(1.95, 12.85, 2.0), Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector2(0.0, 3.6), Vector2(4.0, 3.6), Vector2(4.0, 0.0), Vector2(0.0, 0.0), mw_col, mw_col, mw_col, mw_col)
	_add_colored_quad(st_mw, Vector3(-1.95, 2.92, 2.0), Vector3(1.95, 2.92, 2.0), Vector3(1.95, 12.85, 2.0), Vector3(-1.95, 12.85, 2.0), Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector2(0.0, 2.8), Vector2(1.1, 2.8), Vector2(1.1, 0.0), Vector2(0.0, 0.0), mw_col, mw_col, mw_col, mw_col)
	st_mw.set_material(rock_mat)
	st_mw.commit(mouth_wall)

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

func _spawn_brazier_at(pos: Vector3, scale_val: float, material_cache: Dictionary, parent_node: Node = null, batches: Dictionary = {}):
	var brazier := junction_brazier_scene.instantiate() as Node3D
	brazier.position = pos
	brazier.scale = Vector3.ONE * scale_val
	(parent_node if parent_node != null else self).add_child(brazier)
	var b_light := Marker3D.new()
	b_light.position = Vector3(0.0, 1.0, 0.0)
	b_light.add_to_group("torch_sources")
	brazier.add_child(b_light)
	PsxMaterial.apply(brazier, material_cache, 0.0, 0.0, 0.08, 1.38, 1.45, 0.30)
	if not batches.is_empty():
		# Only the flames animate. Keep their parent transform and animation paths.
		var stand := brazier.get_node_or_null("PROP_StandingBrazier") as MeshInstance3D
		if stand and stand.mesh:
			for surface in stand.mesh.get_surface_count():
				var mat := stand.get_active_material(surface)
				if not batches.has(mat):
					batches[mat] = []
				batches[mat].append({"mesh": stand.mesh, "surface": surface, "xform": brazier.transform * stand.transform})
			stand.mesh = null

func _build_river_tile(terrain: String, index: int, material_cache: Dictionary, is_river_end: bool = false):
	step_surface = "stone"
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
		var sk_mat := _make_tex_mat(forest_grass_tex, "M_ForestGrass")
		var sk_col := Color(0.68, 0.78, 0.64)
		_add_colored_quad(st_sk, Vector3(-16.0, -0.92, -2.0), Vector3(16.0, -0.92, -2.0), Vector3(16.0, 0.02, -2.0), Vector3(-16.0, 0.02, -2.0), Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector2(0.0, 0.0), Vector2(10.0, 0.0), Vector2(10.0, 0.4), Vector2(0.0, 0.4), sk_col, sk_col, sk_col, sk_col)
		st_sk.set_material(sk_mat)
		st_sk.commit(skirt_mesh)
		var sk_mi := MeshInstance3D.new()
		sk_mi.name = "ForestShoreSkirt"
		sk_mi.mesh = skirt_mesh
		add_child(sk_mi)
		PsxMaterial.apply(sk_mi, material_cache, 0.0, 0.0, 0.06, 1.18, 1.14)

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

func _batch_forest_tree(batches: Dictionary, is_mushroom: bool, is_far: bool, pos: Vector3, scale_val: float, rot_y: float, material_cache: Dictionary) -> void:
	if is_mushroom:
		if not is_far and randf() < 0.16 and not forest_trees_near.is_empty():
			_append_parts_to_batch(batches, _get_prop_parts(forest_trees_near[1], material_cache, FOREST_PROP_BOOST), pos, scale_val * 0.78, rot_y)
			return
		var near_pool: Array[PackedScene] = mushroom_giants_near if not mushroom_giants_near.is_empty() else mushroom_giants_far
		var far_pool: Array[PackedScene] = mushroom_giants_far if not mushroom_giants_far.is_empty() else mushroom_giants_near
		if near_pool.is_empty():
			return
		var tier: float = randf()
		var chosen_pool: Array[PackedScene] = near_pool
		var tier_scale: float = 1.0
		var spawn_pos: Vector3 = pos
		var side_sign: float = 1.0 if pos.x >= 0.0 else -1.0
		if not is_far:
			if tier < 0.28:
				tier_scale = randf_range(0.62, 1.05)
				chosen_pool = near_pool
			elif tier < 0.72:
				tier_scale = randf_range(1.20, 1.95)
				chosen_pool = near_pool
			elif tier < 0.90:
				tier_scale = randf_range(2.05, 2.75)
				chosen_pool = near_pool
				spawn_pos.x += side_sign * 0.55
			else:
				tier_scale = randf_range(2.65, 3.35)
				chosen_pool = far_pool
				spawn_pos.x += side_sign * 1.10
		else:
			if tier < 0.20:
				tier_scale = randf_range(1.05, 1.65)
				chosen_pool = near_pool
			elif tier < 0.62:
				tier_scale = randf_range(1.75, 2.55)
				chosen_pool = far_pool
			else:
				tier_scale = randf_range(2.15, 2.75) if absf(pos.x) >= 10.5 else randf_range(2.65, 3.50)
				chosen_pool = far_pool
		var final_scale: float = tier_scale * clampf(scale_val, 0.88, 1.15)
		if final_scale >= 2.3:
			spawn_pos.y -= 0.14
		_append_parts_to_batch(batches, _get_prop_parts(chosen_pool.pick_random(), material_cache, MUSHROOM_PROP_BOOST), spawn_pos, final_scale, rot_y)
		return
	if randf() < 0.42:
		var sc_keys: Array = ["PSX_Tree3", "PSX_Tree4", "PSX_Tree2"] if is_far else ["PSX_Tree1", "PSX_Tree2", "PSX_Tree4"]
		var sc_parts: Array = _get_starkcrafts_parts(str(sc_keys.pick_random()), material_cache)
		if not sc_parts.is_empty():
			_append_parts_to_batch(batches, sc_parts, pos, scale_val, rot_y)
			return
	var t_pool: Array[PackedScene] = forest_trees_far if is_far else forest_trees_near
	if t_pool.is_empty():
		return
	_append_parts_to_batch(batches, _get_prop_parts(t_pool.pick_random(), material_cache, FOREST_PROP_BOOST), pos, scale_val, rot_y)

func _batch_forest_cover(batches: Dictionary, is_mushroom: bool, pos: Vector3, scale_val: float, rot_y: float, material_cache: Dictionary) -> void:
	if randf() < 0.30:
		var sc_key: String = "PSX_Lavender" if is_mushroom else str(["PSX_Grass", "PSX_Dandelion"].pick_random())
		var sc_parts: Array = _get_starkcrafts_parts(sc_key, material_cache)
		if not sc_parts.is_empty():
			_append_parts_to_batch(batches, sc_parts, pos, scale_val, rot_y)
			return
	var pool: Array[PackedScene] = mushroom_ground_cover if is_mushroom else forest_ground_cover
	if pool.is_empty():
		return
	_append_parts_to_batch(batches, _get_prop_parts(pool.pick_random(), material_cache, FOREST_PROP_BOOST), pos, scale_val, rot_y)

func _batch_forest_shrub(batches: Dictionary, is_mushroom: bool, pos: Vector3, scale_val: float, rot_y: float, material_cache: Dictionary) -> void:
	if randf() < 0.28:
		var sc_key: String = "PSX_Rock" if (is_mushroom or randf() < 0.55) else "PSX_Treetrunk"
		var sc_parts: Array = _get_starkcrafts_parts(sc_key, material_cache)
		if not sc_parts.is_empty():
			_append_parts_to_batch(batches, sc_parts, pos, scale_val, rot_y)
			return
	var pool: Array[PackedScene] = mushroom_shrubs if is_mushroom else forest_shrubs
	if pool.is_empty():
		return
	_append_parts_to_batch(batches, _get_prop_parts(pool.pick_random(), material_cache, FOREST_PROP_BOOST), pos, scale_val, rot_y)

func _build_forest_pit_floor_data(index: int, is_mushroom: bool) -> Dictionary:
	var grass_tex: Texture2D = mushroom_grass_tex if is_mushroom else forest_grass_tex
	var ground_mat := _make_tex_mat(grass_tex, "M_MushroomGrass" if is_mushroom else "M_ForestGrass")
	var rock_mat := _make_tex_mat(cavern_rock_tex, "M_CavernRock")
	var tile_z_off: float = -float(index) * 4.0
	var uv_s: float = 0.45
	var pit_r: float = 1.62
	var segs: int = 16

	var floor_mesh := ArrayMesh.new()
	var st_f := SurfaceTool.new()
	st_f.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Radial patch from the circular pit rim (r = 1.62) out to the tile's central square [-2, 2] x [-2, 2].
	for i in segs:
		var a0: float = float(i) * TAU / float(segs)
		var a1: float = float(i + 1) * TAU / float(segs)
		var d0 := Vector2(cos(a0), sin(a0))
		var d1 := Vector2(cos(a1), sin(a1))
		var o0: Vector2 = d0 * (2.0 / maxf(absf(d0.x), absf(d0.y)))
		var o1: Vector2 = d1 * (2.0 / maxf(absf(d1.x), absf(d1.y)))
		var r0: Vector2 = d0 * pit_r
		var r1: Vector2 = d1 * pit_r
		var col_rim := _forest_ground_color(is_mushroom, 1.0, pit_r) * Color(0.55, 0.50, 0.48, 1.0)
		var col_o0 := _forest_ground_color(is_mushroom, 1.0 - smoothstep(3.4, 4.9, absf(o0.x)), absf(o0.x))
		var col_o1 := _forest_ground_color(is_mushroom, 1.0 - smoothstep(3.4, 4.9, absf(o1.x)), absf(o1.x))
		_add_colored_quad(
			st_f,
			Vector3(r0.x, 0.0, r0.y), Vector3(o0.x, 0.0, o0.y), Vector3(o1.x, 0.0, o1.y), Vector3(r1.x, 0.0, r1.y),
			Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP,
			Vector2(r0.x * uv_s, (tile_z_off + r0.y) * uv_s),
			Vector2(o0.x * uv_s, (tile_z_off + o0.y) * uv_s),
			Vector2(o1.x * uv_s, (tile_z_off + o1.y) * uv_s),
			Vector2(r1.x * uv_s, (tile_z_off + r1.y) * uv_s),
			col_rim, col_o0, col_o1, col_rim
		)
	# Flanking clearing bands [-16, -2] and [2, 16] matching _build_forest_floor_mesh.
	var flanks := [[-16.0, -12.5, -9.2, -6.2, -4.8, -3.6, -2.5, -2.0], [2.0, 2.5, 3.6, 4.8, 6.2, 9.2, 12.5, 16.0]]
	for xs in flanks:
		for ix in range(xs.size() - 1):
			var x0: float = float(xs[ix])
			var x1: float = float(xs[ix + 1])
			var b0: float = 1.0 - smoothstep(3.4, 4.9, absf(x0))
			var b1: float = 1.0 - smoothstep(3.4, 4.9, absf(x1))
			var c0 := _forest_ground_color(is_mushroom, b0, absf(x0))
			var c1 := _forest_ground_color(is_mushroom, b1, absf(x1))
			_add_colored_quad(
				st_f,
				Vector3(x0, 0.0, 2.0), Vector3(x1, 0.0, 2.0), Vector3(x1, 0.0, -2.0), Vector3(x0, 0.0, -2.0),
				Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP,
				Vector2(x0 * uv_s, (tile_z_off + 2.0) * uv_s),
				Vector2(x1 * uv_s, (tile_z_off + 2.0) * uv_s),
				Vector2(x1 * uv_s, (tile_z_off - 2.0) * uv_s),
				Vector2(x0 * uv_s, (tile_z_off - 2.0) * uv_s),
				c0, c1, c1, c0
			)
	st_f.set_material(ground_mat)
	st_f.commit(floor_mesh)

	# Dark mossy rock shaft dropping down to pitch black.
	var shaft_mesh := ArrayMesh.new()
	var st_s := SurfaceTool.new()
	st_s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segs:
		var a0: float = float(i) * TAU / float(segs)
		var a1: float = float(i + 1) * TAU / float(segs)
		var d0 := Vector2(cos(a0), sin(a0))
		var d1 := Vector2(cos(a1), sin(a1))
		var r0 := d0 * pit_r
		var r1 := d1 * pit_r
		var n0 := Vector3(-d0.x, 0.0, -d0.y)
		var n1 := Vector3(-d1.x, 0.0, -d1.y)
		var c_top := Color(0.28, 0.25, 0.22)
		var c_bot := Color(0.01, 0.01, 0.02)
		_add_colored_quad(
			st_s,
			Vector3(r0.x, 0.0, r0.y), Vector3(r1.x, 0.0, r1.y), Vector3(r1.x, -7.0, r1.y), Vector3(r0.x, -7.0, r0.y),
			n0, n1, n1, n0,
			Vector2(float(i) * 0.5, 0.0), Vector2(float(i + 1) * 0.5, 0.0), Vector2(float(i + 1) * 0.5, 2.5), Vector2(float(i) * 0.5, 2.5),
			c_top, c_top, c_bot, c_bot
		)
	st_s.set_material(rock_mat)
	st_s.commit(shaft_mesh)

	# The shaft opens onto the viewport's black clear color. There is no lower
	# geometry until the next layer is built behind the fade.
	# Removable flush cover over the hole while Yggdrasil is still alive.
	var cover_mesh := ArrayMesh.new()
	var st_cv := SurfaceTool.new()
	st_cv.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cov_col := _forest_ground_color(is_mushroom, 1.0, 0.0)
	for i in segs:
		var a0: float = float(i) * TAU / float(segs)
		var a1: float = float(i + 1) * TAU / float(segs)
		var p0 := Vector2(cos(a0), sin(a0)) * (pit_r + 0.03)
		var p1 := Vector2(cos(a1), sin(a1)) * (pit_r + 0.03)
		st_cv.set_normal(Vector3.UP)
		st_cv.set_color(cov_col)
		st_cv.set_uv(Vector2(0.0, tile_z_off * uv_s))
		st_cv.add_vertex(Vector3(0.0, 0.004, 0.0))
		st_cv.set_color(cov_col)
		st_cv.set_uv(Vector2(p0.x * uv_s, (tile_z_off + p0.y) * uv_s))
		st_cv.add_vertex(Vector3(p0.x, 0.004, p0.y))
		st_cv.set_color(cov_col)
		st_cv.set_uv(Vector2(p1.x * uv_s, (tile_z_off + p1.y) * uv_s))
		st_cv.add_vertex(Vector3(p1.x, 0.004, p1.y))
	st_cv.set_material(ground_mat)
	st_cv.commit(cover_mesh)

	return {"floor": floor_mesh, "shaft": shaft_mesh, "cover": cover_mesh}

func reveal_boss_pit():
	var cover := get_node_or_null("BossPitCover")
	if cover != null:
		cover.queue_free()
	var rim := get_node_or_null("BossPitRim")
	if rim != null:
		rim.show()

func _build_forest_tile(index: int, exits: Dictionary, encounter_kind: String, sub_biome: int, material_cache: Dictionary, trail_data: Dictionary = {}):
	var is_mushroom: bool = sub_biome >= 1
	step_surface = "undergloom" if is_mushroom else "forest"
	var is_boss_room: bool = encounter_kind in ["boss_room_entry", "boss", "boss_room_exit"]
	var open_l: bool = exits.has(-1)
	var open_r: bool = exits.has(1)
	var has_fwd: bool = exits.is_empty() or exits.has(0)
	var trail_tex: Texture2D = mushroom_trail_tex if is_mushroom else forest_trail_tex
	for node_name in ["WallLeft", "WallRight", "ExitLeft", "ExitRight", "EndWall", "Arch", "SconceLeft", "SconceRight", "Deck/Vault", "Deck/Flagstones"]:
		discard(node_name)

	var p_meshes := _get_forest_passage_meshes(is_mushroom)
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
				var p_batches: Dictionary = {}
				var p_xf := Transform3D(Basis(Vector3.UP, PI if side < 0 else 0.0), Vector3(float(side) * 2.0, 0.0, 0.0))
				_append_mesh_to_batch(p_batches, p_meshes["floor"], p_xf, material_cache, 0.0, 0.06, 1.18, 1.18, 0.0, trail_tex)
				_append_mesh_to_batch(p_batches, p_meshes["roof"], p_xf, material_cache, 0.35, 0.03, 1.18, 1.0, 1.0)
				for x_dist in [4.0, 7.6, 11.4]:
					for z_sign in [-1.0, 1.0]:
						var px: float = float(side) * (x_dist + randf_range(-0.55, 0.55))
						var tz: float = z_sign * randf_range(2.85, 3.85)
						_batch_forest_tree(p_batches, is_mushroom, x_dist > 8.0, Vector3(px, -0.06, tz), randf_range(0.84, 1.16), randf_range(0.0, TAU), material_cache)
						var cz: float = z_sign * randf_range(1.70, 2.45)
						_batch_forest_cover(p_batches, is_mushroom, Vector3(px + randf_range(-0.6, 0.6), -0.02, cz), randf_range(0.95, 1.30), randf_range(0.0, TAU), material_cache)
				for x_dist in [5.4, 9.6]:
					for z_sign in [-1.0, 1.0]:
						_batch_forest_shrub(p_batches, is_mushroom, Vector3(float(side) * x_dist, -0.03, z_sign * randf_range(2.05, 2.75)), randf_range(0.85, 1.22), randf_range(0.0, TAU), material_cache)
				_commit_batch_mesh(p_node, p_batches, "MergedStatic")
				var exit_kind: String = str(exits[side])
				if exit_kind == "relic" or exit_kind == "shrine":
					_spawn_brazier_at(Vector3(float(side) * 2.15, 0.0, -1.55), 0.78, material_cache, p_node)

	var main_batches: Dictionary = {}
	var has_pit: bool = (encounter_kind == "boss" and not is_mushroom)
	if has_pit:
		var pit_data := _build_forest_pit_floor_data(index, is_mushroom)
		_append_mesh_to_batch(main_batches, pit_data["floor"], Transform3D.IDENTITY, material_cache, 0.0, 0.06, 1.18, 1.18, 0.0, trail_tex)
		_append_mesh_to_batch(main_batches, pit_data["shaft"], Transform3D.IDENTITY, material_cache, 0.0, 0.04, 1.12, 1.0, 0.0)
		var cover_mi := MeshInstance3D.new()
		cover_mi.name = "BossPitCover"
		cover_mi.mesh = pit_data["cover"]
		cover_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cover_mi)
		PsxMaterial.apply(cover_mi, material_cache, 0.0, 0.0, 0.06, 1.18, 1.18, 0.0, Vector2.ZERO, 0.0, trail_tex)
		var rim_root := Node3D.new()
		rim_root.name = "BossPitRim"
		rim_root.visible = false
		add_child(rim_root)
		var rim_batches: Dictionary = {}
		for ri in 10:
			var ang: float = float(ri) * TAU / 10.0 + randf_range(-0.12, 0.12)
			var rx: float = cos(ang) * randf_range(1.66, 1.92)
			var rz: float = sin(ang) * randf_range(1.66, 1.92)
			var rock_parts: Array = _get_starkcrafts_parts("PSX_Rock", material_cache)
			if not rock_parts.is_empty():
				_append_parts_to_batch(rim_batches, rock_parts, Vector3(rx, -0.06, rz), randf_range(0.52, 0.85), ang + randf_range(-0.5, 0.5))
		_commit_batch_mesh(rim_root, rim_batches, "RimRocks")
	else:
		var floor_mesh := _build_forest_floor_mesh(index, open_l, open_r, has_fwd, is_mushroom, is_boss_room, trail_data)
		_append_mesh_to_batch(main_batches, floor_mesh, Transform3D.IDENTITY, material_cache, 0.0, 0.06, 1.18, 1.18, 0.0, trail_tex)
	_append_mesh_to_batch(main_batches, _get_forest_roof_mesh(open_l, open_r), Transform3D.IDENTITY, material_cache, 0.35, 0.03, 1.18, 1.0, 1.0)

	if is_boss_room:
		for side in [-1, 1]:
			var bx_z: float = 0.6 if encounter_kind == "boss" else 0.0
			_spawn_brazier_at(Vector3(float(side) * 3.1, 0.0, bx_z), 0.96, material_cache, self, main_batches)
			if is_mushroom:
				if not mushroom_giants_far.is_empty():
					_append_parts_to_batch(main_batches, _get_prop_parts(mushroom_giants_far.pick_random(), material_cache, MUSHROOM_PROP_BOOST), Vector3(float(side) * randf_range(5.8, 6.6), -0.18, -0.8), randf_range(2.50, 3.20), randf_range(0.0, TAU))
				else:
					_batch_forest_tree(main_batches, true, true, Vector3(float(side) * randf_range(5.8, 6.6), -0.06, -0.8), randf_range(1.12, 1.15), randf_range(0.0, TAU), material_cache)
				_batch_forest_tree(main_batches, true, true, Vector3(float(side) * randf_range(7.8, 9.6), -0.08, 0.9), randf_range(0.95, 1.24), randf_range(0.0, TAU), material_cache)
				for k in 2:
					var cx: float = float(side) * randf_range(4.3, 7.2)
					var cz: float = randf_range(-1.6, 1.6)
					_batch_forest_cover(main_batches, true, Vector3(cx, -0.02, cz), randf_range(0.95, 1.32), randf_range(0.0, TAU), material_cache)
				_batch_forest_shrub(main_batches, true, Vector3(float(side) * randf_range(5.0, 7.4), -0.03, randf_range(-1.3, 1.3)), randf_range(0.95, 1.28), randf_range(0.0, TAU), material_cache)
			else:
				_batch_forest_tree(main_batches, false, false, Vector3(float(side) * randf_range(5.4, 6.6), -0.08, -0.6), randf_range(1.05, 1.28), randf_range(0.0, TAU), material_cache)
				_batch_forest_tree(main_batches, false, true, Vector3(float(side) * randf_range(7.4, 9.6), -0.08, 0.8), randf_range(1.02, 1.32), randf_range(0.0, TAU), material_cache)
				for k in 2:
					var cx: float = float(side) * randf_range(4.2, 7.2)
					var cz: float = randf_range(-1.6, 1.6)
					_batch_forest_cover(main_batches, false, Vector3(cx, -0.02, cz), randf_range(0.95, 1.32), randf_range(0.0, TAU), material_cache)
				_batch_forest_shrub(main_batches, false, Vector3(float(side) * randf_range(4.8, 7.4), -0.03, randf_range(-1.3, 1.3)), randf_range(0.95, 1.28), randf_range(0.0, TAU), material_cache)
			var skulls := preload("res://art/PSX_Dungeon/PSX_Dungeon/GLB/02_Props/PROP_SkullPile.glb").instantiate() as Node3D
			skulls.position = Vector3(float(side) * 3.9, 0.0, 0.9)
			skulls.rotation.y = randf_range(0.0, TAU)
			skulls.scale = Vector3.ONE * 1.18
			add_child(skulls)
			PsxMaterial.apply(skulls, material_cache, 0.0, 0.0, 0.08, 1.38, 1.40, 0.30)
		if encounter_kind == "boss_room_exit":
			var de := _get_forest_deadend_meshes(is_mushroom)
			_append_mesh_to_batch(main_batches, de["floor"], Transform3D.IDENTITY, material_cache, 0.0, 0.06, 1.18, 1.18, 0.0, trail_tex)
			_append_mesh_to_batch(main_batches, de["rock"], Transform3D.IDENTITY, material_cache, 0.35, 0.03, 1.18, 1.0, 1.0)
			for sx in [-5.2, -2.6, 0.0, 2.6, 5.2]:
				_batch_forest_tree(main_batches, is_mushroom, absf(sx) > 2.5, Vector3(sx, -0.08, randf_range(-5.8, -2.4)), randf_range(0.98, 1.30), randf_range(0.0, TAU), material_cache)
			for sx in [-6.8, -3.4, 0.0, 3.4, 6.8]:
				_batch_forest_tree(main_batches, is_mushroom, true, Vector3(sx, -0.08, randf_range(-9.5, -5.8)), randf_range(1.06, 1.36), randf_range(0.0, TAU), material_cache)
		_commit_batch_mesh(self, main_batches, "MergedStatic")
		return

	# Dense flat-ground woodland batched directly into one mesh per tile (zero prop node overhead).
	for side in [-1, 1]:
		if exits.has(side):
			continue
		var s_f: float = float(side)
		var near_n: int = 2 if (randf() < 0.65 or (index + side) % 2 == 0) else 1
		for zi in near_n:
			var tz: float = randf_range(-1.55, -0.25) if zi == 0 else randf_range(0.25, 1.55)
			var cx: float = _trail_x_at_z(tz, trail_data)
			var nx: float = cx + s_f * randf_range(2.75, 4.35)
			if absf(nx) <= 11.6:
				_batch_forest_tree(main_batches, is_mushroom, false, Vector3(nx, -0.08, tz), randf_range(0.84, 1.14), randf_range(0.0, TAU), material_cache)
		var mid_n: int = 2 if randf() < 0.35 else 1
		for zi in mid_n:
			var tz: float = randf_range(-1.55, 0.0) if zi == 0 else randf_range(0.0, 1.55)
			var cx: float = _trail_x_at_z(tz, trail_data)
			var mx: float = cx + s_f * randf_range(4.8, 7.6)
			if absf(mx) <= 11.4:
				_batch_forest_tree(main_batches, is_mushroom, true, Vector3(mx, -0.08, tz), randf_range(0.95, 1.30), randf_range(0.0, TAU), material_cache)
		var bx: float = s_f * randf_range(7.8, 12.2)
		var bz: float = randf_range(-1.5, 1.5)
		var bcx: float = _trail_x_at_z(bz, trail_data)
		if absf(bx - bcx) >= 4.2:
			_batch_forest_tree(main_batches, is_mushroom, true, Vector3(bx, -0.08, bz), randf_range(1.02, 1.34), randf_range(0.0, TAU), material_cache)
		for ci in 3:
			var uz: float = randf_range(-1.75, 1.75)
			var ucx: float = _trail_x_at_z(uz, trail_data)
			var ux: float = ucx + s_f * randf_range(1.55, 2.75)
			if absf(ux) <= 11.8:
				var cover_sc: float = randf_range(0.65, 1.55) if is_mushroom else randf_range(0.88, 1.28)
				_batch_forest_cover(main_batches, is_mushroom, Vector3(ux, -0.02, uz), cover_sc, randf_range(0.0, TAU), material_cache)
		for si in 2:
			var sz: float = randf_range(-1.65, 1.65)
			var scx: float = _trail_x_at_z(sz, trail_data)
			var sx: float = scx + s_f * randf_range(2.2, 4.8)
			if absf(sx) <= 11.6:
				_batch_forest_shrub(main_batches, is_mushroom, Vector3(sx, -0.03, sz), randf_range(0.82, 1.22), randf_range(0.0, TAU), material_cache)

	if not exits.is_empty() and not exits.has(0):
		var de := _get_forest_deadend_meshes(is_mushroom)
		_append_mesh_to_batch(main_batches, de["floor"], Transform3D.IDENTITY, material_cache, 0.0, 0.06, 1.18, 1.18, 0.0, trail_tex)
		_append_mesh_to_batch(main_batches, de["rock"], Transform3D.IDENTITY, material_cache, 0.35, 0.03, 1.18, 1.0, 1.0)
		var stop_xs: Array[float] = [-4.8, -2.4, 0.0, 2.4, 4.8]
		for sx in stop_xs:
			var sz: float = randf_range(-6.8, -2.8)
			_batch_forest_tree(main_batches, is_mushroom, absf(sx) > 2.5, Vector3(sx, -0.08, sz), randf_range(0.95, 1.28), randf_range(0.0, TAU), material_cache)
		var back_xs: Array[float] = [-6.4, -3.2, 0.0, 3.2, 6.4]
		for sx in back_xs:
			var sz: float = randf_range(-10.5, -6.5)
			_batch_forest_tree(main_batches, is_mushroom, true, Vector3(sx, -0.08, sz), randf_range(1.05, 1.38), randf_range(0.0, TAU), material_cache)
		for k in 6:
			var bx_d: float = randf_range(-4.5, 4.5)
			var bz_d: float = randf_range(-5.5, -2.2)
			if k < 3:
				_batch_forest_shrub(main_batches, is_mushroom, Vector3(bx_d, -0.03, bz_d), randf_range(0.90, 1.28), randf_range(0.0, TAU), material_cache)
			else:
				_batch_forest_cover(main_batches, is_mushroom, Vector3(bx_d, -0.02, bz_d), randf_range(0.95, 1.35), randf_range(0.0, TAU), material_cache)

	_commit_batch_mesh(self, main_batches, "MergedStatic")

	if exits.is_empty() and index % 3 == 0:
		var l_side: float = 1.0 if index % 6 == 0 else -1.0
		var lx: float = clampf(_trail_x_at_z(0.0, trail_data) + l_side * 2.05, -10.5, 10.5)
		if is_mushroom:
			var glow_shroom := _spawn_forest_prop(mushroom_giants_near[0] if not mushroom_giants_near.is_empty() else null, Vector3(lx, -0.06, 0.0), 1.22, randf_range(0.0, TAU), material_cache, null, 1.50)
			if glow_shroom != null:
				var ml := Marker3D.new()
				ml.position = Vector3(0.0, 1.65, 0.0)
				ml.add_to_group("torch_sources")
				glow_shroom.add_child(ml)
		else:
			_spawn_brazier_at(Vector3(lx, 0.0, 0.0), 0.80, material_cache)

	if encounter_kind == "boss_leadup" and index % 2 == 0:
		for side in [-1, 1]:
			var bx: float = _trail_x_at_z(0.0, trail_data) + float(side) * 2.15
			_spawn_brazier_at(Vector3(bx, 0.0, 0.0), 0.88, material_cache)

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
		var steps := GAOL_STEPS_PER_SECTION
		var half_w := 1.74
		var step_d := 4.0 / float(steps)
		var step_h := drop / float(steps)

		var st_tread := SurfaceTool.new()
		st_tread.begin(Mesh.PRIMITIVE_TRIANGLES)
		# From above, the riser is hidden. Shade its foot on the next tread.
		var shadow := Color(0.25, 0.25, 0.25)
		for i in steps:
			var z0 := 2.0 - float(i) * step_d
			var z1 := 2.0 - float(i + 1) * step_d
			var y_bot := -float(i + 1) * step_h
			var va := float(i) / float(steps)
			var vb := float(i + 1) / float(steps)
			var seam_z := lerpf(z0, z1, 0.28)
			var seam_v := lerpf(va, vb, 0.28)
			_add_colored_quad(
				st_tread,
				Vector3(-half_w, y_bot, z0), Vector3(half_w, y_bot, z0),
				Vector3(half_w, y_bot, seam_z), Vector3(-half_w, y_bot, seam_z),
				Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP,
				Vector2(0.0, va), Vector2(1.0, va),
				Vector2(1.0, seam_v), Vector2(0.0, seam_v),
				shadow, shadow, Color.WHITE, Color.WHITE
			)
			_add_quad(
				st_tread,
				Vector3(-half_w, y_bot, seam_z),
				Vector3(half_w, y_bot, seam_z),
				Vector3(half_w, y_bot, z1),
				Vector3(-half_w, y_bot, z1),
				Vector3.UP,
				Vector2(0.0, seam_v),
				Vector2(1.0, seam_v),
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
	step_surface = "wet" if (scene == sewer_tjunction_scene or scene == sewer_corner_scene) else "stone"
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
	step_surface = "stone"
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
	if not encounter_floor and not active_floor_props.is_empty() and randf() < floor_prop_chance:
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
