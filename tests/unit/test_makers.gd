extends GdUnitTestSuite
## The makers and their fakes (scripts/ai/): replies shaped to the question's schema, one heavy job
## on the card at a time, the model before let go when the card changes hands, pictures and models
## written as files and read back, and stopping dropping what's waiting.

const Makers = preload("res://scripts/ai/makers.gd")
const FakeWords = preload("res://scripts/ai/fake_words.gd")
const FakePainter = preload("res://scripts/ai/fake_painter.gd")
const FakeShaper = preload("res://scripts/ai/fake_shaper.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const Shaper = preload("res://scripts/ai/shaper.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const FOLDER := "user://test_makers/"
const SCHEMA := {"title": "test question", "type": "object", "required": ["name", "count", "kind", "parts"], "properties": {
	"name": {"type": "string"}, "count": {"type": "integer", "minimum": 1}, "kind": {"type": "string", "enum": ["hull", "wing"]},
	"parts": {"type": "array", "items": {"type": "object", "required": ["size"], "properties": {"size": {"type": "number"}}}}}}

var makers: Makers


func before_test() -> void:
	FakeTime.scale = 0.0
	FakeWords.scripted = []
	FakeWords.answers = {}
	makers = Makers.new()
	add_child(makers)


func after_test() -> void:
	makers.stop()
	for i in 3:  # (anything still on its fakes lets go first: freed under a waiting job, the job wakes to nothing. GitHub, 26 Dec)
		await get_tree().process_frame
	makers.free()
	FakeWords.answers = {}
	FakeTime.scale = 1.0
	_empty(FOLDER)


func test_a_question_with_no_answer_of_its_own_gets_every_field_empty() -> void:
	var reply: Dictionary = await makers.ask("test", [{"role": "user", "content": "hello"}], SCHEMA)
	assert_bool(reply["ok"]).is_true()
	assert_dict(reply["data"]).is_equal({"name": "", "count": 1.0, "kind": "hull", "parts": []})


func test_a_questions_own_answer_is_shaped_to_its_schema() -> void:
	FakeWords.answers["test question"] = func(_m: Array, _s: Dictionary) -> Variant: return {"name": "Moth", "parts": [{}]}
	var reply: Dictionary = await makers.ask("test", [], SCHEMA)
	assert_dict(reply["data"]).is_equal({"name": "Moth", "count": 1.0, "kind": "hull", "parts": [{"size": 0.0}]})


func test_scripted_replies_come_first_and_one_that_isnt_json_is_not_ok() -> void:
	FakeWords.scripted = ["not json at all"]
	var reply: Dictionary = await makers.ask("test", [], SCHEMA)
	assert_bool(reply["ok"]).is_false()
	assert_str(reply["text"]).is_equal("not json at all")
	assert_bool((await makers.ask("test", [], SCHEMA))["ok"]).is_true()


func test_one_job_on_the_card_at_a_time_and_the_words_model_lets_the_painter_have_it() -> void:
	var order: Array = []
	makers.started.connect(func(card: String, _what: String) -> void: order.append("start " + card))
	makers.finished.connect(func(card: String, _what: String, _ok: bool) -> void: order.append("end " + card))
	var asking := func() -> void: await makers.ask("test", [], SCHEMA)
	var painting := func() -> void: await makers.paint("picture", {"prompt": "a ship"}, FOLDER + "one.png")
	asking.call()
	painting.call()
	assert_bool(makers.busy()).is_true()
	var since := Time.get_ticks_msec()
	while order.size() < 4 and Time.get_ticks_msec() - since < 5000:  # (till both are done, not a fixed wait: GitHub's runner took over 200 ms, 26 Dec)
		await get_tree().process_frame
	assert_array(order).is_equal(["start words", "end words", "start painter", "end painter"])
	assert_str(makers.card).is_equal("painter")
	assert_bool((makers.words as FakeWords).loaded).is_false()  # (beside the painter, they spilled off the card)
	assert_bool((makers.painter as FakePainter).loaded).is_true()


func test_the_painter_is_kept_between_pictures_and_comes_back_after_the_shaper() -> void:
	var picture := FOLDER + "ship.png"
	DirAccess.make_dir_recursive_absolute(FOLDER)
	FakePainter.draw("a ship", 1, "").save_png(picture)
	var since := RunLog.read_all().size()
	await makers.paint("picture", {"prompt": "a ship"}, FOLDER + "p.png")
	await makers.paint("picture", {"prompt": "a ship", "seed": 2}, FOLDER + "q.png")
	var switches := RunLog.read_all().slice(since).filter(func(line: Dictionary) -> bool: return line["event"] == "ai_card" and line["to"] == "painter")
	assert_int(switches.size()).is_equal(1)  # (loaded once, kept for the second)
	await makers.shape(Shaper.WHOLE, picture, FOLDER + "whole.glb")
	await makers.paint("picture", {"prompt": "a ship", "seed": 3}, FOLDER + "r.png")
	assert_bool((makers.painter as FakePainter).loaded).is_true()
	assert_str((makers.shaper as FakeShaper).loaded).is_equal("")  # (TRELLIS.2 let go for the painter)


func test_the_whole_shaper_has_the_card_to_itself() -> void:
	var picture := FOLDER + "ship.png"
	DirAccess.make_dir_recursive_absolute(FOLDER)
	FakePainter.draw("a ship", 1, "").save_png(picture)
	await makers.ask("test", [], SCHEMA)
	await makers.paint("picture", {"prompt": "a ship"}, FOLDER + "p.png")
	await makers.shape(Shaper.WHOLE, picture, FOLDER + "whole.glb")
	assert_bool((makers.words as FakeWords).loaded).is_false()
	assert_bool((makers.painter as FakePainter).loaded).is_false()
	await makers.ask("test", [], SCHEMA)
	assert_bool((makers.words as FakeWords).loaded).is_true()  # (loaded again after it)
	assert_str((makers.shaper as FakeShaper).loaded).is_equal("")


func test_a_picture_is_a_png_the_same_ask_the_same_picture() -> void:
	var made: Dictionary = await makers.paint("picture", {"prompt": "a copper whaler", "seed": 1}, FOLDER + "a.png")
	assert_bool(made["ok"]).is_true()
	var first := Image.load_from_file(FOLDER + "a.png")
	assert_int(first.get_width()).is_equal(FakePainter.SIZE)
	assert_bool(first.get_data() == FakePainter.draw("a copper whaler", 1, "").get_data()).is_true()
	assert_bool(first.get_data() == FakePainter.draw("a copper whaler", 2, "").get_data()).is_false()


func test_a_reference_gives_the_picture_its_colours() -> void:
	var red := Image.create(64, 64, false, Image.FORMAT_RGB8)
	red.fill(Color(0.9, 0.1, 0.1))
	DirAccess.make_dir_recursive_absolute(FOLDER)
	red.save_png(FOLDER + "red.png")
	var seen := FakePainter.average_colour(FOLDER + "red.png")
	assert_float(seen.r).is_greater(0.8)
	var hull := FakePainter.draw("anything", 1, FOLDER + "red.png").get_pixel(FakePainter.SIZE >> 1, FakePainter.SIZE >> 1)
	assert_float(hull.r).is_greater(hull.b)


func test_models_are_glb_files_read_back_with_their_meshes() -> void:
	var picture := FOLDER + "ship.png"
	DirAccess.make_dir_recursive_absolute(FOLDER)
	FakePainter.draw("a ship", 1, "").save_png(picture)
	for stage in [Shaper.WHOLE]:
		var made: Dictionary = await makers.shape(stage, picture, FOLDER + stage + ".glb")
		assert_bool(made["ok"]).is_true()
		var model := Shaper.load_model(made["path"])
		assert_object(model).is_not_null()
		var meshes := model.find_children("*", "MeshInstance3D", true, false)
		assert_int(meshes.size()).is_greater_equal(2)
		model.free()
	assert_object(Shaper.load_model(FOLDER + "nothing.glb")).is_null()


func test_jobs_waiting_are_taken_model_by_model_and_no_model_has_more_than_its_run() -> void:
	var order: Array[String] = []
	makers.started.connect(func(card: String, what: String) -> void: order.append("%s %s" % [card, what]))
	var ask := {"prompt": "x", "seed": 1, "reference": ""}
	makers.paint("p1", ask, FOLDER + "p1.png")  # (has the card)
	makers.ask("w1", [{"role": "user", "content": "hello"}], SCHEMA)  # (asked before the pictures behind it)
	makers.paint("p2", ask, FOLDER + "p2.png")
	makers.paint("p3", ask, FOLDER + "p3.png")
	await _idle()
	assert_array(order).is_equal(["painter p1", "painter p2", "painter p3", "words w1"])  # (one change of model, not three)
	order.clear()
	makers.paint("q0", ask, FOLDER + "q0.png")
	makers.ask("w2", [{"role": "user", "content": "hello"}], SCHEMA)
	var asked := 1
	while asked < Makers.RUN + 3:  # (pictures kept coming, each asked as the one before starts: never more waiting than the limit)
		if makers.waiting() < 2:
			makers.paint("q%d" % asked, ask, FOLDER + "q.png")
			asked += 1
		await get_tree().process_frame
	await _idle()
	assert_int(order.find("words w2")).is_less_equal(Makers.RUN)  # (the words model's job isn't kept waiting for ever: rule 1)
	assert_int(order.size()).is_equal(Makers.RUN + 4)


func _idle() -> void:
	for i in 600:
		await get_tree().process_frame
		if not makers.busy() and makers.waiting() == 0:
			return


func test_stopping_drops_the_jobs_waiting() -> void:
	FakeTime.scale = 1.0  # (the first job takes long enough to stop)
	var results: Array = []
	var asking := func() -> void: results.append((await makers.ask("first", [], SCHEMA))["ok"])
	var painting := func() -> void: results.append((await makers.paint("second", {"prompt": "x"}, FOLDER + "x.png"))["ok"])
	asking.call()
	painting.call()
	await await_millis(50)
	makers.stop()
	await await_millis(100)
	assert_array(results).is_equal([false, false])
	assert_bool(makers.busy()).is_false()
	FakeTime.scale = 0.0
	makers.paint("waits", {"prompt": "x"}, FOLDER + "y.png")
	makers.ask("dropped", [], SCHEMA)
	makers.stop()
	var later: Array = []
	var next := func() -> void: later.append((await makers.ask("straight after a stop", [], SCHEMA))["ok"])
	next.call()
	for i in 120:
		await get_tree().process_frame
	assert_array(later).is_equal([true])  # (never behind the dropped ones)
	assert_bool(FileAccess.file_exists(FOLDER + "x.png")).is_false()


func test_too_many_jobs_waiting_are_refused_at_once() -> void:
	FakeTime.scale = 1.0  # (the first job holds the card)
	var refused: Array = []
	for i in Makers.MAX_WAITING + 2:
		var asking := func() -> void:
			var reply: Dictionary = await makers.ask("ask %d" % i, [], SCHEMA)
			if reply["error"] == Makers.FULL:
				refused.append(i)
		asking.call()
	assert_array(refused).is_equal([Makers.MAX_WAITING + 1])  # (one on the card, MAX_WAITING waiting, the next refused)
	makers.stop()
	await await_millis(50)


func test_every_ask_and_answer_is_in_the_run_log() -> void:
	await makers.ask("logged question", [{"role": "user", "content": "hi"}], SCHEMA)
	var lines := RunLog.read_all().filter(func(line: Dictionary) -> bool: return str(line.get("what", "")) == "logged question")
	assert_array(lines.map(func(line: Dictionary) -> String: return line["event"])).contains_exactly(["ai_ask", "ai_answer"])


static func _empty(folder: String) -> void:
	if not DirAccess.dir_exists_absolute(folder):
		return
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)


