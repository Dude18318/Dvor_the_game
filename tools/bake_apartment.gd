extends SceneTree

func _initialize() -> void:
	var region := load("res://scenes/environments/apartment.tscn").instantiate() as NavigationRegion3D
	root.add_child(region)
	call_deferred("bake", region)

func bake(region: NavigationRegion3D) -> void:
	region.bake_navigation_mesh(false)
	var mesh := region.navigation_mesh
	print("Apartment polygons ", mesh.get_polygon_count())
	if mesh.get_polygon_count() == 0:
		quit(1)
		return
	quit(ResourceSaver.save(mesh, "res://resources/maps/apartment.tres"))
