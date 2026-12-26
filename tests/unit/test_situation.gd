extends GdUnitTestSuite
## Dealing with the trouble at a place (situation.gd, situation_panel.gd): the judge told the ship's own words,
## what's here and what's been tried; the teller held to code's outcome and cost, never the bookkeeping's words;
## a whole try on the fake makers, kept and saved; never stuck; the panel opens only where the trouble sent you.

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const Situation = preload("res://scripts/galaxy/situation.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const Style = preload("res://scripts/ui/style.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")

const FOLDER := "user://test_situation_saves/"
const SHIP := {"name": "The Lantern Whale", "description": "An old whaling tender with singing pipes along its spine.",
	"sheet": {"keynote": {"what": "Whale-song pipes that can sing a lost part back", "cost": "they only know sad songs"}}}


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


func test_the_judge_is_told_the_ships_words_the_place_and_whats_been_tried() -> void:
	var sys := Galaxy.system(3, 0, "Home", Vector2.ZERO)
	var id: String = Trouble.places(sys)[0]
	var q := Situation.judge(SHIP, sys, id, "Sing to it through the pipes")
	var asked := str(q["messages"][-1]["content"])
	assert_str(asked).contains(SHIP["description"])
	assert_str(asked).contains("Nothing tried here yet")
	assert_str(str(q["messages"][0]["content"])).contains("repeats something already tried")
	Trouble.keep(Trouble.part_at(sys, id), "Scan it", "fair", "goes wrong", {"what": "power, drained low", "lasts": "until the next port"}, "Nothing answers.")
	assert_str(str(Situation.judge(SHIP, sys, id, "Scan it")["messages"][-1]["content"])).contains("Tried: \"Scan it\"")


func test_the_teller_is_given_codes_outcome_and_cost_never_the_dice() -> void:
	var sys := Galaxy.system(3, 0, "Home", Vector2.ZERO)
	var id: String = Trouble.places(sys)[0]
	var paid := {"what": "the hull, scored and dented", "lasts": "until the next port"}
	var q := Situation.tell(SHIP, sys, id, "Ram it", "works at a cost", paid)
	var asked := str(q["messages"][-1]["content"])
	assert_str(asked).contains("the hull, scored and dented, until the next port")
	for word in ["dice", "step", "roll"]:
		assert_str(asked.to_lower()).not_contains(word)
	assert_str(str(q["messages"][0]["content"])).contains("never mention dice")
	assert_str(Situation.fit_of({"fit": "brilliant"})[0]).is_equal("fair")  # (a mark code doesn't know: fair)
	var helps := str(Situation.tell(SHIP, sys, id, "Ram it", "works", {}, false)["messages"][-1]["content"])
	assert_str(helps).contains("NOT put right yet")  # (a try that helps, short of the last: eased, not fixed)
	assert_str(str(Situation.tell(SHIP, sys, id, "Ram it", "works", {}, true)["messages"][-1]["content"])).contains("is put right")
	var back_to_it := str(Situation.tell(SHIP, sys, id, "Sing", "works", {}, false, ["good", "It uses the pipes."], 1)["messages"][-1]["content"])
	assert_str(back_to_it).contains("made real use of what this ship is")  # (told what to show of a good idea)
	assert_str(back_to_it).not_contains("It uses the pipes.")  # (never the judge's own words or its mark: it said them to the captain)
	assert_str(back_to_it).contains("nearly put right")  # (and how near it is, to turn back to what's still to do)
	assert_str(back_to_it).contains("what of the goal is still undone")


func test_a_whole_try_on_the_fake_makers_is_judged_rolled_told_and_kept() -> void:
	var game := Game.new_game(SHIP, 3)
	var sys: Dictionary = Game.system()
	var id: String = Trouble.places(sys)[0]
	game["where"]["at"] = id
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	assert_bool(view.deal_button.visible).is_true()
	for i in 400:  # (its words written first: the trouble's title among them)
		if not Game.system_writer.busy():
			break
		await get_tree().process_frame
	view.deal()
	assert_bool(view.situation_panel.visible).is_true()
	await get_tree().process_frame
	var lines: Array = view.situation_panel.ship_box.get_children().filter(func(c: Node) -> bool: return not c.is_queued_for_deletion())
	var shown: String = "\n".join(lines.map(func(c: Label) -> String: return c.text))
	assert_str(shown).contains("Whale-song pipes")  # (on the left: the ship's keynote and resonances, what a try can use)
	assert_str(shown).contains("RESONANCE")
	assert_object(view.situation_panel.dash.find_child("Pips", true, false)).is_not_null()  # (on the right: how it's going)
	var whole: Rect2 = view.situation_panel.find_child("Whole", true, false).get_global_rect()  # (the header and all three parts)
	assert_str(view.situation_panel.title.text).is_equal("The Quiet Place")  # (the trouble's own title, from the words model)
	assert_str(view.situation_panel.kicker.text).contains("HOLDS")
	assert_str(view.situation_panel.goal.text).contains("Wake what has gone quiet")  # (the goal here, always in view)
	assert_str(str(Situation.judge(SHIP, view.system, id, "x")["messages"][-1]["content"])).contains("The captain's goal here")
	assert_bool(get_viewport().get_visible_rect().encloses(whole)).override_failure_message("the panel is %s" % whole).is_true()
	assert_float(whole.size.x).is_less(1270.0)  # (fits the smaller window size too)
	var panel: Node = view.situation_panel
	var part := Trouble.part_at(view.system, id)
	for i in Trouble.MOST_TRIES:
		if str(part["state"]) != "lost":
			break
		panel.try_it("Try thing %d" % i)
		for f in 100:
			if not panel.busy():
				break
			await get_tree().process_frame
	assert_str(str(part["state"])).is_not_equal("lost")  # (back, or sour: never stuck)
	assert_str(str(part["tries"][-1]["told"])).is_not_empty()
	assert_str(str(part["tries"][-1]["why"])).is_not_empty()  # (the judge's why kept, shown with its mark)
	await get_tree().process_frame
	assert_object(panel.tries.find_child("Judged", true, false)).is_not_null()
	assert_object(panel.tries.find_child("Went", true, false)).is_not_null()  # (how it went, in its colour)
	assert_int(part["tries"].size()).is_greater(2)  # (never one line and done)
	var saved := Trouble.part_at(SaveStore.load_game(str(game["id"]))["galaxy"]["systems"][str(view.system["id"])], id)
	assert_int(saved["tries"].size()).is_equal(part["tries"].size())  # (saved as it came)
	assert_bool(panel.box.visible).is_false()  # (its part's back: nothing more to try here)


func test_the_panel_opens_only_where_the_trouble_sent_you() -> void:
	var game := Game.new_game(SHIP, 3)
	var sys: Dictionary = Game.system()
	var elsewhere := "star" if not Trouble.places(sys).has("star") else str(sys["wormholes"][0]["id"])
	game["where"]["at"] = elsewhere
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	assert_bool(view.deal_button.visible).is_false()
	view.deal()
	assert_bool(view.situation_panel.visible).is_false()


func test_the_strings_show_the_part_heard_and_light_as_parts_come_back() -> void:
	Game.new_game(SHIP, 3)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	var lit := func() -> int: return view.strings.values().filter(func(s: ColorRect) -> bool: return s.color == Style.ACCENT).size()
	assert_int(lit.call()).is_equal(1)  # (one part heard from arriving)
	for id in Trouble.places(view.system):  # (where to go, all the time: the status panel and the system map)
		assert_str(view.trouble_line.text).contains(str(Galaxy.place(view.system, id)["name"]))
	view._show_map(view.system_map, true)
	assert_str(view.system_map.trouble.text).contains(str(Galaxy.place(view.system, str(Trouble.places(view.system)[0]))["name"]))
	view._show_map(null, false)
	for i in Trouble.STEPS:
		Trouble.keep(Trouble.part_at(view.system, str(Trouble.places(view.system)[0])), "x %d" % i, "fair", "works", {}, "...")
	view._on_part_changed({})
	assert_int(lit.call()).is_equal(2)
	var second := Trouble.part_at(view.system, str(Trouble.places(view.system)[1]))
	for i in Trouble.MOST_TRIES:
		Trouble.keep(second, "y %d" % i, "poor", "goes wrong", {}, "...")
	view._on_part_changed({})
	assert_object(view.strings[second["part"]].color).is_equal(view.SOUR)  # (back, but sour: a string of its own colour)
	assert_str(view.toast.text).contains("put right")
	assert_str(view.trouble_line.text).contains("Put right")


func test_a_system_says_its_trouble_once_its_written_the_keys_the_first_time() -> void:
	var game := Game.new_game(SHIP, 3)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	for i in 400:
		if not Game.system_writer.busy():
			break
		await get_tree().process_frame
	assert_bool(bool(game.get("hinted", false))).is_true()
	assert_bool(bool(view.system.get("hinted", false))).is_true()
	assert_str(view.toast.text).contains("(T)")  # (the first time in a journey: the keys too)
	for id in Trouble.places(view.system):
		assert_str(view.toast.text).contains(str(Galaxy.place(view.system, id)["name"]))
	view._show_map(view.system_map, true)
	assert_bool(Trouble.open_at(view.system, str(Trouble.places(view.system)[0]))).is_true()  # (marked on the map as it's drawn)


func test_putting_the_system_right_opens_a_new_wormhole_in_space_and_says_so() -> void:
	var game := Game.new_game(SHIP, 3)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	var had: int = view.system["wormholes"].size()
	for part in view.system["trouble"]["parts"]:
		part["state"] = "back"
	view._on_part_changed(view.system["trouble"]["parts"][0])
	assert_int(view.system["wormholes"].size()).is_equal(had + 1)
	var found: Dictionary = view.system["wormholes"][-1]
	assert_object(view.get_node_or_null(str(found["id"]))).is_not_null()  # (there in space at once)
	assert_bool(view.labels.has(found["id"])).is_true()
	assert_str(view.toast.text).contains(str(found["name"]))
	var saved: Dictionary = SaveStore.load_game(str(game["id"]))["galaxy"]["systems"]["s0"]
	assert_str(str(saved["found"])).is_equal(str(found["id"]))
	view._on_part_changed(view.system["trouble"]["parts"][0])
	assert_int(view.system["wormholes"].size()).is_equal(had + 1)  # (once only)
	view.place_panel.show_place(view.system, str(found["id"]), game["galaxy"])
	assert_str(view.place_panel.kind.text).contains("rung open")  # (its Here page says how it was found)
	view.place_panel.show_place(view.system, str(view.system["wormholes"][0]["id"]), game["galaxy"])
	assert_str(view.place_panel.kind.text).not_contains("rung open")
	view._show_map(view.situation_panel, true)  # (put right under the Deal with it screen: said again once it's closed)
	view._said_under = "A new wormhole."
	view.toast.text = ""
	view.situation_panel.closed.emit()
	assert_bool(view.resonance_panel.visible).is_true()  # (its resonance picked first)
	view.resonance_panel.later.pressed.emit()
	assert_bool(view.resonance_panel.visible).is_false()
	assert_str(view.toast.text).is_equal("A new wormhole.")


func test_the_talk_stays_at_its_newest_words_as_it_grows() -> void:
	Game.new_game(SHIP, 3)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	var id := str(Trouble.places(view.system)[0])
	view.game["where"]["at"] = id
	view._show_map(view.situation_panel, true)
	var panel: Control = view.situation_panel
	for i in 5:
		Trouble.keep(Trouble.part_at(view.system, id), "Try number %d, said at some length so it wraps" % i, "fair", "goes wrong", {}, "It doesn't take. ".repeat(12))
		panel._refresh()
		for frame in 4:
			await get_tree().process_frame
		var bar: VScrollBar = panel._scroll.get_v_scroll_bar()
		assert_float(bar.value).is_equal_approx(bar.max_value - bar.page, 2.0)  # (at the end, each time)
	assert_float(panel._scroll.get_v_scroll_bar().max_value).is_greater(panel._scroll.size.y)  # (and there was more than a pageful)
