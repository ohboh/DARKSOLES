extends Node3D
signal geometry_changed
const ENEMY_PATHS := {
	"skeleton": "res://game/enemies/skeleton.tscn",
	"bloody_bone": "res://game/enemies/bloody_bone.tscn",
	"slime": "res://game/enemies/slime.tscn",
	"wraith": "res://game/enemies/wraith.tscn",
	"bandit": "res://game/enemies/bandit.tscn",
	"spider": "res://game/enemies/spider.tscn",
	"undead": "res://game/enemies/undead.tscn",
	"sewer_roach": "res://game/enemies/sewer_roach.tscn",
	"sump_ghoul": "res://game/enemies/sump_ghoul.tscn",
	"lizardman": "res://game/enemies/lizardman.tscn",
	"sump_crawler": "res://game/enemies/sump_crawler.tscn",
	"foaming_mold": "res://game/enemies/foaming_mold.tscn",
	"atlantis": "res://game/enemies/atlantis.tscn",
	"mire_toad": "res://game/enemies/mire_toad.tscn",
	"sewer_crab": "res://game/enemies/sewer_crab.tscn",
	"shrieker": "res://game/enemies/shrieker.tscn",
	"jewel_beast": "res://game/enemies/jewel_beast.tscn",
	"sump_crocodile": "res://game/enemies/sump_crocodile.tscn",
	"hect_eye": "res://game/enemies/hect_eye.tscn",
	"foot_stealer": "res://game/enemies/foot_stealer.tscn",
	"hippopotamus": "res://game/enemies/hippopotamus.tscn",
	"abyss_worm_green": "res://game/enemies/abyss_worm_green.tscn",
	"basilisk": "res://game/enemies/basilisk.tscn",
	"black_goat": "res://game/enemies/black_goat.tscn",
	"blue_flicker_green": "res://game/enemies/blue_flicker_green.tscn",
	"chimera": "res://game/enemies/chimera.tscn",
	"constrictor": "res://game/enemies/constrictor.tscn",
	"treant": "res://game/enemies/treant.tscn",
	"giant_hornet": "res://game/enemies/giant_hornet.tscn",
	"hydra": "res://game/enemies/hydra.tscn",
	"mandragora": "res://game/enemies/mandragora.tscn",
	"fungi": "res://game/enemies/fungi.tscn",
	"abyss_worm_purple": "res://game/enemies/abyss_worm_purple.tscn",
	"blue_flicker": "res://game/enemies/blue_flicker.tscn",
	"blue_salamander": "res://game/enemies/blue_salamander.tscn",
	"doom_egg": "res://game/enemies/doom_egg.tscn",
	"gas_cloud": "res://game/enemies/gas_cloud.tscn",
	"spore_roper": "res://game/enemies/spore_roper.tscn",
	"poison_giant": "res://game/enemies/poison_giant.tscn",
}
const MERCHANT_PATHS: Array[String] = [
	"res://game/encounters/prophet_merchant.tscn",
	"res://game/encounters/sump_merchant.tscn",
	"res://game/encounters/forest_merchant.tscn",
	"res://game/encounters/undergloom_merchant.tscn",
]
const BOSS_PATHS: Array[String] = [
	"res://game/enemies/bone_golem.tscn",
	"res://game/enemies/plague_mass.tscn",
	"res://game/enemies/yggdrasil.tscn",
	"res://game/enemies/fate_spinner.tscn",
]
@export_group("Pickups")
@export var treasure_scene: PackedScene = preload("res://game/encounters/treasure_chest.tscn")
@export var shrine_scene: PackedScene = preload("res://game/encounters/shrine.tscn")
@export_group("Merchants")
@export var merchant_tile_range := Vector2i(91, 97)
@export_range(40, 300) var layer_tile_span := 220
@export_range(80, 450) var forest_tile_span := 310
@export_group("Bosses")
@export var boss_tile_range := Vector2i(216, 222)
@export_range(2, 10) var boss_leadup_tiles := 5
@export_group("Enemy Spawn Weights")
## Relative encounter weights. Zero disables an enemy.
@export_range(0,100,1) var skeleton_weight := 25
@export_range(0,100,1) var slime_weight := 7
@export_range(0,100,1) var wraith_weight := 20
@export_range(0,100,1) var bandit_weight := 15
@export_range(0,100,1) var spider_weight := 13
@export_range(0,100,1) var undead_weight := 10
@export_range(0,100,1) var sewer_roach_weight := 22
@export_range(0,100,1) var sump_ghoul_weight := 20
@export_range(0,100,1) var lizardman_weight := 18
@export_range(0,100,1) var sump_crawler_weight := 16
@export_range(0,100,1) var foaming_mold_weight := 12
@export_range(0,100,1) var mire_toad_weight := 16
@export_range(0,100,1) var sewer_crab_weight := 18
@export_range(0,100,1) var shrieker_weight := 15
@export_range(0.0, 0.25, 0.002) var jewel_beast_chance := 0.018
@export_range(0, 5) var max_jewel_beasts_per_run := 2
@export_range(0,100,1) var sump_crocodile_weight := 16
@export_range(0,100,1) var hect_eye_weight := 16
@export_range(0,100,1) var foot_stealer_weight := 16
@export_range(0,100,1) var hippopotamus_weight := 12
@export_range(0,100,1) var abyss_worm_green_weight := 18
@export_range(0,100,1) var basilisk_weight := 16
@export_range(0,100,1) var black_goat_weight := 16
@export_range(0,100,1) var blue_flicker_green_weight := 16
@export_range(0,100,1) var chimera_weight := 14
@export_range(0,100,1) var constrictor_weight := 18
@export_range(0,100,1) var treant_weight := 6
@export_range(0,100,1) var giant_hornet_weight := 16
@export_range(0,100,1) var hydra_weight := 10
@export_range(0,100,1) var mandragora_weight := 32
@export_range(0,100,1) var fungi_weight := 34
@export_range(0,100,1) var abyss_worm_purple_weight := 16
@export_range(0,100,1) var blue_flicker_weight := 15
@export_range(0,100,1) var blue_salamander_weight := 15
@export_range(0,100,1) var doom_egg_weight := 14
@export_range(0,100,1) var gas_cloud_weight := 14
@export_range(0,100,1) var spore_roper_weight := 16
@export_range(0,100,1) var poison_giant_weight := 12
@export_group("Dungeon")
@export var corridor_scene: PackedScene = preload("res://game/world/corridor.tscn")
@export_range(0,1,.01) var roaming_enemy_chance := .17
@export_range(4,40) var first_junction := 9
@export_range(5,40) var lookahead := 7
@export var junction_spacing := Vector2i(8,12)
@export_range(0.0, 1.0, 0.05) var junction_chest_chance := 0.36
@export_range(0.0, 1.0, 0.05) var single_exit_chest_chance := 0.12
@export_range(0.0, 1.0, 0.05) var junction_shrine_chance := 0.45
@export_range(0.0, 1.0, 0.05) var single_exit_shrine_chance := 0.16
@export_range(0.0, 1.0, 0.05) var junction_empty_chance := 0.45
@export_range(0.0, 1.0, 0.05) var single_exit_empty_chance := 0.18
@export_group("Transitions")
@export var transition_spacing := Vector2i(6,11)
@export_range(.45,1.5,.05) var stair_drop := 1.05
var initial_transition := 5
## Number of consecutive three-metre sections in one descending staircase.
@export_range(2,8) var stair_sections := 3
## Longer descending staircase placed after a boss room to enter the next layer.
@export_range(4,12) var layer_transition_stairs := 7
@export_range(12,100) var minimum_stair_spacing := 27
@export_range(0,1,.01) var stairs_behind_door_chance := .28
@export_range(0,1,.01) var standalone_stairs_chance := .08
var travelers
var tiles={}
var tail=0
var next_j=9
var last_foe=-9
var next_merchant_tile=94
var next_boss_tile=219
var boss_exit_tile=-1
var safe_until_tile=-1
var gen_layer: int = 0
var layer_start_tile: int = 0
var force_mushroom_half: bool = false
var pending_layer_stairs: int = 0
var pending_layer_stairs_total: int = 7
var pending_river_tiles: int = 0
var pending_river_total: int = 4
var transition_from_layer: int = 0
var pending_layer_arrival: int = -1
var plan=[]
var psx_material_cache: Dictionary = {}
var _scene_cache: Dictionary = {}
var _cached_layer: int = -1
var _hall_pool: Array[Node3D] = []
var _hall_pool_layer: int = -1
const HALL_POOL_MAX := 8
const HALL_POOL_WARM_TARGET := 6
var jewel_beasts_spawned: int = 0
var _last_jewel_beast_tile: int = -999

