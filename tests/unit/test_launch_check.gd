extends GdUnitTestSuite
## Launching early (yard.gd's ask_launch, builder_strip.gd's unfinished and finish_for_player), on the fakes:
## with nothing painted, asked whether to fly the yard's own ship; with a picture picked, told what will be
## done for them (its shape made in flight, its look and how it moves as they stand), and finishing starts
## its shape; nothing left, and no question, once every step's been seen.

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


func test_launching_with_nothing_painted_asks_first_and_keep_building_stays() -> void:
	yard.ask_launch()
	assert_object(yard.launch_check).is_not_null()
	var words: Label = yard.launch_check.find_child("LaunchCheckWords", true, false)
	assert_str(words.text).contains("yard's own plain ship")
	assert_str((yard.launch_check.find_child("GoOn", true, false) as Button).text).is_equal("Launch in the yard's ship")
	yard.launch_check.find_child("Stay", true, false).pressed.emit()
	assert_object(yard.launch_check).is_null()
	assert_dict(Game.current).is_empty()  # (nothing launched)


func test_launching_at_the_pictures_says_what_will_be_done_and_finishing_starts_the_shape() -> void:
	yard.strip.go_to_pictures()
	await _until(func() -> bool: return not yard.strip.pictures.busy())
	var undone: Dictionary = yard.strip.unfinished()
	assert_bool(undone["painted"]).is_true()
	var left: Array = undone["left"]
	assert_int(left.size()).is_equal(8)
	assert_str(left[0]).contains("made into its 3D shape while you fly")
	assert_str(left[1]).is_equal("Its look: as painted, clean, with no lights.")
	assert_str(left[2]).is_equal("Its engines: blue, where the game finds its back.")
	assert_str(left[3]).contains("Its hum: made for it from your words as you fly")
	assert_str(left[4]).is_equal("How it moves: steady.")
	assert_str(left[5]).contains("How it travels: as every ship does")
	assert_str(left[6]).contains("Its wormholes: read from what you wrote")
	assert_str(left[7]).contains("Its crew: found for it from your words as you fly")
	yard.ask_launch()
	assert_str((yard.launch_check.find_child("GoOn", true, false) as Button).text).is_equal("Finish it for me and launch")
	assert_int(yard.launch_check.find_children("*", "Label", true, false).size()).is_equal(10)  # (its title, its words, the eight things left)
	yard.strip.finish_for_player()
	assert_bool(Game.ship_works.busy()).is_true()  # (its shape being made, to carry on in flight)
	assert_str(yard.ship_from_fields()["model"]["picture"]).is_not_empty()


func test_nothing_is_left_once_every_step_has_been_seen() -> void:
	await _to_shape()
	yard.find_child("ToLook", true, false).pressed.emit()
	yard.strip.looks.sliders["glow"].value = 0.5
	assert_str(yard.strip.unfinished()["left"][0]).is_equal("Its engines: blue, where the game finds its back.")
	yard.find_child("ToEngines", true, false).pressed.emit()  # (the order: Pictures, Shape, Look, Engines, Hum, Movement, Wormhole, Crew)
	assert_str(yard.strip.unfinished()["left"][0]).contains("Its hum")
	yard.find_child("ToHum", true, false).pressed.emit()
	await _until(func() -> bool: return yard.strip.humming.chosen == 0)  # (five made from its words, the first picked)
	assert_str(yard.strip.unfinished()["left"][0]).is_equal("How it moves: steady.")
	yard.find_child("ToMoves", true, false).pressed.emit()
	assert_bool(yard.strip.moving.busy()).is_true()
	assert_bool((yard.strip.moving.bob_sliders["hover"] as HSlider).editable).is_false()  # (greyed out till the words model has set them)
	await _until(func() -> bool: return not yard.strip.moving.busy())
	assert_bool((yard.strip.moving.bob_sliders["hover"] as HSlider).editable).is_true()  # (then the player's to drag)
	assert_str(yard.strip.moving.bob_note.text).contains("Set from your ship's words")
	assert_float(yard.strip.moving.bob_sliders["hover"].value).is_equal_approx(0.7, 0.001)
	assert_str(yard.strip.unfinished()["left"][0]).contains("How it travels")
	await _until(func() -> bool: return not yard.strip.travelling.busy())
	yard.strip.travelling.pick(0)
	assert_str(yard.strip.unfinished()["left"][0]).contains("Its wormholes")
	yard.find_child("ToWormhole", true, false).pressed.emit()
	await _until(func() -> bool: return not yard.strip.tunnelling.busy())
	yard.strip.tunnelling.pick(0)
	assert_str(yard.strip.unfinished()["left"][0]).contains("Its crew")
	yard.find_child("ToCrew", true, false).pressed.emit()
	await _until(func() -> bool: return yard.strip.crewing.made())
	assert_array(yard.strip.unfinished()["left"]).is_empty()  # (Launch goes straight off)


func _to_shape() -> void:
	yard.strip.go_to_pictures()
	await _until(func() -> bool: return not yard.strip.pictures.busy())
	yard.find_child("ToShape", true, false).pressed.emit()


func _until(done: Callable) -> void:
	var since := Time.get_ticks_msec()
	await get_tree().process_frame
	while not done.call() and Time.get_ticks_msec() - since < 5000:
		await get_tree().process_frame
