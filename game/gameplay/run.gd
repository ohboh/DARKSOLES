extends Node3D
const PsxMaterial = preload("res://game/world/psx_material.gd")
const PROPHET_ENEMY_SCENE: PackedScene = preload("res://game/enemies/prophet_enemy.tscn")
## Distance in corridor tiles at which the player stops and combat begins. One tile is 4 world units.
@export_range(0.25, 3.0, 0.05) var enemy_encounter_range := 1.0
@export var dev_hotkeys_enabled := true
## Disable to test the Player node's starter actions directly.
@export var use_weapon_table := true
const OPENING = preload("res://game/dialogue/narrative/intro.tres")
const PATHS = preload("res://game/dialogue/narrative/transitions.tres")
const NOTICES = preload("res://game/dialogue/narrative/notices.tres")
const Book = preload("res://game/dialogue/dialogue_book.gd")
@export_range(0.1, 3.0, 0.05) var opening_fade := 0.65
@export_range(0.1, 4.0, 0.05) var opening_hold := 1.0
## Play the bucket-donning cutscene between weapon preparation and entering the dungeon.
@export var use_bucket_cutscene := true
@onready var world_viewport: SubViewport = $Interface/WorldViewport
@onready var world_display: TextureRect = $Interface/WorldDisplay
@onready var weapon_preview = $Interface/WeaponPreview
@onready var cam=$Interface/WorldViewport/Player
@onready var travelers = $Travelers
@onready var world=$Interface/WorldViewport/Dungeon
@onready var weapons=$Interface/WorldViewport/Player/AnimatedWeapons
var hit_stop_remaining := 0.0
var movement_scale := 1.0
@onready var bolt=$Interface/WorldViewport/Fireball
@onready var ui=$Interface/HUD
@onready var hurt_vignette=$Interface/HurtVignette
@onready var composite_copy: BackBufferCopy = $Interface/Composite
enum VisualMode { DARK_FANTASY = 0, INK_1BIT = 1, RAW = 2, PSX = 3, TRUE_PSX = 4 }
@export_enum("Dark Fantasy (OFF):0", "Ink 1-Bit (Editor):1", "Raw (Editor):2", "PSX:3", "True PSX:4") var visual_mode: int = VisualMode.TRUE_PSX
@export_range(1.0, 4.0, 1.0) var psx_pixel_scale := 2.0
@export_range(0.25, 1.0, 0.05) var true_psx_scale := 0.65
@export var bilinear_filtering := true
@onready var dither_rect: ColorRect = $Interface/Dither
@onready var palette_rect: ColorRect = $Interface/Palette
@onready var post=$Interface/Dither.material
var direct_post := ShaderMaterial.new()
@onready var quantize=$Interface/Palette.material
@onready var eye_height=cam.position.y
@onready var level_pitch=cam.rotation.x
var paused := false:
	set(value):
		paused = value
		if world_viewport:
			world_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED if paused else SubViewport.UPDATE_ALWAYS
var god_mode := false
var state="title"
var p=0.
var hp=5
var maximum=5
var kills=0
var best=0
var dregs := 0
var dregs_popup := ""
var dregs_popup_t := 0.0
var offer_from_chest := false
var prosthetic_arm := false
var bonus_damage := 0
var charm := 0
var luck := 0
var speed := 0
var merchant_index := -1
var active_merchant = null
var merchant_line := ""
var merchant_line_age := 0.0
var merchant_bought_anything := false
var merchant_farewell_wait := 0.0
var merchant_turns_hostile := false
var pending_merchant_item := -1
var layer_titles: Array[String] = [PATHS.gaol, PATHS.sump, PATHS.underwood, PATHS.undergloom]
var active_layer: int = 0
var step_distance_offset: float = 0.0
var layer_mood: float = 0.0
var layer_card_layer: int = 0
var layer_card_timer: float = 0.0
var layer_card_duration: float = 3.0
var last_boss_name: String = ""
var last_boss_tile: int = -1
var pending_boss_reward: bool = false
var pending_dev_end: bool = false
var pit_jump_t: float = 0.0
var pit_jump_start := Vector3.ZERO
var pit_jump_yaw: float = 0.0
var pit_target_layer: int = 3
var pit_landed: bool = false
var equipped := ["sword", "shield"]
# Indexed by hand, including duplicate weapons. Two-handed weapons occupy index 0.
const IMBUE_SOURCES := {"tome": "Flaming", "cross": "Holy", "branch": "Heavy"}
var imbuements: Array[String] = ["", ""]
var projectile_imbue := ""
var prayer_heal := 1
var slot_hands := [0, 1, 0]
var offered_weapon := "sword":
	set(value):
		offered_weapon = value
		offered_model = null
var offered_model: Mesh
var offered_heal_amount := 2
var selected_hand := 0
var guard_hand := 1
var parry_hand := 0
var parry_kind := "sword"
var slots=["Slash","Shield","Sword Parry"]
var cd=[0.,0.,0.]
var arm=true
var guard=0.
var shield_held := false
var shield_slot := -1
var parry=0.
var duck: float = 0.0
var duck_anim: float = 0.0
var duck_cd: float = 0.0
var duck_dir: int = 0
var duck_success: float = 0.0
var regen_ticks: int = 0
var regen_timer: float = 0.0
var flash=0.
var slash=0.
var bash=0.
var success=0.
var shake=0.
var time=0.
var tiles:Dictionary:
	get: return world.tiles
var jt=-1
var pending=9
var fight=-1
var light_dirty=true
var near=-1
var _last_light_p := -999.0
var _last_light_yaw := -999.0
var _last_parry := -1.0
var last_boss_leadup_tile := -1
const CROSSBOW_BOLT := preload("res://game/player/equipment/crossbow_bolt.tscn")
var flying_bolts: Array[Dictionary] = []
var projectile=-1
var projectile_hand := 0
var flight=0.
var treasure_index=-1
var offer=""
var notice=""
var notice_t=0.
var turn_t=0.
var turn_dir=0
var heading=0.
var path_yaw_offset: float = 0.0
var origin=Vector3.ZERO
var anchor=0.
var outgoing_corridor: Dictionary={}
var _free_queue: Array[Node] = []
var turn_center=Vector3.ZERO
var turn_to=Vector3.ZERO
var turn_entry_heading=0.
const TILE_SIZE := 4.0
const JUNCTION_HALF_WIDTH := 2.0
@onready var audio = $Audio
@onready var transition_overlay: ColorRect = $Transition/Black
@export_range(0.1, 2.0, 0.05) var fade_duration := 0.45
var transitioning := false
signal cinematic_done(skipped: bool)
var _watching_cinematic := false

func _input(event: InputEvent):
	if not _watching_cinematic or not event.is_pressed() or event.is_echo(): return
	if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) or event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_end_cinematic(true)

func _end_cinematic(skipped: bool):
	if not _watching_cinematic: return
	_watching_cinematic = false
	cinematic_done.emit(skipped)

func _ready():
	direct_post.shader = preload("res://game/rendering/shaders/world_display.gdshader")
	weapon_preview.visibility_changed.connect(_sync_post_path)
	weapons.strike.connect(resolve_weapon_strike)
	world.travelers = travelers
	world.geometry_changed.connect(func(): light_dirty=true)
	ui.bind(self)
	if world_display != null and world_viewport != null:
		world_display.texture = world_viewport.get_texture()
		world_display.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if bilinear_filtering else CanvasItem.TEXTURE_FILTER_NEAREST
	get_viewport().size_changed.connect(_sync_3d_resolution_scale)
	set_bilinear_filtering(bilinear_filtering)
	set_visual_mode(visual_mode)
	var save=ConfigFile.new()
	if save.load("user://descent.cfg")==OK: best=save.get_value("run","best",0)
	reset_run(false)
	state="title"
	weapons.reset_playback()
	audio.reset()
	_boot_warmup_and_fade()

func _sync_3d_resolution_scale():
	var vp := get_viewport()
	if vp != null:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = 1.0
	var phys_size: Vector2 = Vector2(vp.size) if vp != null else Vector2(540.0, 1170.0)
	if phys_size.x < 1.0 or phys_size.y < 1.0:
		phys_size = Vector2(540.0, 1170.0)
	var base_cell: float = maxf(1.0, floor(phys_size.x / 540.0 + 0.5))
	var base_size: Vector2 = phys_size / base_cell
	if world_viewport != null:
		if visual_mode == VisualMode.TRUE_PSX:
			var s: float = clampf(true_psx_scale, 0.25, 1.0)
			world_viewport.size = Vector2i(maxi(64, roundi(base_size.x * s)), maxi(64, roundi(base_size.y * s)))
		else:
			world_viewport.size = Vector2i(maxi(64, roundi(base_size.x)), maxi(64, roundi(base_size.y)))
	if weapon_preview != null and world_viewport != null:
		weapon_preview.sync_render_size(world_viewport.size)
	if world_display != null:
		world_display.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if bilinear_filtering else CanvasItem.TEXTURE_FILTER_NEAREST
	if post:
		post.set_shader_parameter("psx_pixel_scale", psx_pixel_scale)
		direct_post.set_shader_parameter("psx_pixel_scale", psx_pixel_scale)

func set_bilinear_filtering(enabled: bool):
	bilinear_filtering = enabled
	RenderingServer.global_shader_parameter_set("bilinear_filter", 1.0 if enabled else 0.0)
	if world_display != null:
		world_display.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if enabled else CanvasItem.TEXTURE_FILTER_NEAREST
	if world != null:
		PsxMaterial.sync_bilinear(world.psx_material_cache, enabled)
		PsxMaterial.sync_illustrations(world, enabled)
	if weapons != null:
		weapons.set_bilinear_enabled(enabled)
	if weapon_preview != null:
		weapon_preview.set_bilinear_enabled(enabled)
	if ui:
		ui.refresh()

func toggle_bilinear_filtering():
	set_bilinear_filtering(not bilinear_filtering)
	if audio:
		audio.play("ui_hover")

func _sync_post_path():
	# Grade the viewport while upscaling. Only a composited pickup or screen-grid
	# filter needs to sample a separate full-resolution back buffer.
	var direct: bool = visual_mode in [VisualMode.TRUE_PSX, VisualMode.DARK_FANTASY] and not weapon_preview.visible
	world_display.material = direct_post if direct else null
	dither_rect.visible = not direct and visual_mode != VisualMode.RAW

func set_visual_mode(mode: int):
	visual_mode = posmod(mode, 5)
	var ink_mode: bool = (visual_mode == VisualMode.INK_1BIT)
	_sync_post_path()
	if palette_rect:
		palette_rect.visible = ink_mode
	if composite_copy:
		composite_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT if ink_mode else BackBufferCopy.COPY_MODE_DISABLED
	if world:
		PsxMaterial.sync_outlines(world.psx_material_cache, ink_mode)
	if weapons:
		weapons.set_outlines_enabled(ink_mode)
	if weapon_preview != null:
		weapon_preview.set_outlines_enabled(ink_mode)
	_sync_3d_resolution_scale()
	RenderingServer.global_shader_parameter_set("visual_mode", float(visual_mode))
	if ui:
		ui.refresh()

func toggle_pause():
	if transitioning or state in ["title", "dead", "dev_end", "pit_jump"]:
		return
	paused = not paused
	if paused and shield_held:
		release_shield(false)
	weapons.set_playback_speed(0.0 if paused else movement_scale * attack_speed_multiplier())
	if audio:
		audio.play("ui_hover" if paused else "ui_cancel")
	if ui:
		ui.refresh()

func toggle_psx_mode():
	var next_mode: int = VisualMode.PSX
	if visual_mode == VisualMode.PSX:
		next_mode = VisualMode.TRUE_PSX
	elif visual_mode == VisualMode.TRUE_PSX:
		next_mode = VisualMode.DARK_FANTASY
	set_visual_mode(next_mode)
	if audio:
		audio.play("ui_hover")

