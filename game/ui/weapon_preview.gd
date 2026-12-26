extends Control
const PREVIEW_SHADER := preload("res://game/rendering/shaders/preview.gdshader")
const PREVIEW_SHADER_LINEAR := preload("res://game/rendering/shaders/preview_linear.gdshader")
const METAL_PREVIEW_SHADER := preload("res://game/rendering/shaders/preview_metal.gdshader")
const OUTLINE_SHADER := preload("res://game/rendering/shaders/contour.gdshader")
var current_kind := ""
var current_model: Mesh
var pivot: Node3D
var viewport: SubViewport
var display: TextureRect
var bilinear_enabled := true
var outlines_enabled := false
var preview_materials: Array[Dictionary] = []
# Idle mesh measurements after applying the display rotation, in rig units.
# Radius includes every angle of the turntable. Keep gameplay origins untouched.
const PREVIEW_FRAMES := {
	"tome": {"rotation": Vector3(0.35, 0.45, 0.0), "center": Vector3(0.012636, 0.050539, -0.055648), "height": 0.10652, "radius": 0.04423},
	"crossbow": {"rotation": Vector3(-0.5, 0.35, -0.35), "center": Vector3(0.036515, -0.064308, -0.057215), "height": 0.1916, "radius": 0.18748},
	"branch": {"rotation": Vector3(0, 0, -0.32), "center": Vector3(-0.013952, 0.151358, 0.021616), "height": 0.56723, "radius": 0.1276},
}
var _framed_rig: Node3D

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	viewport = SubViewport.new()
	viewport.size=Vector2i(300,400)
	viewport.transparent_bg=true
	viewport.gui_disable_input=true
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	add_child(viewport)
	display = TextureRect.new()
	display.set_anchors_preset(Control.PRESET_FULL_RECT)
	display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display.stretch_mode = TextureRect.STRETCH_SCALE
	display.texture = viewport.get_texture()
	display.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if bilinear_enabled else CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(display)
	pivot=Node3D.new()
	viewport.add_child(pivot)
	var camera:=Camera3D.new()
	camera.position=Vector3(0,0,1)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=.55
	viewport.add_child(camera)

func _make_preview_material(atlas_tex: Texture2D = null, pigment_color = null) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = PREVIEW_SHADER_LINEAR if bilinear_enabled else PREVIEW_SHADER
	if atlas_tex != null:
		mat.set_shader_parameter("atlas", atlas_tex)
	if pigment_color is Color:
		mat.set_shader_parameter("pigment", pigment_color)
	var outline := ShaderMaterial.new()
	outline.shader = OUTLINE_SHADER
	mat.next_pass = outline if outlines_enabled else null
	preview_materials.append({"mat": mat, "outline": outline})
	return mat

func _make_metal_preview_material(source_material: BaseMaterial3D) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = METAL_PREVIEW_SHADER
	mat.set_shader_parameter("metal_color", source_material.albedo_color)
	mat.set_shader_parameter("metallic", source_material.metallic)
	mat.set_shader_parameter("roughness", source_material.roughness)
	var outline := ShaderMaterial.new()
	outline.shader = OUTLINE_SHADER
	mat.next_pass = outline if outlines_enabled else null
	preview_materials.append({"mat": mat, "outline": outline})
	return mat

func sync_render_size(world_size: Vector2i):
	if viewport == null:
		return
	var frac_x := clampf(anchor_right - anchor_left, 0.05, 1.0)
	var frac_y := clampf(anchor_bottom - anchor_top, 0.05, 1.0)
	viewport.size = Vector2i(maxi(32, roundi(float(world_size.x) * frac_x)), maxi(32, roundi(float(world_size.y) * frac_y)))
	if is_instance_valid(_framed_rig):
		_fit_preview(_framed_rig)

