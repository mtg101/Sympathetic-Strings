extends RefCounted
# gdlint: disable=max-line-length
## A ship's own way of travelling between the places of a system (concept: "The ship"; the plan's "Each ship's
## own way of travelling"): what the game makes of the sheet's How it travels, the captain's words kept as
## written beside it (rule 4). Code owns what a trip can show (rule 3): the lists below, each drawn by
## travel_effect.gd or played by the hum. The words model only chooses from them. In the yard's Movement stage
## (travel_stage.gd) it reads the words once, code's dice vary what they leave open into VARIANTS takes, the
## words model writes a line for each, and the captain picks one, by the tunnel take's pattern (tunnel_take.gd).
## None picked (or no words model): the ship flies as every ship did before, its engines and nothing more.
##
##   ship["travel_take"] = {"from": the words it was made from, "trail", "weight", "length", "colour", "around", "ends", "sound",
##       "reading": the model's line on how it shows the words}

const SeededRng = preload("res://scripts/util/seeded_rng.gd")
const TunnelTake = preload("res://scripts/ship/tunnel_take.gd")

## What a choice says when the words say nothing about it.
const PLAIN := "as it comes"
## The colours a ship's way of travelling can have: the tunnel take's, and grey (smoke, ash, mist: "a drift of
## grey smoke" was read as white, there being no grey: llm-tuning.md, 26 Dec).
const COLOURS := {
	"red": Color(1.0, 0.18, 0.14), "orange": Color(1.0, 0.52, 0.1), "gold": Color(1.0, 0.8, 0.25), "green": Color(0.25, 1.0, 0.4),
	"teal": Color(0.15, 0.95, 0.85), "blue": Color(0.2, 0.45, 1.0), "violet": Color(0.62, 0.3, 1.0), "pink": Color(1.0, 0.4, 0.75),
	"white": Color(1.0, 1.0, 1.0), "grey": Color(0.56, 0.58, 0.62),
}
## What it leaves behind it on the way (travel_effect.gd draws each): how many specks at once, how long each
## lasts (seconds), how big (a share of the ship's length), how far they scatter (degrees), how fast they leave
## (ship's lengths a second), how they drift (down positive, ship's lengths a second squared), whether they
## grow as they fade, and what the words model is told it is.
const TRAILS := {
	"streak": {"amount": 90, "lasts": 1.1, "size": 0.16, "spread": 1.0, "speed": 0.2, "fall": 0.0, "grows": 0.3,
		"is": "one thin bright line of light drawn out behind it", "told": "a line of light behind it"},
	"motes": {"amount": 40, "lasts": 3.0, "size": 0.12, "spread": 40.0, "speed": 0.35, "fall": 0.0, "grows": 1.0,
		"is": "slow glowing motes left hanging behind it, like dust in a sunbeam or fireflies", "told": "glowing motes left hanging"},
	"bubbles": {"amount": 24, "lasts": 2.6, "size": 0.3, "spread": 30.0, "speed": 0.3, "fall": -0.25, "grows": 1.8,
		"is": "round bubbles that swell and rise behind it", "told": "bubbles rising behind it"},
	"smoke": {"amount": 50, "lasts": 2.4, "size": 0.5, "spread": 14.0, "speed": 0.25, "fall": -0.05, "grows": 2.6,
		"is": "a soft thick cloud trailing behind it: smoke, steam, mist or ink", "told": "a soft cloud trailing"},
	"flakes": {"amount": 36, "lasts": 3.2, "size": 0.14, "spread": 55.0, "speed": 0.5, "fall": 0.3, "grows": 1.0,
		"is": "small things shed behind it that drift and fall: petals, leaves, snow, feathers, ash", "told": "flakes drifting down behind it"},
	"sparks": {"amount": 70, "lasts": 0.8, "size": 0.09, "spread": 28.0, "speed": 1.6, "fall": 0.5, "grows": 0.4,
		"is": "quick hot sparks thrown out behind it", "told": "sparks thrown out behind it"},
}
## How much of a trail there is: code's dice alone (never asked of the words model), so five takes can always
## differ, whatever the words settle. How many specks and how big, beside the trail's own.
const WEIGHTS := {"faint": {"amount": 0.5, "size": 0.75, "told": "faint"}, "heavy": {"amount": 1.8, "size": 1.35, "told": "heavy"}}
## How long a trail's specks last, beside the trail's own: code's dice alone too.
const LENGTHS := {"short": {"lasts": 0.55, "told": "short"}, "long": {"lasts": 1.7, "told": "long"}}
## What's round the ship as it goes.
const AROUNDS := {
	"glow": {"is": "a soft glow all round it", "told": "a glow round it"},
	"shell": {"is": "a thin clear bubble or shield round it", "told": "a bubble round it"},
	"hoop": {"is": "a hoop of light turning round it", "told": "a hoop turning round it"},
}
## How it sets off and arrives.
const ENDS := {
	"flash": {"is": "a flash of light", "told": "a flash as it goes and comes"},
	"ripple": {"is": "a ring spreading out from it, as on water", "told": "a ripple as it goes and comes"},
	"burst": {"is": "a burst of specks thrown out all round", "told": "a burst as it goes and comes"},
}
## What the hum does on the way (the tunnel's four ways, with a trip's own amounts: strain).
const SOUNDS := ["rising", "falling", "wavering", "hushed"]
## The parts of a take, in order, with what each may be.
const PARTS := ["trail", "colour", "around", "ends", "sound"]
## The parts a reading may leave open, which the yard's dice vary unless the words speak of them (its trail
## and colour are kept whenever the reading chose them).
const OPEN_PARTS := ["around", "ends", "sound"]
const READING_LIMIT := 90
## How many takes the yard offers to choose between (never more: rule 1).
const VARIANTS := 5
const READINGS_SYSTEM := "You write short captions for a space game: how each of five ways of flying shows what a captain wrote about how their ship travels. Plain and vivid, never technical."
const SYSTEM := "You set what a spaceship looks and sounds like as it flies from place to place in a space game, by choosing from fixed lists, from the captain's own words about it. Choose what the words plainly call for. Where the words say nothing about a thing, choose \"as it comes\": never fill a gap with a guess."


