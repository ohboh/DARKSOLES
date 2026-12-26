@tool
extends Node3D
signal strike(action: StringName)
@export_group("Framing")
@export var view_offset := Vector3(0, 0.18, 0)
@export_group("Walking")
@export var walk_bob := Vector2(0.009, 0.012)
@export_range(0.0, 5.0, 0.1) var walk_roll_degrees := 0.7
@export_range(0.1, 4.0, 0.1) var steps_per_tile := 1.6
var previous_distance := 0.0
var walk_strength := 0.0
var weapon_roots: Array[Node3D] = []
var rest_transform := Transform3D.IDENTITY
var current_shield_depth := -1.0
var shield_material: ShaderMaterial
var shield_outline: ShaderMaterial
var loot_model: Mesh
var _starter_meshes: Dictionary[MeshInstance3D, Mesh] = {}
var _branch_mesh: MeshInstance3D
const WEAPON_SHADER := preload("res://game/rendering/shaders/weapon.gdshader")
const WEAPON_SHADER_LINEAR := preload("res://game/rendering/shaders/weapon_linear.gdshader")
var outlined_materials: Array[Dictionary] = []
var outlines_enabled := false
var bilinear_enabled := true
var shield_holding := false
@export_group("Impact timing")
## Seconds into each slash at which damage lands.
@export var slash_impact_times := PackedFloat32Array([0.20, 0.20, 0.20])
@export_range(0.0, 1.0, 0.01) var bash_impact_time := 0.33
@export_range(0.0, 1.0, 0.01) var shield_hold_time := 0.45


@export var sword_slashes: Array[StringName] = [&"Sword_Slash_1", &"Sword_Slash_2", &"Sword_Slash_3"]
@export var sword_parry: StringName = &"Sword_Parry"
@export var sword_return: StringName = &"Sword_toIdle"
@export var shield_return: StringName = &"Shield_toIdle"
@export var shield_use: StringName = &"Shield_Use"
@export var shield_down: StringName = &"Shield_Down"
@export var shield_bash: StringName = &"Shield_Bash"
@export var shield_parry: StringName = &"Shield_Parry"
@export var cross_banish: StringName = &"Cross_Banish"
@export var cross_heal: StringName = &"Cross_Heal"
@export var cross_return: StringName = &"Cross_toIdle"
var players: Array[AnimationPlayer] = []
@export_enum("sword", "shield", "tome", "cross", "crossbow", "branch") var weapon_kind := "sword":
	set(value):
		weapon_kind = value
		if is_inside_tree():
			_sync_visible_weapon()
var rig_kind: String:
	get: return "branch" if weapon_kind == "greatsword" else weapon_kind
const SIDES := ["Sword", "Shield", "Cross", "Tome", "Crossbow", "Branch"]
const IMPACTS := {
	"Tome_Open": [&"fireball", 0.42],
	"Tome_Mend": [&"mend", 0.5],
	"Crossbow_Fire": [&"fire", 0.08],
	"Branch_Swing": [&"swing", 0.14],
	"Branch_SwingLeft": [&"swing", 0.14],
	"Branch_Crush": [&"crush", 16.0 / 24.0],
	"Branch_CrushLeft": [&"crush", 16.0 / 24.0],
}
var branch_left := false
var heavy_bolt := false
var bolt_released := false
var reload_duration := 0.0
var reload_remaining := 0.0
var _fire_duration := 0.0
@onready var loaded_bolt: Node3D = $LoadedBolt
@onready var bow_skeleton: Skeleton3D = $Rig/Crossbow_armature/Skeleton3D
@onready var rail_bone := bow_skeleton.find_bone("_rootJoint")

