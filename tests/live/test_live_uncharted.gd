extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## An uncharted system's asks, live (run_tests.py --llm test_live_uncharted: needs Ollama with qwen3.5:9b and the
## graphics card free): eight systems (seeds 21 to 28), each rolled twice on the same seed, once marked uncharted
## as jump.gd marks a system found through a Resonance wormhole (galaxy.gd's uncharted) and once charted, and
## worded by the 9B layer by layer exactly as the game asks (system_words.gd: star, sky, theme, planets, maps,
## each extra, the invented trouble, the trouble), then its resonance offers asked (five uncharted, three
## charted: resonance.gd). Writes a report to read (reports/uncharted_live/<label>.md: every look side by side,
## the times, and flags to read by: a reply that failed, a name given where none was asked, "Uncharted" said in
## a look, a capital letter in the middle of a sentence (a name made up in the prose), a word of long history).
## For prompt tuning measured on the same seeds (llm-tuning.md).

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const Resonance = preload("res://scripts/galaxy/resonance.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")

const SEEDS := [21, 22, 23, 24, 25, 26, 27, 28]
const SHIP := {"name": "The Lantern Whale", "description": "An old whaling tender, refitted for the stars: a long barnacled hull of black iron, with brass singing pipes along its spine.",
	"sheet": {"keynote": {"what": "Whale-song pipes that can sing a lost part back", "cost": "they only know sad songs"}}}
## Words that say a place is known, or long lived in: read where they come up in an uncharted system (code
## rolls life and what people built there, so not wrong of themselves).
const HISTORY := ["ancient", "centuries", "millennia", "generations", "long-settled", "legend", "famous", "known as", "called", "named", "charted", "maps", "old "]


