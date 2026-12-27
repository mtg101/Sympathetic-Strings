extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## How a ship bobs along, live (run_tests.py --llm test_live_ship_bob: needs Ollama with qwen3.5:9b and the card
## free): the six starting ships and six more, each asked as the Movement stage asks (ship_moves.gd's
## bob_question). Writes a report to read (reports/ship_bob/<label>.md): the four dials set for each, with flags
## (an answer of no use), how many different settings there were, and each dial's spread.

const ShipMoves = preload("res://scripts/ship/ship_moves.gd")
const ShipLooks = preload("res://scripts/ship/ship_looks.gd")
const StartingShips = preload("res://tests/starting_ships.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")

const MORE := [
	["Mossback", "A squat green freighter furred with lichen.", "Slow, patient, never hurried", "Shedding leaves as it lumbers along"],
	["Shriek", "A racing dart, all engine.", "Impatient and loud", "Gone in a flash, with a scream that climbs"],
	["Number Nine", "A grey box of a tug.", "Blunt. Says little.", "Just goes"],
	["Upfall", "A ship shaped like a falling leaf.", "Dreamy, drifts off mid-sentence", "Drifts, fireflies gathering behind it"],
	["The Eel", "A long ribbon of a ship that ripples from nose to tail.", "Sly and smooth", "Slips through the dark like ink in water"],
	["Anvil", "A slab of black iron, heavier than it looks.", "Stern, immovable", "Space rings like a struck bell when it leaves"],
]


