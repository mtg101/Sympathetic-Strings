extends GdUnitTestSuite
## The ship's keynote and resonances: an older ship's features all kept (rule 4), an older save
## upgraded when it's read, and the Ship panel in space showing the yard's picture, the sheet, keynote and
## resonances.

const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SYSTEM := preload("res://scenes/system.tscn")
const YARD := preload("res://scenes/yard.tscn")
const FakePainter = preload("res://scripts/ai/fake_painter.gd")
const FOLDER := "user://test_ship_sheet_saves/"  # (never the player's own saves)

const OLD_SHIP := {"name": "Moth", "sheet": {"looks": "Grey", "features": [
	{"feature": "A greenhouse", "drawback": "it needs sunlight"},
	{"feature": "A harpoon winch", "drawback": "it jams in the cold"},
]}}


func before_test() -> void:
	SaveStore.folder = FOLDER
	Game.current = {}


func after_test() -> void:
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home  # (the test run's own: Game.use_test_folders)
	Game.current = {}


func test_an_older_ships_features_are_all_kept_the_first_as_its_keynote() -> void:
	var ship := ShipSheet.upgrade(OLD_SHIP)
	assert_dict(ShipSheet.keynote(ship)).is_equal({"what": "A greenhouse", "cost": "it needs sunlight"})
	assert_array(ShipSheet.earlier_features(ship)).is_equal([{"feature": "A harpoon winch", "drawback": "it jams in the cold"}])
	assert_bool(ship["sheet"].has("features")).is_false()
	assert_array(ShipSheet.resonances(ship)).is_empty()
	assert_str(ship["sheet"]["looks"]).is_equal("Grey")  # (the rest as it was)


func test_an_up_to_date_ship_is_left_as_it_is() -> void:
	var ship := {"name": "Moth", "sheet": {"keynote": {"what": "A bell", "cost": "it rings"}}, "resonances": [{"what": "A fork"}]}
	assert_dict(ShipSheet.upgrade(ship)).is_equal(ship)


func test_an_older_save_is_upgraded_when_read() -> void:
	var galaxy := Galaxy.make(3)
	var game := SaveStore.new_game(OLD_SHIP, galaxy, Galaxy.start(galaxy))
	game["version"] = 1
	SaveStore.save_game(game)
	var read := SaveStore.load_game(str(game["id"]))
	assert_int(int(read["version"])).is_equal(2)
	assert_str(str(ShipSheet.keynote(read["ship"])["what"])).is_equal("A greenhouse")
	assert_int(ShipSheet.earlier_features(read["ship"]).size()).is_equal(1)


func test_double_edged_in_words() -> void:
	assert_str(ShipSheet.double_edged("A greenhouse", "it needs sunlight")).is_equal("A greenhouse, but it needs sunlight")
	assert_str(ShipSheet.double_edged("A greenhouse", " ")).is_equal("A greenhouse")


func test_the_ship_panel_shows_the_sheet_keynote_and_resonances() -> void:
	var sheet := {"looks": "Grey", "keynote": {"what": "A greenhouse", "cost": "it needs sunlight"}}
	var ship := {"name": "Moth", "description": "Small, brave.", "sheet": sheet, "resonances": []}
	Game.new_game(ship, 5)
	var view: Node = auto_free(SYSTEM.instantiate())
	add_child(view)
	await get_tree().process_frame
	view._show_map(view.ship_panel, true)
	await get_tree().process_frame
	assert_bool(view.ship_panel.visible).is_true()
	assert_bool(view.find_child("Status", true, false).visible).is_false()
	assert_str((view.ship_panel.find_child("ShipName", true, false) as Label).text).is_equal("Moth")
	assert_str((view.ship_panel.find_child("KeynoteLine", true, false) as Label).text).is_equal("A greenhouse, but it needs sunlight")
	assert_object(view.ship_panel.find_child("NoResonances", true, false)).is_not_null()
	view.ship_panel.back.pressed.emit()
	assert_bool(view.ship_panel.visible).is_false()
	assert_bool(view.ship_panel.picture.visible).is_false()  # (no picture: the default ship)


func test_the_ship_panel_shows_the_picture_its_model_was_made_from() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var painted := FOLDER.path_join("picture_2.png")
	var picked := FOLDER.path_join("picture_1.png")
	FakePainter.draw("a ship", 2, "").save_png(painted)
	FakePainter.draw("a ship", 1, "").save_png(picked)
	var ship := {"name": "Moth", "sheet": {}, "resonances": [],
		"model": {"picture": painted, "whole": "", "look": "painted"}, "picture": {"path": picked, "changes": []}}
	assert_str(view_picture(ship)).is_equal(painted)  # (the model's own first)
	ship.erase("model")
	assert_str(view_picture(ship)).is_equal(picked)
	Game.new_game(ship, 5)
	var view: Node = auto_free(SYSTEM.instantiate())
	add_child(view)
	await get_tree().process_frame
	view._show_map(view.ship_panel, true)
	var shown: TextureRect = view.ship_panel.picture
	assert_bool(shown.visible).is_true()
	assert_bool(shown.texture.get_image().get_data() == Image.load_from_file(picked).get_data()).is_true()
	DirAccess.remove_absolute(painted)
	DirAccess.remove_absolute(picked)


static func view_picture(ship: Dictionary) -> String:
	return (load("res://scripts/system/ship_panel.gd") as GDScript).picture_path(ship)


func test_the_keynote_is_explained_on_hover_wherever_it_appears() -> void:
	var yard: Node = auto_free(YARD.instantiate())
	add_child(yard)
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	await get_tree().process_frame
	assert_str(yard.keynote.tooltip_text).is_equal(ShipSheet.KEYNOTE_HELP)
	assert_str(yard.keynote_cost.tooltip_text).is_equal(ShipSheet.KEYNOTE_HELP)
	var explained := yard.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text == yard.KEYNOTE_NOTE)
	assert_int(explained.size()).is_equal(1)  # (explained on the screen too, where it's first met)
	var sheet := {"keynote": {"what": "Whale-song pipes", "cost": "only sad songs"}}
	Game.new_game({"name": "Moth", "sheet": sheet, "resonances": []}, 5)
	var view: Node = auto_free(SYSTEM.instantiate())
	add_child(view)
	await get_tree().process_frame
	view._show_map(view.ship_panel, true)
	var line: Label = view.ship_panel.find_child("KeynoteLine", true, false)
	assert_str(line.tooltip_text).is_equal(ShipSheet.KEYNOTE_HELP)
	assert_int(line.mouse_filter).is_equal(Control.MOUSE_FILTER_STOP)


func test_an_oddly_kept_older_feature_is_still_kept_as_its_words() -> void:
	var ship := ShipSheet.upgrade({"sheet": {"features": ["A bell", {"feature": "A fork", "drawback": "it hums"}]}})
	assert_str(str(ShipSheet.keynote(ship)["what"])).is_equal("A bell")
	assert_array(ShipSheet.earlier_features(ship)).is_equal([{"feature": "A fork", "drawback": "it hums"}])