func _load_scene(path: String) -> PackedScene:
	if path.is_empty():
		return null
	var cached = _scene_cache.get(path)
	if cached != null:
		return cached as PackedScene
	var loaded := ResourceLoader.load(path) as PackedScene
	if loaded != null:
		_scene_cache[path] = loaded
	return loaded

func _layer_enemy_keys(layer_idx: int) -> Array[String]:
	if layer_idx >= 3:
		return ["fungi", "abyss_worm_purple", "blue_flicker", "blue_salamander", "doom_egg", "gas_cloud", "spore_roper", "poison_giant", "jewel_beast"]
	if layer_idx == 2:
		return ["mandragora", "abyss_worm_green", "basilisk", "black_goat", "blue_flicker_green", "chimera", "constrictor", "treant", "giant_hornet", "hydra", "jewel_beast"]
	if layer_idx >= 1:
		return ["sewer_roach", "sump_ghoul", "lizardman", "sump_crawler", "foaming_mold", "atlantis", "mire_toad", "sewer_crab", "shrieker", "jewel_beast", "sump_crocodile", "hect_eye", "foot_stealer", "hippopotamus"]
	return ["skeleton", "bloody_bone", "slime", "wraith", "bandit", "spider", "undead", "jewel_beast"]

func _clear_hall_pool() -> void:
	for node in _hall_pool:
		if is_instance_valid(node):
			node.queue_free()
	_hall_pool.clear()
	_hall_pool_layer = -1

func warm_hall_pool_step(layer_idx: int) -> bool:
	if layer_idx != _hall_pool_layer:
		_clear_hall_pool()
		_hall_pool_layer = layer_idx
	if _hall_pool.size() >= HALL_POOL_WARM_TARGET:
		return false
	var node := corridor_scene.instantiate() as Node3D
	var sample_idx: int = randi_range(3, 999)
	var sub_b: int = 1 if layer_idx >= 3 else 0
	# Reserve two of the six warm Gaol halls for enemies.
	var kind := "foe" if layer_idx == 0 and _hall_pool.size() % 3 == 0 else ""
	node.configure(sample_idx, {}, "hall", stair_drop, psx_material_cache, kind, layer_idx, false, sub_b, false, {})
	node.visible = false
	_hall_pool.append(node)
	return true

