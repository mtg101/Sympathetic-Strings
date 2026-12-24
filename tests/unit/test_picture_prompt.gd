extends GdUnitTestSuite
## The ship made from the words alone (picture_prompt.gd, generic_ship.gd, builder_strip.gd): the
## painter's prompt keeps the player's words as written, in code's frame; the background is one of
## code's colours (the default when the answer's off the list); the default ship, as an outline once
## painting's begun; and a journey saved with the old blocks still flies them.

const PicturePrompt = preload("res://scripts/ship/picture_prompt.gd")
const Blocks = preload("res://scripts/ship/blocks.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const FakeReadings = preload("res://scripts/ai/fake_readings.gd")
const FakeWords = preload("res://scripts/ai/fake_words.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const YARD := preload("res://scenes/yard.tscn")
const SYSTEM := preload("res://scenes/system.tscn")
const SAVES := "user://test_picture_prompt_saves/"  # (never the player's own saves)
const FOLDER := "user://test_picture_prompt/"


func before_test() -> void:
	FakeTime.scale = 0.0
	FakeWords.scripted = []
	FakeWords.answers = {}
	SaveStore.folder = SAVES
	Game.current = {}


func after_test() -> void:
	FakeTime.scale = 1.0
	FakeWords.scripted = []
	Game.makers.stop()
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home  # (the test run's own: Game.use_test_folders)
	Game.current = {}
	if DirAccess.dir_exists_absolute(FOLDER):
		for file in DirAccess.get_files_at(FOLDER):
			DirAccess.remove_absolute(FOLDER.path_join(file))
		DirAccess.remove_absolute(FOLDER)


func test_the_prompt_keeps_the_players_words_as_written() -> void:
	var said := PicturePrompt.prompt("  The Hive: a vast black cube, glowing green.  ", "Pipes and grilles.", "magenta")
	assert_str(said).contains("The Hive: a vast black cube, glowing green.").contains("It looks like this: Pipes and grilles.")
	assert_str(said).contains("flat magenta background").contains("eye level").contains("hovering in mid-air")  # (never on the water: the frame's rounds)


func test_the_background_is_one_of_codes_colours() -> void:
	assert_str(PicturePrompt.background_from({"background": "cyan"})).is_equal("cyan")
	assert_str(PicturePrompt.background_from({"background": "tartan"})).is_equal(PicturePrompt.DEFAULT_BACKGROUND)
	assert_str(PicturePrompt.background_from("not even a dictionary")).is_equal(PicturePrompt.DEFAULT_BACKGROUND)
	var schema := PicturePrompt.schema()
	assert_str(schema["title"]).is_equal(PicturePrompt.TITLE)
	assert_array(schema["properties"]["background"]["enum"]).is_equal(PicturePrompt.BACKGROUNDS)
	assert_str(PicturePrompt.question("A black cube", "")[-1]["content"]).contains("A black cube")


func test_the_fake_picks_a_background_the_words_dont_mention() -> void:
	assert_str(FakeReadings.background("A black cube glowing green")["background"]).is_equal("bright blue")
	assert_str(FakeReadings.background("A grey ship")["background"]).is_equal("bright green")


func test_the_default_ship_is_an_outline_once_painting_begins() -> void:
	var yard: Node = auto_free(YARD.instantiate())
	add_child(yard)
	yard.strip.pictures.folder = FOLDER
	assert_bool((yard.ship as GenericShip).is_outline).is_false()
	yard.description.text = "The Hive: a vast black cube"
	yard.find_child("PaintShip", true, false).pressed.emit()
	assert_bool((yard.ship as GenericShip).is_outline).is_true()
	var hull: StandardMaterial3D = (yard.ship.find_child("Hull", false, false) as MeshInstance3D).material_override
	assert_float(hull.albedo_color.a).is_less(0.5)
	assert_bool(yard.ship_from_fields().has("blocks")).is_false()  # (made from the words alone)
	await _painted(yard)
	var asked: Array = (Game.makers.words as FakeWords).asked
	assert_str(asked[-1]["title"]).is_equal(PicturePrompt.TITLE)


func test_the_outline_can_be_made_solid_again() -> void:
	var ship: GenericShip = auto_free(GenericShip.new())
	var solid: Material = (ship.find_child("Hull", false, false) as MeshInstance3D).material_override
	ship.outline(true)
	ship.outline(true)  # (twice: Paint my ship, then Paint again)
	ship.outline(false)
	assert_object((ship.find_child("Hull", false, false) as MeshInstance3D).material_override).is_same(solid)


func test_the_default_ship_is_built_from_a_layouts_numbers() -> void:
	var ship: GenericShip = auto_free(GenericShip.new())
	assert_int(ship.find_children("Glow*", "MeshInstance3D", false, false).size()).is_equal(2)
	ship.build(Blocks.DEFAULT.merged({"engines": 4, "length": 40.0, "hull_colour": "#b87333"}, true))
	assert_int(ship.find_children("Glow*", "MeshInstance3D", false, false).size()).is_equal(4)
	assert_float(ship.layout["length"]).is_equal(Blocks.RANGES["length"]["max"])  # (kept to its range)
	var hull: StandardMaterial3D = (ship.find_child("Hull", false, false) as MeshInstance3D).material_override
	assert_str(hull.albedo_color.to_html(false)).is_equal("b87333")


func test_a_journey_saved_with_blocks_still_flies_them() -> void:
	Game.new_game({"name": "Old Faithful", "blocks": Blocks.DEFAULT.merged({"engines": 3}, true)}, 7)
	var system: Node = auto_free(SYSTEM.instantiate())
	add_child(system)
	assert_int(system.ship.find_children("Glow*", "MeshInstance3D", false, false).size()).is_equal(3)


## Waits until nothing's being asked, painted or waiting (at most 5 s).
func _painted(yard: Node) -> void:
	var since := Time.get_ticks_msec()
	await get_tree().process_frame
	while yard.strip.pictures.busy() and Time.get_ticks_msec() - since < 5000:
		await get_tree().process_frame
