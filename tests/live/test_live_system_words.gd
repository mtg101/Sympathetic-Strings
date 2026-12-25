extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## The system in words, live (run_tests.py --llm test_live_system_words: needs Ollama with qwen3.5:9b and
## the graphics card free): five seeded systems written by the 9B, layer by layer, each told the ones
## before, exactly as the game asks. Writes a report to read (reports/system_words/<label>.md: each
## system's dice, its words, and the times), and flags any word for a thing code didn't roll (a moon, a
## nebula, life where there's none), for prompt tuning measured on the same seeds (llm-tuning.md). Then, the
## 9B unloaded, Klein paints every rocky world's map as the game asks (ComfyUI started with no window if it
## isn't up), laid out on a sheet beside the report (a row a system, giants as their three band colours), and
## every other place's Here picture on a second sheet (pictures.png).

const OllamaWords = preload("res://scripts/ai/ollama_words.gd")
const ComfyPainter = preload("res://scripts/ai/comfy_painter.gd")
const SystemWriter = preload("res://scripts/ai/system_writer.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")

## The seeds every round is measured on: between them a red dwarf and hot stars, a binary, belts, extras.
const SEEDS := [3, 11, 23, 37, 41]
## Words for things that are never rolled yet, or only sometimes: flagged where code didn't roll them.
const NEVER := ["moon", "nebula", "nebulae", "comet", "black hole", "pulsar"]
const LIFE_WORDS := ["life", "living", "creature", "forest", "city", "cities", "inhabit", "civilis", "civiliz"]


@warning_ignore("unused_parameter")
func test_five_seeded_systems_in_words(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# The system in words: %s\n" % label, "Five seeded systems (%s), qwen3.5:9b, each layer told the ones before.\n" % ", ".join(SEEDS.map(str))]
	var flags := 0
	var total_ms := 0
	var systems := []
	for game_seed in SEEDS:
		var sys := Galaxy.system(game_seed, 0, "Home", Vector2.ZERO)
		var times := []
		for layer in SystemWords.left(sys):
			var q := SystemWords.question(sys, layer)
			var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
			assert_bool(reply["ok"]).override_failure_message("seed %d, %s: %s" % [game_seed, layer, reply["error"]]).is_true()
			SystemWords.apply(sys, layer, JSON.parse_string(str(reply["text"])))
			times.append("%s %.1f s" % [layer, reply["ms"] / 1000.0])
			total_ms += int(reply["ms"])
		systems.append(sys)
		var found := _flags(sys)
		flags += found.size()
		out.append(_report(game_seed, sys, times, found))
		for p in Galaxy.places(sys):
			if p["kind"] != "wormhole":
				assert_str(SystemWords.look(sys, str(p["id"]))).override_failure_message("seed %d: no look for %s" % [game_seed, p["id"]]).is_not_empty()
	out.insert(2, "**%d flags** (a word for something code didn't roll); %.1f s of asking in all.\n" % [flags, total_ms / 1000.0])
	await words.call("_post", "/api/generate", {"model": words.model, "keep_alive": 0}, 10.0)  # (the card for Klein)
	var folder := "res://reports/system_words/%s" % label
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	out.append(await _paint(systems, folder))
	out.append(await _pictures(systems, folder))
	var path := "res://reports/system_words/%s.md" % label
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("\n".join(out))
	file.close()
	print("system words: %s, %d flags" % [ProjectSettings.globalize_path(path), flags])


## Every rocky world's map painted as the game asks; a sheet of them (a row a system); the times, as a line.
func _paint(systems: Array, folder: String) -> String:
	var painter: Node = auto_free(ComfyPainter.new())
	add_child(painter)
	var cell := Vector2i(384, 192)
	var sheet := Image.create(cell.x * 7, cell.y * systems.size(), false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.03, 0.03, 0.05))
	var times := []
	for row in systems.size():
		var sys: Dictionary = systems[row]
		for col in sys["planets"].size():
			var body: Dictionary = sys["planets"][col]
			var at := Vector2i(col * cell.x, row * cell.y)
			if SystemWords.giant(body):
				var colours := SystemWords.bands(sys, body)
				for i in colours.size():
					var third := int(cell.y / 3.0)
					sheet.fill_rect(Rect2i(at + Vector2i(0, i * third), Vector2i(cell.x - 4, third)), colours[i])
				continue
			var file := "%s/s%d_%s.png" % [folder, row, body["id"]]
			var ask := {"prompt": SystemWords.map_prompt(sys, body), "seed": 1, "reference": "", "width": SystemWriter.MAP_SIZE.x, "height": SystemWriter.MAP_SIZE.y, "cut": false}
			var made: Dictionary = await painter.paint(ask, file)
			assert_bool(made["ok"]).override_failure_message("%s %s: %s" % [sys["name"], body["id"], made["error"]]).is_true()
			if not made["ok"]:
				continue
			times.append(made["ms"] / 1000.0)
			var image := Image.load_from_file(file)
			image.resize(cell.x - 4, cell.y - 4)
			sheet.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), at)
	sheet.save_png(folder + "/sheet.png")
	painter.unload()
	var loaded := times.slice(1)
	var mean := 0.0 if loaded.is_empty() else float(loaded.reduce(func(a: float, b: float) -> float: return a + b, 0.0)) / loaded.size()
	return "## The maps\n\n%d painted (the sheet: `%s/sheet.png`, a row a system, giants as their band colours): the first %.1f s with Klein's load, then %.1f s each.\n" % [times.size(), folder.get_file(), float(times[0]) if not times.is_empty() else 0.0, mean]


