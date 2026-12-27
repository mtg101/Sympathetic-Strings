extends RefCounted
# gdlint: disable=max-line-length
## How a made ship moves (concept: "The yard", how it moves; Russell, 24 Dec: a step of its own): how it
## flies (its hover, its banking into turns, a swimming sway), its engines' glow and its lights, all
## code's (golden rule 3), worn by made_ship.gd at the places it measures on the mesh. Kept in the save
## beside the look as one string, "flies,engines,lights" (flies: the four bob sliders, or an older ship's
## ready-made way). And which way it faces and where its engines sit,
## the player's to choose (Russell, 25 Dec 2026: the game's guess from the picture is only where it starts),
## kept on the end of the same string when chosen: "flies,engines,lights,turn,across,up" (placed()).

## How it bobs along (Russell, 26 Dec 2026: sliders, in place of five ready-made ways): four sliders, each 0 to 1,
## kept in the string's first part as "hover:quickness:lean:sway" ("0.42:0.3:0.31:0"). What each slider is, and
## the words at its ends.
const BOBS := [
	{"id": "hover", "words": "Hover", "low": "Still", "high": "A deep bob", "hint": "How far it rises and falls as it hangs in space."},
	{"id": "quickness", "words": "Quickness", "low": "Heavy, slow to answer", "high": "Quick and fluttery", "hint": "How fast it bobs, and how quickly it leans when it turns."},
	{"id": "lean", "words": "Lean", "low": "Flat through turns", "high": "Deep banks", "hint": "How far it tips over into a turn."},
	{"id": "sway", "words": "Sway", "low": "None", "high": "Swims", "hint": "A sway nose to tail as it goes, like something alive in water."},
]
## What the sliders' ends come to in the ship's motion (flying()).
const MOST_BOB := 0.12
const BOB_SPEEDS := [0.3, 2.0]
const LEANS := [0.8, 7.0]
const MOST_BANK := 0.8
const MOST_SWAY := 0.2
const BOB_SYSTEM := "You set how a spaceship holds itself as it flies, in a space game, from its captain's words about it: four dials, each a whole number from 0 to 10. Use the whole range: a ship is rarely 5 on everything."
const ENGINES_SYSTEM := "You choose a spaceship's engines, in a space game, from its captain's words about it: the colour of their glow and what they are like, each from a list. Go by what the words say or plainly suggest; where they say nothing, choose what suits the ship's colours and character."
## The five ready-made ways it flew before the sliders (older ships' saves still name them): its hover (height
## and speed), how far it banks into a turn and how quickly it gets there, and a sway nose to tail (swimming).
const FLIES := {
	"steady": {"words": "Steady", "hint": "A calm hover, a modest lean into turns.", "bob": 0.05, "bob_speed": 0.8, "bank": 0.25, "lean": 3.0, "sway": 0.0},
	"graceful": {"words": "Graceful", "hint": "A slow, wide hover; deep, unhurried banks.", "bob": 0.09, "bob_speed": 0.5, "bank": 0.55, "lean": 1.5, "sway": 0.0},
	"heavy": {"words": "Heavy", "hint": "Barely bobs, barely leans, slow to answer: a great weight underway.", "bob": 0.02, "bob_speed": 0.35, "bank": 0.1, "lean": 0.8, "sway": 0.0},
	"nimble": {"words": "Nimble", "hint": "A quick flutter of a hover; sharp, snappy banks.", "bob": 0.04, "bob_speed": 1.8, "bank": 0.7, "lean": 7.0, "sway": 0.0},
	"swims": {"words": "Swims", "hint": "Sways nose to tail as it goes, like something alive in water.", "bob": 0.07, "bob_speed": 0.6, "bank": 0.35, "lean": 2.0, "sway": 0.12},
}
## Its engines' glow, at the back it measures: a colour, or none (a ship that drifts or swims). The common
## colours by name; any other is the player's own, kept as six hex letters ("ff8040": Russell, 26 Dec 2026).
const ENGINES := {
	"blue": {"words": "Blue", "colour": Color(0.45, 0.75, 1.0)},
	"cyan": {"words": "Cyan", "colour": Color(0.3, 1.0, 0.95)},
	"green": {"words": "Green", "colour": Color(0.4, 1.0, 0.5)},
	"gold": {"words": "Gold", "colour": Color(1.0, 0.85, 0.3)},
	"amber": {"words": "Amber", "colour": Color(1.0, 0.6, 0.2)},
	"red": {"words": "Red", "colour": Color(1.0, 0.25, 0.2)},
	"pink": {"words": "Pink", "colour": Color(1.0, 0.45, 0.75)},
	"violet": {"words": "Violet", "colour": Color(0.75, 0.45, 1.0)},
	"white": {"words": "White", "colour": Color(0.95, 0.95, 1.0)},
	"none": {"words": "None", "colour": Color(0, 0, 0, 0)},
}
const ENGINES_HINT := "The glow at its back, brighter with thrust. None for a ship that drifts or swims."
## What its engines are like (Russell, 26 Dec 2026: more than the cone and its sparks), code's list (rule 3),
## each drawn by made_ship.gd: jets (how many plumes, side by side), each one's width and length beside the
## plain plume's, sparks (how many, and how long each lasts), rings (how many run back from it), and how big
## the flare at the nozzle is. Kept after the colour in the string's second part ("amber:rings"); plume, the
## first, isn't written, so older ships' strings read and stay as they were.
const STYLES := {
	"plume": {"words": "Plume", "hint": "A cone of flame, with sparks streaming back.", "jets": 1, "wide": 1.0, "long": 1.0, "sparks": 40, "lasts": 0.6, "rings": 0, "flare": 1.0},
	"beam": {"words": "Beam", "hint": "A thin, hard needle of light, three times as long. No sparks.", "jets": 1, "wide": 0.3, "long": 3.0, "sparks": 0, "lasts": 0.6, "rings": 0, "flare": 0.7},
	"twin": {"words": "Twin", "hint": "Two plumes side by side.", "jets": 2, "wide": 0.55, "long": 1.0, "sparks": 40, "lasts": 0.6, "rings": 0, "flare": 0.6},
	"triple": {"words": "Triple", "hint": "Three small plumes in a row.", "jets": 3, "wide": 0.4, "long": 0.8, "sparks": 30, "lasts": 0.5, "rings": 0, "flare": 0.5},
	"rings": {"words": "Rings", "hint": "Rings of light running back from it, faster with thrust. No flame.", "jets": 0, "wide": 1.0, "long": 1.0, "sparks": 0, "lasts": 0.6, "rings": 5, "flare": 0.8},
	"sparks": {"words": "Sparks", "hint": "No flame: a thick trail of sparks left behind.", "jets": 0, "wide": 1.0, "long": 1.0, "sparks": 220, "lasts": 1.8, "rings": 0, "flare": 0.7},
	"halo": {"words": "Halo", "hint": "No jet at all: a soft glow that swells with thrust.", "jets": 0, "wide": 1.0, "long": 1.0, "sparks": 0, "lasts": 0.6, "rings": 0, "flare": 2.2},
}
## Its lights (Russell, 26 Dec 2026: each on or off with its own colour, and a brightness and a blink slider
## for them all; shown in the Look stage): where each sits is measured on the mesh (made_ship.gd). Kept in the
## string's third part as "lamps:<running>:<beacon>:<search>:<brightness>:<blink>", each light "-" (off), "+"
## (on, in its usual colour) or six hex letters (on, in the player's own); the two sliders 0 to 1, 0.5 as it
## always was. Running lights in their usual colour are red on its left and green on its right.
const LAMPS := {
	"running": {"words": "Running lights", "hint": "A light at each of its widest points, flashing: red on its left and green on its right, or both in a colour you pick.",
		"colour": Color(1.0, 0.15, 0.1)},
	"beacon": {"words": "Beacon", "hint": "A slow pulse on its top.", "colour": Color(1.0, 0.65, 0.2)},
	"search": {"words": "Searchlight", "hint": "A beam from its nose, sweeping slowly ahead.", "colour": Color(0.85, 0.93, 1.0)},
}
const GREEN := Color(0.2, 1.0, 0.3)
## Its lights as older ships' strings name them (read still, and written when that's all there is).
const LIGHTS := {
	"none": {"words": "None", "hint": "No lights of its own."},
	"running": {"words": "Running lights", "hint": "Red on its left, green on its right, at its widest points, blinking."},
	"beacon": {"words": "Beacon", "hint": "A slow amber pulse on its top."},
}
## How a ship moves till it's told otherwise.
const PLAIN := "steady,blue,none"


