class_name PsxMaterial
extends RefCounted

const SHADER := preload("res://game/rendering/shaders/psx_dungeon.gdshader")
const OUTLINE_SHADER := preload("res://game/rendering/shaders/contour.gdshader")
const OMEN_SHADER := preload("res://game/rendering/shaders/route_omen.gdshader")
const WICK_SHADER := preload("res://game/rendering/shaders/wick.gdshader")

const RED_MATERIALS := ["M_BannerCloth", "M_TorchFlame", "M_GlowingEmbers"]
const EMISSIVE_MATERIALS := ["M_TorchFlame", "M_GlowingEmbers"]

static func apply(root: Node, cache: Dictionary, ceiling_fade: float = 1.0, outline_width: float = 0.0, lift_override: float = 0.04, contrast_override: float = 1.25, light_boost: float = 1.0, rim_strength: float = 0.0) -> void:
	if root == null:
		return
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			if mi.material_override is ShaderMaterial:
				var override_shader := (mi.material_override as ShaderMaterial).shader
				if override_shader == OMEN_SHADER or override_shader == WICK_SHADER:
					continue
			if mi.mesh == null:
				continue
			for surface in mi.mesh.get_surface_count():
				var src := mi.get_active_material(surface)
				if src is ShaderMaterial and (src as ShaderMaterial).shader == SHADER:
					continue
				var tex: Texture2D = null
				var pigment := Color.WHITE
				var mat_name := src.resource_name if src else ""
				var is_emissive := mat_name in EMISSIVE_MATERIALS
				if src is BaseMaterial3D:
					var base := src as BaseMaterial3D
					tex = base.albedo_texture
					pigment = base.albedo_color
					is_emissive = is_emissive or base.emission_enabled
				var is_red := mat_name in RED_MATERIALS
				var effective_fade := 0.0 if is_emissive else ceiling_fade
				var key := "%s|%s|%d|%d|%.2f|%.1f|%.2f|%.2f|%.2f|%.2f" % [
					tex.resource_path if tex else "",
					pigment.to_html(false),
					int(is_emissive),
					int(is_red),
					effective_fade,
					outline_width,
					lift_override,
					contrast_override,
					light_boost,
					rim_strength,
				]
				var mat: ShaderMaterial = cache.get(key)
				if mat == null:
					mat = ShaderMaterial.new()
					mat.shader = SHADER
					if tex:
						mat.set_shader_parameter("atlas", tex)
					mat.set_shader_parameter("pigment", pigment)
					mat.set_shader_parameter("emissive", 1.0 if is_emissive else 0.0)
					mat.set_shader_parameter("preserve_red", 1.0 if is_red else 0.0)
					mat.set_shader_parameter("ceiling_fade", effective_fade)
					mat.set_shader_parameter("lift", lift_override)
					mat.set_shader_parameter("contrast", contrast_override)
					mat.set_shader_parameter("light_boost", light_boost)
					mat.set_shader_parameter("rim_strength", rim_strength)
					if outline_width > 0.0:
						var outline_key := "_outline_%.1f" % outline_width
						var outline: ShaderMaterial = cache.get(outline_key)
						if outline == null:
							outline = ShaderMaterial.new()
							outline.shader = OUTLINE_SHADER
							outline.set_shader_parameter("outline_width", outline_width)
							cache[outline_key] = outline
						mat.next_pass = outline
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