func restart_from_pause():
	paused = false
	if ui:
		ui.refresh()
	request_run()

func visual_mode_label() -> String:
	match visual_mode:
		VisualMode.DARK_FANTASY: return "FX: DARK"
		VisualMode.PSX: return "FX: PSX"
		VisualMode.TRUE_PSX: return "FX: TRUE PSX"
		VisualMode.INK_1BIT: return "FX: INK"
		_: return "FX: RAW"
func _boot_warmup_and_fade():
	transitioning = true
	if transition_overlay:
		transition_overlay.color.a = 1.0
	# Compile the composited pickup path behind the same opaque loading fade.
	dither_rect.visible = true
	weapon_preview.warmup()
	var warmup_pos: Vector3 = cam.global_position - cam.global_basis.z * 2.5
	if bolt and bolt.has_method("warmup"):
		bolt.warmup(warmup_pos)
	var burn_node: Node3D = null
	var burn_path := "res://game/enemies/burn_fx.tscn"
	if ResourceLoader.exists(burn_path):
		var burn_scene := load(burn_path) as PackedScene
		if burn_scene != null:
			burn_node = burn_scene.instantiate() as Node3D
			if burn_node != null:
				burn_node.position = warmup_pos
				burn_node.visible = true
				for layer_name in ["Ground", "Glow1", "Glow2"]:
					var layer_mesh := burn_node.get_node_or_null(layer_name) as MeshInstance3D
					if layer_mesh and layer_mesh.material_override is ShaderMaterial:
						(layer_mesh.material_override as ShaderMaterial).set_shader_parameter("grow_amount", 0.5)
				var embers := burn_node.get_node_or_null("Embers") as GPUParticles3D
				if embers:
					embers.emitting = true
				world.add_child(burn_node)
	await get_tree().process_frame
	await get_tree().process_frame
	_sync_post_path()
	if bolt:
		bolt.reset()
	if burn_node != null and is_instance_valid(burn_node):
		burn_node.queue_free()
	ui.set_process_input(false)
	await _play_invocation()
	await fade_title_in()
	ui.set_process_input(true)

func fade_title_in():
	transitioning = true
	var tween := create_tween()
	tween.tween_property(transition_overlay, "color:a", 0.0, fade_duration)
	await tween.finished
	transitioning = false

func _play_invocation():
	var label: Label = $Transition/Invocation
	var opening_lines := OPENING.read("invocation")
	if opening_lines.strip_edges().is_empty(): return
	label.modulate.a = 0.0
	label.show()
	var sequence := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for line in opening_lines.split("\n", false):
		sequence.tween_interval(0.2)
		sequence.tween_callback(label.set_text.bind(line))
		sequence.tween_property(label, "modulate:a", 1.0, opening_fade)
		sequence.tween_interval(opening_hold)
		sequence.tween_property(label, "modulate:a", 0.0, opening_fade)
	_watching_cinematic = true
	sequence.finished.connect(_end_cinematic.bind(false), CONNECT_ONE_SHOT)
	if await cinematic_done:
		sequence.kill()
	label.hide()

func _play_bucket_scene() -> bool:
	var cutscene = load("res://game/preparation/bucket_cutscene.tscn").instantiate()
	cutscene.autoplay = false
	add_child(cutscene)
	# Listen before playback so a skip during the hold or fade cannot strand the run.
	_watching_cinematic = true
	cutscene.finished.connect(_end_cinematic.bind(false), CONNECT_ONE_SHOT)
	var reveal := create_tween()
	reveal.tween_interval(1.0)
	reveal.tween_callback(cutscene.play_cutscene)
	reveal.tween_property(transition_overlay, "color:a", 0.0, fade_duration)
	var skipped: bool = await cinematic_done
	reveal.kill()
	transition_overlay.color.a = 1.0
	cutscene.queue_free()
	return skipped

func request_run():
	if transitioning: return
	paused = false
	transitioning = true
	var fade_out := create_tween()
	fade_out.tween_property(transition_overlay, "color:a", 1.0, fade_duration)
	await fade_out.finished
	var loadout := {}
	var played_bucket := false
	if use_weapon_table:
		$Interface.hide()
		ui.set_process_input(false)
		world_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		audio.set_music_state("prep", 1.8)
		var table = load("res://game/preparation/weapon_table.tscn").instantiate()
		table.locked = true
		add_child(table)
		await create_tween().tween_property(transition_overlay, "color:a", 0.0, fade_duration).finished
		table.locked = false
		loadout = await table.departed
		if use_bucket_cutscene:
			audio.set_music_state("silent", 0.8)
		await create_tween().tween_property(transition_overlay, "color:a", 1.0, fade_duration).finished
		table.queue_free()
		# Release the table meshes before loading the cinematic.
		await get_tree().process_frame
		if use_bucket_cutscene:
			var skipped := await _play_bucket_scene()
			played_bucket = not skipped
		world_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		ui.set_process_input(true)
		$Interface.show()
	# Present the black frame before generating the new dungeon.
	var black_start_ms := Time.get_ticks_msec()
	await get_tree().process_frame
	reset_run(true, loadout)
	weapons.set_playback_speed(0.0)
	audio.reset()
	ui.refresh()
	var black_hold := 1.0 if played_bucket else 0.2
	var elapsed_black := (Time.get_ticks_msec() - black_start_ms) / 1000.0
	if elapsed_black < black_hold:
		await get_tree().create_timer(black_hold - elapsed_black).timeout
	var fade_in := create_tween()
	fade_in.tween_property(transition_overlay, "color:a", 0.0, fade_duration)
	await fade_in.finished
	weapons.set_playback_speed(1.0)
	weapons.start_run()
	transitioning = false
	show_layer_card(0)

const RESPITE_STATES := ["merchant", "merchant_shop", "merchant_talk", "merchant_farewell", "boss_reward", "boss_stat_might", "boss_stat_guile"]

func _current_step_surface() -> String:
	var idx := roundi(p)
	var tile = tiles.get(idx)
	if tile == null:
		tile = tiles.get(floori(p))
	if tile != null and is_instance_valid(tile.node):
		var surface: String = tile.node.step_surface
		if not surface.is_empty():
			return surface
	if tile != null:
		var terrain := str(tile.get("terrain", ""))
		if terrain == "river_mouth" or terrain == "river_bridge":
			return "stone"
	var layer_idx: int = int(tile.get("layer", active_layer)) if tile != null else active_layer
	if layer_idx >= 3:
		return "undergloom"
	if layer_idx == 2:
		return "forest"
	if layer_idx == 1:
		return "wet"
	return "stone"

func _sync_gameplay_music() -> void:
	if audio == null or state == "title":
		return
	if state == "dead":
		audio.set_music_state("death")
	elif state == "dev_end":
		audio.set_music_state("victory")
	elif state in RESPITE_STATES:
		audio.set_music_state("respite")
	elif (fight >= 0 and tiles.has(fight) and not tiles[fight].dead and tiles[fight].obj.is_boss) or (near >= 0 and tiles.has(near) and not tiles[near].dead and tiles[near].obj.is_boss and float(near) - p < 3.5):
		audio.set_music_state("boss")
	else:
		audio.set_music_state("explore")

func clear_outgoing_corridor(immediate: bool = false):
	if immediate:
		for tile in outgoing_corridor.values():
			if is_instance_valid(tile.node):
				tile.node.queue_free()
		for stale in _free_queue:
			if is_instance_valid(stale):
				stale.queue_free()
		_free_queue.clear()
	else:
		for tile in outgoing_corridor.values():
			if is_instance_valid(tile.node):
				tile.node.visible = false
				_free_queue.append(tile.node)
	light_dirty=true
	outgoing_corridor.clear()

const TWO_HANDED := ["branch", "greatsword"]
const WEAPONS := {
	"greatsword": {"name": "Forgotten Greatsword", "summary": "Two hands / Swing / Cleave / Brace", "actions": ["Swing", "Cleave", "Brace"]},
	"crossbow": {"name": "Crossbow", "summary": "Fire / Heavy Bolt", "actions": ["Fire", "Heavy Bolt"]},
	"branch": {"name": "Heavy Branch", "summary": "Two hands / Swing / Crush / Brace", "actions": ["Swing", "Crush", "Brace"]},
	"sword": {"name": "Sword", "summary": "Slash / Parry", "actions": ["Slash", "Sword Parry"]},
	"shield": {"name": "Shield", "summary": "Guard / Bash / Parry", "actions": ["Shield", "Shield Bash", "Shield Parry"]},
	"tome": {"name": "Dusty Tome", "summary": "Fireball / Mend", "actions": ["Fireball", "Mend"]},
	"cross": {"name": "Stick Cross", "summary": "Banish / Prayer", "actions": ["Banish", "Prayer"]},
}

const DUNGEON_SWORDS := [
	preload("res://art/models/dungeon_gear/sword_1.res"),
	preload("res://art/models/dungeon_gear/sword_2.res"),
	preload("res://art/models/dungeon_gear/sword_3.res"),
	preload("res://art/models/dungeon_gear/sword_4.res"),
	preload("res://art/models/dungeon_gear/sword_5.res"),
	preload("res://art/models/dungeon_gear/sword_6.res"),
]
const DUNGEON_SHIELD := preload("res://art/models/dungeon_gear/shield.res")

func _offer_weapon(kind: String, stock: Dictionary = {}):
	offered_weapon = kind
	offer = weapon_name(kind)
	if kind == "sword":
		# Keep the merchant's design if the player backs out and looks again.
		if not stock.has("model"):
			stock["model"] = DUNGEON_SWORDS.pick_random()
		offered_model = stock["model"]
	elif kind == "shield":
		offered_model = DUNGEON_SHIELD
	elif kind == "greatsword":
		offered_model = weapons.GREATSWORD

func held_weapon_name(hand: int) -> String:
	if travelers.cursed[hand]: return "Cursed Sword"
	var kind: String = equipped[hand]
	if kind.is_empty(): return "Empty"
	if weapons.rigs[hand].loot_model == null:
		if kind == "sword": return "Broken Sword"
		if kind == "shield": return "Bucket Lid"
	return weapon_name(kind)

func weapon_name(kind: String) -> String:
	return WEAPONS.get(kind, WEAPONS["sword"]).name

func weapon_summary(kind: String) -> String:
	return WEAPONS.get(kind, WEAPONS["sword"]).summary

func action_weapon_kind(action: String) -> String:
	if action in ["Swing", "Brace"]: return "branch"
	for kind in WEAPONS:
		if action in WEAPONS[kind].actions:
			return kind
	return "sword"

var next_pages := PackedStringArray()
var speaker_override = null

func start_pages(text: String) -> String:
	var values := {"dregs":dregs, "hp":hp, "weapon":held_weapon_name(0)}
	next_pages = text.format(values).split(Book.PAGE)
	return take_page()

func take_page() -> String:
	var text := next_pages[0]
	next_pages.remove_at(0)
	speaker_override = null
	if text.begins_with("@") and text.contains("\n"):
		speaker_override = text.get_slice("\n", 0).substr(1)
		text = text.substr(text.find("\n")+1)
	return text

func paging() -> bool:
	return not next_pages.is_empty() and state in ["visitor", "talk", "talk_reply", "defeat_farewell", "merchant", "merchant_talk", "merchant_shop", "merchant_farewell"]

func next_page():
	if paused or not paging(): return
	var text := take_page()
	if state == "visitor":
		travelers.line = text
		travelers.age = 0.0
	elif state.begins_with("merchant"):
		merchant_line = text
		merchant_line_age = 0.0
		merchant_farewell_wait = text.length()/30.0 + 1.0
	else:
		dialogue = text
		dialogue_age = 0.0
		dialogue_wait = text.length()/30.0 + 1.5
	ui.refresh()

