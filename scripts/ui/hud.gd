extends CanvasLayer
@onready var debug: Label = $Debug

func set_location(indoors: bool) -> void:
	$Place/Title.text = "КВАРТИРА" if indoors else "ДВОР"
	$Slots.visible = not indoors
	$DoorPrompt/Action.text = "[E] Выйти во двор" if indoors else "[E] Войти в квартиру"
	$Exit.visible = false
	$DoorPrompt.reset_size()
	$DoorPrompt.position = Vector2(
		(get_viewport().get_visible_rect().size.x - $DoorPrompt.size.x) * 0.5,
		get_viewport().get_visible_rect().size.y - $DoorPrompt.size.y - (24.0 if indoors else 142.0)
	)

func display_hero(player: CharacterBody3D) -> void:
	var hero: Resource = player.hero
	$Stats/Row/Portrait.texture = hero.portrait
	var next: Resource = player.roster[(player.active_index + 1) % player.roster.size()]
	$Stats/Row/Portrait/Switch.tooltip_text = "Tab — " + next.display_name
	$Stats/Row/Values/Hero.text = "%s  УР.%d" % [hero.display_name.to_upper(),hero.level]
	bar($Stats/Row/Values/HP,hero.health,Color("bc3938"))
	bar($Stats/Row/Values/Stamina,hero.stamina,Color("498a52"))

func setup(player: CharacterBody3D) -> void:
	display_hero(player)
	player.hero_changed.connect(display_hero.bind(player))
	$Stats/Row/Portrait/Switch.pressed.connect(player.switch_hero)
	for i in range(4):
		var panel := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color("292936")
		style.border_color = Color("70604e")
		style.set_border_width_all(2)
		panel.add_theme_stylebox_override("panel",style)
		var icon := TextureRect.new()
		icon.texture = load("res://assets/textures/slot%d.png" % i)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(64,64)
		panel.add_child(icon)
		var label := Label.new()
		label.text = str(i+1)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.size_flags_vertical = Control.SIZE_SHRINK_END
		panel.add_child(label)
		$Slots/Row.add_child(panel)

func bar(node: ProgressBar, value: int, color: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	node.add_theme_stylebox_override("fill",style)
	node.value = value
	node.get_node("Number").text = "%d/100" % value

func update_debug(hero: CharacterBody3D, rig: Node3D, cell: Vector2i, mode: String) -> void:
	debug.text = "%d FPS  %s\nXYZ %s\n%.2f m/s  %s  %s #%d\nCamera %.1f  %.0f/%.0f\nCell %s\nPath %s  %d/%d" % [
		Engine.get_frames_per_second(),mode,hero.position.snapped(Vector3.ONE*0.01),
		hero.get_real_velocity().length(),hero.DIRECTIONS[hero.facing],hero.sprite.animation,hero.sprite.frame,
		rig.camera_size,rig.pitch,rig.yaw,cell,hero.routing,hero.agent.get_current_navigation_path_index(),hero.agent.get_current_navigation_path().size()]