## The sheet's How it travels, as written.
static func words(ship: Dictionary) -> String:
	return str(ship.get("sheet", {}).get("travel", "")).strip_edges()


## A ship's take, if it has one that shows anything ({} none: it flies as every ship does).
static func of(ship: Dictionary) -> Dictionary:
	var take: Variant = ship.get("travel_take", null)
	return take if take is Dictionary else {}


static func lists() -> Dictionary:
	return {"trail": TRAILS.keys(), "colour": COLOURS.keys(), "around": AROUNDS.keys(), "ends": ENDS.keys(), "sound": SOUNDS}


## The question for the words model, for the one plain reading of the words: {messages, schema}.
static func question(ship: Dictionary) -> Dictionary:
	var said := func(list: Dictionary) -> String:
		return "; ".join(list.keys().map(func(key: String) -> String: return "%s: %s" % [key, list[key]["is"]]))
	var choices := "\n".join([
		"- \"trail\": what the words say it leaves behind it on the way. %s. Or \"%s\", if the words leave nothing behind it." % [said.call(TRAILS), PLAIN],
		"- \"colour\": the colour the words name (%s), or \"%s\" if they name none." % [", ".join(COLOURS.keys()), PLAIN],
		"- \"around\": what the words say is round the ship as it goes. %s. Or \"%s\", if they put nothing round it." % [said.call(AROUNDS), PLAIN],
		"- \"ends\": what the words say is seen as it sets off and as it arrives. %s. Or \"%s\", if they say nothing of setting off or arriving." % [said.call(ENDS), PLAIN],
		"- \"sound\": what the words say the ship's hum does on the way: rising, falling, wavering, hushed. Or \"%s\", if they say nothing of how it sounds." % PLAIN,
	])
	var lines := [_ship_lines(ship), "Choose, for every trip this ship makes between places:\n" + choices]
	lines.append("Most captains' words speak of only one or two of these. Whatever the words don't name or plainly call for is \"%s\"." % PLAIN)
	lines.append("- \"spoken_of\": which of around, ends and sound the captain's words themselves speak of. Often none.")
	var props := {}
	var from := lists()
	for part: String in PARTS:
		props[part] = {"type": "string", "enum": [PLAIN] + (from[part] as Array)}
	props["spoken_of"] = {"type": "array", "items": {"type": "string", "enum": OPEN_PARTS}}
	var schema := {"title": "travel take", "type": "object", "required": props.keys(), "properties": props}
	return {"messages": [{"role": "system", "content": SYSTEM}, {"role": "user", "content": "\n\n".join(lines)}], "schema": schema}