func _fit_preview(rig: Node3D):
	var frame: Dictionary = PREVIEW_FRAMES[current_kind]
	var height := viewport.get_camera_3d().size
	var width := height * viewport.size.aspect()
	var fit := minf(height * 0.78 / frame.height, width * 0.44 / frame.radius)
	var orientation := Basis.from_euler(frame.rotation)
	if current_kind == "branch":
		# Stand the long axis upright before tilting it for display.
		var branch := rig.get_node("Branch_armature/Bone/Branch") as MeshInstance3D
		var pose := rig.global_basis.inverse() * branch.global_basis
		orientation *= pose.orthonormalized().inverse()
	rig.transform = Transform3D(orientation * fit, -frame.center * fit)

func set_bilinear_enabled(enabled: bool):
	bilinear_enabled = enabled
	if display != null:
		display.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if enabled else CanvasItem.TEXTURE_FILTER_NEAREST
	var target_shader := PREVIEW_SHADER_LINEAR if enabled else PREVIEW_SHADER
	for entry in preview_materials:
		var mat := entry["mat"] as ShaderMaterial
		if mat:
			mat.shader = target_shader

func set_outlines_enabled(enabled: bool):
	outlines_enabled = enabled
	for entry in preview_materials:
		var mat := entry["mat"] as ShaderMaterial
		var outline := entry["outline"] as ShaderMaterial
		if mat:
			mat.next_pass = outline if enabled else null

func _show_imported_model(path: String, target_extent: float):
	var source_root := load(path).instantiate() as Node3D
	pivot.add_child(source_root)
	var source_inverse := source_root.global_transform.affine_inverse()
	var parts: Array[Dictionary] = []
	var bounds := AABB()
	var has_bounds := false
	var source_meshes: Array = source_root.find_children("*", "MeshInstance3D", true, false)
	if source_root is MeshInstance3D:
		source_meshes.push_front(source_root)
	for mesh in source_meshes:
		var mesh_transform: Transform3D = source_inverse * mesh.global_transform
		var mesh_bounds: AABB = mesh_transform * mesh.get_aabb()
		bounds = mesh_bounds if not has_bounds else bounds.merge(mesh_bounds)
		has_bounds = true
		parts.append({"mesh": mesh.mesh, "transform": mesh_transform, "material": mesh.get_active_material(0)})
	source_root.free()
	if not has_bounds:
		return
	var camera := viewport.get_camera_3d()
	var visible_half_width: float = camera.size * viewport.size.aspect() * 0.5
	var visible_half_height: float = camera.size * 0.5
	var safe_rotation_radius: float = minf(visible_half_width, visible_half_height) * 0.82
	var model_radius: float = bounds.size.length() * 0.5
	var mesh_scale: float = safe_rotation_radius / maxf(model_radius, 0.001)
	mesh_scale *= target_extent / 0.36
	var center := bounds.get_center()
	for part in parts:
		var model := MeshInstance3D.new()
		model.mesh = part["mesh"]
		model.transform = part["transform"]
		model.position = (model.position - center) * mesh_scale
		model.scale *= mesh_scale
		var src_mat = part["material"]
		var atlas_tex: Texture2D = null
		var pigment_color = null
		if src_mat is ShaderMaterial:
			var atlas = src_mat.get_shader_parameter("atlas")
			if atlas is Texture2D:
				atlas_tex = atlas
			pigment_color = src_mat.get_shader_parameter("pigment")
		elif src_mat is BaseMaterial3D:
			atlas_tex = src_mat.albedo_texture
			pigment_color = src_mat.albedo_color
			if src_mat.metallic > 0.5 and atlas_tex == null:
				model.material_override = _make_metal_preview_material(src_mat)
			else:
				model.material_override = _make_preview_material(atlas_tex, pigment_color)
		else:
			model.material_override = _make_preview_material(atlas_tex, pigment_color)
		pivot.add_child(model)

func warmup():
	# Compile the skinned preview shader without displaying a pickup on the title.
	show_weapon("tome")
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	if not visible:
		show_weapon("")