@warning_ignore("unused_parameter")
func test_twelve_ships_bobs(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# How each ship bobs along, live: %s\n" % label, "Twelve ships (the six starting ships, then six more), qwen3.5:9b, each asked as the Movement stage asks. The dials, 0 to 10: %s.\n" % ", ".join(ShipMoves.BOBS.map(func(d: Dictionary) -> String: return str(d["words"])))]
	var ships := []
	for from: Dictionary in StartingShips.SHIPS:
		ships.append({"name": from["name"], "description": from["description"], "sheet": {"personality": from["personality"], "travel": from["travel"]}})
	for more: Array in MORE:
		ships.append({"name": more[0], "description": more[1], "sheet": {"personality": more[2], "travel": more[3]}})
	var flags := 0
	var times := []
	var settings := {}
	var seen := []
	for ship: Dictionary in ships:
		var q := ShipMoves.bob_question(ship)
		var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
		assert_bool(reply["ok"]).override_failure_message("%s: %s" % [ship["name"], reply["error"]]).is_true()
		times.append(reply["ms"] / 1000.0)
		var read := ShipMoves.bob_read(JSON.parse_string(str(reply["text"])))
		if read.is_empty():
			flags += 1
			out.append("- **%s** (%.1f s): *(flag: the answer was no use: %s)*" % [ship["name"], reply["ms"] / 1000.0, str(reply["text"]).left(200)])
			continue
		var tens := read.map(func(v: float) -> int: return roundi(v * 10.0))
		settings[str(tens)] = true
		seen.append(tens)
		out.append("- **%s**, \"%s\"; travels: \"%s\" (%.1f s): %s" % [ship["name"], str(ship["description"]).left(70), ship["sheet"]["travel"], reply["ms"] / 1000.0,
			", ".join(range(tens.size()).map(func(i: int) -> String: return "%s %d" % [ShipMoves.BOBS[i]["words"], tens[i]]))])
	var spreads := []
	for i in ShipMoves.BOBS.size():
		var column := seen.map(func(t: Array) -> int: return t[i])
		spreads.append("%s %d to %d" % [ShipMoves.BOBS[i]["words"], column.min(), column.max()])
	var total: float = times.reduce(func(a: float, b: float) -> float: return a + b, 0.0)
	out.append("\n**%d flags; %d different settings of %d; each dial's spread: %s; an ask %.1f s on average (the first, with the model's load, %.1f s).**" % [
		flags, settings.size(), ships.size(), "; ".join(spreads), total / ships.size(), times[0]])
	DirAccess.make_dir_recursive_absolute("res://reports/ship_bob")
	var file := FileAccess.open("res://reports/ship_bob/%s.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(out))


## The Engines stage's ask, the same twelve ships: the glow's colour and the engines' style the storyteller
## starts each with. Writes reports/ship_bob/<label>-engines.md.
@warning_ignore("unused_parameter")
func test_twelve_ships_engines(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# Each ship's engines to start with, live: %s\n" % label, "Twelve ships, qwen3.5:9b, each asked as the Engines stage asks.\n"]
	var ships := []
	for from: Dictionary in StartingShips.SHIPS:
		ships.append({"name": from["name"], "description": from["description"], "sheet": {"personality": from["personality"], "travel": from["travel"]}})
	for more: Array in MORE:
		ships.append({"name": more[0], "description": more[1], "sheet": {"personality": more[2], "travel": more[3]}})
	var flags := 0
	var total := 0.0
	var colours := {}
	var styles := {}
	for ship: Dictionary in ships:
		var q := ShipMoves.engines_question(ship)
		var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
		assert_bool(reply["ok"]).override_failure_message("%s: %s" % [ship["name"], reply["error"]]).is_true()
		total += reply["ms"] / 1000.0
		var read := ShipMoves.engines_read(JSON.parse_string(str(reply["text"])))
		if read.is_empty():
			flags += 1
			out.append("- **%s**: *(flag: the answer was no use: %s)*" % [ship["name"], str(reply["text"]).left(200)])
			continue
		colours[read["engines"]] = int(colours.get(read["engines"], 0)) + 1
		styles[read["style"]] = int(styles.get(read["style"], 0)) + 1
		out.append("- **%s**, \"%s\"; travels: \"%s\" (%.1f s): %s, %s" % [ship["name"], str(ship["description"]).left(110), ship["sheet"]["travel"], reply["ms"] / 1000.0, read["engines"], read["style"]])
	out.append("\n**%d flags; colours: %s; styles: %s; an ask %.1f s on average.**" % [flags,
		", ".join(colours.keys().map(func(k: String) -> String: return "%s %d" % [k, colours[k]])),
		", ".join(styles.keys().map(func(k: String) -> String: return "%s %d" % [k, styles[k]])), total / ships.size()])
	DirAccess.make_dir_recursive_absolute("res://reports/ship_bob")
	var file := FileAccess.open("res://reports/ship_bob/%s-engines.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(out))


## The Look stage's ask, the same twelve ships: the seven sliders, what the wear is, the glow's colour and the
## lights the storyteller starts each with. Writes reports/ship_bob/<label>-look.md.
@warning_ignore("unused_parameter")
func test_twelve_ships_looks(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# Each ship's look to start with, live: %s\n" % label, "Twelve ships, qwen3.5:9b, each asked as the Look stage asks. The dials, 0 to 10: %s.\n" % ", ".join(ShipLooks.DIALS.map(func(d: Dictionary) -> String: return str(d["words"])))]
	var colours := {}
	for id: String in ShipMoves.ENGINES:
		if id != "none":
			colours[id] = ShipMoves.ENGINES[id]
	var ships := []
	for from: Dictionary in StartingShips.SHIPS:
		ships.append({"name": from["name"], "description": from["description"], "sheet": {"travel": from["travel"]}})
	for more: Array in MORE:
		ships.append({"name": more[0], "description": more[1], "sheet": {"travel": more[3]}})
	var flags := 0
	var total := 0.0
	var off_middle := 0
	for ship: Dictionary in ships:
		var q := ShipLooks.question(ship, colours, ShipMoves.LAMPS)
		var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
		assert_bool(reply["ok"]).override_failure_message("%s: %s" % [ship["name"], reply["error"]]).is_true()
		total += reply["ms"] / 1000.0
		var read := ShipLooks.answer_read(JSON.parse_string(str(reply["text"])), colours, ShipMoves.LAMPS)
		if read.is_empty():
			flags += 1
			out.append("- **%s**: *(flag: the answer was no use: %s)*" % [ship["name"], str(reply["text"]).left(300)])
			continue
		var tens: Array = read["values"].map(func(v: float) -> int: return roundi(v * 10.0))
		if tens[2] != 5 or tens[3] != 5 or tens[4] != 5:
			off_middle += 1
		out.append("- **%s**, \"%s\"; travels: \"%s\" (%.1f s): %s; worn with %s; glow %s; lights: %s" % [ship["name"], str(ship["description"]).left(110), ship["sheet"]["travel"], reply["ms"] / 1000.0,
			", ".join(range(tens.size()).map(func(i: int) -> String: return "%s %d" % [ShipLooks.DIALS[i]["words"], tens[i]])), read["kind"], read["glow"],
			", ".join(read["lamps"]) if not read["lamps"].is_empty() else "none"])
	out.append("\n**%d flags; %d of %d moved brightness, colour or tint off the middle; an ask %.1f s on average.**" % [flags, off_middle, ships.size(), total / ships.size()])
	DirAccess.make_dir_recursive_absolute("res://reports/ship_bob")
	var file := FileAccess.open("res://reports/ship_bob/%s-look.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(out))
