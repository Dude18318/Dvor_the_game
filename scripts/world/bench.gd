@tool
extends StaticBody3D

const VIEWS: Array[Texture2D] = [
	preload("res://assets/textures/bench-0.png"),
	preload("res://assets/textures/bench-1.png"),
	preload("res://assets/textures/bench-2.png"),
	preload("res://assets/textures/bench-3.png")
]

func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var view := Vector3(1,0,1)
	if camera and not Engine.is_editor_hint():
		view = camera.global_basis.z
	var local_view := global_basis.inverse() * view
	var front := local_view.z > 0
	var index := (0 if front else 2) + int((local_view.x > 0) == front)
	if $Slats.texture != VIEWS[index]:
		$Slats.texture = VIEWS[index]
