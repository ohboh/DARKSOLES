@tool
extends Node3D

const ALBEDO_TEX := preload("res://art/models/simple-animated-book (1)/textures/Base_albedo.jpg")
const WEAPON_SHADER := preload("res://game/rendering/shaders/weapon.gdshader")
const PREVIEW_SHADER := preload("res://game/rendering/shaders/preview.gdshader")
const CONTOUR_SHADER := preload("res://game/rendering/shaders/contour.gdshader")

@export var preview_mode := false

var anim_player: AnimationPlayer
var anim_state := "idle"
var hold_timer := 0.0
var playback_speed := 1.0

func _ready():
	var model := get_node_or_null("Model")
	if model == null:
		return
	for cam in model.find_children("*", "Camera3D", true, false):
		if cam.get_parent():
			cam.get_parent().remove_child(cam)
		cam.queue_free()
	for light in model.find_children("*", "Light3D", true, false):
		if light.get_parent():
			light.get_parent().remove_child(light)
		light.queue_free()
	for child in model.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := ShaderMaterial.new()
		mat.shader = PREVIEW_SHADER if preview_mode else WEAPON_SHADER
		mat.set_shader_parameter("atlas", ALBEDO_TEX)
		mat.set_shader_parameter("pigment", Color.WHITE)
		if not preview_mode:
			mat.set_shader_parameter("view_depth_scale", 1.0)
		var outline := ShaderMaterial.new()
		outline.shader = CONTOUR_SHADER
		mat.next_pass = outline
		mi.material_override = mat
	anim_player = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim_player:
		anim_player.stop()
		if not anim_player.animation_finished.is_connected(_on_animation_finished):
			anim_player.animation_finished.connect(_on_animation_finished)
	if preview_mode:
		set_open_preview()
	else:
		reset_pose()

func _process(delta: float):
	if Engine.is_editor_hint() or preview_mode:
		return
	if anim_state == "hold":
		hold_timer -= delta * playback_speed
		if hold_timer <= 0.0:
			_play_close()

func reset_pose():
	anim_state = "idle"
	hold_timer = 0.0
	if anim_player and anim_player.has_animation("OpenBook"):
		anim_player.play("OpenBook", 0.0)
		anim_player.seek(0.0, true)
		anim_player.pause()

func set_open_preview():
	anim_state = "preview"
	hold_timer = 0.0
	if anim_player and anim_player.has_animation("OpenBook"):
		var anim := anim_player.get_animation("OpenBook")
		anim_player.play("OpenBook", 0.0)
		anim_player.seek(anim.length * 0.55, true)
		anim_player.pause()

func play_cast(_action: StringName = &"fireball"):
	if anim_player == null:
		return
	if anim_player.has_animation("OpenBook"):
		var anim := anim_player.get_animation("OpenBook")
		anim_state = "opening"
		hold_timer = 0.0
		anim_player.speed_scale = playback_speed * maxf(1.0, anim.length / 0.25)
		anim_player.play("OpenBook", 0.02)

func set_playback_speed(speed: float):
	playback_speed = maxf(0.0, speed)
	if anim_player == null:
		return
	if anim_state == "opening" and anim_player.has_animation("OpenBook"):
		var anim := anim_player.get_animation("OpenBook")
		anim_player.speed_scale = playback_speed * maxf(1.0, anim.length / 0.25)
	elif anim_state == "closing" and anim_player.has_animation("CloseBook"):
		var anim := anim_player.get_animation("CloseBook")
		anim_player.speed_scale = playback_speed * maxf(1.0, anim.length / 0.25)
	else:
		anim_player.speed_scale = playback_speed

func _play_close():
	if anim_player and anim_player.has_animation("CloseBook"):
		var anim := anim_player.get_animation("CloseBook")
		anim_state = "closing"
		anim_player.speed_scale = playback_speed * maxf(1.0, anim.length / 0.25)
		anim_player.play("CloseBook", 0.02)
	else:
		reset_pose()

func _on_animation_finished(anim_name: StringName):
	if anim_state == "opening" and anim_name == &"OpenBook":
		anim_state = "hold"
		hold_timer = 0.18
		anim_player.pause()
	elif anim_state == "closing" and anim_name == &"CloseBook":
		reset_pose()
