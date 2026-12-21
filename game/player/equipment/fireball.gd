extends Node3D

@onready var visual: Node3D = $Visual
@onready var sparks: GPUParticles3D = $Visual/Sparks
@onready var impact_blast: Node3D = $ImpactBlast
@onready var flash_mesh: MeshInstance3D = $ImpactBlast/Flash
@onready var hit_particles: GPUParticles3D = $ImpactBlast/Hit
@onready var crackle_particles: GPUParticles3D = $ImpactBlast/Crackle

var _blast_t := 0.0
var _blast_dur := 0.72
var _flash_mat: ShaderMaterial

func _ready():
	if flash_mesh and flash_mesh.material_override is ShaderMaterial:
		_flash_mat = flash_mesh.material_override as ShaderMaterial
	reset()

func update_flight(active: bool, start_pos: Vector3, target_pos: Vector3, progress: float):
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
	visual.visible = false
	sparks.emitting = false
	impact_blast.global_position = world_pos
	impact_blast.visible = true
	_blast_t = _blast_dur
	if _flash_mat:
		_flash_mat.set_shader_parameter("decay", 0.0)
	hit_particles.restart()
	hit_particles.emitting = true
	crackle_particles.restart()
	crackle_particles.emitting = true

func reset():
	if visual:
		visual.visible = false
	if sparks:
		sparks.emitting = false
	if impact_blast:
		impact_blast.visible = false
	if hit_particles:
		hit_particles.emitting = false
	if crackle_particles:
		crackle_particles.emitting = false
	if _flash_mat:
		_flash_mat.set_shader_parameter("decay", 1.0)
	_blast_t = 0.0

func _process(delta: float):
	if _blast_t <= 0.0:
		return
	_blast_t = maxf(0.0, _blast_t - delta)
	var elapsed: float = _blast_dur - _blast_t
	if _flash_mat:
		_flash_mat.set_shader_parameter("decay", clampf(elapsed / 0.26, 0.0, 1.0))
	if _blast_t <= 0.0:
		impact_blast.visible = false
