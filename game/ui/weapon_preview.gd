extends Control
const PREVIEW_SHADER := preload("res://game/rendering/shaders/preview.gdshader")
const PREVIEW_SHADER_LINEAR := preload("res://game/rendering/shaders/preview_linear.gdshader")
const OUTLINE_SHADER := preload("res://game/rendering/shaders/contour.gdshader")
var current_kind := ""
var pivot: Node3D
var viewport: SubViewport
var display: TextureRect
var bilinear_enabled := true
var outlines_enabled := false
var preview_materials: Array[Dictionary] = []

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	viewport = SubViewport.new()
	viewport.size=Vector2i(300,400)
	viewport.transparent_bg=true
	viewport.gui_disable_input=true
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_WHEN_PARENT_VISIBLE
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

func sync_render_size(world_size: Vector2i):
	if viewport == null:
		return
	var frac_x := clampf(anchor_right - anchor_left, 0.05, 1.0)
	var frac_y := clampf(anchor_bottom - anchor_top, 0.05, 1.0)
	viewport.size = Vector2i(maxi(32, roundi(float(world_size.x) * frac_x)), maxi(32, roundi(float(world_size.y) * frac_y)))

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

func show_weapon(kind: String):
	if kind==current_kind: return
	current_kind=kind
	if kind=="wraps":
		pivot.rotation=Vector3(0.32, -0.35, -0.18)
	else:
		pivot.rotation=Vector3(0., PI/2 if kind=="shield" else (-0.35 if kind in ["tome", "cross"] else 0.), 0.)
	preview_materials.clear()
	for child in pivot.get_children():
		pivot.remove_child(child)
		child.queue_free()
	if kind == "tome":
		var rig := preload("res://art/models/weapons_runtime.glb").instantiate() as Node3D
		for child_name in ["Camera", "Sword_armature", "Shield_armature", "Cross_armature", "Armature.001", "Cross", "post_01"]:
			var unwanted := rig.get_node_or_null(child_name)
			if unwanted:
				rig.remove_child(unwanted)
				unwanted.queue_free()
		pivot.add_child(rig)
		var fallback_tex := preload("res://art/models/textures/Base_albedo.jpg")
		for child in rig.find_children("*", "MeshInstance3D", true, false):
			var mesh := child as MeshInstance3D
			if mesh == null or mesh.mesh == null:
				continue
			var src_mat = mesh.get_active_material(0)
			var tex: Texture2D = src_mat.albedo_texture if (src_mat is BaseMaterial3D and src_mat.albedo_texture) else fallback_tex
			mesh.material_override = _make_preview_material(tex)
		var src_ap := rig.get_node_or_null("AnimationPlayer") as AnimationPlayer
		if src_ap and src_ap.has_animation("OpenBook"):
			var anim := src_ap.get_animation("OpenBook").duplicate() as Animation
			for track in range(anim.get_track_count() - 1, -1, -1):
				if not str(anim.track_get_path(track)).begins_with("Book_armature/"):
					anim.remove_track(track)
			rig.remove_child(src_ap)
			src_ap.queue_free()
			var book_ap := AnimationPlayer.new()
			rig.add_child(book_ap)
			var lib := AnimationLibrary.new()
			lib.add_animation("OpenBook", anim)
			book_ap.add_animation_library("", lib)
			book_ap.play("OpenBook", 0.0)
			book_ap.seek(anim.length * 0.55, true)
			book_ap.pause()
		rig.scale = Vector3.ONE * 1.15
		rig.rotation = Vector3(-0.22, PI, 0.0)
		rig.position = Vector3(0.0, -0.02, 0.0)
		return
	if kind == "wraps":
		var scene_res: PackedScene = preload("res://game/encounters/wraps.tscn")
		var scene_root: Node = scene_res.instantiate()
		var meshes := scene_root.find_children("*", "MeshInstance3D")
		var bounds := AABB()
		var has_bounds := false
		for mesh in meshes:
			var aabb: AABB = mesh.transform * mesh.get_aabb()
			bounds = aabb if not has_bounds else bounds.merge(aabb)
			has_bounds = true
		var center := bounds.get_center() if has_bounds else Vector3.ZERO
		var mesh_scale: float = 1.15
		for mesh in meshes:
			var model := MeshInstance3D.new()
			model.mesh = mesh.mesh
			model.transform = mesh.transform
			model.position = (model.position - center) * mesh_scale
			model.scale *= mesh_scale
			var src_mat = mesh.material_override if mesh.material_override else mesh.get_active_material(0)
			var pigment_color = null
			var atlas_tex: Texture2D = null
			if src_mat is ShaderMaterial:
				pigment_color = src_mat.get_shader_parameter("pigment")
				var atlas = src_mat.get_shader_parameter("atlas")
				if atlas is Texture2D:
					atlas_tex = atlas
			model.material_override = _make_preview_material(atlas_tex, pigment_color)
			pivot.add_child(model)
		scene_root.free()
		return
	var source=preload("res://art/models/weapons_runtime.glb").instantiate()
	var mesh_name="Sword" if kind=="sword" else ("Shield" if kind=="shield" else "Cross")
	for mesh in source.find_children("*","MeshInstance3D"):
		var matches: bool = mesh.name == mesh_name or (kind == "cross" and mesh.name == "post_01")
		if not matches: continue
		var model:=MeshInstance3D.new()
		model.mesh=mesh.mesh
		if kind == "cross":
			model.rotation = Vector3(0.0, PI * 0.5, PI)
			model.scale = Vector3.ONE * 2.0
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
