extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## The crew's portraits, live (run_tests.py --llm test_live_portraits: needs ComfyUI with Klein and the card
## free): three crew for each of the six starting ships, written here by hand so only the painter's asking is
## measured (portrait.gd's ask, exactly as the game asks), and three more written to be harder (a machine,
## a cat, a swarm). Every portrait on one sheet to look at (reports/portraits/<label>.png, a ship a column), with
## what each was asked for and how long it took beside it (<label>.md); each picture on its own in
## reports/portraits/<label>/<column>_<row>.png.
##
## Since the crew have looks (the second tuning round, 26 Dec 2026) the storyteller's asked first (needs Ollama
## with qwen3.5:9b), then unloaded so Klein has the card: each of the nine ships' crews exactly as the game asks
## (crew.gd's question: their looks, the time, any reply of no use), and those crews painted too, on a sheet of
## their own (<label>-game.png: the whole thing, end to end); and the hand-written people's looks, asked for in
## the game's own words for them (Crew.LOOKS_ASK) with who they are already given, which is this test's ask and
## not the game's: it's there so the same 21 people can be painted with looks and set beside the sheets before.
## STRINGS_NO_LOOKS=1: nobody's asked for looks, and the 21 are painted as they were before there were any.

const Crew = preload("res://scripts/crew/crew.gd")
const Portrait = preload("res://scripts/crew/portrait.gd")
const StartingShips = preload("res://tests/starting_ships.gd")
const ComfyPainter = preload("res://scripts/ai/comfy_painter.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")

const FOLDER := "user://test_live_portraits/"
## Each ship's three, in the starting ships' order: [department, name, line].
const CREWS := [
	[["the bridge", "Harl Brask", "Shouts every order, even the kind ones"], ["engineering", "Old Tam", "Mends copper by ear and swears at it gently"], ["the galley", "Ness Corrow", "Salts everything, remembers every voyage"]],
	[["engineering", "Vell", "Tends the pipes and starts the sentences"], ["science", "Orrin", "Reads the green glow and finishes them"], ["security", "Sabe", "Watches every grille, says the middle part"]],
	[["science", "Ilse Marr", "The stargazer: never looks down"], ["the galley", "Bo Fennick", "The gardener: grows supper under the windows"], ["comms", "Pip", "A child who stowed away and answers every call"]],
	[["navigation", "Jun Aldo", "The mapmaker: draws in silence, points instead of speaking"], ["the bridge", "Mara Hush", "The pilot: one raised eyebrow is an order"], ["the galley", "Tobias Reed", "The cook: quiet as rising bread"]],
	[["comms", "Felix Rue", "Leading man, always mid-soliloquy"], ["logistics", "Dame Otta", "Wardrobe mistress, counts every prop"], ["medical", "Quill", "Plays the doctor on stage and off"]],
	[["medical", "Anwen", "The eldest sister: knows the whale's every ache"], ["navigation", "Brid", "The middle sister: steers by the whale's moods"], ["engineering", "Cati", "The youngest: grew up in the fins"]],
]
## Three harder: [ship's name, ship's words, Crew line, department, name, line].
const MORE := [
	["Number Nine", "A grey box of a tug.", "Three repair robots, dented and loyal", "engineering", "Unit Bolt", "A dented repair robot who hums while it welds"],
	["The Saucer of Milk", "A round cream-coloured ship with a red stripe.", "The ship's cats run everything", "the bridge", "Captain Whiskers", "A fat ginger cat who sits on the charts"],
	["Mossback", "A squat green freighter furred with lichen.", "A swarm of fireflies that thinks as one", "navigation", "The Glimmer", "A swarm of fireflies that steers by its own light"],
]


