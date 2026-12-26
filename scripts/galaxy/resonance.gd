extends RefCounted
# gdlint: disable=max-line-length
## Resonances earned (concept: "Resonances"): each system put right leaves something resonating in the ship,
## the player's pick of three. Code rolls each offer's ingredients from what's in the system (its star, its
## trouble, what was at fault, a place, its music: golden rule 3) and decides when one's earned (the system
## put right, once); the words model only words each pair as a resonance, a gift and its cost, told the ship's
## own words so it never contradicts them (rule 4). The offers are worded with the system's other words
## (system_writer.gd), long before its last part comes back, so the pick never waits (rule 2); if they weren't,
## code's plain ones are offered. Kept in the system (sys["offers"]: three {name, what, cost, from}; sys["resonance"]:
## which was picked, -1 for none) and the ship (ship["resonances"], six at most: ship_sheet.gd).

const SeededRng = preload("res://scripts/util/seeded_rng.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")

## How many are offered (golden rule 1), each from this many ingredients.
const OFFERS := 3
## How many a found (uncharted) system offers: a better pick for the finding (Russell, 26 Dec 2026; rule 1: five, no more).
const FOUND_OFFERS := 5
const EACH := 2
const WHAT_LIMIT := 110
const COST_LIMIT := 90
const NAME_LIMIT := 40
## A star's colour by class (as system_words.gd's, kept here so neither needs the other).
const STAR_COLOURS := {"O": "blue", "B": "blue-white", "A": "white", "F": "yellow-white", "G": "yellow", "K": "orange", "M": "deep red"}

const SYSTEM := "You write resonances for a spaceship in a space game: something a star system leaves ringing in the ship after its captain puts it right, as a sympathetic string rings when its note is played nearby. Each is one unusual thing now aboard the ship: its name, what it is and does, and what that costs. Each must make sense read on its own, by someone who has never seen the system it came from. The captain's own words about the ship are always true: never change, repeat or contradict them, and never repeat something the ship already has. Never decide what happens in the story."


## The ingredients for a system's three offers, rolled by code: OFFERS lists of EACH things from the system, no
## thing used twice. The same seed, the same ingredients.
static func ingredients(sys: Dictionary, galaxy_seed: int) -> Array:
	var star := str(sys["star"]["class"])
	var pool := ["its star, a class %s %s star" % [star, STAR_COLOURS.get(star, "pale")], "its mood, %s" % sys.get("mood", "quiet")]
	var trouble: Dictionary = sys.get("trouble", {})
	if trouble.has("kind"):
		pool.append("what broke its music: %s" % trouble["kind"])
	for part in trouble.get("parts", []):
		if part.has("fault"):
			pool.append("what was put right there: %s" % part["fault"])
	for body in sys.get("planets", []):
		pool.append("%s, %s" % [body["name"], _a(str(body.get("type", "world")))])
	for extra in sys.get("extras", []):
		pool.append("%s, %s" % [extra["name"], _a(str(extra.get("type", "thing")))])
	var theme: Dictionary = sys.get("theme", {})
	if theme.has("key"):
		pool.append("its music, %d beats a minute in %s" % [int(theme["bpm"]), theme["key"]])
	for part: String in theme.get("words", {}):
		pool.append("a sound from its music: %s" % theme["words"][part])
	var once := []
	for thing: String in pool:  # (two places can have the same thing at fault: said once)
		if not once.has(thing):
			once.append(thing)
	pool = once
	var rng := SeededRng.make(galaxy_seed, "system:%d/resonances" % int(sys.get("index", 0)))
	for i in range(pool.size() - 1, 0, -1):  # (shuffled by the system's own dice)
		var j := rng.randi_range(0, i)
		var held: String = pool[i]
		pool[i] = pool[j]
		pool[j] = held
	var sets := []
	for i in count(sys):
		sets.append(range(EACH).map(func(k: int) -> String: return str(pool[(i * EACH + k) % pool.size()])))
	return sets


