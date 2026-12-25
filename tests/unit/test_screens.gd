extends GdUnitTestSuite
## The screens, headless: the title screen's lists and deleting with two clicks; the yard's fields
## into a ship; and a system built from the open game, flown about by the system map, and saved on
## arrival. (Moving between screens isn't tested here: it's Godot changing scenes.)

const SaveStore = preload("res://scripts/save/save_store.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")

const FOLDER := "user://test_screen_saves/"


func before_test() -> void:
	SaveStore.folder = FOLDER
	_clear()
	Game.current = {}


func after_test() -> void:
	Game.system_writer.stop()  # (a system view starts its words: stopped, so nothing runs on into the next test)
	Game.makers.stop()
	_clear()
	SaveStore.folder = SaveStore.home  # (the test run's own: Game.use_test_folders)
	Game.current = {}
	get_tree().paused = false


func _clear() -> void:
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))


func _saved(ship_name: String, game_seed: int) -> Dictionary:
	var galaxy := Galaxy.make(game_seed)
	var game := SaveStore.new_game({"name": ship_name}, galaxy, Galaxy.start(galaxy))
	game["id"] = "%s-%d" % [ship_name.to_lower(), game_seed]
	SaveStore.save_game(game)
	return game


func _scene(path: String) -> Node:
	var scene: Node = auto_free(load(path).instantiate())
	add_child(scene)
	return scene


func test_the_title_screen_says_when_there_are_no_games() -> void:
	var title := _scene("res://scenes/title.tscn")
	assert_object(title.find_child("NoGames", true, false)).is_not_null()
	assert_bool(title.all_button.visible).is_false()


func test_the_title_screen_lists_the_latest_games_and_all_of_them() -> void:
	for i in 7:
		_saved("Ship%d" % i, i)
	var title := _scene("res://scenes/title.tscn")
	assert_int(title.recent.get_child_count()).is_equal(5)
	assert_str(title.all_button.text).is_equal("All journeys (7) ▸")
	title.show_all(true)
	await get_tree().process_frame
	assert_int(title.all_list.get_child_count()).is_equal(7)
	assert_bool(title.recent.visible).is_false()
	title.show_all(false)
	assert_bool(title.recent.visible).is_true()


func test_deleting_a_game_takes_two_clicks() -> void:
	var game := _saved("Doomed", 1)
	var title := _scene("res://scenes/title.tscn")
	title.show_all(true)
	await get_tree().process_frame
	var delete: Button = title.all_list.get_child(0).find_child("Delete", true, false)
	delete.pressed.emit()
	assert_str(delete.text).is_equal("Delete for good?")
	assert_dict(SaveStore.load_game(str(game["id"]))).is_not_empty()
	delete.pressed.emit()
	assert_dict(SaveStore.load_game(str(game["id"]))).is_empty()


func test_each_ship_to_start_from_fills_the_yard_in_one_choice_the_players_to_change() -> void:
	var yard := _scene("res://scenes/yard.tscn")
	var start: OptionButton = yard.find_child("StartFrom", true, false)
	var ships: Array = preload("res://scripts/ship/starting_ships.gd").SHIPS
	assert_int(ships.size()).is_equal(6)
	assert_int(start.item_count).is_equal(8)  # (its own name first, not a ship; a random ship last)
	for i in ships.size():
		start.select(i + 1)
		start.item_selected.emit(i + 1)
		var ship: Dictionary = yard.ship_from_fields()
		assert_str(ship["name"]).is_equal(str(ships[i]["name"]))
		assert_str(ship["description"]).is_equal(str(ships[i]["description"]))
		assert_str(ship["sheet"]["hum"]).is_equal(str(ships[i]["hum"]))
		assert_str(ship["sheet"]["keynote"]["cost"]).is_equal(str(ships[i]["keynote"][1]))
		assert_bool(yard.launch.disabled).is_false()
		assert_int(start.selected).is_equal(0)  # (ready to choose again)
	yard.description.text = "Pearl, but gold."
	assert_str(yard.ship_from_fields()["description"]).is_equal("Pearl, but gold.")  # (the player's to change)


