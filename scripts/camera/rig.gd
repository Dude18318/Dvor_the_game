@tool
extends Node3D

@export_range(10.0,40.0) var camera_size: float = 24.0
@export_range(30.0,75.0) var pitch: float = 52.0
@export_range(-180.0,180.0) var yaw: float = 45.0
@export var follow_speed: float = 9.0
@export var minimum_zoom: float = 12.0
@export var maximum_zoom: float = 35.0
@export var bound: float = 27.0
var target: Node3D
@onready var camera: Camera3D = $Camera

func _process(delta: float) -> void:
	if not is_instance_valid(camera):
		return
	rotation_degrees = Vector3(-pitch, yaw, 0)
	camera.position.z = 48.0
	camera.size = camera_size
	if Engine.is_editor_hint() or not target:
		return
	var goal := target.global_position.clamp(Vector3(-bound,0,-bound),Vector3(bound,0,bound))
	global_position = global_position.lerp(goal, 1.0-exp(-follow_speed*delta))

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if event.is_action_pressed("center") and target:
		global_position = target.global_position
	if event.is_action_pressed("closer"):
		camera_size = maxf(minimum_zoom, camera_size-2)
	if event.is_action_pressed("farther"):
		camera_size = minf(maximum_zoom, camera_size+2)