func show_weapon(kind: String, loot_model: Mesh = null):
	if kind == current_kind and loot_model == current_model: return
	current_kind=kind
	current_model = loot_model
	_framed_rig = null
	if kind in ["wraps", "prosthetic"]:
		pivot.rotation = Vector3(0.32, -0.35, -0.18) if kind == "wraps" else Vector3(0.18, -0.55, -0.2)
	else:
		pivot.rotation=Vector3(0., PI/2 if kind=="shield" else (-0.35 if kind in ["tome", "cross"] else 0.), 0.)
	preview_materials.clear()
	for child in pivot.get_children():
		pivot.remove_child(child)
		child.queue_free()
	if kind.is_empty():
		return
	if loot_model:
		var model := MeshInstance3D.new()
		model.mesh = loot_model
		var bounds := loot_model.get_aabb()
		var fit := minf(0.42 / bounds.size.y, 0.48 * viewport.size.aspect() / bounds.size.z)
		model.scale = Vector3.ONE * fit
		model.position = -bounds.get_center() * fit
		var source_material := loot_model.surface_get_material(0) as BaseMaterial3D
		model.material_override = _make_preview_material(source_material.albedo_texture, source_material.albedo_color)
		pivot.rotation.y = PI * 0.5
		pivot.add_child(model)
		return
	if kind in PREVIEW_FRAMES:
		var rig := preload("res://art/models/weapons_runtime.glb").instantiate() as Node3D
		var prefix := kind.capitalize()
		for child in rig.get_children():
			if child.name != prefix + "_armature" and child.name != "AnimationPlayer":
				child.free()
		pivot.add_child(rig)
		for mesh in rig.find_children("*", "MeshInstance3D", true, false):
			var material = mesh.get_active_material(0)
			mesh.material_override = _make_preview_material(material.albedo_texture)
		var player := rig.get_node("AnimationPlayer") as AnimationPlayer
		var idle := player.get_animation(prefix + "_Idle").duplicate() as Animation
		for track in range(idle.get_track_count() - 1, -1, -1):
			if not str(idle.track_get_path(track)).begins_with(prefix + "_armature/"):
				idle.remove_track(track)
		player.remove_animation_library("")
		var library := AnimationLibrary.new()
		library.add_animation("Idle", idle)
		player.add_animation_library("", library)
		player.play("Idle")
		player.seek(0.0, true)
		player.pause()
		_framed_rig = rig
		_fit_preview(rig)
		return
	if kind == "wraps":
		_show_imported_model("res://art/models/worn_cloth.glb", 0.36)
		return
	if kind == "prosthetic":
		_show_imported_model("res://art/models/arm.glb", 0.42)
		return
	var source=preload("res://art/models/weapons_runtime.glb").instantiate()
	var mesh_name="Sword" if kind=="sword" else ("Shield" if kind=="shield" else "Cross")
	for mesh in source.find_children("*","MeshInstance3D"):
		if mesh.name != mesh_name: continue
		var model:=MeshInstance3D.new()
		model.mesh=mesh.mesh
		if kind == "cross":
			# Preserve the imported proportions and fit the upright cross to the preview.
			model.rotation = Vector3(0.0, PI * 0.5, PI)
			var imported_scale: Vector3 = mesh.scale.abs()
			model.scale = imported_scale * (0.36 / (imported_scale.y * mesh.get_aabb().size.y))
			model.position = -(model.basis * mesh.get_aabb().get_center())
		else:
			model.position=-mesh.get_aabb().get_center()
		var src_mat = mesh.get_active_material(0)
		var atlas_tex: Texture2D = src_mat.albedo_texture if (src_mat is BaseMaterial3D and src_mat.albedo_texture) else null
		model.material_override = _make_preview_material(atlas_tex)
		pivot.add_child(model)
	source.free()

func _process(delta):
	if visible and pivot: pivot.rotation.y+=delta*.65
