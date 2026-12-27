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


## A found system with words that say code's labels, as the storyteller wrote them (llm-tuning.md, 26 Dec).
func _worded(game_seed: int) -> Dictionary:
	var sys: Dictionary = _found(game_seed)[1]
	sys["words"] = {"done": ["star", "sky", "planets"], "star": "Uncharted 1 burns low.", "sky": "Far from Uncharted 10, and from Uncharted 1's light.",
		"p1": "Uncharted 1 I hangs as a pale rock.", "p2": "Uncharted 1 II hangs as a pale rock, near Uncharted 1 I.", "x1": "A wreck drifting by Uncharted 1 II.",
		"trouble": "Something's wrong round Uncharted 1.", "wrong:p2": "On Uncharted 1 II a keeper sulks.", "goal:p2": "Coax the keeper of Uncharted 1 II",
		"title:p2": "The Keeper", "surface:p2": "Grey plains of Uncharted 1 II.", "bands:p3": ["cream", "sand", "rust"]}
	sys["offers"] = range(5).map(func(i: int) -> Dictionary:
		return {"name": "Lamp %d" % i, "what": "A lamp lit from Uncharted 1 II", "cost": "it dims near Uncharted 1", "from": ["Uncharted 1 II, an ice world", "its mood, eerie"]})
	sys["jump_lines"] = ["Goodbye, Uncharted 1."]
	var part: Dictionary = sys["trouble"]["parts"].filter(func(p: Dictionary) -> bool: return str(p["at"]) != "")[0]
	sys["trouble"]["invented"] = true  # (the storyteller's own kind and fault: a listed one is code's phrase, left alone)
	part["fault"] = "the keeper of Uncharted 1 II"
	part["ideas"] = [{"who": "c1", "idea": "Hail Uncharted 1 II's keeper.", "taken": false}]
	part["tries"] = [{"attempt": "I hail Uncharted 1 II", "fit": "fair", "why": "Hailing Uncharted 1 II is fair.", "outcome": "works", "cost": {},
		"told": "Uncharted 1 II answers.", "word": {"who": "c1", "says": "Uncharted 1 II heard us."}}]
	return sys


func test_naming_the_star_carries_the_name_into_the_systems_words() -> void:
	var sys := _worded(3)
	var part: Dictionary = sys["trouble"]["parts"].filter(func(p: Dictionary) -> bool: return str(p["at"]) != "")[0]
	Galaxy.name_place(sys, "star", "Tamsin")
	var words: Dictionary = sys["words"]
	assert_str(words["star"]).is_equal("Tamsin burns low.")
	assert_str(words["sky"]).is_equal("Far from Uncharted 10, and from Tamsin's light.")  # (whole names only; a possessive too)
	assert_str(words["p2"]).is_equal("Tamsin II hangs as a pale rock, near Tamsin I.")
	assert_str(words["x1"]).is_equal("A wreck drifting by Tamsin II.")
	assert_str(words["trouble"]).is_equal("Something's wrong round Tamsin.")
	assert_str(words["wrong:p2"]).is_equal("On Tamsin II a keeper sulks.")
	assert_str(words["goal:p2"]).is_equal("Coax the keeper of Tamsin II")
	assert_str(words["surface:p2"]).is_equal("Grey plains of Uncharted 1 II.")  # (the painter's: nothing's repainted)
	assert_array(words["bands:p3"]).is_equal(["cream", "sand", "rust"])
	assert_array(words["done"]).is_equal(["star", "sky", "planets"])
	assert_str(sys["offers"][0]["what"]).is_equal("A lamp lit from Tamsin II")
	assert_str(sys["offers"][4]["cost"]).is_equal("it dims near Tamsin")
	assert_array(sys["offers"][2]["from"]).is_equal(["Tamsin II, an ice world", "its mood, eerie"])
	assert_array(sys["jump_lines"]).is_equal(["Goodbye, Tamsin."])
	assert_str(part["fault"]).is_equal("the keeper of Tamsin II")
	assert_str(part["ideas"][0]["idea"]).is_equal("Hail Tamsin II's keeper.")
	var t: Dictionary = part["tries"][0]
	assert_str(t["told"]).is_equal("Tamsin II answers.")
	assert_str(t["why"]).is_equal("Hailing Tamsin II is fair.")
	assert_str(t["word"]["says"]).is_equal("Tamsin II heard us.")
	assert_str(t["attempt"]).is_equal("I hail Uncharted 1 II")  # (the captain's own words, as written)


