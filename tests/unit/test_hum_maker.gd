extends GdUnitTestSuite
# gdlint: disable=max-line-length
## Each ship's own hum (hum_maker.gd, hum_stage.gd), on the fake composer: the music model asked with the
## captain's own Hum words in code's frame (the description where there are none), one looping part; the yard's
## stage makes five, a seed each, one at a time, the first picked and each heard on the spot, afresh only when
## the words change; the picked one's file goes with the ship and is kept beside its save; a ship launched
## without one is given one as its first system opens, said and heard; no file, the generated hum.

const HumMaker = preload("res://scripts/ship/hum_maker.gd")
const ShipHum = preload("res://scripts/sound/ship_hum.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const HumStage = preload("res://scripts/yard/hum_stage.gd")
const Yard = preload("res://scripts/yard/yard.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")
const YARD_SCENE := preload("res://scenes/yard.tscn")

const FOLDER := "user://test_hum_saves/"
const YARD_FOLDER := "user://test_hum_yard/"
const SHIP := {"name": "The Lantern Whale", "description": "An old whaling tender with singing pipes along its spine.", "sheet": {"hum": "Low, with a groan in it"}}


func before_test() -> void:
	FakeTime.scale = 0.0
	SaveStore.folder = FOLDER
	Game.current = {}


func after_test() -> void:
	Game.system_writer.stop()
	Game.makers.stop()
	Game.theme_player.stop()
	Game.hum.use(ShipHum.GENERIC)
	FakeTime.scale = 1.0
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home
	Game.current = {}
	if DirAccess.dir_exists_absolute(YARD_FOLDER):
		for file in DirAccess.get_files_at(YARD_FOLDER):
			DirAccess.remove_absolute(YARD_FOLDER.path_join(file))
		DirAccess.remove_absolute(YARD_FOLDER)


func test_the_music_model_is_asked_with_the_captains_own_words_for_one_looping_part() -> void:
	var ask := HumMaker.ask(SHIP, "user://x", "hum_1_3", 3)
	assert_int(ask["parts"].size()).is_equal(1)
	assert_str(str(ask["parts"][0]["part"])).is_equal("hum")
	assert_str(str(ask["parts"][0]["words"])).contains("Low, with a groan in it").contains("engine hum")  # (word for word, in code's frame)
	assert_str(str(ask["parts"][0]["words"])).not_contains("singing pipes")  # (the Hum's own words, not the whole ship)
	assert_float(ask["seconds"]).is_equal(HumMaker.MADE)
	assert_float(ask["loop_s"]).is_equal(HumMaker.LOOP)
	assert_int(ask["seed"]).is_equal(3)
	var bare := {"name": "Moth", "description": "A small grey scout.", "sheet": {"hum": ""}}
	assert_str(str(HumMaker.ask(bare, "user://x", "a", 1)["parts"][0]["words"])).contains("A small grey scout.")  # (no Hum words: the ship's description)
	assert_int(HumMaker.own_seed(SHIP)).is_equal(HumMaker.own_seed(SHIP.duplicate(true)))
	assert_bool(HumMaker.wanted(SHIP)).is_true()
	assert_bool(HumMaker.wanted({"hum_file": "user://x/ship_hum.ogg"})).is_false()
	assert_bool(HumMaker.wanted({"hum_asks": HumMaker.ASKS})).is_false()  # (tried enough: the generic hum from here on)


func test_the_yards_hum_stage_makes_five_one_at_a_time_the_first_picked_each_heard() -> void:
	var stage := _stage(SHIP.duplicate(true))
	assert_int(stage.buttons.size()).is_equal(HumMaker.TAKES)
	assert_bool(stage.buttons[0].disabled).is_true()  # (not made yet)
	var asks: int = Game.makers.composer.asked.size()
	stage.open()
	assert_str(stage.buttons[0].text).is_equal("Making…")
	assert_str(stage.note.text).contains("Making hum 1 of 5").contains("Low, with a groan in it")
	await _until(func() -> bool: return stage.files[4] != "")
	var asked: Array = Game.makers.composer.asked.slice(asks)
	assert_array(asked.map(func(a: Dictionary) -> int: return int(a["seed"]))).is_equal([1, 2, 3, 4, 5])  # (a seed each, as the pictures)
	assert_int(stage.chosen).is_equal(0)  # (the first picked till the player picks)
	assert_str(Game.hum.file).is_equal(stage.files[0])  # (heard on the spot)
	assert_bool(Game.hum.made.playing).is_true()
	stage.buttons[3].pressed.emit()
	assert_str(stage.file()).is_equal(stage.files[3])
	assert_str(Game.hum.file).is_equal(stage.files[3])
	assert_bool(stage.buttons[3].button_pressed).is_true()
	assert_bool(stage.buttons[0].button_pressed).is_false()
	assert_str(stage.note.text).contains("Hum 4, playing now")
	assert_bool(stage.hint.visible).is_true()  # (how to pick, on its own line)
	stage.open()  # (the same words: nothing made again, the pick kept)
	assert_int(Game.makers.composer.asked.size()).is_equal(asks + 5)
	assert_int(stage.chosen).is_equal(3)


func test_changed_hum_words_make_five_afresh_and_the_generated_hum_plays_meanwhile() -> void:
	var ship := SHIP.duplicate(true)
	var stage := _stage(ship)
	stage.open()
	await _until(func() -> bool: return stage.files[4] != "")
	var first := stage.files[0]
	ship["sheet"]["hum"] = "A thin whistle"
	stage.open()
	assert_int(stage.chosen).is_equal(-1)
	assert_str(stage.file()).is_empty()
	assert_str(Game.hum.file).is_empty()  # (the old pick isn't this ship's any more)
	await _until(func() -> bool: return stage.files[4] != "")
	assert_str(stage.files[0]).is_not_equal(first)
	assert_str(str(Game.makers.composer.asked[-1]["parts"][0]["words"])).contains("A thin whistle")


func test_a_hum_picked_for_other_words_isnt_this_ships() -> void:
	var ship := SHIP.duplicate(true)
	var stage := _stage(ship)
	stage.open()
	await _until(func() -> bool: return stage.files[0] != "")
	assert_str(stage.file()).is_equal(stage.files[0])
	ship["sheet"]["hum"] = "A thin whistle"  # (the words changed, the stage not opened again)
	assert_str(stage.file()).is_empty()  # (so the ship launches with none, and is given its own in flight)
	assert_str(Game.hum.file).is_empty()  # (the generic hum again)
	var playing: Dictionary = {"hum_file": stage.files[0]}
	Game.hum.use_ship(playing)
	var at: float = Game.hum.made.get_playback_position()
	Game.hum.use_ship(playing)  # (the same hum asked for again, as on arriving after a jump: it carries on)
	assert_bool(Game.hum.made.playing).is_true()
	assert_float(Game.hum.made.get_playback_position()).is_greater_equal(at)


func test_a_hum_picked_in_the_yard_goes_with_the_ship_kept_beside_its_save() -> void:
	var yard: Node = auto_free(YARD_SCENE.instantiate())
	add_child(yard)
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	yard.strip.pictures.folder = YARD_FOLDER
	assert_bool(yard.ship_from_fields().has("hum_file")).is_false()  # (none picked: made in flight from the words)
	assert_array(yard.strip.STAGES).contains(["Hum"])
	yard.strip.go_to_hum()
	assert_str(yard.strip.stage).is_equal("hum")
	await _until(func() -> bool: return yard.strip.humming.files[1] != "")
	yard.strip.humming.pick(1)
	var ship: Dictionary = yard.ship_from_fields()
	assert_str(str(ship["hum_file"])).is_equal(yard.strip.humming.files[1])
	assert_bool(HumMaker.wanted(ship)).is_false()
	assert_str(str(ship["sheet"]["hum"])).is_equal(str(yard.fields["hum"].text))  # (the captain's words as written)
	var game := Game.new_game(ship, 5)
	Yard.keep_made(game)
	assert_str(str(game["ship"]["hum_file"])).starts_with(SaveStore.made_folder(str(game["id"])))  # (its own copy: the yard's next ship can't touch it)
	assert_bool(FileAccess.file_exists(str(game["ship"]["hum_file"]))).is_true()


func test_a_ship_launched_without_a_hum_is_given_one_as_its_first_system_opens() -> void:
	var game := Game.new_game(SHIP, 11)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	assert_str(Game.hum.file).is_empty()  # (the generated hum till its own is made)
	var said := []
	Game.system_writer.hummed.connect(func() -> void: said.append(view.toast.text), CONNECT_ONE_SHOT)
	for i in 900:
		if game["ship"].has("hum_file") and not Game.system_writer.busy():
			break
		await get_tree().process_frame
	var saved: Dictionary = SaveStore.load_game(str(game["id"]))["ship"]
	assert_str(str(saved["hum_file"])).starts_with(SaveStore.made_folder(str(game["id"])))
	assert_str(Game.hum.file).is_equal(str(saved["hum_file"]))
	assert_str(str(said[0])).contains("a hum of their own")  # (said as it changes)
	assert_int(int(saved["hum_asks"])).is_equal(1)
	assert_bool(HumMaker.wanted(game["ship"])).is_false()  # (it has one: never asked for again)


func test_a_made_hum_follows_the_engines_and_a_missing_file_falls_back_to_the_generated_hum() -> void:
	var stage := _stage(SHIP.duplicate(true))
	stage.open()
	await _until(func() -> bool: return stage.files[0] != "")
	Game.hum.use_ship({"hum_file": stage.files[0]})
	Game.hum.thrust = 1.0
	for i in 30:
		await get_tree().process_frame
	assert_float(Game.hum.made.pitch_scale).is_greater(1.0)  # (a little higher under thrust)
	Game.hum.use_ship({"hum_file": "user://not_there.ogg"})
	assert_str(Game.hum.file).is_empty()
	assert_bool(Game.hum.made.playing).is_false()
	assert_dict(Game.hum.sound).is_equal(ShipHum.GENERIC)


func _stage(ship: Dictionary) -> HumStage:
	var stage: HumStage = auto_free(HumStage.new())
	stage.ship_for = func() -> Dictionary: return ship
	stage.folder = YARD_FOLDER
	add_child(stage)
	return stage


func _until(done: Callable) -> void:
	for i in 600:
		if done.call():
			return
		await get_tree().process_frame
