@tool
extends Node3D

# The closed tome is baked from Tome_Idle. Only the crossbow needs assembly.
func _ready():
	var source := preload("res://art/models/weapons_runtime.glb").instantiate()
	var materials := {}
	for item in get_children():
		var model: Node3D = item.get_node("Model")
		# Single meshes and their transforms are authored directly in the scene.
		if model is MeshInstance3D:
			continue
		var prefix: String = item.kind.capitalize()
		var parts := source.get_node(prefix + "_armature").find_children("*", "MeshInstance3D", true, false)
		var bounds: AABB = parts[0].mesh.get_aabb()
		for part in parts:
			bounds = bounds.merge(part.mesh.get_aabb())
			var original = part.get_active_material(0)
			if not materials.has(original):
				var mat := original.duplicate() as StandardMaterial3D
				mat.metallic = 0.1
				mat.roughness = 0.72
				mat.cull_mode = BaseMaterial3D.CULL_DISABLED
				materials[original] = mat
			part.material_override = materials[original]
		if item.kind == "crossbow":
			for part in parts:
				var piece := MeshInstance3D.new()
				piece.mesh = part.mesh
				piece.material_override = part.material_override
				piece.position = -bounds.get_center()
				model.add_child(piece)
	source.free()