@warning_ignore("unused_parameter")
func test_eight_systems_uncharted_and_charted(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# An uncharted system's asks, live: %s\n" % label, "Eight systems (seeds 21 to 28), qwen3.5:9b: each worded uncharted (no names asked of the storyteller, five offers) and charted (as any other system, three offers), every layer as the game asks it.\n"]
	var totals := {}
	for which: String in ["uncharted", "charted"]:
		totals[which] = {"asks": 0, "failed": 0, "names": 0, "says": 0, "capitals": 0, "history": 0, "same": 0, "plain": 0, "star": [], "extra": [], "offers": [], "all": []}
	for roll_seed: int in SEEDS:
		for which: String in ["uncharted", "charted"]:
			var sys := Galaxy.system(roll_seed, 1, "Next", Vector2.ZERO)
			if which == "uncharted":
				Galaxy.uncharted(sys, 1)  # (as jump.gd's through does, straight after the system's rolled)
			var sum: Dictionary = totals[which]
			var found := []
			var times := []
			for layer: String in SystemWords.left(sys):
				var q := SystemWords.question(sys, layer)
				var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
				sum["asks"] += 1
				var answer: Variant = JSON.parse_string(str(reply["text"])) if reply["ok"] else null
				if not reply["ok"] or not (answer is Dictionary):
					sum["failed"] += 1
					found.append("%s: no usable reply (%s)" % [layer, str(reply.get("error", reply.get("text", ""))).left(200)])
				elif which == "uncharted" and (layer == "star" or layer.begins_with("extra:")) and str(answer.get("name", "")).strip_edges() != "":
					sum["names"] += 1
					found.append("%s: a name given unasked (\"%s\"), dropped by code" % [layer, answer["name"]])
				SystemWords.apply(sys, layer, answer)
				var secs := float(reply["ms"]) / 1000.0
				times.append("%s %.1f s" % [layer, secs])
				sum["all"].append(secs)
				if layer == "star" or layer.begins_with("extra:"):
					sum["star" if layer == "star" else "extra"].append(secs)
			var sets := Resonance.ingredients(sys, roll_seed)
			var rq := Resonance.question(SHIP, sys, sets)
			var told: Dictionary = await words.ask_json(rq["messages"], rq["schema"])
			sum["asks"] += 1
			sum["offers"].append(float(told["ms"]) / 1000.0)
			if not told["ok"]:
				sum["failed"] += 1
				found.append("offers: no usable reply (%s)" % str(told.get("error", "")).left(200))
			var offers := Resonance.read(JSON.parse_string(str(told["text"])) if told["ok"] else null, sets)
			times.append("offers %.1f s" % (float(told["ms"]) / 1000.0))
			var seen := {}
			for offer: Dictionary in offers:
				if str(offer["name"]) == "An Echo":
					sum["plain"] += 1
					found.append("an offer left empty (code's plain one stood in)")
				var key := str(offer["name"]).to_lower()
				if seen.has(key):
					sum["same"] += 1
					found.append("two offers with one name: \"%s\"" % offer["name"])
				seen[key] = true
			var texts := _texts(sys)
			for id: String in texts:
				var said := str(texts[id])
				if said.contains(Galaxy.UNCHARTED_NAME) or (which == "uncharted" and said.to_lower().contains("uncharted")):
					sum["says"] += 1
					found.append("%s says \"uncharted\": %s" % [id, said])
				var capitals := _capitals(said, _known(sys))
				if not capitals.is_empty():
					sum["capitals"] += capitals.size()
					found.append("%s, a capital mid-sentence: %s" % [id, ", ".join(capitals)])
				var history := HISTORY.filter(func(word: String) -> bool: return said.to_lower().contains(word))
				if not history.is_empty():
					sum["history"] += 1
					found.append("%s, a word of history or of being known: %s" % [id, ", ".join(history)])
			out.append(_report(roll_seed, which, sys, offers, times, found))
			if which == "uncharted":
				assert_str(str(sys["name"])).override_failure_message("seed %d: the storyteller's name was kept" % roll_seed).is_equal("Uncharted 1")
			assert_str(SystemWords.look(sys, "star")).override_failure_message("seed %d, %s: no look for the star" % [roll_seed, which]).is_not_empty()
	var head := ["| | Asks | No usable reply | A name given unasked | \"Uncharted\" said in a look | Capitals mid-sentence | Looks with a word of history | Offers left empty | Offers sharing a name | Star ask | An extra's ask | Offers ask | Every ask |", "|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
	for which: String in ["uncharted", "charted"]:
		var sum: Dictionary = totals[which]
		head.append("| %s | %d | %d | %d | %d | %d | %d | %d | %d | %.1f s | %.1f s | %.1f s | %.1f s |" % [which, sum["asks"], sum["failed"], sum["names"], sum["says"], sum["capitals"], sum["history"],
			sum["plain"], sum["same"], _mean(sum["star"]), _mean(sum["extra"]), _mean(sum["offers"]), _mean(sum["all"])])
	out.insert(2, "\n".join(head) + "\n\n(The flags are for reading by, not a score: a capital mid-sentence is any capitalised word that isn't a sentence's first or a name code gave.)\n")
	DirAccess.make_dir_recursive_absolute("res://reports/uncharted_live")
	var file := FileAccess.open("res://reports/uncharted_live/%s.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(head))
	assert_int(int(totals["uncharted"]["failed"])).override_failure_message("uncharted asks with no usable reply").is_less_equal(2)


## Everything worded for a system that the player reads, by what it's of (the troubles' titles left out: they're titles).
static func _texts(sys: Dictionary) -> Dictionary:
	var texts := {}
	var words: Dictionary = sys.get("words", {})
	for key: String in words:
		if key != "done" and not key.begins_with("title:") and not key.begins_with("bands:") and words[key] is String and str(words[key]) != "":
			texts[key] = str(words[key])
	return texts


## The names code or the storyteller gave by the game's rules (the system's, its planets', its extras'), a word each.
static func _known(sys: Dictionary) -> Array:
	var known := str(sys["name"]).split(" ", false) as Array
	for body: Dictionary in sys["planets"] + sys.get("extras", []):
		known.append_array(str(body["name"]).split(" ", false) as Array)
	return known


## Capitalised words that aren't a sentence's first, nor a name the system has: a name made up in the prose.
static func _capitals(said: String, known: Array) -> Array:
	var found := []
	var start := true
	for word: String in said.split(" ", false):
		var bare := word.lstrip("\"'(“‘").rstrip("\"'.,;:!?)”’…")
		if not start and bare.length() > 1 and bare[0] != bare[0].to_lower() and not known.has(bare) and not known.has(bare.trim_suffix("'s")) and not known.has(bare.trim_suffix("’s")):
			found.append(bare)
		start = word.ends_with(".") or word.ends_with("!") or word.ends_with("?") or word.ends_with(".\"") or word.ends_with(":")
	return found


static func _mean(times: Array) -> float:
	return float(times.reduce(func(a: float, b: float) -> float: return a + b, 0.0)) / maxf(times.size(), 1.0)


## One system, one way: its dice, its words, its offers, the times, the flags.
static func _report(roll_seed: int, which: String, sys: Dictionary, offers: Array, times: Array, found: Array) -> String:
	var lines := ["## Seed %d, %s: %s\n" % [roll_seed, which, sys["name"]]]
	lines.append("*Dice:* class %s star%s; mood %s; %d planets; %d extras; trouble: %s%s.\n" % [sys["star"]["class"], ", with a class %s companion" % sys["companion"]["class"] if not sys["companion"].is_empty() else "",
		sys["mood"], sys["planets"].size(), sys["extras"].size(), sys["trouble"]["kind"], " (invented)" if bool(sys["trouble"].get("invented", false)) else " (the lists')"])
	lines.append("- **The star, %s:** %s" % [sys["name"], SystemWords.look(sys, "star")])
	lines.append("- **The sky:** %s" % SystemWords.look(sys, "sky"))
	lines.append("- **The music:** %s" % "; ".join(sys.get("theme", {}).get("words", {}).values()))
	for body: Dictionary in sys["planets"]:
		lines.append("- **%s** (%s, %s life): %s" % [body["name"], body["type"], body["life"], SystemWords.look(sys, str(body["id"]))])
		if SystemWords.giant(body):
			lines.append("  - *Bands:* %s" % ", ".join(sys["words"].get("bands:" + str(body["id"]), [])))
		else:
			lines.append("  - *Map:* %s" % SystemWords.look(sys, "surface:" + str(body["id"])))
	for extra: Dictionary in sys["extras"]:
		lines.append("- **%s** (%s near %s): %s" % [extra["name"], extra["type"], Galaxy.place(sys, str(extra["near"]))["name"], SystemWords.look(sys, str(extra["id"]))])
	lines.append("- **The trouble:** %s" % SystemWords.look(sys, "trouble"))
	for part: Dictionary in sys["trouble"]["parts"]:
		var id := str(part["at"])
		if id != "":
			lines.append("  - At %s (*%s*; \"%s\"): %s Goal: %s" % [Galaxy.place(sys, id).get("name", id), part.get("fault", ""), SystemWords.look(sys, "title:" + id), SystemWords.look(sys, "wrong:" + id), SystemWords.look(sys, "goal:" + id)])
	lines.append("- **The offers:**")
	for offer: Dictionary in offers:
		lines.append("  - %s (from: %s)" % [ShipSheet.resonance_words(offer), "; ".join(offer["from"])])
	lines.append("\n*Times:* " + ", ".join(times))
	if not found.is_empty():
		lines.append("\n*Flags:*\n" + "\n".join(found.map(func(f: String) -> String: return "- " + f)))
	return "\n".join(lines) + "\n"
