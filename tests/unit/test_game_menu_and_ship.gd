extends GdUnitTestSuite
## The Esc menu's buttons wherever it's opened, its options page, and pausing in a system; and the
## generic ship's parts and engine glow.

const GameMenu = preload("res://scripts/ui/game_menu.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const OrbitCamera = preload("res://scripts/space/orbit_camera.gd")
const Settings = preload("res://scripts/settings.gd")


func _menu(where: String) -> GameMenu:
	var menu: GameMenu = auto_free(GameMenu.new())
	menu.build(where)
	add_child(menu)
	return menu


func test_the_menu_has_what_fits_where_its_opened() -> void:
	assert_array(_menu("title").choices()).is_equal(["Resume", "Options", "Quit"])
	assert_array(_menu("yard").choices()).is_equal(["Resume", "Options", "Back to title"])
	assert_array(_menu("system").choices()).is_equal(["Resume", "Options", "Save and quit to title", "Save and quit to desktop"])


func test_options_open_on_their_own_page_and_back() -> void:
	var menu := _menu("title")
	menu.open()
	assert_bool(menu.is_open()).is_true()
	menu.options.pressed.emit()
	assert_bool(menu.options_page.visible).is_true()
	assert_str(menu.title.text).is_equal("Options")
	menu.show_options(false)
	assert_bool(menu.pause_page.visible).is_true()


func test_the_options_offer_window_sizes_to_jump_to() -> void:
	var menu := _menu("yard")
	for size_name in ["1080p", "1440p"]:
		var pick := menu.find_child("Window_" + size_name, true, false) as Button
		assert_object(pick).is_not_null()
		pick.pressed.emit()  # (headless: no window to resize; how it's left is kept at quit: Game.remember_window)
	assert_dict(menu.WINDOW_SIZES).is_equal({"1080p": Vector2i(1920, 1080), "1440p": Vector2i(2560, 1440)})


func test_in_a_system_the_menu_pauses_the_game() -> void:
	var menu := _menu("system")
	menu.open()
	assert_bool(get_tree().paused).is_true()
	menu.resume.pressed.emit()
	assert_bool(get_tree().paused).is_false()
	assert_bool(menu.is_open()).is_false()


func test_the_ship_has_its_parts_and_its_engines_glow_with_thrust() -> void:
	var ship: Node3D = auto_free(GenericShip.new())
	for part in ["Hull", "Nose", "Cockpit", "Wings", "Fin"]:
		assert_object(ship.find_child(part, false, false)).is_not_null()
	assert_int(ship.find_children("Glow*", "MeshInstance3D", false, false).size()).is_equal(2)
	ship.set_thrust(1.0)
	assert_float(ship.thrust()).is_equal(1.0)
	ship.set_thrust(3.0)
	assert_float(ship.thrust()).is_equal(1.0)


func test_dragging_down_lifts_the_view_over_the_ship_unless_swapped() -> void:
	Settings.use_file("user://test_view_settings.cfg")
	var view: OrbitCamera = auto_free(OrbitCamera.new())
	var was: float = view.pitch
	view.turn(0.0, 20.0)
	assert_float(view.pitch).is_less(was)  # (a lower pitch: the view higher, looking down on the ship)
	Settings.change("view", "invert_y", true)
	was = view.pitch
	view.turn(0.0, 20.0)
	assert_float(view.pitch).is_greater(was)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Settings.kept_file()))
	Settings.use_file("user://test/settings.cfg")  # (the test run's own: Game.use_test_folders)


func test_the_zoom_speed_option_speeds_up_the_wheel() -> void:
	Settings.use_file("user://test_view_settings.cfg")
	var view: OrbitCamera = auto_free(OrbitCamera.new())
	view.distance = 40.0
	view.zoom_steps(OrbitCamera.WHEEL_ZOOM, 1.0)
	assert_float(view.distance).is_equal_approx(30.0, 0.01)  # (a notch in at the usual speed: a quarter closer)
	Settings.change("view", "zoom_speed", 2.0)
	view.distance = 40.0
	view.zoom_steps(OrbitCamera.WHEEL_ZOOM, 1.0)
	assert_float(view.distance).is_equal_approx(22.5, 0.01)  # (twice the speed: two notches' worth)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Settings.kept_file()))
	Settings.use_file("user://test/settings.cfg")  # (the test run's own: Game.use_test_folders)
