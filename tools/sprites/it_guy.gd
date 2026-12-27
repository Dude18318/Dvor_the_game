extends SceneTree

const OUT := "res://assets/characters/it_guy/"
const SRC := "res://references/it_guy/"
const CELL := Vector2i(144, 232)
# Индекс позы в сетке 3×3. Отрицательный индекс отражает фазу второго шага.
const ROWS := {
	"s": [0, 1, 2, 3, 4, 5, 6, 7, -4],
	"n": [0, 1, 8, 2, 0, -1, -8, -2, 0],
	"e": [0, 1, 2, 3, 7, 8, 6, 4, 5],
	"ne": [0, 1, 2, 3, 4, 5, 6, 7, 8],
}

func _initialize() -> void:
	var atlas := Image.create(1440, 1160, false, Image.FORMAT_RGBA8)
	var idle := Image.load_from_file(SRC + "idle_se.png")
	var walk := Image.load_from_file(SRC + "walk_se.png")
	atlas.blit_rect(idle, idle.get_used_rect(), idle.get_used_rect().position)
	atlas.blit_rect(walk, Rect2i(0, 0, 1296, 232), Vector2i(144, 0))
	var row := 1
	for direction: String in ROWS:
		var sheet := Image.load_from_file(SRC + direction + ".png")
		if sheet == null:
			quit(1)
			return
		sheet.convert(Image.FORMAT_RGBA8)
		var unit := sheet.get_size() / 3
		var col := 0
		for pose: int in ROWS[direction]:
			var index := absi(pose)
			var part := sheet.get_region(Rect2i(Vector2i(index % 3, index / 3) * unit, unit))
			for y in part.get_height():
				for x in part.get_width():
					var c := part.get_pixel(x, y)
					if c.a < 0.7:
						part.set_pixel(x, y, Color.TRANSPARENT)
			var rect := part.get_used_rect()
			# Центр головы не зависит от размаха рук и ног.
			var head := part.get_region(Rect2i(0, 0, unit.x, unit.y / 3)).get_used_rect()
			var scale := 220.0 / rect.size.y
			var offset := roundi((head.get_center().x - rect.position.x) * scale)
			var frame := part.get_region(rect)
			frame.resize(roundi(rect.size.x * scale), 220, Image.INTERPOLATE_NEAREST)
			if pose < 0:
				frame.flip_x()
				offset = frame.get_width() - offset
			var dx := clampi(CELL.x / 2 - offset - (9 if direction == "e" else 0), 0, CELL.x - frame.get_width())
			if dx < 0 or dx + frame.get_width() > CELL.x:
				push_error("Clipped %s %d: %s" % [direction, pose, dx])
				quit(1)
				return
			atlas.blit_rect(frame, Rect2i(Vector2i.ZERO, frame.get_size()), CELL * Vector2i(col, row) + Vector2i(dx, 10))
			col += 1
		row += 1
	quit(atlas.save_png(OUT + "atlas.png"))
