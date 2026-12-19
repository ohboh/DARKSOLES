@tool
extends "res://game/enemies/enemy.gd"

@export_range(0.,.35,.01) var squash := .17
@export var size_scale_range := Vector2(0.68, 1.30)
@export var hue_palette := PackedFloat32Array([0.0, -1.75, 2.45, 1.35, -2.75, 0.55])

@onready var base_pose: Transform3D = sprite.transform
@onready var base_glow_y: float = glow.position.y

func start_encounter(depth: float):
	super.start_encounter(depth)
	if Engine.is_editor_hint() or sprite == null or glow == null:
		return
	var size_scale: float = randf_range(size_scale_range.x, size_scale_range.y)
	var width_mult: float = randf_range(0.92, 1.12)
	rest_pose = base_pose
	rest_pose.basis = base_pose.basis.scaled(Vector3(size_scale * width_mult, size_scale, 1.0))
	rest_pose.origin.y = 0.854 * size_scale + 0.016
	sprite.transform = rest_pose
	glow.position.y = base_glow_y * size_scale
	if not hue_palette.is_empty() and sprite.material_override != null:
		var hue_shift: float = hue_palette[randi_range(0, hue_palette.size() - 1)] + randf_range(-0.18, 0.18)
		sprite.material_override.set_shader_parameter("hue_shift", hue_shift)
	voice_pitch = clampf(1.0 / sqrt(size_scale), 0.82, 1.22)

func animate(dt:float,clock:float):
	super.animate(dt,clock)
	var compression=squash*(1.-timer/dur) if mode=="wind" else .035*(.5+.5*sin(clock*3.))
	sprite.scale.x=rest_pose.basis.get_scale().x*(1.+compression)
	sprite.scale.y=rest_pose.basis.get_scale().y*(1.-compression)
	sprite.position.y=rest_pose.origin.y - 0.854 * rest_pose.basis.get_scale().y * compression
