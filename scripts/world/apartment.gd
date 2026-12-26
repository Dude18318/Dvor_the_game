extends NavigationRegion3D

var finishes: Array[ShaderMaterial] = []

func _ready() -> void:
	for group: Node3D in [$Shell, $Furnishings]:
		for child in group.get_children():
			if child is MeshInstance3D:
				var mat := child.get_active_material(0) as ShaderMaterial
				if mat and not finishes.has(mat):
					finishes.append(mat)

func reveal_player(point: Vector3) -> void:
	for mat in finishes:
		mat.set_shader_parameter("actor", point + Vector3.UP * 0.88)
