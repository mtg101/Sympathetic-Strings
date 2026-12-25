extends GdUnitTestSuite
## The camera's views: each button, C to go through them, Chase behind the ship, Fly-by waiting ahead,
## and the player's hand on the view taking it back to Free without a jump.

const OrbitCamera = preload("res://scripts/space/orbit_camera.gd")
const Settings = preload("res://scripts/settings.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FOLDER := "user://test_camera_saves/"  # (never the player's own saves)


func before_test() -> void:
	Settings.use_file("user://test_camera_settings.cfg")
	SaveStore.folder = FOLDER


func after_test() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Settings.kept_file()))
	Settings.use_file("user://test/settings.cfg")  # (the test run's own: Game.use_test_folders)
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home  # (the test run's own: Game.use_test_folders)
	Game.current = {}


func _ship_and_camera() -> Array:
	var ship: Node3D = auto_free(Node3D.new())
	add_child(ship)
	ship.look_at(Vector3(0, 0, -10), Vector3.UP)  # (facing -z)
	var camera: OrbitCamera = auto_free(OrbitCamera.new())
	camera.target = ship
	add_child(camera)
	return [ship, camera]


func test_c_goes_through_every_view_and_back_to_free() -> void:
	var camera: OrbitCamera = _ship_and_camera()[1]
	var seen := [camera.view]
	for i in OrbitCamera.VIEWS.size():
		camera.next_view()
		seen.append(camera.view)
	assert_array(seen).is_equal(OrbitCamera.VIEWS + ["free"])


func test_chase_sits_behind_the_ship() -> void:
	var pair := _ship_and_camera()
	var camera: OrbitCamera = pair[1]
	camera.set_view("chase")
	for i in 120:
		camera._process(1.0 / 30.0)
	assert_float(camera.global_position.z).is_greater(5.0)  # (the ship faces -z: behind it is +z)
	assert_float(absf(camera.global_position.x)).is_less(1.0)


func test_fly_by_waits_ahead_and_cuts_ahead_again_once_passed() -> void:
	var spot := OrbitCamera.flyby_spot(Vector3.ZERO, Vector3.FORWARD, 45.0, 1.0)
	assert_float(spot.z).is_less(-100.0)  # (fast: well ahead, a few seconds on)
	assert_bool(OrbitCamera.flyby_passed(spot, Vector3.ZERO, Vector3.FORWARD)).is_false()
	assert_bool(OrbitCamera.flyby_passed(spot, spot + Vector3.FORWARD * 20.0, Vector3.FORWARD)).is_true()
	assert_float(OrbitCamera.flyby_spot(Vector3.ZERO, Vector3.FORWARD, 1.5, 1.0).z).is_equal_approx(-14.0, 0.01)  # (circling slowly: close)


func test_dragging_takes_the_view_back_to_free_from_where_it_is() -> void:
	var camera: OrbitCamera = _ship_and_camera()[1]
	camera.set_view("shoulder")
	for i in 60:
		camera._process(1.0 / 30.0)
	var was := camera.global_position
	camera.take_over()
	assert_str(camera.view).is_equal("free")
	camera._process(1.0 / 30.0)
	assert_vector(camera.global_position).is_equal_approx(was, Vector3.ONE * 0.05)


func test_the_system_screen_has_a_button_for_each_view_and_remembers_the_pick() -> void:
	Game.new_game({"name": "Moth"}, 5)
	var view: Node = auto_free(load("res://scenes/system.tscn").instantiate())
	add_child(view)
	await get_tree().process_frame
	assert_array(view.view_buttons.keys()).is_equal(OrbitCamera.VIEWS)
	view.view_buttons["wide"].pressed.emit()
	assert_str(view.camera.view).is_equal("wide")
	assert_bool(view.view_buttons["wide"].button_pressed).is_true()
	assert_str(str(Settings.value("view", "camera"))).is_equal("wide")
	for i in OrbitCamera.VIEWS.size():  # (C goes round: only the view it's on lit, never one it passed)
		view.camera.next_view()
		var lit: Array = view.view_buttons.keys().filter(func(v: String) -> bool: return view.view_buttons[v].button_pressed)
		assert_array(lit).is_equal([view.camera.view])


func test_shoulder_looks_the_way_the_ship_points() -> void:
	var camera: OrbitCamera = _ship_and_camera()[1]
	camera.set_view("shoulder")
	for i in 120:
		camera._process(1.0 / 30.0)
	var looking := -camera.global_basis.z
	assert_float(looking.dot(Vector3.FORWARD)).is_greater(0.9)  # (the ship faces -z, and so does the view)


func test_the_yards_shift_grows_with_the_zoom_so_the_ship_keeps_its_place() -> void:
	var target: Node3D = auto_free(Node3D.new())
	add_child(target)
	var camera: OrbitCamera = auto_free(OrbitCamera.new())
	camera.target = target
	camera.offset_share = Vector2(-0.4, -0.155)
	camera.distance = 9.0
	add_child(camera)
	camera.snap()
	camera._process(0.016)
	var near := Vector2(camera.h_offset, camera.v_offset)
	camera.distance = 27.0
	camera.snap()
	camera._process(0.016)
	assert_vector(Vector2(camera.h_offset, camera.v_offset)).is_equal_approx(near * 3.0, Vector2(0.01, 0.01))  # (three times as far, three times the shift)
	assert_float(near.x).is_equal_approx(-3.6, 0.01)  # (the yard's look at its starting zoom, as before)
