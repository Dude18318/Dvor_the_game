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
var indoors := false
var return_point: Vector3
var entrances: Array[Node]
@onready var apartment: NavigationRegion3D = $Apartment
var cutaway := preload("res://scripts/world/cutaway.gd").new()


func _ready() -> void:
	rig.target = player
	hud.setup(player)
	hud.set_location(false)
	hud.get_node("Exit").pressed.connect(_approach_exit)
	entrances = get_tree().get_nodes_in_group("entrances")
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

func at_door() -> bool:
	if mode != Mode.EXPLORATION:
		return false
	if indoors:
		var p := apartment.to_local(player.global_position)
		return p.x > -2.4 and p.x < -0.32 and absf(p.z - 0.85) < 1.05
	for marker: Node3D in entrances:
		var p := marker.to_local(player.global_position)
		if absf(p.x) <= 1.98 and p.z >= -0.35 and p.z <= 2.05:
			return true
	return false

func use_door() -> void:
	if not at_door():
		return
	if not indoors:
		return_point = player.global_position
	_relocate(not indoors, $Apartment/Entrance.global_position if not indoors else return_point)

func start_at_mirror() -> void:
	return_point = $Yard/ArchBlock/ThresholdMarker.to_global(Vector3(0,0,1.0))
	_relocate(true, $Apartment/MirrorStart.global_position)
	player.animate(Vector2(-1,-1), "idle")
	rig.interior_zoom = 1.0
	rig.global_position = player.global_position + Vector3.UP
	apartment.reveal_player(player.global_position)

func _relocate(inside: bool, destination: Vector3) -> void:
	indoors = inside
	pending = false
	elapsed = 0.0
	$Target.visible = false
	$Yard.visible = not indoors
	apartment.visible = indoors
	$Grid.position = apartment.position if indoors else Vector3.ZERO
	player.routing = false
	player.cancel_idle()
	player.velocity = Vector3.ZERO
	player.global_position = destination
	player.agent.target_position = player.global_position
	player.animate(Vector2(1,1) if indoors else Vector2(-1,-1), "idle")
	cutaway.update(null, player.global_position)
	rig.set_interior(indoors, apartment.global_position)
	hud.set_location(indoors)
	$YardAudio.set_interior(indoors)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use_door", false, true):
		use_door()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("toggle_filter"):
		$SummerEvening.visible = not $SummerEvening.visible
	if event.is_action_pressed("grid"):
		$Grid.visible = not $Grid.visible
	if event.is_action_pressed("debug_info"):
		hud.debug.visible = not hud.debug.visible
	if event.is_action_pressed("go") and mode == Mode.EXPLORATION:
		pointer = event.position if event is InputEventMouseButton else get_viewport().get_mouse_position()
		pending = true

func _approach_exit() -> void:
	if indoors and mode == Mode.EXPLORATION:
		pending = false
		player.navigate($Apartment/Entrance.global_position)

func _process(_delta: float) -> void:
	var near := at_door()
	hud.get_node("DoorPrompt").visible = near
	var exit_button := hud.get_node("Exit") as Button
	exit_button.visible = indoors and not near and mode == Mode.EXPLORATION
	if exit_button.visible:
		var door: Vector3 = $Apartment/Furnishings/Door.global_position
		var screen: Vector2 = rig.camera.unproject_position(door + Vector3.UP * 1.5)
		exit_button.position = (screen - exit_button.size * 0.5).round().clamp(
			Vector2(12, 160 if screen.x < 470 else 12), get_viewport().get_visible_rect().size - exit_button.size - Vector2(12, 12))

func _physics_process(delta: float) -> void:
	if indoors:
		apartment.reveal_player(player.global_position)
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
	var covered := indoors or (blocker != null and not house)
	var sprite: AnimatedSprite3D = player.sprite
	if sprite.no_depth_test != covered:
		sprite.no_depth_test = covered
		sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED if covered else SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.render_priority = 10 if covered else 0
	if hud.debug.visible:
		hud.update_debug(player,rig,world_to_cell(player.position),Mode.keys()[mode])
