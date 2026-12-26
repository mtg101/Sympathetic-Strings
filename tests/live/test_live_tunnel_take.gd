extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## A ship's take on the wormhole tunnel, live (run_tests.py --llm test_live_tunnel_take: needs Ollama with
## qwen3.5:9b and the card free): the six starting ships' Wormhole effects, and six more written to be harder
## (plain, odd, about sound), each asked exactly as the game asks (tunnel_take.gd). Writes a report to read
## (reports/tunnel_take/<label>.md): what was made of each, with flags (an answer of no use, a take that changes
## nothing), how many different takes there were, and how often each way of opening was chosen.

const TunnelTake = preload("res://scripts/ship/tunnel_take.gd")
const StartingShips = preload("res://tests/starting_ships.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")

const MORE := [
	["Mossback", "A squat green freighter furred with lichen.", "A slow green burn, like moss growing over glass"],
	["Shriek", "A racing dart, all engine.", "Screams through in a storm of sparks"],
	["Number Nine", "A grey box of a tug.", "Nothing fancy. It goes in, it comes out."],
	["Upfall", "A ship shaped like a falling leaf.", "Unzips the sky and falls upward, humming lower and lower"],
	["The Vitrine", "A cold white ship of glass panes.", "A corridor of mirrors, six-sided, cold and white"],
	["Ropewalker", "A tangle of masts and cables.", "Knits a red rope ladder out of light and climbs it"],
]


@warning_ignore("unused_parameter")
func test_twelve_ships_takes(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# Each ship's take on the tunnel, live: %s\n" % label, "Twelve ships' Wormhole effects (the six starting ships, then six harder), qwen3.5:9b, each asked as the game asks.\n"]
	var ships := []
	for from: Dictionary in StartingShips.SHIPS:
		ships.append({"name": from["name"], "description": from["description"], "sheet": {"wormhole_effect": from["wormhole_effect"]}})
	for more: Array in MORE:
		ships.append({"name": more[0], "description": more[1], "sheet": {"wormhole_effect": more[2]}})
	var flags := 0
	var times := []
	var takes := {}
	var openings := {}
	for ship: Dictionary in ships:
		var q := TunnelTake.question(ship)
		var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
		assert_bool(reply["ok"]).override_failure_message("%s: %s" % [ship["name"], reply["error"]]).is_true()
		times.append(reply["ms"] / 1000.0)
		var take := TunnelTake.read(ship, JSON.parse_string(str(reply["text"])))
		var settled := not take.is_empty()
		if settled:
			ship["tunnel_take"] = take
		var told := TunnelTake.told(ship)
		var found := []
		if not settled:
			found.append("the answer was no use: %s" % str(reply["text"]).left(300))
		elif told == "":
			found.append("a take that changes nothing")
		flags += found.size()
		takes[told] = true
		var opening := str(ship.get("tunnel_take", {}).get("opening", "fade"))
		openings[opening] = int(openings.get(opening, 0)) + 1
		out.append("- **%s**, \"%s\" (%.1f s): %s%s" % [ship["name"], TunnelTake.words(ship), reply["ms"] / 1000.0, (told if told != "" else "as every wormhole comes") + (" [the words speak of: %s]" % ", ".join(ship.get("tunnel_take", {}).get("spoken_of", []))),
			"  *(flag: %s)*" % "; ".join(found) if not found.is_empty() else ""])
	var total: float = times.reduce(func(a: float, b: float) -> float: return a + b, 0.0)
	out.append("\n**%d flags; %d different takes of %d; openings chosen: %s; an ask %.1f s on average (the first, with the model's load, %.1f s).**" % [
		flags, takes.size(), ships.size(), ", ".join(openings.keys().map(func(k: String) -> String: return "%s %d" % [k, openings[k]])), total / ships.size(), times[0]])
	DirAccess.make_dir_recursive_absolute("res://reports/tunnel_take")
	var file := FileAccess.open("res://reports/tunnel_take/%s.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(out))


## The yard's asks, for five ships: the plain reading of the words, code's dice varying it into five, then the
## model's line for each on how it shows the words. Writes reports/tunnel_take/<label>-five.md.
@warning_ignore("unused_parameter")
func test_five_takes_for_four_ships(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# Five takes on a ship's wormhole words, live: %s\n" % label]
	var ships := []
	for i: int in [0, 1, 5]:
		var from: Dictionary = StartingShips.SHIPS[i]
		ships.append({"name": from["name"], "description": from["description"], "sheet": {"wormhole_effect": from["wormhole_effect"]}})
	ships.append({"name": MORE[2][0], "description": MORE[2][1], "sheet": {"wormhole_effect": MORE[2][2]}})
	ships.append({"name": "The Gossip Cone", "description": "A pine cone shape made of burnt orange steel and cream. Tiny clock gears peek from its center.", "sheet": {"wormhole_effect": "A swirling pile of falling autumn leaves"}})
	var own_total := 0
	var times := []
	for ship: Dictionary in ships:
		var one := TunnelTake.question(ship)
		var first: Dictionary = await words.ask_json(one["messages"], one["schema"])
		var plain := TunnelTake.read(ship, JSON.parse_string(str(first["text"])))
		var takes := TunnelTake.variants(ship, plain)
		var q := TunnelTake.readings_question(ship, takes)
		var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
		assert_bool(reply["ok"]).override_failure_message("%s: %s" % [ship["name"], reply["error"]]).is_true()
		TunnelTake.apply_readings(takes, JSON.parse_string(str(reply["text"])))
		var seconds: float = (first["ms"] + reply["ms"]) / 1000.0
		times.append(seconds)
		var own := {}
		for take: Dictionary in takes:
			if str(take.get("reading", "")) != "":
				own[str(take["reading"])] = true
		own_total += own.size()
		out.append("## %s\n\n\"%s\" (%.1f s for both asks; %d of 5 with a line of their own; the plain reading: %s)\n" % [ship["name"], TunnelTake.words(ship), seconds, own.size(), TunnelTake.told({"tunnel_take": plain})])
		for take: Dictionary in takes:
			var told := TunnelTake.told({"tunnel_take": take})
			out.append("- **%s** %s%s" % [take.get("reading", ""), told if told != "" else "as every wormhole comes", ""])
		out.append("")
	var total: float = times.reduce(func(a: float, b: float) -> float: return a + b, 0.0)
	out.append("**%d of %d takes with a line of their own; both asks %.1f s on average.**" % [own_total, ships.size() * TunnelTake.VARIANTS, total / ships.size()])
	DirAccess.make_dir_recursive_absolute("res://reports/tunnel_take")
	var file := FileAccess.open("res://reports/tunnel_take/%s-five.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(out))
