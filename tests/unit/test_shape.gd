extends GdUnitTestSuite
## The yard's shape stage (ship_works.gd, made_ship.gd, shape_stage.gd), on the fake shaper: the rough
## shape then the whole one; the same painting not shaped twice, a new one stopping the old; the rough
## shown in the yard, then the whole; three looks drawn by code; back to the blocks; and launching
## before the whole one's done, which flies the rough till the whole takes its place and is saved.

const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakeWords = preload("res://scripts/ai/fake_words.gd")
const FakePainter = preload("res://scripts/ai/fake_painter.gd")
const FakeShaper = preload("res://scripts/ai/fake_shaper.gd")
const MadeShip = preload("res://scripts/ship/made_ship.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const Shaper = preload("res://scripts/ai/shaper.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const Blocks = preload("res://scripts/ship/blocks.gd")
const YARD := preload("res://scenes/yard.tscn")
const SYSTEM := preload("res://scenes/system.tscn")
const FOLDER := "user://test_shape/"
const SAVES := "user://test_shape_saves/"  # (never the player's own saves)

var yard: Node


func before_test() -> void:
	FakeTime.scale = 0.0
	FakeTime.overrides = {}
	FakeWords.scripted = []
	SaveStore.folder = SAVES
	Game.current = {}
	yard = auto_free(YARD.instantiate())
	add_child(yard)
	yard.strip.pictures.folder = FOLDER


func after_test() -> void:
	FakeTime.scale = 1.0
	FakeTime.overrides = {}
	Game.ship_works.stop()
	Game.makers.stop()
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = "user://saves/"
	Game.current = {}
	for file in DirAccess.get_files_at(FOLDER):
		DirAccess.remove_absolute(FOLDER.path_join(file))
	DirAccess.remove_absolute(FOLDER)


func test_the_ship_works_makes_the_rough_shape_then_the_whole_one() -> void:
	var picture := _a_picture()
	var made: Array = []
	Game.ship_works.shaped.connect(func(stage: String, path: String) -> void: made.append([stage, path]))
	Game.ship_works.make(picture, FOLDER, "one")
	await _until(func() -> bool: return Game.ship_works.whole != "")
	assert_array(made).is_equal([[Shaper.ROUGH, FOLDER + "rough.glb"], [Shaper.WHOLE, FOLDER + "whole.glb"]])
	assert_bool(FileAccess.file_exists(Game.ship_works.whole)).is_true()


func test_the_same_painting_isnt_shaped_twice_a_new_one_stops_the_old() -> void:
	var picture := _a_picture()
	var shaper := Game.makers.shaper as FakeShaper
	Game.ship_works.make(picture, FOLDER, "one")
	await _until(func() -> bool: return Game.ship_works.whole != "")
	var asked: int = shaper.asked.size()
	Game.ship_works.make(picture, FOLDER, "one")
	assert_int(shaper.asked.size()).is_equal(asked)
	assert_str(Game.ship_works.whole).is_not_empty()
	Game.ship_works.make(picture, FOLDER, "two")  # (the picture painted again)
	assert_str(Game.ship_works.whole).is_empty()
	await _until(func() -> bool: return Game.ship_works.whole != "")
	assert_int(shaper.asked.size()).is_equal(asked + 2)


func test_the_yard_shows_the_rough_shape_then_the_whole_one_in_its_look() -> void:
	await _to_shape()
	await _until(func() -> bool: return Game.ship_works.whole != "")
	assert_object(yard.ship).is_instanceof(MadeShip)
	assert_str((yard.ship as MadeShip).path).is_equal(Game.ship_works.whole)
	assert_float((yard.ship as MadeShip).length()).is_equal_approx(MadeShip.LENGTH, 0.01)
	yard.strip.shape.look_buttons["weathered"].pressed.emit()
	var mesh: MeshInstance3D = yard.ship.find_children("*", "MeshInstance3D", true, false)[0]
	assert_float((mesh.material_override as StandardMaterial3D).roughness).is_equal_approx(0.95, 0.001)
	yard.strip.shape.look_buttons["painted"].pressed.emit()
	assert_object(mesh.material_override).is_null()  # (as painted: the model's own)
	assert_str(yard.ship_from_fields()["model"]["look"]).is_equal("painted")


func test_back_to_the_blocks_shows_the_blocks() -> void:
	await _to_shape()
	await _until(func() -> bool: return yard.ship is MadeShip)
	yard.find_child("ToPicturesBack", true, false).pressed.emit()
	yard.find_child("ToBlocks", true, false).pressed.emit()
	assert_object(yard.ship).is_instanceof(GenericShip)


func test_launching_before_the_whole_ones_done_flies_the_rough_till_it_takes_its_place() -> void:
	FakeTime.overrides = {"whole": 0.4}
	await _to_shape()
	await _until(func() -> bool: return Game.ship_works.rough != "")
	var ship: Dictionary = yard.ship_from_fields()
	assert_str(ship["model"]["whole"]).is_empty()
	yard._launching = true  # (as launch_ship does, without changing scene)
	var game := Game.new_game(ship, 3)
	yard.keep_made(game)
	Game.ship_works.for_game = str(game["id"])
	yard.free()
	var system: Node = auto_free(SYSTEM.instantiate())
	add_child(system)
	var made := SaveStore.made_folder(str(game["id"]))
	assert_str((system.ship as MadeShip).path).is_equal(made.path_join("rough.glb"))  # (kept beside the save)
	assert_bool(FileAccess.file_exists(made.path_join("picture_1.png"))).is_true()
	await _until(func() -> bool: return Game.ship_works.whole != "")
	assert_str((system.ship as MadeShip).path).is_equal(made.path_join("whole.glb"))
	var saved := SaveStore.load_game(str(game["id"]))
	assert_str(saved["ship"]["model"]["whole"]).is_equal(made.path_join("whole.glb"))


func test_a_whole_model_done_after_quitting_is_kept_and_saved_into_its_own_journey_only() -> void:
	FakeTime.overrides = {"whole": 0.4}
	await _to_shape()
	await _until(func() -> bool: return Game.ship_works.rough != "")
	yard._launching = true
	var game := Game.new_game(yard.ship_from_fields(), 3)
	yard.keep_made(game)
	Game.ship_works.for_game = str(game["id"])
	yard.free()
	var other := Game.new_game({"name": "Another", "model": {"picture": "x", "rough": game["ship"]["model"]["rough"], "whole": "", "look": "painted"}}, 4)
	var system: Node = auto_free(SYSTEM.instantiate())  # (the other journey open meanwhile)
	add_child(system)
	await _until(func() -> bool: return Game.ship_works.whole != "")
	await get_tree().process_frame
	var kept := SaveStore.made_folder(str(game["id"])).path_join("whole.glb")
	assert_str(SaveStore.load_game(str(game["id"]))["ship"]["model"]["whole"]).is_equal(kept)
	assert_str(SaveStore.load_game(str(other["id"]))["ship"]["model"]["whole"]).is_empty()  # (never another journey's)
	assert_str((system.ship as MadeShip).path).is_not_equal(kept)


func test_launch_flies_what_the_yard_shows() -> void:
	await _to_shape()
	await _until(func() -> bool: return Game.ship_works.whole != "")
	assert_dict(yard.ship_from_fields()["model"]).is_not_empty()
	yard.find_child("ToPicturesBack", true, false).pressed.emit()
	yard.find_child("ToBlocks", true, false).pressed.emit()
	assert_bool(yard.ship_from_fields().has("model")).is_false()  # (the blocks shown: the blocks launched)


## A picture to shape, painted by the fake.
func _a_picture() -> String:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var path := FOLDER + "picture.png"
	FakePainter.draw("a ship", 1, "").save_png(path)
	return path


## Through the stages to the shape, on the fakes.
func _to_shape() -> void:
	yard.strip.go_to_pictures()
	await _until(func() -> bool: return not yard.strip.pictures.busy())
	yard.find_child("ToShape", true, false).pressed.emit()


func _until(done: Callable) -> void:
	var since := Time.get_ticks_msec()
	await get_tree().process_frame
	while not done.call() and Time.get_ticks_msec() - since < 5000:
		await get_tree().process_frame


func test_launching_at_once_flies_the_yards_own_blocks() -> void:
	var ship: Dictionary = yard.ship_from_fields()
	assert_dict(ship["blocks"]).is_equal(Blocks.DEFAULT)
	assert_bool(ship.has("model") or ship.has("picture")).is_false()


func test_launching_at_the_pictures_keeps_the_picture_and_the_words_for_its_changes() -> void:
	yard.strip.go_to_pictures()
	await _until(func() -> bool: return not yard.strip.pictures.busy())
	yard.strip.pictures.ask_change("more barnacles")
	await _until(func() -> bool: return not yard.strip.pictures.busy())
	var game := Game.new_game(yard.ship_from_fields(), 5)
	yard.keep_made(game)
	var picked: Dictionary = SaveStore.load_game(str(game["id"]))["ship"]["picture"]
	assert_str(picked["path"]).is_equal(SaveStore.made_folder(str(game["id"])).path_join("picture_1.png"))
	assert_bool(FileAccess.file_exists(picked["path"])).is_true()
	assert_array(picked["changes"]).is_equal(["more barnacles"])
	assert_bool(SaveStore.load_game(str(game["id"])).get("ship", {}).has("model")).is_false()  # (blocks shown: blocks flown)


func test_a_journey_reloaded_with_only_its_rough_shape_makes_its_whole_one_again() -> void:
	FakeTime.overrides = {"whole": 0.4}
	await _to_shape()
	await _until(func() -> bool: return Game.ship_works.rough != "")
	var game := Game.new_game(yard.ship_from_fields(), 6)
	yard.keep_made(game)
	Game.ship_works.stop()  # (lost: the player quit, or built another ship)
	yard.free()
	FakeTime.overrides = {}
	Game.current = SaveStore.load_game(str(game["id"]))
	var system: Node = auto_free(SYSTEM.instantiate())
	add_child(system)
	var kept := SaveStore.made_folder(str(game["id"])).path_join("whole.glb")
	await _until(func() -> bool: return (system.ship as MadeShip).path == kept)
	assert_str((system.ship as MadeShip).path).is_equal(kept)
	assert_str(SaveStore.load_game(str(game["id"]))["ship"]["model"]["whole"]).is_equal(kept)


func test_a_remake_never_stops_another_journeys_whole_model() -> void:
	FakeTime.overrides = {"whole": 0.4}
	Game.ship_works.make(_a_picture(), FOLDER, "a")
	Game.ship_works.for_game = "journey-a"
	var other := {"id": "journey-b", "ship": {"model": {"picture": FOLDER + "picture.png", "rough": "", "whole": ""}}}
	assert_str(Game.ship_works.resume_whole(other)).contains("another ship")
	assert_bool(Game.ship_works.busy()).is_true()
	assert_str(Game.ship_works.for_game).is_equal("journey-a")
	assert_str(Game.ship_works.resume_whole({"id": "journey-c", "ship": {"model": {"picture": "user://nowhere.png"}}})).contains("picture")
