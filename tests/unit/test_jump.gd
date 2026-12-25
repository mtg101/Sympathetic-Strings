extends GdUnitTestSuite
## A wormhole jump (jump.gd, tunnel.gd, system_view.gd's jump): the next system made by code at the galaxy
## map's blank and linked both ways, the same one found on a second jump, the ship's lines kept (or plain ones),
## and a whole jump on the fake makers: the tunnel up, the new system's words written behind it, saved there.

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Jump = preload("res://scripts/galaxy/jump.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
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
