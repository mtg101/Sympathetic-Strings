extends RefCounted
## The fake words model's answers to the game's own questions (fake_words.gd asks here after a test's
## scripted replies and answers): plain readings in code, the same words always the same answer,
## enough to play and test the flow with. Not meant to be good at reading or writing; the real model is.
## Just now: a system's words (system_words.gd), a name from a short list and a plain look, read from
## the facts the question gives (each planet's or extra's line: "- p2: a small ice world, no life").

const RandomShip = preload("res://scripts/ship/random_ship.gd")
const NAMES := ["Aster", "Belloc", "Cinder", "Dunmere", "Elsin", "Farrow", "Galen", "Hollis", "Ivra", "Juno", "Kestrel", "Lumen"]


## The answer to a question by its title, or null if there's no reading for it here.
static func answer(title: String, messages: Array) -> Variant:
	var asked := str(messages[-1].get("content", "")) if not messages.is_empty() else ""
	var said: Variant = null
	match title:
		"system star":
			said = {"name": _name(asked), "look": "A steady star, its light even and plain."}
		"system sky":
			said = {"look": "The galaxy's band crosses a sky of quiet stars."}
		"system planets":
			said = {"planets": _places(asked, "p", "seen from orbit")}
		"system maps":
			said = {"maps": _maps(asked)}
		"trouble invented":  # (plain: a trouble built on the first dice word, a fault for each place asked about)
			var spark := asked.get_slice("rolled by dice: \"", 1).get_slice("\"", 0)
			var made := []
			for line in asked.split("\n"):
				if line.begins_with("- ") and line.contains(": ") and not line.contains(": holds "):
					made.append({"id": line.trim_prefix("- ").get_slice(":", 0), "fault": "a keeper of %s who has gone silent" % spark})
			said = {"kind": "a trouble that began with %s" % spark, "faults": made}
		"system trouble":
			var wrong := []
			for line in asked.split("\n"):
				if line.begins_with("- ") and line.contains(": holds "):
					var here := {"id": line.get_slice(" ", 1), "title": "The Quiet Place", "goal": "Wake what has gone quiet here"}
					here["wrong"] = "Something here has gone quiet that shouldn't have."
					wrong.append(here)
			said = {"trouble": "Something in this system has gone wrong with its music.", "places": wrong}
		"situation judge":  # (plain: a try that names the ship's keynote fits well, else fairly)
			var sings := asked.get_slice("The captain tries:", 1).to_lower().contains("sing")
			said = {"fit": "good" if asked.to_lower().contains("keynote") and sings else "fair", "why": "A sensible try."}
		"situation tell":
			said = {"telling": "You try it, and the place answers: %s" % asked.get_slice("What happens: ", 1).strip_edges()}
		"crew":  # (plain: a name for each numbered card of the question; a department each, the first three, if asked to pick)
			var crew := []
			var names := ["Ansel", "Brin", "Calla", "Dov", "Esme"]
			var depts := ["engineering", "security", "medical"]
			for row in asked.split("\n"):
				if row.length() > 3 and row[0].is_valid_int() and row.substr(1, 2) == ". ":
					var one := {"name": names[crew.size() % names.size()], "about": "Keeps to the job and says so.", "looks": "A sturdy person of middle years"}
					if asked.contains("\"department\""):
						one["department"] = depts[crew.size() % depts.size()]
					crew.append(one)
			said = {"crew": crew}
		"crew member":  # (plain: someone new)
			said = {"name": "Fenn", "about": "New aboard, and glad of it.", "looks": "A lanky young person"}
		"chatter":  # (plain: a line for each numbered speaker of the question, saying what it's about)
			var topic := asked.get_slice("They're talking about: ", 1).get_slice(".", 0) if asked.contains("They're talking about: ") else "what's just happened"
			var lines := []
			for line in asked.get_slice("each from the one named:\n", 1).split("\n"):
				if line.length() > 3 and line[0].is_valid_int():
					lines.append({"from": line.get_slice(". ", 1), "says": "%s here, on %s." % [line.get_slice(". ", 1), topic]})
			said = {"messages": lines}
		"crew ideas":  # (plain: an idea for each numbered head of the question, from their department)
			var ideas := []
			for row in asked.split("\n"):
				if row.length() > 3 and row[0].is_valid_int() and row.substr(1, 2) == ". " and row.contains(", head of "):
					var dept := row.get_slice(", head of ", 1).get_slice(":", 0)
					ideas.append({"from": row.substr(3).get_slice(", head of ", 0), "idea": "Let %s have a go at it, captain." % dept})
			said = {"ideas": ideas}
		"crew word":  # (plain: whoever speaks, saying so)
			said = {"says": "%s here: noted, captain." % asked.get_slice("Who speaks: ", 1).get_slice(",", 0)}
		"random ship":  # (plain, straight from code's rolls: random_ship.gd)
			said = RandomShip.plain(asked)
		"system theme":  # (plain: code's own stand-in instruments)
			said = {"low": "a plain low drone", "high": "plain ticking", "melody": "a plain whistle", "melody_kind": "woodwinds"}
		"resonances":  # (plain: one for each numbered pair of the question)
			var offers := []
			for line in asked.split("\n"):
				if line.length() > 3 and line[0].is_valid_int() and line.substr(1, 2) == ". ":
					var of := line.substr(3).get_slice(";", 0)
					offers.append({"name": "Plain Echo %d" % (offers.size() + 1), "what": "A plain echo of %s" % of, "cost": "it hums at the wrong moments"})
			said = {"offers": offers}
		"log entry":  # (plain: the ship counting the facts it was given)
			said = {"entry": "I have logged %d things from that system. The captain did what the captain does." % asked.count("\n- ")}
		"tunnel take":  # (plain: the words read for the lists' own words; nothing guessed)
			said = _take(asked)
		"travel take":  # (plain: the words read for the lists' own words; nothing guessed)
			said = _travel(asked)
		"travel readings", "tunnel readings":  # (plain: a line for each numbered take of the question)
			var readings := []
			for row in asked.split("\n"):
				if row.length() > 3 and row[0].is_valid_int() and row.substr(1, 2) == ". ":
					readings.append("Your words, as take %d." % (readings.size() + 1))
			said = {"readings": readings}
		"ship look":  # (plain: as it came)
			said = {"shine": 3, "metal": 0, "brightness": 5, "colour": 5, "tint": 5, "wear": 0, "glow": 0, "wear_kind": "grime", "glow_colour": "blue",
				"running": false, "beacon": false, "search": false}
		"ship engines":  # (plain: a blue plume)
			said = {"colour": "blue", "style": "plume"}
		"ship bob":  # (plain: a deep slow hover, leaning well into turns, no sway)
			said = {"hover": 7, "quickness": 2, "lean": 6, "sway": 0}
		"jump lines":
			said = {"lines": ["Hold on.", "Through we go."]}
		"system extra":
			var one: Dictionary = _places(asked, "x", "made long ago, its lights still on")[0]
			said = {"name": one["name"], "look": one["look"]}
	return said