## Every Here picture (star, giants, extras, wormholes) painted as the game asks; a sheet (a row a system, in
## SystemWords.pictured order, listed in the report); the times, as a line.
func _pictures(systems: Array, folder: String) -> String:
	var painter: Node = auto_free(ComfyPainter.new())
	add_child(painter)
	var cell := 256
	var columns := 1
	for sys in systems:
		columns = maxi(columns, SystemWords.pictured(sys).size())
	var sheet := Image.create(cell * columns, cell * systems.size(), false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.03, 0.03, 0.05))
	var times := []
	var rows := []
	for row in systems.size():
		var sys: Dictionary = systems[row]
		var ids: Array = SystemWords.pictured(sys)
		rows.append("- Row %d, %s: %s" % [row + 1, sys["name"], ", ".join(ids.map(func(id: String) -> String: return str(Galaxy.place(sys, id).get("name", id))))])
		for col in ids.size():
			var file := "%s/s%d_%s_picture.png" % [folder, row, ids[col]]
			var ask := {"prompt": SystemWords.picture_prompt(sys, ids[col]), "seed": 1, "reference": "", "width": SystemWriter.PICTURE_SIZE.x, "height": SystemWriter.PICTURE_SIZE.y, "cut": false}
			var made: Dictionary = await painter.paint(ask, file)
			assert_bool(made["ok"]).override_failure_message("%s %s: %s" % [sys["name"], ids[col], made["error"]]).is_true()
			if not made["ok"]:
				continue
			times.append(made["ms"] / 1000.0)
			var image := Image.load_from_file(file)
			image.resize(cell - 4, cell - 4)
			sheet.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i(col * cell, row * cell))
	sheet.save_png(folder + "/pictures.png")
	painter.unload()
	var loaded := times.slice(1)
	var mean := 0.0 if loaded.is_empty() else float(loaded.reduce(func(a: float, b: float) -> float: return a + b, 0.0)) / loaded.size()
	return "## The Here pictures\n\n%d painted (the sheet: `%s/pictures.png`), the first %.1f s, then %.1f s each. Left to right:\n\n%s\n" % [times.size(), folder.get_file(), float(times[0]) if not times.is_empty() else 0.0, mean, "\n".join(rows)]


## One system: its dice as code rolled them, then its words.
static func _report(game_seed: int, sys: Dictionary, times: Array, found: Array) -> String:
	var lines := ["## Seed %d: %s\n" % [game_seed, sys["name"]]]
	var dice := "Class %s star%s; mood %s; %d planets%s; %d extras." % [sys["star"]["class"], ", with a class %s companion" % sys["companion"]["class"] if not sys["companion"].is_empty() else "", sys["mood"], sys["planets"].size(), ", a belt" if not sys["belt"].is_empty() else "", sys["extras"].size()]
	lines.append("*Dice:* " + dice + "\n")
	lines.append("- **The star, %s:** %s" % [sys["name"], SystemWords.look(sys, "star")])
	lines.append("- **The sky:** %s" % SystemWords.look(sys, "sky"))
	for body in sys["planets"]:
		lines.append("- **%s** (%s, %s life%s): %s" % [body["name"], body["type"], body["life"], ", its own name" if body["special"] else "", SystemWords.look(sys, str(body["id"]))])
		if SystemWords.giant(body):
			lines.append("  - *Bands:* %s" % ", ".join(sys["words"].get("bands:" + str(body["id"]), [])))
		else:
			lines.append("  - *Map:* %s" % SystemWords.look(sys, "surface:" + str(body["id"])))
	for extra in sys["extras"]:
		lines.append("- **%s** (%s near %s): %s" % [extra["name"], extra["type"], Galaxy.place(sys, str(extra["near"]))["name"], SystemWords.look(sys, str(extra["id"]))])
	lines.append("\n*Times:* " + ", ".join(times))
	if not found.is_empty():
		lines.append("\n*Flags:* " + "; ".join(found))
	return "\n".join(lines) + "\n"


## Words for things code didn't roll: never-rolled things anywhere, life on a lifeless planet.
static func _flags(sys: Dictionary) -> Array:
	var found := []
	var everything := [SystemWords.look(sys, "star"), SystemWords.look(sys, "sky")]
	for body in sys["planets"]:
		var said := SystemWords.look(sys, str(body["id"])).to_lower()
		everything.append(said)
		if str(body["life"]) == "none":
			for w in LIFE_WORDS:
				if said.contains(w) and not ["lifeless", "no life", "of life", "without life", "living breath", "without a single living"].any(func(n: String) -> bool: return said.contains(n)):
					found.append("%s (no life) says '%s'" % [body["name"], w])
	for extra in sys["extras"]:
		everything.append(SystemWords.look(sys, str(extra["id"])).to_lower())
	var all := " ".join(everything).to_lower()
	for w in NEVER:
		if all.contains(w):
			found.append("'%s'" % w)
	return found