## An answer read as a take: only choices from code's lists are kept, anything else left as it comes. {} if
## it's no answer at all.
static func read(ship: Dictionary, answer: Variant) -> Dictionary:
	if not (answer is Dictionary) or (answer as Dictionary).is_empty():
		return {}
	var said: Dictionary = answer
	var take := {"from": words(ship)}
	var from := lists()
	for part: String in PARTS:
		var chosen := str(said.get(part, "")).strip_edges().to_lower()
		if chosen in from[part]:
			take[part] = chosen
	var spoken := []
	var named: Variant = said.get("spoken_of", [])
	if named is Array:
		for each: Variant in named:
			if str(each) in OPEN_PARTS and take.has(str(each)) and not str(each) in spoken:
				spoken.append(str(each))
	if not spoken.is_empty():
		take["spoken_of"] = spoken
	return take


## The yard's VARIANTS takes on a ship's words, no two alike (rule 3: the model reads the words, code's dice
## make the variations). plain: the one plain reading (question's answer, read). The first take is that
## reading itself, if it shows anything; the rest keep the trail and colour it chose and whatever else the
## words speak of, and roll what's left open. With no reading ({}: no words written, no words model) all five
## are code's dice. nth: which set this is for the ship (0 the first), so "five others" differ.
static func variants(ship: Dictionary, plain: Dictionary = {}, nth := 0) -> Array:
	var takes := []
	var seen := {}
	var rng := SeededRng.make(absi(hash(str(ship.get("name", "")) + str(ship.get("description", "")) + words(ship))), "travel takes %d" % nth)
	var read_it := plain.size() > 1  # (more than its "from": something was read from the words)
	if read_it and nth == 0 and shows(plain):
		takes.append(plain.duplicate(true))
		seen[told({"travel_take": plain})] = true
	var tries := 0
	while takes.size() < VARIANTS and tries < 200:
		tries += 1
		var take := varied(plain, rng) if read_it else rolled(ship, rng)
		if not seen.has(told({"travel_take": take})):
			seen[told({"travel_take": take})] = true
			takes.append(take)
	return takes


## Whether a take has anything to see: a trail, something round the ship, or something at its ends.
static func shows(take: Dictionary) -> bool:
	return take.has("trail") or take.has("around") or take.has("ends")