## How it moves, read from its string: {flies, engines (a colour's name, or the player's own as six hex
## letters), style (the engines'), lights}, anything unknown as plain.
static func read(moves: String) -> Dictionary:
	var parts := moves.split(",")
	var engines := (parts[1] if parts.size() > 1 else "").split(":")
	return {
		"flies": parts[0] if parts.size() > 0 and (FLIES.has(parts[0]) or bobs(parts[0]).size() == BOBS.size()) else "steady",
		"engines": engines[0] if ENGINES.has(engines[0]) or own_colour(engines[0]) else "blue",
		"style": engines[1] if engines.size() > 1 and STYLES.has(engines[1]) else "plume",
		"lights": parts[2] if parts.size() > 2 and (LIGHTS.has(parts[2]) or not _lamp_parts(parts[2]).is_empty()) else "none",
	}


## Its lights, read from the string's third part (read()'s "lights"): {on: {id: its colour's six hex letters,
## or "" for its usual colour}, bright, blink (0 to 1 each, 0.5 as it always was)}.
static func lamps(lights: String) -> Dictionary:
	var out := {"on": {}, "bright": 0.5, "blink": 0.5}
	if LAMPS.has(lights):  # (an older ship's "running" or "beacon")
		out["on"][lights] = ""
		return out
	var parts := _lamp_parts(lights)
	if parts.is_empty():
		return out
	var ids := LAMPS.keys()
	for i in ids.size():
		if parts[i + 1] != "-":
			out["on"][ids[i]] = "" if parts[i + 1] == "+" else parts[i + 1]
	out["bright"] = clampf(float(parts[ids.size() + 1]), 0.0, 1.0)
	out["blink"] = clampf(float(parts[ids.size() + 2]), 0.0, 1.0)
	return out


