extends GdUnitTestSuite
## The galaxy's dice: the same seed always makes the same galaxy, a different seed a different one,
## and every system keeps to its budgets (golden rule 1).

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")


func test_the_same_seed_makes_the_same_galaxy() -> void:
	assert_str(JSON.stringify(Galaxy.make(42))).is_equal(JSON.stringify(Galaxy.make(42)))


func test_a_different_seed_makes_a_different_galaxy() -> void:
	assert_str(JSON.stringify(Galaxy.make(42))).is_not_equal(JSON.stringify(Galaxy.make(43)))


func test_a_new_galaxy_is_only_the_home_system_known() -> void:
	var galaxy := Galaxy.make(3)
	assert_array(galaxy["known"]).is_equal(["s0"])
	assert_array(galaxy["systems"].keys()).is_equal(["s0"])
	assert_str(str(galaxy["systems"]["s0"]["name"])).is_equal("Home")
	assert_dict(Galaxy.start(galaxy)).is_equal({"system": "s0", "at": "p1"})


func test_every_system_keeps_to_its_budgets() -> void:
	for galaxy_seed in 200:
		var sys := Galaxy.system(galaxy_seed, 0, "Home", Vector2.ZERO)
		assert_int(sys["planets"].size()).is_between(Galaxy.PLANETS.x, Galaxy.PLANETS.y)
		assert_int(sys["wormholes"].size()).is_between(Galaxy.HOME_WAYS_ON.x, Galaxy.HOME_WAYS_ON.y)  # (home: always a way on)
		for hole in sys["wormholes"]:
			assert_str(str(hole["to"])).is_equal("")  # untaken: a blank on the map


func test_planets_orbit_outward_clear_of_the_star_and_the_wormholes_beyond_them() -> void:
	for galaxy_seed in 100:
		var sys := Galaxy.system(galaxy_seed, 0, "Home", Vector2.ZERO)
		var last := float(sys["star"]["radius"])
		for planet in sys["planets"]:
			assert_float(float(planet["orbit"])).is_greater(last)
			last = float(planet["orbit"])
		for hole in sys["wormholes"]:
			assert_float(float(hole["orbit"])).is_greater(last)


func test_the_rolls_cover_the_star_classes_and_binaries() -> void:
	var classes := {}
	var binaries := 0
	for galaxy_seed in 400:
		var sys := Galaxy.system(galaxy_seed, 0, "Home", Vector2.ZERO)
		classes[sys["star"]["class"]] = true
		if not sys["companion"].is_empty():
			binaries += 1
	assert_int(classes.size()).is_greater_equal(6)
	assert_int(binaries).is_between(40, 130)  # about one in five


func test_places_are_the_star_planets_extras_and_wormholes() -> void:
	var sys := Galaxy.system(5, 0, "Home", Vector2.ZERO)
	var places := Galaxy.places(sys)
	assert_int(places.size()).is_equal(1 + sys["planets"].size() + sys["extras"].size() + sys["wormholes"].size())
	assert_str(str(places[0]["kind"])).is_equal("star")
	assert_str(str(Galaxy.place(sys, "p1")["name"])).is_equal("Home I")
	assert_dict(Galaxy.place(sys, "nowhere")).is_empty()


func test_a_saved_and_reloaded_system_is_placed_the_same() -> void:
	var sys := Galaxy.system(9, 0, "Home", Vector2.ZERO)
	var back: Dictionary = JSON.parse_string(JSON.stringify(sys))  # (numbers come back as floats)
	var p := Galaxy.position(sys["planets"][0])
	assert_vector(Galaxy.position(back["planets"][0])).is_equal_approx(p, Vector3.ONE * 0.001)


func test_the_galaxy_band_lies_about_the_same_way_in_every_system() -> void:
	var galaxy := Galaxy.make(11)
	var band := Galaxy.band_for(galaxy, galaxy["systems"]["s0"])
	for i in 20:
		var other := Galaxy.system(11, i, "S", Vector2.ZERO)
		assert_float(Galaxy.band_for(galaxy, other).dot(band)).is_greater(0.95)


func test_every_star_class_is_explained_for_the_hover() -> void:
	for star in Galaxy.STARS:
		assert_str(str(Galaxy.CLASS_NOTES.get(star["class"], ""))).starts_with("Class %s:" % star["class"])
	var notes := Galaxy.star_notes({"star": {"class": "F"}, "companion": {"class": "M"}})
	assert_str(notes).contains("yellow-white").contains("Its companion: Class M").contains("O, B, A, F, G, K, M").contains("Sol, Earth's own star, is a G")


