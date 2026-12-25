extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## Resonances, live (run_tests.py --llm test_live_resonance: needs Ollama with qwen3.5:9b and the graphics card
## free): five systems rolled by code and worded by the 9B as the game does (every layer), then each one's three
## offers asked exactly as the game asks (resonance.gd), for the concept's example ship. Writes a report to read
## (reports/resonance_live/<label>.md: each offer's ingredients and words, the time, and flags: an offer left
## empty (code's plain one stood in), a cost that brings its own "but" or "yet", a grand cost (forever, a death, the captain), a gift or cost over its limit before code cut
## it, "the ship" in a gift, a gift that repeats the keynote's words). For prompt tuning measured on the same
## seeds (llm-tuning.md).

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const Resonance = preload("res://scripts/galaxy/resonance.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")

const SEEDS := [1, 2, 3, 4, 5]
const SHIP := {"name": "The Lantern Whale", "description": "An old whaling tender, refitted for the stars: a long barnacled hull of black iron, with brass singing pipes along its spine.",
	"sheet": {"keynote": {"what": "Whale-song pipes that can sing a lost part back", "cost": "they only know sad songs"}}}


@warning_ignore("unused_parameter")
func test_five_systems_offers(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# Resonances, live: %s\n" % label, "Five systems (seeds %s), qwen3.5:9b, one ask a system for its three offers. The ship: %s\n" % [", ".join(SEEDS.map(str)), Resonance.question(SHIP, {}, []).get("messages", [{}, {}])[1]["content"].get_slice("\n\n", 0)]]
	var flags := 0
	var times := []
	for roll_seed: int in SEEDS:
		var sys := Galaxy.system(roll_seed, 1, "Next", Vector2.ZERO)
		for layer: String in SystemWords.left(sys):
			var asked := SystemWords.question(sys, layer)
			var got: Dictionary = await words.ask_json(asked["messages"], asked["schema"])
			if got["ok"]:
				SystemWords.apply(sys, layer, JSON.parse_string(str(got["text"])))
		var sets := Resonance.ingredients(sys, roll_seed)
		var q := Resonance.question(SHIP, sys, sets)
		var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
		assert_bool(reply["ok"]).override_failure_message("seed %d: %s" % [roll_seed, reply["error"]]).is_true()
		var raw: Variant = JSON.parse_string(str(reply["text"]))
		var offers := Resonance.read(raw, sets)
		times.append(reply["ms"] / 1000.0)
		out.append("## Seed %d: %s (%s), %.1f s\n" % [roll_seed, sys["name"], sys["mood"], reply["ms"] / 1000.0])
		var said: Array = raw.get("offers", []) if raw is Dictionary else []
		for i in offers.size():
			var found := []
			var one: Dictionary = said[i] if i < said.size() and said[i] is Dictionary else {}
			var what := str(one.get("what", "")).strip_edges()
			var cost := str(one.get("cost", "")).strip_edges()
			var called := str(one.get("name", "")).strip_edges()
			if what == "":
				found.append("left empty")
			if called == "":
				found.append("no name")
			if ["it ", "its ", "they "].any(func(word: String) -> bool: return what.to_lower().begins_with(word)):
				found.append("the gift begins with \"it\"")
			if cost.to_lower().begins_with("but") or cost.to_lower().begins_with("yet") or cost.to_lower().contains(" but "):
				found.append("cost has its own \"but\"")
			if ["forever", "death", "dies", "captain"].any(func(word: String) -> bool: return cost.to_lower().contains(word)):
				found.append("a grand cost")
			if what.length() > Resonance.WHAT_LIMIT or cost.length() > Resonance.COST_LIMIT:
				found.append("over its limit (%d, %d letters)" % [what.length(), cost.length()])
			if what.to_lower().contains("the ship"):
				found.append("\"the ship\" in the gift")
			if what.to_lower().contains("whale-song") or what.to_lower().contains("sing a lost part"):
				found.append("repeats the keynote")
			flags += found.size()
			out.append("- **%s**\n  - From: %s\n  - Flags: %s" % [ShipSheet.resonance_words(offers[i]), "; ".join(sets[i]), ", ".join(found) if not found.is_empty() else "none"])
		out.append("")
	out.append("**%d flags in %d offers; %.1f s an ask on average.**" % [flags, SEEDS.size() * Resonance.OFFERS, times.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / maxf(times.size(), 1.0)])
	DirAccess.make_dir_recursive_absolute("res://reports/resonance_live")
	var file := FileAccess.open("res://reports/resonance_live/%s.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(out))
