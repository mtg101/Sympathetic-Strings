extends GdUnitTestSuite
## The yard's shape stage (ship_works.gd, made_ship.gd, shape_stage.gd), on the fake shaper: the whole
## shape alone (TripoSR's rough one left the yard, 24 Dec); the same painting not shaped twice, a new one
## stopping the old; the picked picture shown large while it's made, then the ship; three looks drawn by
## code; new words let the model go; in flight a ship flies its whole model, or the yard's own ship with
## none, and nothing's ever shaped there.

const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakeWords = preload("res://scripts/ai/fake_words.gd")
const FakePainter = preload("res://scripts/ai/fake_painter.gd")
const FakeShaper = preload("res://scripts/ai/fake_shaper.gd")
const MadeShip = preload("res://scripts/ship/made_ship.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const Shaper = preload("res://scripts/ai/shaper.gd")
const ShipMoves = preload("res://scripts/ship/ship_moves.gd")
const ShipLooks = preload("res://scripts/ship/ship_looks.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const YARD := preload("res://scenes/yard.tscn")
const SYSTEM := preload("res://scenes/system.tscn")
const FOLDER := "user://test_shape/"
const SAVES := "user://test_shape_saves/"  # (never the player's own saves)

var yard: Node


func before_test() -> void:
	FakeTime.scale = 0.0
	FakeTime.overrides = {}
	FakeWords.scripted = []
	SaveStore.folder = SAVES
	Game.current = {}
	yard = auto_free(YARD.instantiate())
	add_child(yard)
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	yard.strip.pictures.folder = FOLDER


func after_test() -> void:
	FakeTime.scale = 1.0
	FakeTime.overrides = {}
	Game.ship_works.stop()
	Game.makers.stop()
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home  # (the test run's own: Game.use_test_folders)
	Game.current = {}
	for file in DirAccess.get_files_at(FOLDER):
		DirAccess.remove_absolute(FOLDER.path_join(file))
	DirAccess.remove_absolute(FOLDER)


func test_the_ship_works_makes_the_whole_shape_alone() -> void:
	var picture := _a_picture()
	var made: Array = []
	Game.ship_works.shaped.connect(func(stage: String, path: String) -> void: made.append([stage, path]))
	Game.ship_works.make(picture, FOLDER, "one")
	await _until(func() -> bool: return Game.ship_works.whole != "")
	assert_array(made).is_equal([[Shaper.WHOLE, FOLDER + "whole.glb"]])
	assert_bool(FileAccess.file_exists(FOLDER + "rough.glb")).is_false()
	assert_bool(FileAccess.file_exists(Game.ship_works.whole)).is_true()


func test_the_same_painting_isnt_shaped_twice_a_new_one_stops_the_old() -> void:
	var picture := _a_picture()
	var shaper := Game.makers.shaper as FakeShaper
	Game.ship_works.make(picture, FOLDER, "one")
	await _until(func() -> bool: return Game.ship_works.whole != "")
	var asked: int = shaper.asked.size()
	Game.ship_works.make(picture, FOLDER, "one")
	assert_int(shaper.asked.size()).is_equal(asked)
	assert_str(Game.ship_works.whole).is_not_empty()
	Game.ship_works.make(picture, FOLDER, "two")  # (the picture painted again)
	assert_str(Game.ship_works.whole).is_empty()
	await _until(func() -> bool: return Game.ship_works.whole != "")
	assert_int(shaper.asked.size()).is_equal(asked + 1)


func test_the_yard_shows_the_whole_shape_in_its_look() -> void:
	await _to_shape()
	await _until(func() -> bool: return Game.ship_works.whole != "")
	assert_object(yard.ship).is_instanceof(MadeShip)
	assert_str((yard.ship as MadeShip).path).is_equal(Game.ship_works.whole)
	assert_float((yard.ship as MadeShip).length()).is_equal_approx(MadeShip.LENGTH, 0.01)
	yard.find_child("ToLook", true, false).pressed.emit()
	assert_str(yard.strip.stage).is_equal("look")
	var mesh: MeshInstance3D = yard.ship.find_children("*", "MeshInstance3D", true, false)[0]
	assert_object(mesh.material_override).is_null()  # (as painted and clean: the model's own)
	await _until(func() -> bool: return not yard.strip.looks.busy())  # (the storyteller chose first: as painted, on the fake)
	assert_object(mesh.material_override).is_null()
	var looks: Node = yard.strip.looks
	looks.sliders["metal"].value = 1.0  # (the sliders dragged: the player's own)
	looks.sliders["wear"].value = 0.8
	looks.kind_buttons["rust"].pressed.emit()
	looks.sliders["glow"].value = 0.6
	var dressed := mesh.material_override as ShaderMaterial
	assert_object(dressed).is_not_null()
	assert_float(float(dressed.get_shader_parameter("metal"))).is_equal(1.0)
	assert_float(float(dressed.get_shader_parameter("wear"))).is_equal_approx(0.8, 0.001)
	assert_int(int(dressed.get_shader_parameter("wear_kind"))).is_equal(1)  # (rust)
	assert_int(int(dressed.get_shader_parameter("glow_kind"))).is_equal(7)  # (the slider's glow)
	assert_str(yard.ship_from_fields()["model"]["look"]).is_equal("sliders:0.3:1.0:0.5:0.5:0.5:0.8:0.6,rust,%s" % ShipLooks.PALE.to_html(false))
	for id: String in looks.sliders:
		looks.sliders[id].value = float(ShipLooks.plain_dials()[ShipLooks.DIALS.map(func(d: Dictionary) -> String: return d["id"]).find(id)])
	assert_object(mesh.material_override).is_null()
	assert_str(yard.ship_from_fields()["model"]["look"]).is_equal("painted,clean")


func test_a_look_picked_while_the_shape_is_made_is_worn_the_moment_it_comes() -> void:
	FakeTime.overrides = {"whole": 0.4}
	await _to_shape()
	yard.find_child("ToLook", true, false).pressed.emit()
	yard.strip.looks.sliders["shine"].value = 1.0
	assert_bool(yard.preview.visible).is_true()  # (the picture still shown, at the look stage too)
	await _until(func() -> bool: return yard.ship is MadeShip)
	await get_tree().process_frame
	assert_str((yard.ship as MadeShip).look).starts_with("sliders:1.0:")
	assert_bool(yard.preview.visible).is_false()
	var mesh: MeshInstance3D = yard.ship.find_children("*", "MeshInstance3D", true, false)[0]
	assert_float(float((mesh.material_override as ShaderMaterial).get_shader_parameter("coat"))).is_equal(1.0)


func test_back_to_the_pictures_keeps_the_model_new_words_let_it_go() -> void:
	await _to_shape()
	await _until(func() -> bool: return yard.ship is MadeShip)
	yard.find_child("ToPicturesBack", true, false).pressed.emit()
	assert_object(yard.ship).is_instanceof(MadeShip)
	yard.description.text = "A white needle"
	yard.find_child("PaintAgain", true, false).pressed.emit()
	assert_object(yard.ship).is_instanceof(GenericShip)
	assert_bool((yard.ship as GenericShip).is_outline).is_true()
	assert_str(Game.ship_works.picture).is_empty()  # (the old picture's model stopped and forgotten)
	assert_bool((yard.find_child("ToShape", true, false) as Button).disabled).is_true()


func test_the_picked_picture_shows_large_while_its_shape_is_made_then_the_ship() -> void:
	FakeTime.overrides = {"whole": 0.4}
	await _to_shape()
	await get_tree().process_frame
	assert_bool(yard.preview.visible).is_true()
	assert_bool(yard.ship.visible).is_false()
	var shown := (yard.preview.texture as ImageTexture).get_image()
	var picked := Image.load_from_file(yard.strip.pictures.paths[yard.strip.pictures.chosen])
	assert_bool(shown.get_data() == picked.get_data()).is_true()
	assert_bool((yard.find_child("ToLook", true, false) as Button).disabled).is_true()  # (its look waits for the finished shape)
	await _until(func() -> bool: return Game.ship_works.whole != "")
	await get_tree().process_frame
	assert_bool(yard.preview.visible).is_false()
	assert_bool(yard.ship.visible).is_true()
	assert_object(yard.ship).is_instanceof(MadeShip)


func test_in_flight_a_ship_flies_its_whole_model_or_the_yards_own_and_nothing_is_shaped() -> void:
	await _to_shape()
	await _until(func() -> bool: return Game.ship_works.whole != "")
	var game := Game.new_game(yard.ship_from_fields(), 3)
	yard.keep_made(game)
	yard.free()
	var asked: int = (Game.makers.shaper as FakeShaper).asked.size()
	var system: Node = auto_free(SYSTEM.instantiate())
	add_child(system)
	var made := SaveStore.made_folder(str(game["id"]))
	assert_object(system.ship).is_instanceof(MadeShip)
	assert_str((system.ship as MadeShip).path).is_equal(made.path_join("whole.glb"))  # (kept beside the save)
	var lacking := [{"name": "Moth"}, {"name": "Moth", "model": {"picture": made.path_join("picture_1.png"), "whole": "", "look": "painted"}},
		{"name": "Moth", "model": {"whole": "user://nowhere.glb"}}]
	for ship: Dictionary in lacking:  # (no shape, its shaper failed in the yard, its file lost: the yard's own ship, solid)
		var flown: Node3D = auto_free(system.make_ship(ship))
		assert_object(flown).is_instanceof(GenericShip)
		assert_bool((flown as GenericShip).is_outline).is_false()
	assert_bool(Game.ship_works.busy()).is_false()
	assert_int((Game.makers.shaper as FakeShaper).asked.size()).is_equal(asked)  # (nothing shaped in flight)


func test_launch_flies_what_the_yard_shows() -> void:
	await _to_shape()
	await _until(func() -> bool: return Game.ship_works.whole != "")
	assert_dict(yard.ship_from_fields()["model"]).is_not_empty()
	yard.find_child("ToPicturesBack", true, false).pressed.emit()
	yard.description.text = "A white needle"
	yard.find_child("PaintAgain", true, false).pressed.emit()
	assert_bool(yard.ship_from_fields().has("model")).is_false()  # (the default shown: the default launched)


func test_shaping_a_different_picture_shows_the_outline_till_its_made() -> void:
	await _to_shape()
	await _until(func() -> bool: return Game.ship_works.whole != "")
	assert_object(yard.ship).is_instanceof(MadeShip)
	FakeTime.overrides = {"whole": 0.4}
	yard.find_child("ToPicturesBack", true, false).pressed.emit()
	yard.strip.pictures.pick(2)
	yard.find_child("ToShape", true, false).pressed.emit()
	assert_object(yard.ship).is_instanceof(GenericShip)  # (the old model gone at once)
	assert_bool((yard.ship as GenericShip).is_outline).is_true()
	assert_bool(yard.preview.visible).is_true()  # (the new picture shown large meanwhile)
	await _until(func() -> bool: return yard.ship is MadeShip)
	assert_str(Game.ship_works.picture).is_equal(yard.strip.pictures.paths[2])


func test_the_working_bar_says_whats_being_made_and_for_how_long() -> void:
	FakeTime.overrides = {"whole": 0.4}
	var bar: Node = yard.strip.working
	for _frame in 3:
		await get_tree().process_frame  # (idle for a few frames: still nothing, no count)
	assert_str(bar.said.text).is_equal("Nothing being made")
	await _to_shape()
	await _until(func() -> bool: return bar.doing == "whole shape")
	assert_str(bar.said.text).starts_with("Making it whole from every side…").ends_with(" s")
	assert_float(bar.bar.modulate.a).is_equal(1.0)
	await _until(func() -> bool: return Game.ship_works.whole != "")
	await get_tree().process_frame
	assert_str(bar.said.text).is_equal("Nothing being made")
	assert_float(bar.bar.modulate.a).is_equal(0.0)


## A picture to shape, painted by the fake.
func _a_picture() -> String:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var path := FOLDER + "picture.png"
	FakePainter.draw("a ship", 1, "").save_png(path)
	return path


## Through the stages to the shape, on the fakes.
func test_how_it_moves_is_its_own_step_its_glow_at_the_back_its_lights_where_measured() -> void:
	await _to_shape()
	await _until(func() -> bool: return yard.ship is MadeShip)
	yard.find_child("ToLook", true, false).pressed.emit()
	yard.find_child("ToEngines", true, false).pressed.emit()
	assert_str(yard.strip.stage).is_equal("engines")
	var made := yard.ship as MadeShip
	assert_bool(made.showing).is_true()  # (it leans back and forth in the yard)
	assert_object(made.engine_glow).is_not_null()  # (blue engines, as it starts)
	assert_float(made.engine_glow.position.z).is_greater(made.length() * 0.4)  # (at its back: +Z, the nose -Z)
	await _until(func() -> bool: return not yard.strip.looks.busy() and not yard.strip.moving.busy())
	yard.strip.moving.light_buttons["running"].pressed.emit()
	assert_int(made.lamps.size()).is_equal(2)
	assert_float(made.lamps[0].position.x).is_less(0.0)  # (red on its left)
	assert_float(made.lamps[1].position.x).is_greater(0.0)
	yard.strip.moving.engine_buttons["none"].pressed.emit()
	yard.strip.moving.bob_sliders["sway"].value = 1.0  # (a slider dragged: how it bobs along, the player's own)
	var flies := str(ShipMoves.read(made.moves)["flies"])
	assert_float(float(ShipMoves.sliders(flies)[3])).is_equal(1.0)
	assert_float(float(ShipMoves.flying(flies)["sway"])).is_equal_approx(ShipMoves.MOST_SWAY, 0.001)
	assert_object(made.engine_glow).is_null()
	assert_str(made.moves).is_equal("%s,none,running" % flies)
	assert_str(yard.ship_from_fields()["model"]["moves"]).is_equal("%s,none,running" % flies)
	yard.strip.moving.engine_buttons["blue"].pressed.emit()
	var guessed: Vector3 = made.engine_glow.position
	var long: float = made.length()
	var wide: float = made.right.x - made.left.x
	(yard.find_child("FacesSlider", true, false) as HSlider).value = -90.0  # (the player's own facing, on a slider: left below nought)
	assert_str(made.moves).is_equal("%s,blue,running,90,," % flies)
	assert_float(made.length()).is_equal_approx(wide, 0.02)  # (a quarter turn: what was its width is its length)
	assert_float(made.right.x - made.left.x).is_equal_approx(long, 0.02)
	assert_float(made.engine_glow.position.z).is_greater(made.length() * 0.4)  # (its engines at the new back)
	assert_str(yard.strip.moving.faces_note.text).is_equal("Turned 90° left")
	yard.find_child("FacesAsMade", true, false).pressed.emit()
	assert_bool(made.engine_glow.position.is_equal_approx(guessed)).is_true()  # (back as the game faced it)
	(yard.find_child("EngineHeight", true, false) as HSlider).value = 0.25  # (the engines put where the player says)
	(yard.find_child("EngineAcross", true, false) as HSlider).value = 0.25
	assert_str(made.moves).is_equal("%s,blue,running,0,0.25,0.25" % flies)
	assert_float(made.engine_glow.position.x).is_greater(guessed.x)
	assert_float(made.engine_glow.position.y).is_greater(guessed.y)
	assert_str(yard.ship_from_fields()["model"]["moves"]).is_equal("%s,blue,running,0,0.25,0.25" % flies)  # (kept with the ship)
	var at_back: float = made.engine_glow.position.z
	(yard.find_child("EngineAlong", true, false) as HSlider).value = 0.0  # (and along its length: half-way to its nose)
	assert_str(made.moves).is_equal("%s,blue,running,0,0.25,0.25,0.0" % flies)
	assert_float(made.engine_glow.position.z).is_less(at_back)
	yard.find_child("EnginesAsMade", true, false).pressed.emit()
	assert_float((yard.find_child("EngineAlong", true, false) as HSlider).value).is_equal(1.0)
	assert_str(made.moves).is_equal("%s,blue,running" % flies)
	assert_bool(made.engine_glow.position.is_equal_approx(guessed)).is_true()
	yard.strip.moving.engine_buttons["red"].pressed.emit()  # (more colours, and a colour of the player's own)
	assert_str(made.moves).is_equal("%s,red,running" % flies)
	yard.strip.moving.own_picked(Color("20e0a0"))
	assert_str(made.moves).is_equal("%s,20e0a0,running" % flies)
	assert_bool((made.engine_glow.find_child("EngineLight", true, false) as OmniLight3D).light_color.is_equal_approx(Color("20e0a0"))).is_true()
	assert_bool((yard.strip.moving.engine_buttons["red"] as Button).button_pressed).is_false()
	yard.strip.moving.style_buttons["twin"].pressed.emit()  # (its engines' style: two plumes side by side)
	assert_str(made.moves).is_equal("%s,20e0a0:twin,running" % flies)
	assert_int(made.engine_glow.find_children("Plume*", "MeshInstance3D", true, false).size()).is_equal(2)
	yard.strip.moving.style_buttons["rings"].pressed.emit()
	assert_int(made.engine_glow.find_children("Plume*", "MeshInstance3D", true, false).size()).is_equal(0)
	assert_int(made.engine_glow.find_children("Ring*", "MeshInstance3D", true, false).size()).is_equal(5)
	assert_object(made.engine_glow.find_child("Sparks", true, false)).is_null()
	made._process(0.1)  # (drawn with thrust without a hitch, whatever the style)
	assert_str(yard.ship_from_fields()["model"]["moves"]).is_equal("%s,20e0a0:rings,running" % flies)  # (kept with the ship)


func test_a_made_ship_banks_into_a_turn_and_hovers() -> void:
	await _to_shape()
	await _until(func() -> bool: return yard.ship is MadeShip)
	var made := MadeShip.new(Game.ship_works.whole, "painted,clean", "nimble,amber,beacon")
	add_child(made)
	made._process(0.05)
	for i in 20:
		made.rotate_y(0.05)  # (turning left)
		made._process(0.05)
	assert_float(made.pivot.basis.get_euler().z).is_greater(0.05)  # (leaning into the turn)
	var heights := []
	for i in 30:
		made._process(0.1)
		heights.append(made.pivot.position.y)
	assert_float(heights.max() - heights.min()).is_greater(0.01)  # (it hovers)
	assert_int(made.lamps.size()).is_equal(1)
	assert_float(made.lamps[0].position.y).is_greater(0.0)  # (the beacon on its top)
	made.free()


func _to_shape() -> void:
	yard.strip.go_to_pictures()
	await _until(func() -> bool: return not yard.strip.pictures.busy())
	yard.find_child("ToShape", true, false).pressed.emit()


func _until(done: Callable) -> void:
	var since := Time.get_ticks_msec()
	await get_tree().process_frame
	while not done.call() and Time.get_ticks_msec() - since < 5000:
		await get_tree().process_frame


func test_launching_at_once_flies_the_yards_own_ship() -> void:
	var ship: Dictionary = yard.ship_from_fields()
	assert_bool(ship.has("model") or ship.has("picture") or ship.has("blocks")).is_false()


func test_launching_at_the_pictures_keeps_the_picture() -> void:
	yard.strip.go_to_pictures()
	await _until(func() -> bool: return not yard.strip.pictures.busy())
	var game := Game.new_game(yard.ship_from_fields(), 5)
	yard.keep_made(game)
	var picked: Dictionary = SaveStore.load_game(str(game["id"]))["ship"]["picture"]
	assert_str(picked["path"]).is_equal(SaveStore.made_folder(str(game["id"])).path_join("picture_1.png"))
	assert_bool(FileAccess.file_exists(picked["path"])).is_true()
	assert_bool(SaveStore.load_game(str(game["id"])).get("ship", {}).has("model")).is_false()  # (the default shown: the default flown)
