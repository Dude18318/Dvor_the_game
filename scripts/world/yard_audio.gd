extends AudioListener3D

const STEPS := {
	"asphalt": [
		preload("res://assets/audio/asphalt0.wav"),
		preload("res://assets/audio/asphalt1.wav"),
		preload("res://assets/audio/asphalt2.wav"),
		preload("res://assets/audio/asphalt3.wav"),
	],
	"grass": [
		preload("res://assets/audio/grass0.wav"),
		preload("res://assets/audio/grass1.wav"),
		preload("res://assets/audio/grass2.wav"),
		preload("res://assets/audio/grass3.wav"),
	],
	"dirt": [
		preload("res://assets/audio/dirt0.wav"),
		preload("res://assets/audio/dirt1.wav"),
		preload("res://assets/audio/dirt2.wav"),
		preload("res://assets/audio/dirt3.wav"),
	],
}

@onready var hero: CharacterBody3D = $"../Obrygan"
@onready var rig: Node3D = $"../CameraRig"
@onready var steps: AudioStreamPlayer = $Steps
var patches: Array[MeshInstance3D] = []
var previous: Vector3
var indoors := false
var stride := 0.0
var variant := 0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	make_current()
	$"../Yard/Substation/Hum".play()
	previous = hero.global_position
	for patch in $"../Yard/Ground".get_children():
		if patch.is_in_group("grass") or patch.is_in_group("dirt"):
			patches.append(patch)
	_schedule($"../Yard/Dovecote/Pigeons", 1.6, 10, 22)
	$"../Yard/playground_64".crest.connect(_on_swing_crest)

func set_interior(value: bool) -> void:
	indoors = value
	previous = hero.global_position
	global_position = previous + Vector3.UP * 1.45
	steps.stop()
	stride = 0.0
	$Ambience.volume_db = -39.0 if indoors else -16.0

func _on_swing_crest() -> void:
	var source: AudioStreamPlayer3D = $"../Yard/playground_64/Creak"
	if global_position.distance_to(source.global_position) < source.max_distance:
		source.pitch_scale = rng.randf_range(0.94, 1.05)
		source.play()

func _schedule(source: AudioStreamPlayer3D, delay: float, low: float, high: float) -> void:
	var timer := Timer.new()
	add_child(timer)
	timer.timeout.connect(func():
		if global_position.distance_to(source.global_position) < source.max_distance:
			source.pitch_scale = rng.randf_range(0.94, 1.05)
			source.play()
			timer.start(rng.randf_range(low, high))
		else:
			timer.start(1.0)
	)
	timer.start(delay)

func surface_at(point: Vector3) -> String:
	for patch in patches:
		var p := patch.to_local(point)
		p.y = 0
		if patch.get_aabb().has_point(p):
			if patch.is_in_group("grass"):
				return "grass"
			# Follow the centre of the worn strip in lawn.gdshader.
			var drift := 0.17 * sin(p.z * 0.81) + 0.11 * sin(p.z * 1.57)
			if absf(p.x + drift) < 0.41:
				return "dirt"
	return "asphalt"

func _physics_process(delta: float) -> void:
	global_position = hero.global_position + Vector3.UP * 1.45
	global_rotation.y = rig.global_rotation.y
	var offset := hero.global_position - previous
	previous = hero.global_position
	var distance := Vector2(offset.x, offset.z).length()
	if distance < 0.001 or distance > 6.0 * delta or not hero.is_on_floor():
		stride = 0.0
		return
	stride -= distance
	if stride <= 0:
		stride += 1.35
		var surface := surface_at(previous)
		variant = (variant + rng.randi_range(1, 3)) % 4
		steps.stream = STEPS[surface][variant]
		steps.volume_db = -14 if surface == "grass" or (surface == "dirt" and variant >= 2) else -8
		steps.pitch_scale = rng.randf_range(0.95, 1.05)
		if indoors:
			steps.pitch_scale *= 0.87
			steps.volume_db -= 6.0
		steps.play()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_sound"):
		var effects := AudioServer.get_bus_index("Effects")
		AudioServer.set_bus_mute(effects, not AudioServer.is_bus_mute(effects))
