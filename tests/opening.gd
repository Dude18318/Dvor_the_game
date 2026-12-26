extends SceneTree

var failures := 0

func check(value: bool, title: String) -> void:
	print("PASS " if value else "FAIL ", title)
	if not value:
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var opening = load("res://scenes/main/opening.tscn").instantiate()
	opening.settings_path = "user://opening_test.cfg"
	root.add_child(opening)
	opening.set_process(false)
	check(opening.caption.visible and opening.frame.region == opening.MIRROR_VIEW, "still")
	check(opening.music.stream.loop and opening.music.stream.get_length() > 189, "full looping track")
	var n := InputEventKey.new()
	n.physical_keycode = KEY_N
	n.pressed = true
	if not opening.toggle.button_pressed:
		root.push_input(n.duplicate(),true)
	root.push_input(n.duplicate(),true)
	check(opening.music.stream_paused and not opening.toggle.button_pressed, "pause via N")
	var settings := ConfigFile.new()
	check(settings.load(opening.settings_path) == OK and not settings.get_value("audio", "enabled"), "saved preference")
	root.push_input(n.duplicate(),true)
	check(opening.music.playing and not opening.music.stream_paused, "resume via N")
	for start: float in [opening.FIRST, opening.LAST]:
		var clean := true
		for i in range(30):
			opening.seconds = start + (i + 0.5) / 10.0
			opening._render_intro()
			var region: Rect2 = opening.frame.region
			region.position -= Vector2(i % 6, floori(i / 6.0)) * Vector2(640, 360)
			clean = clean and region.end.x <= 560 and is_equal_approx(region.size.aspect(), 16.0 / 9.0)
		check(clean, "mirror framing for 30 frames")
	opening.seconds = 0.0
	opening._process(4.25)
	check(not opening.caption.visible and opening.frame.atlas == opening.SIGH and opening.frame.region.position != opening.MIRROR_VIEW.position, "sigh")
	opening._process(2.2)
	check(opening.caption.visible and opening.caption.text == opening.THOUGHT_TWO and opening.frame.atlas == opening.MIRROR, "second thought")
	opening._process(4.7)
	check(not opening.caption.visible and not opening.has_node("Main"), "second clip")
	opening._process(2.1)
	for i in range(6):
		await physics_frame
	var game = opening.get_node("Main")
	check(game.indoors and game.player.position.distance_to(game.get_node("Apartment/MirrorStart").global_position) < 0.04, "bathroom spawn")
	check(game.player.sprite.animation == &"idle_ne" and game.player.sprite.flip_h, "face mirror")
	var effects := AudioServer.get_bus_index("Effects")
	check(effects > 0 and game.get_node("YardAudio/Steps").bus == &"Effects", "effect bus")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_M
	key.pressed = true
	root.push_input(key, true)
	check(AudioServer.is_bus_mute(effects) and not AudioServer.is_bus_mute(0), "M leaves music alone")
	root.push_input(key.duplicate(), true)
	game._approach_exit()
	for i in range(240):
		await physics_frame
		if game.at_door():
			break
	check(game.at_door(), "route from mirror")
	game.use_door()
	check(not game.indoors and game.at_door(), "return by arch")
	opening.queue_free()
	await process_frame
	var skip = load("res://scenes/main/opening.tscn").instantiate()
	skip.settings_path = "user://opening_test.cfg"
	root.add_child(skip)
	var esc := InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	root.push_input(esc,true)
	check(not skip.playing_intro and skip.get_node("Main").indoors, "skip to flat")
	skip.queue_free()
	for i in range(7):
		OS.delay_msec(30)
		await process_frame
	quit(failures)
