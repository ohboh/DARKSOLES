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
@export_range(0.0, 1.0, 0.01) var shield_release_time := 0.53


@export var sword_slashes: Array[StringName] = [&"Sword_Slash_1", &"Sword_Slash_2", &"Sword_Slash_3"]
@export var sword_parry: StringName = &"Sword_Parry"
@export var sword_return: StringName = &"Sword_toIdle"
@export var shield_return: StringName = &"Shield_toIdle"
@export var shield_use: StringName = &"Shield_Use"
@export var shield_bash: StringName = &"Shield_Bash"
@export var shield_parry: StringName = &"Shield_Parry"
@export var cross_banish: StringName = &"Cross_Banish"
@export var cross_heal: StringName = &"Cross_Heal"
@export var cross_return: StringName = &"Cross_toIdle"
var players: Array[AnimationPlayer] = []
@export_enum("sword", "shield", "tome", "cross") var weapon_kind := "sword":
	set(value):
		weapon_kind = value
		if is_inside_tree():
			_sync_visible_weapon()
var gesture_action: StringName = &""
var gesture_time := 0.0
var gesture_duration := 0.0
var next_slash := 0
var intro_stage := 0
@export var sword_draw: StringName = &"Sword_Draw"
var book_armature: Node3D
var book_rest_transform := Transform3D.IDENTITY
var book_player: AnimationPlayer
var book_state := "idle"
var book_hold_timer := 0.0
var book_playback_speed := 1.0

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
	book_armature = rig.get_node_or_null("Book_armature") as Node3D
	if book_armature:
		book_armature.scale *= 0.52
		book_armature.rotate_y(deg_to_rad(-112.0))
		book_armature.position = Vector3(0.06, 0.045, -0.102)
		book_rest_transform = book_armature.transform
	if Engine.is_editor_hint():
		_sync_visible_weapon()
		var preview: AnimationPlayer = rig.get_node("AnimationPlayer")
		preview.play("OpenBook" if weapon_kind == "tome" else ("Sword_Idle" if weapon_kind == "sword" else ("Cross_Idle" if weapon_kind == "cross" else "Shield_Idle")))
		preview.seek(0, true)
		preview.pause()
		return
	if camera:
		camera.current = false
		rig.remove_child(camera)
		camera.queue_free()
	var source: AnimationPlayer = rig.get_node("AnimationPlayer")
	source.active = false
	for side in ["Sword", "Shield", "Cross"]:
		var player := AnimationPlayer.new()
		player.name = side + "Animations"
		rig.add_child(player)
		player.root_node = NodePath("..")
		var library := AnimationLibrary.new()
		for clip in source.get_animation_list():
			if not clip.begins_with(side): continue
			var animation: Animation = source.get_animation(clip).duplicate()
			for track in range(animation.get_track_count()-1, -1, -1):
				if not str(animation.track_get_path(track)).begins_with(side+"_armature/"):
					animation.remove_track(track)
			var slash_index := sword_slashes.find(clip)
			if slash_index >= 0 or clip == shield_bash:
				var impact := bash_impact_time
				var action: StringName = &"shield_bash"
				if slash_index >= 0:
					impact = slash_impact_times[mini(slash_index, slash_impact_times.size()-1)] if not slash_impact_times.is_empty() else animation.length * 0.5
					action = &"sword"
				var track := animation.add_track(Animation.TYPE_METHOD)
				animation.track_set_path(track, NodePath(".."))
				animation.track_insert_key(track, clampf(impact, 0.0, animation.length), {"method": &"emit_strike", "args": [action]})
			library.add_animation(clip, animation)
		player.add_animation_library("", library)
		players.append(player)
		player.animation_finished.connect(finish_action.bind(players.size()-1))
	if book_armature:
		book_player = AnimationPlayer.new()
		book_player.name = "BookAnimations"
		rig.add_child(book_player)
		book_player.root_node = NodePath("..")
		var book_library := AnimationLibrary.new()
		for clip in ["OpenBook", "CloseBook"]:
			if not source.has_animation(clip): continue
			var anim: Animation = source.get_animation(clip).duplicate()
			for track in range(anim.get_track_count() - 1, -1, -1):
				if not str(anim.track_get_path(track)).begins_with("Book_armature/"):
					anim.remove_track(track)
			book_library.add_animation(clip, anim)
		book_player.add_animation_library("", book_library)
		book_player.animation_finished.connect(_on_book_animation_finished)
	var tome_fallback_tex := preload("res://art/models/textures/Base_albedo.jpg")
	for mesh in rig.find_children("*", "MeshInstance3D"):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
		outline.shader = preload("res://game/rendering/shaders/contour.gdshader")
		# Compress shield depth while preserving its projected position and size.
		if mesh.name == "Shield":
			shield_material = material
			shield_outline = outline
			set_shield_depth(0.25)
		outlined_materials.append({"mat": material, "outline": outline})
		material.next_pass = outline if outlines_enabled else null
		mesh.material_override = material
	rest_transform = transform
	for side in ["Sword", "Shield", "Cross"]:
		var root := rig.get_node_or_null(side + "_armature") as Node3D
		if root:
			weapon_roots.append(root)
	reset_playback()

