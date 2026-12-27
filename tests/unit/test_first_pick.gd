extends GdUnitTestSuite
## The storyteller chooses first, then the player tweaks (first_pick.gd; Russell, 26 Dec 2026): as a stage of
## the yard opens the words model picks on code's lists from the ship's words, the controls greyed out till it
## has; then they're the player's, and what the player's picked is never chosen over.

const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakeWords = preload("res://scripts/ai/fake_words.gd")
const ShipMoves = preload("res://scripts/ship/ship_moves.gd")
const FirstPick = preload("res://scripts/yard/first_pick.gd")
const YARD := preload("res://scenes/yard.tscn")

var yard: Node


func before_test() -> void:
	FakeTime.scale = 0.0
	FakeTime.overrides = {}
	FakeWords.answers = {}
	FakeWords.scripted = []
	Game.current = {}
	yard = auto_free(YARD.instantiate())
	add_child(yard)
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame


func after_test() -> void:
	FakeTime.scale = 1.0
	FakeWords.answers = {}
	Game.makers.stop()
	Game.current = {}


func test_the_engines_are_chosen_from_the_ships_words_greyed_out_meanwhile_then_the_players() -> void:
	var asked := []
	FakeWords.answers["ship engines"] = func(messages: Array, _s: Dictionary) -> Variant:
		asked.append(str(messages[1]["content"]))
		return {"colour": "amber", "style": "rings"}
	var moving: Node = yard.strip.moving
	yard.strip.go_to_engines()
	assert_bool(moving.busy()).is_true()
	assert_bool((moving.engine_buttons["red"] as Button).disabled).is_true()  # (greyed out till it's chosen)
	assert_bool((moving.style_buttons["twin"] as Button).disabled).is_true()
	assert_bool(moving.own_colour.disabled).is_true()
	await _until(func() -> bool: return not moving.busy())
	assert_str(asked[0]).contains(yard.description.text.strip_edges())  # (asked of the captain's own words)
	assert_dict(ShipMoves.read(moving.moves)).contains_key_value("engines", "amber").contains_key_value("style", "rings")
	assert_bool((moving.engine_buttons["red"] as Button).disabled).is_false()
	assert_bool((moving.engine_buttons["amber"] as Button).button_pressed).is_true()
	assert_str(moving.engines_pick_note.text).contains("chosen from your ship's words")
	yard.strip.go_to_look()  # (the look asks for the engines too, and the bob: the same words, not asked again)
	yard.strip.go_to_engines()
	await _until(func() -> bool: return not moving.busy())
	assert_int(asked.size()).is_equal(1)
	moving.engine_buttons["red"].pressed.emit()  # (the player's own: never chosen over, even with new words)
	yard.description.text = "A different ship altogether."
	yard.strip.go_to_engines()
	assert_bool(moving.busy()).is_false()
	assert_int(asked.size()).is_equal(1)
	assert_str(ShipMoves.read(moving.moves)["engines"]).is_equal("red")
	assert_str(moving.engines_pick_note.text).is_empty()


## The engines are chosen from How it travels too (the second tuning round, 27 Dec 2026): the ask holds the
## line as written, and a changed line asks again; the bob, which isn't given it, is not asked again.
func test_a_changed_how_it_travels_asks_for_the_engines_again_and_not_the_bob() -> void:
	var asked := []
	var bobs := []
	FakeWords.answers["ship engines"] = func(messages: Array, _s: Dictionary) -> Variant:
		asked.append(str(messages[1]["content"]))
		return {"colour": "amber", "style": "rings"}
	FakeWords.answers["ship bob"] = func(messages: Array, _s: Dictionary) -> Variant:
		bobs.append(str(messages[1]["content"]))
		return {"hover": 5, "quickness": 5, "lean": 5, "sway": 5}
	var moving: Node = yard.strip.moving
	yard.fields["travel"].text = "Darts about, a green line behind it"
	yard.strip.go_to_look()  # (the look asks for the engines and the bob early)
	await _until(func() -> bool: return not moving.busy() and asked.size() == 1 and bobs.size() == 1)
	assert_str(asked[0]).contains("How it travels, in the captain's words: Darts about, a green line behind it")
	assert_str(bobs[0]).not_contains("Darts about")
	yard.strip.go_to_engines()
	await _until(func() -> bool: return not moving.busy())
	assert_int(asked.size()).is_equal(1)  # (the same words: not asked again)
	yard.fields["travel"].text = "Swims, leaving gold bubbles"
	yard.strip.go_to_engines()
	await _until(func() -> bool: return not moving.busy() and asked.size() == 2)
	assert_int(asked.size()).is_equal(2)
	assert_str(asked[1]).contains("Swims, leaving gold bubbles")
	yard.strip.go_to_moves()
	await _until(func() -> bool: return not moving.busy())
	assert_int(bobs.size()).is_equal(1)


