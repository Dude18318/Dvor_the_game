extends SceneTree

# Each row contains a resting pose, then one stride with alternating feet.
const FRAMES := {
	"se": [3, 5, 7, 10, 1, 4, 8, 0, 3],
	"ne": [15, 5, 7, 10, 1, 4, 8, 0, 3],
	"sw": [3, 5, 7, 10, 1, 4, 8, 0, 3],
	"s": [14, 0, 4, 3, 1, 5, 6, 7, 8],
	"n": [10, 0, 1, 4, 5, 3, 2, 7, 6],
	"e": [7, 0, 1, 2, 3, 5, 6, 7, 9],
}
const CELL := Vector2i(144, 232)
const OUTPUT := "res://assets/characters/krasavchik"

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	var atlas := Image.create(CELL.x * 9, CELL.y * FRAMES.size(), false, Image.FORMAT_RGBA8)
	var row := 0
	for direction: String in FRAMES:
		var sheet := Image.load_from_file("res://references/krasavchik/%s.png" % direction)
		if sheet == null or sheet.get_size() != Vector2i(1024, 1024):
			push_error("Expected a 4x4 sheet for " + direction)
			quit(1)
			return
		sheet.convert(Image.FORMAT_RGBA8)
		for col in range(9):
			var index: int = FRAMES[direction][col]
			var frame := sheet.get_region(Rect2i(index % 4 * 256, index / 4 * 256, 256, 256))
			for y in range(256):
				for x in range(256):
					var c := frame.get_pixel(x, y)
					var limit := maxf(c.r, c.b)
					if c.g > limit + 0.13:
						c = Color.TRANSPARENT
					else:
						c.g = minf(c.g, limit + 0.01)
					frame.set_pixel(x, y, c)
			var rect := frame.get_used_rect()
			if rect.size.x > CELL.x or rect.size.y > CELL.y or rect.size.y < 200:
				push_error("Invalid frame %s %d %s" % [direction, index, rect])
				quit(1)
				return
			# Keep the hips centred on the sheet axis, even when an arm swings out.
			var foot := Vector2i(col * CELL.x + CELL.x / 2, (row + 1) * CELL.y - 2)
			atlas.blit_rect(frame, rect, foot + Vector2i(rect.position.x - 128, -rect.size.y))
			if direction == "s" and col == 0:
				var portrait := frame.get_region(Rect2i(81, rect.position.y - 3, 94, 94))
				if portrait.save_png(OUTPUT + "/portrait.png") != OK:
					quit(1)
					return
		row += 1
	quit(atlas.save_png(OUTPUT + "/atlas.png"))