var next_slash := 0
var intro_stage := 0
@export var sword_draw: StringName = &"Sword_Draw"
var book_armature: Node3D
func _ready():
	var rig = $Rig
	var camera: Camera3D = rig.get_node_or_null("Camera")
	var rig_cam_fov := 39.597752
	var rig_cam_xform := Transform3D(Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)), Vector3(0.696638, 0.231866, 0))
	if camera:
		rig_cam_fov = camera.fov
		rig_cam_xform = camera.transform
	rig.transform = rig_cam_xform.affine_inverse()
	var gameplay_camera := get_parent().get_parent() as Camera3D
	if not gameplay_camera and not Engine.is_editor_hint():
		gameplay_camera = get_viewport().get_camera_3d()
	if gameplay_camera:
		var factor := tan(deg_to_rad(gameplay_camera.fov)*0.5) / tan(deg_to_rad(rig_cam_fov)*0.5)
		rig.transform = Transform3D(Basis.from_scale(Vector3(factor, factor, 1)), Vector3.ZERO) * rig.transform
	rig.position += view_offset
	book_armature = rig.get_node("Tome_armature")
	if Engine.is_editor_hint():
		_sync_visible_weapon()
		var preview: AnimationPlayer = rig.get_node("AnimationPlayer")
		preview.play(rig_kind.capitalize() + "_Idle")
		preview.seek(0, true)
		preview.pause()
		return
	if camera:
		camera.current = false
		rig.remove_child(camera)
		camera.queue_free()
	var source: AnimationPlayer = rig.get_node("AnimationPlayer")
	source.active = false
	for side in SIDES:
		var player := AnimationPlayer.new()
		if side == "Crossbow":
			player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			player.callback_mode_method = AnimationMixer.ANIMATION_CALLBACK_MODE_METHOD_IMMEDIATE
		player.name = side + "Animations"
		rig.add_child(player)
		player.root_node = NodePath("..")
		var library := AnimationLibrary.new()
		for clip in source.get_animation_list():
			if not clip.begins_with(side + "_"): continue
			var animation: Animation = source.get_animation(clip).duplicate()
			for track in range(animation.get_track_count()-1, -1, -1):
				if not str(animation.track_get_path(track)).begins_with(side+"_armature/"):
					animation.remove_track(track)
			var slash_index := sword_slashes.find(clip)
			if slash_index >= 0 or clip == shield_bash or IMPACTS.has(clip):
				var impact := bash_impact_time
				var action: StringName = &"shield_bash"
				if slash_index >= 0:
					impact = slash_impact_times[mini(slash_index, slash_impact_times.size()-1)] if not slash_impact_times.is_empty() else animation.length * 0.5
					action = &"sword"
				if IMPACTS.has(clip):
					action = IMPACTS[clip][0]
					impact = IMPACTS[clip][1]
				var track := animation.add_track(Animation.TYPE_METHOD)
				animation.track_set_path(track, NodePath(".."))
				if action == &"crush":
					animation.track_insert_key(track, 0.51, {"method": &"play_weapon_sound", "args": ["branch_crush"]})
				animation.track_insert_key(track, clampf(impact, 0.0, animation.length), {"method": &"emit_strike", "args": [action]})
			library.add_animation(clip, animation)
		player.add_animation_library("", library)
		players.append(player)
		player.animation_finished.connect(finish_action.bind(players.size()-1))
	var tome_fallback_tex := preload("res://art/models/textures/Base_albedo.jpg")
	for mesh in rig.find_children("*", "MeshInstance3D"):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mesh.name in [&"Sword", &"Shield", &"Branch"]:
			_starter_meshes[mesh as MeshInstance3D] = mesh.mesh
			if mesh.name == &"Branch":
				_branch_mesh = mesh as MeshInstance3D
		var original = mesh.get_active_material(0)
		var material := ShaderMaterial.new()
		material.shader = WEAPON_SHADER_LINEAR if bilinear_enabled else WEAPON_SHADER
		if original is BaseMaterial3D and original.albedo_texture:
			material.set_shader_parameter("atlas", original.albedo_texture)
		elif book_armature and book_armature.is_ancestor_of(mesh):
			material.set_shader_parameter("atlas", tome_fallback_tex)
		if original is BaseMaterial3D:
			material.set_shader_parameter("pigment", original.albedo_color)
		var outline := ShaderMaterial.new()
		outline.shader = preload("res://game/rendering/shaders/weapon_contour.gdshader")
		# Compress shield depth while preserving its projected position and size.
		if mesh.name == "Shield":
			shield_material = material
			shield_outline = outline
			set_shield_depth(0.25)
		outlined_materials.append({"mat": material, "outline": outline})
		material.next_pass = outline if outlines_enabled else null
		mesh.material_override = material
	rest_transform = transform
	for side in SIDES:
		var root := rig.get_node_or_null(side + "_armature") as Node3D
		if root:
			weapon_roots.append(root)
	reset_playback()