func test_a_pick_made_while_its_asked_is_kept_and_an_answer_off_the_lists_changes_nothing() -> void:
	FakeTime.scale = 1.0
	FakeTime.overrides = {"words": 0.05, "words_load": 0.0}
	FakeWords.answers["ship engines"] = func(_m: Array, _s: Dictionary) -> Variant: return {"colour": "amber", "style": "rings"}
	var moving: Node = yard.strip.moving
	yard.strip.go_to_engines()
	moving.style_buttons["beam"].pressed.emit()  # (as a test can, though it's greyed out)
	await _until(func() -> bool: return not moving.busy())
	assert_dict(ShipMoves.read(moving.moves)).contains_key_value("engines", "blue").contains_key_value("style", "beam")
	assert_dict(ShipMoves.engines_read({"colour": "tartan", "style": "rings"})).is_empty()
	assert_dict(ShipMoves.engines_read({"colour": "amber"})).is_empty()
	assert_dict(ShipMoves.engines_read("amber")).is_empty()


func test_no_description_nothing_is_asked_and_the_controls_are_free() -> void:
	yard.description.text = ""
	var moving: Node = yard.strip.moving
	yard.strip.go_to_engines()
	assert_bool(moving.busy()).is_false()
	assert_bool((moving.engine_buttons["red"] as Button).disabled).is_false()


func _until(done: Callable) -> void:
	var since := Time.get_ticks_msec()
	await get_tree().process_frame
	while not done.call() and Time.get_ticks_msec() - since < 5000:
		await get_tree().process_frame


func test_the_look_and_its_lights_are_chosen_from_the_ships_words_then_the_players() -> void:
	FakeWords.answers["ship look"] = func(_m: Array, _s: Dictionary) -> Variant:
		return {"shine": 1, "metal": 0, "brightness": 5, "colour": 5, "tint": 5, "wear": 7, "glow": 4, "wear_kind": "moss", "glow_colour": "gold",
			"running": false, "beacon": true, "search": false}
	var looks: Node = yard.strip.looks
	var moving: Node = yard.strip.moving
	yard.strip.go_to_look()
	assert_bool(looks.busy()).is_true()
	assert_bool((looks.sliders["shine"] as HSlider).editable).is_false()  # (greyed out till it's chosen, the lights with it)
	assert_bool((looks.kind_buttons["rust"] as Button).disabled).is_true()
	assert_bool((moving.light_buttons["running"] as Button).disabled).is_true()
	await _until(func() -> bool: return not looks.busy())
	assert_str(looks.look).is_equal("sliders:0.1:0.0:0.5:0.5:0.5:0.7:0.4,moss,%s" % (ShipMoves.ENGINES["gold"]["colour"] as Color).to_html(false))
	assert_float((looks.sliders["wear"] as HSlider).value).is_equal_approx(0.7, 0.001)
	assert_bool((looks.kind_buttons["moss"] as Button).button_pressed).is_true()
	assert_bool((looks.sliders["shine"] as HSlider).editable).is_true()
	assert_str(ShipMoves.read(moving.moves)["lights"]).is_equal("beacon")
	assert_bool((moving.light_buttons["beacon"] as Button).button_pressed).is_true()
	assert_bool((moving.light_buttons["running"] as Button).disabled).is_false()
	assert_str(looks.note.text).contains("Chosen from your ship's words")
	await _until(func() -> bool: return not moving.busy())
	# (the engines and the bob asked with the look, before the hums take the card: Russell, 26 Dec)
	assert_bool(moving.engines_first.set_of != "-" and moving.bob_first.set_of != "-").is_true()
	moving.light_buttons["search"].pressed.emit()  # (the player's own: a searchlight too, brighter)
	moving.light_sliders["bright"].value = 0.9
	assert_str(ShipMoves.read(moving.moves)["lights"]).is_equal("lamps:-:+:+:0.9:0.5")
	looks.sliders["wear"].value = 0.2
	assert_str(looks.look).starts_with("sliders:0.1:0.0:0.5:0.5:0.5:0.2:0.4,moss")
	assert_str(looks.note.text).starts_with("Its look:")


func test_the_controls_are_held_as_long_as_its_asked_and_a_failed_ask_claims_nothing() -> void:
	var first := FirstPick.new()
	first.asking = true
	assert_bool(first.holding()).is_true()  # (greyed out for as long as it's asked: Russell, 26 Dec)
	first.asking = false
	assert_bool(first.holding()).is_false()
	await _until(func() -> bool: return not yard.writing)  # (the yard's own opening ship's written first)
	FakeWords.scripted = ["not json at all"]
	var moving: Node = yard.strip.moving
	yard.strip.go_to_engines()
	await _until(func() -> bool: return not moving.busy())
	assert_bool(moving.engines_first.chosen()).is_false()  # (no answer of use: nothing's said to be chosen)
	assert_str(moving.engines_pick_note.text).is_empty()
	assert_bool((moving.engine_buttons["red"] as Button).disabled).is_false()
