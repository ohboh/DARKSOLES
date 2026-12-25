extends Node3D

const WEAPON_SHADER := preload("res://game/rendering/shaders/weapon.gdshader")
const WEAPON_SHADER_LINEAR := preload("res://game/rendering/shaders/weapon_linear.gdshader")
const CONTOUR_SHADER := preload("res://game/rendering/shaders/weapon_contour.gdshader")

var _materials: Array[Dictionary] = []
var _bilinear := true
var _outlines := false
var _imbue := 0

func _ready() -> void:
	var model := get_node_or_null("Model")
	if model == null:
		return
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if mesh == null:
			continue
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var original := mesh.get_active_material(0)
		var mat := ShaderMaterial.new()
		mat.shader = WEAPON_SHADER_LINEAR if _bilinear else WEAPON_SHADER
		if original is BaseMaterial3D:
			if original.albedo_texture:
				mat.set_shader_parameter("atlas", original.albedo_texture)
			mat.set_shader_parameter("pigment", original.albedo_color)
		var outline := ShaderMaterial.new()
		outline.shader = CONTOUR_SHADER
		_materials.append({"mat": mat, "outline": outline})
		mesh.material_override = mat
	_apply_style()

func set_style(bilinear: bool, outlines: bool, imbue: int) -> void:
	_bilinear = bilinear
	_outlines = outlines
	_imbue = imbue
	_apply_style()

func _apply_style() -> void:
	var target_shader := WEAPON_SHADER_LINEAR if _bilinear else WEAPON_SHADER
	for entry in _materials:
		var mat := entry["mat"] as ShaderMaterial
		var outline := entry["outline"] as ShaderMaterial
		if mat:
			mat.shader = target_shader
			mat.next_pass = outline if _outlines or _imbue != 0 else null
		if outline:
			outline.set_shader_parameter("imbue_mode", _imbue)
