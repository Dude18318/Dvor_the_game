extends RefCounted

const SHADER := preload("res://assets/materials/cutaway.gdshader")
var current: StaticBody3D
var surfaces: Dictionary[MeshInstance3D, ShaderMaterial] = {}

func update(block: StaticBody3D, focus: Vector3) -> void:
	if current != block:
		for part in surfaces:
			if is_instance_valid(part):
				part.material_override = null
		surfaces.clear()
		current = block
		if current:
			prepare()
	for material in surfaces.values():
		material.set_shader_parameter("focus", focus)

func prepare() -> void:
	var cache: Dictionary[StandardMaterial3D, ShaderMaterial] = {}
	for child in current.get_children():
		var part := child as MeshInstance3D
		if not part or part.material_override:
			continue
		var base := part.get_active_material(0) as StandardMaterial3D
		if not base:
			continue
		if not cache.has(base):
			var material := ShaderMaterial.new()
			material.shader = SHADER
			material.set_shader_parameter("tint", base.albedo_color)
			if base.albedo_texture:
				material.set_shader_parameter("facade", base.albedo_texture)
			material.set_shader_parameter("uv_scale",Vector2(base.uv1_scale.x,base.uv1_scale.y))
			material.set_shader_parameter("uv_offset",Vector2(base.uv1_offset.x,base.uv1_offset.y))
			cache[base] = material
		surfaces[part] = cache[base]
		part.material_override = cache[base]
