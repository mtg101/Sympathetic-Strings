extends GdUnitTestSuite
# gdlint: disable=max-line-length
## The captain's log (captains_log.gd, log_panel.gd): code's facts of a stay (what was tried and how it went,
## what it cost, the parts back, the way on, the resonance), only what's new since the system's last entry;
## the words model told the ship's own words and those facts; an answer cut to its limit; the budgets; an
## entry made at the jump, saved, and worded behind the next system's words; the Log page.

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const CaptainsLog = preload("res://scripts/galaxy/captains_log.gd")
const LogPanel = preload("res://scripts/system/log_panel.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakeReadings = preload("res://scripts/ai/fake_readings.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")

const FOLDER := "user://test_log_saves/"
const SHIP := {"name": "The Lantern Whale", "description": "An old whaling tender with singing pipes along its spine.",
	"sheet": {"personality": "dry and fond", "keynote": {"what": "Whale-song pipes that can sing a lost part back", "cost": "they only know sad songs"}}}


func before_test() -> void:
	FakeTime.scale = 0.0
	SaveStore.folder = FOLDER
	Game.current = {}


func after_test() -> void:
	Game.system_writer.stop()
	Game.makers.stop()
	Game.tunnel.finish()
	Game.theme_player.stop()
	FakeTime.scale = 1.0
	FakeTime.overrides = {}
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home
	Game.current = {}


func _game() -> Dictionary:
	var galaxy := Galaxy.make(11)
	return {"id": "t", "ship": SHIP.duplicate(true), "galaxy": galaxy, "jumps": 1, "where": {"system": "s0", "at": "star"}}


func _held(sys: Dictionary) -> Array:
	return sys["trouble"]["parts"].filter(func(p: Dictionary) -> bool: return str(p["at"]) != "")


func _written() -> void:
	for i in 600:
		if not Game.system_writer.busy():
			return
		await get_tree().process_frame


func test_a_stay_with_nothing_done_says_so_and_that_the_music_is_still_broken() -> void:
	var game := _game()
	var stay := CaptainsLog.facts(game, game["galaxy"]["systems"]["s0"])
	assert_int(stay["lines"].size()).is_equal(2)
	assert_str(str(stay["lines"][0])).contains("passed through")
	assert_str(str(stay["lines"][1])).contains("2 parts still lost")


func test_the_facts_are_codes_each_try_its_outcome_and_cost_the_parts_the_way_on_the_resonance() -> void:
	var game := _game()
	var sys: Dictionary = game["galaxy"]["systems"]["s0"]
	var first: Dictionary = _held(sys)[0]
	var where := str(Galaxy.place(sys, str(first["at"]))["name"])
	Trouble.keep(first, "Sing to it", "good", "works at a cost", {"what": "power, drained low", "lasts": "until the next port"}, "It eases.")
	Trouble.keep(first, "Ram it", "poor", "goes wrong", {}, "It doesn't.")
	var told := "\n".join(CaptainsLog.facts(game, sys)["lines"])
	assert_str(told).contains("At %s" % where).contains("\"Sing to it\": it worked, at a cost (power, drained low, until the next port)")
	assert_str(told).contains("\"Ram it\": it went wrong").contains("still broken")
	assert_str(told).not_contains("good").not_contains("poor")  # (the judge's fit is no part of the story)
	for part: Dictionary in _held(sys):
		part["state"] = "back"
	_held(sys)[1]["state"] = "sour"
	Galaxy.find_way(sys, 11)
	sys["offers"] = [{"what": "It hears ice sing", "cost": "it shivers", "from": []}]
	sys["resonance"] = 0
	told = "\n".join(CaptainsLog.facts(game, sys)["lines"])
	assert_str(told).contains("of the music came back at %s." % where).contains("but sour").contains("put right")
	assert_str(told).contains("rang a new wormhole open").contains("took a resonance from it: It hears ice sing, but it shivers")
	assert_str(told).not_contains("still broken").not_contains("passed through")


func test_going_back_through_a_system_tells_only_whats_new() -> void:
	var game := _game()
	var sys: Dictionary = game["galaxy"]["systems"]["s0"]
	var first: Dictionary = _held(sys)[0]
	Trouble.keep(first, "Sing to it", "good", "works", {}, "It eases.")
	var entry := CaptainsLog.enter(game, sys)
	assert_int(int(entry["jump"])).is_equal(1)
	assert_str(str(entry["facts"][0])).contains("Sing to it")
	game["jumps"] = 3
	Trouble.keep(first, "Hum along", "fair", "works", {}, "More.")
	var again := CaptainsLog.enter(game, sys)
	assert_str(" ".join(again["facts"])).contains("Hum along").not_contains("Sing to it")
	game["jumps"] = 5
	assert_str(str(CaptainsLog.enter(game, sys)["facts"][0])).contains("passed through")
	assert_int(CaptainsLog.entries(game).size()).is_equal(3)
	assert_str(CaptainsLog.heading(again)).is_equal("Jump 3: leaving %s" % sys["name"])


func test_the_words_model_is_told_the_ships_words_its_voice_and_every_fact() -> void:
	var game := _game()
	var sys: Dictionary = game["galaxy"]["systems"]["s0"]
	Trouble.keep(_held(sys)[0], "Sing to it", "good", "works", {}, "It eases.")
	var entry := CaptainsLog.enter(game, sys)
	var q := CaptainsLog.question(game["ship"], sys, entry)
	var asked := str(q["messages"][1]["content"])
	assert_str(asked).contains("singing pipes along its spine").contains("Whale-song pipes").contains("dry and fond")
	for line: String in entry["facts"]:
		assert_str(asked).contains("- " + line)
	assert_str(str(q["schema"]["title"])).is_equal("log entry")
	assert_str(str(FakeReadings.answer("log entry", q["messages"])["entry"])).contains("logged 2 things")


func test_an_answer_is_cut_at_a_sentence_and_an_empty_one_leaves_the_plain_facts() -> void:
	var entry := {"facts": ["One thing.", "Another."], "words": "", "asks": 0}
	assert_bool(CaptainsLog.keep(entry, {"entry": "  "})).is_false()
	assert_str(CaptainsLog.text(entry)).is_equal("One thing. Another.")
	assert_bool(CaptainsLog.keep(entry, {"entry": "I saw it.\n" + "The captain sang and sang. ".repeat(40)})).is_true()
	assert_int(str(entry["words"]).length()).is_less_equal(CaptainsLog.LIMIT)
	assert_str(str(entry["words"])).starts_with("I saw it. The captain").ends_with("sang.")
	assert_int(int(entry["asks"])).is_equal(2)


func test_only_the_newest_couple_are_asked_for_and_each_only_so_often() -> void:
	var game := _game()
	var sys: Dictionary = game["galaxy"]["systems"]["s0"]
	for i in 4:
		game["jumps"] = i + 1
		CaptainsLog.enter(game, sys)
	var next := CaptainsLog.unworded(game)
	assert_int(next.size()).is_equal(CaptainsLog.WORDED_A_RUN)
	assert_int(int(next[0]["jump"])).is_equal(4)  # (newest first)
	next[0]["asks"] = CaptainsLog.ASKS
	next[1]["words"] = "Done."
	assert_array(CaptainsLog.unworded(game).map(func(e: Dictionary) -> int: return int(e["jump"]))).is_equal([2, 1])


func test_a_jump_logs_the_stay_and_the_ship_words_it_behind_the_next_systems_words() -> void:
	var game := Game.new_game(SHIP, 4)
	game["where"]["at"] = "w1"
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	Trouble.keep(_held(view.system)[0], "Sing to it", "good", "works", {}, "It eases.")
	view.jump()
	await get_tree().process_frame
	var saved: Array = SaveStore.load_game(str(game["id"]))["log"]
	assert_int(saved.size()).is_equal(1)  # (the facts kept at once, with the jump)
	assert_str(str(saved[0]["facts"][0])).contains("Sing to it")
	assert_str(str(saved[0]["words"])).is_equal("")
	await _written()
	Game.tunnel.finish()
	saved = SaveStore.load_game(str(game["id"]))["log"]
	assert_str(str(saved[0]["words"])).contains("I have logged")
	assert_bool(CaptainsLog.unworded(game).is_empty()).is_true()


func test_the_log_page_lists_the_entries_newest_first_plain_till_worded() -> void:
	var game := Game.new_game(SHIP, 4)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	view._show_map(view.log_panel, true)
	assert_bool(view.log_panel.find_child("NoEntries", true, false).visible).is_true()
	CaptainsLog.enter(game, view.system)
	game["jumps"] = 2
	CaptainsLog.keep(CaptainsLog.enter(game, view.system), {"entry": "I thought it went well."})
	view.log_panel.show_log(game)
	assert_bool(view.log_panel.find_child("NoEntries", true, false).visible).is_false()
	assert_int(view.log_panel.words.size()).is_equal(2)
	assert_str(view.log_panel.words[0].text).is_equal("I thought it went well.")
	assert_str(view.log_panel.words[1].text).contains("passed through")
	assert_bool(view.log_panel.music.is_empty()).is_true()  # (no theme made for it: no button)
	assert_bool(view._covered()).is_true()
	view._show_map(null, false)
	assert_bool(view.log_panel.visible).is_false()


func test_an_entrys_music_plays_as_the_system_was_left() -> void:
	var game := Game.new_game(SHIP, 4)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	await _written()  # (the stand-in composer's made its theme)
	CaptainsLog.enter(game, view.system)
	view._show_map(view.log_panel, true)
	assert_int(view.log_panel.music.size()).is_equal(1)
	Game.theme_player.stop()
	view.log_panel.music[0].pressed.emit()
	assert_str(Game.theme_player.playing).is_not_equal("")