## A way of travelling read plainly from the captain's words in the question: only what the words themselves name.
static func _travel(asked: String) -> Dictionary:
	var wrote := asked.get_slice("in the captain's words: ", 1).get_slice("\n", 0).to_lower()
	var take := {"trail": "as it comes", "colour": "as it comes", "around": "as it comes", "ends": "as it comes", "sound": "as it comes", "spoken_of": []}
	for trail: String in ["streak", "motes", "bubbles", "smoke", "flakes", "sparks"]:
		if wrote.contains(trail.trim_suffix("s")):
			take["trail"] = trail
	for colour: String in ["red", "orange", "gold", "green", "teal", "blue", "violet", "pink", "white"]:
		if wrote.contains(colour):
			take["colour"] = colour
	if wrote.contains("glow"):
		take["around"] = "glow"
		take["spoken_of"].append("around")
	if wrote.contains("quiet") or wrote.contains("without a sound"):
		take["sound"] = "hushed"
		take["spoken_of"].append("sound")
	return take


## A take on the tunnel read plainly from the captain's words in the question: only what the words themselves name.
static func _take(asked: String) -> Dictionary:
	var wrote := asked.get_slice("in the captain's words: ", 1).get_slice("\n", 0).to_lower()
	var take := {"opening": "fade", "effects": []}
	for way: String in ["iris", "tear", "fold", "pierce", "spin", "swallow"]:
		if wrote.contains(way.trim_suffix("e")):
			take["opening"] = way
	for colour: String in ["red", "orange", "gold", "green", "teal", "blue", "violet", "pink", "white"]:
		if wrote.contains(colour):
			take["colour"] = colour
	if wrote.contains("hoop") or wrote.contains("ring"):
		take["effects"].append("rings")
	if wrote.contains("box"):
		take["effects"].append("flat sides")
		take["sides"] = 4
	if wrote.contains("sing"):
		take["sound"] = "rising"
	return take


## One item per "- <id>: a <what>" line of the question, its look said plainly from the line.
static func _places(asked: String, prefix: String, said: String) -> Array:
	var out := []
	for line in asked.split("\n"):
		if line.begins_with("- " + prefix):
			var id := line.get_slice(":", 0).trim_prefix("- ")
			var what := line.get_slice(":", 1).get_slice(",", 0).strip_edges()
			out.append({"id": id, "name": _name(line), "look": "%s, %s." % [what.capitalize(), said]})
	return out


## Each planet's line, "- p3 (Name): a gas giant": a plain surface for a rocky world, sandy bands for a giant.
static func _maps(asked: String) -> Array:
	var out := []
	for line in asked.split("\n"):
		if line.begins_with("- p"):
			var what := line.get_slice(": a ", 1).strip_edges()
			var giant := what.contains("giant")
			out.append({"id": line.get_slice(" ", 1), "surface": "" if giant else "Plain %s ground under thin cloud." % what, "colours": ["cream", "sand", "rust"]})
	return out


static func _name(from: String) -> String:
	return NAMES[absi(from.hash()) % NAMES.size()]
