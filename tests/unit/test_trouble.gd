extends GdUnitTestSuite
## A system's trouble (trouble.gd): code rolls what's wrong, which part's heard from arriving and which two places hold the others, keeps each
## part's state and tries, rolls each try's outcome by how well it fits and what a cost hits; never stuck.

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const FakeReadings = preload("res://scripts/ai/fake_readings.gd")


func test_every_system_has_a_trouble_one_part_heard_and_two_at_two_places() -> void:
	var heard := {}
	for game_seed in 40:
		var sys := Galaxy.system(game_seed, 0, "Home", Vector2.ZERO)
		var trouble: Dictionary = sys["trouble"]
		assert_array(Trouble.KINDS.map(func(k: Array) -> String: return k[0])).contains([trouble["kind"]])
		assert_array(trouble["parts"].map(func(p: Dictionary) -> String: return p["part"])).is_equal(Trouble.PARTS)
		var arriving: Array = trouble["parts"].filter(func(p: Dictionary) -> bool: return p["at"] == "")
		assert_int(arriving.size()).is_equal(1)  # (one part heard from arriving)
		assert_str(str(arriving[0]["state"])).is_equal("back")
		heard[arriving[0]["part"]] = true
		var at := Trouble.places(sys)
		assert_int(at.size()).is_equal(2)
		for id in at:
			assert_dict(Galaxy.place(sys, id)).is_not_empty()  # (a real place in the system)
			assert_bool(str(id).begins_with("w")).is_false()  # (never a wormhole)
			assert_bool(Trouble.open_at(sys, id)).is_true()
			assert_array(Trouble.FAULTS.map(func(f: Array) -> String: return f[0])).contains([Trouble.part_at(sys, id)["fault"]])  # (a thing at fault there)
		assert_str(str(at[0])).is_not_equal(str(at[1]))
		assert_int(Trouble.back(sys)).is_equal(1)
		assert_bool(Trouble.solved(sys)).is_false()
	assert_int(heard.size()).is_equal(3)  # (which part's heard is code's roll, not always the same)


func test_the_same_seed_rolls_the_same_trouble() -> void:
	var a := Galaxy.system(9, 0, "Home", Vector2.ZERO)
	var b := Galaxy.system(9, 0, "Home", Vector2.ZERO)
	assert_str(JSON.stringify(a["trouble"])).is_equal(JSON.stringify(b["trouble"]))


func test_a_good_fit_works_more_often_than_a_poor_one() -> void:
	var counts := {"good": 0, "poor": 0}
	for game_seed in 200:
		var sys := Galaxy.system(game_seed, 0, "Home", Vector2.ZERO)
		var part: Dictionary = sys["trouble"]["parts"][0]
		for fit in counts:
			if Trouble.outcome(game_seed, sys, part, fit) != "goes wrong":
				counts[fit] += 1
	assert_int(counts["good"]).is_greater(counts["poor"] + 40)


func test_a_part_comes_back_after_three_tries_that_help_or_sour_after_six() -> void:
	var sys := Galaxy.system(3, 0, "Home", Vector2.ZERO)
	var first := Trouble.part_at(sys, str(Trouble.places(sys)[0]))
	var paid := {"what": "power, drained low", "lasts": "until the next port"}
	assert_str(Trouble.keep(first, "sing to it", "good", "works at a cost", paid, "...")).is_equal("lost")  # (one line isn't enough)
	assert_str(Trouble.keep(first, "ram it", "poor", "goes wrong", {}, "...")).is_equal("lost")
	assert_str(Trouble.keep(first, "listen", "fair", "works", {}, "...")).is_equal("lost")
	assert_int(Trouble.steps(first)).is_equal(2)
	assert_str(Trouble.keep(first, "answer it", "good", "works", {}, "...")).is_equal("back")  # (the third that helps)
	assert_bool(Trouble.open_at(sys, str(first["at"]))).is_false()
	assert_array(Trouble.costs(sys)).contains(["power, drained low, until the next port"])
	assert_bool(Trouble.solved(sys)).is_false()
	var second := Trouble.part_at(sys, str(Trouble.places(sys)[1]))
	for i in Trouble.MOST_TRIES - 1:
		assert_str(Trouble.keep(second, "try %d" % i, "poor", "goes wrong", {}, "...")).is_equal("lost")
	assert_str(Trouble.keep(second, "last try", "poor", "goes wrong", {}, "...")).is_equal("sour")  # (never stuck)
	assert_int(Trouble.back(sys)).is_equal(3)
	assert_bool(Trouble.solved(sys)).is_true()


func test_a_cost_is_codes_from_its_tables() -> void:
	var sys := Galaxy.system(5, 0, "Home", Vector2.ZERO)
	var paid := Trouble.cost(5, sys, sys["trouble"]["parts"][0])
	assert_array(Trouble.COSTS.map(func(c: Array) -> String: return c[0])).contains([paid["what"]])
	assert_array(Trouble.LASTS.map(func(c: Array) -> String: return c[0])).contains([paid["lasts"]])


func test_the_trouble_is_worded_last_for_its_three_places() -> void:
	var sys := Galaxy.system(3, 0, "Home", Vector2.ZERO)
	assert_str(str(SystemWords.left(sys)[-1])).is_equal("trouble")
	for layer in SystemWords.left(sys):
		var q := SystemWords.question(sys, layer)
		if layer == "trouble":
			var asked := str(q["messages"][-1]["content"])
			assert_str(asked).contains(str(sys["trouble"]["kind"]))
			for id in Trouble.places(sys):
				assert_str(asked).contains("- %s (" % id)
		SystemWords.apply(sys, layer, FakeReadings.answer(str(q["schema"]["title"]), q["messages"]))
	assert_str(SystemWords.look(sys, "trouble")).is_not_empty()
	for id in Trouble.places(sys):
		assert_str(SystemWords.look(sys, "wrong:" + str(id))).is_not_empty()
	SystemWords.apply(sys, "trouble", {"trouble": "x", "places": [{"id": "w1", "wrong": "a wormhole's not a place with a part"}]})
	assert_str(SystemWords.look(sys, "wrong:w1")).is_empty()  # (a place code didn't give a part: dropped)


func test_a_trouble_worded_before_goals_is_worded_again_unless_its_been_tried() -> void:
	var sys := Galaxy.system(3, 0, "Home", Vector2.ZERO)
	for layer in SystemWords.left(sys):
		var q := SystemWords.question(sys, layer)
		SystemWords.apply(sys, layer, FakeReadings.answer(str(q["schema"]["title"]), q["messages"]))
	assert_array(SystemWords.left(sys)).is_empty()
	assert_str(str(SystemWords.question(sys, "trouble")["messages"][-1]["content"])).contains("at fault here: ")
	for id in Trouble.places(sys):
		assert_str(SystemWords.look(sys, "goal:" + id)).is_not_empty()
		sys["words"].erase("goal:" + id)  # (as an older save has it)
	assert_array(SystemWords.left(sys)).is_equal(["trouble"])
	Trouble.keep(Trouble.part_at(sys, str(Trouble.places(sys)[0])), "x", "fair", "works", {}, "...")
	assert_array(SystemWords.left(sys)).is_empty()  # (once tried, its words stay as they were told)