func test_a_system_jumped_into_has_its_way_back_and_none_to_two_ways_on() -> void:
	var sizes := {}
	for game_seed in 60:
		var holes: Array = Galaxy.system(game_seed, 1, "Next", Vector2.ZERO)["wormholes"]
		assert_int(holes.size()).is_between(1 + Galaxy.WAYS_ON.x, 1 + Galaxy.WAYS_ON.y)
		sizes[holes.size()] = true
	assert_int(sizes.size()).is_equal(3)  # (dead ends, one on, two on: all come up)


func test_a_system_put_right_finds_one_more_wormhole_once_clear_of_the_others() -> void:
	for game_seed in 40:
		var sys := Galaxy.system(game_seed, 1, "Next", Vector2.ZERO)
		var had: int = sys["wormholes"].size()
		assert_dict(Galaxy.find_way(sys, game_seed)).is_empty()  # (not put right: nothing to find)
		for part in sys["trouble"]["parts"]:
			part["state"] = "sour" if part["state"] == "lost" else part["state"]  # (sour counts: never stuck)
		var found := Galaxy.find_way(sys, game_seed)
		assert_int(sys["wormholes"].size()).is_equal(had + 1)
		assert_str(str(sys["found"])).is_equal(str(found["id"]))
		assert_str(str(found["to"])).is_equal("")
		assert_array(Galaxy.places(sys).map(func(p: Dictionary) -> String: return str(p["id"]))).contains([found["id"]])
		for hole in sys["wormholes"].slice(0, had):
			var apart := absf(angle_difference(float(hole["angle"]), float(found["angle"])))
			assert_float(apart).override_failure_message("seed %d: %.2f from %s" % [game_seed, apart, hole["id"]]).is_greater(0.5)
		assert_dict(Galaxy.find_way(sys, game_seed)).is_empty()  # (once only)
		assert_int(sys["wormholes"].size()).is_equal(had + 1)


func test_an_older_saves_system_already_put_right_gets_its_way_on_when_read() -> void:
	var sys := Galaxy.system(9, 1, "Next", Vector2.ZERO)
	for part in sys["trouble"]["parts"]:
		part["state"] = "back"
	var had: int = sys["wormholes"].size()
	Galaxy.fill(sys, 9)
	assert_int(sys["wormholes"].size()).is_equal(had + 1)
	assert_bool(bool(sys["wormholes"][-1]["found"])).is_true()


func test_an_older_system_with_one_wormhole_gets_a_second() -> void:
	var sys := Galaxy.system(3, 0, "Home", Vector2.ZERO)
	sys["wormholes"] = sys["wormholes"].slice(0, 1)
	sys.erase("rolls")  # (as it was saved before 25 Dec)
	Galaxy.fill(sys, 3)
	assert_int(sys["wormholes"].size()).is_equal(2)
	assert_str(str(sys["wormholes"][1]["to"])).is_equal("")
	assert_float(absf(angle_difference(float(sys["wormholes"][0]["angle"]), float(sys["wormholes"][1]["angle"])))).is_greater(2.0)


func test_a_dead_end_rolled_now_stays_one_till_its_put_right() -> void:
	for game_seed in 60:
		var sys := Galaxy.system(game_seed, 1, "Next", Vector2.ZERO)
		if sys["wormholes"].size() == 1:
			Galaxy.fill(sys, game_seed)
			assert_int(sys["wormholes"].size()).is_equal(1)
			return
	fail("no dead end in sixty systems")


func test_a_found_wormhole_is_called_a_resonance_wormhole_an_older_one_too() -> void:
	var sys := Galaxy.system(7, 1, "Next", Vector2.ZERO)
	for part in sys["trouble"]["parts"]:
		part["state"] = "back"
	var found := Galaxy.find_way(sys, 7)
	assert_str(str(found["name"])).is_equal("Resonance wormhole")
	assert_str(str(sys["wormholes"][0]["name"])).is_equal("Wormhole 1")  # (the ones that were there keep their numbers)
	found["name"] = "Wormhole 9"  # (as an older save has it)
	Galaxy.fill(sys, 7)
	assert_str(str(found["name"])).is_equal("Resonance wormhole")
