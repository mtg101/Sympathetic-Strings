extends RefCounted
## The ship sheet's parts that every screen reads alike (concept: The ship, Resonances): the fields
## the AI will later read from the player's words, the keynote (the one thing that makes this ship,
## with its cost: the first resonance, written in the yard), and the resonances earned on the way
## (six at most). And the upgrade of an older ship, laid out with up to four features: every one is
## kept as the player wrote it (rule 4), the first as the keynote, the rest as "earlier features".

const MAX_RESONANCES := 6
## The most letters the player can write in each (the yard's fields): what the AI is fed stays small.
const LIMITS := {"name": 40, "description": 600, "field": 120, "keynote": 120}
## What the keynote and resonances are, and when they're used: every hover that shows them says this.
const KEYNOTE_HELP := ("Your keynote: the one thing that makes this ship, and what it costs. Whenever you say what "
	+ "you try in a system, the AI weighs it against your ship: if your keynote helps, the odds are better; "
	+ "if its cost gets in the way, they're worse. Code rolls the dice. It's your own words, so it never changes.")
const RESONANCE_HELP := ("Resonances: each system you put right leaves something resonating in your ship. You pick one "
	+ "of three, each with a gift and a cost, and they count as your keynote does whenever you try something. "
	+ "Six at most: a seventh means letting one go (never the keynote).")
## The sheet's fields: key, name, and what each sets in the game (the yard's hint). Looks is gone
## (24 Dec 2026, Russell: it said again what the description says, which the pictures are painted from).
const FIELDS := [
	["personality", "Personality and voice", "How your ship talks to you: its manner and its moods"],
	["wormhole_effect", "Wormhole effect", "What opening a wormhole looks and sounds like"],
	["hum", "Hum", "The sound of its engines"],
	["travel", "How it travels", "What it's like as it flies from place to place"],
	["crew", "Crew", "A quick description of who's aboard: your three crew are made from it"],
]
## Fields older ships may have, shown when written (rule 4: never dropped), never asked for.
const OLD_FIELDS := [["looks", "Looks"]]
## The heading over the sheet, and what it's for (every screen that shows it says the same).
const HEADING := "What the game takes from it"
const NOTE := "Optional. Each one sets one thing in the game. Later the AI fills them in from your description, and you correct them."


## The keynote ({"what", "cost"}), or {} if none was written.
static func keynote(ship: Dictionary) -> Dictionary:
	var said: Variant = ship.get("sheet", {}).get("keynote", {})
	return said if said is Dictionary and str((said as Dictionary).get("what", "")).strip_edges() != "" else {}


## The resonances earned so far ({"what", "cost", "from"} each), oldest first.
static func resonances(ship: Dictionary) -> Array:
	var earned: Variant = ship.get("resonances", [])
	return earned if earned is Array else []


## Features from an older ship, kept as written ({"feature", "drawback"} each).
static func earlier_features(ship: Dictionary) -> Array:
	var kept: Variant = ship.get("sheet", {}).get("earlier_features", [])
	return kept if kept is Array else []


## Something double-edged in words: "Whale-song pipes that can sing a lost part back, but they only know sad songs" (no cost: just the thing).
static func double_edged(what: String, cost: String) -> String:
	what = what.strip_edges()
	cost = cost.strip_edges()
	return what if cost == "" else "%s, but %s" % [what, cost]


## A resonance in a line: its name, what it is and does, and its cost ("The Thaw Lamp: a red glow..., but it...").
## One earned before they had names is said without.
static func resonance_words(r: Dictionary) -> String:
	var called := str(r.get("name", "")).strip_edges()
	var told := double_edged(str(r.get("what", "")), str(r.get("cost", "")))
	return told if called == "" else "%s: %s" % [called, told]


## A ship laid out the older way (features, no keynote) brought up to date, nothing lost: the first
## feature becomes the keynote, the others are kept whole as earlier features. A copy; a ship already
## up to date comes back as it was.
static func upgrade(ship: Dictionary) -> Dictionary:
	var out := ship.duplicate(true)
	var sheet: Dictionary = out.get("sheet", {})
	if sheet.has("features") and not sheet.has("keynote"):
		var listed: Array = sheet["features"]
		var kept := []
		for each in listed:  # (each as written; anything not laid out as a feature kept as its words)
			kept.append(each if each is Dictionary else {"feature": str(each), "drawback": ""})
		if not kept.is_empty():
			sheet["keynote"] = {"what": str(kept[0].get("feature", "")), "cost": str(kept[0].get("drawback", ""))}
		if kept.size() > 1:
			sheet["earlier_features"] = kept.slice(1)
		sheet.erase("features")
		out["sheet"] = sheet
	if not out.has("resonances"):
		out["resonances"] = []
	return out