func test_the_loading_badge_shows_while_a_model_loads_on_every_screen() -> void:
	var badge: Node = Game.find_child("LoadingBadge", false, false)
	assert_object(badge).is_not_null()
	Game.makers.painter.unload()
	FakeTime.overrides = {"load_painter": 0.4}
	var painting := func() -> void: await Game.makers.paint("picture", {"prompt": "a ship"}, FOLDER + "loading.png")
	painting.call()
	await await_millis(100)
	badge.refresh()
	assert_bool(badge.box.visible).is_true()
	assert_str(badge.said.text).is_equal("Loading the painter…")
	await get_tree().process_frame
	assert_int(badge.said.get_line_count()).is_equal(1)  # (across, not a word a line)
	assert_float(badge.box.size.x).is_greater(badge.box.size.y * 3.0)
	FakeTime.overrides = {"load_painter": 0.4, "painter": 0.6}
	await await_millis(450)
	badge.refresh()
	assert_str(badge.said.text).is_equal("Painting: picture · 0:00")  # (loaded: what's being made, and for how long)
	await await_millis(700)
	badge.refresh()
	assert_bool(badge.box.visible).is_false()  # (made: nothing loading, nothing being made)
	FakeTime.overrides = {}


func test_the_badge_names_jobs_in_plain_words_never_codes_ids() -> void:
	var badge: Node = Game.find_child("LoadingBadge", false, false)
	assert_str(badge.plain("s0's theme")).is_equal("this system's music")
	assert_str(badge.plain("system star")).is_equal("the star")
	assert_str(badge.plain("system extra:x1")).is_equal("a place here")
	assert_str(badge.plain("picture 2")).is_equal("your ship, picture 2")


