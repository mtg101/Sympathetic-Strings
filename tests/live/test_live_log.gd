extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## The captain's log, live (run_tests.py --llm test_live_log: needs Ollama with qwen3.5:9b and the graphics card
## free): five systems rolled by code and worded by the 9B as the game does (every layer), a different stay
## played out in each by code (set tries with code's own dice for how they went: put right and a resonance
## taken; one part back and left; passed through; a sour part and the resonance left behind; all gone wrong),
## then each one's entry asked exactly as the game asks (captains_log.gd), for the concept's example ship.
## Writes a report to read (reports/log_live/<label>.md: each stay's facts, the entry, the time, and flags: an
## entry left empty, over its limit before code cut it, more than four sentences, not in the first person, a
## list or a heading, the captain called he or she). Whether it adds things that didn't happen is read by hand. For prompt tuning measured
## on the same seeds (llm-tuning.md).

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const Resonance = preload("res://scripts/galaxy/resonance.gd")
const CaptainsLog = preload("res://scripts/galaxy/captains_log.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")

const SEEDS := [1, 2, 3, 4, 5]
const SHIP := {"name": "The Lantern Whale", "description": "An old whaling tender, refitted for the stars: a long barnacled hull of black iron, with brass singing pipes along its spine.",
	"sheet": {"personality": "dry, fond of the captain, and never impressed", "keynote": {"what": "Whale-song pipes that can sing a lost part back", "cost": "they only know sad songs"}}}
## What the captain tries, by how well code's told it fits (the judge isn't asked here: the log never sees the fit).
const TRIES := [["Sing the lost part back through the whale-song pipes, slow and low", "good"], ["Ask whoever's here what they need, and listen", "fair"],
	["Ram it with the hull", "poor"], ["Lower a line and haul it clear", "fair"], ["Turn every lamp on it and wait", "poor"], ["Sing again, quieter", "good"]]
## Each seed's stay: how many tries at the first and second place, and what's done about the resonance (if owed).
const STAYS := {1: [6, 6, "take"], 2: [4, 0, ""], 3: [0, 0, ""], 4: [6, 6, "leave"], 5: [2, 1, ""]}


@warning_ignore("unused_parameter")
func test_five_stays_entries(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# The captain's log, live: %s\n" % label, "Five stays (seeds %s), qwen3.5:9b, one ask an entry. The ship: %s, %s\n" % [", ".join(SEEDS.map(str)), SHIP["name"], SHIP["sheet"]["personality"]]]
	var flags := 0
	var times := []
	for roll_seed: int in SEEDS:
		var sys := Galaxy.system(roll_seed, 1, "Next", Vector2.ZERO)
		for layer: String in SystemWords.left(sys):
			var asked := SystemWords.question(sys, layer)
			var got: Dictionary = await words.ask_json(asked["messages"], asked["schema"])
			if got["ok"]:
				SystemWords.apply(sys, layer, JSON.parse_string(str(got["text"])))
		var held: Array = sys["trouble"]["parts"].filter(func(p: Dictionary) -> bool: return str(p["at"]) != "")
		for i in held.size():
			for t in int(STAYS[roll_seed][i]):
				if str(held[i]["state"]) != "lost":
					break
				var rolled := Trouble.outcome(roll_seed, sys, held[i], str(TRIES[t][1]))
				Trouble.keep(held[i], str(TRIES[t][0]), str(TRIES[t][1]), rolled, Trouble.cost(roll_seed, sys, held[i]) if rolled == "works at a cost" else {}, "")
		if Trouble.solved(sys):
			Galaxy.find_way(sys, roll_seed)
			if str(STAYS[roll_seed][2]) == "take":
				Resonance.pick(SHIP.duplicate(true), sys, roll_seed, 0)
			elif str(STAYS[roll_seed][2]) == "leave":
				Resonance.leave(sys)
		var game := {"jumps": roll_seed, "galaxy": {"seed": roll_seed, "systems": {str(sys["id"]): sys}}}
		var entry := CaptainsLog.enter(game, sys)
		var q := CaptainsLog.question(SHIP, sys, entry)
		var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
		assert_bool(reply["ok"]).override_failure_message("seed %d: %s" % [roll_seed, reply["error"]]).is_true()
		var raw: Variant = JSON.parse_string(str(reply["text"]))
		var said := str(raw.get("entry", "")).strip_edges() if raw is Dictionary else ""
		CaptainsLog.keep(entry, raw)
		times.append(reply["ms"] / 1000.0)
		var found := []
		if said == "":
			found.append("left empty")
		if said.length() > CaptainsLog.LIMIT:
			found.append("over its limit (%d letters)" % said.length())
		var sentences := said.split(". ", false).size()
		if sentences > 4:
			found.append("%d sentences" % sentences)
		if not (" " + said).contains(" I ") and not said.contains("I'"):
			found.append("not in the first person")
		if said.contains("\n") or said.contains("- ") or said.contains("#") or said.contains(":"):
			found.append("a list, a heading or a colon")
		if [" he ", " she ", " his ", " her ", " him "].any(func(word: String) -> bool: return (" " + said.to_lower()).contains(word)):
			found.append("the captain called he or she")
		flags += found.size()
		out.append("## Seed %d: %s (%s), %.1f s\n" % [roll_seed, sys["name"], sys["mood"], reply["ms"] / 1000.0])
		out.append("What was wrong: %s\n" % SystemWords.look(sys, "trouble"))
		out.append("The facts:\n%s\n" % "\n".join(entry["facts"].map(func(line: String) -> String: return "- " + line)))
		out.append("**%s**\n\n> %s\n\nFlags: %s\n" % [CaptainsLog.heading(entry), CaptainsLog.text(entry), ", ".join(found) if not found.is_empty() else "none"])
	out.append("**%d flags in %d entries; %.1f s an ask on average.**" % [flags, SEEDS.size(), times.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / maxf(times.size(), 1.0)])
	DirAccess.make_dir_recursive_absolute("res://reports/log_live")
	var file := FileAccess.open("res://reports/log_live/%s.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(out))
