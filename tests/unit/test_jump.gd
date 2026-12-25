extends GdUnitTestSuite
## A wormhole jump (jump.gd, tunnel.gd, system_view.gd's jump): the next system made by code at the galaxy
## map's blank and linked both ways, the same one found on a second jump, the ship's lines kept (or plain ones),
## and a whole jump on the fake makers: the tunnel up, the new system's words written behind it, saved there.

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Jump = preload("res://scripts/galaxy/jump.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const Settings = preload("res://scripts/settings.gd")
const PlacePanel = preload("res://scripts/system/place_panel.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")

const FOLDER := "user://test_jump_saves/"


func before_test() -> void:
	FakeTime.scale = 0.0
	SaveStore.folder = FOLDER
	Game.current = {}


func after_test() -> void:
	Game.system_writer.stop()
	Game.makers.stop()
	Game.tunnel.finish()
	FakeTime.scale = 1.0
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home
	Game.current = {}


func test_a_new_wormhole_makes_the_next_system_where_its_blank_was_linked_both_ways() -> void:
	var galaxy := Galaxy.make(4)
	var home: Dictionary = galaxy["systems"]["s0"]
	var hole: Dictionary = home["wormholes"][0]
	var to := Jump.through(galaxy, home, str(hole["id"]))
	assert_str(to).is_equal("s1")
	assert_array(galaxy["known"]).contains(["s1"])
	assert_str(str(hole["to"])).is_equal("s1")
	var next: Dictionary = galaxy["systems"]["s1"]
	var back := Jump.way_back(next, "s0")
	assert_str(str(next["wormholes"].filter(func(h: Dictionary) -> bool: return h["id"] == back)[0]["to"])).is_equal("s0")
	var where := Vector2(float(next["at"][0]), float(next["at"][1]))
	var blank := Vector2(cos(float(hole["angle"])), sin(float(hole["angle"]))) * Jump.DISTANCE
	assert_vector(where).is_equal_approx(blank, Vector2.ONE * 0.01)
	assert_str(Jump.through(galaxy, home, str(hole["id"]))).is_equal("s1")  # (taken again: the same system, not a new one)
	assert_int(galaxy["systems"].size()).is_equal(2)


func test_the_same_seed_makes_the_same_next_system() -> void:
	var one := Galaxy.make(4)
	var two := Galaxy.make(4)
	Jump.through(one, one["systems"]["s0"], "w1")
	Jump.through(two, two["systems"]["s0"], "w1")
	assert_str(JSON.stringify(one["systems"]["s1"], "", true)).is_equal(JSON.stringify(two["systems"]["s1"], "", true))


func test_the_ships_lines_are_its_own_or_plain_ones() -> void:
	var sys := Galaxy.system(4, 0, "Home", Vector2.ZERO)
	assert_array(Jump.lines(sys)).is_equal(Jump.PLAIN_LINES)
	var q := Jump.question({"name": "Moth", "sheet": {"personality": "dry and gloomy"}}, sys)
	assert_str(str(q["messages"][0]["content"])).contains("dry and gloomy")
	Jump.keep_lines(sys, {"lines": ["  Here we go.\n", "", "Hold tight.", "And a third."]})
	assert_array(Jump.lines(sys)).is_equal(["Here we go.", "Hold tight."])


func test_a_jump_goes_through_the_tunnel_to_the_next_system_written_behind_it() -> void:
	var game := Game.new_game({"name": "Moth"}, 4)
	game["where"]["at"] = "w1"
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	assert_bool(view.jump_button.visible).is_true()
	view.jump()
	assert_bool(Game.tunnel.active).is_true()
	assert_float(Game.hum.strain).is_equal(1.0)
	await get_tree().process_frame
	assert_int(Game.tunnel.clock.get_line_count()).is_equal(1)  # (its time on one line, not a letter a line)
	assert_str(str(game["where"]["system"])).is_equal("s1")
	var saved := SaveStore.load_game(str(game["id"]))
	assert_str(str(saved["where"]["system"])).is_equal("s1")  # (saved at once: a quit mid-jump comes out there)
	assert_int(int(saved["jumps"])).is_equal(1)
	FakeTime.overrides = {}
	for i in 600:
		if SystemWords.written(game["galaxy"]["systems"]["s1"]):
			break
		await get_tree().process_frame
	var next: Dictionary = game["galaxy"]["systems"]["s1"]
	assert_bool(SystemWords.written(next)).is_true()
	assert_str(str(next["name"])).is_not_equal("Unknown")
	Game.tunnel.finish()
	assert_float(Game.hum.strain).is_equal(0.0)


func test_a_wormhole_says_where_it_goes_once_thats_known() -> void:
	var galaxy := Galaxy.make(4)
	var home: Dictionary = galaxy["systems"]["s0"]
	var hole: Dictionary = home["wormholes"][0]
	assert_str(Galaxy.shown_name(galaxy, home, hole)).is_equal(str(hole["name"]))  # (not taken: nothing known)
	assert_str(PlacePanel.what(home, hole)).contains("not yet seen")
	Jump.through(galaxy, home, str(hole["id"]))
	var next: Dictionary = galaxy["systems"]["s1"]
	next["name"] = "Velora"
	assert_str(Galaxy.shown_name(galaxy, home, hole)).is_equal("%s · to Velora" % hole["name"])
	assert_str(PlacePanel.what(home, hole, Galaxy.leads_to(galaxy, home, str(hole["id"])))).contains("to Velora")
	var back := Jump.way_back(next, "s0")
	assert_str(Galaxy.leads_to(galaxy, next, back)).is_equal(str(home["name"]))  # (the way back knows where it goes too)
	assert_str(Galaxy.leads_to(galaxy, home, "p1")).is_empty()


func test_the_labels_in_space_and_on_the_map_say_where_a_wormhole_goes() -> void:
	var game := Game.new_game({"name": "Moth"}, 4)
	var hole: Dictionary = game["galaxy"]["systems"]["s0"]["wormholes"][0]
	Jump.through(game["galaxy"], game["galaxy"]["systems"]["s0"], str(hole["id"]))
	game["galaxy"]["systems"]["s1"]["name"] = "Velora"
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	assert_str(view.labels[str(hole["id"])].text).ends_with("· to Velora")
	view._show_map(view.system_map, true)
	assert_str(Galaxy.shown_name(view.system_map.galaxy, view.system, hole)).ends_with("· to Velora")


func test_each_wormhole_has_its_own_tunnel_the_same_both_ways() -> void:
	var galaxy := Galaxy.make(4)
	var home: Dictionary = galaxy["systems"]["s0"]
	var looks := []
	for hole in home["wormholes"]:
		var next: Dictionary = galaxy["systems"][Jump.through(galaxy, home, str(hole["id"]))]
		var look := Jump.tunnel_look(galaxy, home, next)
		assert_str(str(Jump.tunnel_look(galaxy, next, home)["speed"])).is_equal(str(look["speed"]))  # (the same tunnel coming back)
		looks.append(look)
	assert_int(looks.size()).is_greater(1)
	assert_float(absf((looks[0]["colour"] as Color).h - (looks[1]["colour"] as Color).h)).is_greater(0.02)  # (their colours differ, not only their speed)
	assert_str(str(looks[0]["speed"])).is_not_equal(str(looks[1]["speed"]))
	var hues := []
	for game_seed in 20:  # (across many tunnels, colours all round the wheel, not all blue)
		var g := Galaxy.make(game_seed)
		var s0: Dictionary = g["systems"]["s0"]
		hues.append(int((Jump.tunnel_look(g, s0, g["systems"][Jump.through(g, s0, "w1")])["colour"] as Color).h * 6.0))
	assert_int(hues.filter(func(h: int) -> bool: return h == hues[0]).size()).is_less(15)


func test_wormholes_bend_shift_colour_and_differ_in_their_effects() -> void:
	var had := {"sparks": 0, "coils": 0, "sides": 0}
	var kinds := {}
	for game_seed in 40:
		var g := Galaxy.make(game_seed)
		var s0: Dictionary = g["systems"]["s0"]
		var next: Dictionary = g["systems"][Jump.through(g, s0, "w1")]
		var look := Jump.tunnel_look(g, s0, next)
		var back := Jump.tunnel_look(g, next, s0)
		for part in look:  # (the same coming back, but for the star's touch on its two colours, which swap ends)
			if part not in ["colour", "throat"]:
				assert_str(str(back[part])).is_equal(str(look[part]))
		assert_float(float(look["bend"])).is_greater(0.0)  # (every wormhole bends and shifts colour)
		assert_float(float(look["shift"])).is_greater(0.0)
		assert_float(absf((look["shift_colour"] as Color).h - (look["colour"] as Color).h)).is_greater(0.05)
		assert_float(float(look["coils"])).is_equal(roundf(float(look["coils"])))  # (whole coils and sides: no seam)
		assert_bool(float(look["sides"]) == 0.0 or float(look["sides"]) >= 3.0).is_true()
		for effect in had:
			had[effect] += int(float(look[effect]) != 0.0)
		kinds["%s%s%s%s" % [look["rings"] != 0.0, look["sparks"] != 0.0, look["coils"] != 0.0, look["sides"] != 0.0]] = true
	for effect in had:  # (each effect on some wormholes and not on others)
		assert_int(int(had[effect])).is_between(4, 36)
	assert_int(kinds.size()).is_greater(5)  # (many different mixes of effects, of the sixteen there are)


func test_the_view_turns_and_rolls_in_the_tunnel_and_starts_level() -> void:
	Game.tunnel.start([], {"bend": 0.1, "twist": 0.5})
	assert_float(float(Game.tunnel.screen.material.get_shader_parameter("bend"))).is_equal(0.1)
	Game.tunnel.turn_view(Vector2(0.2, -0.1))
	Game.tunnel.roll_view(0.5)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_vector(Game.tunnel.screen.material.get_shader_parameter("look")).is_equal(Vector2(0.2, -0.1))
	assert_float(float(Game.tunnel.screen.material.get_shader_parameter("roll"))).is_equal(0.5)
	Game.tunnel.turn_view(Vector2(5.0, 0.0))  # (never turned right round: no further than its most)
	assert_float(Game.tunnel.look.length()).is_equal_approx(Game.tunnel.LOOK_MOST, 0.001)
	assert_int(Game.tunnel.hint.get_line_count()).is_equal(1)
	Game.tunnel.start([])  # (the next jump starts straight ahead and level)
	assert_vector(Game.tunnel.look).is_equal(Vector2.ZERO)
	assert_float(Game.tunnel.roll).is_equal(0.0)


func test_a_calmer_wormhole_doesnt_bend_and_twists_less() -> void:
	Settings.change("view", "calm_wormhole", true)
	Game.tunnel.start([], {"bend": 0.1, "twist": 0.5})
	Settings.change("view", "calm_wormhole", false)
	assert_float(float(Game.tunnel.screen.material.get_shader_parameter("bend"))).is_equal(0.0)
	assert_float(float(Game.tunnel.screen.material.get_shader_parameter("twist_rate"))).is_equal_approx(0.2, 0.001)
