@tool
extends Node3D

@export_enum("sword", "shield", "branch", "crossbow", "cross", "tome") var kind := "sword"
@export var actions: Array[String] = []
@export var hit_size := Vector3(0.38, 0.12, 0.38)

func hit_distance(origin: Vector3, direction: Vector3) -> float:
	# Follow the authored Model pivot, including any offset from the item node.
	var model: Node3D = $Model
	var bounds := AABB()
	if model is MeshInstance3D:
		bounds = model.mesh.get_aabb()
	elif kind == "crossbow":
		for part in model.get_children():
			if part is MeshInstance3D:
				bounds = bounds.merge(part.transform * part.mesh.get_aabb())
	# Hit Size is in tabletop axes. The imported meshes use different up axes.
	var minimum := hit_size
	match kind:
		"sword", "crossbow", "tome": minimum = Vector3(hit_size.y, hit_size.z, hit_size.x)
		"shield": minimum = Vector3(hit_size.y, hit_size.x, hit_size.z)
		"cross": minimum = Vector3(hit_size.z, hit_size.y, hit_size.x)
	var size := bounds.size.max(minimum / model.scale.abs())
	var box := AABB(bounds.get_center() - size * 0.5, size)
	var hit = box.intersects_ray(model.to_local(origin), model.global_basis.inverse() * direction)
	if hit == null: return INF
	# Where tap boxes overlap, prefer the weapon centered closest to the ray.
	return direction.cross(model.to_global(bounds.get_center()) - origin).length_squared()
