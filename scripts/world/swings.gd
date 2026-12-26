extends StaticBody3D

# Two pendulums with slightly different suspension lengths.
const LENGTHS := Vector2(2.22, 2.16)
const GRAVITY := 9.81
signal crest

var elapsed := 0.0
var cooldown := 5.0
var rising := true
@onready var left: Node3D = $Left
@onready var right: Node3D = $Right

func _process(delta: float) -> void:
	elapsed += delta
	cooldown -= delta
	var gust := 0.62 + 0.38 * sin(elapsed * 0.61 + 0.9)
	var previous := left.rotation.z
	left.rotation.z = 0.276 * gust * sin(elapsed * sqrt(GRAVITY / LENGTHS.x))
	right.rotation.z = 0.195 * gust * sin(elapsed * sqrt(GRAVITY / LENGTHS.y) + 1.17)
	if rising and previous > left.rotation.z and cooldown <= 0 and previous >= 0.24:
		crest.emit()
		cooldown = randf_range(14.0, 27.0)
	rising = left.rotation.z > previous
