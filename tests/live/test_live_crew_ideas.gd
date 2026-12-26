extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## The crew's help with a trouble, live (run_tests.py --llm test_live_crew_ideas: needs Ollama with qwen3.5:9b and
## the card free): the six starting ships, each in a system of its own worded as the game words it, its crew
## made as the game asks, then at the first place the trouble sends it: the crew's ideas (ideas.gd), each judged
## as a try would be (situation.gd), beside a plain try of the captain's judged, rolled and told, and one of the
## crew's word on that. Writes a report to read (reports/crew_ideas_live/<label>.md) with flags: an ideas answer
## of no use, fewer ideas than crew, an idea over 18 words or beginning with its speaker's name, no word, a word
## over 20 words; and how the judge marked the ideas against the plain try (the risk: the crew's ideas being
## the best tries going).

const Crew = preload("res://scripts/crew/crew.gd")
const Ideas = preload("res://scripts/crew/ideas.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const Situation = preload("res://scripts/galaxy/situation.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const StartingShips = preload("res://tests/starting_ships.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")

const PLAIN_TRY := "Go in closer, carefully, and scan it"


@warning_ignore("unused_parameter")
func test_six_ships_crews_ideas_and_a_word(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# The crew's help with a trouble, live: %s\n" % label, "The six starting ships, qwen3.5:9b, each in its own system (seeds 11 to 16): the crew's ideas at the first place its trouble sends it, each judged as a try; a plain try of the captain's (\"%s\") judged, rolled and told; one of the crew's word on it.\n" % PLAIN_TRY]
	var flags := 0
	var marks := {"good": 0, "fair": 0, "poor": 0}
	var plain_marks := {"good": 0, "fair": 0, "poor": 0}
	var idea_times := []
	var word_times := []
	for i in StartingShips.SHIPS.size():
		var from: Dictionary = StartingShips.SHIPS[i]
		var ship := {"name": from["name"], "description": from["description"],
			"sheet": {"personality": from.get("personality", ""), "crew": from.get("crew", ""), "keynote": {"what": from["keynote"][0], "cost": from["keynote"][1]}}}
		var roll_seed := 11 + i
		var sys := Galaxy.system(roll_seed, 1, "Next", Vector2.ZERO)
		for layer: String in SystemWords.left(sys):
			var asked := SystemWords.question(sys, layer)
			var got: Dictionary = await words.ask_json(asked["messages"], asked["schema"])
			if got["ok"]:
				SystemWords.apply(sys, layer, JSON.parse_string(str(got["text"])))
		var cards := Crew.rolled(Crew.seed_of(ship))
		var cq := Crew.question(ship, cards)
		var named: Dictionary = await words.ask_json(cq["messages"], cq["schema"])
		var crew: Array = Crew.read(ship, cards, JSON.parse_string(str(named["text"]))) if named["ok"] else []
		ship["crew"] = crew if not crew.is_empty() else Crew.plain(cards)
		var id := str(Trouble.places(sys)[0])
		var part := Trouble.part_at(sys, id)
		out.append("## %s, at %s in %s\n" % [ship["name"], Galaxy.place(sys, id).get("name", id), sys["name"]])
		out.append("%s\n\nGoal: %s\n" % [SystemWords.look(sys, "wrong:" + id), SystemWords.look(sys, "goal:" + id)])
		var q := Ideas.question(ship, sys, id, roll_seed)
		var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
		assert_bool(reply["ok"]).override_failure_message("%s: %s" % [ship["name"], reply["error"]]).is_true()
		idea_times.append(reply["ms"] / 1000.0)
		reply["data"] = JSON.parse_string(str(reply["text"]))
		var takes := Ideas.approaches(roll_seed, sys, part, ship["crew"].size())
		if not Ideas.apply(part, q["crew"], reply, false):
			flags += 1
			out.append("- **Flag: the ideas answer was no use:** %s\n" % str(reply["text"]).left(400))
		elif part["ideas"].size() < ship["crew"].size():
			flags += 1
			out.append("- **Flag: %d ideas for %d crew**" % [part["ideas"].size(), ship["crew"].size()])
		out.append("Ideas (%.1f s):\n" % (reply["ms"] / 1000.0))
		for idea: Dictionary in part.get("ideas", []):
			var who: Dictionary = ship["crew"].filter(func(c: Dictionary) -> bool: return str(c["id"]) == str(idea["who"]))[0]
			var found := []
			if str(idea["idea"]).split(" ", false).size() > 18:
				found.append("over 18 words")
			if str(idea["idea"]).begins_with(str(who["name"])):
				found.append("begins with their name")
			var jq := Situation.judge(ship, sys, id, str(idea["idea"]))
			var judged: Dictionary = await words.ask_json(jq["messages"], jq["schema"])
			var fit: Array = Situation.fit_of(JSON.parse_string(str(judged["text"])) if judged["ok"] else null)
			marks[fit[0]] += 1
			flags += found.size()
			out.append("- **%s**, head of %s (%s; approach: %s): %s%s\n  - judged **%s**: %s" % [who["name"], who["dept"], who["manner"], takes[ship["crew"].find(who)],
				idea["idea"], "  *(flag: %s)*" % ", ".join(found) if not found.is_empty() else "", fit[0], fit[1]])
		var pq := Situation.judge(ship, sys, id, PLAIN_TRY)
		var plain: Dictionary = await words.ask_json(pq["messages"], pq["schema"])
		var plain_fit: Array = Situation.fit_of(JSON.parse_string(str(plain["text"])) if plain["ok"] else null)
		plain_marks[plain_fit[0]] += 1
		var rolled := Trouble.outcome(roll_seed, sys, part, str(plain_fit[0]))
		var paid := {} if rolled == "works" else Trouble.cost(roll_seed, sys, part)
		var tq := Situation.tell(ship, sys, id, PLAIN_TRY, rolled, paid, false, plain_fit, 2 if rolled != "goes wrong" else 3)
		var told: Dictionary = await words.ask_json(tq["messages"], tq["schema"])
		var telling := Situation.telling_of(JSON.parse_string(str(told["text"])) if told["ok"] else null)
		var speaker := Ideas.speaker(roll_seed, sys, part, ship["crew"])
		Trouble.keep(part, PLAIN_TRY, str(plain_fit[0]), rolled, paid, telling, str(plain_fit[1]))
		var wq := Ideas.word_question(ship, sys, id, speaker, part["tries"][-1])
		var word: Dictionary = await words.ask_json(wq["messages"], wq["schema"])
		word_times.append(word["ms"] / 1000.0)
		var says := Ideas.word_of(JSON.parse_string(str(word["text"])) if word["ok"] else null)
		var wrong := []
		if says == "":
			wrong.append("no word")
		if says.split(" ", false).size() > 20:
			wrong.append("over 20 words")
		if says.begins_with(str(speaker["name"])):
			wrong.append("begins with their name")
		flags += wrong.size()
		out.append("\nThe captain's own: \"%s\": judged **%s**, %s%s.\n\n> %s\n" % [PLAIN_TRY, plain_fit[0], rolled, " (%s, %s)" % [paid["what"], paid["lasts"]] if not paid.is_empty() else "", telling])
		out.append("- **%s**, head of %s (%s), %.1f s: %s%s\n" % [speaker["name"], speaker["dept"], speaker["manner"], word["ms"] / 1000.0, says, "  *(flag: %s)*" % ", ".join(wrong) if not wrong.is_empty() else ""])
	var mean := func(times: Array) -> float: return times.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / maxf(times.size(), 1.0)
	out.append("**%d flags. The crew's ideas judged: %d good, %d fair, %d poor; the plain try: %d good, %d fair, %d poor. An ideas ask %.1f s on average, a word %.1f s.**" % [
		flags, marks["good"], marks["fair"], marks["poor"], plain_marks["good"], plain_marks["fair"], plain_marks["poor"], mean.call(idea_times), mean.call(word_times)])
	DirAccess.make_dir_recursive_absolute("res://reports/crew_ideas_live")
	var file := FileAccess.open("res://reports/crew_ideas_live/%s.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(out))