func set_loot_model(model: Mesh):
	# Replace only the geometry on the existing animated bone attachment.
	loot_model = model
	for node in _starter_meshes:
		var use_loot := model != null and node.name == rig_kind.capitalize()
		var wanted: Mesh = model if use_loot else _starter_meshes[node]
		if node.mesh == wanted: continue
		node.mesh = wanted
		if node.name == &"Shield":
			# The round lid's idle pose is rolled. Keep the pointed shield upright.
			node.rotation.x = deg_to_rad(54.0) if use_loot else 0.0
		var source := node.mesh.surface_get_material(0) as BaseMaterial3D
		var material := node.material_override as ShaderMaterial
		material.set_shader_parameter("atlas", source.albedo_texture)
		material.set_shader_parameter("pigment", source.albedo_color)
	_update_greatsword_edge()

func _update_greatsword_edge():
	if _branch_mesh == null:
		return
	if weapon_kind != "greatsword" or loot_model == null:
		if _branch_mesh.rotation.y != 0.0:
			_branch_mesh.rotation.y = 0.0
		return
	var brace_t := 0.0
	if players.size() > 5:
		var p := players[5]
		var anim: StringName = p.assigned_animation
		if anim == &"Branch_Brace" or anim == &"Branch_BraceLeft":
			var length := maxf(0.001, p.get_animation(anim).length)
			brace_t = 1.0 if (shield_holding and not p.is_playing()) else clampf(p.current_animation_position / length, 0.0, 1.0)
	# Turn the broad flat face toward the camera/enemy while bracing; keep the sharp edge aligned otherwise.
	_branch_mesh.rotation.y = lerpf(deg_to_rad(90.0), 0.0, smoothstep(0.0, 1.0, brace_t))

func emit_strike(action: StringName):
	if action == &"fire":
		update_loaded_bolt()
		bolt_released = true
		loaded_bolt.hide()
		action = &"heavy_bolt" if heavy_bolt else &"fire"
	strike.emit(&"cleave" if action == &"crush" and weapon_kind == "greatsword" else action)

func hold_idle(side: int):
	var clip: StringName = SIDES[side] + "_Idle"
	if side == 5 and branch_left:
		clip = &"Branch_IdleLeft"
	if side >= players.size() or not players[side].has_animation(clip): return
	# Apply the idle immediately before pausing, without retaining the previous blend.
	players[side].play(clip, 0.0)
	players[side].seek(0, true)
	players[side].pause()

func start_run():
	reset_playback()
	shield_holding = false
	if weapon_kind == "sword" and players.size() > 0 and players[0].has_animation(sword_draw):
		intro_stage = 1
		players[0].play(sword_draw, 0.0)
		get_tree().call_group("game_audio", "play", "draw")
		players[0].advance(0)
	elif weapon_kind == "shield" and players.size() > 1 and players[1].has_animation(shield_return):
		intro_stage = 3
		players[1].play(shield_return, 0.0)
		players[1].advance(0)
	elif weapon_kind == "cross" and players.size() > 2 and players[2].has_animation(cross_return):
		intro_stage = 3
		players[2].play(cross_return, 0.0)
		players[2].advance(0)

