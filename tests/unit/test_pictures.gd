extends GdUnitTestSuite
## The yard's pictures stage (pictures_stage.gd), on the fake painter: four painted one at a time from
## the words and a sketch of the blocks, the first picked till the player picks; a change repaints only
## the picked one, from itself, its words kept; at most one change waits per picture; the same words
## and blocks keep the set, changed blocks paint a new one.

const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakeWords = preload("res://scripts/ai/fake_words.gd")
const FakePainter = preload("res://scripts/ai/fake_painter.gd")
const Blocks = preload("res://scripts/ship/blocks.gd")
const YARD := preload("res://scenes/yard.tscn")
const FOLDER := "user://test_pictures/"

var yard: Node


func before_test() -> void:
	FakeTime.scale = 0.0
	FakeWords.scripted = []
	yard = auto_free(YARD.instantiate())
	add_child(yard)
	yard.strip.pictures.folder = FOLDER
	yard.description.text = "An old whaler of patched copper"


func after_test() -> void:
	FakeTime.scale = 1.0
	Game.makers.stop()
	yard.strip.pictures.clear_folder()
	DirAccess.remove_absolute(FOLDER)


func test_four_pictures_are_painted_from_the_words_and_the_blocks_the_first_picked() -> void:
	var asked_before: int = _painter().asked.size()
	yard.find_child("ToPictures", true, false).pressed.emit()
	await _painted()
	var pictures: Node = yard.strip.pictures
	assert_str(yard.strip.stage).is_equal("pictures")
	var asks: Array = _painter().asked.slice(asked_before)
	assert_int(asks.size()).is_equal(4)
	for ask: Dictionary in asks:
		assert_str(ask["prompt"]).contains("An old whaler of patched copper").contains(Blocks.in_words(yard.strip.layout))
		assert_str(ask["reference"]).is_equal(FOLDER + "blocks.png")
	for i in 4:
		assert_bool(FileAccess.file_exists(pictures.paths[i])).is_true()
		assert_object(pictures.tiles[i].icon).is_not_null()
	assert_int(pictures.chosen).is_equal(0)
	assert_bool(pictures.tiles[0].button_pressed).is_true()


func test_picking_a_picture() -> void:
	yard.strip.go_to_pictures()
	await _painted()
	var pictures: Node = yard.strip.pictures
	pictures.tiles[2].pressed.emit()
	assert_int(pictures.chosen).is_equal(2)
	assert_bool(pictures.tiles[0].button_pressed).is_false()


func test_a_change_repaints_only_the_picked_one_from_itself_its_words_kept() -> void:
	yard.strip.go_to_pictures()
	await _painted()
	var pictures: Node = yard.strip.pictures
	pictures.pick(1)
	var asked_before: int = _painter().asked.size()
	pictures.change_field.text = "  more barnacles "
	pictures.find_child("AskChange", true, false).pressed.emit()
	await _painted()
	var asks: Array = _painter().asked.slice(asked_before)
	assert_int(asks.size()).is_equal(1)
	assert_str(asks[0]["prompt"]).ends_with("Change: more barnacles")
	assert_str(asks[0]["reference"]).is_equal(pictures.paths[1])
	assert_array(pictures.changes[1]).is_equal(["more barnacles"])
	assert_str(pictures.change_field.text).is_empty()


func test_at_most_one_change_waits_for_each_picture() -> void:
	yard.strip.go_to_pictures()
	await _painted()
	var pictures: Node = yard.strip.pictures
	pictures.pick(0)
	var asked_before: int = _painter().asked.size()
	pictures.ask_change("first")
	pictures.ask_change("second")
	pictures.ask_change("third")  # (replaces "second", still waiting)
	await _painted()
	var asks: Array = _painter().asked.slice(asked_before)
	assert_array(asks.map(func(a: Dictionary) -> String: return a["prompt"].get_slice("Change: ", 1))).is_equal(["first", "third"])
	assert_array(pictures.changes[0]).is_equal(["first", "second", "third"])  # (every word the player wrote, kept)


func test_the_same_words_and_blocks_keep_the_set_new_blocks_paint_a_new_one() -> void:
	yard.strip.go_to_pictures()
	await _painted()
	var asked_before: int = _painter().asked.size()
	yard.find_child("ToBlocks", true, false).pressed.emit()
	assert_str(yard.strip.stage).is_equal("blocks")
	yard.strip.go_to_pictures()
	await _painted()
	assert_int(_painter().asked.size()).is_equal(asked_before)
	yard.find_child("ToBlocks", true, false).pressed.emit()
	(yard.strip.sliders["engines"] as HSlider).value = 4
	yard.strip.go_to_pictures()
	await _painted()
	assert_int(_painter().asked.size()).is_equal(asked_before + 4)


func test_going_on_to_the_pictures_mid_reading_ends_the_reading_cleanly() -> void:
	FakeTime.scale = 1.0  # (the reading takes a while)
	yard.find_child("BuildShip", true, false).pressed.emit()
	assert_bool(yard.strip.busy_reading()).is_true()
	FakeTime.scale = 0.0
	yard.strip.go_to_pictures()
	await _painted()
	assert_bool(yard.strip.busy_reading()).is_false()
	assert_str(yard.strip.status.text).not_contains("couldn't be read")
	assert_bool(yard.strip.read_again.disabled).is_false()
	assert_str(yard.strip.pictures.paths[3]).is_not_empty()


func _painter() -> FakePainter:
	return Game.makers.painter as FakePainter


## Waits until nothing's painting or waiting (at most 5 s).
func _painted() -> void:
	var since := Time.get_ticks_msec()
	await get_tree().process_frame
	while yard.strip.pictures.busy() and Time.get_ticks_msec() - since < 5000:
		await get_tree().process_frame
