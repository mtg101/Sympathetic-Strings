extends GdUnitTestSuite
# gdlint: disable=max-line-length,unused-argument
## The crew's portraits, live (run_tests.py --llm test_live_portraits: needs ComfyUI with Klein and the card
## free): three crew for each of the six starting ships, written here by hand so only the painter's asking is
## measured (portrait.gd's ask, exactly as the game asks), and three more written to be harder (a machine,
## a cat, a swarm). Every portrait on one sheet to look at (reports/portraits/<label>.png, a ship a column), with
## what each was asked for and how long it took beside it (<label>.md).

const Crew = preload("res://scripts/crew/crew.gd")
const Portrait = preload("res://scripts/crew/portrait.gd")
const StartingShips = preload("res://scripts/ship/starting_ships.gd")
const ComfyPainter = preload("res://scripts/ai/comfy_painter.gd")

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
func test_the_starting_ships_crews_painted(do_skip := OS.get_environment("STRINGS_LLM") != "1", skip_reason := "live: --llm") -> void:
	var painter: Node = auto_free(ComfyPainter.new())
	add_child(painter)
	var label := OS.get_environment("STRINGS_LABEL") if OS.get_environment("STRINGS_LABEL") != "" else Time.get_datetime_string_from_system().replace(":", "")
	var asks := []  # each [column, row, ship, card]
	for s in StartingShips.SHIPS.size():
		var from: Dictionary = StartingShips.SHIPS[s]
		var ship := {"name": from["name"], "description": from["description"], "sheet": {"crew": from["crew"]}}
		for c in 3:
			asks.append([s, c, ship, {"id": "c%d" % (c + 1), "dept": CREWS[s][c][0], "name": CREWS[s][c][1], "about": CREWS[s][c][2]}])
	for m in MORE.size():
		var more: Array = MORE[m]
		asks.append([StartingShips.SHIPS.size(), m, {"name": more[0], "description": more[1], "sheet": {"crew": more[2]}}, {"id": "c1", "dept": more[3], "name": more[4], "about": more[5]}])
	var side: int = Portrait.SIDE
	var sheet := Image.create(side * (StartingShips.SHIPS.size() + 1), side * 3, false, Image.FORMAT_RGB8)
	var out := ["# The crew's portraits, live: %s\n" % label, "Klein, %d px, each asked as the game asks (portrait.gd's ask). The sheet (%s.png): a ship a column, in the order below; the last column the three harder ones.\n" % [side, label]]
	var times := []
	var failed := 0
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
		sheet.blit_rect(image, Rect2i(0, 0, side, side), Vector2i(int(ask[0]) * side, int(ask[1]) * side))
	times.sort()
	out.insert(2, "%d of %d painted; a portrait took %d to %d ms (median %d).\n" % [times.size(), asks.size(), times[0] if not times.is_empty() else 0, times[-1] if not times.is_empty() else 0, times[times.size() >> 1] if not times.is_empty() else 0])
	var folder := ProjectSettings.globalize_path("res://reports/portraits")
	DirAccess.make_dir_recursive_absolute(folder)
	sheet.save_png(folder.path_join(label + ".png"))
	var report := FileAccess.open(folder.path_join(label + ".md"), FileAccess.WRITE)
	report.store_string("\n".join(out) + "\n")
	report.close()
	print("live portraits: %s (%d of %d painted)" % [folder.path_join(label + ".png"), times.size(), asks.size()])
	assert_int(failed).is_equal(0)
	painter.unload()
