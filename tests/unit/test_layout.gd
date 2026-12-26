extends GdUnitTestSuite
## Layout, headless: Godot works out every control's size and place even with no window, so each
## screen is checked at the game's own size (1600 by 900) for what a person would see as broken:
## anything sticking off the screen, words wrapped mid-word (a label squeezed to a sliver: the yard's
## "but", 24 Dec), and a field or button grown far taller than it should be.

const FakeTime = preload("res://scripts/ai/fake_time.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")

const SCREEN := Rect2(0, 0, 1600, 900)
const TALL := 80.0  # no one-line field or button should be taller than this (New journey, the biggest, is 70)
const FOLDER := "user://test_layout_saves/"


func before_test() -> void:
	SaveStore.folder = FOLDER
	Game.current = {}


func after_test() -> void:
	FakeTime.scale = 1.0
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home  # (the test run's own: Game.use_test_folders)
	Game.current = {}
	get_tree().paused = false


func _scene(path: String) -> Node:
	var scene: Node = auto_free(load(path).instantiate())
	add_child(scene)
	await get_tree().process_frame
	await get_tree().process_frame  # (the corner panels are placed a frame after they're built)
	return scene


## Everything visible under a node that's on screen and meant to be seen (not the full-screen layers).
static func _shown(root: Node) -> Array:
	var out := []
	for node in root.find_children("*", "Control", true, false):
		var c := node as Control
		if c.is_visible_in_tree() and c.get_global_rect().size.x < SCREEN.size.x - 1 and c.get_global_rect().size.y < SCREEN.size.y - 1:
			out.append(c)
	return out


## Whether a control is partly or wholly out of sight inside something that clips (a scrolling list):
## scrolled away, not broken.
static func _scrolled_away(c: Control, box: Rect2) -> bool:
	var up := c.get_parent()
	while up is Control:
		if (up as Control).clip_contents and not (up as Control).get_global_rect().grow(1.0).encloses(box):
			return true
		up = up.get_parent()
	return false


## What's wrong with a screen's layout, in words ([] if nothing).
static func problems(root: Node) -> Array:
	var found := []
	for c in _shown(root):
		var box: Rect2 = c.get_global_rect()
		if _scrolled_away(c, box):
			continue
		var where := "%s (%s)" % [c.name, c.get_class()]
		if not SCREEN.grow(1.0).encloses(box):
			found.append("%s sticks off the screen: %s" % [where, box])
		if c is Label and (c as Label).autowrap_mode != TextServer.AUTOWRAP_OFF:
			var label := c as Label
			var words := label.text.split(" ", false).size() + label.text.count("\n")
			if label.get_line_count() > maxi(words, 1):
				found.append("%s is squeezed: \"%s\" wraps to %d lines" % [where, label.text.left(30), label.get_line_count()])
		var tile := str(c.name).begins_with("Tunnel_") or str(c.name).begins_with("Travel_")
		var picture: bool = c is Button and ((c as Button).expand_icon or tile)  # (a tile for a picture, a tunnel or a way of travelling is meant to be big)
		if (c is LineEdit or c is Button) and box.size.y > TALL and not c.name.begins_with("Recent") and not picture:
			found.append("%s is %d pixels tall" % [where, box.size.y])
	return found


func test_the_viewport_is_the_games_own_size() -> void:
	assert_vector(get_viewport().get_visible_rect().size).is_equal(SCREEN.size)


func test_the_title_screen_fits() -> void:
	var title: Node = await _scene("res://scenes/title.tscn")
	assert_array(problems(title)).is_empty()


func test_the_title_screen_fits_with_all_games_open() -> void:
	for i in 9:
		var galaxy := Galaxy.make(i)
		var game := SaveStore.new_game({"name": "Ship %d" % i, "description": "A long description of a ship. ".repeat(6)}, galaxy, Galaxy.start(galaxy))
		game["id"] = "ship-%d" % i
		SaveStore.save_game(game)
	var title: Node = await _scene("res://scenes/title.tscn")
	title.show_all(true)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_array(problems(title)).is_empty()


func test_the_yard_fits_with_every_field_in_view() -> void:
	var yard: Node = await _scene("res://scenes/yard.tscn")
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	assert_array(problems(yard)).is_empty()
	for field in [yard.keynote, yard.keynote_cost, yard.name_field, yard.launch]:
		assert_float((field as Control).get_global_rect().size.y).is_less(TALL)