func finish_action(clip: StringName, side: int):
	if clip == &"Tome_Open":
		hold_idle(side)
		return
	if side == 4 and clip == &"Crossbow_Fire":
		players[side].play(&"Crossbow_Reload", 0.0)
		return
	if side == 5 and clip in [&"Branch_Swing", &"Branch_SwingLeft", &"Branch_Crush", &"Branch_CrushLeft"]:
		# Swing crosses sides, while Crush recovers on its starting side.
		branch_left = clip in [&"Branch_Swing", &"Branch_CrushLeft"]
		play_clip(side, &"Branch_toIdleLeft" if branch_left else &"Branch_toIdle")
		return
	if side == 5 and clip in [&"Branch_Brace", &"Branch_BraceLeft", &"Branch_toIdleLeft"]:
		if not shield_holding:
			hold_idle(side)
		return
	if side == 4:
		bolt_released = false
		heavy_bolt = false
	if side >= 3:
		var recovery: StringName = SIDES[side] + "_toIdle"
		if side != 4 and clip != recovery:
			play_clip(side, recovery)
		else:
			hold_idle(side)
		return
	if intro_stage > 0:
		if intro_stage == 1 and side == 0 and clip == sword_draw:
			intro_stage = 2
			play_clip(0, sword_return)
		elif intro_stage == 2 and side == 0 and clip == sword_return:
			hold_idle(0)
			intro_stage = 0
		elif intro_stage == 3 and side == 1 and clip == shield_return:
			hold_idle(1)
			intro_stage = 0
			if shield_holding:
				play_clip(1, shield_use)
		elif intro_stage == 3 and side == 2 and clip == cross_return:
			hold_idle(2)
			intro_stage = 0
		return
	if intro_stage == 0 and side == 1 and shield_holding:
		if clip == shield_use:
			if players[1].has_animation(shield_use):
				var hold_t := _shield_hold_position()
				players[1].play(shield_use, 0.0)
				players[1].seek(hold_t, true)
				players[1].pause()
			return
	var return_clip: StringName = sword_return if side == 0 else (shield_return if side == 1 else cross_return)
	if clip != return_clip and players[side].has_animation(return_clip):
		play_clip(side, return_clip)
	else:
		hold_idle(side)

func play_weapon_sound(event: String):
	if weapon_kind == "greatsword" and event in ["branch_swing", "branch_crush"]:
		event = "swing"
	get_tree().call_group("game_audio", "play", event)

func play_clip(side: int, clip: StringName):
	if players[side].has_animation(clip):
		# Blending between mirrored Branch poses would scale the mesh through zero.
		var blend := 0.04
		if side == 5 and players[side].assigned_animation.ends_with("Left") != clip.ends_with("Left"):
			blend = 0.0
		var rate := 1.25 if clip in [&"Branch_Crush", &"Branch_CrushLeft"] else 1.0
		if weapon_kind == "greatsword" and side == 5:
			var player = get_parent().get_parent()
			rate *= player.greatsword_recovery if clip.begins_with("Branch_toIdle") else player.greatsword_speed
		players[side].play(clip, blend, rate)
		if clip in sword_slashes: play_weapon_sound("swing")
		elif clip == shield_bash: play_weapon_sound("bash")
		elif clip in [&"Tome_Open", &"Tome_Mend"]: play_weapon_sound("tome_open")
		elif clip in [&"Branch_Swing", &"Branch_SwingLeft"]: play_weapon_sound("branch_swing")

func _shield_hold_position() -> float:
	if players.size() > 1 and players[1].has_animation(shield_use):
		return clampf(shield_hold_time, 0.0, players[1].get_animation(shield_use).length)
	return 0.0

func set_shield_hold(holding: bool):
	if rig_kind == "branch":
		shield_holding = holding
		var clip := &"Branch_BraceLeft" if branch_left else &"Branch_Brace"
		if holding:
			play_clip(5, clip)
		else:
			var player := players[5]
			var elapsed := player.current_animation_position if player.is_playing() else player.get_animation(clip).length
			player.play(clip, 0.0, -get_parent().get_parent().greatsword_recovery if weapon_kind == "greatsword" else -1.0, true)
			player.seek(elapsed, true)
		return
	if holding:
		shield_holding = true
		if intro_stage == 0 and players.size() > 1 and players[1].has_animation(shield_use):
			var p := players[1]
			if p.current_animation == shield_use:
				p.play(shield_use, 0.04)
				p.seek(0.0, true)
			else:
				play_clip(1, shield_use)
	else:
		if not shield_holding:
			return
		shield_holding = false
		if intro_stage == 0 and players.size() > 1:
			play_clip(1, shield_down)

