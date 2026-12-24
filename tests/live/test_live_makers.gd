extends GdUnitTestSuite
# gdlint: disable=unused-argument
## The real makers, live (run_tests.py --llm: needs Ollama with qwen3.5:9b and ComfyUI with Klein, and
## the graphics card free): the 9B answers the yard's background question with one of code's colours,
## Klein paints a real picture from the yard's frame, TripoSR makes a rough shape the game can read,
## wearing its colours, and TRELLIS.2 (in ComfyUI) makes the whole one from Klein's picture. ComfyUI and
## the shape server are started with no window if they aren't up, and
## stopped after.

const OllamaWords = preload("res://scripts/ai/ollama_words.gd")
const ComfyPainter = preload("res://scripts/ai/comfy_painter.gd")
const TripoSRShaper = preload("res://scripts/ai/triposr_shaper.gd")
const FakePainter = preload("res://scripts/ai/fake_painter.gd")
const Shaper = preload("res://scripts/ai/shaper.gd")
const PicturePrompt = preload("res://scripts/ship/picture_prompt.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const OUT := "user://test_live_makers/picture.png"
const WORDS := "The Hive: a vast black cube, every face covered in pipes, grilles and machinery, glowing green from deep inside."


@warning_ignore("unused_parameter")
func test_the_9b_picks_a_background_from_codes_list(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var reply: Dictionary = await words.ask_json(PicturePrompt.question(WORDS, ""), PicturePrompt.schema())
	assert_bool(reply["ok"]).override_failure_message(str(reply["error"])).is_true()
	var said: Variant = JSON.parse_string(reply["text"])
	assert_array(PicturePrompt.BACKGROUNDS).contains([str(said.get("background", ""))])
	assert_str(said["background"]).is_not_equal("bright green")  # (it glows green)
	await words.call("_post", "/api/generate", {"model": words.model, "keep_alive": 0}, 10.0)  # (unloaded before the test ends: the card left free)


@warning_ignore("unused_parameter")
func test_klein_paints_a_picture_from_the_yards_frame(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var painter: Node = auto_free(ComfyPainter.new())
	add_child(painter)
	var made: Dictionary = await painter.paint({"prompt": PicturePrompt.prompt(WORDS, "", "bright blue"), "seed": 1, "reference": ""}, OUT)
	assert_bool(made["ok"]).override_failure_message(str(made["error"])).is_true()
	var image := Image.load_from_file(OUT)
	assert_int(image.get_width()).is_equal(384)
	print("live picture: %s in %d ms" % [ProjectSettings.globalize_path(OUT), made["ms"]])


@warning_ignore("unused_parameter")
func test_triposr_makes_a_rough_shape_the_game_reads(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var picture := "user://test_live_makers/stand_in.png"
	DirAccess.make_dir_recursive_absolute(picture.get_base_dir())
	FakePainter.draw("a copper whaler", 2, "").save_png(picture)
	var shaper: Node = auto_free(TripoSRShaper.new())
	add_child(shaper)
	var made: Dictionary = await shaper.shape(Shaper.ROUGH, picture, "user://test_live_makers/rough.glb")
	assert_bool(made["ok"]).override_failure_message(str(made["error"])).is_true()
	var model := Shaper.load_model(made["path"])
	assert_object(model).is_not_null()
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	assert_bool(meshes.is_empty()).is_false()
	var wears := (meshes[0] as MeshInstance3D).mesh.surface_get_material(0) as StandardMaterial3D
	assert_bool(wears != null and wears.vertex_color_use_as_albedo).is_true()  # (its colours shown, not plain white)
	print("live rough shape in %d ms (the server's start included)" % made["ms"])
	model.free()


@warning_ignore("unused_parameter")
func test_trellis_makes_the_whole_shape_from_kleins_picture(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var painter: Node = auto_free(ComfyPainter.new())  # (ComfyUI kept up while it's here)
	add_child(painter)
	var picture := "user://test_live_makers/whole_from.png"
	var painted: Dictionary = await painter.paint({"prompt": PicturePrompt.prompt(WORDS, "", "bright blue"), "seed": 1, "reference": ""}, picture)
	assert_bool(painted["ok"]).override_failure_message(str(painted["error"])).is_true()
	painter.unload()
	var shaper: Node = auto_free(TripoSRShaper.new())
	add_child(shaper)
	var rough: Dictionary = await shaper.shape(Shaper.ROUGH, picture, "user://test_live_makers/whole_rough.glb")
	assert_bool(rough["ok"]).override_failure_message(str(rough["error"])).is_true()
	shaper.unload()
	var whole: Dictionary = await shaper.shape(Shaper.WHOLE, picture, "user://test_live_makers/whole.glb")
	assert_bool(whole["ok"]).override_failure_message(str(whole["error"])).is_true()
	var log_said := FileAccess.get_file_as_string(RunLog.path())
	assert_bool(log_said.contains("whole_made")).override_failure_message("TRELLIS.2 failed and the rough shape was kept").is_true()
	var model := Shaper.load_model(whole["path"])
	assert_object(model).is_not_null()
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	var wears := (meshes[0] as MeshInstance3D).mesh.surface_get_material(0) as StandardMaterial3D
	assert_bool(wears != null and wears.vertex_color_use_as_albedo).is_true()
	print("live whole shape in %d ms (TRELLIS.2's load included), rough %d ms" % [whole["ms"], rough["ms"]])
	model.free()
	shaper.unload()
