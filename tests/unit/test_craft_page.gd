extends GdUnitTestSuite
## The yard's two screens (yard.gd's craft and to_words; craft_page.gd; builder_strip.gd's resume and
## made_so_far): the words alone first, then crafting, where the words fold into the ship's page and a line
## for each stage fills in as it's done; back to the words and on again carries on where it was, painting
## again only if the words the pictures were painted from changed.

const FakeTime = preload("res://scripts/ai/fake_time.gd")
const CraftPage = preload("res://scripts/yard/craft_page.gd")
const YARD := preload("res://scenes/yard.tscn")

var yard: Node


func before_test() -> void:
	FakeTime.scale = 0.0
	yard = auto_free(YARD.instantiate())
	add_child(yard)
	await _until(func() -> bool: return not yard.writing)


func after_test() -> void:
	Game.ship_works.stop()
	Game.makers.stop()
	FakeTime.scale = 1.0


func _until(done: Callable) -> void:
	for i in 600:
		if done.call():
			return
		await get_tree().process_frame


func _row(called: String) -> Dictionary:
	return (yard.strip.made_so_far() as Array).filter(func(row: Dictionary) -> bool: return row["name"] == called)[0]


func test_the_words_come_first_then_the_crafting_with_the_ships_page() -> void:
	assert_str(yard.mode).is_equal("words")
	assert_bool(yard.strip.visible).is_false()  # (nothing but the words and the ship till Craft's pressed)
	assert_bool(yard.launch.visible).is_false()
	assert_bool(yard.craft_button.visible).is_true()
	var wide: float = yard.find_child("YardPanel", true, false).offset_right
	yard.craft_button.pressed.emit()
	assert_str(yard.mode).is_equal("crafting")
	assert_bool(yard.strip.visible).is_true()
	assert_str(yard.strip.stage).is_equal("pictures")  # (painting from the words at once)
	assert_bool(yard.find_child("WordsColumn", true, false).visible).is_false()
	assert_bool(yard.launch.visible).is_true()
	assert_bool(yard.find_child("AnotherShip", true, false).visible).is_false()
	assert_float(yard.find_child("YardPanel", true, false).offset_right).is_less(wide)  # (the page narrower: room for the ship and the stages)
	assert_str((yard.page.find_child("PageName", true, false) as Label).text).is_equal(yard.name_field.text)
	assert_str((yard.page.find_child("PageWords", true, false) as Label).text).contains(yard.description.text)  # (as written: rule 4)


func test_the_page_fills_in_as_each_stage_is_done() -> void:
	yard.craft()
	for row: Dictionary in yard.strip.made_so_far():
		assert_bool(row["done"]).override_failure_message("%s is done before anything's made" % row["name"]).is_false()
	assert_bool(_row("Pictures")["at"]).is_true()
	await _until(func() -> bool: return not yard.strip.pictures.busy())
	yard.strip.pictures.pick(1)
	assert_bool(_row("Pictures")["done"]).is_true()
	assert_str(str(_row("Pictures")["made"])).contains("Picture 2 of five")
	yard.strip.go_to_shape()
	assert_str(str(_row("Shape")["made"])).contains("Being made")
	await _until(func() -> bool: return yard.strip.model_path != "")
	assert_bool(_row("Shape")["done"]).is_true()
	yard.strip.go_to_look()
	assert_bool(_row("Look")["done"]).is_true()
	assert_bool(_row("Look")["at"]).is_true()
	yard.strip.go_to_moves()
	assert_bool(_row("Movement")["done"]).is_false()  # (its way of travelling isn't picked yet)
	await _until(func() -> bool: return not yard.strip.travelling.busy())
	yard.strip.travelling.pick(0)
	assert_bool(_row("Movement")["done"]).is_true()
	assert_str(str(_row("Movement")["made"])).contains("Between places")
	yard.call("_show_page")
	var said: Label = yard.page.find_child("Page_Movement", true, false).find_child("Made", true, false)
	assert_str(said.text).contains("Between places")
	var still: Label = yard.page.find_child("Page_Crew", true, false).find_child("Made", true, false)
	assert_str(still.text).is_equal(CraftPage.TO_DO)
	var from: Label = yard.page.find_child("Page_Crew", true, false).find_child("From", true, false)
	assert_str(from.text).contains(str(yard.ship_from_fields()["sheet"]["crew"]))  # (what it'll be made from, as written: Russell, 26 Dec)
	assert_object(yard.page.find_child("Page_Movement", true, false).find_child("From", true, false)).is_null()  # (made: the thing itself now)
	assert_object(yard.page.find_child("PagePicture", true, false)).is_not_null()  # (the picked picture on the page)


func test_back_to_the_words_and_on_again_carries_on_where_it_was() -> void:
	yard.craft()
	await _until(func() -> bool: return not yard.strip.pictures.busy())
	yard.strip.pictures.pick(0)
	yard.strip.go_to_shape()
	await _until(func() -> bool: return yard.strip.model_path != "")
	yard.strip.go_to_look()
	yard.find_child("ToWords", true, false).pressed.emit()
	assert_str(yard.mode).is_equal("words")
	assert_bool(yard.strip.visible).is_false()
	yard.fields["hum"].text = "A kettle coming to the boil"  # (not what the pictures were painted from)
	yard.craft()
	assert_str(yard.strip.stage).is_equal("look")  # (where it was)
	assert_int(yard.strip.pictures.chosen).is_equal(0)
	assert_bool(_row("Shape")["done"]).is_true()
	yard.to_words()
	yard.description.text = "A tin kettle with wings."
	yard.craft()
	assert_str(yard.strip.stage).is_equal("pictures")  # (the words the pictures were painted from changed: painted again)
	assert_int(yard.strip.pictures.chosen).is_equal(-1)
