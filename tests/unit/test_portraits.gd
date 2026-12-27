extends GdUnitTestSuite
# gdlint: disable=max-line-length
## The crew's portraits (crew/portrait.gd, crew/face.gd, yard/crew_stage.gd), on the fake painter:
## what one's painted from (the person's looks, name, department and line and the captain's Crew line, as
## written, in code's frame; someone with no looks as before there were any); one due again when its person's typed over, tried only so often; the
## yard's Crew step paints the three one at a time behind a stand-in, and they go with the ship beside its save;
## in flight the faces kept are shown on the channel and the Ship panel, and none is ever painted there.

const Crew = preload("res://scripts/crew/crew.gd")
const Portrait = preload("res://scripts/crew/portrait.gd")
const Face = preload("res://scripts/crew/face.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const Yard = preload("res://scripts/yard/yard.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")
const YARD_SCENE := preload("res://scenes/yard.tscn")

const FOLDER := "user://test_portraits_saves/"
const SHIP := {"name": "The Lantern Whale", "description": "An old whaling tender with singing pipes along its spine.",
	"sheet": {"personality": "Gloomy, fond of you", "crew": "Six old whalers who never learned to whisper"}}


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


func test_a_portrait_is_asked_for_from_the_persons_card_and_the_captains_words_as_written() -> void:
	var card := {"id": "c2", "dept": "the galley", "manner": "blunt", "thing": "home", "name": "Old Marrow", "about": "Feeds everyone, forgives no one"}
	var ask := Portrait.ask(SHIP, card)
	assert_str(str(ask["prompt"])).contains("Old Marrow, the head of the galley").contains("Feeds everyone, forgives no one.")
	assert_str(str(ask["prompt"])).contains("Six old whalers who never learned to whisper").not_contains(str(SHIP["description"]))  # (rule 4: as written; the ship itself not in the picture)
	assert_str(str(ask["prompt"])).contains("head-and-shoulders").contains("no text")
	assert_bool(bool(ask["cut"])).is_false()  # (kept whole: a face on its ground, not cut out)
	assert_int(int(ask["width"])).is_equal(Portrait.SIDE)
	assert_int(int(Portrait.ask(SHIP, card)["seed"])).is_equal(int(ask["seed"]))  # (the same person, the same face)
	assert_str(str(ask["prompt"])).starts_with("A head-and-shoulders portrait of one person, alone, facing the viewer: Old Marrow")  # (no looks kept: as before there were any)
	var seen := card.merged({"looks": "A broad old whaler, grey-bearded."})
	assert_str(str(Portrait.ask(SHIP, seen)["prompt"])).starts_with("A head-and-shoulders portrait of A broad old whaler, grey-bearded, alone, facing the viewer: Old Marrow, the head of the galley. Feeds")  # (their looks first, as written)
	assert_int(int(Portrait.ask(SHIP, seen)["seed"])).is_equal(int(ask["seed"]))  # (the looks change the words, not whose face it is)
	assert_str(Portrait.words(seen)).is_not_equal(Portrait.words(card))  # (looks typed over: a new portrait's due)
	assert_str(Portrait.words(card)).is_equal("Old Marrow|the galley|Feeds everyone, forgives no one")  # (a portrait from before looks is still theirs)
	var plain: Dictionary = Crew.plain([card])[0]
	assert_str(str(Portrait.ask({"name": "X", "description": "A ship."}, plain)["prompt"])).contains("someone, the head of the galley").not_contains("The crew, in")
	assert_str(Portrait.initial(plain)).is_equal("G")  # (known by their department: its letter)
	assert_str(Portrait.initial(card)).is_equal("O")
	assert_str(Portrait.file(card)).is_equal("portrait_c2.png")
	assert_bool(Portrait.due(card)).is_true()
	var file := FOLDER.path_join("a_face.png")
	DirAccess.make_dir_recursive_absolute(FOLDER)
	Image.create(8, 8, false, Image.FORMAT_RGB8).save_png(file)
	Portrait.kept(card, file, Portrait.words(card))
	assert_bool(Portrait.due(card)).is_false()
	assert_str(Portrait.path(card)).is_equal(file)
	assert_str(str(Portrait.settled(card)["portrait"])).is_equal(file)
	card["about"] = "Someone else entirely"  # (typed over: a new one's due, and the old one doesn't go with the ship)
	assert_bool(Portrait.due(card)).is_true()
	assert_bool(Portrait.settled(card).has("portrait")).is_false()
	for i in Crew.ASKS:
		Portrait.missed(card)
	assert_bool(Portrait.due(card)).is_false()  # (tried as often as it may be: rule 1)
	assert_bool(Portrait.settled(card).has("portrait_asks")).is_false()  # (the count of tries stays in the yard)
	DirAccess.remove_absolute(file)
	var face: Face = auto_free(Face.new(40.0))
	face.show_face("", "O")
	assert_bool(face.letter.visible).is_true()  # (the stand-in: "…", not their initial)
	assert_str(face.letter.text).is_equal("…")
	assert_bool(face.picture.visible).is_false()


func test_the_yards_crew_step_paints_each_face_one_at_a_time_and_they_go_with_the_ship() -> void:
	var yard: Node = auto_free(YARD_SCENE.instantiate())
	add_child(yard)
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	yard.name_field.text = "The Lantern Whale"
	yard.description.text = str(SHIP["description"])
	var from: int = Game.makers.painter.asked.size()  # (the painter's the whole run's: counted from here)
	yard.strip.go_to_crew()
	var stage: Node = yard.strip.crewing
	assert_bool(stage.cards[0]["face"].picture.visible).is_false()  # (a stand-in till it's painted, never a wait)
	await _until(func() -> bool: return stage.made() and not stage.painting())
	var painted: int = Game.makers.painter.asked.size()
	assert_int(painted).is_equal(from + Crew.COUNT)  # (three, no more: rule 1)
	assert_str(str(Game.makers.painter.asked[from]["prompt"])).contains("Ansel").contains("portrait of A sturdy person of middle years, alone").not_contains("singing pipes")  # (the person and their looks, not the ship)
	for i in Crew.COUNT:
		assert_bool(FileAccess.file_exists(str(stage.people[i]["portrait"]))).is_true()
		assert_bool(stage.cards[i]["face"].picture.visible).is_true()
	assert_str(str(stage.people[0]["portrait"])).contains("/test/")  # (a test run's own folder, never the player's yard)
	stage.cards[1]["name"].text = "Old Marrow"
	stage.cards[1]["name"].text_changed.emit("Old Marrow")  # (typed over: a new portrait once the typing's done)
	assert_bool(Portrait.due(stage.people[1])).is_true()
	assert_bool(stage.crew()[1].has("portrait")).is_false()  # (the old face never goes with the ship)
	stage.cards[1]["name"].text_submitted.emit("Old Marrow")
	await _until(func() -> bool: return not stage.painting())
	assert_int(Game.makers.painter.asked.size()).is_equal(painted + 1)
	assert_str(str(Game.makers.painter.asked[-1]["prompt"])).contains("Old Marrow")
	stage.cards[0]["looks"].text = "A small brass automaton"
	stage.cards[0]["looks"].text_changed.emit("A small brass automaton")  # (their looks typed over: painted again from them)
	stage.cards[0]["looks"].text_submitted.emit("A small brass automaton")
	await _until(func() -> bool: return not stage.painting())
	assert_str(str(Game.makers.painter.asked[-1]["prompt"])).contains("portrait of A small brass automaton, alone").contains("Ansel")
	painted += 1
	stage.cards[2]["again"].pressed.emit()  # (someone else: their own face)
	await _until(func() -> bool: return not stage.busy() and not stage.painting())
	assert_str(str(Game.makers.painter.asked[-1]["prompt"])).contains("Fenn")
	yard.strip.go_to_crew()  # (opened again with nothing changed: nothing painted again)
	await get_tree().process_frame
	assert_int(Game.makers.painter.asked.size()).is_equal(painted + 2)
	var game := Game.new_game(yard.ship_from_fields(), 21)
	Yard.keep_made(game)
	for person: Dictionary in game["ship"]["crew"]:
		assert_str(str(person["portrait"])).contains(SaveStore.made_folder(str(game["id"])))  # (kept beside the journey's save)
		assert_bool(Portrait.due(person)).is_false()


func test_in_flight_the_faces_kept_are_shown_and_none_is_ever_painted() -> void:
	var ship := SHIP.duplicate(true)
	ship["crew"] = [
		{"id": "c1", "dept": "engineering", "manner": "grumpy", "thing": "home", "name": "Mara Hush", "about": "Sleeps beside the pipes."},
		{"id": "c2", "dept": "the galley", "manner": "blunt", "thing": "luck and omens", "name": "Old Marrow", "about": "Feeds everyone."},
	]
	var file := FOLDER.path_join("a_face.png")
	DirAccess.make_dir_recursive_absolute(FOLDER)
	Image.create(8, 8, false, Image.FORMAT_RGB8).save_png(file)
	Portrait.kept(ship["crew"][0], file, Portrait.words(ship["crew"][0]))  # (the first painted in the yard; the second's painter failed there)
	var game := Game.new_game(ship, 22)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	await _until(func() -> bool: return not Game.system_writer.busy() and not Game.makers.busy())
	var earlier: int = Game.makers.painter.asked.size()
	Game.chatter.on = true
	await _until(func() -> bool: return Game.chatter.kept.size() == 2)
	Game.chatter.post("c1", "Who took my mug?")
	Game.chatter.post("c2", "Not me.")
	Game.chatter.post(Crew.SHIP, "Nobody took your mug.")
	await get_tree().process_frame
	assert_bool((view.channel.rows.get_child(0).find_child("Face", true, false) as Face).picture.visible).is_true()  # (their face, as the yard painted it)
	assert_bool((view.channel.rows.get_child(1).find_child("Face", true, false) as Face).letter.visible).is_true()  # (none kept: the stand-in, for good)
	assert_bool((view.channel.rows.get_child(2).find_child("Face", true, false) as Face).letter.visible).is_true()  # (the ship's AI: its own picture, none here)
	view.ship_panel.show_ship(game["ship"])
	assert_bool((view.ship_panel.find_child("Face_c1", true, false) as Face).picture.visible).is_true()
	assert_bool((view.ship_panel.find_child("Face_c2", true, false) as Face).letter.visible).is_true()
	for i in 60:
		await get_tree().process_frame
	assert_int(Game.makers.painter.asked.size()).is_equal(earlier)  # (nothing painted in flight)
	assert_bool(game["ship"]["crew"][1].has("portrait")).is_false()
	assert_bool(game["ship"]["crew"][1].has("portrait_asks")).is_false()
	DirAccess.remove_absolute(file)


func _until(done: Callable) -> void:
	for i in 1200:
		if done.call():
			return
		await get_tree().process_frame
