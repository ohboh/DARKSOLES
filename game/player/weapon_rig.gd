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
var outlined_materials: Array[Dictionary] = []
var outlines_enabled := false
@export_group("Impact timing")
## Seconds into each slash at which damage lands.
@export var slash_impact_times := PackedFloat32Array([0.20, 0.20, 0.20])
@export_range(0.0, 1.0, 0.01) var bash_impact_time := 0.33


@export var sword_slashes: Array[StringName] = [&"Sword_Slash_1", &"Sword_Slash_2", &"Sword_Slash_3"]
@export var sword_parry: StringName = &"Sword_Parry"
@export var sword_return: StringName = &"Sword_toIdle"
@export var shield_return: StringName = &"Shield_toIdle"
@export var shield_use: StringName = &"Shield_Use"
@export var shield_bash: StringName = &"Shield_Bash"
@export var shield_parry: StringName = &"Shield_Parry"
var players: Array[AnimationPlayer] = []
@export_enum("sword", "shield", "tome", "cross") var weapon_kind := "sword":
	set(value):
		weapon_kind = value
		if is_inside_tree():
			_sync_visible_weapon()
var placeholder_nodes: Dictionary = {}
var placeholder_rests: Dictionary = {}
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
	for pair in [["cross", "CrossPlaceholder"]]:
		var node := get_node_or_null(pair[1]) as Node3D
		if node:
			placeholder_nodes[pair[0]] = node
			placeholder_rests[pair[0]] = node.transform
			for pm in node.find_children("*", "MeshInstance3D", true, false):
				var pmi := pm as MeshInstance3D
				pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var pmat = pmi.material_override if pmi.material_override else pmi.get_active_material(0)
				if pmat is ShaderMaterial and pmat.next_pass is ShaderMaterial:
					var poutline := pmat.next_pass as ShaderMaterial
					outlined_materials.append({"mat": pmat, "outline": poutline})
					pmat.next_pass = poutline if outlines_enabled else null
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
		preview.play("OpenBook" if weapon_kind == "tome" else ("Sword_Idle" if weapon_kind == "sword" else "Shield_Idle"))
		preview.seek(0, true)
		preview.pause()
		return
	if camera:
		camera.current = false
		rig.remove_child(camera)
		camera.queue_free()
	var source: AnimationPlayer = rig.get_node("AnimationPlayer")
	source.active = false
	for side in ["Sword", "Shield"]:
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
		material.shader = preload("res://game/rendering/shaders/weapon.gdshader")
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
	for side in ["Sword", "Shield"]:
		var root: Node3D = rig.get_node(side + "_armature")
		weapon_roots.append(root)
	reset_playback()

func emit_strike(action: StringName):
	strike.emit(action)

func hold_idle(side: int):
	var clip: StringName = &"Sword_Idle" if side == 0 else &"Shield_Idle"
	# Apply the idle immediately before pausing, without retaining the previous blend.
	players[side].play(clip, 0.0)
	players[side].seek(0, true)
	players[side].pause()

func start_run():
	reset_playback()
	intro_stage = 1
	players[1].play(shield_return, 0.0)
	players[1].seek(0, true)
	players[1].pause()
	players[0].play(sword_draw, 0.0)
	if weapon_kind == "sword": get_tree().call_group("game_audio", "play", "draw")
	players[0].advance(0)

func finish_action(clip: StringName, side: int):
	if intro_stage > 0:
		if intro_stage == 1 and side == 0 and clip == sword_draw:
			intro_stage = 2
			play_clip(0, sword_return)
		elif intro_stage == 2 and side == 0 and clip == sword_return:
			hold_idle(0)
			intro_stage = 3
			play_clip(1, shield_return)
		elif intro_stage == 3 and side == 1 and clip == shield_return:
			hold_idle(1)
			intro_stage = 0
		return
	var return_clip := sword_return if side == 0 else shield_return
	if clip != return_clip and players[side].has_animation(return_clip):
		play_clip(side, return_clip)
	else:
		hold_idle(side)

func play_clip(side: int, clip: StringName):
	if players[side].has_animation(clip):
		players[side].play(clip, 0.04)
		if clip in sword_slashes: get_tree().call_group("game_audio", "play", "swing")
		elif clip == shield_bash: get_tree().call_group("game_audio", "play", "bash")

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
			gesture_action = action
			gesture_time = 0.0
			gesture_duration = 0.50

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
		if weapon_kind not in ["sword", "shield", "tome"]:
			var custom_armature := rig.get_node_or_null("%s_armature" % weapon_kind.capitalize()) as Node3D
			if custom_armature:
				custom_armature.visible = true
				has_custom_armature = true
	for kind in placeholder_nodes:
		var node := placeholder_nodes[kind] as Node3D
		if node:
			node.visible = (weapon_kind == kind) and not has_custom_armature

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

func reset_playback():
	intro_stage = 0
	next_slash = 0
	previous_distance = 0.0
	walk_strength = 0.0
	gesture_action = &""
	gesture_time = 0.0
	gesture_duration = 0.0
	transform = rest_transform
	for kind in placeholder_nodes:
		var node := placeholder_nodes[kind] as Node3D
		if node and placeholder_rests.has(kind):
			node.transform = placeholder_rests[kind]
	_reset_book_pose()
	for side in 2:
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
	for kind in placeholder_nodes:
		var node := placeholder_nodes[kind] as Node3D
		if node and placeholder_rests.has(kind):
			node.transform = placeholder_rests[kind]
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
			elif gesture_action == &"banish" and placeholder_nodes.has("cross"):
				var cross := placeholder_nodes["cross"] as Node3D
				cross.position += Vector3(-0.095, 0.09, -0.09) * peak
				cross.rotate_x(-0.18 * peak)
	_sync_visible_weapon()
