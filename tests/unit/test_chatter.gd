extends GdUnitTestSuite
# gdlint: disable=max-line-length
## The ship's channel (crew/crew.gd, crew/chatter.gd, crew/chatterer.gd, system/channel_panel.gd), on the fake
## words model: the crew rolled by code and only named by the words model, told the captain's words; nobody
## aboard when the captain wrote so; code picks who speaks and what about, and the answer's read in code's
## order; the channel kept to its limit; the chatterer asks only when the card's free, never names a crew itself
## (the yard's: a ship with none kept talks alone), keeps two everyday bursts ready, talks about what's happened,
## says a fact plainly with no words model, and stops at a system's budget; the panel shows the last four.

const Crew = preload("res://scripts/crew/crew.gd")
const Chatter = preload("res://scripts/crew/chatter.gd")
const ChannelPanel = preload("res://scripts/system/channel_panel.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const SeededRng = preload("res://scripts/util/seeded_rng.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")
const YARD_SCENE := preload("res://scenes/yard.tscn")

const FOLDER := "user://test_chatter_saves/"
const SHIP := {"name": "The Lantern Whale", "description": "An old whaling tender with singing pipes along its spine.",
	"sheet": {"personality": "Gloomy, fond of you", "crew": ""}}


func before_test() -> void:
	FakeTime.scale = 0.0
	SaveStore.folder = FOLDER
	Game.current = {}


func after_test() -> void:
	Game.chatter.on = false
	Game.chatter.leave()
	Game.system_writer.stop()
	Game.makers.stop()
	Game.theme_player.stop()
	FakeTime.scale = 1.0
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home
	Game.current = {}


func test_code_rolls_three_heads_of_department_and_the_words_model_only_names_them() -> void:
	var cards := Crew.rolled(7)
	assert_int(cards.size()).is_equal(Crew.COUNT)
	assert_array(Crew.rolled(7)).is_equal(cards)  # (the same ship, the same crew)
	assert_bool(Crew.rolled(8) == cards).is_false()
	var depts := cards.map(func(c: Dictionary) -> String: return str(c["dept"]))
	for dept: String in depts:
		assert_int(depts.count(dept)).is_equal(1)  # (no two the same department)
		assert_bool(dept in Crew.DEPARTMENTS).is_true()
	assert_int(Crew.DEPARTMENTS.size()).is_equal(9)
	var q := Crew.question(SHIP, cards)  # (no Crew line: the departments are code's)
	var asked := str(q["messages"][1]["content"])
	assert_str(asked).contains("singing pipes").contains("The head of %s" % cards[0]["dept"])
	assert_bool(q["schema"]["properties"]["crew"]["items"]["properties"].has("department")).is_false()
	assert_int(int(q["schema"]["properties"]["crew"]["minItems"])).is_equal(Crew.COUNT)
	assert_array(q["schema"]["properties"]["crew"]["items"]["required"]).contains(["looks"])  # (how each looks, for the painter)
	assert_str(asked).contains("\"looks\"").contains("at most %d letters" % Crew.LOOKS_LIMIT)
	var ship := SHIP.duplicate(true)
	var named := [{"name": "Ansel", "about": "x"}, {"name": "Brin", "about": "y"}, {"name": "Calla", "about": "z"}]
	assert_array(Crew.read(ship, cards, {"crew": [named[0], {"name": "ansel", "about": "y"}, named[2]]})).is_empty()  # (two the same name)
	ship["crew"] = Crew.read(ship, cards, {"crew": named})
	assert_str(str(ship["crew"][1]["name"])).is_equal("Brin")
	assert_str(str(ship["crew"][1]["looks"])).is_empty()  # (no looks given: none kept, and they're painted as before)
	var seen: Dictionary = Crew.read(ship, cards, {"crew": [named[0], named[1].merged({"looks": " A wiry old woman. " + "x".repeat(200)}), named[2]]})[1]
	assert_int(str(seen["looks"]).length()).is_equal(Crew.LOOKS_LIMIT)  # (kept, cut at its limit: rule 1)
	assert_str(Crew.details(seen)).contains("Looks: A wiry old woman.")
	assert_str(Crew.details(ship["crew"][1])).not_contains("Looks")
	assert_str(str(ship["crew"][1]["dept"])).is_equal(str(cards[1]["dept"]))  # (the department's code's)
	var game := {"ship": ship}
	assert_str(Crew.called(game, "c2")).is_equal("Brin")
	assert_str(Crew.called(game, Crew.SHIP)).is_equal("The Lantern Whale")
	assert_str(str(Crew.plain(cards)[0]["name"])).is_equal("Head of %s" % cards[0]["dept"])
	for none: String in ["None", "no crew.", " nobody "]:
		assert_bool(Crew.nobody({"sheet": {"crew": none}})).is_true()
	assert_bool(Crew.nobody(SHIP)).is_false()


func test_a_written_crew_line_has_the_words_model_pick_departments_from_codes_nine() -> void:
	var written := SHIP.duplicate(true)
	written["sheet"]["crew"] = "My sister Odile flies her; an old cook; a doctor who hates space"
	var cards := Crew.rolled(Crew.seed_of(written))
	var q := Crew.question(written, cards)
	assert_str(str(q["messages"][1]["content"])).contains("My sister Odile flies her").contains("no department twice").contains("\"looks\"")
	assert_array(q["schema"]["properties"]["crew"]["items"]["properties"]["department"]["enum"]).is_equal(Crew.DEPARTMENTS)
	var picked := [{"department": "the bridge", "name": "Odile", "about": "x"}, {"department": "the galley", "name": "Pell", "about": "y"}, {"department": "medical", "name": "Dr Ro", "about": "z"}]
	var crew := Crew.read(written, cards, {"crew": picked})
	assert_array(crew.map(func(c: Dictionary) -> String: return str(c["dept"]))).is_equal(["the bridge", "the galley", "medical"])
	assert_str(str(crew[0]["manner"])).is_equal(str(cards[0]["manner"]))  # (how they are stays code's roll)
	var twice := picked.duplicate(true)
	twice[1]["department"] = "the bridge"
	assert_array(Crew.read(written, cards, {"crew": twice})).is_empty()  # (a department twice: no use)
	var off := picked.duplicate(true)
	off[2]["department"] = "the brig"
	assert_array(Crew.read(written, cards, {"crew": off})).is_empty()  # (not one of code's nine)
	var next := Crew.rerolled(crew[1], Crew.seed_of(written), 1)
	assert_str(str(next["dept"])).is_equal("the galley")  # (asked again: the same department, someone new)
	assert_str(str(Crew.again_question(written, crew, next)["messages"][1]["content"])).contains("Odile, head of the bridge").contains("head of the galley")
	assert_dict(Crew.read_again(crew, next, {"name": "odile", "about": "x"})).is_empty()  # (another's name)
	assert_str(str(Crew.read_again(crew, next, {"name": "Fenn", "about": "New."})["name"])).is_equal("Fenn")
	assert_str(str(Crew.read_again(crew, next, {"name": "Fenn", "about": "New.", "looks": "A tall thin robot"})["looks"])).is_equal("A tall thin robot")
	assert_array(Crew.again_question(written, crew, next)["schema"]["required"]).contains(["looks"])


func test_the_yards_crew_step_finds_three_to_type_over_or_ask_again_and_they_go_with_the_ship() -> void:
	var yard: Node = auto_free(YARD_SCENE.instantiate())
	add_child(yard)
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	assert_array(yard.strip.STAGES).contains(["Crew"])
	assert_bool(yard.ship_from_fields().has("crew")).is_false()  # (none made yet: Launch waits for them)
	yard.strip.go_to_crew()
	var stage: Node = yard.strip.crewing
	assert_str(stage.cards[0]["name"].text).is_equal("Finding someone…")  # (placeholders, never a blank)
	await _until(func() -> bool: return stage.made())
	assert_str(stage.cards[0]["name"].text).is_equal("Ansel")
	assert_str(stage.cards[0]["dept"].text).contains("HEAD OF")
	assert_str(stage.cards[0]["name"].tooltip_text).contains("Goes on about").contains("Keeps to the job").contains("Looks: A sturdy person")  # (hover a card: all of them)
	assert_str(stage.cards[0]["looks"].text).is_equal("A sturdy person of middle years")  # (how they look: the storyteller's, to type over)
	assert_bool(stage.cards[0]["looks"].editable).is_true()
	stage.cards[1]["name"].text = "Old Marrow"
	stage.cards[1]["name"].text_changed.emit("Old Marrow")  # (typed over)
	stage.cards[2]["again"].pressed.emit()  # (someone else)
	assert_bool(stage.cards[0]["again"].disabled).is_true()  # (one ask at a time)
	await _until(func() -> bool: return not stage.busy())
	var ship: Dictionary = yard.ship_from_fields()
	assert_array(ship["crew"].map(func(c: Dictionary) -> String: return str(c["name"]))).is_equal(["Ansel", "Old Marrow", "Fenn"])
	assert_str(str(ship["crew"][2]["looks"])).is_equal("A lanky young person")  # (their looks go with the ship)
	var asks: int = Game.makers.words.asked.size()
	yard.strip.go_to_crew()  # (the same words: nobody asked for again)
	assert_int(Game.makers.words.asked.size()).is_equal(asks)
	yard.description.text = "Quite another ship."
	assert_bool(stage.made()).is_true()  # (typed over by the captain: kept whatever else changes, rule 4)
	yard.strip.go_to_crew()
	assert_int(Game.makers.words.asked.size()).is_equal(asks)
	assert_str(str(yard.ship_from_fields()["crew"][1]["name"])).is_equal("Old Marrow")
	yard.fields["crew"].text = "None"
	assert_bool(stage.made()).is_false()  # (the captain's newer word: nobody aboard)
	yard.strip.go_to_crew()
	assert_bool(stage.made()).is_true()
	assert_array(yard.ship_from_fields()["crew"]).is_empty()  # (nobody aboard, as written; nothing asked)
	assert_int(Game.makers.words.asked.size()).is_equal(asks)
	assert_str(stage.note.text).contains("Nobody aboard")


func test_code_picks_who_speaks_and_what_about_and_reads_the_answer_in_its_order() -> void:
	var game := _crewed()
	var ship_spoke := 0
	var crew_spoke := 0
	for roll in 40:
		var order := Chatter.speakers(game, SeededRng.make(roll, "t"))
		assert_int(order.size()).is_between(Chatter.MESSAGES[0], Chatter.MESSAGES[1])
		for i in order.size():
			assert_bool(str(order[i]) in [Crew.SHIP, "c1", "c2", "c3"]).is_true()
			if i > 0:
				assert_str(str(order[i])).is_not_equal(str(order[i - 1]))  # (nobody twice running)
			ship_spoke += int(str(order[i]) == Crew.SHIP)
			crew_spoke += int(str(order[i]) == "c1")
	assert_int(ship_spoke).is_greater(crew_spoke)  # (the ship's AI the most frequent talker)
	var alone := {"ship": SHIP.merged({"crew": []})}
	assert_array(Chatter.speakers(alone, SeededRng.make(1, "t"))).contains([Crew.SHIP])
	assert_int(Chatter.speakers(alone, SeededRng.make(1, "t")).size()).is_less_equal(Chatter.ALONE[1])
	game["channel"] = [{"who": "c1", "says": "Who took my mug?"}]
	var q := Chatter.question(game, [Crew.SHIP, "c2"], "The ship has come out of the wormhole.", "the coffee")
	var asked := str(q["messages"][1]["content"])
	assert_str(asked).contains("Gloomy, fond of you").contains("- from Ansel: \"Who took my mug?\"").contains("The ship has come out of the wormhole.")
	assert_str(asked).contains("1. The Lantern Whale\n2. Brin").not_contains("the coffee")  # (a fact: no everyday topic)
	assert_str(str(Chatter.question(game, ["c1"], "", "the coffee")["messages"][1]["content"])).contains("They're talking about: the coffee").contains("Don't mention where the ship is")
	assert_int(int(q["schema"]["properties"]["messages"]["maxItems"])).is_equal(2)
	var long := "x".repeat(400)
	assert_array(q["schema"]["properties"]["messages"]["items"]["properties"]["from"]["enum"]).is_equal(["The Lantern Whale", "Brin"])
	var read := Chatter.burst([Crew.SHIP, "c2"], {"messages": [{"from": "The Lantern Whale", "says": "Grim out there."}, {"from": "Brin", "says": long}]})
	assert_str(str(read[0]["who"])).is_equal(Crew.SHIP)
	assert_int(str(read[1]["says"]).length()).is_equal(Chatter.LIMIT)
	assert_array(Chatter.burst([Crew.SHIP, "c2"], {"messages": [{"from": "Brin", "says": "One only."}]})).is_empty()
	assert_array(Chatter.burst([Crew.SHIP], "nonsense")).is_empty()
	for i in Chatter.KEPT + 5:
		Chatter.keep(game, {"who": Crew.SHIP, "says": str(i)})
	assert_int(game["channel"].size()).is_equal(Chatter.KEPT)
	assert_str(str(game["channel"][-1]["says"])).is_equal(str(Chatter.KEPT + 4))


func test_two_bursts_are_kept_ready_and_whats_happened_is_talked_about() -> void:
	var game := Game.new_game(_crewed()["ship"], 11)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	await _until(func() -> bool: return not Game.system_writer.busy() and not Game.makers.busy())
	Game.chatter.on = true
	await _until(func() -> bool: return Game.chatter.kept.size() == 2)
	assert_array(game.get("channel", [])).is_empty()  # (kept, not shown: nothing's happened and it's not been quiet long)
	assert_bool(view.channel.visible).is_true()  # (always there, saying it's quiet)
	assert_bool(view.channel.quiet.visible).is_true()
	var box: Control = view.find_child("Status", true, false)
	var views: Control = view.find_child("Views", true, false)
	assert_float(view.channel.position.y).is_greater_equal(box.position.y + box.size.y)  # (under the status box)
	assert_float(view.channel.position.y + view.channel.size.y).is_less_equal(views.position.y)  # (down to the view buttons)
	var tall: float = view.channel.size.y
	var asks: int = Game.makers.words.asked.size()
	for i in 80:
		await get_tree().process_frame
	assert_int(Game.makers.words.asked.size()).is_equal(asks)  # (two ready: nothing more asked)
	Game.chatter.happened("A part of the music is back.")
	await _until(func() -> bool: return game.get("channel", []).size() >= 1)
	assert_str(str(game["channel"][0]["says"])).contains("what's just happened")
	assert_str(str(Game.makers.words.asked[-1]["messages"][1]["content"])).contains("A part of the music is back.")
	assert_bool(view.channel.quiet.visible).is_false()
	assert_int(view.channel.rows.get_child_count()).is_between(1, ChannelPanel.SHOWN)
	for i in ChannelPanel.SHOWN + 3:
		Game.chatter.post(Crew.SHIP, "A long message to fill the window, number %d, and then some more words." % i)
	for i in 3:
		await get_tree().process_frame
	assert_float(view.channel.size.y).is_equal(tall)  # (a fixed height however much is said)
	assert_int(view.channel.rows.get_child_count()).is_equal(ChannelPanel.SHOWN)
	assert_float(view.channel.rows.position.y).is_less(0.0)  # (the oldest off the top of the window, cut; no scroll bar)
	assert_bool(view.channel.window.clip_contents).is_true()
	assert_bool(InputMap.has_action("channel")).is_false()  # (no page of its own: it's always on screen)
	assert_int(int(Game.system().get("chatter", 0))).is_equal(1)
	assert_bool(Game.chatter.fill()).is_false()  # (a burst still coming message by message: nothing over it)
	view.ship_panel.show_ship(game["ship"])
	var member: Label = view.ship_panel.find_child("Crew_c1", true, false)  # (the crew on the Ship page)
	var first: Dictionary = game["ship"]["crew"][0]
	assert_str(member.tooltip_text).contains("Head of %s." % first["dept"]).contains(str(first["about"])).contains("Goes on about %s" % first["thing"])
	var row: Node = view.channel.rows.get_child(0)
	assert_str((row.find_child("Who", true, false) as Label).tooltip_text).is_not_empty()  # (hover a message: who's speaking, in full)
	assert_str(str(Crew.hover(game, Crew.SHIP)["text"])).contains("How it talks: Gloomy, fond of you")


func test_nothing_is_asked_while_the_cards_busy_and_a_system_has_its_budget() -> void:
	var crew_asks := func() -> int: return Game.makers.words.asked.filter(func(q: Dictionary) -> bool: return q["title"] == "crew").size()
	var had: int = crew_asks.call()
	var game := Game.new_game(SHIP, 12)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	await _until(func() -> bool: return not Game.system_writer.busy() and not Game.makers.busy())
	Game.chatter.on = true
	await _until(func() -> bool: return Game.chatter.kept.size() == 2)
	FakeTime.scale = 1.0
	Game.makers.paint("a slow picture", {"prompt": "x", "seed": 1, "reference": ""}, FOLDER.path_join("slow.png"))  # (the card taken)
	await get_tree().process_frame
	assert_bool(Game.chatter.card_free()).is_false()
	var asks: int = Game.makers.words.asked.size()
	Game.chatter.happened("Something happened.")
	for i in 90:
		await get_tree().process_frame
	assert_int(Game.makers.words.asked.size()).is_equal(asks)  # (never queued behind a job)
	assert_bool(Game.chatter.fill()).is_true()  # (a kept burst shown instead: the jump, arriving)
	Game.makers.stop()
	FakeTime.scale = 0.0
	Game.system()["chatter"] = Chatter.SYSTEM_BURSTS
	assert_bool(Game.chatter.fill()).is_false()  # (this system's had its say)
	assert_bool(Chatter.room(Game.system())).is_false()
	assert_bool(game["ship"].has("crew")).is_false()  # (a ship with no crew kept: nobody named in flight, its AI talked alone)
	assert_int(crew_asks.call()).is_equal(had)


func test_nobody_aboard_and_no_words_model_the_ship_says_the_fact_plainly() -> void:
	var lonely := SHIP.duplicate(true)
	lonely["sheet"]["crew"] = "None"
	lonely["crew"] = []  # (as the yard launches it: nobody aboard, as the captain wrote, rule 4)
	var game := Game.new_game(lonely, 13)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	await _until(func() -> bool: return not Game.system_writer.busy() and not Game.makers.busy())
	Game.chatter.on = true
	await _until(func() -> bool: return Game.chatter.kept.size() == 2)
	for burst: Array in Game.chatter.kept:
		for message: Dictionary in burst:
			assert_str(str(message["who"])).is_equal(Crew.SHIP)
	Game.tunnel.channel.refill()
	Game.chatter.post(Crew.SHIP, "Into the wormhole.")  # (the tunnel's lines go on the channel)
	assert_str(str(game["channel"][-1]["says"])).is_equal("Into the wormhole.")
	assert_int(Game.tunnel.channel.rows.get_child_count()).is_equal(1)


func _crewed() -> Dictionary:
	var game := {"ship": SHIP.duplicate(true), "galaxy": {"seed": 3}}
	game["ship"]["crew"] = Crew.read(game["ship"], Crew.rolled(3), {"crew": [{"name": "Ansel", "about": "x"}, {"name": "Brin", "about": "y"}, {"name": "Calla", "about": "z"}]})
	return game


func _until(done: Callable) -> void:
	for i in 900:
		if done.call():
			return
		await get_tree().process_frame
