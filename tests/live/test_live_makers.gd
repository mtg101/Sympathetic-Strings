extends GdUnitTestSuite
# gdlint: disable=unused-argument
## The real makers, live (run_tests.py --llm: needs Ollama with qwen3.5:9b and ComfyUI with Klein, and
## the graphics card free): the 9B answers the yard's background question with one of code's colours,
## and Klein paints a real picture from the yard's frame. ComfyUI is started with no window if it isn't
## up, and stopped after.

const OllamaWords = preload("res://scripts/ai/ollama_words.gd")
const ComfyPainter = preload("res://scripts/ai/comfy_painter.gd")
const PicturePrompt = preload("res://scripts/ship/picture_prompt.gd")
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
