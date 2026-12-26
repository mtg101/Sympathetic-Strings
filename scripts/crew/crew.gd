extends RefCounted
# gdlint: disable=max-line-length
## The ship's crew (concept: "The ship's channel"; Russell, 25 Dec 2026): three heads of department who talk on
## the ship's channel beside its own AI, made once for a ship and kept with it (ship["crew"]). Code owns who
## they can be (golden rule 3): the nine departments, and each one's manner and the thing they go on about, by
## dice seeded from the ship's own words. The words model names them and says a line about each. The sheet's
## Crew line is the captain's quick description of who's aboard (Russell, 25 Dec 2026: a description the three
## are made from, as the hum is from the Hum; the three themselves are kept apart from it, in ship["crew"]):
## where it's written the words model makes the three from it and picks the departments that fit, from code's
## nine and no other, and never speaks against what was written (rule 4). An empty Crew line: code rolls the
## departments. "None": nobody's aboard and the ship talks alone. With no words model they're known by their
## departments. Made in the yard's Crew step (crew_stage.gd), where one can be asked again or typed over; a
## ship launched without them gets them in flight (chatterer.gd). ASKS answers at most there (rule 1).
##
## Each has a portrait too (portrait.gd), kept on their card.

const SeededRng = preload("res://scripts/util/seeded_rng.gd")

## How many crew a ship has beside its AI (never more: rule 1), and how often a flying ship's are asked for.
const COUNT := 3
const ASKS := 2
const NAME_LIMIT := 24
const ABOUT_LIMIT := 120
## The id every message of the ship's own AI carries.
const SHIP := "ship"
const DEPARTMENTS := ["engineering", "security", "medical", "logistics", "the bridge", "comms", "science", "the galley", "navigation"]
const MANNERS := ["dry", "cheerful", "anxious", "blunt", "dreamy", "sarcastic", "earnest", "gossipy", "grumpy", "gentle", "pedantic", "superstitious"]
const THINGS := ["their own cooking", "home", "the noises the engines make", "an old injury", "a collection of small odd things", "a pet theory about wormholes",
	"their mother", "money they're owed", "the old names of the stars", "a book they're writing", "how little sleep they get", "luck and omens"]
## What the captain writes on the Crew line to have nobody aboard.
const NOBODY := ["none", "no crew", "nobody", "no one", "no-one", "just the ship", "alone"]
const SYSTEM := "You name the heads of department of a spaceship's crew for a space game, from its captain's own words about the ship. For each you give a name that suits this ship and one short line about them. Never contradict what the captain wrote. A name is what a person is called, a first name or a first and last name (\"Mara Hush\"): never their job, rank or title (not \"Chef Miller\", not \"Officer Halloway\") and never a word for their manner (not \"Grumpy\")."


## The sheet's Crew line, as written.
static func line(ship: Dictionary) -> String:
	return str(ship.get("sheet", {}).get("crew", "")).strip_edges()


## Whether the captain wrote that nobody's aboard.
static func nobody(ship: Dictionary) -> bool:
	return line(ship).to_lower().trim_suffix(".") in NOBODY


## Whether a ship's crew is settled: made, known by their departments, or nobody.
static func settled(ship: Dictionary) -> bool:
	return ship.has("crew")


## The dice's seed for a ship's crew: its own, from its name and words.
static func seed_of(ship: Dictionary) -> int:
	return absi(hash(str(ship.get("name", "")) + str(ship.get("description", "")) + line(ship)))


## Code's roll of the crew: COUNT cards, each a different department, manner and thing ({id, dept, manner, thing}).
static func rolled(crew_seed: int) -> Array:
	var rng := SeededRng.make(crew_seed, "crew")
	var depts := DEPARTMENTS.duplicate()
	var manners := MANNERS.duplicate()
	var things := THINGS.duplicate()
	var cards := []
	for i in COUNT:
		cards.append({"id": "c%d" % (i + 1), "dept": depts.pop_at(rng.randi_range(0, depts.size() - 1)),
			"manner": manners.pop_at(rng.randi_range(0, manners.size() - 1)), "thing": things.pop_at(rng.randi_range(0, things.size() - 1))})
	return cards