func _take_hall(layer_idx: int, encounter: bool) -> Node3D:
	if layer_idx != _hall_pool_layer or _hall_pool.is_empty():
		return null
	var start := randi_range(0, _hall_pool.size() - 1)
	for offset in _hall_pool.size():
		var i := (start + offset) % _hall_pool.size()
		if layer_idx != 0 or _hall_pool[i].encounter_floor == encounter:
			return _hall_pool.pop_at(i)
	return null

func retire_tile(k: int) -> void:
	if not tiles.has(k):
		return
	var t = tiles[k]
	tiles.erase(k)
	var node = t.get("node")
	if not is_instance_valid(node):
		return
	if bool(t.get("poolable", false)) and int(t.get("layer", -1)) == gen_layer and _hall_pool.size() < HALL_POOL_MAX:
		var enc = t.get("obj")
		if enc != null and is_instance_valid(enc):
			if enc.get_parent() == node:
				node.remove_child(enc)
			enc.queue_free()
		t.obj = null
		var kept_markers: Array[Marker3D] = []
		for m in node.light_markers:
			if is_instance_valid(m) and node.is_ancestor_of(m):
				kept_markers.append(m)
		node.light_markers = kept_markers
		if node.get_parent() == self:
			remove_child(node)
		node.visible = false
		if _hall_pool_layer != gen_layer:
			_clear_hall_pool()
			_hall_pool_layer = gen_layer
		_hall_pool.append(node)
	else:
		node.queue_free()

func _warm_layer(layer_idx: int) -> void:
	if layer_idx != _hall_pool_layer:
		_clear_hall_pool()
		_hall_pool_layer = layer_idx
	if layer_idx == _cached_layer:
		return
	_scene_cache.clear()
	_cached_layer = layer_idx
	if not BOSS_PATHS.is_empty():
		_load_scene(BOSS_PATHS[layer_idx % BOSS_PATHS.size()])
	if not MERCHANT_PATHS.is_empty():
		_load_scene(MERCHANT_PATHS[layer_idx % MERCHANT_PATHS.size()])
	for key in _layer_enemy_keys(layer_idx):
		if ENEMY_PATHS.has(key):
			_load_scene(str(ENEMY_PATHS[key]))
var _trail_phase: float = 0.0
var _trail_mode_straight: bool = false
var _trail_mode_until: int = -1

func _roll_trail_stretch(from_tile: int) -> void:
	_trail_mode_straight = randf() < 0.45
	_trail_mode_until = from_tile + (randi_range(6, 12) if _trail_mode_straight else randi_range(7, 14))

func _trail_curve_pos(s: float) -> float:
	return clampf(1.05 * sin(s * 0.28 + _trail_phase) + 0.35 * cos(s * 0.52 + _trail_phase * 1.6), -1.25, 1.25)

func _trail_curve_vel(s: float) -> float:
	return clampf(1.05 * 0.28 * cos(s * 0.28 + _trail_phase) - 0.35 * 0.52 * sin(s * 0.52 + _trail_phase * 1.6), -0.55, 0.55)

func _eval_hermite(u: float, x0: float, x1: float, m0: float, m1: float) -> float:
	var u2: float = u * u
	var u3: float = u2 * u
	return (2.0 * u3 - 3.0 * u2 + 1.0) * x0 + (u3 - 2.0 * u2 + u) * m0 + (-2.0 * u3 + 3.0 * u2) * x1 + (u3 - u2) * m1

func _eval_hermite_deriv(u: float, x0: float, x1: float, m0: float, m1: float) -> float:
	var u2: float = u * u
	return (6.0 * u2 - 6.0 * u) * x0 + (3.0 * u2 - 4.0 * u + 1.0) * m0 + (-6.0 * u2 + 6.0 * u) * x1 + (3.0 * u2 - 2.0 * u) * m1

func walking_offset_x(distance: float) -> float:
	var index: int = floori(distance)
	var tile = tiles.get(index)
	if tile == null or int(tile.get("layer", 0)) < 2:
		return 0.0
	var u: float = clampf(distance - float(index), 0.0, 1.0)
	return _eval_hermite(u, float(tile.get("trail_in_x", 0.0)), float(tile.get("trail_out_x", 0.0)), float(tile.get("trail_in_slope", 0.0)), float(tile.get("trail_out_slope", 0.0)))

func walking_path_yaw(distance: float) -> float:
	var index: int = floori(distance)
	var tile = tiles.get(index)
	if tile == null or int(tile.get("layer", 0)) < 2:
		return 0.0
	var u: float = clampf(distance - float(index), 0.0, 1.0)
	var dx_du: float = _eval_hermite_deriv(u, float(tile.get("trail_in_x", 0.0)), float(tile.get("trail_out_x", 0.0)), float(tile.get("trail_in_slope", 0.0)), float(tile.get("trail_out_slope", 0.0)))
	return -atan2(dx_du, 4.0)

func layer_span(_layer_idx: int) -> int:
	return layer_tile_span

func is_mushroom_tile(_tile_idx: int, layer_idx: int) -> bool:
	return layer_idx >= 3