## The question for the words model: each pair of ingredients worded as a resonance. {messages, schema}
static func question(ship: Dictionary, sys: Dictionary, sets: Array) -> Dictionary:
	var called := str(ship.get("name", "")).strip_edges()
	var lines := ["The ship: %s. %s" % [called if called != "" else "unnamed", str(ship.get("description", "")).strip_edges()]]
	var key := ShipSheet.keynote(ship)
	if not key.is_empty():
		lines.append("Its keynote: %s." % ShipSheet.double_edged(str(key["what"]), str(key.get("cost", ""))))
	for feature in ShipSheet.earlier_features(ship):
		lines.append("It also has: %s." % ShipSheet.double_edged(str(feature.get("feature", "")), str(feature.get("drawback", ""))))
	for r in ShipSheet.resonances(ship):
		lines.append("It already carries: %s." % ShipSheet.resonance_words(r))
	var made_of := []
	for i in sets.size():
		made_of.append("%d. %s" % [i + 1, "; and ".join(sets[i])])
	var asked := "%s\n\nThe system it has put right: %s.\n\nWrite %d resonances, in order, each made from its own pair of things from this system and from nothing else:\n%s\n\nFor each:\n- \"name\": its name, two to four words, like the title on a card (\"The Thaw Lamp\", \"Ostinato Pipes\").\n- \"what\": what it is and what it does, drawn from both its things, said plainly in under 100 letters. Begin with the thing itself, a noun (\"A red glow in the hull plates that warms frozen ground\"): never with \"it\", and no \"the ship\".\n- \"cost\": its drawback, under 80 letters. The game prints them as \"<name>: <what>, but <cost>\", so write only the words after \"but\": begin with \"it\" or \"they\" (as in \"it only works in the dark\", \"they wake everyone aboard\"). A small, lasting nuisance in the ship's day-to-day working, never a death, a curse, or anything done to the captain.\nThey must all be plainly different from each other and from what the ship already has." % [
		"\n".join(lines), sys.get("name", "a system"), sets.size(), "\n".join(made_of)]
	var item := {"type": "object", "required": ["name", "what", "cost"], "properties": {"name": {"type": "string"}, "what": {"type": "string"}, "cost": {"type": "string"}}}
	var schema := {"title": "resonances", "type": "object", "required": ["offers"], "properties": {"offers": {"type": "array", "items": item, "minItems": sets.size(), "maxItems": sets.size()}}}
	return {"messages": [{"role": "system", "content": SYSTEM}, {"role": "user", "content": asked}], "schema": schema}


## The offers read from the words model's answer, one for each set of ingredients, in order: an offer it left
## out or left without its gift is code's plain one. Each {what, cost, from: its ingredients}.
static func read(answer: Variant, sets: Array) -> Array:
	var said: Array = answer.get("offers", []) if answer is Dictionary and answer.get("offers", []) is Array else []
	var out := []
	for i in sets.size():
		var one: Variant = said[i] if i < said.size() else {}
		var what := _line(one.get("what", "") if one is Dictionary else "", WHAT_LIMIT)
		var cost := _line(one.get("cost", "") if one is Dictionary else "", COST_LIMIT)
		var called := _line(one.get("name", "") if one is Dictionary else "", NAME_LIMIT)
		out.append({"name": called, "what": what, "cost": cost, "from": sets[i]} if what != "" else plain(sets[i]))
	return out


## Code's plain offer from a pair of ingredients (no words model, or an empty answer): never stuck.
static func plain(made_of: Array) -> Dictionary:
	var first := str(made_of[0]).get_slice(": ", 1) if str(made_of[0]).contains(": ") else str(made_of[0])
	return {"name": "An Echo", "what": "An echo of %s, felt through the hull" % first, "cost": "it never quite goes quiet", "from": made_of}


## How many offers a system makes: three, or five if it was found through a Resonance wormhole (uncharted).
static func count(sys: Dictionary) -> int:
	return FOUND_OFFERS if bool(sys.get("uncharted", false)) else OFFERS


## The offers for a system: those worded for it, else code's plain ones from its ingredients.
static func offers(sys: Dictionary, galaxy_seed: int) -> Array:
	var kept: Variant = sys.get("offers", [])
	if kept is Array and (kept as Array).size() == count(sys):
		return kept
	return ingredients(sys, galaxy_seed).map(plain)


## Whether the system owes the ship a resonance: put right, and none picked or left yet.
static func owed(sys: Dictionary) -> bool:
	return Trouble.solved(sys) and not sys.has("resonance")


## Whether the ship's full: picking another means letting one go.
static func full(ship: Dictionary) -> bool:
	return ShipSheet.resonances(ship).size() >= ShipSheet.MAX_RESONANCES


## The pick made, code's bookkeeping: offer `index` of the system's goes into the ship, once a system. With the
## ship full, let_go says which earned one it replaces (never the keynote, which isn't among them). False if
## it can't be (none owed, no such offer, full and nothing let go).
static func pick(ship: Dictionary, sys: Dictionary, galaxy_seed: int, index: int, let_go := -1) -> bool:
	var offered := offers(sys, galaxy_seed)
	if not owed(sys) or index < 0 or index >= offered.size():
		return false
	if not ship.has("resonances") or not (ship["resonances"] is Array):
		ship["resonances"] = []
	var earned: Array = ship["resonances"]
	if earned.size() >= ShipSheet.MAX_RESONANCES:
		if let_go < 0 or let_go >= earned.size():
			return false
		earned.remove_at(let_go)
	earned.append({"name": str(offered[index].get("name", "")), "what": offered[index]["what"], "cost": offered[index]["cost"], "from": str(sys.get("name", ""))})
	sys["offers"] = offered  # (as they were offered, plain ones too)
	sys["resonance"] = index
	return true


## The system's resonance left behind, the captain's choice: nothing more is owed.
static func leave(sys: Dictionary) -> void:
	if owed(sys):
		sys["resonance"] = -1


## A thing with its article: "an ice world", "a wreck".
static func _a(thing: String) -> String:
	return ("an " if thing.left(1).to_lower() in "aeiou" else "a ") + thing


static func _line(said: Variant, limit: int) -> String:
	var words := str(said).replace("\n", " ").strip_edges().trim_suffix(".")
	if words.length() > limit:
		words = words.left(limit).rsplit(" ", true, 1)[0]
	return words
