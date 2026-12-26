extends Node3D

var elapsed := 0.0

func _process(delta: float) -> void:
	elapsed += delta
	# The ball crosses between the children, bounces once and rests at each foot.
	var t := clampf(pingpong(elapsed, 1.75) / 1.18, 0.0, 1.0)
	var flight := minf(t / 0.68, 1.0)
	var rebound := maxf((t - 0.68) / 0.32, 0.0)
	var height := 2.7 * flight * (1.0 - flight) + 0.64 * rebound * (1.0 - rebound)
	$Ball.position = $Boy.position.lerp($Girl.position, lerpf(0.12, 0.88, t))
	$Ball.position.y = 0.15 + height
	$Boy.position.y = 0.565 + maxf(0.0, 1.0 - t * 5.0) * 0.06
	$Girl.position.y = 0.535 + maxf(0.0, t * 5.0 - 4.0) * 0.06
	$Ginger.flip_h = fmod(elapsed, 8.0) > 5.5
	$Murka.flip_h = fmod(elapsed, 11.0) < 6.0