func _exit_tree():
	# Pooled tiles are detached and won't be freed with the dungeon at shutdown.
	for node in _hall_pool:
		if is_instance_valid(node):
			node.free()
	_hall_pool.clear()
	psx_material_cache.clear()
	_scene_cache.clear()
	preload("res://game/world/corridor.gd").clear_static_caches()

func reset():
	for tile in tiles.values(): tile.node.queue_free()
	tiles.clear()
	_clear_hall_pool()
	tail=0
	last_foe=-9
	next_j=maxi(first_junction, 9)
	initial_transition=randi_range(7, 10)
	next_merchant_tile=randi_range(merchant_tile_range.x, merchant_tile_range.y)
	next_boss_tile=randi_range(boss_tile_range.x, boss_tile_range.y)
	boss_exit_tile=-1
	safe_until_tile=6
	gen_layer=0
	layer_start_tile=0
	force_mushroom_half=false
	pending_layer_stairs=0
	pending_layer_stairs_total=layer_transition_stairs
	pending_river_tiles=0
	pending_river_total=4
	transition_from_layer=0
	pending_layer_arrival=-1
	plan=[]
	jewel_beasts_spawned = 0
	_last_jewel_beast_tile = -999
	_trail_phase = randf_range(0.0, TAU)
	_roll_trail_stretch(0)
	_warm_layer(0)

func enter_layer_after_pit(target_layer: int):
	reset_to_layer(target_layer, "start", true)
	_last_jewel_beast_tile = -999

func reset_to_layer(layer_idx: int, mode: String = "start", preserve_run_counters: bool = false):
	if travelers:
		travelers.reset_distance()
	for tile in tiles.values(): tile.node.queue_free()
	tiles.clear()
	_clear_hall_pool()
	tail = 0
	last_foe = -9
	boss_exit_tile = -1
	if not preserve_run_counters:
		jewel_beasts_spawned = 0
		_last_jewel_beast_tile = -999
	gen_layer = 3 if mode == "mushroom" else maxi(0, layer_idx)
	layer_start_tile = 0
	force_mushroom_half = false
	pending_layer_stairs = 0
	pending_layer_stairs_total = layer_transition_stairs
	pending_river_tiles = 0
	pending_river_total = 4
	transition_from_layer = maxi(0, gen_layer - 1)
	pending_layer_arrival = -1
	plan = []
	_trail_phase = randf_range(0.0, TAU)
	_roll_trail_stretch(0)
	_warm_layer(gen_layer)
	var span: int = layer_span(gen_layer)
	var merch_center: int = int(span * 0.43)
	match mode:
		"boss":
			next_j = 999
			initial_transition = 999
			next_merchant_tile = 999
			safe_until_tile = 2
			next_boss_tile = 2 + boss_leadup_tiles + 1
		"merchant":
			next_j = 18
			initial_transition = 14
			safe_until_tile = 8
			next_merchant_tile = 5
			next_boss_tile = randi_range(span - 4, span + 4)
		_:
			next_j = maxi(first_junction, 9)
			initial_transition = randi_range(7, 10)
			safe_until_tile = 6
			if gen_layer == 2:
				pending_river_tiles = 3
				pending_river_total = 3
				pending_layer_stairs_total = 0
				pending_layer_arrival = 2
				transition_from_layer = 1
				safe_until_tile = 8
				next_j = 11
			next_merchant_tile = randi_range(merch_center - 4, merch_center + 4)
			next_boss_tile = randi_range(span - 4, span + 4)

func branch(junction:int,kind:String,outgoing:Dictionary):
	var lost_merchant := -1
	var lost_boss := -1
	var lost_transition := false
	for index in tiles.keys():
		if index>junction:
			if tiles[index].kind == "merchant" and not tiles[index].dead and lost_merchant < 0:
				lost_merchant = index
			if tiles[index].get("is_boss", false) and not tiles[index].dead and lost_boss < 0:
				lost_boss = index
			if tiles[index].get("layer_transition", false) or int(tiles[index].get("layer_arrival", -1)) >= 0:
				lost_transition = true
			outgoing[index]=tiles[index]
			tiles.erase(index)
	if tiles.has(junction):
		gen_layer = int(tiles[junction].get("layer", gen_layer))
	if lost_transition:
		pending_layer_stairs = 0
		pending_river_tiles = 0
		pending_layer_arrival = -1
	if lost_merchant >= 0:
		next_merchant_tile = lost_merchant
	if lost_boss >= 0:
		next_boss_tile = lost_boss
		boss_exit_tile = -1
	safe_until_tile = -1
	plan=reward(kind)
	tail=junction+1
	last_foe=-9
	_roll_trail_stretch(junction + 1)

func reward(kind):
	if kind == "empty" or str(kind).is_empty():
		return ["", "", ""]
	return ["","","foe"] if kind=="foe" else ["",kind]
