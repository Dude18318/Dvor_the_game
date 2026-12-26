extends CharacterBody3D

@export var display_name: String = "Обрыган"
@export var speed: float = 3.5
@export var health: int = 100
@export var stamina: int = 100
@export var level: int = 1
@onready var sprite: AnimatedSprite3D = $Sprite
@onready var agent: NavigationAgent3D = $Agent
const DIRECTIONS := ["e","se","s","sw","w","nw","n","ne"]
var facing: int = 1
var routing: bool = false
var exploring: bool = true

func navigate(point: Vector3) -> void:
	agent.target_position = point
	routing = true

func animate(direction: Vector2, state: String) -> void:
	if direction.length_squared() > 0.001:
		facing = posmod(roundi(direction.angle() / (PI/4)),8)
	for distance in range(5):
		for side: int in ([-1,1] if facing == 4 else [1,-1]):
			var index := posmod(facing+distance*side,8)
			for mirror: bool in [false,true]:
				var name_id := StringName(state+"_"+DIRECTIONS[posmod(4-index,8) if mirror else index])
				if sprite.sprite_frames.has_animation(name_id):
					sprite.flip_h = mirror
					sprite.play(name_id)
					return

func _physics_process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if not camera:
		return
	var right := camera.global_basis.x
	var back := right.cross(Vector3.UP)
	var axis := Input.get_vector("left","right","up","down") if exploring else Vector2.ZERO
	var motion := (right*axis.x+back*axis.y).normalized()
	if not exploring or not axis.is_zero_approx() or Input.is_action_just_pressed("cancel"):
		routing = false
	if routing and NavigationServer3D.map_get_iteration_id(agent.get_navigation_map()) > 0:
		if agent.is_navigation_finished():
			routing = false
		else:
			var next := agent.get_next_path_position()
			next.y = global_position.y
			motion = global_position.direction_to(next)
	velocity = motion*speed
	velocity.y = -9.8*delta
	move_and_slide()
	var actual := get_real_velocity()
	var screen := Vector2(actual.dot(right),actual.dot(back))
	animate(screen, "walk" if screen.length() > 0.1 else "idle")