@warning_ignore("unused_parameter")
func test_the_starting_ships_crews_painted(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm", timeout := 1200000) -> void:
	var painter: Node = auto_free(ComfyPainter.new())
	add_child(painter)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var with_looks := OS.get_environment("STRINGS_NO_LOOKS") != "1"
	var ships := []  # each [ship, its hand-written people]
	for s in StartingShips.SHIPS.size():
		var from: Dictionary = StartingShips.SHIPS[s]
		var people := []
		for c in 3:
			people.append({"id": "c%d" % (c + 1), "dept": CREWS[s][c][0], "name": CREWS[s][c][1], "about": CREWS[s][c][2]})
		ships.append([{"name": from["name"], "description": from["description"], "sheet": {"crew": from["crew"]}}, people])
	for more: Array in MORE:
		ships.append([{"name": more[0], "description": more[1], "sheet": {"crew": more[2]}}, [{"id": "c1", "dept": more[3], "name": more[4], "about": more[5]}]])
	var out := ["# The crew's portraits, live: %s\n" % label, "Klein, %d px, each asked as the game asks (portrait.gd's ask). The sheet (%s.png): a ship a column, in the order below; the last column the three harder ones.\n" % [Portrait.SIDE, label]]
	var made_crews := []  # each [column, row, ship, card]: the crews the game's own ask made
	if with_looks:
		made_crews = await _looks_asked(ships, out)
	var asks := []  # each [column, row, ship, card]
	for s in ships.size():
		for c in (ships[s][1] as Array).size():
			asks.append([mini(s, StartingShips.SHIPS.size()), c if s < StartingShips.SHIPS.size() else s - StartingShips.SHIPS.size(), ships[s][0], ships[s][1][c]])
	out.append("\n## The hand-written people, painted\n")
	var failed: int = await _painted(painter, asks, label, StartingShips.SHIPS.size() + 1, out)
	if not made_crews.is_empty():
		out.append("\n## The crews the game's ask made, painted (%s-game.png: the six ships a column each, then the harder three's crews)\n" % label)
		failed += await _painted(painter, made_crews, label + "-game", StartingShips.SHIPS.size() + MORE.size(), out)
	var folder := ProjectSettings.globalize_path("res://reports/portraits")
	var report := FileAccess.open(folder.path_join(label + ".md"), FileAccess.WRITE)
	report.store_string("\n".join(out) + "\n")
	report.close()
	assert_int(failed).is_equal(0)
	painter.unload()


## The storyteller's part, then unloaded: every ship's crew as the game asks, and the hand-written people's
## looks (put on their cards). Gives the game-made crews to paint: each [column, row, ship, card].
func _looks_asked(ships: Array, out: Array) -> Array:
	var words: Node = auto_free(OllamaWords.new())
	add_child(words)
	var made_crews := []
	var times := []
	var no_use := 0
	out.append("## The crew's ask, as the game asks (crew.gd's question), qwen3.5:9b\n")
	for s in ships.size():
		var ship: Dictionary = ships[s][0]
		var cards := Crew.rolled(Crew.seed_of(ship))
		var q := Crew.question(ship, cards)
		var reply: Dictionary = await words.ask_json(q["messages"], q["schema"])
		var read := Crew.read(ship, cards, JSON.parse_string(str(reply["text"]))) if reply["ok"] else []
		out.append("**%s** (Crew line: \"%s\"; %.1f s)%s" % [ship["name"], Crew.line(ship), reply["ms"] / 1000.0, "" if not read.is_empty() else ": **no use:** %s %s" % [reply["error"], str(reply["text"]).left(300)]])
		if read.is_empty():
			no_use += 1
			continue
		times.append(reply["ms"] / 1000.0)
		for c in read.size():
			out.append("- %s, head of %s: %s **Looks:** %s" % [read[c]["name"], read[c]["dept"], read[c]["about"], read[c]["looks"]])
			made_crews.append([s, c, ship, read[c]])
	times.sort()
	out.append("\n%d of %d crews made; an ask took %.1f to %.1f s (median %.1f).\n" % [times.size(), ships.size(), times[0] if not times.is_empty() else 0.0, times[-1] if not times.is_empty() else 0.0, times[times.size() >> 1] if not times.is_empty() else 0.0])
	out.append("## The hand-written people's looks (this test's ask: the game's words for looks, the people given)\n")
	for each: Array in ships:
		var ship: Dictionary = each[0]
		var people: Array = each[1]
		var rows := []
		for c in people.size():
			rows.append("%d. %s, the head of %s: %s." % [c + 1, people[c]["name"], people[c]["dept"], people[c]["about"]])
		var asked := "The ship: %s. %s\n\nThe captain's quick description of the crew: %s\n\nHeads of department aboard, of that crew:\n%s\n\nGive each, in that order, %s." % [
			ship["name"], ship["description"], Crew.line(ship), "\n".join(rows), Crew.LOOKS_ASK % [", true to the captain's description and to their own line", Crew.LOOKS_LIMIT]]
		var schema := {"title": "looks", "type": "object", "required": ["crew"], "properties": {"crew": {"type": "array", "minItems": people.size(), "maxItems": people.size(),
			"items": {"type": "object", "required": ["looks"], "properties": {"looks": {"type": "string"}}}}}}
		var reply: Dictionary = await words.ask_json([{"role": "system", "content": Crew.SYSTEM}, {"role": "user", "content": asked}], schema)
		var given: Variant = JSON.parse_string(str(reply["text"])) if reply["ok"] else null
		var looks: Array = given.get("crew", []) if given is Dictionary else []
		for c in people.size():
			people[c]["looks"] = str(looks[c].get("looks", "")).strip_edges().left(Crew.LOOKS_LIMIT) if c < looks.size() and looks[c] is Dictionary else ""
			no_use += int(str(people[c]["looks"]) == "")
			out.append("- %s: %s, head of %s: **%s**" % [ship["name"], people[c]["name"], people[c]["dept"], people[c]["looks"] if str(people[c]["looks"]) != "" else "NO LOOKS: %s" % reply["error"]])
	await words.unload()  # (Klein has the card from here)
	assert_int(no_use).is_equal(0)
	return made_crews


## These people painted, each as the game asks, onto one sheet (reports/portraits/<label>.png) and each on its
## own (<label>/<column>_<row>.png); what was asked and how long it took added to the report. Gives how many failed.
func _painted(painter: Node, asks: Array, label: String, columns: int, out: Array) -> int:
	var side: int = Portrait.SIDE
	var sheet := Image.create(side * columns, side * 3, false, Image.FORMAT_RGB8)
	var folder := ProjectSettings.globalize_path("res://reports/portraits")
	DirAccess.make_dir_recursive_absolute(folder.path_join(label))
	var times := []
	var failed := 0
	var at := out.size()
	for ask: Array in asks:
		var asked := Portrait.ask(ask[2], ask[3])
		var file := FOLDER.path_join("%d_%d.png" % [ask[0], ask[1]])
		var made: Dictionary = await painter.paint(asked, file)
		out.append("- **%s: %s, head of %s** (%s; %d ms): %s" % [ask[2]["name"], ask[3]["name"], ask[3]["dept"], "painted" if made["ok"] else "NOT PAINTED: %s" % made["error"], made["ms"], asked["prompt"]])
		if not made["ok"]:
			failed += 1
			continue
		times.append(int(made["ms"]))
		var image := Image.load_from_file(file)
		image.convert(Image.FORMAT_RGB8)
		if image.get_width() != side:
			image.resize(side, side)
		image.save_png(folder.path_join(label).path_join("%d_%d.png" % [ask[0], ask[1]]))
		sheet.blit_rect(image, Rect2i(0, 0, side, side), Vector2i(int(ask[0]) * side, int(ask[1]) * side))
	times.sort()
	out.insert(at, "%d of %d painted; a portrait took %d to %d ms (median %d).\n" % [times.size(), asks.size(), times[0] if not times.is_empty() else 0, times[-1] if not times.is_empty() else 0, times[times.size() >> 1] if not times.is_empty() else 0])
	sheet.save_png(folder.path_join(label + ".png"))
	print("live portraits: %s (%d of %d painted)" % [folder.path_join(label + ".png"), times.size(), asks.size()])
	return failed