func reset_run(with_music: bool = true, loadout: Dictionary = {}):
	clear_bolts()
	cd = [0., 0., 0.]
	if loadout.is_empty():
		_default_loadout()
	else:
		slots = loadout.slots
		slot_hands = loadout.bindings
		equipped = loadout.hands
	_start_equipped_run(with_music)

func _default_loadout():
	slots=[cam.action_name(cam.first_action),cam.action_name(cam.second_action),cam.action_name(cam.third_action)]
	var starting_kinds: Array[String] = []
	for action in slots:
		if action.is_empty(): continue
		var kind := action_weapon_kind(action)
		if kind not in starting_kinds:
			starting_kinds.append(kind)
	if "Cleave" in slots or "branch" in starting_kinds:
		equipped = ["greatsword" if "Cleave" in slots else "branch", ""]
		for i in 3:
			if slots[i] not in WEAPONS[equipped[0]].actions:
				slots[i] = ""
	elif starting_kinds.all(func(k): return k in ["sword", "shield"]):
		equipped = ["sword", "shield"]
	else:
		equipped = ["", ""]
		if "shield" in starting_kinds:
			equipped[1] = "shield"
			starting_kinds.erase("shield")
		for kind in starting_kinds:
			if equipped[0].is_empty():
				equipped[0] = kind
			elif equipped[1].is_empty():
				equipped[1] = kind
		if equipped[0].is_empty():
			equipped[0] = "sword"
		if equipped[1].is_empty():
			equipped[1] = "shield"
	for i in 3:
		var kind := action_weapon_kind(slots[i])
		if kind == equipped[0]:
			slot_hands[i] = 0
		elif kind == equipped[1]:
			slot_hands[i] = 1
		else:
			slot_hands[i] = 1 if kind == "shield" else 0

func _start_equipped_run(with_music: bool):
	travelers.reset()
	merchant_turns_hostile = false
	next_pages.clear()
	speaker_override = null
	weapons.configure(equipped)
	for hand in 2:
		set_imbuement(hand, "")
	audio.reset()
	hit_stop_remaining = 0.0
	movement_scale = 1.0
	weapons.set_playback_speed(1.0)
	weapons.start_run()
	clear_outgoing_corridor(true)
	treasure_index=-1
	world.reset()
	p=0.; hp=cam.starting_health; maximum=cam.starting_health; kills=0; arm=true; guard=0.; shield_held=false; shield_slot=-1; parry=0.; duck=0.0; duck_anim=0.0; duck_cd=0.0; duck_dir=0; duck_success=0.0; regen_ticks=0; regen_timer=0.0; parry_kind="sword"; slash=0.; flash=0.; shake=0.; success=0.; bash=0.
	paused=false; _last_light_p=-999.0; _last_light_yaw=-999.0; _last_parry=-1.0; last_boss_leadup_tile=-1
	dregs=0; dregs_popup=""; dregs_popup_t=0.; offer_from_chest=false; prosthetic_arm=false; bonus_damage=0; charm=0; luck=0; speed=0
	merchant_index=-1; active_merchant=null; merchant_line=""; merchant_line_age=0.0; merchant_bought_anything=false; merchant_farewell_wait=0.0; pending_merchant_item=-1
	active_layer=0; step_distance_offset=0.0; layer_mood=0.0; layer_card_layer=0; layer_card_timer=0.0; last_boss_name=""; last_boss_tile=-1; pending_boss_reward=false; pending_dev_end=false; pit_jump_t=0.0; pit_landed=false
	RenderingServer.global_shader_parameter_set("layer_mood", 0.0)
	if audio:
		audio.set_layer_audio(0)
		if with_music: audio.start_gameplay_music()
	near=-1; fight=-1; projectile=-1; pending=9; jt=-1
	if bolt: bolt.reset()
	notice_t=0.
	origin=Vector3.ZERO; heading=0.; path_yaw_offset=0.0; anchor=0.; state="run"
	generate(12)
func at(distance_:float):
	return origin+Vector3(0,0,-TILE_SIZE*(distance_-anchor)).rotated(Vector3.UP,heading)
func generate(max_tiles:int=1):
	world.generate(p,heading,at,max_tiles)
func say(s):
	notice = str(s).replace(Book.PAGE, " ")
	notice_t = maxf(1.1, notice.length()/30.0 + 0.4)
func grant_dregs(amount: int):
	if amount <= 0:
		return
	dregs += amount
	dregs_popup = "+%d Dregs" % amount
	dregs_popup_t = 1.4
func spend_dregs(amount: int) -> bool:
	if amount < 0 or dregs < amount:
		return false
	dregs -= amount
	return true
func run_speed_multiplier() -> float:
	return 1.0 + minf(0.45, float(speed) * 0.12)
func attack_speed_multiplier() -> float:
	return 1.0 + minf(0.60, float(speed) * 0.15)
func cooldown_speed_multiplier() -> float:
	return 1.0 + minf(0.60, float(speed) * 0.12)
func stats_summary() -> String:
	var base := "HP %d/%d · ATK +%d · SPD %d · CHM %d · LCK %d" % [hp, maximum, bonus_damage, speed, charm, luck]
	return (base + " · GOD") if god_mode else base
func steps_taken() -> int:
	return int((p + step_distance_offset) * float(weapons.steps_per_tile))
func _roll_luck_bonus() -> int:
	return 1 if luck > 0 and randf() < minf(0.40, float(luck) * 0.10) else 0
func _roll_luck_dreg() -> int:
	return 1 if luck > 0 and randf() < minf(0.80, float(luck) * 0.20) else 0
func cooldown_fraction(i: int) -> float:
	if slots[i] in WEAPONS.crossbow.actions:
		var bow = weapons.rigs[slot_hands[i]]
		return bow.reload_remaining / maxf(0.001, bow.reload_duration)
	return cd[i] / maxf(0.01, slot_cooldown(i)) if cd[i] > 0 else 0.0

func slot_cooldown(slot_index: int) -> float:
	var action: String = slots[slot_index]
	var base: float = cam.action_cooldown(action) / cooldown_speed_multiplier()
	if equipped[0] == "greatsword": base *= cam.greatsword_cooldown_scale
	if equipped[0] in TWO_HANDED and not arm:
		return base * 1.6
	if prosthetic_arm and slot_hands[slot_index] == 1:
		return base * 1.45
	return base
func damage(n):
	if god_mode:
		shake = maxf(shake, 0.08)
		say("GODMODE")
		return
	audio.play("hurt")
	hp = 0 if travelers.crimson and n > 0 else hp - n; flash=.45; shake=.35
	if hp<=0:
		state="dead"
		release_shield(false)
		duck=0.0; duck_anim=0.0; duck_cd=0.0; duck_dir=0; duck_success=0.0
		regen_ticks=0
		regen_timer=0.0
		audio.play("death")
		audio.set_music_state("death")
		weapons.cue(&"death",arm)
		best=maxi(best,steps_taken())
		var save=ConfigFile.new()
		save.set_value("run","best",best)
		save.save("user://descent.cfg")
	else:
		weapons.cue(&"hurt",arm)
	if hp>0 and arm and hp<=cam.arm_loss_health:
		arm=false
		prosthetic_arm=false
		if shield_held and guard_hand == 1:
			release_shield(false)
		if guard_hand==1: guard=0.
		if parry_hand==1: parry=0.
		flash=.9; shake=.7; say(NOTICES.read("arm_lost"))
# Resolve direct contact once. Burn ticks go straight to hit() and cannot reapply themselves.
func weapon_hit(idx: int, amount: int, effect: String, kind: String, stun := 0.0):
	if not tiles.has(idx) or tiles[idx].dead: return
	var foe = tiles[idx].obj
	var beast: bool = foe.enemy_type == "beast"
	match effect:
		"Heavy":
			if kind == "branch":
				amount += cam.branch_bonus
				stun += cam.branch_stun
			else:
				amount += cam.heavy_bonus
				if randf() < cam.heavy_stun_chance:
					stun += cam.heavy_stun
		"Holy":
			if foe.enemy_type == "undead":
				amount += cam.holy_undead_bonus
		"Flaming":
			if kind == "tome":
				amount += cam.flaming_fireball_bonus
			elif beast:
				amount += 1
	if kind == "tome" and beast:
		amount *= 2
	if stun > 0.0 and foe.mode == "stun":
		stun = maxf(stun, foe.timer)
	hit(idx, amount, stun)
	if (kind == "tome" or effect == "Flaming") and foe.hp > 0 and not tiles[idx].dead:
		var tick_damage: int = cam.burn_tick_damage
		if kind == "tome" and effect == "Flaming":
			tick_damage += 1
		foe.apply_burn(cam.burn_ticks, cam.burn_interval, tick_damage * (2 if beast else 1))

func hand_hit(idx: int, hand: int, amount: int, stun := 0.0):
	weapon_hit(idx, amount, imbuements[hand], equipped[hand], stun)

func hit(idx,amount,stun=0.,is_burn:bool=false,is_poison:bool=false):
	if not tiles.has(idx) or tiles[idx].dead: return
	var t=tiles[idx]
	if t.obj.hp <= 0: return
	travelers.mark_target(idx)
	if not is_burn and not is_poison and amount > 0:
		if travelers.crimson:
			amount = amount * 3 if t.obj.is_boss else maxi(amount,t.obj.hp)
		travelers.on_strike(t)
	t.obj.take_hit(amount,stun,is_burn or is_poison)
	if amount > 0 or stun > 0:
		if is_burn or is_poison:
			if is_burn: audio.play("fire_hit")
			shake = maxf(shake, 0.07)
		else:
			audio.play_impact(t.obj)
			var hit_shake: float = 0.17 if (t.obj.hp <= 0 or amount >= 2 or stun > 0.0) else 0.12
			shake = maxf(shake, hit_shake)
			hit_stop_remaining = cam.hit_stop_duration
			if hit_stop_remaining > 0: weapons.set_playback_speed(0.0)
		if t.obj.hp > 0 and amount > 0:
			audio.play_enemy(t.obj, "damage")
			if int(t.obj.dregs_per_hit) > 0:
				grant_dregs(int(t.obj.dregs_per_hit))
	if t.obj.hp > 0 and t.obj.phase2_just_triggered:
		t.obj.phase2_just_triggered = false
		shake = maxf(shake, 0.65)
		flash = maxf(flash, 0.35)
		say(t.obj.phase2_notice)
		audio.play("break")
		audio.play_enemy(t.obj, "emerge")
	if t.obj.hp > 0 and t.obj.phase3_just_triggered:
		t.obj.phase3_just_triggered = false
		shake = maxf(shake, 0.78)
		flash = maxf(flash, 0.42)
		say(t.obj.phase3_notice)
		audio.play("break")
		audio.play_enemy(t.obj, "emerge")
	if t.obj.hp > 0 and t.obj.summon_just_defeated:
		t.obj.summon_just_defeated = false
		shake = maxf(shake, 0.36)
		flash = maxf(flash, 0.16)
		say(t.obj.summon_defeat_notice)
		if not audio.play_enemy(t.obj, "death"):
			audio.play("enemy_defeated")
	if t.obj.hp > 0 and t.obj.swarm_just_advanced:
		t.obj.swarm_just_advanced = false
		shake = maxf(shake, 0.36)
		flash = maxf(flash, 0.18)
		var rem: int = int(t.obj.swarm_remaining)
		say(NOTICES.read("last_larva") if rem == 1 else NOTICES.read("larvae", {"count":rem}))
		if not audio.play_enemy(t.obj, "death"):
			audio.play("enemy_defeated")
		audio.play_enemy(t.obj, "emerge")
	if t.obj.hp <= 0:
		t.obj.clear_burn()
		kills += 1
		if not audio.play_enemy(t.obj, "death"):
			audio.play("enemy_defeated")
		var kill_dregs: int = int(t.obj.dregs_reward) + _roll_luck_dreg() + (int(t.obj.dregs_per_hit) if amount > 0 else 0)
		grant_dregs(kill_dregs)
		travelers.settle(idx,true)
		if travelers.poison and not is_poison:
			damage(1)
			if state == "dead": return
		if t.obj.is_boss:
			audio.play("break")
			shake = maxf(shake, 0.55)
			flash = maxf(flash, 0.25)
			last_boss_name = str(t.obj.boss_name)
			last_boss_tile = idx
			if t.get("has_boss_pit", false) and not t.get("pit_open", false):
				t.pit_open = true
				if is_instance_valid(t.node) and t.node.has_method("reveal_boss_pit"):
					t.node.reveal_boss_pit()
				shake = maxf(shake, 0.65)
		var farewell: String = t.obj.pick_defeat_farewell()
		var is_undergloom_boss: bool = bool(t.obj.is_boss) and int(t.get("layer", active_layer)) >= 3
		if farewell.is_empty():
			t.dead = true; t.obj.hide()
			say(NOTICES.read("boss_felled", {"boss":t.obj.boss_name}) if t.obj.is_boss else NOTICES.read("slain"))
			if fight == idx: fight = -1
			if near == idx: near = -1
			if is_undergloom_boss:
				open_dev_end()
			elif t.obj.is_boss:
				open_boss_reward()
		else:
			t.obj.mode = "idle"
			t.obj.talking = true
			talk_enemy = idx
			dialogue = start_pages(farewell)
			dialogue_age = 0.0
			dialogue_wait = maxf(dialogue.length() / 30.0 + 1.2, 1.6)
			pending_dev_end = is_undergloom_boss
			pending_boss_reward = bool(t.obj.is_boss) and not is_undergloom_boss
			state = "defeat_farewell"