## One card rolled afresh for a person asked again (the nth such ask): its manner and thing new, its id and
## department kept.
static func rerolled(card: Dictionary, crew_seed: int, nth: int) -> Dictionary:
	var rng := SeededRng.make(crew_seed, "crew again %d" % nth)
	var next := {"id": card["id"], "dept": card["dept"]}
	next["manner"] = MANNERS[rng.randi_range(0, MANNERS.size() - 1)]
	next["thing"] = THINGS[rng.randi_range(0, THINGS.size() - 1)]
	return next


## The question for the words model: a name and a line for each rolled card; with a Crew line written, the
## department of each too, from code's list. {messages, schema}
static func question(ship: Dictionary, cards: Array) -> Dictionary:
	var picks := line(ship) != ""
	var lines := [_ship_line(ship)]
	var rows := []
	for i in cards.size():
		var whose := "A head of department" if picks else "The head of %s" % cards[i]["dept"]
		rows.append("%d. %s, who is %s and goes on about %s." % [i + 1, whose, cards[i]["manner"], cards[i]["thing"]])
	var item := {"type": "object", "required": ["name", "about"], "properties": {"name": {"type": "string"}, "about": {"type": "string"}}}
	if picks:
		lines.append("The captain's quick description of the crew: %s\nMake the three from that description: every one of them must plainly belong to the crew it describes. Use a name it gives; where it says what someone is or is like, that's what they are, and the rolled manner is only for what it leaves unsaid." % line(ship))
		lines.append("The three heads of department, as rolled:\n%s" % "\n".join(rows))
		lines.append("For each, in that order: its \"department\", the one of these that best fits what the captain wrote (%s; no department twice), a \"name\" (at most %d letters) and \"about\": one short line on who they are aboard (at most %d letters)." % [", ".join(DEPARTMENTS), NAME_LIMIT, ABOUT_LIMIT])
		item["required"] = ["department", "name", "about"]
		item["properties"]["department"] = {"type": "string", "enum": DEPARTMENTS}
	else:
		lines.append("The three heads of department, as rolled:\n%s" % "\n".join(rows))
		lines.append("Give each, in that order, a \"name\" (at most %d letters) and \"about\": one short line on who they are aboard (at most %d letters)." % [NAME_LIMIT, ABOUT_LIMIT])
	var schema := {"title": "crew", "type": "object", "required": ["crew"],
		"properties": {"crew": {"type": "array", "minItems": cards.size(), "maxItems": cards.size(), "items": item}}}
	return {"messages": [{"role": "system", "content": SYSTEM}, {"role": "user", "content": "\n\n".join(lines)}], "schema": schema}


## An answer read as a crew: every card named, no name twice; with a Crew line, each department from code's
## list and none twice. [] if it's no use.
static func read(ship: Dictionary, cards: Array, answer: Variant) -> Array:
	var given: Variant = (answer as Dictionary).get("crew", []) if answer is Dictionary else []
	if not (given is Array) or (given as Array).size() < cards.size():
		return []
	var picks := line(ship) != ""
	var crew := []
	var names := {}
	var depts := {}
	for i in cards.size():
		var each: Variant = given[i]
		if not (each is Dictionary):
			return []
		var card: Dictionary = cards[i].duplicate()
		if picks:
			card["dept"] = str(each.get("department", "")).strip_edges().to_lower()
		var named := str(each.get("name", "")).strip_edges().left(NAME_LIMIT)
		if named == "" or names.has(named.to_lower()) or depts.has(card["dept"]) or not card["dept"] in DEPARTMENTS:
			return []
		names[named.to_lower()] = true
		depts[card["dept"]] = true
		card["name"] = named
		card["about"] = str(each.get("about", "")).strip_edges().left(ABOUT_LIMIT)
		crew.append(card)
	return crew


## An answer kept with a flying ship, counted either way. Whether it gave a crew.
static func apply(ship: Dictionary, cards: Array, answer: Variant) -> bool:
	ship["crew_asks"] = int(ship.get("crew_asks", 0)) + 1
	var crew := read(ship, cards, answer)
	if crew.is_empty():
		return false
	ship["crew"] = crew
	return true


