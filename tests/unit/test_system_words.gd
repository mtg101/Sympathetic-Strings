# gdlint: disable=max-public-methods
extends GdUnitTestSuite
## A system in words (system_words.gd, system_writer.gd): the dice added for it (galaxy.gd's fill), the
## questions told the facts and the layers before, the answers read back with code keeping the facts
## (rule 3), and the writer writing every layer on the fake words model and saving as it goes.

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakeReadings = preload("res://scripts/ai/fake_readings.gd")
const FakePainter = preload("res://scripts/ai/fake_painter.gd")
const SystemWriter = preload("res://scripts/ai/system_writer.gd")
const PlanetLook = preload("res://scripts/space/planet_look.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")

const FOLDER := "user://test_system_words_saves/"


func before_test() -> void:
	FakeTime.scale = 0.0
	SaveStore.folder = FOLDER
	Game.current = {}


func after_test() -> void:
	Game.system_writer.stop()
	Game.makers.stop()
	FakeTime.scale = 1.0
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home
	Game.current = {}


func _system(game_seed: int, index := 0) -> Dictionary:
	return Galaxy.system(game_seed, index, "Home", Vector2.ZERO)


## Every answer as the fake words model gives it, put in, layer by layer.
func _written(sys: Dictionary) -> Dictionary:
	for layer in SystemWords.left(sys):
		var q := SystemWords.question(sys, layer)
		SystemWords.apply(sys, layer, FakeReadings.answer(str(q["schema"]["title"]), q["messages"]))
	return sys


func test_the_added_rolls_leave_the_older_ones_as_they_were() -> void:
	for game_seed in 30:
		var sys := _system(game_seed)
		var older := sys.duplicate(true)  # (as an older save has it: none of the added rolls)
		older.erase("mood")
		older.erase("extras")
		older.erase("sound")
		older.erase("trouble")
		for body in older["planets"]:
			body.erase("sound")
			body.erase("type")
			body.erase("life")
			body.erase("special")
		Galaxy.fill(older, game_seed)
		assert_str(JSON.stringify(older, "", true)).is_equal(JSON.stringify(sys, "", true))


func test_an_older_save_gets_the_added_rolls_when_its_read() -> void:
	var galaxy := Galaxy.make(7)
	var home: Dictionary = galaxy["systems"]["s0"]
	home.erase("mood")
	home.erase("extras")
	var game := SaveStore.upgrade({"version": 2, "galaxy": galaxy, "ship": {}})
	assert_str(str(game["galaxy"]["systems"]["s0"]["mood"])).is_not_empty()
	assert_bool(game["galaxy"]["systems"]["s0"].has("extras")).is_true()


func test_planets_kinds_and_life_come_from_codes_tables() -> void:
	var kinds := {}
	for game_seed in 60:
		var sys := _system(game_seed)
		assert_bool(Galaxy.MOODS.has(sys["mood"])).is_true()
		for body in sys["planets"]:
			var giant := float(body["radius"]) > 4.0
			assert_bool(str(body["type"]).contains("giant")).override_failure_message("%s, radius %s" % [body["type"], body["radius"]]).is_equal(giant)
			if not Galaxy.LIFE.has(body["type"]):
				assert_str(str(body["life"])).is_equal("none")
			kinds[body["type"]] = true
	assert_int(kinds.size()).is_greater(8)  # (the tables are all reached, not one kind every time)


func test_extras_keep_to_their_budget_and_sit_by_a_real_planet() -> void:
	var seen := 0
	for game_seed in 60:
		var sys := _system(game_seed)
		assert_int(sys["extras"].size()).is_between(0, 2)
		for extra in sys["extras"]:
			seen += 1
			var near := Galaxy.place(sys, str(extra["near"]))
			assert_str(str(near.get("kind", ""))).is_equal("planet")
			assert_float((Galaxy.position(extra) - near["position"]).length()).is_less(40.0)
			assert_bool(Galaxy.EXTRA_KINDS.map(func(k: Array) -> String: return k[0]).has(extra["type"])).is_true()
			assert_dict(Galaxy.place(sys, str(extra["id"]))).is_not_empty()  # (somewhere to fly to)
	assert_int(seen).is_greater(20)