var dialogue := ""
var dialogue_age := 0.0
var dialogue_wait := 0.0
var talk_enemy := -1
const RETREAT_FADE_SECONDS := 0.7
var talk_spared := false

func begin_talk():
	if state == "talk":
		audio.play("ui_cancel")
		state = "run"
		return
	if state != "run" or fight < 0 or tiles[fight].obj.talked or not tiles[fight].obj.can_talk: return
	if travelers.special_talk(fight): return
	if shield_held:
		release_shield(false)
	audio.play("ui_hover")
	talk_enemy = fight
	var enemy = tiles[fight].obj
	dialogue = start_pages(enemy.dialogue_book.read("wounded_greeting" if enemy.was_attacked else "greeting"))
	dialogue_age = 0.0
	state = "talk"

func talk_choice(index: int):
	var enemy = tiles[talk_enemy].obj
	enemy.talked = true
	var chances: Vector3 = enemy.wounded_chances if enemy.was_attacked else enemy.talk_chances
	var base_chance: float = chances[index]
	var talk_chance: float = clampf(base_chance + float(charm) * (0.15 if base_chance > 0.0 else 0.08), 0.0, 0.95)
	talk_spared = randf() < talk_chance
	if talk_spared and index == 2 and enemy.enemy_type == "human":
		grant_dregs(randi_range(1, 2) + (1 if charm > 0 else 0) + _roll_luck_dreg())
	audio.play("talk_spared" if talk_spared else "ambush")
	dialogue = start_pages(enemy.talk_reply(index, talk_spared))
	dialogue_age = 0.0
	dialogue_wait = dialogue.length() / 30.0 + 1.5
	state = "talk_reply"

func release_slot(i: int):
	if shield_held and shield_slot == i:
		release_shield(true)

func release_shield(apply_cooldown: bool = true):
	if not shield_held:
		return
	var slot_idx: int = shield_slot
	shield_held = false
	shield_slot = -1
	guard = 0.0
	if apply_cooldown and slot_idx >= 0 and slot_idx < cd.size():
		cd[slot_idx] = slot_cooldown(slot_idx)
	weapons.set_shield_hold(guard_hand, false)

func act(i):
	if state == "talk":
		talk_choice(i)
		return
	if transitioning or state!="run" or hit_stop_remaining > 0 or cooldown_fraction(i)>0 or weapons.intro_stage > 0: return
	var id=slots[i]
	if id.is_empty() or (slot_hands[i] == 1 and not arm): return
	if id in ["Shield", "Brace"]:
		if id == "Brace" and weapons.rigs[0].busy(): return
		if shield_held and shield_slot == i:
			return
		if shield_held:
			release_shield(true)
		guard_hand = slot_hands[i]
		shield_held = true
		shield_slot = i
		guard = maxf(guard, 0.2)
		audio.play("shield_raise")
		weapons.set_shield_hold(guard_hand, true)
		return
	if shield_held and slot_hands[i] == guard_hand:
		release_shield(true)
		if equipped[guard_hand] in TWO_HANDED:
			weapons.rigs[guard_hand].hold_idle(5)
	weapons.active_hand = slot_hands[i]
	if id in ["Swing", "Crush", "Cleave", "Fire", "Heavy Bolt", "Fireball", "Mend"] and weapons.rigs[weapons.active_hand].busy():
		return
	match id:
		"Fire", "Heavy Bolt":
			weapons.rigs[weapons.active_hand].fire_crossbow(id == "Heavy Bolt", slot_cooldown(i), attack_speed_multiplier())
			return
		"Swing", "Crush", "Cleave": pass
		"Slash": pass
		"Sword Parry", "Shield Parry":
			parry_hand=slot_hands[i]
			parry_kind="shield" if (id == "Shield Parry" or equipped[parry_hand] == "shield") else "sword"
			parry=cam.parry_window
			audio.play("parry_swing")
		"Shield Bash":
			if fight<0: return
			pass
		"Fireball":
			if near<0 or projectile>=0: return
		"Mend": pass
		"Prayer":
			prayer_heal = cam.prayer_tick_healing + (cam.holy_prayer_bonus if imbuements[slot_hands[i]] == "Holy" else 0)
			regen_ticks = cam.prayer_ticks
			regen_timer = cam.prayer_interval
			say(NOTICES.read("blessed"))
		"Banish":
			if fight<0: return
			var foe=tiles[fight].obj
			if foe.enemy_type == "undead":
				if foe.is_boss:
					hand_hit(fight, slot_hands[i], 4 + bonus_damage, 0.9)
					say(NOTICES.read("shattered"))
				else:
					hand_hit(fight, slot_hands[i], maxi(foe.hp, 1))
					say(NOTICES.read("banished"))
				audio.play("banish")
			elif imbuements[slot_hands[i]] == "Holy" and foe.enemy_type in ["demon", "spirit"]:
				hand_hit(fight, slot_hands[i], 4 + bonus_damage, 0.9)
				audio.play("banish")
			else:
				say(NOTICES.read("no_effect"))
				audio.play("banish_fail")
	cd[i]=slot_cooldown(i)
	weapons.cue(StringName(id.to_lower().replace(" ","_")),arm)
	if id == "Prayer": audio.play("shrine")
func launch_bolt(hand: int, heavy: bool):
	var arrow := CROSSBOW_BOLT.instantiate() as Node3D
	$Interface/WorldViewport.add_child(arrow)
	var start: Vector3 = weapons.rigs[hand].loaded_bolt.global_position
	var destination: Vector3 = cam.global_position - cam.global_basis.z * 10.0
	var target = null
	if near >= 0 and tiles.has(near) and not tiles[near].dead:
		target = tiles[near].obj
		destination = target.global_position + Vector3.UP * 1.1
	arrow.global_position = start
	arrow.look_at(destination)
	arrow.scale = Vector3(2.5, 2.5, 1.6) if heavy else Vector3(1.6, 1.6, 1.25)
	if arrow.has_method("set_style"):
		var imbue_id: int = {"Flaming": 1, "Holy": 2, "Heavy": 3}.get(imbuements[hand], 0)
		arrow.set_style(bilinear_filtering, visual_mode == VisualMode.INK_1BIT, imbue_id)
	flying_bolts.append({"node": arrow, "start": start, "end": destination, "index": near,
		"target": target, "effect": imbuements[hand], "heavy": heavy, "progress": 0.0})
	audio.play("heavy_release" if heavy else "bolt_release")

func advance_bolts(dt: float):
	for i in range(flying_bolts.size() - 1, -1, -1):
		var shot := flying_bolts[i]
		shot.progress += dt / (0.34 if shot.heavy else 0.22)
		shot.node.global_position = shot.start.lerp(shot.end, minf(shot.progress, 1.0))
		if shot.progress < 1.0: continue
		shot.node.queue_free()
		flying_bolts.remove_at(i)
		if is_instance_valid(shot.target) and tiles.has(shot.index) and tiles[shot.index].obj == shot.target and not tiles[shot.index].dead:
			var stun: float = cam.heavy_bolt_stun if shot.heavy else 0.0
			weapon_hit(shot.index, (4 if shot.heavy else 2) + bonus_damage + _roll_luck_bonus(), shot.effect, "crossbow", stun)

func clear_bolts():
	for shot in flying_bolts:
		shot.node.queue_free()
	flying_bolts.clear()

func resolve_weapon_strike(action: StringName, hand: int):
	if hand == 1 and not arm: return
	if state != "run": return
	match action:
		&"fireball":
			if near >= 0 and projectile < 0:
				projectile = near
				projectile_hand = hand
				projectile_imbue = imbuements[hand]
				bolt.visual.scale = bolt.base_visual_scale * (cam.flaming_fireball_scale if projectile_imbue == "Flaming" else 1.0)
				flight = cam.flight_duration
				audio.play("cast")
			return
		&"mend":
			hp = mini(maximum, hp + cam.flask_healing)
			say(NOTICES.read("mended"))
			audio.play("mend")
			return
		&"fire", &"heavy_bolt":
			launch_bolt(hand, action == &"heavy_bolt")
			return
	if fight < 0 or not tiles.has(fight) or tiles[fight].dead: return
	match action:
		&"swing":
			if equipped[hand] == "branch": audio.play("branch_hit")
			hand_hit(fight, hand, 2 + bonus_damage + _roll_luck_bonus())
		&"cleave":
			hand_hit(fight, hand, 3 + bonus_damage)
		&"crush":
			audio.play("crush_hit")
			hand_hit(fight, hand, 3 + bonus_damage, cam.crush_stun)
		&"sword":
			slash = .18
			var crit: int = _roll_luck_bonus()
			hand_hit(fight, hand, cam.sword_damage + bonus_damage + crit)
			if crit > 0:
				say(NOTICES.read("critical"))
		&"shield_bash":
			bash = .2
			hand_hit(fight, hand, randi_range(0, cam.bash_max_damage), cam.bash_stun)

func try_duck(dir: int = 0) -> bool:
	if transitioning or paused or state != "run" or fight < 0 or hit_stop_remaining > 0 or weapons.intro_stage > 0:
		return false
	if duck_cd > 0.0 or duck_anim > 0.0:
		return false
	if shield_held:
		release_shield(true)
	duck_dir = clampi(dir, -1, 1)
	duck = cam.duck_window
	duck_anim = cam.duck_duration
	duck_cd = cam.duck_cooldown / cooldown_speed_multiplier()
	guard = 0.0
	audio.play("dodge")
	return true

