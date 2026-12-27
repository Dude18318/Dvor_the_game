extends SceneTree

const SOURCE := "res://references/it_guy/laptop.png"
const OUT := "res://assets/characters/it_guy/laptop.png"
const CELL := Vector2i(144, 232)

func _initialize() -> void:
	var source := Image.load_from_file(SOURCE)
	if not source:
		quit(1)
		return
	source.convert(Image.FORMAT_RGBA8)
	var atlas := Image.create(576, 928, false, Image.FORMAT_RGBA8)
	var unit := source.get_size() / 4
	for i in 16:
		var cell := Vector2i(i % 4, i / 4)
		var frame := source.get_region(Rect2i(cell * unit, unit))
		for y in frame.get_height():
			for x in frame.get_width():
				if frame.get_pixel(x, y).a < 0.7:
					frame.set_pixel(x, y, Color.TRANSPARENT)
		var bounds := frame.get_used_rect()
		var feet := frame.get_region(Rect2i(0, bounds.end.y - 28, unit.x, 28)).get_used_rect()
		var ratio := 220.0 / bounds.size.y
		var offset := 72 - roundi((feet.get_center().x - bounds.position.x) * ratio)
		var pose := frame.get_region(bounds)
		pose.resize(roundi(bounds.size.x * ratio), 220, Image.INTERPOLATE_NEAREST)
		if offset < 0 or offset + pose.get_width() > 144:
			push_error("Check pose %d" % i)
			quit(1)
			return
		atlas.blit_rect(pose, Rect2i(Vector2i.ZERO, pose.get_size()), cell * CELL + Vector2i(offset, 10))
	quit(atlas.save_png(OUT))
