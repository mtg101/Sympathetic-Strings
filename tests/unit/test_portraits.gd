extends GdUnitTestSuite
# gdlint: disable=max-line-length
## The crew's portraits (crew/portrait.gd, crew/face.gd, yard/crew_stage.gd, crew/chatterer.gd), on the fake painter:
## what one's painted from (the person's name, department and line, the captain's Crew line and the ship's own
## words, as written, in code's frame); one due again when its person's typed over, tried only so often; the
## yard's Crew step paints the three one at a time behind a stand-in, and they go with the ship beside its save;
## a ship launched without them gets them in flight, shown on the channel and the Ship panel.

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
	var plain: Dictionary = Crew.plain([card])[0]
	assert_str(str(Portrait.ask({"name": "X", "description": "A ship."}, plain)["prompt"])).contains("someone, the head of the galley").not_contains("The crew, in")
	assert_str(Portrait.initial(plain)).is_equal("G")  # (known by their department: its letter)
	assert_str(Portrait.initial(card)).is_equal("O")
	assert_str(Portrait.file(card)).is_equal("portrait_c2.png")
	assert_bool(Portrait.due(card)).is_true()
	assert_int(Portrait.next([card])).is_equal(0)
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
	assert_bool(Portrait.settled(card).has("portrait_asks")).is_false()  # (in flight its tries start again)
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
	assert_str(str(Game.makers.painter.asked[from]["prompt"])).contains("Ansel").not_contains("singing pipes")  # (the person, not the ship)
	for i in Crew.COUNT:
		assert_bool(FileAccess.file_exists(str(stage.people[i]["portrait"]))).is_true()
		assert_bool(stage.cards[i]["face"].picture.visible).is_true()
	assert_str(str(stage.people[0]["portrait"])).contains("/test/")  # (a test run's own folder, never the player's yard)
	stage.cards[1]["name"].text = "Old Marrow"
	stage.cards[1]["name"].text_changed.emit("Old Marrow")  # (typed over: a new portrait once the typing's done)
	assert_bool(Portrait.due(stage.people[1])).is_true()
	assert_bool(stage.crew()[1].has("portrait")).is_false()  # (launched now, the old face stays behind)
	stage.cards[1]["name"].text_submitted.emit("Old Marrow")
	await _until(func() -> bool: return not stage.painting())
	assert_int(Game.makers.painter.asked.size()).is_equal(painted + 1)
	assert_str(str(Game.makers.painter.asked[-1]["prompt"])).contains("Old Marrow")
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


func test_a_ship_launched_without_them_gets_its_portraits_in_flight_on_the_channel_and_ship_panel() -> void:
	var game := Game.new_game(SHIP, 22)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	await _until(func() -> bool: return not Game.system_writer.busy() and not Game.makers.busy())
	var earlier: int = Game.makers.painter.asked.size()
	Game.chatter.on = true
	await _until(func() -> bool: return game["ship"].has("crew"))
	Game.chatter.post("c1", "Who took my mug?")
	await get_tree().process_frame
	var row: Node = view.channel.rows.get_child(0)
	assert_bool((row.find_child("Face", true, false) as Face).letter.visible).is_true()  # (a stand-in first)
	await _until(func() -> bool: return Portrait.next(game["ship"]["crew"]) < 0)
	assert_int(Game.chatter.kept.size()).is_equal(2)  # (the talk made ready first, while the words model had the card)
	assert_int(Game.makers.painter.asked.size()).is_equal(earlier + Crew.COUNT)
	for person: Dictionary in game["ship"]["crew"]:
		assert_str(str(person["portrait"])).contains(SaveStore.made_folder(str(game["id"])))
		assert_bool(FileAccess.file_exists(str(person["portrait"]))).is_true()
	await get_tree().process_frame
	row = view.channel.rows.get_child(0)
	assert_bool((row.find_child("Face", true, false) as Face).picture.visible).is_true()  # (their face, now it's painted)
	Game.chatter.post(Crew.SHIP, "Nobody took your mug.")
	await get_tree().process_frame
	assert_bool((view.channel.rows.get_child(1).find_child("Face", true, false) as Face).letter.visible).is_true()  # (the ship's AI: its own picture, none here)
	view.ship_panel.show_ship(game["ship"])
	assert_bool((view.ship_panel.find_child("Face_c1", true, false) as Face).picture.visible).is_true()
	for i in 60:
		await get_tree().process_frame
	assert_int(Game.makers.painter.asked.size()).is_equal(earlier + Crew.COUNT)  # (painted once: nothing more asked)
	assert_bool(SaveStore.load_game(str(game["id"]))["ship"]["crew"][0].has("portrait")).is_true()  # (kept in the save)


func _until(done: Callable) -> void:
	for i in 1200:
		if done.call():
			return
		await get_tree().process_frame
