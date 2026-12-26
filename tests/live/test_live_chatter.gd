extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## The ship's crew and channel, live (run_tests.py --llm test_live_chatter: needs Ollama with qwen3.5:9b and the
## card free): the six starting ships each given their crew exactly as the game asks (crew.gd), the first three
## with no Crew line (code's departments), the last three with one written (the words model picks departments),
## then two bursts each as the game asks (chatter.gd): one about a fact, one of everyday talk, the second told
## the first's messages. Writes a report to read (reports/chatter_live/<label>.md) with flags: a crew answer of
## no use, a burst of no use, a message over 25 words, one that begins with a name, "he" or "she" for the captain.

const Crew = preload("res://scripts/crew/crew.gd")
const Chatter = preload("res://scripts/crew/chatter.gd")
const StartingShips = preload("res://tests/starting_ships.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")
const SeededRng = preload("res://scripts/util/seeded_rng.gd")

const CREW_LINES := ["", "", "", "Six old whalers who never learned to whisper", "My sister Odile flies her; the cook is a retired opera singer", "A doctor who hates space and two cadets"]
const FACTS := ["The ship has come out of the wormhole into a new system, Veyra's Lament.",
	"At the third moon the captain tried: \"Sing the lost part back through the hull\". How it went: works at a cost. That part of Veyra's Lament's music is back."]


@warning_ignore("unused_parameter")
func test_six_ships_crews_and_bursts(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# The ship's crew and channel, live: %s\n" % label, "The six starting ships, qwen3.5:9b: a crew each (the last three with a Crew line), then a burst about a fact and one of everyday talk.\n"]
	var flags := 0
	var crew_times := []
	var burst_times := []
	for i in StartingShips.SHIPS.size():
		var from: Dictionary = StartingShips.SHIPS[i]
		var ship := {"name": from["name"], "description": from["description"], "sheet": {"personality": from.get("personality", ""), "crew": CREW_LINES[i]}}
		var cards := Crew.rolled(Crew.seed_of(ship))
		var q := Crew.question(ship, cards)
		var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
		assert_bool(reply["ok"]).override_failure_message("%s: %s" % [ship["name"], reply["error"]]).is_true()
		crew_times.append(reply["ms"] / 1000.0)
		var read := Crew.read(ship, cards, JSON.parse_string(str(reply["text"])))
		var made := not read.is_empty()
		ship["crew"] = read
		out.append("## %s\n\nPersonality: %s. Crew line: %s. Crew ask: %.1f s.\n" % [ship["name"], from.get("personality", ""), "\"%s\"" % CREW_LINES[i] if CREW_LINES[i] != "" else "none", reply["ms"] / 1000.0])
		if not made:
			flags += 1
			out.append("- **Flag: the crew answer was no use:** %s\n" % str(reply["text"]).left(400))
			ship["crew"] = Crew.plain(cards)
		for each: Dictionary in ship["crew"]:
			var first := str(each["name"]).get_slice(" ", 0).to_lower()
			if first in Crew.MANNERS or first in ["engineer", "chef", "officer", "doctor", "dr", "head", "captain", "chief", "cadet", "lieutenant"]:
				flags += 1
				each["about"] = str(each["about"]) + "  *(flag: a name that's a title or a manner)*"
			out.append("- **%s**, head of %s (%s; goes on about %s): %s" % [each["name"], each["dept"], each["manner"], each["thing"], each["about"]])
		var game := {"ship": ship, "galaxy": {"seed": 100 + i}, "channel": []}
		for b in 2:
			var rng := Chatter.dice(game)
			var order := Chatter.speakers(game, rng)
			var topic := Chatter.topic(rng)
			var fact := str(FACTS[i % FACTS.size()]) if b == 0 else ""
			var bq := Chatter.question(game, order, fact, topic)
			var said: Dictionary = await words.ask_json(bq["messages"], bq["schema"])
			assert_bool(said["ok"]).override_failure_message("%s: %s" % [ship["name"], said["error"]]).is_true()
			burst_times.append(said["ms"] / 1000.0)
			var messages := Chatter.burst(order, JSON.parse_string(str(said["text"])))
			out.append("\n%s (%.1f s):\n" % ["About: %s" % fact if fact != "" else "Everyday: %s" % topic, said["ms"] / 1000.0])
			if messages.is_empty():
				flags += 1
				out.append("- **Flag: the burst was no use:** %s" % str(said["text"]).left(400))
			for message: Dictionary in messages:
				var says := str(message["says"])
				var found := []
				if says.split(" ", false).size() > 25:
					found.append("over 25 words")
				for each: Dictionary in ship["crew"]:
					if says.begins_with(str(each["name"]) + ":"):
						found.append("begins with a name")
				if says.begins_with(str(ship["name"]) + ":"):
					found.append("begins with a name")
				if " he " in " " + says.to_lower() + " " and "captain" in says.to_lower() or " she " in " " + says.to_lower() + " " and "captain" in says.to_lower():
					found.append("he or she near \"captain\"")
				flags += found.size()
				out.append("- **%s:** %s%s" % [Crew.called(game, str(message["who"])), says, "  *(flag: %s)*" % ", ".join(found) if not found.is_empty() else ""])
				Chatter.keep(game, message)
		out.append("")
	var mean := func(times: Array) -> float: return times.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / maxf(times.size(), 1.0)
	out.append("**%d flags; a crew ask %.1f s on average, a burst %.1f s.**" % [flags, mean.call(crew_times), mean.call(burst_times)])
	DirAccess.make_dir_recursive_absolute("res://reports/chatter_live")
	var file := FileAccess.open("res://reports/chatter_live/%s.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(out))