func combat(enemy,dt):
	var did_attack: bool = enemy.advance_attack(dt,p)
	if enemy.transform_just_triggered:
		enemy.transform_just_triggered = false
		shake = maxf(shake, 0.45)
		flash = maxf(flash, 0.22)
		say(enemy.transform_notice)
		audio.play("break")
		audio.play_enemy(enemy, "emerge")
	if enemy.summon_just_triggered:
		enemy.summon_just_triggered = false
		shake = maxf(shake, 0.38)
		flash = maxf(flash, 0.14)
		say(enemy.summon_notice)
		audio.play("ambush")
		audio.play_enemy(enemy, "emerge")
	if not did_attack: return
	if parry>0:
		success=.3
		shake = maxf(shake, 0.15)
		say(NOTICES.read("parry"))
		audio.play("shield_parry" if parry_kind == "shield" else "parry")
		weapons.cue(&"parry_success",arm)
		if imbuements[parry_hand].is_empty():
			enemy.mode = "stun"
			enemy.timer = cam.parry_stun
		else:
			hand_hit(fight, parry_hand, 1, cam.parry_stun)
	elif duck > 0.0:
		duck = 0.0
		duck_success = 0.26
		shake = maxf(shake, 0.08)
		say(NOTICES.read("ducked") if duck_dir == 0 else NOTICES.read("evaded"))
		audio.play("dodge_success")
	elif guard>0:
		if enemy.fast_unblockable:
			release_shield(true)
			guard=0.; say(NOTICES.read("unblockable")); audio.play("break"); damage(enemy.heavy_damage)
			if hp>0: weapons.cue(&"guard_broken",arm)
		elif enemy.heavy:
			release_shield(true)
			guard=0.; say(NOTICES.read("guard_broken")); audio.play("break"); damage(1)
			if hp>0: weapons.cue(&"guard_broken",arm)
		else:
			release_shield(true)
			shake=.12; say(NOTICES.read("blocked")); audio.play("block")
			if not imbuements[guard_hand].is_empty():
				hand_hit(fight, guard_hand, 1)
	else:
		damage(enemy.heavy_damage if enemy.heavy else enemy.light_damage)
func decide_treasure(open:bool):
	if state!="treasure": return
	var idx: int = treasure_index
	var chest=tiles[idx]
	chest.dead=true
	chest.obj.hide()
	treasure_index=-1
	state="run"
	if not open:
		audio.play("ui_cancel")
		return
	var ambush_chance: float = maxf(0.02, float(chest.obj.ambush_chance) - float(luck) * 0.04)
	var ambush_scene: PackedScene = world.pick_chest_ambush(int(chest.get("layer", active_layer)), int(chest.get("sub_biome", 0)))
	if ambush_scene != null and randf() < ambush_chance:
		audio.play("chest_ambush")
		audio.play("break")
		audio.play_monster_sound("bat", "heavy_attack", 1.1)
		var prev_x: float = chest.obj.position.x if is_instance_valid(chest.obj) else 0.0
		chest.obj.queue_free()
		chest.obj = ambush_scene.instantiate()
		chest.obj.position.x = prev_x
		chest.node.add_child(chest.obj)
		PsxMaterial.sync_illustrations(chest.obj, bilinear_filtering)
		chest.obj.start_encounter(p)
		chest.kind = "foe"
		chest.dead = false
		fight = idx
		near = idx
		shake = maxf(shake, 0.48)
		flash = maxf(flash, 0.30)
		say(NOTICES.read("ambush"))
		return
	audio.play("chest")
	var chest_reward_roll: float = randf()
	var prosthetic_chance: float = float(chest.obj.prosthetic_chance) if not arm else 0.0
	if chest_reward_roll < prosthetic_chance:
		offered_weapon = "prosthetic"
		offer = "Iron Prosthetic"
		offer_from_chest = true
		pending_merchant_item = -1
		state = "prosthetic_offer"
		return
	if chest_reward_roll < prosthetic_chance + float(chest.obj.heal_chance):
		offered_weapon = "wraps"
		offered_heal_amount = chest.obj.heal_amount
		offer = "Worn Wraps"
		offer_from_chest = true
		pending_merchant_item = -1
		state = "wraps_offer"
		return
	_offer_weapon(chest.obj.roll_weapon())
	offer_from_chest = true
	pending_merchant_item = -1
	state = "weapon_offer"

func weapon_actions(kind: String = "") -> Array:
	var key := offered_weapon if kind.is_empty() else kind
	return WEAPONS.get(key, WEAPONS["sword"]).actions

func offered_imbue() -> String:
	return IMBUE_SOURCES.get(offered_weapon, "")

func can_imbue(hand: int) -> bool:
	return hand in [0, 1] and (hand == 0 or arm) and not equipped[hand].is_empty() and imbuements[hand].is_empty()

func set_imbuement(hand: int, effect: String):
	imbuements[hand] = effect
	weapons.rigs[hand].set_imbuement(effect)

func finish_weapon_pickup():
	travelers.clear_offer()
	offer_from_chest = false
	if pending_merchant_item >= 0 and active_merchant:
		pending_merchant_item = -1
		merchant_bought_anything = true
		set_merchant_line(active_merchant.pick_buy_line())
		state = "merchant_shop"
	else:
		state = "run"

func cancel_weapon_purchase():
	var bought: Dictionary = active_merchant.stock[pending_merchant_item]
	dregs += int(bought["cost"])
	bought["sold"] = false
	pending_merchant_item = -1
	state = "merchant_shop"

func begin_weapon_assignment():
	if offered_weapon in TWO_HANDED and travelers.hand_locked(0):
		audio.play("ui_cancel")
		return
	if offered_weapon not in TWO_HANDED:
		state = "weapon_hand"
		return
	_start_slot_picker(0)

func _start_slot_picker(hand: int):
	if travelers.hand_locked(hand) or (hand == 1 and not arm): return
	selected_hand = hand
	state = "weapon_actions"
	ui.start_slot_picker(hand, offered_weapon in TWO_HANDED or equipped[0] in TWO_HANDED)

func cancel_slot_picker():
	if state != "weapon_actions": return
	audio.play("ui_cancel")
	state = "weapon_offer" if offered_weapon in TWO_HANDED else "weapon_hand"
	ui.refresh()

func accept_slot_picker(layout: Array, owners: Array, origins: Array):
	if travelers.hand_locked(selected_hand): return
	if state != "weapon_actions": return
	var next_cd := [0.0, 0.0, 0.0]
	for i in 3:
		if origins[i] >= 0: next_cd[i] = cd[origins[i]]
	slots = layout
	slot_hands = owners
	cd = next_cd
	if offered_weapon in TWO_HANDED or equipped[0] in TWO_HANDED:
		equipped = ["", ""]
		set_imbuement(1 - selected_hand, "")
	set_imbuement(selected_hand, "")
	equipped[selected_hand] = offered_weapon
	weapons.configure(equipped, selected_hand, offered_model)
	if travelers.gift == "curse":
		travelers.cursed[selected_hand] = true
		var enchantment: String = IMBUE_SOURCES.values().pick_random()
		set_imbuement(selected_hand,enchantment)
		say(NOTICES.read("cursed", {"effect":enchantment}))
	audio.play("relic")
	finish_weapon_pickup()
	ui.refresh()

func pickup_choice(index: int):
	match state:
		"wraps_offer":
			if index == 0:
				if hp >= maximum:
					audio.play("ui_cancel")
					say(NOTICES.read("full_health"))
					return
				var healed: int = mini(maximum, hp + offered_heal_amount) - hp
				hp += healed
				say(NOTICES.read("healed", {"amount":healed}))
				audio.play("heal")
			else:
				audio.play("ui_cancel")
				var scrap_dregs: int = 2 + _roll_luck_dreg()
				grant_dregs(scrap_dregs)
				say(NOTICES.read("scrap_reward", {"amount":scrap_dregs}))
			offer_from_chest = false
			state = "run"
		"prosthetic_offer":
			if index == 0:
				arm = true
				prosthetic_arm = true
				say(NOTICES.read("prosthetic"))
				audio.play("relic")
			else:
				audio.play("ui_cancel")
				var scrap_dregs: int = 2 + _roll_luck_dreg()
				grant_dregs(scrap_dregs)
				say(NOTICES.read("scrap_reward", {"amount":scrap_dregs}))
			offer_from_chest = false
			state = "run"
		"weapon_offer":
			var has_effect := not offered_imbue().is_empty()
			if index == 0:
				audio.play("ui_hover")
				begin_weapon_assignment()
			elif has_effect and index == 1:
				if not (can_imbue(0) or can_imbue(1)): return
				audio.play("ui_hover")
				state = "weapon_imbue"
			elif index == (2 if has_effect else 1):
				audio.play("ui_cancel")
				if pending_merchant_item >= 0:
					cancel_weapon_purchase()
					return
				if offer_from_chest:
					grant_dregs(2 + _roll_luck_dreg())
					say(NOTICES.read("scrapped"))
				offer_from_chest = false
				travelers.clear_offer()
				state = "run"
		"weapon_imbue":
			if index == -1:
				audio.play("ui_cancel")
				state = "weapon_offer"
				return
			var effect := offered_imbue()
			if effect.is_empty() or not can_imbue(index): return
			set_imbuement(index, effect)
			audio.play({"Flaming": "cast", "Holy": "shrine", "Heavy": "crush_hit"}[effect])
			say(NOTICES.read("imbued", {"weapon":held_weapon_name(index), "effect":effect}))
			finish_weapon_pickup()
		"weapon_hand":
			if index < 0:
				audio.play("ui_cancel")
				if pending_merchant_item >= 0 and offered_imbue().is_empty():
					cancel_weapon_purchase()
				else:
					state = "weapon_offer"
				return
			if index == 1 and not arm: return
			audio.play("ui_hover")
			_start_slot_picker(index)

func set_merchant_line(text: String):
	merchant_line = start_pages(text)
	merchant_line_age = 0.0

func open_merchant(tile_idx: int):
	travelers.mark_target(tile_idx)
	if shield_held:
		release_shield(false)
	merchant_index = tile_idx
	active_merchant = tiles[tile_idx].obj
	active_merchant.roll_stock(not arm)
	merchant_bought_anything = false
	merchant_turns_hostile = false
	merchant_farewell_wait = 0.0
	set_merchant_line(active_merchant.pick_greeting())
	if active_merchant.voice_profile != "none":
		audio.play_npc_bark(active_merchant.voice_profile, active_merchant.voice_pitch)
	pending_merchant_item = -1
	state = "merchant"

func merchant_option(slot_idx: int):
	if state == "visitor":
		travelers.pick(slot_idx)
		return
	if state == "merchant":
		if slot_idx == 0:
			merchant_open_shop()
		elif slot_idx == 1:
			merchant_open_talk()
	elif state == "merchant_shop":
		buy_merchant_item(slot_idx)
	elif state == "merchant_talk":
		if slot_idx == 0:
			merchant_ask()
		elif slot_idx == 1:
			threaten_merchant()

func merchant_open_shop():
	if state != "merchant" or active_merchant == null:
		return
	audio.play("ui_hover")
	state = "merchant_shop"

func merchant_open_talk():
	if state != "merchant" or active_merchant == null:
		return
	set_merchant_line(active_merchant.pick_talk_line())
	audio.play("ui_hover")
	state = "merchant_talk"

func merchant_ask():
	if state != "merchant_talk" or active_merchant == null:
		return
	set_merchant_line(active_merchant.pick_talk_line())
	audio.play("ui_hover")

func merchant_back_or_leave():
	if state in ["merchant_shop", "merchant_talk"]:
		audio.play("ui_cancel")
		state = "merchant"
	else:
		leave_merchant()

func threaten_merchant():
	if state != "merchant_talk" or merchant_index < 0 or not tiles.has(merchant_index):
		return
	var threat_say: String = active_merchant.dialogue_book.read("threaten_line").format({"weapon":held_weapon_name(0), "hp":hp, "dregs":dregs})
	if active_merchant != null and active_merchant.flees_when_threatened:
		travelers.settle(merchant_index,false)
		set_merchant_line(threat_say)
		merchant_farewell_wait = maxf(merchant_line.length() / 30.0 + 0.75, 1.0)
		audio.play("dodge")
		say(NOTICES.read("fled", {"merchant":active_merchant.merchant_name}))
		state = "merchant_farewell"
		return
	if threat_say.contains(Book.PAGE) or threat_say.begins_with("@"):
		set_merchant_line(threat_say)
		merchant_farewell_wait = merchant_line.length()/30.0 + 1.0
		merchant_turns_hostile = true
		state = "merchant_farewell"
		return
	start_merchant_fight(threat_say)

