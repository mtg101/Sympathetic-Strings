extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## Themes, live (run_tests.py --llm test_live_theme: needs Ollama with qwen3.5:9b, ACE-Step 1.5's own code and
## base model (tools/acestep_path.txt), and the graphics card free): five systems rolled by code, each one's
## star and theme layers worded by the 9B and its theme composed, through the makers exactly as the game does
## it, so the card changes hands for real (the 9B let go, the music model loaded, and back). Writes a report
## to read (reports/theme_live/<label>.md: each system's mood, tempo and key, what the 9B said plays each
## part, and the times) and keeps the sounds beside it to listen to (<label>/s<seed>_theme_<part>.ogg).
## For prompt tuning measured on the same seeds (llm-tuning.md).

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SystemTheme = preload("res://scripts/galaxy/theme.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const Makers = preload("res://scripts/ai/makers.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")
const FakePainter = preload("res://scripts/ai/fake_painter.gd")
const FakeShaper = preload("res://scripts/ai/fake_shaper.gd")
const AceComposer = preload("res://scripts/ai/ace_composer.gd")
const ThemePlayer = preload("res://scripts/sound/theme_player.gd")

const SEEDS := [1, 2, 3, 4, 5]


@warning_ignore("unused_parameter")
func test_five_systems_themes(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var makers: Makers = auto_free(Makers.new())
	add_child(makers)
	makers.use(OllamaWords.new(), FakePainter.new(), FakeShaper.new(), AceComposer.new())
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var folder := "res://reports/theme_live/%s" % label
	var out := ["# Themes, live: %s\n" % label, "Five systems (seeds %s): the 9B words the star and what plays each part, ACE-Step's base model makes the three parts.\n" % ", ".join(SEEDS.map(str)),
		"| Seed | Mood | Tempo, key | Low | High | Middle (kind) | Words | Theme (load; low, high, middle) | Quiet parts |", "|---|---|---|---|---|---|---|---|---|"]
	for roll_seed: int in SEEDS:
		var sys := Galaxy.system(roll_seed, 0, "Home", Vector2.ZERO)
		var words_ms := 0
		for layer: String in ["star", "theme"]:
			var q := SystemWords.question(sys, layer)
			var reply: Dictionary = await makers.ask("system " + layer, q["messages"], q["schema"])
			assert_bool(reply["ok"]).override_failure_message("seed %d, %s: %s" % [roll_seed, layer, reply["error"]]).is_true()
			SystemWords.apply(sys, layer, reply["data"])
			words_ms += int(reply["ms"])
		var theme: Dictionary = sys["theme"]
		var made: Dictionary = await makers.compose("seed %d's theme" % roll_seed, SystemTheme.ask(sys, folder, "s%d_theme" % roll_seed))
		assert_bool(made["ok"]).override_failure_message("seed %d: %s" % [roll_seed, made["error"]]).is_true()
		if not made["ok"]:
			continue
		for part: String in Trouble.PARTS:
			var stream := ThemePlayer.read(str(made["files"][part]))
			assert_object(stream).override_failure_message("seed %d: the %s part can't be read" % [roll_seed, part]).is_not_null()
			if stream != null:
				assert_float(stream.get_length()).is_between(SystemTheme.SECONDS - 1.0, SystemTheme.SECONDS + 1.0)
		assert_array(made["quiet"]).override_failure_message("seed %d: all but empty: %s" % [roll_seed, made["quiet"]]).is_empty()
		var took: Dictionary = made["seconds"]
		out.append("| %d | %s | %d, %s | %s | %s | %s (%s) | %.1f s | %.1f s (%.1f; %s, %s, %s) | %s |" % [roll_seed, sys["mood"], theme["bpm"], theme["key"],
			theme["words"].get("low", "-"), theme["words"].get("high", "-"), theme["words"].get("middle", "-"), theme["track"], words_ms / 1000.0,
			made["ms"] / 1000.0, float(made["load_s"]), took.get("low", "-"), took.get("high", "-"), took.get("middle", "-"), ", ".join(made["quiet"])])
	makers.composer.unload()
	await get_tree().create_timer(2.0).timeout
	var file := FileAccess.open("res://reports/theme_live/%s.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(out))