func test_each_question_gives_the_facts_and_the_layers_before() -> void:
	var sys := _system(3)
	var star := SystemWords.question(sys, "star")
	assert_str(str(star["messages"][0]["content"])).contains(str(sys["mood"]))
	assert_str(str(star["messages"][1]["content"])).contains("Class %s" % sys["star"]["class"])
	assert_str(str(star["messages"][1]["content"])).contains("begins with '%s'" % sys["sound"])  # (code's dice, so names don't repeat)
	SystemWords.apply(sys, "star", {"name": "Tallow", "look": "A dull ember of a sun."})
	var planets := SystemWords.question(sys, "planets")
	var asked := str(planets["messages"][1]["content"])
	assert_str(asked).contains("The star, Tallow: A dull ember of a sun.")
	for body in sys["planets"]:
		assert_str(asked).contains("- %s: a " % body["id"])
		assert_str(asked).contains(str(body["type"]))
	var ids: Array = planets["schema"]["properties"]["planets"]["items"]["properties"]["id"]["enum"]
	assert_int(ids.size()).is_equal(sys["planets"].size())


func test_the_stars_name_names_the_system_and_its_numbered_planets() -> void:
	var sys := _system(3)
	SystemWords.apply(sys, "star", {"name": "  Tallow\n", "look": "Dim."})
	assert_str(str(sys["name"])).is_equal("Tallow")
	assert_str(str(sys["planets"][0]["name"])).is_equal("Tallow I")
	assert_str(SystemWords.look(sys, "star")).is_equal("Dim.")
	assert_array(SystemWords.left(sys)).not_contains(["star"])


func test_an_answer_adds_no_fact_code_didnt_roll() -> void:
	var sys := _system(3)
	var plain: Dictionary = sys["planets"].filter(func(b: Dictionary) -> bool: return not b["special"])[0]
	var said := [{"id": "p99", "name": "Nowhere", "look": "A planet that isn't there."}, {"id": plain["id"], "name": "Unasked", "look": "Grey."}]
	SystemWords.apply(sys, "planets", {"planets": said})
	assert_str(str(plain["name"])).is_not_equal("Unasked")  # (a name code didn't ask for, dropped)
	assert_str(SystemWords.look(sys, str(plain["id"]))).is_equal("Grey.")
	assert_bool(sys["words"].has("p99")).is_false()
	assert_int(Galaxy.places(sys).size()).is_equal(1 + sys["planets"].size() + sys["extras"].size() + sys["wormholes"].size())


func test_a_planet_with_a_name_of_its_own_keeps_it_and_long_words_are_cut() -> void:
	var sys := _system(3)
	var special: Dictionary = {}
	for game_seed in 40:
		sys = _system(game_seed)
		var found: Array = sys["planets"].filter(func(b: Dictionary) -> bool: return b["special"])
		if not found.is_empty():
			special = found[0]
			break
	SystemWords.apply(sys, "planets", {"planets": [{"id": special["id"], "name": "Veil", "look": "word ".repeat(200)}]})
	assert_str(str(special["name"])).is_equal("Veil")
	assert_int(SystemWords.look(sys, str(special["id"])).length()).is_less_equal(SystemWords.LOOK_LIMIT + 1)
	SystemWords.apply(sys, "star", {"name": "Tallow", "look": "Dim."})  # (a star named later leaves it)
	assert_str(str(special["name"])).is_equal("Veil")


func test_every_layer_written_reads_as_one_system() -> void:
	var sys := _written(_system(11))
	assert_bool(SystemWords.written(sys)).is_true()
	assert_str(str(sys["name"])).is_not_equal("Home")
	for p in Galaxy.places(sys):
		if p["kind"] != "wormhole":
			assert_str(SystemWords.look(sys, str(p["id"]))).override_failure_message("no look for %s" % p["id"]).is_not_empty()
	assert_str(SystemWords.look(sys, "sky")).is_not_empty()


## A seed whose home system has both a rocky world and a giant (and a ringed giant, if ringed).
func _mixed_seed(ringed := false) -> int:
	for game_seed in 200:
		var planets: Array = _system(game_seed)["planets"]
		var kinds := planets.map(func(b: Dictionary) -> String: return str(b["type"]))
		var wanted := "ringed" if ringed else "giant"
		if kinds.any(func(k: String) -> bool: return not k.contains("giant")) and kinds.any(func(k: String) -> bool: return k.contains(wanted)):
			return game_seed
	return -1