func pick_enemy(layer_idx: int = 0, _sub_biome: int = 0, tile_index: int = -999) -> PackedScene:
	if jewel_beast_chance > 0.0 and jewel_beasts_spawned < max_jewel_beasts_per_run and (tile_index < 0 or tile_index - _last_jewel_beast_tile >= 30) and ENEMY_PATHS.has("jewel_beast") and randf() < jewel_beast_chance:
		jewel_beasts_spawned += 1
		if tile_index >= 0:
			_last_jewel_beast_tile = tile_index
		return _load_scene(str(ENEMY_PATHS["jewel_beast"]))
	var keys: Array
	var weights: PackedFloat32Array
	if layer_idx >= 3:
		keys = ["fungi", "abyss_worm_purple", "blue_flicker", "blue_salamander", "doom_egg", "gas_cloud", "spore_roper", "poison_giant"]
		weights = PackedFloat32Array([fungi_weight, abyss_worm_purple_weight, blue_flicker_weight, blue_salamander_weight, doom_egg_weight, gas_cloud_weight, spore_roper_weight, poison_giant_weight])
	elif layer_idx == 2:
		keys = ["mandragora", "abyss_worm_green", "basilisk", "black_goat", "blue_flicker_green", "chimera", "constrictor", "treant", "giant_hornet", "hydra"]
		weights = PackedFloat32Array([mandragora_weight, abyss_worm_green_weight, basilisk_weight, black_goat_weight, blue_flicker_green_weight, chimera_weight, constrictor_weight, treant_weight, giant_hornet_weight, hydra_weight])
	elif layer_idx >= 1:
		keys = ["sewer_roach", "sump_ghoul", "lizardman", "sump_crawler", "foaming_mold", "mire_toad", "sewer_crab", "shrieker", "sump_crocodile", "hect_eye", "foot_stealer", "hippopotamus"]
		weights = PackedFloat32Array([sewer_roach_weight, sump_ghoul_weight, lizardman_weight, sump_crawler_weight, foaming_mold_weight, mire_toad_weight, sewer_crab_weight, shrieker_weight, sump_crocodile_weight, hect_eye_weight, foot_stealer_weight, hippopotamus_weight])
	else:
		keys = ["skeleton", "slime", "wraith", "bandit", "spider", "undead"]
		weights = PackedFloat32Array([skeleton_weight, slime_weight, wraith_weight, bandit_weight, spider_weight, undead_weight])
	var total := 0.0
	for i in keys.size():
		if not ENEMY_PATHS.has(str(keys[i])):
			weights[i] = 0.0
		total += weights[i]
	if total <= 0.0:
		return null
	var roll := randf() * total
	for i in keys.size():
		if weights[i] > 0:
			if roll <= weights[i]:
				return _load_scene(str(ENEMY_PATHS[str(keys[i])]))
			roll -= weights[i]
	return null

const MIN_HALLS_AFTER_DOOR := 3

func _has_recent_door(tile_index: int) -> bool:
	for back in range(1, MIN_HALLS_AFTER_DOOR + 1):
		var prev_t = tiles.get(tile_index - back)
		if prev_t and prev_t.terrain == "door":
			return true
	return false

func pick_merchant(layer_idx: int) -> PackedScene:
	if MERCHANT_PATHS.is_empty():
		return null
	return _load_scene(MERCHANT_PATHS[layer_idx % MERCHANT_PATHS.size()])

func pick_boss(layer_idx: int) -> PackedScene:
	if BOSS_PATHS.is_empty():
		return null
	return _load_scene(BOSS_PATHS[layer_idx % BOSS_PATHS.size()])

func pick_chest_ambush(layer_idx: int = 0, _sub_biome: int = 0) -> PackedScene:
	if layer_idx >= 3:
		return _load_scene(str(ENEMY_PATHS["spore_roper"]))
	if layer_idx == 2:
		return _load_scene(str(ENEMY_PATHS["constrictor"]))
	if layer_idx >= 1:
		return _load_scene(str(ENEMY_PATHS["atlantis"]))
	return _load_scene(str(ENEMY_PATHS["bloody_bone"]))

func _can_spawn_merchant(tile_index: int) -> bool:
	if MERCHANT_PATHS.is_empty() or tile_index < next_merchant_tile:
		return false
	if not BOSS_PATHS.is_empty() and tile_index >= next_boss_tile - boss_leadup_tiles - 3 and tile_index <= next_boss_tile + 2:
		return false
	for back in range(1, 4):
		var prev_t = tiles.get(tile_index - back)
		if prev_t == null or prev_t.terrain != "hall" or prev_t.kind == "foe":
			return false
	return true

