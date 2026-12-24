extends GdUnitTestSuite
## The lights on the player's ship (scripts/ship/ship_lights.gd): a key, a fill and a rim that light the ship
## alone (its meshes marked on their layer, a swapped-in model too), turned with the camera in use.

const ShipLights = preload("res://scripts/ship/ship_lights.gd")


func _ship() -> Node3D:
	var ship := Node3D.new()
	var part := MeshInstance3D.new()
	part.mesh = BoxMesh.new()
	ship.add_child(part)
	return ship


func test_the_lights_reach_only_the_ships_meshes() -> void:
	var scene: Node3D = auto_free(Node3D.new())
	add_child(scene)
	var ship := _ship()
	var planet := MeshInstance3D.new()
	scene.add_child(ship)
	scene.add_child(planet)
	scene.add_child(ShipLights.new(ship))
	await get_tree().process_frame
	var lights: Node = scene.find_child("ShipLights", false, false)
	for light: DirectionalLight3D in [lights.key, lights.fill, lights.rim]:
		assert_int(light.light_cull_mask).is_equal(ShipLights.LAYER)
		assert_bool(light.shadow_enabled).is_false()
	assert_int((ship.get_child(0) as VisualInstance3D).layers & ShipLights.LAYER).is_equal(ShipLights.LAYER)
	assert_int(planet.layers & ShipLights.LAYER).is_equal(0)  # (a star's light still falls on everything else)


func test_a_model_swapped_in_is_lit_too() -> void:
	var scene: Node3D = auto_free(Node3D.new())
	add_child(scene)
	var ship := _ship()
	scene.add_child(ship)
	scene.add_child(ShipLights.new(ship))
	var whole := MeshInstance3D.new()
	ship.add_child(whole)
	await await_millis(int(ShipLights.MARK_SECONDS * 1000) + 200)
	assert_int(whole.layers & ShipLights.LAYER).is_equal(ShipLights.LAYER)


func test_the_lights_turn_with_the_camera() -> void:
	var scene: Node3D = auto_free(Node3D.new())
	add_child(scene)
	var camera := Camera3D.new()
	scene.add_child(camera)
	camera.make_current()
	camera.rotation_degrees = Vector3(-20, 70, 0)
	var lights := ShipLights.new(_ship())
	scene.add_child(lights)
	await get_tree().process_frame
	assert_bool(lights.global_basis.is_equal_approx(camera.global_basis)).is_true()
	assert_bool(lights.key.light_energy > lights.fill.light_energy).is_true()  # (the fill softer than the key)
	assert_float(ShipLights.FLIGHT["key"]).is_less(ShipLights.YARD["key"])  # (in flight beside the star's own light)
	lights.ship.free()
