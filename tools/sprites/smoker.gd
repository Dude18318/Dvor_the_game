extends SceneTree

# Unproject the inner frame only. The original plaster is already on the building.
func _initialize() -> void:
	var sheet := Image.load_from_file("res://references/smoker.png")
	assert(sheet.get_size() == Vector2i(1024, 1024))
	var atlas := Image.create(4 * 136, 4 * 134, false, Image.FORMAT_RGB8)
	for row in 4:
		for col in 4:
			for x in 136:
				var top := 42 + roundi(x * 0.335)
				var strip := Rect2(col * 256 + 60 + x, row * 256 + top, 1, 134)
				atlas.blit_rect(sheet, strip, Vector2i(col * 136 + x, row * 134))
	var result := atlas.save_png("res://assets/textures/smoker.png")
	quit(result)
