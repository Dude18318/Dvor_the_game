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
	if DisplayServer.get_name() != "headless":
		for size: Vector2i in [Vector2i(1366,768),Vector2i(1920,1080),Vector2i(2560,1440)]:
			root.size = size
			for i in range(5):
				await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			print("IMAGE ",shot.get_size())
			shot.save_png("res://docs/yard-%d.png" % size.x)
		root.size = Vector2i(1366,768)
		game.rig.camera_size = 12.0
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
	check(game.rig.camera_size < 24,"zoom")
	player.position = Vector3(11,0,2)
	var goal := Vector3(17,0.2,2)
	player.navigate(goal)
	var detour := 0.0
	for i in range(280):
		await physics_frame
		detour = maxf(detour,absf(player.position.z-2))
		if not player.routing:
			break
	print(player.position," detour ",detour)
	check(player.position.distance_to(goal)<0.4 and detour>2.1,"route around parked car")
	player.position = Vector3(11,0,2)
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
		for step in range(260):
			await physics_frame
			deviation = maxf(deviation,absf(player.position.x-lane))
			if not player.routing:
				break
		check(player.position.distance_to(exit)<0.4 and deviation<0.7,"arch lane %.2f" % lane)
	var space := player.get_world_3d().direct_space_state
	var pillar := PhysicsRayQueryParameters3D.create(Vector3(6.2,1,-6),Vector3(6.2,1,-12),2)
	check(not space.intersect_ray(pillar).is_empty(),"arch support collision")
	check(game.get_node("Yard").find_children("*","MeshInstance3D").filter(func(n: Node) -> bool: return n.name.begins_with("RugPothole")).size() == 1,"one rug")
	var booth := PhysicsRayQueryParameters3D.create(Vector3(-9,1,-1),Vector3(-9,1,-5),2)
	check(space.intersect_ray(booth).get("collider") == game.get_node("Yard/Substation"),"substation collision")
	check(is_equal_approx(game.get_node("Yard/ArchBlock/EastCollider").shape.size.x,11.2),"double arch width")
	var loft := PhysicsRayQueryParameters3D.create(Vector3(-4.15,1,-2),Vector3(-4.15,1,-5),2)
	check(space.intersect_ray(loft).get("collider") == game.get_node("Yard/Dovecote"),"dovecote collision")
	game.set_mode(1)
	check(not player.exploring,"mode")
	quit(failures)