func generate(p:float,heading:float,position_at:Callable,max_tiles:int=1):
	var built := 0
	while tail<=p+lookahead and built < max_tiles:
		if tiles.has(tail-1):
			var prev=tiles[tail-1]
			if not prev.done and prev.paths.size() and not prev.paths.has(0): break
		var n=tail
		tail+=1
		built+=1
		geometry_changed.emit()
		var tile_pos: Vector3 = position_at.call(n + .5)
		var previous=tiles.get(n-1,{})
		if not previous.is_empty():
			tile_pos.y=previous.exit_height
		var due=previous.get("next_transition",initial_transition)
		var remaining:int=previous.get("stairs_remaining",0)
		var stair_due:int=previous.get("stair_due",12)
		var t={"terrain":"hall","exit_height":tile_pos.y,"next_transition":due,"stairs_remaining":0,"stair_due":stair_due,"node":null,"paths":{},"done":false,"kind":"","dead":false,"poolable":false,"boss_leadup":false,"boss_leadup_step":-1,"is_boss":false,"boss_room":"","layer":gen_layer,"sub_biome":1 if is_mushroom_tile(n, gen_layer) else 0,"layer_arrival":-1,"layer_transition":false,"transition_from":transition_from_layer,"transition_to":gen_layer,"transition_progress":0.0,"trail_in_x":0.0,"trail_out_x":0.0,"trail_in_slope":0.0,"trail_out_slope":0.0,"trail_mid_x":0.0}
		tiles[n]=t
		var is_boss_exit: bool = n == boss_exit_tile
		var boss_leadup_start: int = next_boss_tile - 1 - boss_leadup_tiles
		var boss_zone: bool = not BOSS_PATHS.is_empty() and n >= boss_leadup_start and n <= next_boss_tile
		var pre_boss_zone: bool = is_boss_exit or pending_layer_stairs > 0 or pending_river_tiles > 0 or pending_layer_arrival >= 0 or (not BOSS_PATHS.is_empty() and n >= boss_leadup_start - 4 and n <= next_boss_tile + 3)
		var visitor := ""
		if travelers and not pre_boss_zone and remaining <= 0 and plan.is_empty() and previous.get("terrain","") == "hall" and previous.get("kind","") == "" and previous.get("paths",{}).is_empty():
			visitor = travelers.schedule(self,n)
		if pending_layer_stairs > 0:
			plan.clear()
			var step_idx: int = pending_layer_stairs_total - pending_layer_stairs
			t.terrain = "stairs"
			t.layer_transition = true
			t.transition_from = gen_layer
			t.transition_to = pending_layer_arrival
			var full_transition_length: int = pending_layer_stairs_total + (pending_river_total if pending_river_tiles > 0 else 0)
			t.transition_progress = float(step_idx + 1) / float(maxi(1, full_transition_length))
			# Keep every tread in the departing layer's material until the landing.
			t.layer = gen_layer
			t.sub_biome = 0
			pending_layer_stairs -= 1
			if pending_layer_stairs <= 0 and pending_river_tiles <= 0:
				gen_layer = pending_layer_arrival
				_warm_layer(gen_layer)
			safe_until_tile = maxi(safe_until_tile, n + 4)
			last_foe = maxi(last_foe, n + 4)
			next_j = maxi(next_j, n + 4)
			t.next_transition = maxi(due, n + 6)
		elif pending_river_tiles > 0:
			plan.clear()
			var r_idx: int = pending_river_total - pending_river_tiles
			t.terrain = "river_mouth" if r_idx == 0 else "river_bridge"
			t.layer_transition = true
			t.transition_from = transition_from_layer
			t.transition_to = pending_layer_arrival
			var full_transition_length: int = pending_layer_stairs_total + pending_river_total
			t.transition_progress = float(pending_layer_stairs_total + r_idx + 1) / float(maxi(1, full_transition_length))
			t.layer = pending_layer_arrival
			t.sub_biome = 0
			pending_river_tiles -= 1
			if pending_river_tiles <= 0:
				t.river_end = true
				gen_layer = pending_layer_arrival
				_warm_layer(gen_layer)
			safe_until_tile = maxi(safe_until_tile, n + 5)
			last_foe = maxi(last_foe, n + 5)
			next_j = maxi(next_j, n + 5)
			t.next_transition = maxi(due, n + 7)
		elif pending_layer_arrival >= 0:
			plan.clear()
			t.layer = gen_layer
			t.layer_arrival = gen_layer
			t.sub_biome = 1 if force_mushroom_half else 0
			layer_start_tile = n
			pending_layer_arrival = -1
			safe_until_tile = maxi(safe_until_tile, n + 6)
			last_foe = maxi(last_foe, n + 6)
			next_j = maxi(next_j, n + 7)
			t.next_transition = maxi(due, n + 7)
		elif remaining>0:
			t.terrain="stairs"
			t.stairs_remaining=remaining-1
		elif is_boss_exit:
			plan.clear()
			t.boss_room = "boss_room_exit"
			boss_exit_tile = -1
			transition_from_layer = gen_layer
			force_mushroom_half = false
			if gen_layer == 2:
				# Yggdrasil opens a sinkhole pit on the boss tile instead of stairs/river.
				safe_until_tile = maxi(safe_until_tile, n + 6)
				last_foe = maxi(last_foe, n + 6)
				next_j = maxi(next_j, n + 10)
				t.next_transition = maxi(due, n + 12)
			elif gen_layer == 1:
				var next_layer: int = gen_layer + 1
				pending_layer_stairs = 3
				pending_layer_stairs_total = 3
				pending_river_tiles = 4
				pending_river_total = 4
				pending_layer_arrival = next_layer
				safe_until_tile = maxi(safe_until_tile, n + 11)
				last_foe = maxi(last_foe, n + 11)
				next_j = maxi(next_j, n + 12)
				t.next_transition = maxi(due, n + 14)
			elif gen_layer == 0:
				var next_layer: int = gen_layer + 1
				pending_layer_stairs = layer_transition_stairs
				pending_layer_stairs_total = layer_transition_stairs
				pending_river_tiles = 0
				pending_layer_arrival = next_layer
				safe_until_tile = maxi(safe_until_tile, n + layer_transition_stairs + 4)
				last_foe = maxi(last_foe, n + layer_transition_stairs + 4)
				next_j = maxi(next_j, n + layer_transition_stairs + 5)
				t.next_transition = maxi(due, n + layer_transition_stairs + 7)
			else:
				safe_until_tile = maxi(safe_until_tile, n + 10)
				last_foe = maxi(last_foe, n + 10)
				next_j = maxi(next_j, n + 12)
				t.next_transition = maxi(due, n + 14)
		elif boss_zone and n < next_boss_tile - 1:
			plan.clear()
			t.boss_leadup = true
			t.boss_leadup_step = n - boss_leadup_start
			next_j = maxi(next_j, next_boss_tile + 4)
			t.next_transition = maxi(due, next_boss_tile + 4)
		elif boss_zone and n == next_boss_tile - 1:
			plan.clear()
			t.boss_room = "boss_room_entry"
			next_j = maxi(next_j, next_boss_tile + 4)
			t.next_transition = maxi(due, next_boss_tile + 4)
		elif boss_zone and n == next_boss_tile:
			plan.clear()
			t.kind = "foe"
			t.is_boss = true
			t.boss_room = "boss"
			if gen_layer == 2:
				t.has_boss_pit = true
				t.pit_open = false
				t.pit_target_layer = 3
			boss_exit_tile = n + 1
			safe_until_tile = n + 4
			last_foe = maxi(last_foe, n + 4)
			next_j = maxi(next_j, n + 4)
			t.next_transition = maxi(due, n + 4)
		elif plan.size(): t.kind=plan.pop_front()
		elif _can_spawn_merchant(n):
			t.kind="merchant"
			safe_until_tile=n+3
			last_foe=maxi(last_foe,n+3)
			next_j=maxi(next_j,n+3)
			t.next_transition=maxi(due,n+3)
			next_merchant_tile=n+randi_range(layer_span(gen_layer)-4, layer_span(gen_layer)+4)
		elif not visitor.is_empty():
			t.kind = "visitor"
			safe_until_tile = n+3
			next_j = maxi(next_j,n+4)
			t.next_transition = maxi(due,n+4)
		elif n>=next_j and not pre_boss_zone and not _has_recent_door(n):
			var r=randf()
			var dirs=[-1,1] if r<.4 else ([-1,0] if r<.58 else ([0,1] if r<.76 else ([-1,0,1] if r<.88 else [[-1,1].pick_random()])))
			var pool: Array[String] = ["foe"]
			if randf() < junction_chest_chance:
				pool.append("relic")
			else:
				pool.append("empty" if randf() < junction_empty_chance else "foe")
			if randf() < junction_shrine_chance:
				pool.append("shrine")
			else:
				pool.append("empty" if randf() < junction_empty_chance else "foe")
			if "empty" not in pool and randf() < junction_empty_chance * 0.45:
				pool[0] = "empty"
			pool.shuffle()
			for d in dirs:
				var roll=randf()
				if dirs.size() > 1:
					t.paths[d] = pool.pop_back()
				elif roll < single_exit_chest_chance:
					t.paths[d] = "relic"
				elif roll < single_exit_chest_chance + single_exit_shrine_chance:
					t.paths[d] = "shrine"
				elif roll < single_exit_chest_chance + single_exit_shrine_chance + single_exit_empty_chance:
					t.paths[d] = "empty"
				else:
					t.paths[d] = "foe"
			if t.paths.has(0): plan=reward(t.paths[0])
			next_j=n+randi_range(junction_spacing.x,junction_spacing.y)
		elif n>=due and not pre_boss_zone:
			if gen_layer >= 2:
				t.next_transition = n + 20
			else:
				var eligible=n>=stair_due
				var standalone=eligible and randf()<standalone_stairs_chance
				t.terrain="stairs" if standalone else "door"
				if standalone or (eligible and randf()<stairs_behind_door_chance):
					t.stairs_remaining=stair_sections-1 if standalone else stair_sections
					t.stair_due=n+t.stairs_remaining+1+minimum_stair_spacing
				t.next_transition=n+t.stairs_remaining+randi_range(maxi(4,transition_spacing.x),maxi(4,maxi(transition_spacing.x,transition_spacing.y)))
				next_j = maxi(next_j, n + t.stairs_remaining + MIN_HALLS_AFTER_DOOR + 1)
		elif previous.get("terrain","hall")!="stairs" and not pre_boss_zone and n>3 and n>safe_until_tile and n>last_foe+4 and randf()<roaming_enemy_chance: t.kind="foe"
		if t.terrain=="stairs": t.exit_height-=stair_drop
		var cfg_kind: String = str(t.boss_room) if not str(t.boss_room).is_empty() else ("boss_leadup" if t.boss_leadup else t.kind)
		var tile_layer: int = int(t.layer)
		var sub_biome: int = int(t.get("sub_biome", 0))
		var force_sewer_channel: bool = tile_layer == 1 and str(previous.get("terrain", "")) == "stairs"
		var is_river_end: bool = bool(t.get("river_end", false))
		var prev_has_trail: bool = not previous.is_empty() and int(previous.get("layer", 0)) >= 2 and str(previous.get("terrain", "hall")) == "hall"
		var trail_in_x: float = float(previous.get("trail_out_x", 0.0)) if prev_has_trail else 0.0
		var trail_in_slope: float = float(previous.get("trail_out_slope", 0.0)) if prev_has_trail else 0.0
		var trail_out_x: float = 0.0
		var trail_out_slope: float = 0.0
		if tile_layer >= 2 and t.terrain == "hall" and t.paths.is_empty() and not boss_zone and not is_boss_exit and n > layer_start_tile:
			if n >= _trail_mode_until:
				_roll_trail_stretch(n)
			var straight_end: bool = (
				n >= next_j - 1
				or (not BOSS_PATHS.is_empty() and n >= boss_leadup_start - 2 and n <= next_boss_tile + 2)
			)
			if straight_end:
				trail_out_x = 0.0
				trail_out_slope = 0.0
			elif _trail_mode_straight:
				trail_out_x = move_toward(trail_in_x, 0.0, 0.55)
				trail_out_slope = 0.0
			else:
				var raw_out: float = _trail_curve_pos(float(n + 1))
				trail_out_x = clampf(raw_out, trail_in_x - 0.65, trail_in_x + 0.65)
				trail_out_slope = clampf(_trail_curve_vel(float(n + 1)), -0.55, 0.55)
		else:
			if not t.paths.is_empty() or tile_layer < 2 or t.terrain != "hall":
				trail_in_x = 0.0
				trail_in_slope = 0.0
		t.trail_in_x = trail_in_x
		t.trail_in_slope = trail_in_slope
		t.trail_out_x = trail_out_x
		t.trail_out_slope = trail_out_slope
		t.trail_mid_x = _eval_hermite(0.5, trail_in_x, trail_out_x, trail_in_slope, trail_out_slope)
		var trail_data: Dictionary = {"in_x": trail_in_x, "out_x": trail_out_x, "in_slope": trail_in_slope, "out_slope": trail_out_slope}
		var straight_forest: bool = (tile_layer < 2) or (absf(trail_in_x) < 0.01 and absf(trail_out_x) < 0.01 and absf(trail_in_slope) < 0.01 and absf(trail_out_slope) < 0.01)
		var is_poolable_hall: bool = (t.terrain == "hall" and t.paths.is_empty() and not boss_zone and not is_boss_exit and not t.layer_transition and not force_sewer_channel and straight_forest and t.kind in ["", "foe"])
		t.poolable = is_poolable_hall
		var node: Node3D = _take_hall(tile_layer, t.kind == "foe") if is_poolable_hall else null
		if node != null:
			node.position = tile_pos
			node.rotation.y = heading
			node.visible = true
			add_child(node)
		else:
			node = corridor_scene.instantiate() as Node3D
			node.position = tile_pos
			node.rotation.y = heading
			# Discard unused modules and merge static geometry before registering
			# the finished tile with the renderer.
			node.configure(n,t.paths,t.terrain,stair_drop,psx_material_cache,cfg_kind,tile_layer,force_sewer_channel,sub_biome,is_river_end,trail_data)
			add_child(node)
		t.node = node
		match t.kind:
			"visitor":
				travelers.spawn(visitor,t,p)
				PsxMaterial.sync_illustrations(t.obj, PsxMaterial.bilinear_enabled)
			"foe":
				var scene: PackedScene
				if t.is_boss:
					scene = pick_boss(tile_layer)
					var next_l: int = tile_layer + 1
					var trans_len: int = 7 if tile_layer == 1 else layer_transition_stairs
					var next_layer_start: int = n + 2 + trans_len
					var next_span: int = layer_span(next_l)
					var merch_off: int = int(next_span * 0.43)
					next_merchant_tile = next_layer_start + randi_range(merch_off - 4, merch_off + 4)
					next_boss_tile = next_layer_start + randi_range(next_span - 4, next_span + 4)
				else:
					scene = pick_enemy(tile_layer, sub_biome, n)
				if scene == null:
					t.kind=""
					continue
				last_foe=n
				t.obj=scene.instantiate()
				t.obj.position.x = float(t.trail_mid_x)
				node.add_child(t.obj)
				PsxMaterial.sync_illustrations(t.obj, PsxMaterial.bilinear_enabled)
				t.obj.start_encounter(p)
			"shrine","relic":
				var scene=shrine_scene if t.kind=="shrine" else treasure_scene
				t.obj=scene.instantiate()
				t.obj.position.x = float(t.trail_mid_x)
				node.add_child(t.obj)
				PsxMaterial.sync_illustrations(t.obj, PsxMaterial.bilinear_enabled)
				if t.kind=="shrine":
					# Lift the cloth and catch its edges in the shrine's false light.
					PsxMaterial.apply(t.obj.get_node("Wraps"), psx_material_cache, 0.0, 2.0, 0.32, 1.12, 1.85, 0.32)
					for marker in t.obj.find_children("*", "Marker3D", true, false):
						if marker is Marker3D and marker.is_in_group("torch_sources"):
							node.light_markers.append(marker as Marker3D)
			"merchant":
				var mscene := pick_merchant(tile_layer)
				if mscene == null:
					t.kind=""
					continue
				t.obj=mscene.instantiate()
				t.obj.position.x = float(t.trail_mid_x)
				node.add_child(t.obj)
				PsxMaterial.sync_illustrations(t.obj, PsxMaterial.bilinear_enabled)
				for marker in t.obj.find_children("*", "Marker3D", true, false):
					if marker is Marker3D and marker.is_in_group("torch_sources"):
						node.light_markers.append(marker as Marker3D)


func walking_height(distance:float) -> float:
	var index=floori(distance)
	var tile=tiles[index]
	var progress := clampf(distance - index, 0.0, 1.0)
	if tile.terrain == "stairs" and tile.layer == 0:
		# Ease into each lower tread without a vertical snap or an upward bounce.
		const STEPS := preload("res://game/world/corridor.gd").GAOL_STEPS_PER_SECTION
		var stride := progress * STEPS
		var phase := stride - floorf(stride)
		progress += 0.4 * (smoothstep(0.0, 0.65, phase) - phase) / STEPS
	return lerpf(tile.node.position.y, tile.exit_height, progress)

func update_doors(distance:float):
	for index in range(floori(distance)-1,floori(distance)+2):
		var tile=tiles.get(index)
		if tile and tile.terrain=="door":
			tile.node.update_door(distance-index)
