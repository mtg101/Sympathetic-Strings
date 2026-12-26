extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## The 9B inventing troubles, live (run_tests.py --llm test_live_invented_troubles: needs Ollama with qwen3.5:9b
## and the card free): eight systems (seeds 21 to 28), each worded as the game words it, then its trouble twice
## on the same seed: from code's lists as before, and invented by the 9B from two dice words (trouble.gd's
## invent). Each is worded (the "trouble" layer) and a plain try at its first place judged. Writes a report to
## read (reports/invented_live/<label>.md) with flags: an invented answer of no use, a kind or fault not
## beginning "a", "an" or "the", the same fault at both places, a fault that names no thing to act on (ends up
## word for word the kind), and how the judge marked the plain try on each (the risk: troubles nothing a ship
## could do would put right).

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const Situation = preload("res://scripts/galaxy/situation.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const StartingShips = preload("res://tests/starting_ships.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")

const PLAIN_TRY := "Go in closer, carefully, and scan it"
const SEEDS := [21, 22, 23, 24, 25, 26, 27, 28]


@warning_ignore("unused_parameter")
func test_eight_systems_listed_and_invented(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# The 9B inventing troubles, live: %s\n" % label, "Eight systems (seeds 21 to 28), qwen3.5:9b: each trouble from code's lists, then invented from two dice words, worded the same way, a plain try (\"%s\") judged at the first place.\n" % PLAIN_TRY]
	var from: Dictionary = StartingShips.SHIPS[0]
	var ship := {"name": from["name"], "description": from["description"], "sheet": {"personality": from.get("personality", ""), "keynote": {"what": from["keynote"][0], "cost": from["keynote"][1]}}}
	var flags := 0
	var used := 0
	var times := []
	var marks := {"listed": {"good": 0, "fair": 0, "poor": 0}, "invented": {"good": 0, "fair": 0, "poor": 0}}
	for roll_seed: int in SEEDS:
		var sys := Galaxy.system(roll_seed, 1, "Next", Vector2.ZERO)
		for layer: String in SystemWords.left(sys):
			if layer in ["invent", "trouble"]:
				continue
			var asked := SystemWords.question(sys, layer)
			var got: Dictionary = await words.ask_json(asked["messages"], asked["schema"])
			if got["ok"]:
				SystemWords.apply(sys, layer, JSON.parse_string(str(got["text"])))
		out.append("## Seed %d: %s (%s), dice words \"%s\" and \"%s\"\n" % [roll_seed, sys["name"], sys.get("mood", ""), sys["trouble"]["sparks"][0], sys["trouble"]["sparks"][1]])
		for which: String in ["listed", "invented"]:
			var its: Dictionary = sys.duplicate(true)
			var found := []
			if which == "listed":
				Trouble.leave_listed(its)
			else:
				var q := SystemWords.question(its, "invent")
				var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
				times.append(reply["ms"] / 1000.0)
				Trouble.invent(its, JSON.parse_string(str(reply["text"])) if reply["ok"] else null)  # (used or not, it's marked)
				if its["trouble"]["invented"]:
					used += 1
				else:
					found.append("the answer was no use: %s" % str(reply.get("text", reply.get("error", ""))).left(300))
			var places: Array = Trouble.places(its)
			var faults: Array = places.map(func(id: String) -> String: return str(Trouble.part_at(its, id)["fault"]))
			if which == "invented" and its["trouble"]["invented"]:
				for phrase: String in [str(its["trouble"]["kind"])] + faults:
					if not (phrase.begins_with("a ") or phrase.begins_with("an ") or phrase.begins_with("the ") or phrase.begins_with("A ") or phrase.begins_with("An ") or phrase.begins_with("The ")):
						found.append("doesn't begin a/an/the: \"%s\"" % phrase)
				if faults.size() > 1 and faults[0] == faults[1]:
					found.append("the same fault at both places")
				if faults.has(str(its["trouble"]["kind"])):
					found.append("a fault that's only the kind again")
			var tq := SystemWords.question(its, "trouble")
			var told: Dictionary = await words.ask_json(tq["messages"], tq["schema"])
			if told["ok"]:
				SystemWords.apply(its, "trouble", JSON.parse_string(str(told["text"])))
			var first := str(places[0])
			var jq := Situation.judge(ship, its, first, PLAIN_TRY)
			var judged: Dictionary = await words.ask_json(jq["messages"], jq["schema"])
			var fit: Array = Situation.fit_of(JSON.parse_string(str(judged["text"])) if judged["ok"] else null)
			marks[which][fit[0]] += 1
			flags += found.size()
			out.append("**%s:** %s\n" % [which.capitalize(), its["trouble"]["kind"]])
			for i in places.size():
				var id := str(places[i])
				out.append("- %s (%s): *%s*\n  - %s\n  - Goal: %s (\"%s\")" % [Galaxy.place(its, id).get("name", id), SystemWords._what_is(its, id).get_slice(", ", 1), faults[i],
					SystemWords.look(its, "wrong:" + id), SystemWords.look(its, "goal:" + id), SystemWords.look(its, "title:" + id)])
			out.append("- As a ship senses it: %s" % SystemWords.look(its, "trouble"))
			out.append("- The plain try at the first place judged **%s**: %s%s\n" % [fit[0], fit[1], "".join(found.map(func(f: String) -> String: return "\n- **Flag:** " + f))])
	var mean: float = times.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / maxf(times.size(), 1.0)
	out.append("**%d of %d invented answers used; %d flags; the invent ask %.1f s on average. The plain try judged, listed: %d good, %d fair, %d poor; invented: %d good, %d fair, %d poor.**" % [
		used, SEEDS.size(), flags, mean, marks["listed"]["good"], marks["listed"]["fair"], marks["listed"]["poor"], marks["invented"]["good"], marks["invented"]["fair"], marks["invented"]["poor"]])
	DirAccess.make_dir_recursive_absolute("res://reports/invented_live")
	var file := FileAccess.open("res://reports/invented_live/%s.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	assert_int(used).override_failure_message("fewer than half the invented troubles were usable").is_greater_equal(4)  # (measured: 6 of 8, twice)
