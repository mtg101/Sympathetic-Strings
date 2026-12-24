extends GdUnitTestSuite
## Saving games: written and read back whole, listed newest first, safe against a crash mid-save,
## and deleted with what was made for them.

const SaveStore = preload("res://scripts/save/save_store.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")

const FOLDER := "user://test_saves/"


func before_test() -> void:
	SaveStore.folder = FOLDER
	_clear()


func after_test() -> void:
	_clear()
	SaveStore.folder = SaveStore.home  # (the test run's own: Game.use_test_folders)


func _clear() -> void:
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	if DirAccess.dir_exists_absolute(FOLDER):
		for file_name in DirAccess.get_files_at(FOLDER):
			DirAccess.remove_absolute(FOLDER.path_join(file_name))


func _game(ship_name: String, game_seed := 7) -> Dictionary:
	var galaxy := Galaxy.make(game_seed)
	return SaveStore.new_game({"name": ship_name, "description": "Old and loyal."}, galaxy, Galaxy.start(galaxy))


func test_a_game_is_saved_and_read_back_whole() -> void:
	var game := _game("The Patient Whaler")
	assert_int(SaveStore.save_game(game)).is_equal(OK)
	var back := SaveStore.load_game(str(game["id"]))
	assert_str(str(back["ship"]["name"])).is_equal("The Patient Whaler")
	assert_str(str(back["ship"]["description"])).is_equal("Old and loyal.")
	assert_int(int(back["seed"])).is_equal(7)
	assert_int(int(back["version"])).is_equal(SaveStore.VERSION)
	assert_dict(back["where"]).is_equal({"system": "s0", "at": "p1"})


func test_ids_come_from_the_ships_name() -> void:
	assert_str(SaveStore.make_id("The Patient Whaler!", 100)).is_equal("the-patient-whaler-100")
	assert_str(SaveStore.make_id("???", 5)).is_equal("ship-5")


func test_games_are_listed_most_recently_played_first() -> void:
	var older := _game("Older")
	var newer := _game("Newer")
	SaveStore.save_game(older)
	SaveStore.save_game(newer)
	older["last_played"] = 10
	newer["last_played"] = 20
	for game in [older, newer]:  # (written straight, keeping the times set here)
		var file := FileAccess.open(FOLDER.path_join(str(game["id"]) + ".json"), FileAccess.WRITE)
		file.store_string(JSON.stringify(game))
		file.close()
	var names := SaveStore.list_games().map(func(g: Dictionary) -> String: return str(g["ship"]["name"]))
	assert_array(names).is_equal(["Newer", "Older"])


func test_a_save_left_half_written_is_still_loaded() -> void:
	var game := _game("Crashed")
	SaveStore.save_game(game)
	var path := FOLDER.path_join(str(game["id"]) + ".json")
	DirAccess.rename_absolute(path, path + ".tmp")  # (as if the swap never happened)
	assert_str(str(SaveStore.load_game(str(game["id"]))["ship"]["name"])).is_equal("Crashed")
	assert_int(SaveStore.list_games().size()).is_equal(1)


func test_an_unreadable_file_is_skipped() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var file := FileAccess.open(FOLDER.path_join("broken.json"), FileAccess.WRITE)
	file.store_string("{not json")
	file.close()
	SaveStore.save_game(_game("Fine"))
	assert_int(SaveStore.list_games().size()).is_equal(1)
	DirAccess.remove_absolute(FOLDER.path_join("broken.json"))


func test_deleting_a_game_takes_what_was_made_for_it_too() -> void:
	var game := _game("Gone")
	SaveStore.save_game(game)
	var made := SaveStore.made_folder(str(game["id"]))
	DirAccess.make_dir_recursive_absolute(made.path_join("themes"))
	var file := FileAccess.open(made.path_join("themes/home.txt"), FileAccess.WRITE)
	file.store_string("a theme")
	file.close()
	assert_bool(SaveStore.delete_game(str(game["id"]))).is_true()
	assert_dict(SaveStore.load_game(str(game["id"]))).is_empty()
	assert_bool(DirAccess.dir_exists_absolute(made)).is_false()


func test_deleting_never_reaches_outside_the_saves() -> void:
	assert_bool(SaveStore.delete_game("../settings")).is_false()
	assert_bool(SaveStore.delete_game("")).is_false()


func test_a_test_run_never_touches_the_players_own_folders() -> void:
	# (a test run while Russell played deleted his yard's pictures, 24 Dec: the game and the tests share user://)
	assert_bool(Game.under_test()).is_true()
	assert_str(SaveStore.home).starts_with("user://test/")
	assert_str(preload("res://scripts/yard/pictures_stage.gd").home).starts_with("user://test/")
	assert_str(preload("res://scripts/settings.gd").kept_file()).starts_with("user://test/")
