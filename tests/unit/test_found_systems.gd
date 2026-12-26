extends GdUnitTestSuite
# gdlint: disable=max-line-length
## Found systems are better (Russell, 26 Dec 2026): a system reached through a Resonance wormhole is uncharted
## (galaxy.gd's uncharted, nameable, name_place; jump.gd's through): the words model is asked for no names and
## any it gives are dropped, the captain's names are kept as written and the numbered planets follow the
## star's; it offers five resonances where another offers three (resonance.gd's count); the log says so.

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Jump = preload("res://scripts/galaxy/jump.gd")
const Resonance = preload("res://scripts/galaxy/resonance.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const CaptainsLog = preload("res://scripts/galaxy/captains_log.gd")
const PlacePanel = preload("res://scripts/system/place_panel.gd")
const ResonancePanel = preload("res://scripts/system/resonance_panel.gd")


## A galaxy whose home system is put right, and the system through its Resonance wormhole.
func _found(game_seed: int) -> Array:
	var galaxy := Galaxy.make(game_seed)
	var home: Dictionary = galaxy["systems"][Galaxy.HOME]
	for part in home["trouble"]["parts"]:
		part["state"] = "back"
	var hole := Galaxy.find_way(home, game_seed)
	var to := Jump.through(galaxy, home, str(hole["id"]))
	return [galaxy, galaxy["systems"][to]]


func test_a_system_through_a_resonance_wormhole_is_uncharted_and_another_is_not() -> void:
	var made := _found(3)
	var galaxy: Dictionary = made[0]
	var sys: Dictionary = made[1]
	assert_bool(sys["uncharted"]).is_true()
	assert_str(sys["name"]).is_equal("Uncharted 1")
	assert_str(sys["planets"][0]["name"]).is_equal("Uncharted 1 I")
	for body in sys["planets"]:
		assert_bool(body["special"]).is_false()  # (no name of its own from the words model)
	var home: Dictionary = galaxy["systems"][Galaxy.HOME]
	var plain: Dictionary = galaxy["systems"][Jump.through(galaxy, home, "w1")]
	assert_bool(plain.has("uncharted")).is_false()
	assert_bool(Galaxy.nameable(plain, "star")).is_false()
	assert_bool(Galaxy.name_place(plain, "star", "Mine")).is_false()
	assert_str(plain["name"]).is_not_equal("Mine")


func test_the_words_model_is_asked_for_no_names_and_any_it_gives_are_dropped() -> void:
	var sys: Dictionary = _found(3)[1]
	var star: Dictionary = SystemWords.question(sys, "star")
	assert_str(str(star["messages"][-1]["content"])).contains("give it no name")
	assert_bool((star["schema"]["properties"] as Dictionary).has("name")).is_false()
	SystemWords.apply(sys, "star", {"name": "Velora", "look": "A pale star."})
	assert_str(sys["name"]).is_equal("Uncharted 1")
	assert_str(SystemWords.look(sys, "star")).is_equal("A pale star.")
	var planets: Dictionary = SystemWords.question(sys, "planets")
	assert_str(str(planets["messages"][-1]["content"])).not_contains("; a name of its own, beginning")  # (no planet marked for a name)


func test_the_captains_names_are_kept_as_written_and_numbered_planets_follow_the_star() -> void:
	var sys: Dictionary = _found(3)[1]
	assert_bool(Galaxy.name_place(sys, "p1", "  Marrow  ")).is_true()
	assert_bool(Galaxy.name_place(sys, "star", "Old Bell")).is_true()
	assert_str(sys["name"]).is_equal("Old Bell")
	assert_str(sys["planets"][0]["name"]).is_equal("Marrow")  # (the captain's, not renumbered)
	assert_str(sys["planets"][1]["name"]).is_equal("Old Bell II")
	assert_bool(Galaxy.named(sys, "p1")).is_true()
	assert_bool(Galaxy.named(sys, "p2")).is_false()
	assert_bool(Galaxy.name_place(sys, "p2", "   ")).is_false()  # (an empty name changes nothing)
	assert_bool(Galaxy.name_place(sys, "w1", "Door")).is_false()  # (never a wormhole)
	assert_int(str(Galaxy.place(sys, "p1")["name"]).length()).is_less_equal(Galaxy.OWN_NAME_LIMIT)
	Galaxy.name_place(sys, "p2", "x".repeat(90))
	assert_int(str(sys["planets"][1]["name"]).length()).is_equal(Galaxy.OWN_NAME_LIMIT)
	SystemWords.apply(sys, "star", {"name": "Velora", "look": "A pale star."})
	SystemWords.apply(sys, "planets", {"planets": [{"id": "p1", "name": "Zed", "look": "Grey."}]})
	assert_str(sys["name"]).is_equal("Old Bell")
	assert_str(sys["planets"][0]["name"]).is_equal("Marrow")


func test_a_found_system_offers_five_resonances_and_another_three() -> void:
	var made := _found(3)
	var sys: Dictionary = made[1]
	assert_int(Resonance.count(sys)).is_equal(5)
	assert_int(Resonance.ingredients(sys, 3).size()).is_equal(5)
	assert_int(Resonance.offers(sys, 3).size()).is_equal(5)
	assert_int(Resonance.offers(made[0]["systems"][Galaxy.HOME], 3).size()).is_equal(3)
	for part in sys["trouble"]["parts"]:
		part["state"] = "back"
	var panel: ResonancePanel = auto_free(ResonancePanel.new())
	add_child(panel)
	panel.show_offers({"ship": {"name": "Moth"}, "galaxy": made[0]}, sys)
	assert_int(panel.cards.size()).is_equal(5)
	await get_tree().process_frame
	await get_tree().process_frame
	var last := panel.cards[4].get_global_rect()
	assert_float(last.end.x).is_less_equal(1600.0)  # (five across still fit the screen)
	assert_bool(Resonance.pick({"name": "Moth"}, sys, 3, 4)).is_true()  # (the fifth can be taken)


func test_the_here_page_names_a_place_only_where_it_can_be_named() -> void:
	var made := _found(3)
	var sys: Dictionary = made[1]
	var panel: PlacePanel = auto_free(PlacePanel.new())
	add_child(panel)
	panel.show_place(sys, "p1", made[0])
	assert_bool(panel.naming.visible).is_true()
	assert_str(panel.kind.text).contains("yours to name")
	var got := []
	panel.named.connect(func(id: String, written: String) -> void: got.append([id, written]))
	panel.name_box.text = "Marrow"
	panel.find_child("NameIt", true, false).pressed.emit()
	assert_array(got).is_equal([["p1", "Marrow"]])
	Galaxy.name_place(sys, "p1", "Marrow")
	panel.show_place(sys, "p1", made[0])
	assert_str(panel.title.text).is_equal("Marrow")
	assert_str(panel.kind.text).contains("You named it")
	panel.show_place(sys, "w1", made[0])
	assert_bool(panel.naming.visible).is_false()
	panel.show_place(made[0]["systems"][Galaxy.HOME], "star", made[0])
	assert_bool(panel.naming.visible).is_false()


func test_the_log_says_it_was_uncharted_and_each_name_once() -> void:
	var made := _found(3)
	var sys: Dictionary = made[1]
	var game := {"galaxy": made[0], "ship": {"name": "Moth"}}
	Galaxy.name_place(sys, "star", "Old Bell")
	var first := CaptainsLog.facts(game, sys)
	assert_str("\n".join(first["lines"])).contains("on no chart")
	assert_str("\n".join(first["lines"])).contains("The captain named its star, and the system: Old Bell.")
	assert_array(first["told"]["named"]).contains_exactly(["star"])