func start_merchant_fight(threat_say: String):
	merchant_turns_hostile = false
	var tile = tiles[merchant_index]
	var hostile_res: PackedScene = active_merchant.hostile_scene if (active_merchant != null and active_merchant.hostile_scene != null) else PROPHET_ENEMY_SCENE
	var prev_x: float = tile.obj.position.x if is_instance_valid(tile.obj) else 0.0
	if is_instance_valid(tile.obj):
		tile.obj.queue_free()
	var foe = hostile_res.instantiate()
	foe.position.x = prev_x
	tile.node.add_child(foe)
	PsxMaterial.sync_illustrations(foe, bilinear_filtering)
	foe.start_encounter(p)
	foe.talked = true
	foe.provoke()
	var light_marker := Marker3D.new()
	light_marker.name = "LightSource"
	light_marker.position = Vector3(0.0, 1.9, -0.95)
	light_marker.add_to_group("torch_sources")
	foe.add_child(light_marker)
	tile.node.light_markers.append(light_marker)
	tile.obj = foe
	tile.kind = "foe"
	tile.dead = false
	near = merchant_index
	fight = merchant_index
	merchant_index = -1
	active_merchant = null
	pending_merchant_item = -1
	light_dirty = true
	audio.play("ambush")
	audio.play_enemy(foe, "emerge")
	if not threat_say.is_empty(): say(threat_say)
	state = "run"

func buy_merchant_item(slot_idx: int):
	if state != "merchant_shop" or active_merchant == null:
		return
	if slot_idx < 0 or slot_idx >= active_merchant.stock.size():
		return
	var item: Dictionary = active_merchant.stock[slot_idx]
	if item.get("sold", false):
		return
	if item["kind"] == "supply":
		if item["supply_id"] == "prosthetic" and arm:
			set_merchant_line(active_merchant.dialogue_book.read("intact_arm_line"))
			audio.play("ui_cancel")
			return
		if item["supply_id"] == "heal" and hp >= maximum:
			set_merchant_line(active_merchant.dialogue_book.read("full_hp_line"))
			audio.play("ui_cancel")
			return
	var cost := int(item["cost"])
	if not spend_dregs(cost):
		set_merchant_line(active_merchant.pick_broke_line())
		audio.play("ui_cancel")
		return
	item["sold"] = true
	if item["kind"] == "weapon":
		pending_merchant_item = slot_idx
		_offer_weapon(item["weapon_kind"], item)
		offer_from_chest = false
		audio.play("choice")
		if offered_imbue().is_empty():
			begin_weapon_assignment()
		else:
			state = "weapon_offer"
		return
	match item["supply_id"]:
		"heal":
			hp = mini(maximum, hp + 2)
			say(NOTICES.read("purchased_heal"))
			audio.play("heal")
		"prosthetic":
			arm = true
			prosthetic_arm = true
			say(NOTICES.read("prosthetic"))
			audio.play("relic")
		"max_hp":
			maximum += 1
			hp = mini(maximum, hp + 1)
			say(NOTICES.read("vitality"))
			audio.play("shrine")
		"whetstone":
			bonus_damage += 1
			say(NOTICES.read("attack"))
			audio.play("relic")
		"charm":
			charm += 1
			say(NOTICES.read("charm"))
			audio.play("relic")
		"luck":
			luck += 1
			say(NOTICES.read("luck"))
			audio.play("relic")
		"speed":
			speed += 1
			say(NOTICES.read("speed"))
			audio.play("relic")
	merchant_bought_anything = true
	set_merchant_line(active_merchant.pick_buy_line())

func leave_merchant():
	travelers.settle(merchant_index,false)
	if active_merchant != null and merchant_index >= 0 and tiles.has(merchant_index):
		set_merchant_line(active_merchant.pick_leave_line(merchant_bought_anything))
		merchant_farewell_wait = maxf(merchant_line.length() / 30.0 + 0.95, 1.25)
		audio.play("ui_hover" if merchant_bought_anything else "ui_cancel")
		state = "merchant_farewell"
		return
	if merchant_index >= 0 and tiles.has(merchant_index):
		tiles[merchant_index].dead = true
		if is_instance_valid(tiles[merchant_index].obj):
			tiles[merchant_index].obj.hide()
	merchant_index = -1
	active_merchant = null
	pending_merchant_item = -1
	audio.play("ui_cancel")
	state = "run"

func _dev_warp(layer_idx: int, mode: String, show_card: bool):
	clear_bolts()
	if transitioning or state in ["title", "dead", "dev_end"]:
		return
	paused = false
	shield_held = false
	shield_slot = -1
	weapons.set_playback_speed(movement_scale * attack_speed_multiplier())
	clear_outgoing_corridor(true)
	fight = -1; near = -1; projectile = -1; jt = -1; pending = 9
	if bolt: bolt.reset()
	duck = 0.0; duck_anim = 0.0; duck_cd = 0.0; duck_dir = 0; duck_success = 0.0
	treasure_index = -1; merchant_index = -1; active_merchant = null; pending_merchant_item = -1
	last_boss_leadup_tile = -1; last_boss_tile = -1; pending_boss_reward = false; pending_dev_end = false; pit_jump_t = 0.0; pit_landed = false
	step_distance_offset = 0.0
	p = 0.0; origin = Vector3.ZERO; heading = 0.0; path_yaw_offset = 0.0; anchor = 0.0; light_dirty = true
	_last_light_p = -999.0; _last_light_yaw = -999.0
	world.reset_to_layer(layer_idx, mode)
	generate(12)
	active_layer = 3 if mode == "mushroom" else layer_idx
	layer_mood = float(active_layer)
	RenderingServer.global_shader_parameter_set("layer_mood", layer_mood)
	if audio:
		audio.set_layer_audio(active_layer)
	state = "run"
	if show_card:
		show_layer_card(active_layer)
	elif ui:
		ui.refresh()

func dev_warp_layer(layer_idx: int):
	_dev_warp(layer_idx, "start", true)

func dev_warp_mushroom():
	dev_warp_layer(3)

func dev_warp_boss():
	if transitioning or state in ["title", "dead", "dev_end"]:
		return
	_dev_warp(active_layer, "boss", false)
	say("DEV: Boss ahead")

func dev_warp_merchant():
	if transitioning or state in ["title", "dead", "dev_end"]:
		return
	_dev_warp(active_layer, "merchant", false)
	say("DEV: Merchant ahead")

func dev_open_boss_reward():
	if transitioning or state in ["title", "dead", "dev_end"]:
		return
	paused = false
	shield_held = false
	shield_slot = -1
	weapons.set_playback_speed(movement_scale * attack_speed_multiplier())
	if last_boss_name.is_empty():
		last_boss_name = "DEV RESPITE"
	open_boss_reward()

func dev_boost():
	if transitioning or state in ["title", "dead", "dev_end"]:
		return
	paused = false
	shield_held = false
	shield_slot = -1
	weapons.set_playback_speed(movement_scale * attack_speed_multiplier())
	arm = true
	hp = maximum
	grant_dregs(20)
	if audio:
		audio.play("heal")
	say("DEV: Full HP + 20 Dregs")
	if ui:
		ui.refresh()

func dev_toggle_god_mode():
	god_mode = not god_mode
	if god_mode:
		arm = true
		hp = maximum
		flash = 0.0
	if audio:
		audio.play("shrine" if god_mode else "ui_cancel")
	say("DEV: Godmode ON" if god_mode else "DEV: Godmode OFF")
	if ui:
		ui.refresh()

func dev_offer_item(kind: String):
	if transitioning or state in ["title", "dead", "dev_end", "pit_jump"]:
		return
	paused = false
	if shield_held:
		release_shield(false)
	weapons.set_playback_speed(movement_scale * attack_speed_multiplier())
	offer_from_chest = true
	pending_merchant_item = -1
	if audio:
		audio.play("chest")
	if kind == "wraps":
		offered_weapon = "wraps"
		offered_heal_amount = 2
		offer = "Worn Wraps"
		state = "wraps_offer"
	elif kind == "prosthetic":
		offered_weapon = "prosthetic"
		offer = "Iron Prosthetic"
		state = "prosthetic_offer"
	else:
		_offer_weapon(kind if WEAPONS.has(kind) else "sword")
		state = "weapon_offer"
	if ui:
		ui.refresh()

func show_layer_card(layer_idx: int):
	active_layer = layer_idx
	layer_card_layer = layer_idx
	layer_card_timer = layer_card_duration
	if audio:
		audio.set_layer_audio(layer_idx)
		audio.play("layer_card")
	if ui:
		ui.refresh()

func open_boss_reward():
	if shield_held:
		release_shield(false)
	audio.play("shrine")
	state = "boss_reward"
	if ui:
		ui.refresh()

func open_dev_end():
	if shield_held:
		release_shield(false)
	pending_dev_end = false
	pending_boss_reward = false
	duck = 0.0; duck_anim = 0.0; duck_cd = 0.0; duck_dir = 0; duck_success = 0.0
	regen_ticks = 0
	regen_timer = 0.0
	best = maxi(best, steps_taken())
	var save := ConfigFile.new()
	save.set_value("run", "best", best)
	save.save("user://descent.cfg")
	state = "dev_end"
	if audio:
		audio.play("layer_card")
		audio.set_music_state("victory")
	if ui:
		ui.refresh()

func boss_reward_back():
	if state in ["boss_stat_might", "boss_stat_guile"]:
		audio.play("ui_cancel")
		state = "boss_reward"
		if ui:
			ui.refresh()

func boss_reward_option(slot_idx: int):
	match state:
		"boss_reward":
			if slot_idx == 0:
				audio.play("ui_hover")
				state = "boss_stat_might"
			elif slot_idx == 1:
				audio.play("ui_hover")
				state = "boss_stat_guile"
			elif slot_idx == 2:
				if hp >= maximum:
					audio.play("ui_cancel")
					say(NOTICES.read("full_health"))
					return
				hp = maximum
				audio.play("heal")
				audio.play("shrine")
				say(NOTICES.read("rest"))
				state = "run"
		"boss_stat_might":
			if slot_idx == 0:
				bonus_damage += 1
				say(NOTICES.read("gift_attack"))
			elif slot_idx == 1:
				maximum += 1
				hp = mini(maximum, hp + 1)
				say(NOTICES.read("gift_vitality"))
			elif slot_idx == 2:
				speed += 1
				say(NOTICES.read("gift_speed"))
			else:
				return
			audio.play("relic")
			state = "run"
		"boss_stat_guile":
			if slot_idx == 0:
				charm += 1
				say(NOTICES.read("gift_charm"))
			elif slot_idx == 1:
				luck += 1
				say(NOTICES.read("gift_luck"))
			else:
				return
			audio.play("relic")
			state = "run"
		_:
			return
	if ui:
		ui.refresh()

func replace_slot(i):
	pickup_choice(i)

func choices():
	if state=="run" and jt>=0 and fight<0 and jt+1-p<3:
		for k in range(int(p) + 1, jt):
			var blocker = tiles.get(k)
			if blocker and blocker.terrain == "door" and float(k) - p > 0.2:
				return []
		return tiles[jt].paths.keys()
	return []
func choose(d):
	if d in choices() and pending != d:
		pending = d
		audio.play("ui_hover")
func junction_time_scale() -> float:
	if state == "run" and near < 0 and pending == 9 and choices().size() > 1:
		return 0.28
	return 1.0

