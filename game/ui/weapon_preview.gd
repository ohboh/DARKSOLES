extends SubViewportContainer
var current_kind := ""
var pivot: Node3D

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var viewport := SubViewport.new()
	viewport.size=Vector2i(300,400)
	viewport.transparent_bg=true
	viewport.gui_disable_input=true
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	add_child(viewport)
	pivot=Node3D.new()
	viewport.add_child(pivot)
	var camera:=Camera3D.new()
	camera.position=Vector3(0,0,1)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=.55
	viewport.add_child(camera)

func show_weapon(kind: String):
	if kind==current_kind: return
	current_kind=kind
	pivot.rotation.y=PI/2 if kind=="shield" else (-0.35 if kind in ["tome", "cross"] else 0.)
	for child in pivot.get_children():
		pivot.remove_child(child)
		child.queue_free()
	if kind == "tome":
		var tome := preload("res://game/player/weapons/dusty_tome.tscn").instantiate() as Node3D
		tome.preview_mode = true
		pivot.add_child(tome)
		var bounds := AABB()
		var has_bounds := false
		for child in tome.find_children("*", "MeshInstance3D", true, false):
			var mesh := child as MeshInstance3D
			if mesh == null or mesh.mesh == null:
				continue
			var rel: Transform3D = mesh.transform
			var anc := mesh.get_parent() as Node3D
			while anc and anc != tome:
				rel = anc.transform * rel
				anc = anc.get_parent() as Node3D
			var aabb: AABB = rel * mesh.get_aabb()
			bounds = aabb if not has_bounds else bounds.merge(aabb)
			has_bounds = true
		if has_bounds:
			var max_dim := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
			var fit := 0.18 / maxf(max_dim, 0.001)
			tome.scale = Vector3.ONE * fit
			tome.position = -bounds.get_center() * fit
			tome.rotation.x = -0.22
		return
	if kind == "cross":
		var source := preload("res://game/player/weapons/stick_cross.tscn").instantiate()
		var meshes := source.find_children("*", "MeshInstance3D")
		var bounds := AABB()
		var has_bounds := false
		for mesh in meshes:
			var aabb: AABB = mesh.transform * mesh.get_aabb()
			bounds = aabb if not has_bounds else bounds.merge(aabb)
			has_bounds = true
		var center := bounds.get_center() if has_bounds else Vector3.ZERO
		for mesh in meshes:
			var model := MeshInstance3D.new()
			model.mesh = mesh.mesh
			model.transform = mesh.transform
			model.position -= center
			var mat := ShaderMaterial.new()
			mat.shader = preload("res://game/rendering/shaders/preview.gdshader")
			var src_mat = mesh.material_override if mesh.material_override else mesh.get_active_material(0)
			if src_mat is ShaderMaterial:
				var pigment = src_mat.get_shader_parameter("pigment")
				if pigment is Color:
					mat.set_shader_parameter("pigment", pigment)
				var atlas = src_mat.get_shader_parameter("atlas")
				if atlas is Texture2D:
					mat.set_shader_parameter("atlas", atlas)
			var outline := ShaderMaterial.new()
			outline.shader = preload("res://game/rendering/shaders/contour.gdshader")
			mat.next_pass = outline
			model.material_override = mat
			pivot.add_child(model)
		source.free()
		return
	var source=preload("res://art/models/weapons_runtime.glb").instantiate()
	var mesh_name="Sword" if kind=="sword" else "Shield"
	for mesh in source.find_children("*","MeshInstance3D"):
		if mesh.name!=mesh_name: continue
		var model:=MeshInstance3D.new()
		model.mesh=mesh.mesh
		model.position=-mesh.get_aabb().get_center()
		var mat:=ShaderMaterial.new()
		mat.shader=preload("res://game/rendering/shaders/preview.gdshader")
		mat.set_shader_parameter("atlas",mesh.get_active_material(0).albedo_texture)
		var outline:=ShaderMaterial.new()
		outline.shader=preload("res://game/rendering/shaders/contour.gdshader")
		mat.next_pass=outline
		model.material_override=mat
		pivot.add_child(model)
	source.free()

func _process(delta):
	if visible and pivot: pivot.rotation.y+=delta*.65