func test_the_loading_badge_says_the_ship_is_being_made_whole_after_launch() -> void:
	var badge: Node = Game.find_child("LoadingBadge", false, false)
	var works: Node = Game.ship_works
	var was: Array = [works.get("_working"), works.for_game]
	works.set("_working", true)
	works.for_game = ""
	badge.refresh()
	assert_str(badge.said.text).not_contains("whole")  # (in the yard its own bar says so)
	works.for_game = "a journey"
	badge.refresh()
	assert_str(badge.said.text).is_equal("Making your ship whole…")
	works.set("_working", was[0])
	works.for_game = was[1]
	badge.refresh()


func test_starting_up_paints_nothing_and_takes_no_turn_on_the_card() -> void:
	makers.start_up()
	await await_millis(100)
	assert_array((makers.painter as FakePainter).asked).is_empty()  # (no warm-up picture: Russell, 24 Dec)
	assert_bool(makers.busy()).is_false()
	assert_str(makers.card).is_equal("")


func test_a_shape_with_colours_on_its_corners_and_no_material_wears_them() -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for corner: Vector3 in [Vector3.ZERO, Vector3.RIGHT, Vector3.UP]:
		tool.set_color(Color.ORANGE)
		tool.add_vertex(corner)
	var shown := MeshInstance3D.new()
	shown.mesh = tool.commit()
	shown.mesh.surface_set_material(0, StandardMaterial3D.new())  # (as Godot gives a file with no materials: plain white)
	var model := Node3D.new()
	model.add_child(shown)
	Shaper._colour_corners(model)
	var wears := shown.mesh.surface_get_material(0) as StandardMaterial3D
	assert_object(wears).is_not_null()
	assert_bool(wears.vertex_color_use_as_albedo).is_true()
	assert_bool(wears.vertex_color_is_srgb).is_true()  # (stored as painted: read as light, the black Hive showed grey)
	model.free()