func advance(dt):
	near=-1; jt=-1
	for n in range(int(p),int(p)+4):
		if not tiles.has(n): break
		var t=tiles[n]
		if t.paths.size() and not t.done: jt=n; break
		if t.kind == "visitor" and not t.dead: break
		if near<0 and t.kind=="foe" and not t.dead: near=n
	if jt>=0 and tiles[jt].paths.size()==1:
		pending=tiles[jt].paths.keys()[0]
	var slow := junction_time_scale()
	movement_scale = slow
	audio.set_playback_speed(slow)
	var previous_position: float = p
	p += dt * cam.walking_speed * run_speed_multiplier() * slow
	var cur_tile_idx: int = int(p)
	if tiles.has(cur_tile_idx):
		var cur_t = tiles[cur_tile_idx]
		var tile_layer: int = int(cur_t.get("layer", active_layer))
		var target_mood: float = float(tile_layer)
		if cur_t.get("layer_transition", false):
			var prog: float = float(cur_t.get("transition_progress", 0.0))
			var from_l: float = float(int(cur_t.get("transition_from", maxi(0, tile_layer - 1))))
			var to_l: float = float(int(cur_t.get("transition_to", tile_layer)))
			target_mood = lerpf(from_l, to_l, clampf(prog, 0.0, 1.0))
		if absf(layer_mood - target_mood) > 0.002:
			layer_mood = move_toward(layer_mood, target_mood, dt * 1.1)
			RenderingServer.global_shader_parameter_set("layer_mood", layer_mood)
		var arrived: int = int(cur_t.get("layer_arrival", -1))
		if arrived >= 0 and fight < 0:
			cur_t.layer_arrival = -1
			layer_mood = float(arrived)
			RenderingServer.global_shader_parameter_set("layer_mood", layer_mood)
			show_layer_card(arrived)
	if state == "run" and fight < 0:
		for pit_candidate in [int(round(p)), int(p) + 1]:
			if tiles.has(pit_candidate) and bool(tiles[pit_candidate].get("pit_open", false)) and p >= float(pit_candidate) - 0.16:
				state = "pit_jump"
				pit_jump_t = 0.0
				pit_jump_start = cam.position
				pit_jump_yaw = heading + path_yaw_offset
				pit_target_layer = int(tiles[pit_candidate].get("pit_target_layer", 3))
				pit_landed = false
				audio.play("dodge")
				say(PATHS.read("descent"))
				return
	if fight < 0 and cur_tile_idx != last_boss_leadup_tile and tiles.has(cur_tile_idx):
		var cur_tile = tiles[cur_tile_idx]
		if cur_tile.get("boss_leadup", false):
			last_boss_leadup_tile = cur_tile_idx
			var lead_step: int = int(cur_tile.get("boss_leadup_step", -1))
			var lead_layer: int = int(cur_tile.get("layer", 0))
			var in_sump: bool = lead_layer == 1
			var in_underwood: bool = lead_layer == 2
			var in_undergloom: bool = lead_layer >= 3
			if lead_step == 0:
				if in_undergloom:
					say(PATHS.read("undergloom_first"))
					audio.play_monster_sound("ghost", "emerge", 0.76)
				elif in_underwood:
					say(PATHS.read("underwood_first"))
					audio.play_monster_sound("behemoth", "step", 0.62)
				else:
					say(PATHS.read("sump_first") if in_sump else PATHS.read("gaol_first"))
					audio.play_monster_sound("behemoth", "step", 0.66 if in_sump else 0.78)
				shake = maxf(shake, 0.24)
			elif lead_step == 2:
				if in_undergloom:
					say(PATHS.read("undergloom_second"))
					audio.play_monster_sound("ghost", "emerge", 0.72)
				elif in_underwood:
					say(PATHS.read("underwood_second"))
					audio.play_monster_sound("behemoth", "step", 0.58)
				else:
					say(PATHS.read("sump_second") if in_sump else PATHS.read("gaol_second"))
					audio.play_monster_sound("behemoth", "step", 0.62 if in_sump else 0.74)
				shake = maxf(shake, 0.28)
			elif lead_step == 4:
				if in_undergloom:
					say(PATHS.read("undergloom_third"))
					audio.play_monster_sound("ghost", "emerge", 0.68)
				else:
					audio.play_monster_sound("behemoth", "step", 0.56 if in_underwood else (0.58 if in_sump else 0.70))
				shake = maxf(shake, 0.34)
	var foe_range: float = enemy_encounter_range
	if near >= 0:
		var near_foe = tiles[near].obj
		if "encounter_range_override" in near_foe and float(near_foe.encounter_range_override) > 0.0:
			foe_range = float(near_foe.encounter_range_override)
	var encounter_position: float = near - foe_range
	if near>=0: p=minf(p,maxf(previous_position,encounter_position))
	if jt>=0 and pending!=0: p=minf(p,jt+.5)
	var prev_fight: int = fight
	fight=near if near>=0 and p>=encounter_position-0.001 else -1
	if prev_fight < 0 and fight >= 0:
		travelers.mark_target(fight)
		if not audio.play_enemy(tiles[fight].obj, "emerge"):
			audio.play("combat_start")
	if fight>=0:
		var foe = tiles[fight]
		if foe.get("visitor","") != "ogre" or foe.obj.was_attacked:
			combat(foe.obj,dt)
	if jt>=0 and near<0 and p>=jt+.5:
		if pending==9: pending=tiles[jt].paths.keys().pick_random()
		var t=tiles[jt]
		travelers.follow(jt,pending)
		t.done=true
		if pending!=0:
			state="turn"; turn_dir=pending; turn_t=0.; turn_center=t.node.position
			turn_entry_heading=heading
			t.node.get_node("Passage%d"%pending).queue_free()
			world.branch(jt,t.paths[pending],outgoing_corridor)
			turn_to=turn_center+Vector3(pending*JUNCTION_HALF_WIDTH,0,0).rotated(Vector3.UP,heading)
			origin=turn_to; anchor=jt+1.; heading-=pending*PI/2; p=anchor
			generate(1)
		pending=9; jt=-1
	var ahead=int(p+.60)
	if state=="run" and fight<0 and tiles.has(ahead):
		var chest=tiles[ahead]
		if chest.kind=="relic" and not chest.dead:
			if shield_held:
				release_shield(false)
			treasure_index=ahead
			state="treasure"
		elif chest.kind=="visitor" and not chest.dead:
			travelers.arrive(ahead)
		elif chest.kind=="merchant" and not chest.dead:
			open_merchant(ahead)
	if tiles.has(int(p)) and p>=int(p)+.5:
		var t=tiles[int(p)]
		if not t.dead and t.kind=="shrine":
			t.dead=true
			t.obj.hide()
			hp=mini(maximum,hp+t.obj.healing)
			say(t.obj.message)
			audio.play("heal")
	generate(1)
	for k in tiles.keys():
		if k < int(p) - 2:
			world.retire_tile(k)
			light_dirty = true
