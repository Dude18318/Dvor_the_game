@tool
extends StaticBody3D

const FRONT := preload("res://assets/textures/dovecote-front.png")
const BACK := preload("res://assets/textures/dovecote-back.png")

func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var view := Vector3(1,0,1)
	if camera and not Engine.is_editor_hint():
		view = camera.global_basis.z
	var local_view := global_basis.inverse() * view
	$Loft.texture = FRONT if local_view.z > 0 else BACK
	$Loft.flip_h = local_view.x < 0
