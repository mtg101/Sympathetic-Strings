extends GdUnitTestSuite
## The yard's pictures stage (pictures_stage.gd), on the fake painter: five painted one at a time from
## the words alone (no sketch), the first picked till the player picks; a change repaints only the
## picked one, from itself, its words kept; at most one change waits per picture; the same words keep
## the set, changed words paint a new one; stopped mid-asking, nothing's left waiting.

const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakeWords = preload("res://scripts/ai/fake_words.gd")
const FakePainter = preload("res://scripts/ai/fake_painter.gd")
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


func test_five_pictures_are_painted_from_the_words_alone_the_first_picked() -> void:
	var asked_before: int = _painter().asked.size()
	yard.find_child("PaintShip", true, false).pressed.emit()
	await _painted()
	var pictures: Node = yard.strip.pictures
	assert_str(yard.strip.stage).is_equal("pictures")
	var asks: Array = _painter().asked.slice(asked_before)
	assert_int(asks.size()).is_equal(5)
	for ask: Dictionary in asks:
		assert_str(ask["prompt"]).contains("An old whaler of patched copper").contains("bright green background")
		assert_str(ask["reference"]).is_empty()
	for i in 5:
		assert_bool(FileAccess.file_exists(pictures.paths[i])).is_true()
		assert_object(pictures.tiles[i].icon).is_not_null()
	assert_int(pictures.chosen).is_equal(0)
	assert_bool(pictures.tiles[0].button_pressed).is_true()
	assert_str(yard.strip.status.text).contains("Click the picture closest to your ship")  # (not left at "Painting picture 5 of 5")


func test_picking_a_picture() -> void:
	yard.strip.go_to_pictures()
	await _painted()
	var pictures: Node = yard.strip.pictures
	pictures.tiles[2].pressed.emit()
	assert_int(pictures.chosen).is_equal(2)
	assert_bool(pictures.tiles[0].button_pressed).is_false()


func test_the_picked_picture_is_ringed_in_brass_the_others_not() -> void:
	yard.strip.go_to_pictures()
	await _painted()
	var pictures: Node = yard.strip.pictures
	pictures.tiles[1].pressed.emit()
	var ring := pictures.tiles[1].get_theme_stylebox("pressed") as StyleBoxFlat
	var plain := pictures.tiles[0].get_theme_stylebox("normal") as StyleBoxFlat
	assert_bool(pictures.tiles[1].button_pressed).is_true()
	assert_int(ring.border_width_left).is_equal(4)
	assert_str(ring.border_color.to_html()).is_equal(preload("res://scripts/ui/style.gd").ACCENT.to_html())
	assert_int(plain.border_width_left).is_less(ring.border_width_left)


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


func test_the_same_words_keep_the_set_new_words_paint_a_new_one() -> void:
	yard.strip.go_to_pictures()
	await _painted()
	var asked_before: int = _painter().asked.size()
	yard.find_child("PaintAgain", true, false).pressed.emit()
	await _painted()
	assert_int(_painter().asked.size()).is_equal(asked_before)
	yard.description.text = "A black cube covered in machinery"
	yard.find_child("PaintAgain", true, false).pressed.emit()
	await _painted()
	assert_int(_painter().asked.size()).is_equal(asked_before + yard.strip.pictures.PICTURES)
	assert_str(_painter().asked[-1]["prompt"]).contains("A black cube covered in machinery")


func test_painting_stopped_mid_asking_leaves_nothing_waiting_and_can_paint_again() -> void:
	FakeTime.scale = 1.0  # (the asking takes a while)
	yard.strip.go_to_pictures()
	assert_bool(yard.strip.pictures.busy()).is_true()
	Game.makers.stop()
	await _painted()
	assert_bool(yard.strip.pictures.busy()).is_false()
	assert_str(yard.strip.status.text).contains("stopped")
	FakeTime.scale = 0.0
	yard.strip.go_to_pictures()
	await _painted()
	assert_str(yard.strip.pictures.paths[3]).is_not_empty()


func test_painting_again_after_a_failure_paints_only_the_missing_one() -> void:
	yard.strip.go_to_pictures()
	await _painted()
	var pictures: Node = yard.strip.pictures
	pictures.pick(0)
	pictures.ask_change("more barnacles")
	await _painted()
	pictures.paths[2] = ""  # (as a failed picture leaves it)
	pictures._states[2] = "failed"
	var asked_before: int = _painter().asked.size()
	yard.find_child("PaintAgain", true, false).pressed.emit()
	await _painted()
	assert_int(_painter().asked.size()).is_equal(asked_before + 1)
	assert_int(int(_painter().asked[-1]["seed"])).is_equal(3)
	assert_array(pictures.changes[0]).is_equal(["more barnacles"])  # (kept)
	assert_str(pictures.paths[2]).is_not_empty()


func test_the_picture_looked_at_is_shown_large_while_choosing() -> void:
	yard.strip.go_to_pictures()
	await _painted()
	var pictures: Node = yard.strip.pictures
	assert_bool(yard.preview.visible).is_true()
	assert_bool(yard.ship.visible).is_false()
	pictures.tiles[2].mouse_entered.emit()
	assert_object(yard.preview.texture).is_not_null()
	var hovered: Image = yard.preview.texture.get_image()
	pictures.tiles[2].mouse_exited.emit()
	assert_bool(yard.preview.texture.get_image().get_data() == hovered.get_data()).is_false()  # (back to the picked one)
	yard.find_child("ToShape", true, false).pressed.emit()
	assert_bool(yard.preview.visible).is_true()  # (the picked picture stays on show while its shape's made: test_shape)
	assert_bool(yard.ship.visible).is_false()


func test_the_five_fake_pictures_are_plainly_different() -> void:
	var first := FakePainter.draw("a ship", 1, "")
	for seed_n in [2, 3, 4, 5]:
		assert_bool(FakePainter.draw("a ship", seed_n, "").get_data() == first.get_data()).is_false()


func _painter() -> FakePainter:
	return Game.makers.painter as FakePainter


## Waits until nothing's painting or waiting (at most 5 s).
func _painted() -> void:
	var since := Time.get_ticks_msec()
	await get_tree().process_frame
	while yard.strip.pictures.busy() and Time.get_ticks_msec() - since < 5000:
		await get_tree().process_frame