func test_the_maps_question_asks_rocky_worlds_surfaces_and_giants_colours_from_codes_list() -> void:
	var sys := _system(_mixed_seed())
	var q := SystemWords.question(sys, "maps")
	for body in sys["planets"]:
		assert_str(str(q["messages"][1]["content"])).contains("- %s (" % body["id"])
	var colours: Array = q["schema"]["properties"]["maps"]["items"]["properties"]["colours"]["items"]["enum"]
	assert_array(colours).contains(["cream", "rust", "cobalt"])
	var rocky: Dictionary = sys["planets"].filter(func(b: Dictionary) -> bool: return not SystemWords.giant(b))[0]
	var big: Dictionary = sys["planets"].filter(func(b: Dictionary) -> bool: return SystemWords.giant(b))[0]
	SystemWords.apply(sys, "maps", {"maps": [{"id": rocky["id"], "surface": "Rust plains.", "colours": []},
		{"id": big["id"], "surface": "", "colours": ["cream", "chartreuse", "rust", "navy"]}]})
	assert_str(SystemWords.map_prompt(sys, rocky)).contains("Rust plains.")
	assert_str(SystemWords.map_prompt(sys, rocky)).contains("alien %s" % rocky["type"])
	assert_str(SystemWords.map_prompt(sys, rocky)).contains("not Earth's")
	assert_str(SystemWords.map_prompt(sys, big)).is_empty()  # (a giant's never painted)
	assert_array(SystemWords.bands(sys, big)).is_equal([Color.html("efe3c4"), Color.html("a5502e"), Color.html("26355f")])  # (a colour not on the list, dropped)


func test_the_fake_painter_paints_a_wide_map_when_asked_for_one_not_cut_out() -> void:
	var image := FakePainter.map("Rust plains.", 768, 384)
	assert_int(image.get_width()).is_equal(768)
	assert_int(image.get_height()).is_equal(384)


func test_a_rocky_world_wears_its_map_and_a_giant_its_bands() -> void:
	var sys := _written(_system(_mixed_seed(true)))
	var rocky: Dictionary = sys["planets"].filter(func(b: Dictionary) -> bool: return not SystemWords.giant(b))[0]
	var ringed: Dictionary = sys["planets"].filter(func(b: Dictionary) -> bool: return str(b["type"]).contains("ringed"))[0]
	var grey := PlanetLook.material(sys, rocky)
	assert_object(grey.shader).is_equal(PlanetLook.PLANET)
	assert_bool(grey.get_shader_parameter("has_map")).is_false()
	var file := "user://test_system_words_map.png"
	var painted := Image.create(64, 32, false, Image.FORMAT_RGB8)
	painted.fill(Color.RED)
	painted.fill_rect(Rect2i(0, 0, 4, 32), Color.BLUE)
	painted.save_png(file)
	var dressed := PlanetLook.material(sys, rocky, file)
	assert_bool(dressed.get_shader_parameter("has_map")).is_true()
	var wrapped: Image = (dressed.get_shader_parameter("map") as ImageTexture).get_image()
	assert_float(wrapped.get_pixel(0, 5).r).is_greater(0.3)  # (its left edge blended with its right: no seam)
	assert_float(wrapped.get_pixel(63, 5).b).is_greater(0.3)
	var big := PlanetLook.material(sys, ringed)
	assert_object(big.shader).is_equal(PlanetLook.GIANT)
	assert_object(big.get_shader_parameter("pale")).is_equal(Color.html("efe3c4"))  # (the fake's first pick, cream)
	var ring := PlanetLook.rings(sys, ringed)
	assert_object(ring).is_not_null()
	ring.free()
	assert_object(PlanetLook.rings(sys, rocky)).is_null()
	DirAccess.remove_absolute(file)


