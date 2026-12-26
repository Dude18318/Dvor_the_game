extends Node3D

enum Mode { EXPLORATION, COMBAT }
@export var cell_size: float = 1.5
@onready var player := $Obrygan
@onready var rig := $CameraRig
@onready var hud := $HUD
var mode := Mode.EXPLORATION
var pending: bool = false
var pointer: Vector2
var elapsed: float = 0.0
var cutaway := preload("res://scripts/world/cutaway.gd").new()


func _ready() -> void:
	rig.target = player
	hud.setup(player)
	var lines := ImmediateMesh.new()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.86,0.79,0.6)
	lines.surface_begin(Mesh.PRIMITIVE_LINES,material)
	var limit := floori(30.0/cell_size)
	for i in range(-limit,limit+1):
		for sign_value: float in [-30.0,30.0]:
			lines.surface_add_vertex(Vector3(i*cell_size,0.04,sign_value))
		for sign_value: float in [-30.0,30.0]:
			lines.surface_add_vertex(Vector3(sign_value,0.04,i*cell_size))
	lines.surface_end()
	$Grid.mesh = lines

func world_to_cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x/cell_size),floori(p.z/cell_size))

func cell_to_world(p: Vector2i) -> Vector3:
	return Vector3(p.x+0.5,0,p.y+0.5)*cell_size

func set_mode(value: Mode) -> void:
	mode = value
	player.exploring = mode == Mode.EXPLORATION
	player.routing = false
	pending = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_hero", false, true):
		player.switch_hero()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_filter"):
		$SummerEvening.visible = not $SummerEvening.visible
	if event.is_action_pressed("grid"):
		$Grid.visible = not $Grid.visible
	if event.is_action_pressed("debug_info"):
		hud.debug.visible = not hud.debug.visible
	if event.is_action_pressed("go") and mode == Mode.EXPLORATION:
		pointer = event.position if event is InputEventMouseButton else get_viewport().get_mouse_position()
		pending = true

func _physics_process(delta: float) -> void:
	var camera: Camera3D = rig.camera
	var space := get_world_3d().direct_space_state
	if pending:
		pending = false
		var origin := camera.project_ray_origin(pointer)
		var ray := PhysicsRayQueryParameters3D.create(origin,origin+camera.project_ray_normal(pointer)*180,1)
		var hit := space.intersect_ray(ray)
		if hit and hit.normal.y > 0.9:
			var point: Vector3 = NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map,hit.position)
			if point.distance_to(hit.position)<0.8:
				player.navigate(point)
				$Target.position = Vector3(point.x,0.035,point.z)
				elapsed = 0.65
	elapsed -= delta
	$Target.visible = elapsed > 0
	var focus: Vector3 = player.global_position + Vector3.UP*0.65
	var obstacle := space.intersect_ray(PhysicsRayQueryParameters3D.create(focus,focus+camera.global_basis.z*40,10))
	var blocker: StaticBody3D = obstacle.get("collider")
	var house := blocker != null and blocker.has_node("CoreCollider")
	cutaway.update(blocker if house else null, focus)
	var covered := blocker != null and not house
	var sprite: AnimatedSprite3D = player.sprite
	if sprite.no_depth_test != covered:
		sprite.no_depth_test = covered
		sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED if covered else SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.render_priority = 10 if covered else 0
	if hud.debug.visible:
		hud.update_debug(player,rig,world_to_cell(player.position),Mode.keys()[mode])
