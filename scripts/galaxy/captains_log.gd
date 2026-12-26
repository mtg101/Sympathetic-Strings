extends RefCounted
# gdlint: disable=max-line-length
## The captain's log (concept: "The captain's log"): one entry a jump, about the stay in the system just left,
## written by the ship in its own voice with its own opinion of the captain's decisions. Code keeps the facts
## of the stay (golden rule 3): what was tried where and how code's dice had it go, what it cost, which parts
## of the music came back, the way on found, the resonance picked. Only what's new since the system's last
## entry, so going back through a system doesn't tell it twice. The words model only words those facts, told
## the ship's own words (rule 4); it's asked behind the next system's words (system_writer.gd), so nothing
## waits on it (rule 2), and till it answers, or with no words model, the entry reads as code's plain facts.
## Budgets (rule 1): one entry a jump, one ask an entry (ASKS tries at most), WORDED_A_RUN asked at a time,
## an entry's words cut to LIMIT. Kept in the journey (game["log"]: each {jump, system, name, facts, told,
## words, asks}).

const Trouble = preload("res://scripts/galaxy/trouble.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const Situation = preload("res://scripts/galaxy/situation.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")

## An entry's words, at most; a try's words as the facts quote them.
const LIMIT := 800
const TRY_LIMIT := 120
## How many times an entry's asked for before it stays plain, and how many entries are worded in one go.
const ASKS := 2
const WORDED_A_RUN := 2

const WENT := {"works": "it worked", "works at a cost": "it worked, at a cost", "goes wrong": "it went wrong"}
const SYSTEM := "You are a spaceship in a space game, writing your own log: one entry about the star system you and your captain have just left. Write as the ship, \"I\" for yourself, in your own voice. The captain is only ever \"the captain\" or \"they\": never \"he\" or \"she\", you don't know which. Two to four sentences: what happened, and your own honest opinion of the captain's decisions (proud, doubtful, amused, cross: whatever fits what they did). Use only the facts you're given: add no events, no outcomes, no costs and no people that aren't in them, and don't list them one by one. No heading, no date, no sign-off."


## What happened in a system since its last entry, as code's lines, and what's been told once they're logged:
## {lines, told}. Never empty: a stay with nothing done says so.
static func facts(game: Dictionary, sys: Dictionary) -> Dictionary:
	var before := _told_before(game, str(sys.get("id", "")))
	var told := {"tries": {}, "states": {}, "solved": Trouble.solved(sys), "found": sys.has("found"), "resonance": sys.has("resonance")}
	var lines := []
	if bool(sys.get("uncharted", false)):  # (a found system: said once, and each name the captain's given since)
		var names := ["star"] if Galaxy.named(sys, "star") else []
		for body in sys.get("planets", []) + sys.get("extras", []):
			if bool(body.get("named", false)):
				names.append(str(body["id"]))
		told["uncharted"] = true
		told["named"] = names
		if not bool(before.get("uncharted", false)):
			lines.append("This system was on no chart: we came to it through a Resonance wormhole.")
		for id: String in names:
			if not (before.get("named", []) as Array).has(id):
				lines.append("The captain named %s: %s." % ["its star, and the system" if id == "star" else "a place here", Galaxy.place(sys, id)["name"]])
	for part in sys.get("trouble", {}).get("parts", []):
		var key := str(part["part"])
		var tries: Array = part.get("tries", [])
		told["tries"][key] = tries.size()
		told["states"][key] = str(part["state"])
		if str(part["at"]) == "":
			continue
		var where := str(Galaxy.place(sys, str(part["at"])).get("name", part["at"]))
		var title := SystemWords.look(sys, "title:" + str(part["at"]))
		for i in range(int(before.get("tries", {}).get(key, 0)), tries.size()):
			var cost: Dictionary = tries[i].get("cost", {})
			var went := str(WENT.get(str(tries[i]["outcome"]), "it went wrong"))
			if not cost.is_empty():
				went += " (%s, %s)" % [cost["what"], cost["lasts"]]
			var whose := " %s's idea" % tries[i]["by_name"] if str(tries[i].get("by_name", "")) != "" else ""
			lines.append("At %s%s, the captain tried%s: \"%s\": %s." % [where, " (%s)" % title if title != "" else "", whose, _cut(str(tries[i]["attempt"]), TRY_LIMIT), went])
		if str(part["state"]) != str(before.get("states", {}).get(key, "lost")):
			var sour := str(part["state"]) == "sour"
			var called := str(Trouble.PART_NAMES[key])
			lines.append("%s of the music came back at %s%s." % [called.left(1).to_upper() + called.substr(1), where,
				", but sour: too many tries, and it's out of tune for good" if sour else ""])
	if told["solved"] and not bool(before.get("solved", false)):
		lines.append("All three parts are back: the system's put right.")
	if told["found"] and not bool(before.get("found", false)):
		lines.append("The whole tune rang a new wormhole open: %s." % Galaxy.place(sys, str(sys["found"])).get("name", "a new wormhole"))
	if told["resonance"] and not bool(before.get("resonance", false)):
		var index := int(sys["resonance"])
		var offers: Array = sys.get("offers", [])
		if index >= 0 and index < offers.size():
			lines.append("The captain took a resonance from it: %s." % ShipSheet.resonance_words(offers[index]))
		else:
			lines.append("The captain left its resonance behind, taking none.")
	if lines.is_empty():
		lines.append("Nothing was tried here this time: the ship passed through.")
	if sys.has("trouble") and not told["solved"]:
		var lost := Trouble.PARTS.size() - Trouble.back(sys)
		lines.append("The ship left with the system's music still broken: %s still lost." % ("one part" if lost == 1 else "%d parts" % lost))
	elif told["solved"] and not told["resonance"]:
		lines.append("The ship left without choosing the resonance the system offered.")
	return {"lines": lines, "told": told}


## The entry for leaving a system, made at the jump and added to the journey's log: code's facts, no words yet.
static func enter(game: Dictionary, sys: Dictionary) -> Dictionary:
	var stay := facts(game, sys)
	if not game.has("log") or not (game["log"] is Array):
		game["log"] = []
	var entry := {"jump": int(game.get("jumps", 0)), "system": str(sys.get("id", "")), "name": str(sys.get("name", "")), "facts": stay["lines"],
		"told": stay["told"], "words": "", "asks": 0}
	game["log"].append(entry)
	return entry


## The journey's entries, oldest first.
static func entries(game: Dictionary) -> Array:
	var kept: Variant = game.get("log", [])
	return kept if kept is Array else []


## The entries still to be worded, newest first, WORDED_A_RUN at most: none worded yet, asked fewer than ASKS times.
static func unworded(game: Dictionary) -> Array:
	var out := []
	var all := entries(game)
	for i in range(all.size() - 1, -1, -1):
		if str(all[i].get("words", "")) == "" and int(all[i].get("asks", 0)) < ASKS and out.size() < WORDED_A_RUN:
			out.append(all[i])
	return out


## The question for the words model: one entry in the ship's voice from code's facts. {messages, schema}
static func question(ship: Dictionary, sys: Dictionary, entry: Dictionary) -> Dictionary:
	var voice := str(ship.get("sheet", {}).get("personality", "")).strip_edges()
	var lines := [Situation.ship_words(ship), "How you talk: %s." % (voice if voice != "" else "plainly, as a ship's computer would")]
	var trouble := SystemWords.look(sys, "trouble")
	lines.append("The system you've just left: %s.%s" % [sys.get("name", entry.get("name", "a system")), " What was wrong there: %s" % trouble if trouble != "" else ""])
	lines.append("What happened there, every fact of it:\n%s" % "\n".join(entry.get("facts", []).map(func(line: String) -> String: return "- " + line)))
	lines.append("Write the log entry, in \"entry\".")
	var schema := {"title": "log entry", "type": "object", "required": ["entry"], "properties": {"entry": {"type": "string"}}}
	return {"messages": [{"role": "system", "content": SYSTEM}, {"role": "user", "content": "\n\n".join(lines)}], "schema": schema}


## An answer kept as the entry's words (cut to LIMIT at a sentence's end where it can be); asked once more
## counted either way. Whether it was kept.
static func keep(entry: Dictionary, answer: Variant) -> bool:
	entry["asks"] = int(entry.get("asks", 0)) + 1
	var said := str(answer.get("entry", "")) if answer is Dictionary else ""
	said = " ".join(Array(said.replace("\n", " ").split(" ", false))).strip_edges()
	if said.length() > LIMIT:
		var cut := said.left(LIMIT)
		var stop := cut.rfind(". ")
		said = cut.left(stop + 1) if stop > LIMIT / 2.0 else cut.rsplit(" ", true, 1)[0]
	if said == "":
		return false
	entry["words"] = said
	return true


## An entry as it's read: the ship's words, or code's plain facts till they're written.
static func text(entry: Dictionary) -> String:
	var said := str(entry.get("words", ""))
	return said if said != "" else " ".join(entry.get("facts", []))


## An entry's heading: "Jump 3: leaving Vessa" (by the system's name now, if it was named after the jump).
static func heading(entry: Dictionary, sys := {}) -> String:
	return "Jump %d: leaving %s" % [int(entry.get("jump", 0)), sys.get("name", entry.get("name", "a system"))]


## What the system's last entry had already told ({} if it has none).
static func _told_before(game: Dictionary, system_id: String) -> Dictionary:
	var all := entries(game)
	for i in range(all.size() - 1, -1, -1):
		if str(all[i].get("system", "")) == system_id:
			return all[i].get("told", {})
	return {}


static func _cut(words: String, limit: int) -> String:
	var said := words.replace("\n", " ").strip_edges()
	return said if said.length() <= limit else said.left(limit).rsplit(" ", true, 1)[0] + "..."