func busy() -> bool:
	var side := SIDES.find(rig_kind.capitalize())
	return side >= 3 and players[side].is_playing()

func cue(action: StringName, has_left: bool):
	if intro_stage > 0: return
	match action:
		&"slash", &"sword":
			if not sword_slashes.is_empty():
				play_clip(0, sword_slashes[next_slash % sword_slashes.size()])
				next_slash += 1
		&"sword_parry":
			play_clip(0, sword_parry)
		&"shield_parry":
			play_clip(1, shield_parry)
		&"shield":
			if has_left: play_clip(1, shield_use)
		&"shield_bash":
			if has_left: play_clip(1, shield_bash)
		&"fireball": play_clip(3, &"Tome_Open")
		&"mend": play_clip(3, &"Tome_Mend")
		&"swing":
			play_clip(5, &"Branch_SwingLeft" if branch_left else &"Branch_Swing")
		&"crush", &"cleave":
			play_clip(5, &"Branch_CrushLeft" if branch_left else &"Branch_Crush")
		&"banish":
			if players.size() > 2: play_clip(2, cross_banish)
		&"prayer":
			if players.size() > 2: play_clip(2, cross_heal)

func _sync_visible_weapon():
	for side in SIDES:
		var root := get_node_or_null("Rig/" + side + "_armature") as Node3D
		if root:
			root.visible = side.to_lower() == rig_kind

func set_shield_depth(depth: float):
	if depth == current_shield_depth: return
	current_shield_depth = depth
	shield_material.set_shader_parameter("view_depth_scale", depth)
	shield_outline.set_shader_parameter("view_depth_scale", depth)

func set_outlines_enabled(enabled: bool):
	outlines_enabled = enabled
	_sync_contours()

var imbue_mode := 0

func set_imbuement(effect: String):
	imbue_mode = {"Flaming": 1, "Holy": 2, "Heavy": 3}.get(effect, 0)
	_sync_contours()

func _sync_contours():
	for entry in outlined_materials:
		var outline := entry.outline as ShaderMaterial
		outline.set_shader_parameter("imbue_mode", imbue_mode)
		entry.mat.next_pass = outline if outlines_enabled or imbue_mode != 0 else null
	if loaded_bolt != null and loaded_bolt.has_method("set_style"):
		loaded_bolt.set_style(bilinear_enabled, outlines_enabled, imbue_mode)

func set_bilinear_enabled(enabled: bool):
	bilinear_enabled = enabled
	var target_shader := WEAPON_SHADER_LINEAR if enabled else WEAPON_SHADER
	for entry in outlined_materials:
		var mat := entry["mat"] as ShaderMaterial
		if mat:
			mat.shader = target_shader
	if loaded_bolt != null and loaded_bolt.has_method("set_style"):
		loaded_bolt.set_style(bilinear_enabled, outlines_enabled, imbue_mode)

func reset_playback():
	reload_remaining = 0.0
	reload_duration = 0.0
	intro_stage = 0
	shield_holding = false
	next_slash = 0
	previous_distance = 0.0
	walk_strength = 0.0
	branch_left = false
	bolt_released = false
	heavy_bolt = false
	loaded_bolt.hide()
	transform = rest_transform
	for side in players.size():
		hold_idle(side)
	_sync_visible_weapon()
	_update_greatsword_edge()

func set_playback_speed(speed: float):
	for player in players:
		if player != players[4]:
			player.speed_scale = speed