## The question for one person asked again: a new name and line for this card, unlike the others aboard.
static func again_question(ship: Dictionary, crew: Array, card: Dictionary) -> Dictionary:
	var lines := [_ship_line(ship)]
	if line(ship) != "":
		lines.append("The captain's quick description of the crew: %s" % line(ship))
	var others := crew.filter(func(c: Dictionary) -> bool: return str(c["id"]) != str(card["id"])).map(func(c: Dictionary) -> String: return "%s, head of %s" % [c["name"], c["dept"]])
	lines.append("Already aboard: %s." % "; ".join(others))
	lines.append("One more, someone new: the head of %s: %s; goes on about %s. Give a \"name\" (at most %d letters, unlike the others') and \"about\": one short line on who they are aboard (at most %d letters)." % [card["dept"], card["manner"], card["thing"], NAME_LIMIT, ABOUT_LIMIT])
	var schema := {"title": "crew member", "type": "object", "required": ["name", "about"], "properties": {"name": {"type": "string"}, "about": {"type": "string"}}}
	return {"messages": [{"role": "system", "content": SYSTEM}, {"role": "user", "content": "\n\n".join(lines)}], "schema": schema}


## An answer to again_question read as that person ({} if it's no use: no name, or another's).
static func read_again(crew: Array, card: Dictionary, answer: Variant) -> Dictionary:
	var named := str(answer.get("name", "")).strip_edges().left(NAME_LIMIT) if answer is Dictionary else ""
	if named == "" or crew.any(func(c: Dictionary) -> bool: return str(c["id"]) != str(card["id"]) and str(c["name"]).to_lower() == named.to_lower()):
		return {}
	var next: Dictionary = card.duplicate()
	next["name"] = named
	next["about"] = str(answer.get("about", "")).strip_edges().left(ABOUT_LIMIT)
	return next


## The crew known only by their departments ("Head of engineering"): with no words model, or its answers no use.
static func plain(cards: Array) -> Array:
	return cards.map(func(card: Dictionary) -> Dictionary:
		var known: Dictionary = card.duplicate()
		known["name"] = plain_name(card)
		known["about"] = ""
		return known)


static func plain_name(card: Dictionary) -> String:
	return "Head of %s" % card["dept"]


## Who a message's from, by name: the ship's own name for its AI, a crew member's, "" for nobody known.
static func called(game: Dictionary, who: String) -> String:
	var ship: Dictionary = game.get("ship", {})
	if who == SHIP:
		var ship_name := str(ship.get("name", "")).strip_edges()
		return ship_name if ship_name != "" else "The ship"
	for each: Dictionary in ship.get("crew", []):
		if str(each["id"]) == who:
			return str(each["name"])
	return ""


## One of the crew in full, for a hover: their department, their line, and what code rolled of them.
static func details(card: Dictionary) -> String:
	var lines := ["Head of %s." % card.get("dept", "a department")]
	if str(card.get("about", "")).strip_edges() != "":
		lines.append(str(card["about"]).strip_edges())
	if card.has("manner"):
		lines.append("%s. Goes on about %s." % [str(card["manner"]).capitalize(), card.get("thing", "nothing much")])
	return "\n".join(lines)


## Whoever a message is from, in full, for a hover ({heading, text}; {} nobody known): one of the crew, or the
## ship's own AI and how it talks.
static func hover(game: Dictionary, who: String) -> Dictionary:
	var ship: Dictionary = game.get("ship", {})
	if who == SHIP:
		var manner := str(ship.get("sheet", {}).get("personality", "")).strip_edges()
		return {"heading": called(game, SHIP), "text": "Your ship itself.%s" % ("\nHow it talks: %s." % manner.trim_suffix(".") if manner != "" else "")}
	for each: Dictionary in ship.get("crew", []):
		if str(each["id"]) == who:
			return {"heading": str(each["name"]), "text": details(each)}
	return {}


static func _ship_line(ship: Dictionary) -> String:
	var ship_name := str(ship.get("name", "")).strip_edges()
	return "The ship: %s. %s" % [ship_name if ship_name != "" else "unnamed", str(ship.get("description", "")).strip_edges()]
