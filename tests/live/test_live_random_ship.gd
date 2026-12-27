extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## Random ships, live (run_tests.py --llm test_live_random_ship: needs Ollama with qwen3.5:9b and the graphics
## card free): ten seeds, each rolled by code and written by the 9B exactly as the yard asks (random_ship.gd).
## Writes a report to read (reports/random_ship/<label>.md: each ship's rolls, its words, the time, and flags:
## a roll left out of the description, a name not on its letter, a name used twice, a part over its limit
## before code cut it). Then, the 9B unloaded, Klein paints each ship as the yard would (picture_prompt.gd) on
## one sheet (reports/random_ship/<label>/sheet.png, seeds left to right, five a row): the plan's pass mark is
## ten ships told apart by their pictures. For prompt tuning measured on the same seeds (llm-tuning.md).

const OllamaWords = preload("res://scripts/ai/ollama_words.gd")
const ComfyPainter = preload("res://scripts/ai/comfy_painter.gd")
const RandomShip = preload("res://scripts/ship/random_ship.gd")
const PicturePrompt = preload("res://scripts/ship/picture_prompt.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")

const SEEDS := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
const CELL := 384


@warning_ignore("unused_parameter")
func test_ten_random_ships(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# Random ships: %s\n" % label, "Ten seeds (%s), qwen3.5:9b, one ask a ship.\n" % ", ".join(SEEDS.map(str))]
	var ships := []
	var names := {}
	var flags := 0
	var times := []
	for roll_seed: int in SEEDS:
		var rolled := RandomShip.ingredients(roll_seed)
		var asked := RandomShip.question(rolled)
		var reply: Dictionary = await words.ask_json(asked["messages"], asked["schema"])
		assert_bool(reply["ok"]).override_failure_message("seed %d: %s" % [roll_seed, reply["error"]]).is_true()
		var raw: Variant = JSON.parse_string(str(reply["text"]))
		var ship := RandomShip.read(raw)
		assert_dict(ship).override_failure_message("seed %d: no ship in %s" % [roll_seed, reply["text"]]).is_not_empty()
		times.append(reply["ms"] / 1000.0)
		if ship.is_empty():
			continue
		var found := _flags(rolled, ship, raw, names)
		names[str(ship["name"]).to_lower()] = true
		flags += found.size()
		ships.append(ship)
		out.append("## Seed %d: %s\n\nCode's rolls: %s; it %s; on its way, %s, in %s; its name on %s. Written in %.1f s.\n\n- **Description:** %s\n- **Personality:** %s\n- **Wormhole effect:** %s\n- **Hum:** %s\n- **How it travels:** %s\n- **Crew:** %s\n- **Keynote:** %s\n%s" % [
			roll_seed, ship["name"], RandomShip.said(rolled), rolled["moves"], rolled["travel"], rolled["colour"], rolled["letter"], reply["ms"] / 1000.0, ship["description"], ship["personality"], ship["wormhole_effect"], ship["hum"], ship.get("travel", ""), ship.get("crew", ""),
			ShipSheet.double_edged(ship["keynote"][0], ship["keynote"][1]), "".join(found.map(func(f: String) -> String: return "- FLAG: %s\n" % f))])
	var later: Array = times.slice(1)
	out.insert(2, "**%d flags.** The first written in %.1f s (with the model's load, if it wasn't loaded), the rest %.1f s each on average.\n" % [
		flags, float(times[0]) if not times.is_empty() else 0.0, 0.0 if later.is_empty() else float(later.reduce(func(a: float, b: float) -> float: return a + b, 0.0)) / later.size()])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://reports/random_ship"))
	if OS.get_environment("STRINGS_WORDS_ONLY") != "1":  # (the words alone, for a change to the asking that the pictures can't show)
		await words.call("_post", "/api/generate", {"model": words.model, "keep_alive": 0}, 10.0)  # (the card for Klein)
		var folder := "res://reports/random_ship/%s" % label
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		out.append(await _paint(ships, folder))
	var file := FileAccess.open("res://reports/random_ship/%s.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out))
	file.close()


## What's wrong with a ship as written: a roll its description leaves out, its name off its letter or used
## before, a part the model wrote past its limit (code cut it).
func _flags(rolled: Dictionary, ship: Dictionary, raw: Variant, names: Dictionary) -> Array:
	var found := []
	var described := str(ship["description"]).to_lower()
	var shape := str(rolled["shape"]).trim_prefix("a ").trim_prefix("an ").get_slice(" with ", 0)
	if not described.contains(shape.split(" ")[-1]):
		found.append("the description doesn't say its shape (%s)" % shape)
	for colour: String in str(rolled["material"]).split(" and "):
		if not described.contains(colour.split(" ")[-1]):
			found.append("the description leaves out \"%s\"" % colour)
	if not Array(str(ship["name"]).split(" ")).any(func(word: String) -> bool: return word.begins_with(str(rolled["letter"]))):
		found.append("no word of its name begins with %s" % rolled["letter"])
	if names.has(str(ship["name"]).to_lower()):
		found.append("its name was used already")
	if not described.begins_with(str(ship["name"]).to_lower()):
		found.append("the description doesn't begin with its name")
	if raw is Dictionary:
		for part: String in RandomShip.PARTS:
			var limit: int = ShipSheet.LIMITS.get(part, ShipSheet.LIMITS["keynote" if part.begins_with("keynote") else "field"])
			if str((raw as Dictionary).get(part, "")).length() > limit:
				found.append("%s ran past %d letters (cut)" % [part, limit])
	return found


## Each ship painted as the yard asks, on one sheet, five a row; the times, as a line.
func _paint(ships: Array, folder: String) -> String:
	var painter: Node = auto_free(ComfyPainter.new())
	add_child(painter)
	var sheet := Image.create(CELL * 5, CELL * ceili(ships.size() / 5.0), false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.03, 0.03, 0.05))
	var times := []
	for i in ships.size():
		var path := "%s/ship_%d.png" % [folder, SEEDS[i]]
		var made: Dictionary = await painter.paint({"prompt": PicturePrompt.prompt(str(ships[i]["description"]), ""), "seed": 1, "reference": ""}, path)
		assert_bool(made["ok"]).override_failure_message("%s: %s" % [ships[i]["name"], made["error"]]).is_true()
		if not made["ok"]:
			continue
		times.append(made["ms"] / 1000.0)
		var image := Image.load_from_file(path)
		image.convert(Image.FORMAT_RGB8)
		image.resize(CELL - 4, CELL - 4)
		sheet.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i((i % 5) * CELL, int(i / 5.0) * CELL))
	sheet.save_png(folder + "/sheet.png")
	painter.unload()
	var later: Array = times.slice(1)
	return "## The pictures\n\n%d painted as the yard paints them (the sheet: `%s/sheet.png`, seeds left to right, five a row): the first %.1f s with Klein's load, then %.1f s each.\n" % [
		times.size(), folder.get_file(), float(times[0]) if not times.is_empty() else 0.0, 0.0 if later.is_empty() else float(later.reduce(func(a: float, b: float) -> float: return a + b, 0.0)) / later.size()]
