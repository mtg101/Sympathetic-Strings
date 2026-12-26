extends GdUnitTestSuite
# gdlint: disable=max-line-length
## A random ship to start from (random_ship.gd, yard.gd), on the fakes: code rolls its makings, the same seed
## the same; the question gives the model those and nothing of the ready-written ships; the answer's kept inside
## the fields' limits; in the yard it fills the fields, one at a time, asking before it replaces typed words
## and never over words typed while it was being written.

const RandomShip = preload("res://scripts/ship/random_ship.gd")
const StartingShips = preload("res://tests/starting_ships.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakeWords = preload("res://scripts/ai/fake_words.gd")
const YARD := preload("res://scenes/yard.tscn")


func before_test() -> void:
	FakeTime.scale = 0.0
	FakeTime.overrides = {}
	FakeWords.scripted = []
	FakeWords.answers = {}


func after_test() -> void:
	FakeTime.scale = 1.0
	FakeWords.scripted = []
	FakeWords.answers = {}
	Game.makers.stop()


func _yard() -> Node:
	var yard: Node = auto_free(YARD.instantiate())
	add_child(yard)
	return yard


## Waits till the yard's done writing (or a second's frames have gone by).
func _written(yard: Node) -> void:
	for i in 60:
		await get_tree().process_frame
		if not yard.writing:
			return


func test_code_rolls_the_makings_the_same_seed_the_same() -> void:
	var seen := {}
	for roll_seed in 40:
		var rolled := RandomShip.ingredients(roll_seed)
		assert_dict(RandomShip.ingredients(roll_seed)).is_equal(rolled)
		assert_bool(RandomShip.SHAPES.has(rolled["shape"])).is_true()
		assert_bool(RandomShip.MATERIALS.has(rolled["material"])).is_true()
		assert_bool(RandomShip.TEMPERAMENTS.has(rolled["temperament"])).is_true()
		assert_bool(RandomShip.ODDITIES.has(rolled["oddity"])).is_true()
		assert_int(str(rolled["letter"]).length()).is_equal(1)
		assert_bool(RandomShip.CREWS.has(rolled["crew"])).is_true()  # (who's aboard is code's roll too)
		seen[RandomShip.said(rolled)] = true
	assert_int(seen.size()).is_greater(36)  # (forty rolls, nearly all different ships)


func test_no_shape_is_a_ready_written_ships_own() -> void:
	for shape: String in RandomShip.SHAPES:
		for taken: String in ["whal", "cube", "sphere", "needle", "ring", "wheel"]:
			assert_bool(shape.contains(taken)).override_failure_message("%s is a ready-written ship's shape" % shape).is_false()


func test_the_question_gives_the_rolls_and_asks_for_every_field() -> void:
	var rolled := RandomShip.ingredients(7)
	var asked := RandomShip.question(rolled)
	var said := str(asked["messages"][-1]["content"])
	for key: String in ["shape", "material", "temperament", "oddity"]:
		assert_str(said).contains(str(rolled[key]))
	assert_str(said).contains("begins with the letter %s." % rolled["letter"])
	assert_str(str(asked["schema"]["title"])).is_equal("random ship")
	assert_array(asked["schema"]["required"]).contains_exactly(["name", "description", "personality", "wormhole_effect", "hum", "travel", "crew", "keynote", "keynote_cost"])


func test_the_answer_is_tidied_and_kept_inside_the_fields_limits() -> void:
	var long := "Mossback: a ship like a teapot. " + "Its spout glows green and its lid is brass. ".repeat(20)
	var ship := RandomShip.read({"name": "  \"Mossback\"  ", "description": long, "personality": "Dreamy,\nslow.", "wormhole_effect": "Pours space out like tea.",
		"hum": "A kettle's whistle", "keynote": "Its steam can carry a tune across a whole system.", "keynote_cost": "But It leaves it dry for a day."})
	assert_str(ship["name"]).is_equal("Mossback")
	assert_int(str(ship["description"]).length()).is_less_equal(ShipSheet.LIMITS["description"])
	assert_str(ship["description"]).ends_with("brass.")  # (cut at a sentence's end)
	assert_str(ship["personality"]).is_equal("Dreamy, slow")
	assert_str(ship["wormhole_effect"]).is_equal("Pours space out like tea")
	assert_array(ship["keynote"]).is_equal(["Its steam can carry a tune across a whole system", "it leaves it dry for a day"])
	assert_str(ShipSheet.double_edged(ship["keynote"][0], ship["keynote"][1])).is_equal("Its steam can carry a tune across a whole system, but it leaves it dry for a day")
	assert_dict(RandomShip.read({"name": "", "description": "A ship."})).is_empty()  # (no name: no ship)
	assert_dict(RandomShip.read("not a ship")).is_empty()


func test_a_random_ship_fills_the_yard_from_code_s_rolls_the_players_to_change() -> void:
	var yard := _yard()
	assert_bool(yard.writing).is_true()  # (a new game opens on a ship being written from a roll of the dice)
	assert_str(yard.name_field.busy_text).is_equal("Writing…")  # (the fields greyed out and marked till it comes: Russell, 26 Dec)
	assert_str(yard.fields["hum"].busy_text).is_equal("Writing…")
	assert_bool(yard.launch.disabled).is_true()
	assert_bool(yard.craft_button.disabled).is_true()
	yard.name_field.open()
	assert_bool(yard.name_field.is_open()).is_false()  # (not to be typed in meanwhile)
	await _written(yard)
	var opened: String = yard.name_field.text
	assert_str(opened).is_not_empty()
	assert_str(yard.name_field.busy_text).is_empty()
	assert_bool(yard.craft_button.disabled).is_false()
	assert_object(yard.find_child("StartFrom", true, false)).is_null()  # (no ready-written ships, no Clear all: Russell, 26 Dec)
	assert_object(yard.find_child("ClearAll", true, false)).is_null()
	var another: Button = yard.find_child("AnotherShip", true, false)
	var asks := func() -> int: return (Game.makers.words as FakeWords).asked.filter(func(q: Dictionary) -> bool: return q["title"] == "random ship").size()
	var asked_before: int = asks.call()
	yard.write_random(5)
	assert_bool(yard.writing).is_true()
	assert_bool(another.disabled).is_true()  # (one at a time)
	assert_str(yard.name_field.text).is_equal(opened)  # (the old words kept under the mark till it comes)
	assert_str(yard.name_field.busy_text).is_equal("Writing…")
	assert_str(yard.random_note.text).contains(str(RandomShip.ingredients(5)["shape"]))
	yard.write_random(6)  # (a second ask while one's being written: nothing)
	await _written(yard)
	assert_int(asks.call() - asked_before).is_equal(1)
	var ship: Dictionary = yard.ship_from_fields()
	var rolled := RandomShip.ingredients(5)
	assert_str(ship["name"]).is_not_equal(opened)
	assert_str(ship["description"]).contains(str(rolled["shape"]))
	assert_str(ship["description"]).contains(str(rolled["material"]))
	assert_str(ship["sheet"]["personality"]).is_not_empty()
	assert_str(ship["sheet"]["keynote"]["cost"]).is_not_empty()
	assert_bool(another.disabled).is_false()
	assert_bool(yard.craft_button.disabled).is_false()  # (written: ready to craft; Launch waits for every stage)
	assert_bool(yard.launch.disabled).is_true()
	assert_bool(yard.typed()).is_false()  # (just filled: nothing of the player's to lose yet)
	yard.description.text = "Mine now."
	assert_str(yard.ship_from_fields()["description"]).is_equal("Mine now.")


func test_it_asks_before_replacing_words_the_player_typed() -> void:
	var yard := _yard()
	await _written(yard)
	yard.description.text = "My own ship, a tin kettle."
	assert_bool(yard.typed()).is_true()
	(yard.find_child("AnotherShip", true, false) as Button).pressed.emit()
	assert_object(yard.random_check).is_not_null()
	assert_bool(yard.writing).is_false()  # (nothing asked of the model yet)
	yard.random_check.find_child("Stay", true, false).pressed.emit()
	assert_object(yard.random_check).is_null()
	assert_str(yard.description.text).is_equal("My own ship, a tin kettle.")
	yard.random_ship(9)
	yard.random_check.find_child("GoOn", true, false).pressed.emit()
	assert_bool(yard.writing).is_true()
	await _written(yard)
	assert_str(yard.description.text).contains(str(RandomShip.ingredients(9)["shape"]))


func test_an_answer_thats_no_ship_leaves_the_fields_and_says_so() -> void:
	FakeWords.scripted = ["not json at all"]
	var yard := _yard()
	await _written(yard)  # (the yard's own opening ask got the answer that's no ship)
	assert_str(yard.name_field.text).is_not_empty()  # (code's plain ship from the roll: never left blank)
	assert_str(yard.name_field.busy_text).is_empty()
	FakeWords.scripted = ["not json at all"]
	var opened: String = yard.name_field.text
	yard.write_random(3)
	await _written(yard)
	assert_str(yard.name_field.text).is_equal(opened)  # (the words before are back)
	assert_str(yard.random_note.text).contains("couldn't be written")
	assert_bool(yard.writing).is_false()


func test_every_ship_to_start_from_has_every_part_of_its_sheet_written_crew_and_all() -> void:
	var starting: Array = StartingShips.SHIPS
	var random_one := RandomShip.read(RandomShip.plain(str(RandomShip.question(RandomShip.ingredients(3))["messages"][1]["content"])))
	for ship: Dictionary in starting + [random_one]:
		for field: Array in ShipSheet.FIELDS:
			assert_str(str(ship.get(field[0], ""))).override_failure_message("%s has no %s" % [ship["name"], field[1]]).is_not_empty()