func emit_strike(action: StringName):
	strike.emit(action)

func hold_idle(side: int):
	var clip: StringName = &"Sword_Idle" if side == 0 else (&"Shield_Idle" if side == 1 else &"Cross_Idle")
	if side >= players.size() or not players[side].has_animation(clip): return
	# Apply the idle immediately before pausing, without retaining the previous blend.
	players[side].play(clip, 0.0)
	players[side].seek(0, true)
	players[side].pause()

func start_run():
	reset_playback()
	shield_holding = false
	intro_stage = 1
	players[1].play(shield_return, 0.0)
	players[1].seek(0, true)
	players[1].pause()
	if players.size() > 2 and players[2].has_animation(cross_return):
		players[2].play(cross_return, 0.0)
		players[2].seek(0, true)
		players[2].pause()
	players[0].play(sword_draw, 0.0)
	if weapon_kind == "sword": get_tree().call_group("game_audio", "play", "draw")
	players[0].advance(0)

func finish_action(clip: StringName, side: int):
	if intro_stage > 0:
		if side == 2:
			hold_idle(2)
			return
		if intro_stage == 1 and side == 0 and clip == sword_draw:
			intro_stage = 2
			play_clip(0, sword_return)
		elif intro_stage == 2 and side == 0 and clip == sword_return:
			hold_idle(0)
			intro_stage = 3
			play_clip(1, shield_return)
			if players.size() > 2 and players[2].has_animation(cross_return):
				play_clip(2, cross_return)
		elif intro_stage == 3 and side == 1 and clip == shield_return:
			hold_idle(1)
			hold_idle(2)
			intro_stage = 0
			if shield_holding:
				play_clip(1, shield_use)
		return
	if intro_stage == 0 and side == 1 and shield_holding:
		if clip == shield_use:
			if players[1].has_animation(shield_use):
				var hold_t := _shield_hold_position()
				players[1].play(shield_use, 0.0)
				players[1].seek(hold_t, true)
				players[1].pause()
			return
		elif clip == shield_parry:
			if players[1].has_animation(shield_use):
				# Blend smoothly from block recoil into the raised plateau (0.20..0.45);
				# animate() pauses once current_animation_position reaches shield_hold_time.
				players[1].play(shield_use, 0.08)
				players[1].seek(minf(0.20, _shield_hold_position()), true)
			return
	var return_clip: StringName = sword_return if side == 0 else (shield_return if side == 1 else cross_return)
	if clip != return_clip and players[side].has_animation(return_clip):
		play_clip(side, return_clip)
	else:
		hold_idle(side)

func play_clip(side: int, clip: StringName):
	if players[side].has_animation(clip):
		players[side].play(clip, 0.04)
		if clip in sword_slashes: get_tree().call_group("game_audio", "play", "swing")
		elif clip == shield_bash: get_tree().call_group("game_audio", "play", "bash")

func _shield_hold_position() -> float:
	if players.size() > 1 and players[1].has_animation(shield_use):
		return clampf(shield_hold_time, 0.0, players[1].get_animation(shield_use).length)
	return 0.0

func _shield_release_position() -> float:
	if players.size() > 1 and players[1].has_animation(shield_use):
		return clampf(shield_release_time, _shield_hold_position(), players[1].get_animation(shield_use).length)
	return 0.0

func set_shield_hold(holding: bool):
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
			var p := players[1]
			if p.current_animation == shield_use and p.has_animation(shield_use):
				var release_t := _shield_release_position()
				if not p.is_playing():
					p.play(shield_use, 0.0)
					p.seek(release_t, true)
				elif p.current_animation_position >= 0.20 and p.current_animation_position < release_t:
					p.seek(release_t, true)
			elif p.is_playing() and p.current_animation == shield_parry:
				pass # finish_action will transition to shield_return once recoil ends
			elif not p.is_playing() and p.current_animation != &"Shield_Idle":
				play_clip(1, shield_return)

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
		&"blocked":
			if has_left: play_clip(1, shield_parry)
		&"fireball", &"mend":
			gesture_action = action
			gesture_time = 0.0
			gesture_duration = 0.62
			_play_book_cast()
		&"banish":
			if players.size() > 2: play_clip(2, cross_banish)
		&"prayer":
			if players.size() > 2: play_clip(2, cross_heal)

func _play_book_cast():
	if book_player == null or not book_player.has_animation("OpenBook"):
		return
	var anim := book_player.get_animation("OpenBook")
	book_state = "opening"
	book_hold_timer = 0.0
	book_player.speed_scale = book_playback_speed * maxf(1.0, anim.length / 0.25)
	book_player.play("OpenBook", 0.02)

func _on_book_animation_finished(clip: StringName):
	if book_state == "opening" and clip == &"OpenBook":
		book_state = "hold"
		book_hold_timer = 0.18
		book_player.pause()
	elif book_state == "closing" and clip == &"CloseBook":
		_reset_book_pose()

