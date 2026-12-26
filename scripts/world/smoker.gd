extends Sprite3D

# Longer pauses on the sill between drags.
const DURATIONS := [1.6, 0.28, 0.24, 0.18, 0.22, 0.26, 0.35, 0.38,
	0.24, 0.2, 0.24, 0.3, 0.33, 0.23, 0.38, 1.2]

var elapsed := 0.0

func _process(delta: float) -> void:
	elapsed += delta
	while elapsed >= DURATIONS[frame]:
		elapsed -= DURATIONS[frame]
		frame = (frame + 1) % DURATIONS.size()
