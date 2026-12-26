extends GdUnitTestSuite
## Every stage done, in order, before launch (builder_strip.gd's done, left_to_do and _gate; yard.gd's
## ask_launch and _check_launch), on the fakes: Launch is off and says what's left till the last stage is
## done; each stage's Next waits for its stage; the first take is picked for the player in Hum, Movement and
## Wormhole; a stage whose maker can't answer still counts, so launch is never blocked for good; and new
## pictures from new words send every later stage round again.

const FakeTime = preload("res://scripts/ai/fake_time.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const YARD := preload("res://scenes/yard.tscn")
const FOLDER := "user://test_launch_check/"
const SAVES := "user://test_launch_check_saves/"  # (never the player's own saves)

var yard: Node


func before_test() -> void:
	FakeTime.scale = 0.0
	FakeTime.overrides = {}
	SaveStore.folder = SAVES
	Game.current = {}
	yard = auto_free(YARD.instantiate())
	add_child(yard)
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	yard.strip.pictures.folder = FOLDER


func after_test() -> void:
	FakeTime.scale = 1.0
	Game.ship_works.stop()
	Game.makers.stop()
	SaveStore.folder = SaveStore.home  # (the test run's own: Game.use_test_folders)
	Game.current = {}
	for file in DirAccess.get_files_at(FOLDER):
		DirAccess.remove_absolute(FOLDER.path_join(file))
	DirAccess.remove_absolute(FOLDER)


func test_launch_is_off_and_says_what_is_left_till_every_stage_is_done() -> void:
	await get_tree().process_frame
	assert_bool(yard.launch.disabled).is_true()
	assert_array(yard.strip.left_to_do()).contains_exactly(["Pictures", "Shape", "Look", "Engines", "Hum", "Movement", "Wormhole", "Crew"])
	yard._check_launch()
	assert_str(yard.launch.tooltip_text).contains("Still to do before it can fly: Pictures, Shape")
	yard.ask_launch()
	assert_dict(Game.current).is_empty()  # (nothing launched, and nothing asked: there's no launching early)
	assert_object(yard.find_child("LaunchCheck", true, false)).is_null()


func test_each_next_waits_for_its_stage_and_launch_for_the_last() -> void:
	yard.craft()  # (the crafting screen: the stages are seen)
	assert_bool(_next("ToShape").disabled).is_true()  # (no picture yet)
	await _until(func() -> bool: return not yard.strip.pictures.busy())
	await get_tree().process_frame
	assert_bool(_next("ToShape").disabled).is_false()  # (the first painted is picked for you)
	_next("ToShape").pressed.emit()
	await get_tree().process_frame
	assert_bool(_next("ToLook").disabled).is_true()  # (its look waits for the finished shape)
	assert_str(yard.strip.shape.left.text).contains("left")  # (and the stage says about how long that is)
	await _until(func() -> bool: return yard.strip.model_path != "")
	await get_tree().process_frame
	assert_bool(_next("ToLook").disabled).is_false()
	assert_array(yard.strip.left_to_do()).contains_exactly(["Look", "Engines", "Hum", "Movement", "Wormhole", "Crew"])
	_next("ToLook").pressed.emit()
	await get_tree().process_frame
	assert_bool(_next("ToEngines").disabled).is_false()  # (seen: the storyteller's first choice stands unless changed)
	_next("ToEngines").pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_bool(yard.nose.visible).is_true()  # (an arrow says which way it flies, while it's faced and its engines placed)
	_next("ToHum").pressed.emit()
	await _until(func() -> bool: return yard.strip.humming.chosen == 0)  # (five made from its words, the first picked)
	await get_tree().process_frame
	assert_bool(_next("ToMoves").disabled).is_false()
	_next("ToMoves").pressed.emit()
	await get_tree().process_frame
	assert_bool(_next("ToWormhole").disabled).is_true()  # (its five ways of travelling are still being made)
	await _until(func() -> bool: return not yard.strip.travelling.busy())
	assert_int(yard.strip.travelling.chosen).is_equal(0)  # (the first picked for you)
	assert_bool(yard.strip.travelling.made()).is_true()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_object(yard.ship.get_node_or_null("TravelEffect")).is_not_null()  # (the picked way of travelling, shown on the yard's own ship)
	_next("ToWormhole").pressed.emit()
	await _until(func() -> bool: return not yard.strip.tunnelling.busy())
	assert_int(yard.strip.tunnelling.chosen).is_equal(0)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_object(yard.ship.get_node_or_null("TravelEffect")).is_null()  # (only while Movement's open)
	assert_bool(yard.strip.tunnelling.large.visible).is_true()  # (the picked take, large, where the ship is)
	assert_float(yard.strip.tunnelling.large.size.x).is_greater(400.0)
	assert_array(yard.strip.left_to_do()).contains_exactly(["Crew"])
	yard._check_launch()
	assert_bool(yard.launch.disabled).is_true()  # (one stage to go)
	_next("ToCrew").pressed.emit()
	await _until(func() -> bool: return yard.strip.left_to_do().is_empty())
	assert_array(yard.strip.left_to_do()).is_empty()
	yard._check_launch()
	assert_bool(yard.launch.disabled).is_false()
	assert_bool(yard.strip.made_so_far().all(func(row: Dictionary) -> bool: return row["done"])).is_true()
	assert_str(yard.ship_from_fields()["model"]["whole"]).is_not_empty()  # (whole when it flies)


func test_a_stage_whose_maker_cannot_answer_still_counts() -> void:
	await _to_shape()
	await _until(func() -> bool: return yard.strip.model_path != "")
	yard.strip.go_to_hum()
	await _until(func() -> bool: return yard.strip.humming.chosen == 0)
	assert_bool(yard.strip.done("hum")).is_true()
	yard.strip.humming.chosen = -1
	assert_bool(yard.strip.done("hum")).is_false()
	yard.strip.humming.gave_up = true  # (as when no hum could be made: the plain hum goes with the ship)
	assert_bool(yard.strip.done("hum")).is_true()
	yard.strip.model_path = ""
	assert_bool(yard.strip.done("shape")).is_false()
	yard.strip.shape.failed = true  # (as when the shape couldn't be made: it flies as the yard's own ship)
	assert_bool(yard.strip.done("shape")).is_true()
	assert_dict(yard.strip.model()).is_empty()


func test_new_pictures_from_new_words_send_the_later_stages_round_again() -> void:
	await _to_shape()
	await _until(func() -> bool: return yard.strip.model_path != "")
	yard.strip.go_to_look()
	yard.strip.go_to_engines()
	assert_bool(yard.strip.done("look")).is_true()
	yard.description.text = "A different ship altogether, all glass."
	yard.strip.resume()
	assert_str(yard.strip.stage).is_equal("pictures")
	assert_bool(yard.strip.done("look")).is_false()
	assert_bool(yard.strip.done("engines")).is_false()


func _to_shape() -> void:
	yard.strip.go_to_pictures()
	await _until(func() -> bool: return not yard.strip.pictures.busy())
	yard.find_child("ToShape", true, false).pressed.emit()


func _until(done: Callable) -> void:
	var since := Time.get_ticks_msec()
	await get_tree().process_frame
	while not done.call() and Time.get_ticks_msec() - since < 5000:
		await get_tree().process_frame


func _next(called: String) -> Button:
	return yard.find_child(called, true, false)