func _reset_book_pose():
	book_state = "idle"
	book_hold_timer = 0.0
	if book_armature:
		book_armature.transform = book_rest_transform
	if book_player and book_player.has_animation("OpenBook"):
		book_player.play("OpenBook", 0.0)
		book_player.seek(0.0, true)
		book_player.pause()

func _sync_visible_weapon():
	var rig := get_node_or_null("Rig")
	var has_custom_armature := false
	if rig:
		var sword_armature := rig.get_node_or_null("Sword_armature") as Node3D
		var shield_armature := rig.get_node_or_null("Shield_armature") as Node3D
		var rig_book := rig.get_node_or_null("Book_armature") as Node3D
		if sword_armature:
			sword_armature.visible = weapon_kind == "sword"
		if shield_armature:
			shield_armature.visible = weapon_kind == "shield"
		if rig_book:
			rig_book.visible = weapon_kind == "tome"
			if weapon_kind == "tome":
				has_custom_armature = true
		var cross_armature := rig.get_node_or_null("Cross_armature") as Node3D
		if cross_armature:
			cross_armature.visible = weapon_kind == "cross"
		if weapon_kind not in ["sword", "shield", "tome", "cross"]:
			var custom_armature := rig.get_node_or_null("%s_armature" % weapon_kind.capitalize()) as Node3D
			if custom_armature:
				custom_armature.visible = true
				has_custom_armature = true

func set_shield_depth(depth: float):
	if depth == current_shield_depth: return
	current_shield_depth = depth
	shield_material.set_shader_parameter("view_depth_scale", depth)
	shield_outline.set_shader_parameter("view_depth_scale", depth)

func set_outlines_enabled(enabled: bool):
	outlines_enabled = enabled
	for entry in outlined_materials:
		var mat := entry["mat"] as ShaderMaterial
		var outline := entry["outline"] as ShaderMaterial
		if mat:
			mat.next_pass = outline if enabled else null

func set_bilinear_enabled(enabled: bool):
	bilinear_enabled = enabled
	var target_shader := WEAPON_SHADER_LINEAR if enabled else WEAPON_SHADER
	for entry in outlined_materials:
		var mat := entry["mat"] as ShaderMaterial
		if mat:
			mat.shader = target_shader

func reset_playback():
	intro_stage = 0
	shield_holding = false
	next_slash = 0
	previous_distance = 0.0
	walk_strength = 0.0
	gesture_action = &""
	gesture_time = 0.0
	gesture_duration = 0.0
	transform = rest_transform
	_reset_book_pose()
	for side in players.size():
		hold_idle(side)
	_sync_visible_weapon()

func set_playback_speed(speed: float):
	for player in players:
		player.speed_scale = speed
	book_playback_speed = maxf(0.0, speed)
	if book_player:
		if book_state == "opening" and book_player.has_animation("OpenBook"):
			var ob := book_player.get_animation("OpenBook")
			book_player.speed_scale = book_playback_speed * maxf(1.0, ob.length / 0.25)
		elif book_state == "closing" and book_player.has_animation("CloseBook"):
			var cb := book_player.get_animation("CloseBook")
			book_player.speed_scale = book_playback_speed * maxf(1.0, cb.length / 0.25)
		else:
			book_player.speed_scale = book_playback_speed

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
	if book_state == "hold" and run.hit_stop_remaining <= 0.0:
		book_hold_timer -= dt * book_playback_speed
		if book_hold_timer <= 0.0 and book_player:
			if book_player.has_animation("CloseBook"):
				var cb := book_player.get_animation("CloseBook")
				book_state = "closing"
				book_player.speed_scale = book_playback_speed * maxf(1.0, cb.length / 0.25)
				book_player.play("CloseBook", 0.02)
			else:
				_reset_book_pose()
	var moving: bool = intro_stage == 0 and run.state == "run" and run.fight < 0 and run.p > previous_distance
	previous_distance = run.p
	walk_strength = move_toward(walk_strength, 1.0 if moving else 0.0, dt * 7.0)
	var phase: float = run.p * TAU * steps_per_tile
	var lateral := sin(phase * 0.5)
	position = rest_transform.origin + Vector3(lateral * walk_bob.x, sin(phase) * walk_bob.y, 0) * walk_strength
	basis = rest_transform.basis * Basis(Vector3.BACK, lateral * deg_to_rad(walk_roll_degrees) * walk_strength)
	var parrying: bool = players[0].is_playing() and players[0].current_animation == sword_parry
	set_shield_depth(1.0 if parrying else 0.25)
	if book_armature:
		book_armature.transform = book_rest_transform
	if not gesture_action.is_empty() and gesture_duration > 0.0:
		if run.hit_stop_remaining <= 0.0:
			gesture_time += dt * atk_mult
		if gesture_time >= gesture_duration:
			gesture_action = &""
			gesture_time = 0.0
			gesture_duration = 0.0
		else:
			var peak := sin(clampf(gesture_time / gesture_duration, 0.0, 1.0) * PI)
			if gesture_action in [&"fireball", &"mend"] and book_armature:
				book_armature.position += Vector3(0.03, 0.025, 0.025) * peak
	_sync_visible_weapon()
