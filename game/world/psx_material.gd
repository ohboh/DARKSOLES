class_name PsxMaterial
extends RefCounted

const SHADER := preload("res://game/rendering/shaders/psx_dungeon.gdshader")
const SHADER_LINEAR := preload("res://game/rendering/shaders/psx_dungeon_linear.gdshader")
const ILLUSTRATION_SHADER := preload("res://game/rendering/shaders/illustration.gdshader")
const ILLUSTRATION_SHADER_LINEAR := preload("res://game/rendering/shaders/illustration_linear.gdshader")
const OUTLINE_SHADER := preload("res://game/rendering/shaders/contour.gdshader")
const OMEN_SHADER := preload("res://game/rendering/shaders/route_omen.gdshader")
const WICK_SHADER := preload("res://game/rendering/shaders/wick.gdshader")

const RED_MATERIALS := ["M_BannerCloth", "M_TorchFlame", "M_GlowingEmbers"]
const EMISSIVE_MATERIALS := ["M_TorchFlame", "M_GlowingEmbers"]

static var outlines_enabled := false
static var bilinear_enabled := true

static func apply(root: Node, cache: Dictionary, ceiling_fade: float = 1.0, outline_width: float = 0.0, lift_override: float = 0.04, contrast_override: float = 1.25, light_boost: float = 1.0, rim_strength: float = 0.0, uv_scroll: Vector2 = Vector2.ZERO, cave_stars: float = 0.0, detail_tex: Texture2D = null) -> void:
	if root == null:
		return
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if mi.material_override is ShaderMaterial:
				var override_shader := (mi.material_override as ShaderMaterial).shader
				if override_shader == OMEN_SHADER or override_shader == WICK_SHADER:
					continue
			if mi.mesh == null:
				continue
			for surface in mi.mesh.get_surface_count():
				var src := mi.get_active_material(surface)
				if src is ShaderMaterial and ((src as ShaderMaterial).shader == SHADER or (src as ShaderMaterial).shader == SHADER_LINEAR):
					continue
				var tex: Texture2D = null
				var pigment := Color.WHITE
				var mat_name := src.resource_name if src else ""
				var is_emissive := mat_name in EMISSIVE_MATERIALS
				var is_cutout := false
				if src is BaseMaterial3D:
					var base := src as BaseMaterial3D
					tex = base.albedo_texture
					pigment = base.albedo_color
					var has_real_emission: bool = base.emission_enabled and base.emission_energy_multiplier > 0.01 and (
						base.emission_texture != null or (base.emission.r + base.emission.g + base.emission.b) > 0.05
					)
					is_emissive = is_emissive or has_real_emission
					is_cutout = base.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
				if not is_cutout:
					var lower_name := mat_name.to_lower()
					is_cutout = lower_name.contains("crown") or lower_name.contains("corwn") or lower_name.contains("dandelion") or lower_name.contains("lavender") or lower_name.contains("shrub") or lower_name.contains("leaf") or lower_name.contains("fern") or lower_name.contains("grass") or lower_name.contains("bush") or lower_name.contains("reed") or lower_name.contains("vine") or lower_name.contains("clover") or lower_name.contains("flower") or lower_name.contains("lily") or lower_name.contains("duckweed")
				var is_mushroom_glow := mat_name == "Mushroom_Glow"
				var emissive_val: float = 1.0 if is_emissive else (0.55 if is_mushroom_glow else 0.0)
				var is_red := mat_name in RED_MATERIALS
				var effective_fade := 0.0 if (is_emissive or is_mushroom_glow) else ceiling_fade
				var tex_id := (tex.resource_path if not tex.resource_path.is_empty() else str(tex.get_rid().get_id())) if tex != null else ""
				# The modular kit extracts byte-identical copies of each T_* atlas per GLB.
				# Share the shader material so those surfaces can batch together.
				if tex_id.begins_with("res://art/PSX_Dungeon/") and "_T_" in tex_id:
					tex_id = "kit:" + tex_id.get_slice("_T_", 1)
				elif tex_id.begins_with("res://art/PSX_Trees/Models/") and "_psx_" in tex_id:
					tex_id = "trees:" + tex_id.get_slice("_psx_", 1)
				elif tex_id.begins_with("res://art/PSX_Grass/Models/") and "_tex_" in tex_id:
					tex_id = "grass:" + tex_id.get_slice("_tex_", 1)
				var detail_id := (detail_tex.resource_path if not detail_tex.resource_path.is_empty() else str(detail_tex.get_rid().get_id())) if detail_tex != null else ""
				# Material flags below already capture all name-based differences.
				var id_part := tex_id
				var key := "%s|%s|%s|%.2f|%d|%d|%.2f|%.1f|%.2f|%.2f|%.2f|%.2f|%.2f|%.2f|%.1f" % [
					id_part,
					detail_id,
					pigment.to_html(false),
					emissive_val,
					int(is_cutout),
					int(is_red),
					effective_fade,
					outline_width,
					lift_override,
					contrast_override,
					light_boost,
					rim_strength,
					uv_scroll.x,
					uv_scroll.y,
					cave_stars,
				]
				var mat: ShaderMaterial = cache.get(key)
				if mat == null:
					mat = ShaderMaterial.new()
					mat.shader = SHADER_LINEAR if bilinear_enabled else SHADER
					if tex:
						mat.set_shader_parameter("atlas", tex)
					if detail_tex != null:
						mat.set_shader_parameter("detail_atlas", detail_tex)
						mat.set_shader_parameter("use_detail_blend", 1.0)
					else:
						mat.set_shader_parameter("use_detail_blend", 0.0)
					mat.set_shader_parameter("pigment", pigment)
					mat.set_shader_parameter("emissive", emissive_val)
					mat.set_shader_parameter("alpha_cutout", 1.0 if is_cutout else 0.0)
					mat.set_shader_parameter("preserve_red", 1.0 if is_red else 0.0)
					mat.set_shader_parameter("ceiling_fade", effective_fade)
					mat.set_shader_parameter("lift", lift_override)
					mat.set_shader_parameter("contrast", contrast_override)
					mat.set_shader_parameter("light_boost", light_boost)
					mat.set_shader_parameter("rim_strength", rim_strength)
					mat.set_shader_parameter("uv_scroll", uv_scroll)
					mat.set_shader_parameter("cave_stars", cave_stars)
					if outline_width > 0.0:
						mat.set_meta("outline_width", outline_width)
						if outlines_enabled:
							mat.next_pass = _get_outline_material(cache, outline_width)
					cache[key] = mat
				mi.set_surface_override_material(surface, mat)
		elif node is AnimationPlayer:
			var player := node as AnimationPlayer
			var anims := player.get_animation_list()
			if not anims.is_empty():
				var anim_name: StringName = anims[0]
				var anim := player.get_animation(anim_name)
				if anim:
					anim.loop_mode = Animation.LOOP_LINEAR
					player.play(anim_name)
					if anim.length > 0.0:
						player.seek(randf() * anim.length, true)

