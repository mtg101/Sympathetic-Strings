extends GdUnitTestSuite
# gdlint: disable=unused-argument
## The real makers, live (run_tests.py --llm: needs Ollama with qwen3.5:9b and ComfyUI with Klein, and
## the graphics card free): the 9B answers to a schema (the yard asks it nothing now),
## Klein paints a real picture from the yard's frame, cut out on black in the same job, and TRELLIS.2 (in ComfyUI) makes the whole shape from
## Klein's picture, finished by the shape server (turned from the picture) and wearing its colours. ComfyUI
## and the shape server are started with no window if they aren't up, and stopped after.

const OllamaWords = preload("res://scripts/ai/ollama_words.gd")
const ComfyPainter = preload("res://scripts/ai/comfy_painter.gd")
const TrellisShaper = preload("res://scripts/ai/trellis_shaper.gd")
const FakePainter = preload("res://scripts/ai/fake_painter.gd")
const Shaper = preload("res://scripts/ai/shaper.gd")
const PicturePrompt = preload("res://scripts/ship/picture_prompt.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const OUT := "user://test_live_makers/picture.png"
const WORDS := "The Hive: a vast black cube, every face covered in pipes, grilles and machinery, glowing green from deep inside."


@warning_ignore("unused_parameter")
func test_the_9b_answers_to_a_schema(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())  # (the yard asks it nothing now: kept for the jump's questions)
	add_child(words)
	var messages := [{"role": "user", "content": "A ship of black pipes and grilles glows from deep inside. Which colour from the list is nowhere on it?"}]
	var schema := {"title": "live check", "type": "object", "required": ["colour"], "properties": {"colour": {"type": "string", "enum": ["black", "white"]}}}
	var reply: Dictionary = await words.ask_json(messages, schema)
	assert_bool(reply["ok"]).override_failure_message(str(reply["error"])).is_true()
	var said: Variant = JSON.parse_string(reply["text"])
	assert_str(str(said.get("colour", ""))).is_equal("white")
	await words.call("_post", "/api/generate", {"model": words.model, "keep_alive": 0}, 10.0)  # (unloaded before the test ends: the card left free)


@warning_ignore("unused_parameter")
func test_klein_paints_a_picture_from_the_yards_frame(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var painter: Node = auto_free(ComfyPainter.new())
	add_child(painter)
	var made: Dictionary = await painter.paint({"prompt": PicturePrompt.prompt(WORDS, ""), "seed": 1, "reference": ""}, OUT)
	assert_bool(made["ok"]).override_failure_message(str(made["error"])).is_true()
	var image := Image.load_from_file(OUT)
	assert_int(image.get_width()).is_equal(384)
	assert_float(image.get_pixel(0, 0).a).is_equal(0.0)  # (cut out in the same job: its corner clear)
	assert_float(image.get_pixel(192, 192).a).is_greater(0.9)  # (the cube itself kept, black on black)
	print("live picture: %s in %d ms" % [ProjectSettings.globalize_path(OUT), made["ms"]])


@warning_ignore("unused_parameter")
func test_trellis_makes_the_whole_shape_from_kleins_picture(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var painter: Node = auto_free(ComfyPainter.new())  # (ComfyUI kept up while it's here)
	add_child(painter)
	var picture := "user://test_live_makers/whole_from.png"
	var painted: Dictionary = await painter.paint({"prompt": PicturePrompt.prompt(WORDS, ""), "seed": 1, "reference": ""}, picture)
	assert_bool(painted["ok"]).override_failure_message(str(painted["error"])).is_true()
	painter.unload()
	var shaper: Node = auto_free(TrellisShaper.new())
	add_child(shaper)
	var whole: Dictionary = await shaper.shape(Shaper.WHOLE, picture, "user://test_live_makers/whole.glb")
	assert_bool(whole["ok"]).override_failure_message(str(whole["error"])).is_true()
	var log_said := FileAccess.get_file_as_string(RunLog.path())
	assert_bool(log_said.contains("whole_made")).override_failure_message("no whole_made in the run log").is_true()
	assert_bool(log_said.contains("\"from\":\"picture\"")).override_failure_message("not turned from its picture").is_true()
	var model := Shaper.load_model(whole["path"])
	assert_object(model).is_not_null()
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	var wears := (meshes[0] as MeshInstance3D).mesh.surface_get_material(0) as StandardMaterial3D
	assert_bool(wears != null and wears.vertex_color_use_as_albedo).is_true()
	print("live whole shape in %d ms (TRELLIS.2's load and the shape server's start included)" % whole["ms"])
	model.free()
	shaper.unload()
