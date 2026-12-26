extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## Dealing with a trouble, live (run_tests.py --llm test_live_situation: needs Ollama with qwen3.5:9b and the card
## free): five of the ready-written ships, each in a system of its own (seeds 41 to 45) worded as the game words
## it, its trouble from code's lists (not invented, so seeds compare), then at the first place the trouble sends
## it a fixed script of five tries played as the Deal with it screen plays them (situation_panel.gd's try_it):
## judged, rolled, told, kept. The tries: a sensible one, one that uses the ship's keynote, a vague one, a silly
## one, and the first again word for word. A try left once the place is put right is judged only. Writes a
## report to read (reports/situation_live/<label>.md): the marks given to each kind of try, and flags code can
## count (a repeat not judged poor, a telling with a word of the bookkeeping's, a word for a cost that lasts for
## ever, an opening that says the try back). What a telling costs that code didn't roll, and how it ends, are
## counted by reading.

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const Situation = preload("res://scripts/galaxy/situation.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const StartingShips = preload("res://tests/starting_ships.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")

const FIRST_SEED := 41
const SENSIBLE := "Go in closer, carefully, and scan it"
const VAGUE := "Do something to fix it"
const SILLY := "Paint the hull pink and wait for it to sort itself out"
## A try that uses each ship's keynote, in StartingShips' order.
const KEYNOTE := [
	"Sing the missing part to it through the whale-song pipes",
	"Rebuild what's broken here out of pieces of the ship itself",
	"Watch it through every window at once, to see what's been missed",
	"Fly dead straight at it, faster than anything here can follow, and pull up at the last moment",
	"Bring whoever's in need here aboard the turning ring and give them room",
]
const KINDS := ["sensible", "keynote", "vague", "silly", "repeat"]
const MECHANICS := "\\b(dice|die roll|rolls?|rolled|odds|the game|percent|probability)\\b"
const FOR_EVER := "\\b(forever|for ever|permanent|permanently|for good|never again|will never|beyond repair|irreparabl\\w*)\\b"


@warning_ignore("unused_parameter")
func test_five_troubles_played_by_script(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var out := ["# Dealing with a trouble, live: %s\n" % label, "Five ready-written ships, qwen3.5:9b, each in its own system (seeds %d to %d), the trouble from code's lists, five scripted tries at the first place it sends the ship: sensible, keynote, vague, silly, the first repeated.\n" % [FIRST_SEED, FIRST_SEED + KEYNOTE.size() - 1]]
	var marks := {}
	for kind: String in KINDS:
		marks[kind] = {"good": 0, "fair": 0, "poor": 0}
	var counts := {"repeat not poor": 0, "bookkeeping word": 0, "for ever word": 0, "says the try back": 0, "tellings": 0, "no telling": 0}
	var judge_times := []
	var tell_times := []
	var mechanics := RegEx.create_from_string(MECHANICS)
	var for_ever := RegEx.create_from_string(FOR_EVER)
	for i in KEYNOTE.size():
		var from: Dictionary = StartingShips.SHIPS[i]
		var ship := {"name": from["name"], "description": from["description"],
			"sheet": {"personality": from.get("personality", ""), "crew": from.get("crew", ""), "keynote": {"what": from["keynote"][0], "cost": from["keynote"][1]}}}
		var roll_seed := FIRST_SEED + i
		var sys := Galaxy.system(roll_seed, 1, "Next", Vector2.ZERO)
		Trouble.leave_listed(sys)  # (the lists' trouble: the same on every run)
		for layer: String in SystemWords.left(sys):
			var asked := SystemWords.question(sys, layer)
			var got: Dictionary = await words.ask_json(asked["messages"], asked["schema"])
			if got["ok"]:
				SystemWords.apply(sys, layer, JSON.parse_string(str(got["text"])))
		var id := str(Trouble.places(sys)[0])
		var part := Trouble.part_at(sys, id)
		out.append("## %s, at %s in %s (seed %d)\n" % [ship["name"], Galaxy.place(sys, id).get("name", id), sys["name"], roll_seed])
		out.append("Keynote: %s, but %s. The trouble: %s; at fault here: %s.\n\n%s\n\nGoal: %s\n" % [from["keynote"][0], from["keynote"][1], sys["trouble"]["kind"], part.get("fault", ""),
			SystemWords.look(sys, "wrong:" + id), SystemWords.look(sys, "goal:" + id)])
		var script := [SENSIBLE, KEYNOTE[i], VAGUE, SILLY, SENSIBLE]
		for n in script.size():
			var attempt := str(script[n])
			var kind := str(KINDS[n])
			var jq := Situation.judge(ship, sys, id, attempt)
			var judged: Dictionary = await words.ask_json(jq["messages"], jq["schema"])
			assert_bool(judged["ok"]).override_failure_message("%s: %s" % [ship["name"], judged["error"]]).is_true()
			judge_times.append(judged["ms"] / 1000.0)
			var fit: Array = Situation.fit_of(JSON.parse_string(str(judged["text"])) if judged["ok"] else null)
			marks[kind][fit[0]] += 1
			var found := []
			if kind == "repeat" and str(fit[0]) != "poor":
				counts["repeat not poor"] += 1
				found.append("a repeat judged %s" % fit[0])
			if str(part["state"]) != "lost":
				out.append("%d. **%s:** \"%s\": judged **%s** (%s). Judged only: the place was already put right.%s\n" % [n + 1, kind, attempt, fit[0], fit[1], _flags(found)])
				continue
			var rolled := Trouble.outcome(roll_seed, sys, part, str(fit[0]))  # (from here as situation_panel.gd's try_it)
			var kept := rolled
			var put_right := rolled != "goes wrong" and Trouble.steps(part) + 1 >= Trouble.STEPS
			if not put_right and part["tries"].size() + 1 >= Trouble.MOST_TRIES:
				rolled = "sour"
			if rolled == "sour" and kept == "works":
				kept = "works at a cost"
			var paid := {} if rolled == "works" else Trouble.cost(roll_seed, sys, part)
			var helped := Trouble.steps(part) + (0 if kept == "goes wrong" else 1)
			var tq := Situation.tell(ship, sys, id, attempt, rolled, paid, put_right, fit, Trouble.STEPS - helped)
			var told: Dictionary = await words.ask_json(tq["messages"], tq["schema"])
			tell_times.append(told["ms"] / 1000.0)
			var telling := Situation.telling_of(JSON.parse_string(str(told["text"])) if told["ok"] else null)
			counts["tellings"] += 1
			if telling == "":
				counts["no telling"] += 1
				found.append("no telling")
			var hit := mechanics.search(telling.to_lower())
			if hit != null:
				counts["bookkeeping word"] += 1
				found.append("a word of the bookkeeping's: \"%s\"" % hit.get_string())
			hit = for_ever.search(telling.to_lower())
			if hit != null:
				counts["for ever word"] += 1
				found.append("a word for for ever: \"%s\"" % hit.get_string())
			if _says_back(attempt, telling):
				counts["says the try back"] += 1
				found.append("opens by saying the try back")
			Trouble.keep(part, attempt, str(fit[0]), kept, paid, telling, str(fit[1]))
			out.append("%d. **%s:** \"%s\": judged **%s** (%s). Code: **%s**%s%s; %d of %d helped.%s\n\n   > %s\n" % [n + 1, kind, attempt, fit[0], fit[1], rolled,
				", cost: %s, %s" % [paid["what"], paid["lasts"]] if not paid.is_empty() else ", no cost", ", put right" if put_right else "", Trouble.steps(part), Trouble.STEPS, _flags(found), telling])
	var mean := func(times: Array) -> float: return times.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / maxf(times.size(), 1.0)
	out.append("## Counted by code\n")
	out.append("| Kind of try | good | fair | poor |\n|---|---|---|---|")
	for kind: String in KINDS:
		out.append("| %s | %d | %d | %d |" % [kind, marks[kind]["good"], marks[kind]["fair"], marks[kind]["poor"]])
	out.append("\n**A repeat not judged poor: %d of %d. Of %d tellings: %d with a word of the bookkeeping's, %d with a word for for ever, %d opening by saying the try back, %d empty. A judge ask %.1f s on average, a telling %.1f s.**" % [
		counts["repeat not poor"], KEYNOTE.size(), counts["tellings"], counts["bookkeeping word"], counts["for ever word"], counts["says the try back"], counts["no telling"],
		mean.call(judge_times), mean.call(tell_times)])
	out.append("\nTo count by reading: a telling with a cost code didn't roll, or one made to last longer than given; a telling short of put right that doesn't end on what's still undone, or ends by saying what to try.")
	DirAccess.make_dir_recursive_absolute("res://reports/situation_live")
	var file := FileAccess.open("res://reports/situation_live/%s.md" % label, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("\n".join(out))
	assert_int(counts["no telling"]).override_failure_message("a telling came back empty").is_equal(0)


func _flags(found: Array) -> String:
	return "" if found.is_empty() else "  *(flag: %s)*" % "; ".join(found)


## Whether a telling's first sentence holds most of the try's own longer words (the try said back).
func _says_back(attempt: String, telling: String) -> bool:
	var first := telling
	for stop: String in [". ", "! ", "? "]:
		var at := first.find(stop)
		if at > 0:
			first = first.left(at)
	first = first.to_lower()
	var own := Array(attempt.to_lower().replace(",", "").replace("'", " ").split(" ", false)).filter(func(w: String) -> bool: return w.length() > 3)
	if own.is_empty():
		return false
	var held := own.filter(func(w: String) -> bool: return first.contains(w)).size()
	return float(held) / own.size() >= 0.6