func _process(delta):
	if paused: return
	if state == "visitor": travelers.age += delta
	if state in ["merchant", "merchant_shop", "merchant_talk", "merchant_farewell"]:
		merchant_line_age += delta
		if state == "merchant_farewell" and not paging():
			merchant_farewell_wait -= delta
			if merchant_turns_hostile and merchant_farewell_wait <= 0.0:
				start_merchant_fight("")
				return
			if not merchant_turns_hostile and active_merchant != null and merchant_farewell_wait < RETREAT_FADE_SECONDS:
				var fade := clampf(1.0 - merchant_farewell_wait / RETREAT_FADE_SECONDS, 0.0, 1.0)
				if active_merchant.sprite and active_merchant.sprite.material_override:
					active_merchant.sprite.material_override.set_shader_parameter("retreat_fade", fade)
				if fade > 0.35:
					var lc: Node3D = active_merchant.get_node_or_null("LeftCandle")
					var rc: Node3D = active_merchant.get_node_or_null("RightCandle")
					if lc: lc.hide()
					if rc: rc.hide()
			if merchant_farewell_wait <= 0.0:
				if merchant_index >= 0 and tiles.has(merchant_index):
					tiles[merchant_index].dead = true
					if is_instance_valid(tiles[merchant_index].obj):
						tiles[merchant_index].obj.hide()
				merchant_index = -1
				active_merchant = null
				pending_merchant_item = -1
				state = "run"
	if state in ["talk", "talk_reply"]:
		dialogue_age += delta
		if state == "talk_reply" and not paging():
			dialogue_wait -= delta
			if talk_spared and dialogue_wait < RETREAT_FADE_SECONDS:
				var retreating = tiles[talk_enemy].obj
				retreating.sprite.material_override.set_shader_parameter("retreat_fade", clampf(1.0 - dialogue_wait / RETREAT_FADE_SECONDS, 0.0, 1.0))
			if dialogue_wait <= 0.0:
				var enemy = tiles[talk_enemy].obj
				if talk_spared:
					travelers.settle(talk_enemy,false)
					tiles[talk_enemy].dead = true
					enemy.hide()
					fight = -1
					near = -1
				else: enemy.provoke()
				state = "run"
	elif state == "defeat_farewell":
		dialogue_age += delta
		if not paging(): dialogue_wait -= delta
		if tiles.has(talk_enemy) and is_instance_valid(tiles[talk_enemy].obj):
			var dying = tiles[talk_enemy].obj
			if dialogue_wait < RETREAT_FADE_SECONDS:
				dying.sprite.material_override.set_shader_parameter("retreat_fade", clampf(1.0 - dialogue_wait / RETREAT_FADE_SECONDS, 0.0, 1.0))
			if dialogue_wait <= 0.0:
				tiles[talk_enemy].dead = true
				dying.hide()
				if fight == talk_enemy: fight = -1
				if near == talk_enemy: near = -1
				if pending_dev_end:
					pending_dev_end = false
					open_dev_end()
				elif pending_boss_reward:
					pending_boss_reward = false
					open_boss_reward()
				else:
					state = "run"
		else:
			if pending_dev_end:
				pending_dev_end = false
				open_dev_end()
			elif pending_boss_reward:
				pending_boss_reward = false
				open_boss_reward()
			else:
				state = "run"
	if transitioning: return
	if not _free_queue.is_empty():
		var stale: Node = _free_queue.pop_back()
		if is_instance_valid(stale):
			stale.queue_free()
	if hit_stop_remaining > 0:
		hit_stop_remaining = maxf(0.0, hit_stop_remaining - delta)
		if hit_stop_remaining > 0: return
		weapons.set_playback_speed(movement_scale * attack_speed_multiplier())
	var frame_dt := minf(delta, .05)
	var time_scale := junction_time_scale()
	audio.set_playback_speed(time_scale)
	var dt := frame_dt * time_scale
	time+=dt
	if state not in ["title","dead","dev_end"]:
		if layer_card_timer > 0.0:
			layer_card_timer = maxf(0.0, layer_card_timer - dt)
			world.warm_hall_pool_step(active_layer)
		for i in 3: cd[i]=maxf(0.,cd[i]-dt)
		for rig in weapons.rigs:
			if rig.reload_remaining > 0.0:
				rig.advance_crossbow(dt)
		guard=maxf(0.,guard-dt); parry=maxf(0.,parry-dt); flash=maxf(0.,flash-dt); shake=maxf(0.,shake-dt)
		if shield_held:
			if state == "run" and (guard_hand == 0 or arm):
				guard = maxf(guard, 0.2)
			else:
				release_shield(false)
		duck=maxf(0.0,duck-dt); duck_anim=maxf(0.0,duck_anim-dt); duck_cd=maxf(0.0,duck_cd-dt); duck_success=maxf(0.0,duck_success-dt)
		slash=maxf(0.,slash-dt); success=maxf(0.,success-dt); bash=maxf(0.,bash-dt); notice_t=maxf(0.,notice_t-dt); dregs_popup_t=maxf(0.,dregs_popup_t-dt)
		if regen_ticks > 0:
			regen_timer -= dt
			if regen_timer <= 0.0:
				regen_ticks -= 1
				if hp < maximum:
					var restored := mini(maximum - hp, prayer_heal)
					hp += restored
					say(NOTICES.read("restored", {"amount":restored}))
					audio.play("heal")
				if regen_ticks > 0:
					regen_timer = cam.prayer_interval
		if state == "run" and not flying_bolts.is_empty():
			advance_bolts(dt)
		if projectile>=0:
			flight-=dt * attack_speed_multiplier()
			if flight<=0:
				var target: int = projectile
				projectile=-1
				if tiles.has(target) and not tiles[target].dead:
					var impact_pos: Vector3 = tiles[target].node.position + Vector3.UP
					var target_obj = tiles[target].get("obj")
					if is_instance_valid(target_obj) and target_obj is Node3D:
						impact_pos = (target_obj as Node3D).global_position + Vector3(0.0, 1.1, 0.15)
					bolt.impact_blast.scale = bolt.base_blast_scale * (cam.flaming_fireball_scale if projectile_imbue == "Flaming" else 1.0)
					bolt.trigger_impact(impact_pos)
					var fcrit: int = _roll_luck_bonus()
					var fire_weak: bool = is_instance_valid(target_obj) and str(target_obj.get("enemy_type")) == "beast"
					weapon_hit(target, cam.fireball_damage + bonus_damage + fcrit, projectile_imbue, "tome")
					if fire_weak:
						shake = maxf(shake, 0.24)
					if tiles.has(target) and not tiles[target].dead and tiles[target].obj.hp > 0:
						if fire_weak:
							say(NOTICES.read("weak_critical") if fcrit > 0 else NOTICES.read("weak_burning"))
						else:
							say(NOTICES.read("burn_critical") if fcrit > 0 else NOTICES.read("burning"))
					elif fire_weak:
						say(NOTICES.read("weak"))
					audio.play("fire_hit")
		if state=="run": advance(frame_dt)
		elif state=="pit_jump":
			pit_jump_t += frame_dt
			var forward_dir := Vector3(0.0, 0.0, -1.0).rotated(Vector3.UP, pit_jump_yaw)
			if pit_jump_t < 0.32:
				var u: float = clampf(pit_jump_t / 0.32, 0.0, 1.0)
				cam.position = pit_jump_start + forward_dir * (2.2 * u) + Vector3(0.0, 0.55 * sin(u * PI), 0.0)
				cam.rotation.x = lerp_angle(level_pitch, deg_to_rad(-68.0), smoothstep(0.0, 1.0, u))
				cam.rotation.y = pit_jump_yaw
				cam.rotation.z = 0.0
			elif pit_jump_t < 1.15:
				var fall_t: float = pit_jump_t - 0.32
				cam.position = pit_jump_start + forward_dir * 2.2 + Vector3(0.0, -14.0 * fall_t * fall_t, 0.0)
				cam.rotation.x = lerp_angle(deg_to_rad(-68.0), deg_to_rad(-78.0), clampf(fall_t / 0.65, 0.0, 1.0))
				cam.rotation.y = pit_jump_yaw
				cam.rotation.z = 0.0
				transition_overlay.color.a = clampf((pit_jump_t - 0.50) / 0.55, 0.0, 1.0)
			if pit_jump_t >= 1.15 and not pit_landed:
				pit_landed = true
				shield_held = false
				shield_slot = -1
				transition_overlay.color.a = 1.0
				step_distance_offset += p
				clear_outgoing_corridor(true)
				fight = -1; near = -1; projectile = -1; jt = -1; pending = 9
				if bolt: bolt.reset()
				treasure_index = -1; merchant_index = -1; active_merchant = null; pending_merchant_item = -1
				last_boss_leadup_tile = -1; last_boss_tile = -1; pending_boss_reward = false; pending_dev_end = false
				world.enter_layer_after_pit(pit_target_layer)
				p = 0.0; origin = Vector3.ZERO; heading = 0.0; path_yaw_offset = 0.0; anchor = 0.0; light_dirty = true
				_last_light_p = -999.0; _last_light_yaw = -999.0
				generate(12)
				active_layer = pit_target_layer
				layer_mood = float(pit_target_layer)
				RenderingServer.global_shader_parameter_set("layer_mood", layer_mood)
				if audio:
					audio.set_layer_audio(pit_target_layer)
					audio.play("break")
				shake = 0.45
				cam.rotation.x = level_pitch
				cam.rotation.y = 0.0
				cam.rotation.z = 0.0
				state = "run"
				var fade_in := create_tween()
				fade_in.tween_property(transition_overlay, "color:a", 0.0, 0.45)
				show_layer_card(pit_target_layer)
			hurt_vignette.update_health(hp,maximum,flash,dt)
			ui.refresh()
			return
		elif state=="turn":
			generate(1)
			turn_t+=dt/.7
			if turn_t>=1:
				clear_outgoing_corridor()
				path_yaw_offset = 0.0
				state="run"
	var yaw=heading
	var loc=at(p)
	if state=="turn":
		# Plant at the crossing, finish the quarter turn, then leave on the new axis.
		var pivot=smoothstep(0.,.50,turn_t)
		yaw=turn_entry_heading-turn_dir*PI*.5*pivot
		loc=turn_center.lerp(turn_to,clampf((turn_t-.50)*2.,0.,1.))
		path_yaw_offset = lerp_angle(path_yaw_offset, 0.0, 1.0 - exp(-10.0 * dt))
	if state!="turn":
		loc.y=world.walking_height(p)
		var lat_x: float = world.walking_offset_x(p)
		loc += Vector3(lat_x, 0.0, 0.0).rotated(Vector3.UP, yaw)
		var target_yaw_off: float = world.walking_path_yaw(p) * 0.45
		var focus_idx: int = -1
		if fight >= 0 and tiles.has(fight):
			focus_idx = fight
		elif near >= 0 and float(near) - p < 1.75 and tiles.has(near):
			focus_idx = near
		elif treasure_index >= 0 and tiles.has(treasure_index):
			focus_idx = treasure_index
		elif state == "visitor":
			focus_idx = travelers.index
		elif merchant_index >= 0 and tiles.has(merchant_index):
			focus_idx = merchant_index
		if focus_idx >= 0:
			var focus_obj = tiles[focus_idx].get("obj")
			if is_instance_valid(focus_obj) and focus_obj is Node3D:
				var local_to: Vector3 = ((focus_obj as Node3D).global_position - loc).rotated(Vector3.UP, -yaw)
				if local_to.z < -0.25:
					target_yaw_off = clampf(-atan2(local_to.x, -local_to.z), -0.42, 0.42)
		path_yaw_offset = lerp_angle(path_yaw_offset, target_yaw_off, 1.0 - exp(-6.5 * dt))
	var view_yaw: float = yaw + path_yaw_offset
	world.update_doors(p)
	var index=floori(p)
	var descent_weight=1. if tiles.has(index) and tiles[index].terrain=="stairs" else 0.
	if descent_weight==0. and tiles.has(index+1) and tiles[index+1].terrain=="stairs":
		descent_weight=smoothstep(.25,1.,p-index)
	var pitch_target: float = level_pitch - deg_to_rad(cam.stair_look_down) * descent_weight
	if near >= 0 and tiles.has(near) and not tiles[near].dead and tiles[near].obj.is_boss and not (tiles[near].obj.phase == 2 and tiles[near].obj.phase2_swarm_count > 0):
		var boss_dist: float = float(near) - p
		if boss_dist < 2.6:
			pitch_target += deg_to_rad(8.5) * smoothstep(2.6, 1.3, boss_dist)
	var duck_w: float = 0.0
	if duck_anim > 0.0:
		var duck_p: float = 1.0 - duck_anim / maxf(0.01, cam.duck_duration)
		duck_w = smoothstep(0.0, 0.30, duck_p) if duck_p < 0.30 else (1.0 - smoothstep(0.30, 1.0, duck_p))
	var duck_offset := Vector3.ZERO
	var duck_roll: float = 0.0
	if duck_w > 0.001:
		if duck_dir == 0:
			duck_offset = Vector3(0.0, -0.44 * duck_w, 0.0)
			pitch_target -= deg_to_rad(5.5) * duck_w
		else:
			duck_offset = Vector3(float(duck_dir) * 0.36 * duck_w, -0.24 * duck_w, 0.0).rotated(Vector3.UP, view_yaw)
			duck_roll = -float(duck_dir) * deg_to_rad(8.5) * duck_w
	cam.rotation.x=lerp_angle(cam.rotation.x,pitch_target,1.-exp(-7.*dt))
	cam.rotation.y=view_yaw
	cam.rotation.z=duck_roll
	var shake_offset := Vector3(sin(time * 97.0) * shake * 0.06, cos(time * 83.0) * shake * 0.04, 0.0).rotated(Vector3.UP, view_yaw)
	cam.position = loc + Vector3(0.0, eye_height + 0.018 * sin(p * TAU), 0.0) + shake_offset + duck_offset
	weapons.animate(self,dt)
	_sync_gameplay_music()
	audio.update_steps(p, state=="run" and fight<0, weapons.steps_per_tile, _current_step_surface)
	var bolt_active: bool = projectile >= 0 and tiles.has(projectile)
	if bolt_active:
		var target_pos: Vector3 = tiles[projectile].node.position + Vector3.UP
		var target_obj = tiles[projectile].get("obj")
		if is_instance_valid(target_obj) and target_obj is Node3D:
			target_pos = (target_obj as Node3D).global_position + Vector3.UP * 1.1
		var start_pos: Vector3 = weapons.cast_origin(projectile_hand, cam)
		var progress: float = 1.0 - flight / maxf(0.01, cam.flight_duration)
		bolt.update_flight(true, start_pos, target_pos, progress)
	else:
		bolt.update_flight(false, Vector3.ZERO, Vector3.ZERO, 0.0)
	for k in tiles:
		var t = tiles[k]
		if t.dead: continue
		if t.kind == "foe":
			if state == "run" and not paused:
				if t.get("venom",0) > 0:
					travelers.tick_poison(k,t,dt)
					if t.dead or state != "run": continue
				var burn_dmg: int = t.obj.advance_burn(dt)
				if burn_dmg > 0:
					var had_notice_t: float = notice_t
					hit(k, burn_dmg, 0.0, true)
					if not t.dead and t.obj.hp > 0 and notice_t <= had_notice_t:
						say(NOTICES.read("burn_damage", {"damage":burn_dmg}))
			if t.dead: continue
			t.obj.talking = (state == "visitor" and travelers.index == k) or (state in ["talk", "talk_reply", "defeat_farewell"] and talk_enemy == k)
			t.obj.animate(dt, time)
		elif t.kind in ["merchant", "shrine", "visitor"]:
			t.obj.animate(dt, time)
	if light_dirty or absf(p - _last_light_p) > 0.22 or absf(yaw - _last_light_yaw) > 0.08:
		var lights: Array[Vector3]=[]
		collect_lights(tiles,lights)
		collect_lights(outgoing_corridor,lights)
		var forward := Vector3(0.0, 0.0, -1.0).rotated(Vector3.UP, yaw)
		var cam_pos: Vector3 = cam.position
		lights.sort_custom(func(a: Vector3, b: Vector3) -> bool:
			var da: Vector3 = a - cam_pos
			var db: Vector3 = b - cam_pos
			var sa: float = da.length_squared() + (10000.0 if da.dot(forward) < -3.8 else 0.0)
			var sb: float = db.length_squared() + (10000.0 if db.dot(forward) < -3.8 else 0.0)
			return sa < sb
		)
		while lights.size()<8: lights.append(Vector3(1e6,1e6,1e6))
		lights.resize(8)
		for i in 8:
			RenderingServer.global_shader_parameter_set("torch_%d"%i,lights[i])
		light_dirty=false
		_last_light_p=p
		_last_light_yaw=yaw
	hurt_vignette.update_health(hp,maximum,flash,dt)
	if not is_equal_approx(success, _last_parry):
		post.set_shader_parameter("parry",success)
		direct_post.set_shader_parameter("parry",success)
		_last_parry=success
	if palette_rect.visible:
		quantize.set_shader_parameter("menu",state in ["title","dead","dev_end"])
	ui.refresh()



func collect_lights(sections:Dictionary,lights:Array[Vector3]):
	for index in sections: sections[index].node.append_lights(lights)