func test_the_writer_writes_every_layer_and_saves_as_it_goes() -> void:
	var game := Game.new_game({"name": "Moth"}, 11)
	var sys := Game.system()
	var heard := []
	var listen := func(id: String, layer: String) -> void: heard.append([id, layer])
	Game.system_writer.worded.connect(listen)
	Game.system_writer.write(game, sys)
	assert_bool(Game.system_writer.busy()).is_true()
	await await_millis(10)
	for i in 200:
		if not Game.system_writer.busy():
			break
		await get_tree().process_frame
	Game.system_writer.worded.disconnect(listen)
	assert_bool(Game.system_writer.busy()).is_false()
	assert_int(heard.size()).is_equal(SystemWords.LAYERS.size() + sys["extras"].size() + 2)  # (the four, each extra, the trouble invented, then worded)
	var saved: Dictionary = SaveStore.load_game(str(game["id"]))["galaxy"]["systems"]["s0"]
	assert_bool(SystemWords.written(saved)).is_true()
	assert_str(str(saved["name"])).is_equal(str(sys["name"]))
	for body in sys["planets"]:  # (every rocky world's map painted and kept; no giant's)
		var kept := str(saved.get("maps", {}).get(str(body["id"]), ""))
		var why := "%s (%s): %s" % [body["id"], body["type"], kept]
		assert_bool(FileAccess.file_exists(kept)).override_failure_message(why).is_equal(not SystemWords.giant(body))
	assert_array(SystemWriter.unpainted(saved)).is_empty()
	for id in SystemWords.pictured(saved):  # (every place but a rocky world has its Here picture, kept)
		assert_bool(FileAccess.file_exists(str(saved.get("pictures", {}).get(id, "")))).override_failure_message(id).is_true()


func test_the_system_view_shows_the_names_as_they_come() -> void:
	Game.new_game({"name": "Moth"}, 11)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	assert_str(view.title.text).is_equal("Home")
	for i in 200:
		if not Game.system_writer.busy():
			break
		await get_tree().process_frame
	var sys: Dictionary = view.system
	assert_str(view.title.text).is_equal(str(sys["name"]))
	assert_str(view.labels["p1"].text).is_equal(str(sys["planets"][0]["name"]))
	for extra in sys["extras"]:
		assert_object(view.find_child(str(extra["id"]), false, false)).is_not_null()
	view.fly_to("p2")
	for i in 400:
		view._process(0.1)
	assert_str(view.toast.text).contains(view.first_sentence(SystemWords.look(sys, "p2")).get_slice(" (More", 0))  # (its first sentence; the rest on Here)
	await get_tree().process_frame
	assert_float(view.toast_box.get_global_rect().end.y).is_less_equal(view.get_viewport().get_visible_rect().size.y - 60.0)  # (clear of the buttons)
	view.say("Arrived at Ysel.")
	await get_tree().process_frame
	assert_float(view.toast_box.size.y).is_less(70.0)  # (a short one: one line, a small box)
	assert_float(view.toast_box.size.x).is_less(400.0)
	view.say("A slender white spire rises from the frozen waste, its glass lens glowing with a steady amber pulse that cuts the twilight. ".repeat(2))
	await get_tree().process_frame
	await get_tree().process_frame
	assert_float(view.toast_box.size.x).is_less_equal(view.TOAST_WIDTH + 30.0)  # (a long one wrapped, a few lines)
	assert_float(view.toast_box.size.y).is_less(200.0)
	var star: MeshInstance3D = view.find_child("Star", false, false)
	assert_object((star.material_override as ShaderMaterial).shader).is_equal(view.STAR)
	assert_object(view.find_child("StarGlow", false, false)).is_not_null()
	var planet: MeshInstance3D = view.find_child("p2", false, false)
	var dressed := planet.material_override as ShaderMaterial
	if not SystemWords.giant(sys["planets"][1]):
		assert_bool(dressed.get_shader_parameter("has_map")).is_true()  # (its painting put on as it came)


