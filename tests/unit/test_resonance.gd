extends GdUnitTestSuite
# gdlint: disable=max-line-length
## Resonances earned (resonance.gd, resonance_panel.gd): code's ingredients for a system's three offers, the
## words model told the ship's own words and wording only a gift and a cost, plain offers when it gives none,
## one picked a system put right and kept in the ship, six at most with one let go, and the judge told it.

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Resonance = preload("res://scripts/galaxy/resonance.gd")
const Situation = preload("res://scripts/galaxy/situation.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakeReadings = preload("res://scripts/ai/fake_readings.gd")
const ResonancePanel = preload("res://scripts/system/resonance_panel.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")

const FOLDER := "user://test_resonance_saves/"
const SHIP := {"name": "The Lantern Whale", "description": "An old whaling tender with singing pipes along its spine.",
	"sheet": {"keynote": {"what": "Whale-song pipes that can sing a lost part back", "cost": "they only know sad songs"}}}


func before_test() -> void:
	FakeTime.scale = 0.0
	SaveStore.folder = FOLDER
	Game.current = {}


func after_test() -> void:
	Game.system_writer.stop()
	Game.makers.stop()
	Game.theme_player.stop()
	FakeTime.scale = 1.0
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home
	Game.current = {}


func _system(game_seed: int) -> Dictionary:
	return Galaxy.system(game_seed, 1, "Next", Vector2.ZERO)


func _put_right(sys: Dictionary) -> Dictionary:
	for part in sys["trouble"]["parts"]:
		part["state"] = "back"
	return sys


func _written() -> void:
	for i in 400:
		if not Game.system_writer.busy():
			return
		await get_tree().process_frame


func test_code_rolls_three_pairs_from_the_system_nothing_twice() -> void:
	for game_seed in 40:
		var sys := _system(game_seed)
		var sets := Resonance.ingredients(sys, game_seed)
		assert_int(sets.size()).is_equal(Resonance.OFFERS)
		var seen := {}
		for made_of: Array in sets:
			assert_int(made_of.size()).is_equal(Resonance.EACH)
			for thing: String in made_of:
				assert_bool(seen.has(thing)).override_failure_message("seed %d: %s twice" % [game_seed, thing]).is_false()
				seen[thing] = true
		assert_str(JSON.stringify(sets)).is_equal(JSON.stringify(Resonance.ingredients(_system(game_seed), game_seed)))
	assert_str(JSON.stringify(Resonance.ingredients(_system(1), 1))).is_not_equal(JSON.stringify(Resonance.ingredients(_system(2), 2)))


func test_the_words_model_is_told_the_ships_own_words_and_each_pair() -> void:
	var sys := _system(5)
	var ship := SHIP.duplicate(true)
	ship["resonances"] = [{"what": "It hears ice crack a system away", "cost": "it flinches at every creak", "from": "Home"}]
	var sets := Resonance.ingredients(sys, 5)
	var q := Resonance.question(ship, sys, sets)
	var asked := str(q["messages"][-1]["content"])
	assert_str(asked).contains("An old whaling tender with singing pipes along its spine.")  # (rule 4: its own words, whole)
	assert_str(asked).contains("Whale-song pipes that can sing a lost part back, but they only know sad songs")
	assert_str(asked).contains("It already carries: It hears ice crack a system away")
	for made_of: Array in sets:
		for thing: String in made_of:
			assert_str(asked).contains(thing)
	assert_int(int(q["schema"]["properties"]["offers"]["maxItems"])).is_equal(Resonance.OFFERS)


func test_an_answer_is_read_in_order_and_what_it_leaves_out_is_codes_plain_one() -> void:
	var sets := Resonance.ingredients(_system(5), 5)
	var long := "It can taste a star's weather before it turns " + "and on ".repeat(40)
	var offers := Resonance.read({"offers": [{"what": " It hums in tune with ice. ", "cost": "it sulks in the heat."}, {"what": "", "cost": "x"}, {"what": long, "cost": ""}]}, sets)
	assert_int(offers.size()).is_equal(Resonance.OFFERS)
	assert_str(str(offers[0]["what"])).is_equal("It hums in tune with ice")
	assert_str(str(offers[0]["cost"])).is_equal("it sulks in the heat")
	assert_array(offers[0]["from"]).is_equal(sets[0])
	assert_str(str(offers[1]["what"])).is_equal(str(Resonance.plain(sets[1])["what"]))  # (left empty: code's)
	assert_int(str(offers[2]["what"]).length()).is_less_equal(Resonance.WHAT_LIMIT)
	assert_array(Resonance.read("nonsense", sets).map(func(o: Dictionary) -> String: return str(o["what"]))).is_equal(
		sets.map(func(made_of: Array) -> String: return str(Resonance.plain(made_of)["what"])))


func test_one_is_owed_only_once_the_systems_put_right_and_picked_once() -> void:
	var sys := _system(5)
	var ship := SHIP.duplicate(true)
	assert_bool(Resonance.owed(sys)).is_false()
	assert_bool(Resonance.pick(ship, sys, 5, 0)).is_false()  # (never at the asking: only when it's earned)
	_put_right(sys)
	assert_bool(Resonance.owed(sys)).is_true()
	assert_bool(Resonance.pick(ship, sys, 5, 7)).is_false()
	assert_bool(Resonance.pick(ship, sys, 5, 1)).is_true()
	var earned := ShipSheet.resonances(ship)
	assert_int(earned.size()).is_equal(1)
	assert_str(str(earned[0]["what"])).is_equal(str(Resonance.plain(Resonance.ingredients(sys, 5)[1])["what"]))  # (not worded: the plain one)
	assert_str(str(earned[0]["from"])).is_equal("Next")
	assert_int(int(sys["resonance"])).is_equal(1)
	assert_bool(Resonance.owed(sys)).is_false()
	assert_bool(Resonance.pick(ship, sys, 5, 2)).is_false()  # (once a system)
	assert_int(ShipSheet.resonances(ship).size()).is_equal(1)
	assert_str(str(ShipSheet.keynote(ship)["what"])).is_equal("Whale-song pipes that can sing a lost part back")  # (the keynote untouched)


func test_a_full_ship_must_let_one_go_or_leave_the_new_one() -> void:
	var ship := SHIP.duplicate(true)
	ship["resonances"] = range(ShipSheet.MAX_RESONANCES).map(func(i: int) -> Dictionary: return {"what": "Old %d" % i, "cost": "", "from": "s%d" % i})
	var sys := _put_right(_system(5))
	assert_bool(Resonance.full(ship)).is_true()
	assert_bool(Resonance.pick(ship, sys, 5, 0)).is_false()
	assert_int(ShipSheet.resonances(ship).size()).is_equal(ShipSheet.MAX_RESONANCES)
	assert_bool(Resonance.pick(ship, sys, 5, 0, 2)).is_true()
	var earned := ShipSheet.resonances(ship)
	assert_int(earned.size()).is_equal(ShipSheet.MAX_RESONANCES)
	assert_array(earned.map(func(r: Dictionary) -> String: return str(r["what"]))).not_contains(["Old 2"])
	var other := _put_right(_system(6))
	Resonance.leave(other)
	assert_bool(Resonance.owed(other)).is_false()
	assert_int(int(other["resonance"])).is_equal(-1)


func test_the_judge_is_told_a_resonance_once_its_earned() -> void:
	var sys := _put_right(_system(5))
	var ship := SHIP.duplicate(true)
	Resonance.pick(ship, sys, 5, 0)
	var earned: Dictionary = ShipSheet.resonances(ship)[0]
	assert_str(Situation.ship_words(ship)).contains("Resonance: An Echo: " + ShipSheet.double_edged(str(earned["what"]), str(earned["cost"])))


func test_the_writer_words_the_three_offers_with_the_systems_other_words() -> void:
	var game := Game.new_game(SHIP, 11)
	var sys := Game.system()
	Game.system_writer.write(game, sys)
	await _written()
	var saved: Dictionary = SaveStore.load_game(str(game["id"]))["galaxy"]["systems"]["s0"]
	assert_int(saved["offers"].size()).is_equal(Resonance.OFFERS)
	for offer: Dictionary in saved["offers"]:
		assert_str(str(offer["what"])).starts_with("A plain echo of")  # (the stand-in words model's)
		assert_int(offer["from"].size()).is_equal(Resonance.EACH)


func test_the_pick_opens_once_the_tellings_closed_and_the_one_picked_is_kept() -> void:
	var game := Game.new_game(SHIP, 11)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	await _written()
	assert_bool(view.resonance_button.visible).is_false()
	view.choose_resonance()
	assert_bool(view.resonance_panel.visible).is_false()  # (nothing owed yet)
	_put_right(view.system)
	view._show_map(view.situation_panel, true)
	view._on_part_changed(view.system["trouble"]["parts"][0])
	view.situation_panel.closed.emit()
	assert_bool(view.resonance_panel.visible).is_true()
	assert_int(view.resonance_panel.cards.size()).is_equal(Resonance.OFFERS)
	assert_str(view.resonance_panel.cards[1].find_child("Gift", true, false).text.to_lower()).is_equal(str(view.system["offers"][1]["what"]).to_lower())
	assert_str(view.resonance_panel.cards[1].find_child("Cost", true, false).text).is_equal(str(view.system["offers"][1]["cost"]))
	await get_tree().process_frame
	assert_float(view.resonance_panel.cards[1].position.x).is_greater(view.resonance_panel.cards[0].position.x + 200.0)  # (side by side)
	assert_float(view.resonance_panel.cards[1].position.y).is_equal(view.resonance_panel.cards[0].position.y)
	for card: Button in view.resonance_panel.cards:  # (and every word of each on its card)
		var foot: Label = card.find_child("From", true, false)
		assert_float(foot.global_position.y + foot.size.y).is_less_equal(card.global_position.y + card.size.y)
	view.resonance_panel.later.pressed.emit()  # (put off: still owed, its button there)
	assert_bool(view.resonance_button.visible).is_true()
	view.choose_resonance()
	view.resonance_panel.cards[1].pressed.emit()
	assert_bool(view.resonance_panel.visible).is_false()
	assert_bool(view.resonance_button.visible).is_false()
	assert_str(view.toast.text).contains("Now ringing in your ship")
	var saved: Dictionary = SaveStore.load_game(str(game["id"]))
	assert_str(str(saved["ship"]["resonances"][0]["what"])).is_equal(str(view.system["offers"][1]["what"]))
	assert_int(int(saved["galaxy"]["systems"]["s0"]["resonance"])).is_equal(1)
	view._show_map(view.ship_panel, true)  # (and it's on the Ship page)
	assert_bool(view.ship_panel.find_children("NoResonances", "", true, false).is_empty()).is_true()


func test_closing_the_telling_with_its_key_opens_the_pick_too() -> void:
	Game.new_game(SHIP, 11)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	await _written()
	_put_right(view.system)
	view._show_map(view.situation_panel, true)
	view._on_part_changed(view.system["trouble"]["parts"][0])
	view._show_map(null, false)  # (as Esc and T close it: not by its Back button)
	assert_bool(view.resonance_panel.visible).is_true()


func test_the_offers_shown_are_the_ones_taken_whatever_is_worded_after() -> void:
	var game := Game.new_game(SHIP, 11)
	var sys := _put_right(Game.system())
	sys.erase("offers")
	var panel: Control = auto_free(ResonancePanel.new())
	add_child(panel)
	panel.show_offers(game, sys)
	var shown := str(sys["offers"][0]["what"])
	assert_str(shown).starts_with("An echo of")  # (code's plain ones, kept as shown)
	Game.system_writer.write(game, sys)  # (the words model's turn up late: not swapped in under the page)
	await _written()
	assert_str(str(sys["offers"][0]["what"])).is_equal(shown)
	sys["resonance"] = -1
	sys.erase("offers")
	Game.system_writer.write(game, sys)  # (left behind with none worded: never asked for again)
	await _written()
	assert_bool(sys.has("offers")).is_false()


func test_a_full_ships_pick_asks_which_to_let_go() -> void:
	var ship := SHIP.duplicate(true)
	ship["resonances"] = range(ShipSheet.MAX_RESONANCES).map(func(i: int) -> Dictionary: return {"what": "Old %d" % i, "cost": "", "from": "s%d" % i})
	Game.new_game(ship, 11)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	_put_right(view.system)
	view.choose_resonance()
	view.resonance_panel.cards[0].pressed.emit()
	assert_bool(view.resonance_panel.visible).is_true()  # (not taken yet: which goes?)
	assert_int(view.resonance_panel.let_go.size()).is_equal(ShipSheet.MAX_RESONANCES)
	view.resonance_panel.let_go[3].pressed.emit()
	var earned := ShipSheet.resonances(Game.current["ship"])
	assert_int(earned.size()).is_equal(ShipSheet.MAX_RESONANCES)
	assert_array(earned.map(func(r: Dictionary) -> String: return str(r["what"]))).not_contains(["Old 3"])
	assert_bool(view.resonance_panel.visible).is_false()