## Lights as kept in the string's third part; none, or one alone as it always was, in an older ship's word.
static func lamps_written(on: Dictionary, bright := 0.5, blink := 0.5) -> String:
	var lit := on.keys().filter(func(id: String) -> bool: return LAMPS.has(id))
	if lit.is_empty():
		return "none"
	if lit.size() == 1 and LIGHTS.has(lit[0]) and str(on[lit[0]]) == "" and is_equal_approx(bright, 0.5) and is_equal_approx(blink, 0.5):
		return lit[0]
	var said := ["lamps"]
	for id: String in LAMPS:
		said.append("-" if not on.has(id) else ("+" if str(on[id]) == "" else str(on[id])))
	said.append(str(snappedf(clampf(bright, 0.0, 1.0), 0.01)))
	said.append(str(snappedf(clampf(blink, 0.0, 1.0), 0.01)))
	return ":".join(said)


## A light's colour: the player's own, or its usual one.
static func lamp_colour(id: String, own: String) -> Color:
	return Color.html(own) if own_colour(own) else LAMPS[id]["colour"]


## Its lights in words ("no lights", "running lights and a beacon").
static func lamps_words(lights: String) -> String:
	var lit: Array = lamps(lights)["on"].keys().map(func(id: String) -> String: return str(LAMPS[id]["words"]).to_lower())
	if lit.is_empty():
		return "no lights"
	return lit[0] if lit.size() == 1 else "%s and %s" % [", ".join(lit.slice(0, -1)), lit[-1]]


## The parts of a "lamps:..." string, [] if it isn't one that reads.
static func _lamp_parts(lights: String) -> PackedStringArray:
	var parts := lights.split(":")
	if parts.size() != LAMPS.size() + 3 or parts[0] != "lamps":
		return PackedStringArray()
	for i in range(1, LAMPS.size() + 1):
		if parts[i] != "-" and parts[i] != "+" and not own_colour(parts[i]):
			return PackedStringArray()
	if not parts[-1].is_valid_float() or not parts[-2].is_valid_float():
		return PackedStringArray()
	return parts


## Whether this is a colour of the player's own: six hex letters.
static func own_colour(engines: String) -> bool:
	return engines.length() == 6 and engines.is_valid_hex_number()


## The engines' colour (a name's, or the player's own).
static func engine_colour(engines: String) -> Color:
	if own_colour(engines):
		return Color.html(engines)
	return ENGINES.get(engines, ENGINES["blue"])["colour"]