static func _get_outline_material(cache: Dictionary, outline_width: float) -> ShaderMaterial:
	var outline_key := "_outline_%.1f" % outline_width
	var outline: ShaderMaterial = cache.get(outline_key)
	if outline == null:
		outline = ShaderMaterial.new()
		outline.shader = OUTLINE_SHADER
		outline.set_shader_parameter("outline_width", outline_width)
		cache[outline_key] = outline
	return outline

static func sync_outlines(cache: Dictionary, enabled: bool) -> void:
	outlines_enabled = enabled
	for val in cache.values():
		if val is ShaderMaterial and val.has_meta("outline_width"):
			if enabled:
				val.next_pass = _get_outline_material(cache, float(val.get_meta("outline_width")))
			else:
				val.next_pass = null

static func sync_bilinear(cache: Dictionary, enabled: bool) -> void:
	bilinear_enabled = enabled
	var target_shader := SHADER_LINEAR if enabled else SHADER
	for val in cache.values():
		if val is ShaderMaterial:
			var sh := (val as ShaderMaterial).shader
			if sh == SHADER or sh == SHADER_LINEAR:
				(val as ShaderMaterial).shader = target_shader

static func sync_illustrations(root: Node, enabled: bool) -> void:
	if root == null:
		return
	var target_shader := ILLUSTRATION_SHADER_LINEAR if enabled else ILLUSTRATION_SHADER
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			if mi.material_override is ShaderMaterial:
				var mat := mi.material_override as ShaderMaterial
				if mat.shader == ILLUSTRATION_SHADER or mat.shader == ILLUSTRATION_SHADER_LINEAR:
					mat.shader = target_shader

static func _has_animation_player(node: Node) -> bool:
	for child in node.get_children():
		if child is AnimationPlayer or _has_animation_player(child):
			return true
	return false

static func _is_branch_visible(node: Node, root: Node3D) -> bool:
	var cur: Node = node
	while cur and cur != root:
		if cur is Node3D and not (cur as Node3D).visible:
			return false
		cur = cur.get_parent()
	return true

static func merge_static_meshes(root: Node3D, exclude_roots: Array[Node] = []) -> MeshInstance3D:
	if root == null:
		return null
	var source_meshes: Array[MeshInstance3D] = []
	var grouped: Dictionary = {}
	var surface_count := 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node != root:
			if node in exclude_roots:
				continue
			if node is Node3D and not (node as Node3D).visible:
				continue
			if _has_animation_player(node):
				continue
		for child in node.get_children():
			stack.append(child)
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			if mi.name == "MergedStatic" or mi.mesh == null or not _is_branch_visible(mi, root):
				continue
			if mi.material_override is ShaderMaterial:
				var ov_shader := (mi.material_override as ShaderMaterial).shader
				if ov_shader == OMEN_SHADER or ov_shader == WICK_SHADER:
					continue
			var rel: Transform3D = mi.transform
			var anc := mi.get_parent() as Node3D
			while anc and anc != root:
				rel = anc.transform * rel
				anc = anc.get_parent() as Node3D
			var added_any := false
			for s in mi.mesh.get_surface_count():
				var mat := mi.get_active_material(s)
				if mat is ShaderMaterial and ((mat as ShaderMaterial).shader == SHADER or (mat as ShaderMaterial).shader == SHADER_LINEAR):
					if not grouped.has(mat):
						grouped[mat] = []
					(grouped[mat] as Array).append({"mesh": mi.mesh, "surface": s, "xform": rel})
					surface_count += 1
					added_any = true
			if added_any:
				source_meshes.append(mi)
	if source_meshes.size() < 2 or surface_count < 2:
		return null
	var merged_mesh := ArrayMesh.new()
	for mat in grouped:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for item in grouped[mat]:
			st.append_from(item["mesh"], item["surface"], item["xform"])
		st.set_material(mat)
		st.commit(merged_mesh)
	var batch := MeshInstance3D.new()
	batch.name = "MergedStatic"
	batch.mesh = merged_mesh
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(batch)
	for mi in source_meshes:
		var parent := mi.get_parent()
		if parent:
			parent.remove_child(mi)
		mi.queue_free()
	return batch
