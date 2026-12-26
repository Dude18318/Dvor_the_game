@tool
extends StaticBody3D

@export_enum("White","Blue") var paint: int = 0
@export var facing_back: bool = false
const VIEWS: Array[Texture2D] = [
	preload("res://assets/cars/car-0.png"),
	preload("res://assets/cars/car-1.png"),
	preload("res://assets/cars/car-2.png"),
	preload("res://assets/cars/car-3.png"),
	preload("res://assets/cars/car-4.png"),
	preload("res://assets/cars/car-5.png"),
	preload("res://assets/cars/car-6.png"),
	preload("res://assets/cars/car-7.png")
]

func _process(_delta: float) -> void:
	var direction: Vector3 = global_basis.x
	if facing_back:
		direction = -direction
	var camera := get_viewport().get_camera_3d()
	var local_dir := Basis(Vector3.UP,deg_to_rad(-45.0)) * direction
	if camera and not Engine.is_editor_hint():
		local_dir = camera.global_basis.inverse() * direction
	var view: int = (1 if local_dir.x < 0 else 0) + (2 if local_dir.z < 0 else 0)
	$Body.texture = VIEWS[paint*4+view]