## The engines' colour in words ("amber", "a colour of your own", "no glow").
static func engine_words(engines: String) -> String:
	if own_colour(engines):
		return "a colour of your own"
	return "no glow" if engines == "none" else str(ENGINES.get(engines, ENGINES["blue"])["words"]).to_lower()


## The engines as kept in the string's second part: the colour, and the style after it unless it's the plain plume.
static func engine_written(engines: String, style: String) -> String:
	return engines if style == "plume" or not STYLES.has(style) or engines == "none" else "%s:%s" % [engines, style]


## How it moves, as kept in the save. set: placed()'s, added only when the player's chosen something there.
static func written(flies: String, engines: String, lights: String, chosen := {}) -> String:
	var plain := "%s,%s,%s" % [flies, engines, lights]
	var turn := posmod(int(chosen.get("turn", 0)), 360)
	if turn == 0 and not chosen.get("placed", false):
		return plain
	if not chosen.get("placed", false):
		return "%s,%d,," % [plain, turn]
	var put := "%s,%d,%s,%s" % [plain, turn, _share(chosen.get("across", 0.0)), _share(chosen.get("up", 0.0))]
	var along := float(chosen.get("along", 1.0))
	return put if along >= 1.0 else "%s,%s" % [put, _share(along)]  # (along its length only when it's not at the back)


## The player's own facing and engine place, read from its string: {turn: degrees about its up, from how the
## game faced it; placed: whether they've put the engines somewhere; across, up: where, -1 to 1 across its width
## (left to right, seen from behind) and its height; along: where along its length, 1 its back (as it is unless
## said), 0 its middle, -1 its nose}. Nothing chosen: no turn, the engines where code measures its back.
static func placed(moves: String) -> Dictionary:
	var parts := moves.split(",")
	var turn := posmod(int(parts[3]), 360) if parts.size() > 3 and parts[3].is_valid_int() else 0
	var put := parts.size() > 5 and parts[4].is_valid_float() and parts[5].is_valid_float()
	var along := clampf(float(parts[6]), -1.0, 1.0) if put and parts.size() > 6 and parts[6].is_valid_float() else 1.0
	return {"turn": turn, "placed": put, "along": along,
		"across": clampf(float(parts[4]), -1.0, 1.0) if put else 0.0, "up": clampf(float(parts[5]), -1.0, 1.0) if put else 0.0}


## The four sliders in a string's first part ("0.42:0.3:0.31:0"), each 0 to 1; [] if it isn't four numbers.
static func bobs(flies: String) -> Array:
	var parts := flies.split(":")
	if parts.size() != BOBS.size():
		return []
	var out := []
	for part in parts:
		if not part.is_valid_float():
			return []
		out.append(clampf(float(part), 0.0, 1.0))
	return out


## Where the sliders stand for a string's first part: its own four, or a ready-made way's nearest.
static func sliders(flies: String) -> Array:
	var own := bobs(flies)
	if not own.is_empty():
		return own
	var how: Dictionary = FLIES.get(flies, FLIES["steady"])
	return [clampf(float(how["bob"]) / MOST_BOB, 0.0, 1.0), clampf(inverse_lerp(BOB_SPEEDS[0], BOB_SPEEDS[1], float(how["bob_speed"])), 0.0, 1.0),
		clampf(float(how["bank"]) / MOST_BANK, 0.0, 1.0), clampf(float(how["sway"]) / MOST_SWAY, 0.0, 1.0)]


## Four sliders as kept in the string's first part.
static func bob_written(values: Array) -> String:
	return ":".join(values.map(func(v: float) -> String: return str(snappedf(clampf(v, 0.0, 1.0), 0.01))))


## The ship's motion for a string's first part: {bob, bob_speed, bank, lean, sway}; a ready-made way's own
## numbers, exactly as it flew, or the sliders' (made_ship.gd flies by these).
static func flying(flies: String) -> Dictionary:
	var own := bobs(flies)
	if own.is_empty():
		return FLIES.get(flies, FLIES["steady"])
	return {"bob": MOST_BOB * float(own[0]), "bob_speed": lerpf(BOB_SPEEDS[0], BOB_SPEEDS[1], float(own[1])), "lean": lerpf(LEANS[0], LEANS[1], float(own[1])),
		"bank": MOST_BANK * float(own[2]), "sway": MOST_SWAY * float(own[3])}