## A take that keeps what a plain reading settled from the words (its trail and its colour, and any of around,
## ends and sound the reading says the words speak of) and rolls the rest afresh by code's dice (rule 4).
static func varied(plain: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var take := {"from": plain.get("from", "")}
	var from := lists()
	var spoken: Array = plain.get("spoken_of", [])
	if not spoken.is_empty():
		take["spoken_of"] = spoken.duplicate()
	for part: String in PARTS:
		var list: Array = from[part]
		if plain.has(part) and (part in ["trail", "colour"] or part in spoken):
			take[part] = plain[part]
		elif part in ["trail", "colour"] or rng.randf() < 0.55:  # (a trail and a colour always: something to see)
			take[part] = list[rng.randi_range(0, list.size() - 1)]
	if rng.randf() < 0.6:
		take["weight"] = WEIGHTS.keys()[rng.randi_range(0, WEIGHTS.size() - 1)]
	if rng.randf() < 0.5:
		take["length"] = LENGTHS.keys()[rng.randi_range(0, LENGTHS.size() - 1)]
	return take


## A take by code's dice alone: a trail and a colour always, the rest each there about half the time.
static func rolled(ship: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	return varied({"from": words(ship)}, rng)


## The question for the five takes' readings: one short line each, in the model's words, on how that take
## shows what the captain wrote (the AI's part: words). {messages, schema}
static func readings_question(ship: Dictionary, takes: Array) -> Dictionary:
	var rows := []
	for i in takes.size():
		# (A take with no colour says so: left unsaid, its line was given the next take's colour: llm-tuning.md, 26 Dec.)
		rows.append("%d. %s%s" % [i + 1, told({"travel_take": takes[i]}), "" if COLOURS.has(str(takes[i].get("colour", ""))) else ", pale, in no colour of its own"])
	var lines := [_ship_lines(ship), "Five ways this ship could look and sound as it flies between places, for the captain to choose between:\n%s" % "\n".join(rows)]
	lines.append("For each, in that order, one short line for the captain, at most 12 words, saying how it shows their words: what in it stands for what they wrote. Name only what that way has, in its own colour, nothing it hasn't, and no two lines alike.")
	var schema := {"title": "travel readings", "type": "object", "required": ["readings"],
		"properties": {"readings": {"type": "array", "minItems": takes.size(), "maxItems": takes.size(), "items": {"type": "string"}}}}
	return {"messages": [{"role": "system", "content": READINGS_SYSTEM}, {"role": "user", "content": "\n\n".join(lines)}], "schema": schema}


## An answer's readings kept on the takes, each cut to a line; a take with none keeps what it had.
static func apply_readings(takes: Array, answer: Variant) -> void:
	var given: Variant = (answer as Dictionary).get("readings", []) if answer is Dictionary else []
	if not (given is Array):
		return
	for i in mini(takes.size(), (given as Array).size()):
		var reading := str(given[i]).replace("\n", " ").strip_edges().left(READING_LIMIT)
		if reading != "":
			takes[i]["reading"] = reading


## The colour a take is drawn in (a pale blue-white with none chosen).
static func colour(take: Dictionary) -> Color:
	return COLOURS.get(str(take.get("colour", "")), Color(0.7, 0.85, 1.0))


## How hard the hum's pushed so far into a trip, for a ship with this take (0: the hum as it is).
static func strain(take: Dictionary, seconds: float) -> float:
	match str(take.get("sound", "")):  # (from the hum as it is, 0: below it is quieter and lower, above it louder and higher)
		"rising":
			return lerpf(0.0, 0.6, clampf(seconds / 10.0, 0.0, 1.0))
		"falling":
			return lerpf(0.0, -0.5, clampf(seconds / 8.0, 0.0, 1.0))
		"wavering":
			return 0.3 * sin(seconds * 1.7)
		"hushed":
			return -0.8
	return 0.0


static func _ship_lines(ship: Dictionary) -> String:
	var called := str(ship.get("name", "")).strip_edges()
	return "The ship: %s. %s\n\nHow it travels, in the captain's words: %s" % [called if called != "" else "unnamed", str(ship.get("description", "")).strip_edges(), words(ship)]


## What the game made of the words, said plainly for the Ship panel and the yard ("" nothing: it flies as
## every ship does).
static func told(ship: Dictionary) -> String:
	var take := of(ship)
	var parts := []
	var its := str(take.get("colour", ""))
	if TRAILS.has(take.get("trail", "")):
		var dice := []  # (what code's dice alone set: how heavy and how long)
		if WEIGHTS.has(take.get("weight", "")):
			dice.append(str(WEIGHTS[take["weight"]]["told"]))
		if LENGTHS.has(take.get("length", "")):
			dice.append(str(LENGTHS[take["length"]]["told"]))
		parts.append((", ".join(dice) + ": " if not dice.is_empty() else "") + str(TRAILS[take["trail"]]["told"]))
	if AROUNDS.has(take.get("around", "")):
		parts.append(str(AROUNDS[take["around"]]["told"]))
	if ENDS.has(take.get("ends", "")):
		parts.append(str(ENDS[take["ends"]]["told"]))
	if its in COLOURS and not parts.is_empty():
		parts.append("all in %s" % its)
	var sounds := {"rising": "the hum rising", "falling": "the hum falling", "wavering": "the hum wavering", "hushed": "the hum hushed"}
	if sounds.has(take.get("sound", "")):
		parts.append(sounds[take["sound"]])
	return ", ".join(parts)
