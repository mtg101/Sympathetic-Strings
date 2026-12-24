extends GdUnitTestSuite
## The ship's hum and the sound options: the generic hum on the title, a ship's own once it has one,
## the hum's level on its own bus, and every sound quiet while the window's behind (if that's on).

const ShipHum = preload("res://scripts/sound/ship_hum.gd")
const BackgroundQuiet = preload("res://scripts/sound/background_quiet.gd")
const Settings = preload("res://scripts/settings.gd")


func before_test() -> void:
	Settings.use_file("user://test_sound_settings.cfg")


func after_test() -> void:
	Settings.behind = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Settings.kept_file()))
	Settings.use_file("user://test/settings.cfg")  # (the test run's own: Game.use_test_folders)
	Settings.apply()


func test_a_ship_with_no_hum_of_its_own_hums_the_generic_one() -> void:
	assert_dict(ShipHum.for_ship({"name": "Moth"})).is_equal(ShipHum.GENERIC)


func test_a_ship_with_its_own_hum_hums_that() -> void:
	var hum := ShipHum.for_ship({"hum_sound": {"pitch": 41.0, "air": 0.2}})
	assert_float(float(hum["pitch"])).is_equal(41.0)
	assert_float(float(hum["air"])).is_equal(0.2)
	assert_array(hum["overtones"]).is_equal(ShipHum.GENERIC["overtones"])  # (what it doesn't say, from the generic)


func test_the_hum_never_goes_past_full_scale() -> void:
	var gains := []
	for strength in ShipHum.GENERIC["overtones"]:
		gains.append(float(strength) * (1.0 + float(ShipHum.GENERIC["shimmer"])))  # (every overtone at the top of its swell)
	var loudest := 0.0
	for i in 2000:
		loudest = maxf(loudest, absf(ShipHum.voice(i * 0.0137, gains)))
	assert_float(loudest * (1.0 + float(ShipHum.GENERIC["breath"])) / ShipHum.loudest(ShipHum.GENERIC)).is_less_equal(1.0)


func test_the_hum_is_never_the_same_twice() -> void:
	var hum: ShipHum = auto_free(ShipHum.new())
	hum.sound = ShipHum.GENERIC.duplicate(true)
	hum.use(ShipHum.GENERIC)
	var pitches := {}
	var gains := {}
	for step in 400:  # (forty seconds of slow changes, a tenth of a second at a time)
		var now: Dictionary = hum._slow_values(0.1)
		pitches[snappedf(now["pitch"], 0.01)] = true
		gains[snappedf(now["gains"][1], 0.001)] = true
	assert_int(pitches.size()).is_greater(20)  # (the pitch wanders)
	assert_int(gains.size()).is_greater(20)  # (the overtones swell and fade)


func test_the_title_hums_the_generic_hum() -> void:
	Game.hum.use(ShipHum.for_ship({"hum_sound": {"pitch": 30.0}}))
	var title: Node = auto_free(load("res://scenes/title.tscn").instantiate())
	add_child(title)
	await get_tree().process_frame
	assert_dict(Game.hum.sound).is_equal(ShipHum.GENERIC)


func test_the_hum_has_its_own_level() -> void:
	Settings.change("sound", "hum", 0.25)
	var bus := Settings.hum_bus()
	assert_str(AudioServer.get_bus_name(bus)).is_equal("Hum")
	assert_float(AudioServer.get_bus_volume_db(bus)).is_equal_approx(linear_to_db(0.25), 0.01)
	Settings.change("sound", "hum", 0.0)
	assert_bool(AudioServer.is_bus_mute(bus)).is_true()


func test_everything_is_quiet_behind_another_window_unless_that_is_off() -> void:
	Settings.behind = true
	Settings.apply()
	assert_bool(AudioServer.is_bus_mute(0)).is_true()
	Settings.change("sound", "quiet_in_background", false)
	assert_bool(AudioServer.is_bus_mute(0)).is_false()
	Settings.change("sound", "quiet_in_background", true)
	Settings.behind = false
	Settings.apply()
	assert_bool(AudioServer.is_bus_mute(0)).is_false()


func test_a_click_or_key_proves_the_window_is_in_front_but_the_mouse_passing_does_not() -> void:
	var click := InputEventMouseButton.new()
	click.pressed = true
	var key := InputEventKey.new()
	key.pressed = true
	assert_bool(BackgroundQuiet.proves_in_front(click)).is_true()
	assert_bool(BackgroundQuiet.proves_in_front(key)).is_true()
	assert_bool(BackgroundQuiet.proves_in_front(InputEventMouseMotion.new())).is_false()


func test_the_first_focus_out_after_launching_behind_is_the_window_coming_forward() -> void:
	assert_bool(BackgroundQuiet.coming_forward(true, false)).is_true()
	assert_bool(BackgroundQuiet.coming_forward(false, true)).is_false()
	assert_bool(BackgroundQuiet.coming_forward(false, false)).is_false()