## How it bobs along, in a few plain words ("a gentle hover, quick, leaning deep into turns, swimming").
static func bob_words(flies: String) -> String:
	if FLIES.has(flies):
		return str(FLIES[flies]["words"]).to_lower()
	var at := sliders(flies)
	var said := ["hardly bobbing" if at[0] < 0.25 else ("a deep bob" if at[0] > 0.7 else "a gentle hover"),
		"heavy and slow" if at[1] < 0.25 else ("quick" if at[1] > 0.7 else "unhurried"),
		"flat through turns" if at[2] < 0.25 else ("leaning deep into turns" if at[2] > 0.7 else "leaning into turns")]
	if at[3] > 0.3:
		said.append("swimming")
	return ", ".join(said)


## The question for the words model: where the four sliders start for this ship, from its captain's words
## (rule 3: numbers on code's dials, nothing else). {messages, schema}
static func bob_question(ship: Dictionary) -> Dictionary:
	var lines := [_ship_lines(ship)]
	var dials := []
	var props := {}
	for dial: Dictionary in BOBS:
		dials.append("- \"%s\": 0 %s, 10 %s. %s" % [dial["id"], str(dial["low"]).to_lower(), str(dial["high"]).to_lower(), dial["hint"]])
		props[dial["id"]] = {"type": "integer", "minimum": 0, "maximum": 10}
	lines.append("Set each dial, 0 to 10, to suit this ship's shape, weight and manner:\n%s" % "\n".join(dials))
	var schema := {"title": "ship bob", "type": "object", "required": props.keys(), "properties": props}
	return {"messages": [{"role": "system", "content": BOB_SYSTEM}, {"role": "user", "content": "\n\n".join(lines)}], "schema": schema}


## The question for the words model: the engines' colour and style to start with, for this ship, from its
## captain's words (rule 3: picked on code's lists): its name, description and manner, and the sheet's How it
## travels as written, when there is one (where a captain says what's behind a ship: the second tuning round,
## 27 Dec 2026; the bob's ask and the look's were given it too, no better, and put back). {messages, schema}
static func engines_question(ship: Dictionary) -> Dictionary:
	var lines := [_ship_lines(ship)]
	var travel := str(ship.get("sheet", {}).get("travel", "")).strip_edges()
	if travel != "":
		lines.append("How it travels, in the captain's words: %s" % travel)
	lines.append("Choose the colour of its engines' glow (\"none\" for a ship with no engines, one that drifts, sails or swims): %s." % ", ".join(ENGINES.keys()))
	var styles := []
	for id: String in STYLES:
		styles.append("- \"%s\": %s" % [id, STYLES[id]["hint"]])
	lines.append("And what its engines are like:\n%s" % "\n".join(styles))
	var schema := {"title": "ship engines", "type": "object", "required": ["colour", "style"],
		"properties": {"colour": {"type": "string", "enum": ENGINES.keys()}, "style": {"type": "string", "enum": STYLES.keys()}}}
	return {"messages": [{"role": "system", "content": ENGINES_SYSTEM}, {"role": "user", "content": "\n\n".join(lines)}], "schema": schema}


## An answer read as {engines, style}; {} if either isn't on code's list.
static func engines_read(answer: Variant) -> Dictionary:
	if not (answer is Dictionary) or not ENGINES.has(str(answer.get("colour", ""))) or not STYLES.has(str(answer.get("style", ""))):
		return {}
	return {"engines": str(answer["colour"]), "style": str(answer["style"])}


## The ship as the questions here say it: its name, its description and its manner.
static func _ship_lines(ship: Dictionary) -> String:
	var called := str(ship.get("name", "")).strip_edges()
	var said := "The ship: %s. %s" % [called if called != "" else "unnamed", str(ship.get("description", "")).strip_edges()]
	var manner := str(ship.get("sheet", {}).get("personality", "")).strip_edges()
	return said if manner == "" else "%s\n\nIts manner: %s" % [said, manner]


## An answer read as four sliders (0 to 1 each); [] if any dial's missing or not a number.
static func bob_read(answer: Variant) -> Array:
	if not (answer is Dictionary):
		return []
	var out := []
	for dial: Dictionary in BOBS:
		var given: Variant = (answer as Dictionary).get(dial["id"], null)
		if not (given is float or given is int):
			return []
		out.append(clampf(float(given) / 10.0, 0.0, 1.0))
	return out


static func _share(value: float) -> String:
	return str(snappedf(clampf(value, -1.0, 1.0), 0.01))
