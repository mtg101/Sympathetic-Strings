extends GdUnitTestSuite
## The yard's blocks (blocks.gd, generic_ship.gd, builder_strip.gd): code's kit and its limits, the
## words read into three layouts (on the fake words model), the ship built from a layout's numbers,
## the strip's reading, picking and tweaking in the yard, and the blocks carried into the journey.

const Blocks = preload("res://scripts/ship/blocks.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const FakeReadings = preload("res://scripts/ai/fake_readings.gd")
const FakeWords = preload("res://scripts/ai/fake_words.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const YARD := preload("res://scenes/yard.tscn")
const SYSTEM := preload("res://scenes/system.tscn")
const FOLDER := "user://test_blocks_saves/"  # (never the player's own saves)


func before_test() -> void:
	FakeTime.scale = 0.0
	FakeWords.scripted = []
	FakeWords.answers = {}
	SaveStore.folder = FOLDER
	Game.current = {}


func after_test() -> void:
	FakeTime.scale = 1.0
	FakeWords.scripted = []
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = "user://saves/"
	Game.current = {}


func test_there_are_always_three_layouts_each_kept_to_the_kit() -> void:
	var huge := {"name": "Huge", "length": 40.0, "span": 3.0, "engines": 2.6, "bulk": 1.0, "hull_colour": "#b87333", "trim_colour": "nonsense"}
	var read := Blocks.layouts_from({"layouts": [huge]})
	assert_int(read.size()).is_equal(Blocks.LAYOUTS)
	assert_float(read[0]["length"]).is_equal(Blocks.RANGES["length"]["max"])
	assert_int(read[0]["engines"]).is_equal(3)
	assert_str(read[0]["hull_colour"]).is_equal("#b87333")
	assert_str(read[0]["trim_colour"]).is_equal(Blocks.DEFAULT["trim_colour"])
	assert_array(read[0]["kept"]).contains_exactly_in_any_order(["length", "engines", "trim_colour"])  # (what had to change, for the log)
	assert_str(read[1]["name"]).is_equal(Blocks.DEFAULT["name"])  # (a layout not given: the yard's own blocks)
	assert_int(Blocks.layouts_from("not even a dictionary").size()).is_equal(Blocks.LAYOUTS)


func test_the_question_asks_for_three_layouts_within_the_kit() -> void:
	var schema := Blocks.schema()
	assert_str(schema["title"]).is_equal(Blocks.TITLE)
	assert_int(schema["properties"]["layouts"]["minItems"]).is_equal(3)
	assert_int(schema["properties"]["layouts"]["maxItems"]).is_equal(3)
	assert_float(schema["properties"]["layouts"]["items"]["properties"]["bulk"]["maximum"]).is_equal(1.6)
	var asked := Blocks.question("An old whaler.", "Copper and green glass")
	assert_str(asked[1]["content"]).contains("An old whaler.").contains("Copper and green glass")


func test_the_fake_reads_colours_and_size_from_the_words() -> void:
	var read: Array = FakeReadings.blocks("A long old whaler of patched copper and green glass")["layouts"]
	assert_int(read.size()).is_equal(3)
	assert_str(read[0]["hull_colour"]).is_equal(FakeReadings.COLOURS["copper"])
	assert_str(read[0]["trim_colour"]).is_equal(FakeReadings.COLOURS["green"])
	assert_float(read[0]["length"]).is_greater(Blocks.DEFAULT["length"])
	assert_float(read[1]["bulk"]).is_less(read[0]["bulk"])  # (leaner)
	assert_int(read[2]["engines"]).is_greater(read[0]["engines"])  # (heavier)


func test_a_longer_layout_is_drawn_longer() -> void:
	var short := Blocks.DEFAULT.merged({"length": 2.4}, true)
	var long := Blocks.DEFAULT.merged({"length": 6.0}, true)
	assert_int(_lit_columns(Blocks.sketch(long))).is_greater(_lit_columns(Blocks.sketch(short)) + 40)


func test_the_ship_is_built_from_a_layouts_numbers() -> void:
	var ship: GenericShip = auto_free(GenericShip.new())
	assert_int(ship.find_children("Glow*", "MeshInstance3D", false, false).size()).is_equal(2)  # (the default: the generic ship)
	var nose_was: float = (ship.find_child("Nose", false, false) as Node3D).position.z
	ship.build(Blocks.DEFAULT.merged({"engines": 4, "length": 6.0, "hull_colour": "#b87333"}, true))
	assert_int(ship.find_children("Glow*", "MeshInstance3D", false, false).size()).is_equal(4)
	assert_float((ship.find_child("Nose", false, false) as Node3D).position.z).is_less(nose_was)  # (further forward)
	var hull: StandardMaterial3D = (ship.find_child("Hull", false, false) as MeshInstance3D).material_override
	assert_str(hull.albedo_color.to_html(false)).is_equal("b87333")
	ship.set_thrust(1.0)
	ship.build({})
	assert_float(ship.thrust()).is_equal(1.0)  # (rebuilt, still pushing)


func test_building_in_the_yard_reads_the_words_and_picks_the_first_reading() -> void:
	var yard: Node = auto_free(YARD.instantiate())
	add_child(yard)
	yard.description.text = "A small red racer with wide wings"
	yard.find_child("BuildShip", true, false).pressed.emit()
	await _read(yard)
	assert_array(yard.strip.layouts).has_size(3)
	assert_str(yard.strip.layout["hull_colour"]).is_equal(FakeReadings.COLOURS["red"])
	assert_str(yard.ship.layout["hull_colour"]).is_equal(FakeReadings.COLOURS["red"])  # (the ship rebuilt)
	assert_bool(yard.strip.layout_buttons[0].button_pressed).is_true()
	assert_str(yard.strip.layout_buttons[1].text).is_equal("Leaner and faster")
	yard.strip.layout_buttons[2].pressed.emit()
	assert_int(yard.ship.find_children("Glow*", "MeshInstance3D", false, false).size()).is_equal(int(yard.strip.layouts[2]["engines"]))


func test_tweaking_while_its_read_isnt_overwritten_by_the_reading() -> void:
	FakeTime.scale = 1.0  # (the reading takes a while)
	var yard: Node = auto_free(YARD.instantiate())
	add_child(yard)
	yard.find_child("BuildShip", true, false).pressed.emit()
	(yard.strip.sliders["engines"] as HSlider).value = 4
	assert_int(yard.ship.find_children("Glow*", "MeshInstance3D", false, false).size()).is_equal(4)
	Game.makers.stop()
	await await_millis(50)


func test_a_reading_that_fails_leaves_the_blocks_to_the_player() -> void:
	FakeWords.scripted = ["not json"]
	var yard: Node = auto_free(YARD.instantiate())
	add_child(yard)
	yard.find_child("BuildShip", true, false).pressed.emit()
	await _read(yard)
	assert_str(yard.strip.status.text).contains("couldn't be read")
	assert_bool(yard.strip.layout_buttons[0].disabled).is_true()
	assert_bool((yard.strip.sliders["length"] as HSlider).editable).is_true()


func test_the_blocks_go_into_the_journey_and_its_ship_is_built_from_them() -> void:
	var yard: Node = auto_free(YARD.instantiate())
	add_child(yard)
	(yard.strip.sliders["engines"] as HSlider).value = 3
	var ship: Dictionary = yard.ship_from_fields()
	assert_int(ship["blocks"]["engines"]).is_equal(3)
	Game.new_game(ship, 7)
	var system: Node = auto_free(SYSTEM.instantiate())
	add_child(system)
	assert_int(system.ship.find_children("Glow*", "MeshInstance3D", false, false).size()).is_equal(3)


## Waits until the strip's reading is done (at most 5 s).
func _read(yard: Node) -> void:
	var since := Time.get_ticks_msec()
	await get_tree().process_frame
	while yard.strip.busy_reading() and Time.get_ticks_msec() - since < 5000:
		await get_tree().process_frame


## How many columns of the sketch have anything drawn in them.
static func _lit_columns(image: Image) -> int:
	var count := 0
	for x in image.get_width():
		for y in image.get_height():
			if image.get_pixel(x, y).v > 0.2:
				count += 1
				break
	return count
