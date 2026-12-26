extends SceneTree

var failures: int = 0

func check(value: bool, title: String) -> void:
	print("PASS " if value else "FAIL ",title)
	if not value:
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game := load("res://scenes/main/main.tscn").instantiate() as Node3D
	root.add_child(game)
	for i in range(8):
		await physics_frame
	var player: CharacterBody3D = game.player
	check(InputMap.action_get_events("debug_info")[0].physical_keycode == KEY_F3,"F3")
	check(InputMap.action_get_events("up")[1].physical_keycode == KEY_UP,"arrow")
	check(player.sprite.sprite_frames.get_frame_count("walk_se")==8,"frames")
	check(game.world_to_cell(game.cell_to_world(Vector2i(-4,7)))==Vector2i(-4,7),"XZ")
	check(game.get_node("Yard").navigation_mesh.get_polygon_count()>0,"mesh")
	var sound := game.get_node("YardAudio")
	check(sound.is_current(), "player listener")
	check(sound.surface_at(Vector3(0,0,-11)) == "asphalt", "asphalt")
	check(sound.surface_at(Vector3(0,0,2)) == "dirt", "dirt")
	check(sound.surface_at(Vector3(-9,0,7)) == "grass", "grass")
	for path in ["YardAudio/Ambience", "Yard/Substation/Hum"]:
		var loop := game.get_node(path)
		check(loop.playing and loop.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, path)
	var entrances := game.get_node("Yard").find_children("CentralPanel", "MeshInstance3D", true, false)
	check(entrances.size() == 5, "five entrances")
	var toggle := InputEventKey.new()
	toggle.physical_keycode = KEY_F
	toggle.pressed = true
	game._unhandled_input(toggle)
	check(not game.get_node("SummerEvening").visible, "filter off")
	if DisplayServer.get_name() != "headless":
		root.size = Vector2i(1366,768)
		for i in range(5):
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/yard-original.png")
	game._unhandled_input(toggle)
	check(game.get_node("SummerEvening").visible, "filter on")
	if DisplayServer.get_name() != "headless":
		for size: Vector2i in [Vector2i(1366,768),Vector2i(1920,1080),Vector2i(2560,1440)]:
			root.size = size
			for i in range(5):
				await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			print("IMAGE ",shot.get_size())
			shot.save_png("res://docs/yard-%d.png" % size.x)
		root.size = Vector2i(1366,768)
		game.rig.overview = true
		game.rig.position = Vector3(0,11.8,0)
		game.hud.visible = false
		for i in range(5):
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/overview.png")
		game.hud.visible = true
		game.rig.overview = false
		game.rig.camera_size = 12.0
		player.switch_hero()
		game.rig.position = player.position
		for i in range(5):
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/krasavchik.png")
		player.switch_hero()
		Input.action_press("up")
		Input.action_press("right")
		for i in range(14):
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/walk-ne.png")
		quit()
		return
	Input.action_press("right")
	Input.action_press("down")
	for i in range(12):
		await physics_frame
	check(sound.steps.stream != null, "footsteps")
	check(absf(player.get_real_velocity().length()-3.5)<0.05,"diagonal speed")
	check(player.sprite.animation == &"walk_se","animation")
	Input.action_release("right")
	Input.action_release("down")
	for i in range(5):
		await physics_frame
	check(player.sprite.animation == &"idle_se","idle")
	check(player.sprite.sprite_frames.get_frame_count("walk_ne") == 8, "rear frames")
	Input.action_press("up")
	for i in range(12):
		await physics_frame
	check(player.sprite.animation == &"walk_ne", "rear walking")
	Input.action_release("up")
	for i in range(3):
		await physics_frame
	check(player.sprite.animation == &"idle_ne", "rear idle")
	player.animate(Vector2(-1,-1),"walk")
	check(player.sprite.flip_h and player.sprite.animation == &"walk_ne", "rear mirror")
	player.animate(Vector2.LEFT,"walk")
	check(player.sprite.flip_h and player.sprite.animation == &"walk_se", "left fallback")
	var overview_key := InputEventKey.new()
	overview_key.physical_keycode = KEY_V
	overview_key.pressed = true
	game.rig._unhandled_input(overview_key)
	check(game.rig.overview, "overview")
	game.rig._unhandled_input(overview_key)
	check(not game.rig.overview, "follow")
	var mouse := InputEventMouseButton.new()
	mouse.position = game.rig.camera.unproject_position(Vector3(-2,0,1))
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	game._unhandled_input(mouse)
	for i in range(6):
		await physics_frame
	check(player.routing and player.agent.target_position.distance_to(Vector3(-2,0,1))<0.45,"click ray")
	Input.action_press("cancel")
	await physics_frame
	await physics_frame
	Input.action_release("cancel")
	check(not player.routing,"cancel")
	mouse.button_index = MOUSE_BUTTON_WHEEL_UP
	game.rig._unhandled_input(mouse)
	check(game.rig.camera_size < 36,"zoom")
	player.position = Vector3(11,0,-3)
	var goal := Vector3(17,0.2,-3)
	player.navigate(goal)
	var detour := 0.0
	for i in range(280):
		await physics_frame
		detour = maxf(detour,absf(player.position.z+3))
		if not player.routing:
			break
	print(player.position," detour ",detour)
	check(player.position.distance_to(goal)<0.4 and detour>2.1,"route around parked car")
	player.position = Vector3(11,0,-3)
	Input.action_press("right")
	Input.action_press("down")
	for i in range(90):
		await physics_frame
	check(player.position.x>12 and player.position.x<13,"car collision")
	Input.action_release("right")
	Input.action_release("down")
	for lane: float in [3.48,8.92]:
		player.position = Vector3(lane,0,-6.5)
		var exit := Vector3(lane,0.2,-18.2)
		player.navigate(exit)
		var deviation := 0.0
		for step in range(410):
			await physics_frame
			deviation = maxf(deviation,absf(player.position.x-lane))
			if not player.routing:
				break
		check(player.position.distance_to(exit)<0.4 and deviation<0.7,"arch lane %.2f" % lane)
	var space := player.get_world_3d().direct_space_state
	var pillar := PhysicsRayQueryParameters3D.create(Vector3(6.2,1,-6),Vector3(6.2,1,-22),2)
	check(not space.intersect_ray(pillar).is_empty(),"arch support collision")
	check(game.get_node("Yard").find_children("*","MeshInstance3D").filter(func(n: Node) -> bool: return n.name.begins_with("RugPothole")).size() == 1,"one rug")
	var booth := PhysicsRayQueryParameters3D.create(Vector3(8,1,9),Vector3(8,1,6),2)
	check(space.intersect_ray(booth).get("collider") == game.get_node("Yard/Substation"),"substation collision")
	check(is_equal_approx(game.get_node("Yard/ArchBlock/EastCollider").shape.size.x,11.2),"double arch width")
	var loft := PhysicsRayQueryParameters3D.create(Vector3(18.8,1,7.5),Vector3(18.8,1,5.5),2)
	check(space.intersect_ray(loft).get("collider") == game.get_node("Yard/Dovecote"),"dovecote collision")
	var laundry := PhysicsRayQueryParameters3D.create(Vector3(-7,1,12),Vector3(-7,1,16),2)
	check(space.intersect_ray(laundry).is_empty(),"walk under clothesline")
	var sand := PhysicsRayQueryParameters3D.create(Vector3(-3.7,0.35,5),Vector3(-3.7,0.35,8),2)
	check(space.intersect_ray(sand).get("collider") == game.get_node("Yard/Sandpit"),"sandbox collision")
	var tab := InputEventKey.new()
	tab.physical_keycode = KEY_TAB
	tab.pressed = true
	var portrait := game.hud.get_node("Stats/Row/Portrait") as TextureRect
	var original := portrait.texture
	player.hero.health = 73
	player.position = Vector3.ZERO
	player.navigate(Vector3(-2,0,1))
	for i in range(5):
		await physics_frame
	var before := player.position
	var destination: Vector3 = player.agent.target_position
	root.push_input(tab.duplicate(), true)
	check(player.hero.display_name == "Красавчик" and player.hero.health == 100, "Tab switches to Krasavchik")
	check(player.position == before and player.routing and player.agent.target_position == destination, "same route")
	check(player.sprite.animation.begins_with("walk_"), "switch mid-stride")
	check(portrait.texture != original and game.hud.get_node("Stats/Row/Values/Hero").text.begins_with("КРАСАВЧИК"), "portrait and name")
	for i in range(8):
		var direction := Vector2.RIGHT.rotated(i * PI / 4)
		var key: String = ["e","se","s","sw","e","ne","n","ne"][i]
		player.animate(direction, "walk")
		check(player.sprite.animation == StringName("walk_" + key) and player.sprite.flip_h == (i in [4,5]), "direction " + str(i))
		player.animate(Vector2.ZERO, "idle")
		check(player.sprite.animation == StringName("idle_" + key), "idle " + str(i))
	for i in range(70):
		await physics_frame
	check(player.position.distance_to(destination) < 0.45, "finish path as Krasavchik")
	player.hero.stamina = 61
	var click := InputEventMouseButton.new()
	click.position = portrait.get_global_rect().get_center()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click, true)
	var release := click.duplicate() as InputEventMouseButton
	release.pressed = false
	root.push_input(release, true)
	await physics_frame
	check(not player.routing, "portrait click does not move player")
	check(player.hero.display_name == "Обрыган" and player.hero.health == 73 and portrait.texture == original, "portrait switches back")
	var tab_up := tab.duplicate() as InputEventKey
	tab_up.pressed = false
	root.push_input(tab_up.duplicate(), true)
	root.push_input(tab.duplicate(), true)
	root.push_input(tab_up.duplicate(), true)
	check(player.hero.stamina == 61 and game.hud.get_node("Slots/Row").get_child_count() == 4, "stats retained and slots stable")
	game.set_mode(1)
	check(not player.exploring,"mode")
	game.queue_free()
	await process_frame
	# Fixed FPS advances simulation faster than the audio mixer drains playback.
	for i in range(6):
		OS.delay_msec(30)
		await process_frame
	quit(failures)
