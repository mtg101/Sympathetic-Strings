extends GdUnitTestSuite
## A ship's own way of travelling between places (travel_take.gd, drawn by travel_effect.gd, chosen in the
## yard's Movement stage: travel_stage.gd, flown in system_view.gd): only code's choices kept from an answer,
## five takes no two alike with the words' own trail and colour in each, the captain's words untouched, one
## picked going with the ship and drawn on it in flight, and a ship with none flying as every ship does.

const TravelTake = preload("res://scripts/ship/travel_take.gd")
const TravelEffect = preload("res://scripts/ship/travel_effect.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const StartingShips = preload("res://tests/starting_ships.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")
const YARD_SCENE := preload("res://scenes/yard.tscn")

const FOLDER := "user://test_travel_take_saves/"
const WORDS := "Swims along without a sound, gold bubbles in her wake"


func before_test() -> void:
	FakeTime.scale = 0.0
	SaveStore.folder = FOLDER
	Game.current = {}


func after_test() -> void:
	Game.system_writer.stop()
	Game.makers.stop()
	Game.hum.strain = 0.0
	FakeTime.scale = 1.0
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home
	Game.current = {}


func _ship(words := WORDS) -> Dictionary:
	return {"name": "Old Mother", "description": "A ship grown in the shape of a whale.", "sheet": {"travel": words}}


func test_the_sheet_has_the_box_and_every_ready_written_ship_fills_it() -> void:
	assert_array(ShipSheet.FIELDS.map(func(field: Array) -> String: return field[0])).contains(["travel"])
	for ship: Dictionary in StartingShips.SHIPS:
		assert_str(str(ship.get("travel", ""))).override_failure_message("%s has no How it travels" % ship["name"]).is_not_empty()


func test_the_question_gives_the_captains_words_and_only_codes_choices() -> void:
	var q := TravelTake.question(_ship())
	assert_str(str(q["messages"][1]["content"])).contains(WORDS)
	var props: Dictionary = q["schema"]["properties"]
	assert_array(props["trail"]["enum"]).is_equal([TravelTake.PLAIN] + TravelTake.TRAILS.keys())
	assert_array(props["around"]["enum"]).is_equal([TravelTake.PLAIN] + TravelTake.AROUNDS.keys())
	assert_array(props["spoken_of"]["items"]["enum"]).is_equal(TravelTake.OPEN_PARTS)


func test_only_codes_choices_are_kept_from_an_answer() -> void:
	var take := TravelTake.read(_ship(), {"trail": "Bubbles", "colour": "puce", "around": "wings", "ends": "ripple", "sound": "hushed",
		"spoken_of": ["sound", "around", "trail"]})
	assert_str(str(take["trail"])).is_equal("bubbles")
	assert_bool(take.has("colour")).is_false()
	assert_bool(take.has("around")).is_false()
	assert_str(str(take["ends"])).is_equal("ripple")
	assert_array(take["spoken_of"]).is_equal(["sound"])  # (only open parts it has)
	assert_str(str(take["from"])).is_equal(WORDS)
	assert_dict(TravelTake.read(_ship(), null)).is_empty()
	assert_dict(TravelTake.read(_ship(), {})).is_empty()


func test_five_takes_no_two_alike_keep_what_the_words_settle() -> void:
	var plain := TravelTake.read(_ship(), {"trail": "bubbles", "colour": "gold", "around": "as it comes", "ends": "as it comes",
		"sound": "hushed", "spoken_of": ["sound"]})
	var five := TravelTake.variants(_ship(), plain)
	assert_int(five.size()).is_equal(TravelTake.VARIANTS)
	assert_dict(five[0]).is_equal(plain)  # (the plain reading itself, first)
	var settled := {"from": WORDS, "trail": "motes", "colour": "blue", "around": "shell", "ends": "flash", "sound": "hushed",
		"spoken_of": ["around", "ends", "sound"]}
	# (Five still, with every part settled: the trail's weight and length are the dice's.)
	assert_int(TravelTake.variants(_ship(), settled).size()).is_equal(TravelTake.VARIANTS)
	var seen := {}
	for take: Dictionary in five:
		assert_str(str(take["trail"])).is_equal("bubbles")
		assert_str(str(take["colour"])).is_equal("gold")
		assert_str(str(take["sound"])).is_equal("hushed")
		seen[TravelTake.told({"travel_take": take})] = true
	assert_int(seen.size()).is_equal(TravelTake.VARIANTS)
	assert_array(TravelTake.variants(_ship(), plain)).is_equal(five)  # (the same ship, the same five)
	assert_array(TravelTake.variants(_ship(), plain, 1)).is_not_equal(five)  # (five others)


func test_with_nothing_read_the_five_are_codes_dice_each_with_something_to_see() -> void:
	var five := TravelTake.variants(_ship(""))
	assert_int(five.size()).is_equal(TravelTake.VARIANTS)
	for take: Dictionary in five:
		assert_bool(TravelTake.TRAILS.has(take["trail"])).is_true()
		assert_bool(TravelTake.COLOURS.has(take["colour"])).is_true()
		assert_bool(TravelTake.shows(take)).is_true()


func test_a_reading_that_shows_nothing_is_not_offered_as_a_take() -> void:
	var plain := {"from": WORDS, "sound": "hushed", "spoken_of": ["sound"]}
	for take: Dictionary in TravelTake.variants(_ship(), plain):
		assert_bool(TravelTake.shows(take)).is_true()
		assert_str(str(take["sound"])).is_equal("hushed")


func test_what_it_is_said_plainly_and_what_its_hum_does() -> void:
	var take := {"trail": "bubbles", "weight": "heavy", "length": "long", "around": "glow", "ends": "ripple", "colour": "gold", "sound": "rising"}
	assert_str(TravelTake.told({"travel_take": take})).is_equal(
		"heavy, long: bubbles rising behind it, a glow round it, a ripple as it goes and comes, all in gold, the hum rising")
	assert_str(TravelTake.told({})).is_empty()
	assert_float(TravelTake.strain({}, 3.0)).is_equal(0.0)
	assert_float(TravelTake.strain(take, 10.0)).is_greater(TravelTake.strain(take, 0.0))
	assert_float(TravelTake.strain({"sound": "hushed"}, 3.0)).is_less(0.0)  # (quieter than the hum as it is)
	assert_float(TravelTake.strain({"sound": "falling"}, 0.0)).is_equal(0.0)


func test_the_readings_are_asked_for_the_five_and_kept_a_line_each() -> void:
	var five := TravelTake.variants(_ship(""))
	var q := TravelTake.readings_question(_ship(), five)
	assert_str(str(q["messages"][1]["content"])).contains("5. ")
	TravelTake.apply_readings(five, {"readings": ["One.", "  Two\nlines ", "", "x".repeat(200)]})
	assert_str(str(five[0]["reading"])).is_equal("One.")
	assert_str(str(five[1]["reading"])).is_equal("Two lines")
	assert_bool(five[2].has("reading")).is_false()
	assert_int(str(five[3]["reading"]).length()).is_equal(TravelTake.READING_LIMIT)
	assert_bool(five[4].has("reading")).is_false()


func test_the_effect_is_drawn_from_the_take_and_nothing_with_none() -> void:
	var ship: Node3D = auto_free(Node3D.new())
	add_child(ship)
	assert_object(TravelEffect.on(ship, {})).is_null()
	assert_object(TravelEffect.on(ship, {"sound": "hushed"})).is_null()
	var effect: Node3D = TravelEffect.on(ship, {"trail": "bubbles", "around": "hoop", "ends": "burst", "colour": "gold"})
	assert_object(effect.trail).is_not_null()
	assert_int(effect.trail.amount).is_equal(int(TravelTake.TRAILS["bubbles"]["amount"]))
	var faint: Node3D = auto_free(TravelEffect.new({"trail": "bubbles", "weight": "faint"}))
	assert_int(faint.trail.amount).is_less(effect.trail.amount)
	assert_bool(effect.trail.local_coords).is_false()  # (left behind in space as it flies)
	assert_object(effect.around).is_not_null()
	assert_object(effect.burst).is_not_null()
	assert_bool(effect.burst.emitting).is_false()
	effect.end()
	assert_bool(effect.burst.emitting).is_true()
	effect.going = 1.0
	for i in 40:
		await get_tree().process_frame
	assert_bool(effect.trail.emitting).is_true()
	assert_bool(effect.around.visible).is_true()
	var other: Node3D = TravelEffect.on(ship, {"trail": "streak", "ends": "flash"})
	assert_object(other.around).is_null()
	assert_object(other.flash).is_not_null()
	var worn := ship.get_children().filter(func(child: Node) -> bool: return child.name == "TravelEffect" and not child.is_queued_for_deletion())
	assert_int(worn.size()).is_equal(1)


func test_a_take_picked_in_the_yards_movement_stage_goes_with_the_ship() -> void:
	var yard: Node = auto_free(YARD_SCENE.instantiate())
	add_child(yard)
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	yard.fields["travel"].text = WORDS
	assert_bool(yard.ship_from_fields().has("travel_take")).is_false()  # (none picked: it flies as every ship does)
	yard.strip.go_to_moves()
	var stage: Node = yard.strip.travelling
	assert_array(stage.takes).is_empty()  # (blank tiles, marked as being made, till the five are ready)
	assert_bool(stage.buttons[0].disabled).is_true()
	assert_str(stage.buttons[0].text).is_equal("Making…")
	for i in 300:
		if not stage.busy():
			break
		await get_tree().process_frame
	assert_bool(stage.busy()).is_false()
	assert_int(stage.takes.size()).is_equal(TravelTake.VARIANTS)
	assert_str(stage.saids[0].text).is_equal("Your words, as take 1.")
	for take: Dictionary in stage.takes:
		assert_str(str(take["trail"])).is_equal("bubbles")  # (the fake words model's plain reading, in all five)
		assert_str(str(take["colour"])).is_equal("gold")
		assert_str(str(take["sound"])).is_equal("hushed")
	assert_object(stage.effects[0]).is_not_null()
	assert_bool(stage.effects[0].showing).is_true()
	assert_bool(stage.made()).is_true()  # (the first is picked for the player)
	assert_int(stage.chosen).is_equal(0)
	stage.pick(1)
	assert_bool(stage.buttons[1].button_pressed).is_true()
	var ship: Dictionary = yard.ship_from_fields()
	assert_dict(ship["travel_take"]).is_equal(stage.takes[1])
	assert_str(str(ship["sheet"]["travel"])).is_equal(WORDS)  # (the captain's words as written)
	yard.fields["travel"].text = "Rolls along throwing off orange sparks"
	assert_bool(stage.made()).is_false()  # (the words changed: the old take isn't this ship's)
	assert_bool(yard.ship_from_fields().has("travel_take")).is_false()


func test_with_no_words_the_yards_five_are_its_own_at_once() -> void:
	var yard: Node = auto_free(YARD_SCENE.instantiate())
	add_child(yard)
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	yard.fields["travel"].text = ""
	yard.strip.go_to_moves()
	assert_int(yard.strip.travelling.takes.size()).is_equal(TravelTake.VARIANTS)
	assert_bool(yard.strip.travelling.busy()).is_false()


func test_in_flight_the_ship_travels_its_own_way_and_a_ship_with_none_as_before() -> void:
	var galaxy := Galaxy.make(4)
	var ship := _ship()
	ship["travel_take"] = {"from": WORDS, "trail": "bubbles", "colour": "gold", "ends": "ripple", "sound": "rising"}
	Game.current = SaveStore.new_game(ship, galaxy, Galaxy.start(galaxy))
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	assert_object(view.travel).is_not_null()
	assert_object(view.ship.get_node_or_null("TravelEffect")).is_not_null()
	view.fly_to("w1")
	assert_object(view.trip).is_not_null()
	for i in 90:
		await get_tree().process_frame
	if view.trip != null:
		assert_float(view.travel.going).is_greater(0.0)
		assert_float(Game.hum.strain).is_greater(0.0)
	view.trip.elapsed = view.trip.seconds
	for i in 3:
		await get_tree().process_frame
	assert_object(view.trip).is_null()
	assert_float(view.travel.going).is_equal(0.0)
	assert_float(Game.hum.strain).is_equal(0.0)

	Game.current = SaveStore.new_game(_ship(), galaxy, Galaxy.start(galaxy))
	var plain: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(plain)
	assert_object(plain.travel).is_null()
	assert_object(plain.ship.get_node_or_null("TravelEffect")).is_null()