func test_a_second_name_is_carried_from_the_name_it_then_had() -> void:
	var sys := _worded(3)
	Galaxy.name_place(sys, "star", "Tamsin")
	Galaxy.name_place(sys, "star", "Tamsin's Rest")
	assert_str(sys["words"]["star"]).is_equal("Tamsin's Rest burns low.")
	assert_str(sys["words"]["sky"]).is_equal("Far from Uncharted 10, and from Tamsin's Rest's light.")
	assert_str(sys["words"]["p2"]).is_equal("Tamsin's Rest II hangs as a pale rock, near Tamsin's Rest I.")  # (once each, never twice over)
	Galaxy.name_place(sys, "star", "Tamsin's Rest")  # (the same name again changes nothing)
	assert_str(sys["words"]["p2"]).is_equal("Tamsin's Rest II hangs as a pale rock, near Tamsin's Rest I.")


func test_a_planets_own_name_swaps_only_its_own_label() -> void:
	var sys := _worded(3)
	Galaxy.name_place(sys, "p2", "Marrow")
	assert_str(sys["words"]["p2"]).is_equal("Marrow hangs as a pale rock, near Uncharted 1 I.")
	assert_str(sys["words"]["star"]).is_equal("Uncharted 1 burns low.")
	assert_str(sys["words"]["wrong:p2"]).is_equal("On Marrow a keeper sulks.")
	Galaxy.name_place(sys, "star", "Marrow Deep")  # (a longer name holding another's letters: the planet's stays its own)
	assert_str(sys["words"]["p2"]).is_equal("Marrow hangs as a pale rock, near Marrow Deep I.")
	Galaxy.name_place(sys, "p2", "Marrow Deep Minor")
	Galaxy.name_place(sys, "star", "Bell")
	assert_str(sys["words"]["p2"]).is_equal("Marrow Deep Minor hangs as a pale rock, near Bell I.")
	assert_str(sys["words"]["star"]).is_equal("Bell burns low.")


func test_a_charted_system_a_kept_resonance_and_the_log_keep_their_words() -> void:
	var made := _found(3)
	var home: Dictionary = made[0]["systems"][Galaxy.HOME]
	home["words"] = {"done": ["star"], "star": "Home burns low."}
	assert_bool(Galaxy.name_place(home, "star", "Mine")).is_false()
	assert_str(home["words"]["star"]).is_equal("Home burns low.")
	var sys := _worded(3)
	for part in sys["trouble"]["parts"]:
		part["state"] = "back"
	var ship := {"name": "Moth"}
	var game := {"galaxy": made[0], "ship": ship}
	assert_bool(Resonance.pick(ship, sys, 3, 1)).is_true()
	var entry := CaptainsLog.enter(game, sys)
	var facts: Array = (entry["facts"] as Array).duplicate()
	Galaxy.name_place(sys, "star", "Tamsin")
	assert_str(sys["offers"][1]["what"]).is_equal("A lamp lit from Uncharted 1 II")  # (the one picked: the ship's words now)
	assert_str(sys["offers"][0]["what"]).is_equal("A lamp lit from Tamsin II")
	assert_str(ship["resonances"][0]["what"]).is_equal("A lamp lit from Uncharted 1 II")
	assert_str(ship["resonances"][0]["cost"]).is_equal("it dims near Uncharted 1")
	assert_str(entry["name"]).is_equal("Uncharted 1")  # (a record of the time)
	assert_array(entry["facts"]).is_equal(facts)


func test_only_whole_names_are_swapped() -> void:
	var swaps := [["Uncharted 1 II", "Tamsin II"], ["Uncharted 1", "Tamsin"]]
	assert_str(Galaxy.swap_names("Uncharted 10, Uncharted 12 and Uncharted 1.", swaps)).is_equal("Uncharted 10, Uncharted 12 and Tamsin.")
	assert_str(Galaxy.swap_names("Uncharted 1 III, Uncharted 1 II; Uncharted 1's; (Uncharted 1)", swaps)).is_equal("Tamsin III, Tamsin II; Tamsin's; (Tamsin)")
	assert_str(Galaxy.swap_names("ReUncharted 1 and uncharted 1", swaps)).is_equal("ReUncharted 1 and uncharted 1")  # (case as written)
	assert_str(Galaxy.swap_names("", swaps)).is_equal("")
