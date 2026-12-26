@tool
extends Node3D

@export_range(10.0,54.0) var camera_size: float = 36.0
@export_range(30.0,75.0) var pitch: float = 32.0
@export_range(-180.0,180.0) var yaw: float = 45.0
@export var follow_speed: float = 9.0
@export var minimum_zoom: float = 12.0
@export var maximum_zoom: float = 54.0
@export var bound: float = 27.0
var target: Node3D
var overview := false
var indoor := false
var interior_center: Vector3
var interior_zoom := 0.0

func set_interior(value: bool, origin: Vector3) -> void:
	indoor = value
	interior_center = origin + Vector3.UP * 1.2
	interior_zoom = 0.0
	global_position = interior_center if indoor else target.global_position
	if overview and not indoor:
		global_position = Vector3(0,11.8,0)
	_process(0.0)

@onready var camera: Camera3D = $Camera

func _ready() -> void:
	if not Engine.is_editor_hint():
		position.y = maxf(camera_size - 18.0, 0.0) * 0.33

func _process(delta: float) -> void:
	if not is_instance_valid(camera):
		return
	rotation_degrees = Vector3(-pitch, yaw, 0)
	camera.position.z = 87.0
	if indoor:
		var viewport_size := get_viewport().get_visible_rect().size
		var full_size := maxf(12.55, 21.9 * viewport_size.y / viewport_size.x)
		camera.size = lerpf(full_size, 6.6, interior_zoom)
		var focus := target.global_position + Vector3.UP * 1.0
		var center := interior_center.lerp(focus, minf(1.0, interior_zoom * 1.7))
		global_position = global_position.lerp(center, 1.0-exp(-follow_speed*delta))
		return
	camera.size = 44.0 if overview else camera_size
	if Engine.is_editor_hint() or not target:
		return
	var goal := target.global_position.clamp(Vector3(-bound,0,-bound),Vector3(bound,0,bound))
	goal.y = maxf(camera_size - 18.0, 0.0) * 0.33
	if overview:
		goal = Vector3(0,11.8,0)
	global_position = global_position.lerp(goal, 1.0-exp(-follow_speed*delta))

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if indoor:
		if event.is_action_pressed("closer"):
			interior_zoom = minf(1.0, interior_zoom+0.2)
		if event.is_action_pressed("farther"):
			interior_zoom = maxf(0.0, interior_zoom-0.2)
		if event.is_action_pressed("overview"):
			interior_zoom = 0.0
		if event.is_action_pressed("center"):
			interior_zoom = 1.0
		return
	if event.is_action_pressed("overview"):
		overview = not overview
	if event.is_action_pressed("center") and target:
		overview = false
		global_position = target.global_position
	if event.is_action_pressed("closer"):
		overview = false
		camera_size = maxf(minimum_zoom, camera_size-2)
	if event.is_action_pressed("farther"):
		overview = false
		camera_size = minf(maximum_zoom, camera_size+2)