func test_the_yard_makes_a_ship_from_its_fields() -> void:
	var yard := _scene("res://scenes/yard.tscn")
	assert_bool(yard.launch.disabled).is_false()  # it starts as the example ship, ready to launch
	assert_str(yard.ship_from_fields()["name"]).is_equal("The Patient Whaler")
	yard.find_child("ClearAll", true, false).pressed.emit()
	assert_bool(yard.launch.disabled).is_true()  # no name now
	yard.name_field.text = "  The Patient Whaler "
	yard.name_field.text_changed.emit(yard.name_field.text)
	assert_bool(yard.launch.disabled).is_false()
	yard.description.text = "An old whaler, refitted."
	yard.fields["hum"].text = "Low, with a groan"
	yard.keynote.text = "A greenhouse"
	yard.keynote_cost.text = "it needs sunlight"
	var ship: Dictionary = yard.ship_from_fields()
	assert_str(ship["name"]).is_equal("The Patient Whaler")
	assert_str(ship["description"]).is_equal("An old whaler, refitted.")
	assert_str(ship["sheet"]["hum"]).is_equal("Low, with a groan")
	assert_bool(ship["sheet"].has("looks")).is_false()  # (Describe it says how it looks)
	assert_dict(ship["sheet"]["keynote"]).is_equal({"what": "A greenhouse", "cost": "it needs sunlight"})
	assert_array(ship["resonances"]).is_empty()


func test_a_new_game_is_saved_at_once() -> void:
	var game := Game.new_game({"name": "Moth"}, 5)
	assert_dict(SaveStore.load_game(str(game["id"]))).is_not_empty()
	assert_int(int(game["seed"])).is_equal(5)


func test_the_system_is_built_from_the_open_game() -> void:
	Game.new_game({"name": "Moth"}, 5)
	var sys := Game.system()
	var view := _scene("res://scenes/system.tscn")
	assert_object(view.find_child("Star", false, false)).is_not_null()
	for planet in sys["planets"]:
		assert_object(view.find_child(str(planet["id"]), false, false)).is_not_null()
	for hole in sys["wormholes"]:
		assert_object(view.find_child(str(hole["id"]), false, false)).is_not_null()
	assert_vector(view.ship.position).is_equal_approx(view.parked_at("p1"), Vector3.ONE * 0.2)


func test_the_system_map_sends_the_ship_and_it_arrives_and_is_saved() -> void:
	var game := Game.new_game({"name": "Moth"}, 5)
	var view := _scene("res://scenes/system.tscn")
	var target := "p2"
	view.system_map.size = Vector2(1600, 900)
	view._show_map(view.system_map, true)
	var spot: Vector2 = view.system_map.to_screen(Galaxy.place(view.system, target)["position"])
	assert_str(view.system_map.place_at(spot)).is_equal(target)
	view.system_map.picked.emit(target)
	assert_bool(view.system_map.visible).is_false()
	assert_object(view.trip).is_not_null()
	var seconds: float = view.trip.seconds
	for i in int(seconds * 10) + 2:
		view._process(0.1)
	assert_object(view.trip).is_null()
	assert_str(str(SaveStore.load_game(str(game["id"]))["where"]["at"])).is_equal(target)
	assert_str(view.toast.text).contains("Arrived at")


func test_flying_to_a_wormhole_finds_it_open_to_jump() -> void:
	Game.new_game({"name": "Moth"}, 5)
	var view := _scene("res://scenes/system.tscn")
	view.fly_to("w1")
	for i in 200:
		view._process(0.1)
	assert_str(view.toast.text).contains("is open")
	assert_bool(view.jump_button.visible).is_true()


func test_the_galaxy_map_shows_home_and_its_blanks() -> void:
	Game.new_game({"name": "Moth"}, 5)
	var view := _scene("res://scenes/system.tscn")
	view.galaxy_map.size = Vector2(1600, 900)
	view._show_map(view.galaxy_map, true)
	assert_bool(view.galaxy_map.visible).is_true()
	assert_str(view.galaxy_map.system_at(view.galaxy_map.to_screen("s0"))).is_equal("s0")
	var hole: Dictionary = view.system["wormholes"][0]
	assert_str(view.galaxy_map.system_at(view.galaxy_map.blank_for("s0", hole))).is_equal("")  # a blank: nothing to pick
