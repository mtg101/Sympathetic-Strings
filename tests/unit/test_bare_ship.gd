extends GdUnitTestSuite
# gdlint: disable=max-line-length
## A ship that lacks what the yard makes (a bare {"name": "Moth"}: a maker failed there, or a test's own ship),
## on the fake makers: it opens its system and flies without, and nothing is ever asked or made for it after
## launch (Russell, 26 Dec 2026): no take on the tunnel, no hum, no crew, no portraits, no shape. The yard's own
## ship, the generated hum, every wormhole plain, and only the ship's AI on the channel.

const Chatter = preload("res://scripts/crew/chatter.gd")
const Crew = preload("res://scripts/crew/crew.gd")
const Ideas = preload("res://scripts/crew/ideas.gd")
const Face = preload("res://scripts/crew/face.gd")
const TunnelTake = preload("res://scripts/ship/tunnel_take.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Jump = preload("res://scripts/galaxy/jump.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakeShaper = preload("res://scripts/ai/fake_shaper.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")

const FOLDER := "user://test_bare_ship_saves/"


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


func test_a_bare_ship_opens_its_system_and_nothing_is_asked_or_made_for_it() -> void:
	var words: int = Game.makers.words.asked.size()
	var hums: int = Game.makers.composer.asked.size()
	var pictures: int = Game.makers.painter.asked.size()
	var shapes: int = (Game.makers.shaper as FakeShaper).asked.size()
	var game := Game.new_game({"name": "Moth"}, 9)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	await _until(func() -> bool: return not Game.system_writer.busy() and not Game.makers.busy())
	Game.chatter.on = true
	await _until(func() -> bool: return Game.chatter.kept.size() == 2)  # (the channel still talks: the ship's AI alone)
	for burst: Array in Game.chatter.kept:
		for message: Dictionary in burst:
			assert_str(str(message["who"])).is_equal(Crew.SHIP)
	Game.chatter.happened("A part of the music is back.")
	await _until(func() -> bool: return game.get("channel", []).size() >= 1)
	assert_str(str(game["channel"][0]["who"])).is_equal(Crew.SHIP)
	for i in 60:
		await get_tree().process_frame
	var ship: Dictionary = game["ship"]
	for made: String in ["tunnel_take", "tunnel_asks", "hum_file", "hum_asks", "crew", "crew_asks", "model"]:
		assert_bool(ship.has(made)).override_failure_message("the bare ship was given %s in flight" % made).is_false()
	var titles: Array = Game.makers.words.asked.slice(words).map(func(q: Dictionary) -> String: return str(q["title"]))
	for title: String in ["tunnel take", "crew", "crew ideas", "crew word"]:
		assert_bool(title in titles).override_failure_message("\"%s\" was asked for a bare ship" % title).is_false()
	var composed: Array = Game.makers.composer.asked.slice(hums).filter(func(ask: Dictionary) -> bool: return str(ask["parts"][0]["part"]) == "hum")
	assert_array(composed).is_empty()  # (the system's theme, never a hum)
	var painted: Array = Game.makers.painter.asked.slice(pictures).filter(func(ask: Dictionary) -> bool: return str(ask["prompt"]).contains("portrait"))
	assert_array(painted).is_empty()
	assert_int((Game.makers.shaper as FakeShaper).asked.size()).is_equal(shapes)
	assert_bool(Game.ship_works.busy()).is_false()
	assert_object(view.ship).is_instanceof(GenericShip)  # (the yard's own ship, solid: not an outline waiting for a shape)
	assert_bool((view.ship as GenericShip).is_outline).is_false()
	assert_str(Game.hum.file).is_empty()  # (the generated hum)
	var galaxy: Dictionary = game["galaxy"]
	var its := Jump.tunnel_look(galaxy, view.system, view.system)
	var taken := TunnelTake.applied(its, ship)
	assert_int(int(taken["opening"])).is_equal(0)  # (every wormhole as it comes)
	assert_bool((taken["colour"] as Color).is_equal_approx(its["colour"])).is_true()
	assert_bool(Ideas.wanted(ship, view.system, str(Trouble.places(view.system)[0]))).is_false()  # (nobody aboard: no ideas offered)
	view.ship_panel.show_ship(ship)  # (the Ship page opens on it: no crew listed, nothing crashes)
	assert_object(view.ship_panel.find_child("Face_c1", true, false)).is_null()
	var row: Node = view.channel.rows.get_child(0)
	assert_bool((row.find_child("Face", true, false) as Face).picture.visible).is_false()  # (the ship's AI: no picture of it either)
	var saved: Dictionary = SaveStore.load_game(str(game["id"]))["ship"]
	assert_bool(saved.has("crew") or saved.has("tunnel_take") or saved.has("hum_file")).is_false()


func _until(done: Callable) -> void:
	for i in 1200:
		if done.call():
			return
		await get_tree().process_frame
