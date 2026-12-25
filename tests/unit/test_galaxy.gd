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
		assert_int(sys["wormholes"].size()).is_between(Galaxy.WORMHOLES.x, Galaxy.WORMHOLES.y)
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


func test_every_system_has_a_way_back_and_a_way_on() -> void:
	for game_seed in 40:
		assert_int(Galaxy.system(game_seed, 1, "Next", Vector2.ZERO)["wormholes"].size()).is_between(2, 3)


func test_an_older_system_with_one_wormhole_gets_a_second() -> void:
	var sys := Galaxy.system(3, 0, "Home", Vector2.ZERO)
	sys["wormholes"] = sys["wormholes"].slice(0, 1)
	Galaxy.fill(sys, 3)
	assert_int(sys["wormholes"].size()).is_equal(2)
	assert_str(str(sys["wormholes"][1]["to"])).is_equal("")
	assert_float(absf(angle_difference(float(sys["wormholes"][0]["angle"]), float(sys["wormholes"][1]["angle"])))).is_greater(2.0)