func test_the_place_view_says_what_a_place_is_and_shows_its_map_or_picture() -> void:
	Game.new_game({"name": "Moth"}, 11)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	for i in 200:
		if not Game.system_writer.busy():
			break
		await get_tree().process_frame
	var sys: Dictionary = view.system
	var rocky: Dictionary = sys["planets"].filter(func(b: Dictionary) -> bool: return not SystemWords.giant(b))[0]
	view.place_panel.show_place(sys, str(rocky["id"]))
	assert_str(view.place_panel.title.text).is_equal(str(rocky["name"]))
	assert_str(view.place_panel.kind.text).contains(str(rocky["type"]))
	assert_str(view.place_panel.words.text).is_equal(SystemWords.look(sys, str(rocky["id"])))
	assert_bool(view.place_panel.map.visible).is_true()
	view.place_panel.show_place(sys, "star")
	assert_str(view.place_panel.kind.text).contains("class %s star" % sys["star"]["class"])
	assert_bool(view.place_panel.map.visible).is_true()  # (its painted picture, square)
	assert_vector(view.place_panel.map.custom_minimum_size).is_equal(view.place_panel.PICTURE)
	assert_bool(view.place_panel.scanning.visible).is_false()
	assert_array(view.still_to_make()).is_empty()  # (all made: the status panel says nothing's left)
	assert_bool(view.making_line.visible).is_false()
	assert_str(view.music_note.text).is_equal("")
	sys["pictures"].erase("star")  # (not painted yet: the room it'll take kept, and said)
	sys["theme"]["files"] = {}
	view._show_strings()
	assert_str(view.making_line.text).is_equal("Still being made: its music, 1 picture.")
	assert_str(view.music_note.text).is_equal("being composed")
	view.place_panel.show_place(sys, "star")
	assert_bool(view.place_panel.map.visible).is_false()
	assert_bool(view.place_panel.scanning.visible).is_true()
	assert_vector(view.place_panel.scanning.custom_minimum_size).is_equal(view.place_panel.PICTURE)
	sys["maps"].erase(str(rocky["id"]))
	view.place_panel.show_place(sys, str(rocky["id"]))
	assert_bool(view.place_panel.scanning.visible).is_true()
	assert_vector(view.place_panel.scanning.custom_minimum_size).is_equal(view.place_panel.MAP)
	view._show_map(view.place_panel, true)
	assert_bool(view.place_panel.visible).is_true()
	assert_bool(view.hud[0].visible).is_false()


func test_each_extra_is_asked_on_its_own() -> void:
	var sys := {}
	for game_seed in 40:
		sys = _system(game_seed)
		if sys["extras"].size() == 2:
			break
	assert_int(sys["extras"].size()).is_equal(2)
	var layers := SystemWords.left(sys)
	assert_array(layers.slice(-4)).is_equal(["extra:x1", "extra:x2", "invent", "trouble"])
	var asked := str(SystemWords.question(sys, "extra:x2")["messages"][-1]["content"])
	assert_str(asked).contains("- x2:")
	assert_str(asked).not_contains("- x1:")
	_written(sys)
	for extra in sys["extras"]:
		assert_str(SystemWords.look(sys, str(extra["id"]))).is_not_empty()
		assert_str(str(extra["name"])).is_not_equal("%s %s" % [str(extra["type"]).capitalize(), str(extra["id"]).trim_prefix("x")])


func test_an_older_save_with_its_extras_worded_is_not_asked_again() -> void:
	var sys := _written(_system(3))
	sys["words"]["done"] = ["star", "sky", "theme", "planets", "maps", "extras", "trouble"]
	assert_array(SystemWords.left(sys)).is_empty()


func test_each_picture_is_framed_by_codes_kind_round_its_words() -> void:
	var sys := _system(3)
	assert_str(SystemWords.picture_prompt(sys, "star")).is_empty()  # (no words yet, no picture)
	assert_str(SystemWords.picture_prompt(sys, "w1")).contains("wormhole")  # (a wormhole's from code's facts alone)
	_written(sys)
	var star := SystemWords.picture_prompt(sys, "star")
	assert_str(star).contains(str(SystemWords.STAR_COLOURS[str(sys["star"]["class"])]))
	assert_str(star).contains(SystemWords.look(sys, "star"))
	for id in SystemWords.pictured(sys):
		assert_str(SystemWords.picture_prompt(sys, id)).contains("No text")
	for body in sys["planets"]:
		if SystemWords.giant(body):
			assert_str(SystemWords.picture_prompt(sys, str(body["id"]))).contains("with bands of " + str(sys["words"]["bands:" + str(body["id"])][0]))
		else:
			assert_array(SystemWords.pictured(sys)).not_contains([str(body["id"])])  # (a rocky world shows its map)
	for extra in sys["extras"]:
		assert_str(SystemWords.picture_prompt(sys, str(extra["id"]))).contains(str(extra["type"]))


func test_the_place_the_ships_at_is_painted_first() -> void:
	var sys := _written(_system(3))
	var last: String = SystemWords.pictured(sys)[-1]
	assert_str(str(SystemWriter.unpictured(sys, last)[0])).is_equal(last)
	assert_str(str(SystemWriter.unpictured(sys)[0])).is_equal("star")
