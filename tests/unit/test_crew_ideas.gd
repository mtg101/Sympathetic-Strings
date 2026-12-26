extends GdUnitTestSuite
# gdlint: disable=max-line-length
## The crew's help with a trouble (crew/ideas.gd, system/situation_panel.gd), on the fake words model: one idea a
## head, each given a different approach by code's dice and told the ship's own words; the answer read in code's
## order, an empty or repeated idea dropped; asked for only so often; the Deal with it screen usable before they
## come, a card each once they do, still fitting the window; an idea taken is a try like any other, marked as
## theirs in the talk, on the channel and in the log; one of the crew says a word on a try of the captain's own,
## and not on their own idea; with nobody aboard, nothing's asked.

const Crew = preload("res://scripts/crew/crew.gd")
const Ideas = preload("res://scripts/crew/ideas.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const CaptainsLog = preload("res://scripts/galaxy/captains_log.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")

const FOLDER := "user://test_crew_ideas_saves/"
const SHIP := {"name": "The Lantern Whale", "description": "An old whaling tender with singing pipes along its spine.",
	"sheet": {"keynote": {"what": "Whale-song pipes that can sing a lost part back", "cost": "they only know sad songs"}}}
const CREW := [
	{"id": "c1", "dept": "engineering", "manner": "grumpy", "thing": "the noises the engines make", "name": "Mara Hush", "about": "Sleeps beside the pipes."},
	{"id": "c2", "dept": "the galley", "manner": "cheerful", "thing": "their own cooking", "name": "Odile Brack", "about": "Feeds everyone twice."},
	{"id": "c3", "dept": "medical", "manner": "anxious", "thing": "an old injury", "name": "Dov Tern", "about": "Counts the bandages nightly."},
]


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


func _ship(crew: Array = CREW) -> Dictionary:
	var ship := SHIP.duplicate(true)
	ship["crew"] = crew.duplicate(true)
	return ship


## A system view on a new journey, the ship at the first place its trouble sends it, the system's words written.
func _view_at_trouble(ship: Dictionary) -> Node:
	var game := Game.new_game(ship, 3)
	game["where"]["at"] = str(Trouble.places(Game.system())[0])
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	for i in 400:
		if not Game.system_writer.busy():
			break
		await get_tree().process_frame
	return view


func _wait(until: Callable) -> void:
	for i in 200:
		if until.call():
			return
		await get_tree().process_frame


func test_each_head_is_asked_for_one_idea_with_an_approach_of_codes_own() -> void:
	var sys := Galaxy.system(3, 0, "Home", Vector2.ZERO)
	var id: String = Trouble.places(sys)[0]
	var part := Trouble.part_at(sys, id)
	var takes := Ideas.approaches(3, sys, part, 3)
	assert_int(takes.size()).is_equal(3)
	assert_array(Ideas.approaches(3, sys, part, 3)).is_equal(takes)  # (the same place, the same dice)
	for take: String in takes:
		assert_int(takes.count(take)).is_equal(1)  # (no two alike)
		assert_bool(take in Ideas.APPROACHES).is_true()
	var q := Ideas.question(_ship(), sys, id, 3)
	var asked := str(q["messages"][1]["content"])
	assert_str(asked).contains("singing pipes along its spine").contains("Whale-song pipes")  # (the ship as written: rule 4)
	assert_str(asked).contains("Nothing tried here yet")
	for i in CREW.size():
		assert_str(asked).contains("%d. %s, head of %s" % [i + 1, CREW[i]["name"], CREW[i]["dept"]]).contains("approach: %s." % takes[i])
	assert_array(q["crew"]).is_equal(["c1", "c2", "c3"])
	assert_int(int(q["schema"]["properties"]["ideas"]["maxItems"])).is_equal(3)  # (one each, no more: rule 1)
	assert_str(str(q["messages"][0]["content"])).contains("never gives it anything it hasn't")
	Trouble.keep(part, "Scan it", "fair", "goes wrong", {}, "Nothing answers.")
	assert_str(str(Ideas.question(_ship(), sys, id, 3)["messages"][1]["content"])).contains("Tried: \"Scan it\"")
	assert_int(Ideas.question(_ship(CREW.slice(0, 1)), sys, id, 3)["crew"].size()).is_equal(1)  # (fewer aboard, fewer ideas)


func test_the_answer_is_read_in_codes_order_and_asked_for_only_so_often() -> void:
	var ids := ["c1", "c2", "c3"]
	var long := "word ".repeat(60)
	var ideas := Ideas.read(ids, {"ideas": [{"from": "Dov Tern", "idea": "Sing to it."}, {"from": "x", "idea": ""}, {"from": "y", "idea": long}]})
	assert_int(ideas.size()).is_equal(2)  # (an empty one left out)
	assert_str(str(ideas[0]["who"])).is_equal("c1")  # (who it says it's from isn't read: code's order)
	assert_str(str(ideas[1]["who"])).is_equal("c3")
	assert_int(str(ideas[1]["idea"]).length()).is_less_equal(Ideas.IDEA_LIMIT + 1)
	assert_int(Ideas.read(ids, {"ideas": [{"idea": "Sing."}, {"idea": "sing."}]}).size()).is_equal(1)  # (the same idea twice: once)
	assert_array(Ideas.read(ids, "nonsense")).is_empty()
	var sys := Galaxy.system(3, 0, "Home", Vector2.ZERO)
	var id: String = Trouble.places(sys)[0]
	var part := Trouble.part_at(sys, id)
	assert_bool(Ideas.wanted(_ship(), sys, id)).is_false()  # (its trouble not yet written: nothing to have ideas about)
	sys["words"] = {"wrong:" + id: "A machine here has jammed."}
	assert_bool(Ideas.wanted(_ship(), sys, id)).is_true()
	assert_bool(Ideas.wanted(_ship([]), sys, id)).is_false()  # (nobody aboard)
	assert_bool(Ideas.apply(part, ids, {"ok": false, "data": null}, true)).is_false()
	assert_int(int(part.get("ideas_asks", 0))).is_equal(0)  # (stopped, or the queue full: not counted)
	for i in Ideas.ASKS:
		assert_bool(Ideas.apply(part, ids, {"ok": true, "data": {}}, false)).is_false()
	assert_bool(Ideas.wanted(_ship(), sys, id)).is_false()  # (asked twice for nothing: no more)
	part.erase("ideas_asks")
	assert_bool(Ideas.apply(part, ids, {"ok": true, "data": {"ideas": [{"idea": "Sing to it."}]}}, false)).is_true()
	assert_bool(Ideas.wanted(_ship(), sys, id)).is_false()  # (it has them)
	assert_str(Ideas.take(part, "c1")).is_equal("Sing to it.")
	assert_str(Ideas.take(part, "c1")).is_empty()  # (taken once)
	assert_array(Ideas.open(part)).is_empty()


func test_the_crews_ideas_come_in_after_the_screen_opens_and_one_taken_is_a_try_of_theirs() -> void:
	var ideas_asks := func() -> int: return Game.makers.words.asked.filter(func(q: Dictionary) -> bool: return q["title"] == "crew ideas").size()
	var had: int = ideas_asks.call()
	var view: Node = await _view_at_trouble(_ship())
	var panel: Node = view.situation_panel
	var id := str(view.game["where"]["at"])
	var part := Trouble.part_at(view.system, id)
	view.deal()
	assert_bool(panel.visible).is_true()
	assert_bool(panel.box.editable).is_true()  # (the screen's whole and usable before any idea's worded: rule 2)
	assert_bool(panel.ideas_row.visible).is_false()
	assert_str(panel.ideas_head.text).contains("THINKING")
	await _wait(func() -> bool: return part.has("ideas"))
	assert_int(part["ideas"].size()).is_equal(3)
	assert_int(panel.ideas_row.get_child_count()).is_equal(3)  # (a card each)
	assert_object(panel.ideas_row.find_child("Face", true, false)).is_not_null()
	assert_float(panel._scroll.custom_minimum_size.y).is_less(panel.TALK)  # (the talk gives up the cards' height)
	await get_tree().process_frame
	await get_tree().process_frame
	var whole: Rect2 = panel.find_child("Whole", true, false).get_global_rect()
	assert_bool(get_viewport().get_visible_rect().encloses(whole)).override_failure_message("the panel is %s" % whole).is_true()
	assert_int(ideas_asks.call()).is_equal(had + 1)
	view.deal()
	view.deal()  # (closed and opened again: not asked again)
	await get_tree().process_frame
	assert_int(ideas_asks.call()).is_equal(had + 1)
	var card: Button = panel.ideas_row.find_child("Idea_c2", true, false)
	card.pressed.emit()
	await _wait(func() -> bool: return not panel.busy())
	assert_int(part["tries"].size()).is_equal(1)
	var t: Dictionary = part["tries"][0]
	assert_str(str(t["attempt"])).is_equal(str(part["ideas"][1]["idea"]))
	assert_str(str(t["by"])).is_equal("c2")
	assert_str(str(t["by_name"])).is_equal("Odile Brack")
	assert_str(str(t["outcome"])).is_equal(Trouble.outcome(3, view.system, {"part": part["part"], "tries": []}, str(t["fit"])))  # (code's roll, as for any try)
	await get_tree().process_frame
	assert_object(panel.ideas_row.find_child("Idea_c2", true, false)).is_null()  # (taken: its card's gone)
	assert_int(panel.ideas_row.get_child_count()).is_equal(2)
	var whose: Label = panel.tries.find_child("Whose", true, false)
	assert_str(whose.text).contains("ODILE BRACK")
	assert_str(view._fact_of(part)).contains("the captain tried Odile Brack's idea")  # (the channel's told whose it was)
	assert_str("\n".join(CaptainsLog.facts(view.game, view.system)["lines"])).contains("the captain tried Odile Brack's idea")
	for i in 20:
		await get_tree().process_frame
	assert_bool(t.has("word")).is_false()  # (no word on their own idea)
	var saved := Trouble.part_at(SaveStore.load_game(str(view.game["id"]))["galaxy"]["systems"][str(view.system["id"])], id)
	assert_bool(bool(saved["ideas"][1]["taken"])).is_true()
	assert_str(str(saved["tries"][0]["by"])).is_equal("c2")


func test_one_of_the_crew_says_a_word_on_a_try_of_the_captains_own() -> void:
	var view: Node = await _view_at_trouble(_ship())
	var panel: Node = view.situation_panel
	var id := str(view.game["where"]["at"])
	var part := Trouble.part_at(view.system, id)
	view.deal()
	var who := Ideas.speaker(3, view.system, {"part": part["part"], "tries": [{}]}, view.game["ship"]["crew"])
	panel.try_it("Sing to it through the pipes")
	await _wait(func() -> bool: return not panel.busy())
	assert_bool(panel.box.editable).is_true()  # (the next try can be typed before their word's come)
	var t: Dictionary = part["tries"][0]
	await _wait(func() -> bool: return t.has("word"))
	assert_str(str(t["word"]["who"])).is_equal(str(who["id"]))  # (who speaks is code's dice)
	assert_str(str(t["word"]["says"])).contains(str(who["name"]))
	await get_tree().process_frame
	var word: Node = panel.tries.find_child("Word", true, false)
	assert_object(word).is_not_null()
	assert_object(word.find_child("Face", true, false)).is_not_null()
	var asked: Array = Game.makers.words.asked.filter(func(q: Dictionary) -> bool: return q["title"] == "crew word")
	var told := str(asked[-1]["messages"][1]["content"])
	assert_str(told).contains("Sing to it through the pipes").contains("How it went: it ").contains(str(who["name"]))
	for banned in ["dice", "roll", "odds"]:
		assert_str(told.to_lower()).not_contains(banned)
	var saved := Trouble.part_at(SaveStore.load_game(str(view.game["id"]))["galaxy"]["systems"][str(view.system["id"])], id)
	assert_str(str(saved["tries"][0]["word"]["says"])).is_equal(str(t["word"]["says"]))


func test_with_nobody_aboard_nothing_is_asked_and_the_screen_is_as_it_was() -> void:
	var crew_asks := func() -> int: return Game.makers.words.asked.filter(func(q: Dictionary) -> bool: return str(q["title"]).begins_with("crew")).size()
	var had: int = crew_asks.call()
	var view: Node = await _view_at_trouble(_ship([]))
	var panel: Node = view.situation_panel
	var part := Trouble.part_at(view.system, str(view.game["where"]["at"]))
	view.deal()
	panel.try_it("Scan it")
	await _wait(func() -> bool: return not panel.busy())
	for i in 20:
		await get_tree().process_frame
	assert_bool(panel.ideas_box.visible).is_false()
	assert_float(panel._scroll.custom_minimum_size.y).is_equal(panel.TALK)
	assert_bool(part.has("ideas")).is_false()
	assert_bool(part["tries"][0].has("word")).is_false()
	assert_int(crew_asks.call()).is_equal(had)
