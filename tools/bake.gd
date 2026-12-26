extends SceneTree
func _initialize() -> void:
	var yard: NavigationRegion3D = load("res://scenes/environments/yard.tscn").instantiate()
	root.add_child(yard)
	call_deferred("bake",yard)

func bake(yard: NavigationRegion3D) -> void:
	yard.bake_navigation_mesh(false)
	print("Polygons ", yard.navigation_mesh.get_polygon_count())
	quit(ResourceSaver.save(yard.navigation_mesh,"res://resources/maps/yard.tres"))