func fire_crossbow(heavy: bool, duration: float, attack_speed: float):
	var player := players[4]
	heavy_bolt = heavy
	reload_duration = maxf(duration, 0.001)
	reload_remaining = reload_duration
	player.play(&"Crossbow_Fire", 0.0)
	_fire_duration = minf(player.current_animation_length / attack_speed, reload_duration * 0.8)

func advance_crossbow(dt: float):
	# The cooldown clock includes junction slowdowns and hit stop. Keep release
	# timing independent of bolt weight and fit the reload into the time left.
	var player := players[4]
	reload_remaining = 0.0 if reload_remaining <= dt + 0.000001 else reload_remaining - dt
	var elapsed := reload_duration - reload_remaining
	if player.current_animation == &"Crossbow_Fire":
		var target := player.current_animation_length * minf(elapsed / _fire_duration, 1.0)
		player.advance(maxf(0.0, target - player.current_animation_position))
	if player.current_animation == &"Crossbow_Reload":
		var progress := clampf((elapsed - _fire_duration) / (reload_duration - _fire_duration), 0.0, 1.0)
		# Seeking skips method tracks. Trigger each mechanical sound on crossing.
		var previous := player.current_animation_position / player.current_animation_length
		if previous < 0.08 and progress >= 0.08:
			play_weapon_sound("draw_string")
		if previous < 0.90 and progress >= 0.90:
			play_weapon_sound("seat_bolt")
		player.seek(player.current_animation_length * progress, true)
	if reload_remaining <= 0.0:
		finish_action(&"Crossbow_Reload", 4)

func update_loaded_bolt():
	if weapon_kind != "crossbow": return
	var player := players[4]
	var reload_progress := 1.0
	if player.current_animation == &"Crossbow_Reload":
		reload_progress = smoothstep(0.36, 0.92, player.current_animation_position / player.current_animation_length)
	elif bolt_released:
		reload_progress = 0.0
	loaded_bolt.visible = reload_progress > 0.0
	var rail := bow_skeleton.global_transform * bow_skeleton.get_bone_global_pose(rail_bone)
	var back := rail.basis.y.normalized()
	var up := rail.basis.z.normalized()
	# Slide along the rail from the muzzle to the catch in either hand.
	var origin := rail.origin + up * 0.041 - back * lerpf(0.208, 0.018, reload_progress)
	# Apply thickness in bolt space before the mirrored hand transforms it.
	var thickness := 2.0 if heavy_bolt else 1.45
	var orientation := Basis.looking_at(-back, up)
	var bolt_basis := orientation * Basis.from_scale(Vector3(thickness, thickness, 1.0))
	loaded_bolt.global_transform = Transform3D(bolt_basis, origin)

func animate(run, dt):
	var atk_mult: float = run.attack_speed_multiplier()
	set_playback_speed(0.0 if run.hit_stop_remaining > 0 else (run.movement_scale if run.state == "run" else 1.0) * atk_mult)
	if shield_holding and intro_stage == 0 and players.size() > 1:
		var shield_player := players[1]
		if shield_player.is_playing() and shield_player.current_animation == shield_use:
			var hold_t := _shield_hold_position()
			if shield_player.current_animation_position >= hold_t:
				shield_player.seek(hold_t, true)
				shield_player.pause()
	var moving: bool = run.state == "run" and run.fight < 0 and run.p > previous_distance
	previous_distance = run.p
	walk_strength = move_toward(walk_strength, 1.0 if moving else 0.0, dt * 7.0)
	var phase: float = run.p * TAU * steps_per_tile
	var lateral := sin(phase * 0.5)
	position = rest_transform.origin + Vector3(lateral * walk_bob.x, sin(phase) * walk_bob.y, 0) * walk_strength
	basis = rest_transform.basis * Basis(Vector3.BACK, lateral * deg_to_rad(walk_roll_degrees) * walk_strength)
	var parrying: bool = players[0].is_playing() and players[0].current_animation == sword_parry
	set_shield_depth(1.0 if parrying else 0.25)
	_update_greatsword_edge()
	update_loaded_bolt()
