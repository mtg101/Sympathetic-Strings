extends GdUnitTestSuite
## The field for the player's own words: one paragraph, kept to its limit, shown as a line at rest and
## opened over the screen to edit the whole, closed by Enter or Esc with what was written kept.

const WordsField = preload("res://scripts/ui/words_field.gd")


func _field_in_a_layer(limit := 20) -> WordsField:
	var layer: CanvasLayer = auto_free(CanvasLayer.new())
	add_child(layer)
	var box := VBoxContainer.new()
	box.size = Vector2(400, 200)
	layer.add_child(box)
	var field := WordsField.new()
	field.max_length = limit
	box.add_child(field)
	return field


func test_words_are_one_paragraph_within_the_limit() -> void:
	assert_str(WordsField.tidy("Whale-song\npipes\r\n", 100)).is_equal("Whale-song pipes ")
	assert_str(WordsField.tidy("abcdefghij", 4)).is_equal("abcd")
	var field := _field_in_a_layer(10)
	field.text = "A very long keynote indeed"
	assert_str(field.text).is_equal("A very lon")


func test_it_opens_over_the_screen_and_closes_keeping_the_words() -> void:
	var field := _field_in_a_layer(60)
	await get_tree().process_frame
	field.open()
	assert_bool(field.is_open()).is_true()
	assert_object(field.editor.get_parent()).is_instanceof(CanvasLayer)  # (over the rows under it, not among them)
	assert_vector(field.editor.global_position).is_equal_approx(field.global_position, Vector2.ONE)
	var said := []
	field.text_changed.connect(func(now: String) -> void: said.append(now))
	field.editor.text = "Whale-song pipes that can sing a lost part back"
	field.editor.text_changed.emit()
	assert_str(field.text).is_equal("Whale-song pipes that can sing a lost part back")
	assert_array(said).is_equal(["Whale-song pipes that can sing a lost part back"])
	var enter := InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.pressed = true
	field.editor.gui_input.emit(enter)
	assert_bool(field.is_open()).is_false()
	assert_str(field.text).is_equal("Whale-song pipes that can sing a lost part back")


func test_a_click_outside_the_open_field_closes_it_keeping_the_words() -> void:
	var field := _field_in_a_layer(60)
	await get_tree().process_frame
	field.open()
	await get_tree().process_frame
	field.editor.text = "Patched copper"
	field.editor.text_changed.emit()
	var inside := InputEventMouseButton.new()
	inside.button_index = MOUSE_BUTTON_LEFT
	inside.pressed = true
	inside.position = field.editor.get_global_rect().get_center()
	field._input(inside)
	assert_bool(field.is_open()).is_true()  # (a click inside keeps editing)
	var outside := inside.duplicate() as InputEventMouseButton
	outside.position = field.editor.get_global_rect().end + Vector2(50, 50)
	field._input(outside)
	await get_tree().process_frame
	assert_bool(field.is_open()).is_false()
	assert_str(field.text).is_equal("Patched copper")


func test_a_tall_fields_words_start_at_its_top() -> void:
	var field := _field_in_a_layer(200)
	field.rest_lines = 4
	field.text = "An old whaling ship, refitted for the stars."
	await get_tree().process_frame
	await get_tree().process_frame
	var shown: Label = field.get_node("Shown")
	assert_int(shown.vertical_alignment).is_equal(VERTICAL_ALIGNMENT_TOP)
	assert_float(shown.position.y).is_less(10.0)  # (not centred in the box)
	assert_float(shown.size.y).is_greater(field.size.y * 0.8)


func test_the_count_warns_near_the_limit() -> void:
	var field := _field_in_a_layer(10)
	await get_tree().process_frame
	field.open()
	field.editor.text = "123456789"
	field.editor.text_changed.emit()
	var counter: Label = field.editor.find_child("Counter", false, false)
	assert_str(counter.text).is_equal("9 / 10")
	assert_object(counter.get_theme_color("font_color")).is_equal(field.Style.WARN)
	field.close()


func test_the_yards_fields_have_their_limits() -> void:
	var yard: Node = auto_free(load("res://scenes/yard.tscn").instantiate())
	add_child(yard)
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	await get_tree().process_frame
	assert_int(yard.name_field.max_length).is_equal(40)
	assert_int(yard.description.max_length).is_equal(600)
	assert_int(yard.description.rest_lines).is_equal(4)
	assert_int(yard.keynote.max_length).is_equal(120)
