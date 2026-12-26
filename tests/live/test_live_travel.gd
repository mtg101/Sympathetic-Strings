extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## Each ship's own way of travelling, live (run_tests.py --llm test_live_travel: needs Ollama with qwen3.5:9b
## and the card free): the six starting ships and six more, each asked as the yard's Movement stage asks
## (travel_take.gd: the one plain reading of How it travels, then a line for each of the five takes code's dice
## make of it). Writes a report to read (reports/travel/<label>.md): what was read from each ship's words, the
## five takes and their lines, with flags (an answer of no use; a reading with nothing to see; lines missing
## or alike), and how long the two asks took.

const TravelTake = preload("res://scripts/ship/travel_take.gd")
const StartingShips = preload("res://scripts/ship/starting_ships.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")

const MORE := [
	["Mossback", "A squat green freighter furred with lichen.", "Shedding leaves as it lumbers along"],
	["Shriek", "A racing dart, all engine.", "Gone in a flash, with a scream that climbs"],
	["Number Nine", "A grey box of a tug.", "Just goes"],
	["Upfall", "A ship shaped like a falling leaf.", "Drifts, fireflies gathering behind it"],
	["The Eel", "A long ribbon of a ship that ripples from nose to tail.", "Slips through the dark like ink in water"],
	["Anvil", "A slab of black iron, heavier than it looks.", "Space rings like a struck bell when it leaves"],
]


@warning_ignore("unused_parameter")
func test_twelve_ships_ways_of_travelling(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# Each ship's own way of travelling, live: %s\n" % label, "Twelve ships (the six starting ships, then six more), qwen3.5:9b, each asked as the Movement stage asks: the plain reading of its words, then a line for each of five takes.\n"]
	var ships := []
	for from: Dictionary in StartingShips.SHIPS:
		ships.append({"name": from["name"], "description": from["description"], "sheet": {"travel": from["travel"]}})
	for more: Array in MORE:
		ships.append({"name": more[0], "description": more[1], "sheet": {"travel": more[2]}})
	var flags := 0
	var read_times := []
	var line_times := []
	var trails := {}
	for ship: Dictionary in ships:
		var q := TravelTake.question(ship)
		var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
		assert_bool(reply["ok"]).override_failure_message("%s: %s" % [ship["name"], reply["error"]]).is_true()
		read_times.append(reply["ms"] / 1000.0)
		var plain := TravelTake.read(ship, JSON.parse_string(str(reply["text"])))
		out.append("## %s: \"%s\"\n" % [ship["name"], TravelTake.words(ship)])
		if plain.is_empty():
			flags += 1
			out.append("*(flag: the answer was no use: %s)*\n" % str(reply["text"]).left(200))
			continue
		var read_as := TravelTake.told({"travel_take": plain})
		trails[str(plain.get("trail", "none"))] = int(trails.get(str(plain.get("trail", "none")), 0)) + 1
		var nothing := "" if TravelTake.shows(plain) else " *(flag: nothing to see was read from the words)*"
		flags += 0 if TravelTake.shows(plain) else 1
		out.append("Read as (%.1f s): %s; the words speak of: %s.%s\n" % [reply["ms"] / 1000.0, read_as if read_as != "" else "nothing", ", ".join(plain.get("spoken_of", [])) if plain.has("spoken_of") else "none of the open parts", nothing])
		var five := TravelTake.variants(ship, plain)
		var lq := TravelTake.readings_question(ship, five)
		var lines: Dictionary = await words.ask_json(lq["messages"], lq["schema"])
		assert_bool(lines["ok"]).override_failure_message("%s's lines: %s" % [ship["name"], lines["error"]]).is_true()
		line_times.append(lines["ms"] / 1000.0)
		TravelTake.apply_readings(five, JSON.parse_string(str(lines["text"])))
		var said := {}
		for i in five.size():
			var line := str(five[i].get("reading", ""))
			var flag := ""
			if line == "":
				flag = " *(flag: no line)*"
			elif said.has(line):
				flag = " *(flag: the same line as another)*"
			flags += 0 if flag == "" else 1
			said[line] = true
			out.append("%d. %s: \"%s\"%s" % [i + 1, TravelTake.told({"travel_take": five[i]}), line, flag])
		out.append("")
	var sum := func(times: Array) -> float: return times.reduce(func(a: float, b: float) -> float: return a + b, 0.0)
	out.append("**%d flags; trails read: %s; the reading %.1f s on average, the five lines %.1f s.**" % [
		flags, str(trails), sum.call(read_times) / maxi(read_times.size(), 1), sum.call(line_times) / maxi(line_times.size(), 1)])
	DirAccess.make_dir_recursive_absolute("res://reports/travel")
	var file := FileAccess.open("res://reports/travel/%s.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(out))