func test_the_yard_fits_at_each_stage_of_the_builder() -> void:
	var yard: Node = await _scene("res://scenes/yard.tscn")
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	assert_array(problems(yard)).is_empty()  # (the words alone, before crafting)
	assert_bool(yard.strip.visible).is_false()
	yard.mode = "crafting"  # (the words folded into the ship's page, the strip beside it)
	yard.call("_lay_out")
	yard.call("_show_page")
	for stage in ["pictures", "shape", "look", "engines", "hum", "movement", "wormhole", "crew"]:
		yard.strip.stage = stage
		yard.strip.call("_show_stage")
		await get_tree().process_frame
		await get_tree().process_frame
		assert_array(problems(yard)).is_empty()
		assert_float(yard.strip.get_global_rect().position.y).is_greater(SCREEN.size.y * 0.45)  # (under the ship, not over it)


func test_the_question_on_launching_early_fits() -> void:
	FakeTime.scale = 0.0  # (its opening ship written at once)
	var yard: Node = await _scene("res://scenes/yard.tscn")
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	yard.ask_launch()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_object(yard.launch_check).is_not_null()
	assert_array(problems(yard)).is_empty()


func test_the_system_screen_fits() -> void:
	Game.new_game({"name": "Moth"}, 5)
	var view: Node = await _scene("res://scenes/system.tscn")
	assert_array(problems(view)).is_empty()
	view.menu.open()
	await get_tree().process_frame
	assert_array(problems(view)).is_empty()


func test_the_maps_fit() -> void:
	Game.new_game({"name": "Moth"}, 5)
	var view: Node = await _scene("res://scenes/system.tscn")
	for which: Control in [view.system_map, view.galaxy_map]:
		view._show_map(which, true)
		await get_tree().process_frame
		assert_array(problems(view)).is_empty()
		view._show_map(which, false)


func test_each_map_has_a_back_button_in_its_top_right_corner() -> void:
	Game.new_game({"name": "Moth"}, 5)
	var view: Node = await _scene("res://scenes/system.tscn")
	for which: Control in [view.system_map, view.galaxy_map]:
		view._show_map(which, true)
		await get_tree().process_frame
		var box: Rect2 = which.back.get_global_rect()
		assert_float(box.end.x).is_greater(SCREEN.size.x - 100)
		assert_float(box.position.y).is_less(100)
		which.back.pressed.emit()
		assert_bool(which.visible).is_false()


func test_an_open_map_hides_the_status_panel_under_its_title() -> void:
	Game.new_game({"name": "Moth"}, 5)
	var view: Node = await _scene("res://scenes/system.tscn")
	var status: Control = view.find_child("Status", true, false)
	view._show_map(view.system_map, true)
	assert_bool(status.visible).is_false()
	view._show_map(null, false)
	assert_bool(status.visible).is_true()


func test_the_options_page_fits() -> void:
	Game.new_game({"name": "Moth"}, 5)
	var view: Node = await _scene("res://scenes/system.tscn")
	view.menu.open()
	view.menu.show_options(true)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_array(problems(view)).is_empty()


func test_the_ship_panel_fits() -> void:
	var words := "An old whaling ship, refitted for the stars. It grumbles about everything, but it would never leave you behind."
	Game.new_game({"name": "The Patient Whaler", "description": words,
		"sheet": {"looks": "A converted whaler, patched copper and green glass",
			"keynote": {"what": "Whale-song pipes that can sing a lost part back", "cost": "they only know sad songs"}},
		"resonances": [{"what": "A tuning fork from a broken bell", "cost": "it rings when you lie", "from": "Vela"}],
		"picture": {"path": "user://test_layout_ship.png", "changes": []}}, 5)
	(load("res://scripts/ai/fake_painter.gd") as GDScript).draw("a whaler", 1, "").save_png("user://test_layout_ship.png")
	var view: Node = await _scene("res://scenes/system.tscn")
	view._show_map(view.ship_panel, true)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_bool(view.ship_panel.picture.visible).is_true()  # (the page fits with its picture beside it)
	assert_array(problems(view)).is_empty()
	DirAccess.remove_absolute("user://test_layout_ship.png")
