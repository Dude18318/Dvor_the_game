extends CharacterBody3D

const HeroProfile = preload("res://scripts/characters/hero_profile.gd")

signal hero_changed

@export var roster: Array[HeroProfile]
var active_index := 0
var hero: HeroProfile:
	get: return roster[active_index]
@onready var sprite: AnimatedSprite3D = $Sprite
@onready var agent: NavigationAgent3D = $Agent
const DIRECTIONS := ["e","se","s","sw","w","nw","n","ne"]
var facing: int = 1
var routing: bool = false
var exploring: bool = true
const IDLE_DELAY := 8.0
var idle_seconds := 0.0

func _ready() -> void:
	_apply_hero()

func switch_hero() -> void:
	idle_seconds = 0.0
	active_index = (active_index + 1) % roster.size()
	_apply_hero()
	hero_changed.emit()

func _apply_hero() -> void:
	var walking := sprite.animation.begins_with("walk_")
	var frame := sprite.frame
	var progress := sprite.frame_progress
	sprite.sprite_frames = hero.frames
	sprite.pixel_size = hero.pixel_size
	sprite.offset.y = hero.foot_offset
	animate(Vector2.ZERO, "walk" if walking else "idle")
	if walking:
		sprite.set_frame_and_progress(frame % hero.frames.get_frame_count(sprite.animation), progress)

func navigate(point: Vector3) -> void:
	cancel_idle()
	agent.target_position = point
	routing = true

func cancel_idle() -> void:
	idle_seconds = 0.0
	if sprite.animation == &"idle_action":
		animate(Vector2.ZERO, "idle")

func _update_idle(delta: float) -> void:
	if sprite.animation == &"idle_action":
		if not sprite.is_playing():
			cancel_idle()
		return
	animate(Vector2.ZERO, "idle")
	if not hero.frames.has_animation(&"idle_action"):
		return
	idle_seconds += delta
	if idle_seconds >= IDLE_DELAY:
		sprite.flip_h = false
		sprite.play(&"idle_action")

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
	var motion := (right*axis.x+back*axis.y).normalized() * hero.speed
	if not exploring or not axis.is_zero_approx() or Input.is_action_just_pressed("cancel"):
		routing = false
	if routing and NavigationServer3D.map_get_iteration_id(agent.get_navigation_map()) > 0:
		# Навигационная сетка выше пола. Герой достигает цели в плоскости XZ.
		var target := agent.target_position
		target.y = global_position.y
		if global_position.distance_to(target) <= agent.target_desired_distance or agent.is_navigation_finished():
			routing = false
		else:
			var next := agent.get_next_path_position()
			next.y = global_position.y
			motion = ((next - global_position) / delta).limit_length(hero.speed)
	velocity = motion
	velocity.y = -9.8*delta
	move_and_slide()
	var actual := get_real_velocity()
	var screen := Vector2(actual.dot(right),actual.dot(back))
	if screen.length() > 0.1:
		idle_seconds = 0.0
		animate(screen, "walk")
	elif not exploring or routing or not axis.is_zero_approx() or Input.is_action_just_pressed("cancel"):
		cancel_idle()
		animate(Vector2.ZERO, "idle")
	else:
		_update_idle(delta)
