extends Node3D

@onready var visual: Node3D = $Visual
@onready var base_visual_scale := visual.scale
@onready var base_blast_scale: Vector3 = $ImpactBlast.scale
@onready var sparks: GPUParticles3D = $Visual/Sparks
@onready var cast_flare: Node3D = $CastFlare
@onready var cast_flare_mesh: MeshInstance3D = $CastFlare/Pivot/Flare1
@onready var impact_blast: Node3D = $ImpactBlast
@onready var impact_flare_mesh: MeshInstance3D = $ImpactBlast/FlareUp
@onready var burst_sparks: GPUParticles3D = $ImpactBlast/BurstSparks

const _CAST_DUR := 0.38
const _BLAST_DUR := 0.62
const _BLAST_FLARE_DUR := 0.46

var _was_active := false
var _cast_t := 0.0
var _blast_t := 0.0
var _cast_mat: ShaderMaterial
var _impact_mat: ShaderMaterial

func _ready():
	if cast_flare_mesh and cast_flare_mesh.material_override is ShaderMaterial:
		_cast_mat = cast_flare_mesh.material_override as ShaderMaterial
	if impact_flare_mesh and impact_flare_mesh.material_override is ShaderMaterial:
		_impact_mat = impact_flare_mesh.material_override as ShaderMaterial
	reset()

func update_flight(active: bool, start_pos: Vector3, target_pos: Vector3, progress: float):
	if active and not _was_active:
		cast_flare.global_position = start_pos
		if start_pos.distance_squared_to(target_pos) > 0.001:
			cast_flare.look_at(target_pos, Vector3.UP)
		cast_flare.visible = true
		_cast_t = _CAST_DUR
		if _cast_mat:
			_cast_mat.set_shader_parameter("grow_amount", 0.0)
	_was_active = active
	visual.visible = active
	if sparks.emitting != active:
		sparks.emitting = active
	if not active:
		return
	var u: float = clampf(progress, 0.0, 1.0)
	global_position = start_pos.lerp(target_pos, u) + Vector3.UP * (sin(u * PI) * 0.14)
	if global_position.distance_squared_to(target_pos) > 0.001:
		look_at(target_pos, Vector3.UP)

func trigger_impact(world_pos: Vector3):
	_was_active = false
	visual.visible = false
	sparks.emitting = false
	impact_blast.global_position = world_pos
	impact_blast.global_rotation = Vector3(0.0, global_rotation.y, 0.0)
	impact_blast.visible = true
	_blast_t = _BLAST_DUR
	if _impact_mat:
		_impact_mat.set_shader_parameter("grow_amount", 0.0)
	burst_sparks.restart()
	burst_sparks.emitting = true

func warmup(world_pos: Vector3):
	global_position = world_pos
	visual.visible = true
	sparks.emitting = true
	cast_flare.global_position = world_pos
	cast_flare.visible = true
	if _cast_mat:
		_cast_mat.set_shader_parameter("grow_amount", 0.5)
	impact_blast.global_position = world_pos
	impact_blast.visible = true
	if _impact_mat:
		_impact_mat.set_shader_parameter("grow_amount", 0.5)
	burst_sparks.restart()
	burst_sparks.emitting = true

func reset():
	_was_active = false
	_cast_t = 0.0
	_blast_t = 0.0
	if visual:
		visual.visible = false
	if sparks:
		sparks.emitting = false
	if cast_flare:
		cast_flare.visible = false
	if impact_blast:
		impact_blast.visible = false
	if burst_sparks:
		burst_sparks.emitting = false
	if _cast_mat:
		_cast_mat.set_shader_parameter("grow_amount", 0.0)
	if _impact_mat:
		_impact_mat.set_shader_parameter("grow_amount", 0.0)

func _process(delta: float):
	if _cast_t > 0.0:
		_cast_t = maxf(0.0, _cast_t - delta)
		if _cast_mat:
			_cast_mat.set_shader_parameter("grow_amount", clampf((_CAST_DUR - _cast_t) / _CAST_DUR, 0.0, 1.0))
		if _cast_t <= 0.0 and cast_flare:
			cast_flare.visible = false
	if _blast_t > 0.0:
		_blast_t = maxf(0.0, _blast_t - delta)
		if _impact_mat:
			_impact_mat.set_shader_parameter("grow_amount", clampf((_BLAST_DUR - _blast_t) / _BLAST_FLARE_DUR, 0.0, 1.0))
		if _blast_t <= 0.0 and impact_blast:
			impact_blast.visible = false
