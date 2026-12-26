extends RefCounted
# gdlint: disable=max-line-length
## A ship's own take on the wormhole tunnel (concept: "The ship"; the plan's "Each ship's own take on the
## tunnel"): what the game makes of the sheet's Wormhole effect, the captain's words kept as written beside it
## (rule 4). Code owns what a tunnel can do (rule 3): the lists below, every one a setting the tunnel already
## has (tunnel.gdshader, jump.gd's tunnel_look) or a way of opening and sounding that code draws and plays. The
## words model only chooses from them. In the yard's Wormhole stage (tunnel_stage.gd) it gives VARIANTS takes on
## the words and the captain picks one; a ship launched without one picked is asked for in flight, once (ASKS
## tries at most: rule 1), while the first system's written (system_writer.gd), so the first jump has it. A take tints and shapes each wormhole's
## own roll, never replaces it: two wormholes still differ for one ship, and one wormhole for two ships. With no
## words, no words model or no useful answer the take's empty and every wormhole is as code rolled it.
##
##   ship["tunnel_take"] = {"from": the words it was made from, "colour", "pace", "twist", "path", "streaks",
##       "effects": [...], "sides", "opening", "sound", "reading": the model's line on how it shows the words}     ({} but for "from": nothing changed)

const SeededRng = preload("res://scripts/util/seeded_rng.gd")

## How often a ship's take is asked for in flight (an answer of no use or an error counts; a stop for another job doesn't).
const ASKS := 2
## What a choice says when the words say nothing about it.
const PLAIN := "as it comes"
## The colours a ship can lean every wormhole towards.
const COLOURS := {
	"red": Color(1.0, 0.18, 0.14), "orange": Color(1.0, 0.52, 0.1), "gold": Color(1.0, 0.8, 0.25), "green": Color(0.25, 1.0, 0.4),
	"teal": Color(0.15, 0.95, 0.85), "blue": Color(0.2, 0.45, 1.0), "violet": Color(0.62, 0.3, 1.0), "pink": Color(1.0, 0.4, 0.75),
	"white": Color(1.0, 1.0, 1.0),
}
## The parts a reading may leave open, which the yard's dice vary unless the words speak of them.
const OPEN_PARTS := ["pace", "twist", "path", "streaks", "sound"]
const PACES := ["slow", "fast"]
const TWISTS := ["still", "wild"]
const PATHS := ["straight", "winding"]
const STREAKS := ["fine", "broad"]
## The tunnel's effects a ship can always have (two at most), whatever the wormhole rolled.
const EFFECTS := ["rings", "sparks", "coils", "flat sides"]
const MOST_EFFECTS := 2
## How a wormhole opens for this ship: the number is the shader's (tunnel.gdshader's opening).
const OPENINGS := {"fade": 0, "iris": 1, "tear": 2, "fold": 3, "pierce": 4, "spin": 5, "swallow": 6}
## What the hum does on the way through (tunnel.gd plays it).
const SOUNDS := ["rising", "falling", "wavering", "hushed"]
## The most letters of a take's reading: the model's own short line on how the take shows the captain's words.
const READING_LIMIT := 90
## How far a wormhole's own colours lean to the ship's.
const TINT := 0.6
## How many takes the yard offers to choose between (never more: rule 1).
const VARIANTS := 5
const READINGS_SYSTEM := "You write short captions for a space game: how each of five wormhole effects shows what a captain wrote about their ship's wormholes. Plain and vivid, never technical."
const SYSTEM := "You set how a spaceship's trips through wormholes look and sound in a space game, by choosing from fixed lists, from the captain's own words about it. Choose what the words plainly call for. Where the words say nothing about a thing, choose \"as it comes\": never fill a gap with a guess."


## The sheet's Wormhole effect, as written.
static func words(ship: Dictionary) -> String:
	return str(ship.get("sheet", {}).get("wormhole_effect", "")).strip_edges()


## Whether a ship's take needs no asking: made from the words it has now, or asked as often as it may be.
static func settled(ship: Dictionary) -> bool:
	var take: Variant = ship.get("tunnel_take", null)
	return take is Dictionary and str((take as Dictionary).get("from", "")) == words(ship)


## The question for the words model, for one take (asked in flight, for a ship launched without one picked):
## {messages, schema}.
static func question(ship: Dictionary) -> Dictionary:
	var lines := [_ship_lines(ship), "Choose, for every trip this ship makes:\n" + _choices()]
	lines.append("Most captains' words speak of only two or three of these. A colour, a pace, a twist, a path, streaks or a sound the words don't name or plainly call for is \"%s\"." % PLAIN)
	lines.append("- \"spoken_of\": which of pace, twist, path, streaks and sound the captain's words themselves speak of (\"slowly\" speaks of pace, \"sings\" of sound). Often none.")
	var props := _props()
	props["spoken_of"] = {"type": "array", "items": {"type": "string", "enum": OPEN_PARTS}}
	var schema := {"title": "tunnel take", "type": "object", "required": props.keys(), "properties": props}
	return {"messages": [{"role": "system", "content": SYSTEM}, {"role": "user", "content": "\n\n".join(lines)}], "schema": schema}


## The yard's Wormhole stage's VARIANTS takes on a ship's words, no two alike (rule 3: the model reads the words,
## code's dice make the variations). plain: the one plain reading of the words (question's answer, read). The
## first take is that reading itself; the rest keep what it settled from the words (its way of opening, its
## colour, its effects) and roll what's left open (pace, twist, path, streaks, the hum, one more effect). With
## no reading ({}: no words written, no words model) all five are code's dice. nth: which set this is for the
## ship (0 the first), so "five others" differ. Asked of the model as five takes it varied the opening the
## words call for, and as five small asks it repeated itself (llm-tuning.md, 26 Dec).
static func variants(ship: Dictionary, plain: Dictionary = {}, nth := 0) -> Array:
	var takes := []
	var seen := {}
	var rng := SeededRng.make(absi(hash(str(ship.get("name", "")) + str(ship.get("description", "")) + words(ship))), "tunnel takes %d" % nth)
	var read_it := plain.size() > 1  # (more than its "from": something was read from the words)
	if read_it and nth == 0:
		takes.append(plain.duplicate(true))
		seen[told({"tunnel_take": plain})] = true
	var tries := 0
	while takes.size() < VARIANTS and tries < 200:
		tries += 1
		var take := varied(plain, rng) if read_it else rolled(ship, rng)
		if not seen.has(told({"tunnel_take": take})):
			seen[told({"tunnel_take": take})] = true
			takes.append(take)
	return takes


## A take that keeps what a plain reading settled from the words (its opening, colour and effects, and any of
## pace, twist, path, streaks and sound the reading says the words speak of) and rolls the rest afresh by
## code's dice: only what the words leave open is varied (rule 4).
static func varied(plain: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var take := {"from": plain.get("from", "")}
	for part: String in ["opening", "colour", "sides"]:
		if plain.has(part):
			take[part] = plain[part]
	var spoken: Array = plain.get("spoken_of", [])
	if not spoken.is_empty():
		take["spoken_of"] = spoken.duplicate()
	for part: Array in [["pace", PACES], ["twist", TWISTS], ["path", PATHS], ["streaks", STREAKS], ["sound", SOUNDS]]:
		if part[0] in spoken:
			take[part[0]] = plain[part[0]]
		elif rng.randf() < 0.6:
			take[part[0]] = part[1][rng.randi_range(0, (part[1] as Array).size() - 1)]
	var effects: Array = (plain.get("effects", []) as Array).duplicate()
	var more: String = EFFECTS[rng.randi_range(0, EFFECTS.size() - 1)]
	if effects.size() < MOST_EFFECTS and not more in effects and rng.randf() < 0.5:
		effects.append(more)
		if more == "flat sides":
			take["sides"] = rng.randi_range(3, 8)
	if not effects.is_empty():
		take["effects"] = effects
	return take


## The question for the five takes' readings: one short line each, in the model's words, on how that take
## shows what the captain wrote (the AI's part: words). {messages, schema}
static func readings_question(ship: Dictionary, takes: Array) -> Dictionary:
	var rows := []
	for i in takes.size():
		rows.append("%d. %s" % [i + 1, told({"tunnel_take": takes[i]})])
	var lines := [_ship_lines(ship), "Five ways this ship's wormholes could open and run, for the captain to choose between:\n%s" % "\n".join(rows)]
	lines.append("For each, in that order, one short line for the captain, at most 12 words, saying how it shows their words: what in the tunnel stands for what they wrote (for falling leaves: \"Your leaves: orange coils winding slowly down\"). Only what that way has, nothing a tunnel can't do, and no two lines alike.")
	var schema := {"title": "tunnel readings", "type": "object", "required": ["readings"],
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


## A take by code's dice alone: a way of opening and a colour always, the rest each there about half the time.
static func rolled(ship: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var ways := OPENINGS.keys().filter(func(way: String) -> bool: return way != "fade")
	var take := {"from": words(ship), "opening": ways[rng.randi_range(0, ways.size() - 1)], "colour": COLOURS.keys()[rng.randi_range(0, COLOURS.size() - 1)]}
	for part: Array in [["pace", PACES], ["twist", TWISTS], ["path", PATHS], ["streaks", STREAKS], ["sound", SOUNDS]]:
		if rng.randf() < 0.5:
			take[part[0]] = part[1][rng.randi_range(0, (part[1] as Array).size() - 1)]
	if rng.randf() < 0.6:
		take["effects"] = [EFFECTS[rng.randi_range(0, EFFECTS.size() - 1)]]
		if take["effects"][0] == "flat sides":
			take["sides"] = rng.randi_range(3, 8)
	return take


## A plain wormhole's roll, for showing a take where there's no wormhole yet (the yard): what jump.gd's
## tunnel_look gives, in the middle of every range, with no effects of its own.
static func sample() -> Dictionary:
	return {"colour": Color(0.45, 0.75, 1.0), "throat": Color(0.7, 0.85, 1.0), "speed": 1.7, "twist": 0.3, "fineness": 3.5, "rings": 0.0,
		"bend": 0.1, "bend_rate": 0.45, "bend_seed": 12.0, "shift_colour": Color(0.75, 0.6, 1.0), "shift": 0.4, "sparks": 0.0, "coils": 0.0, "sides": 0.0}


static func _ship_lines(ship: Dictionary) -> String:
	var called := str(ship.get("name", "")).strip_edges()
	return "The ship: %s. %s\n\nWhat its wormholes are like, in the captain's words: %s" % [called if called != "" else "unnamed", str(ship.get("description", "")).strip_edges(), words(ship)]


static func _choices() -> String:
	return "\n".join([
		"- \"opening\": how the wormhole opens in front of it. fade: it simply appears. iris: a round hole widening from the middle. tear: a ragged rip across space. fold: a square doorway unfolding. pierce: a thin slit stabbed open, then widening. spin: a spinning hoop that grows. swallow: the dark closes in from the edges first.",
		"- \"colour\": the colour its wormholes lean to (%s), or \"%s\"." % [", ".join(COLOURS.keys()), PLAIN],
		"- \"pace\": slow, fast, or \"%s\"." % PLAIN,
		"- \"twist\": still (hardly turning), wild (spinning hard), or \"%s\"." % PLAIN,
		"- \"path\": straight, winding, or \"%s\"." % PLAIN,
		"- \"streaks\": the light on its walls: fine (thin threads), broad (wide bands), or \"%s\"." % PLAIN,
		"- \"effects\": none, one or two it always has: rings (bright hoops rushing past), sparks (motes flying by), coils (ropes of light winding down it), flat sides (a tube of flat walls, not a round one: for a box, a square, a corridor, a crystal).",
		"- \"sides\": how many flat walls, 3 to 8 (used only with flat sides; a box or a square is 4).",
		"- \"sound\": what the ship's hum does on the way through: rising, falling, wavering, hushed, or \"%s\"." % PLAIN,
	])


static func _props() -> Dictionary:
	var pick := func(from: Array) -> Dictionary: return {"type": "string", "enum": [PLAIN] + from}
	return {
		"opening": {"type": "string", "enum": OPENINGS.keys()},
		"colour": pick.call(COLOURS.keys()), "pace": pick.call(PACES), "twist": pick.call(TWISTS), "path": pick.call(PATHS), "streaks": pick.call(STREAKS),
		"effects": {"type": "array", "maxItems": MOST_EFFECTS, "items": {"type": "string", "enum": EFFECTS}},
		"sides": {"type": "integer", "minimum": 3, "maximum": 8},
		"sound": pick.call(SOUNDS),
	}


## An answer read as a take: only choices from code's lists are kept, anything else left as it comes. {} if
## it's no answer at all.
static func read(ship: Dictionary, answer: Variant) -> Dictionary:
	if not (answer is Dictionary) or (answer as Dictionary).is_empty():
		return {}
	var said: Dictionary = answer
	var take := {"from": words(ship)}
	var lists := {"colour": COLOURS.keys(), "pace": PACES, "twist": TWISTS, "path": PATHS, "streaks": STREAKS, "sound": SOUNDS, "opening": OPENINGS.keys()}
	for part: String in lists:
		var chosen := str(said.get(part, "")).strip_edges().to_lower()
		if chosen in lists[part] and chosen != "fade":
			take[part] = chosen
	var effects := []
	var given: Variant = said.get("effects", [])
	if given is Array:
		for each: Variant in given:
			var effect := str(each).strip_edges().to_lower()
			if effect in EFFECTS and not effect in effects and effects.size() < MOST_EFFECTS:
				effects.append(effect)
	if not effects.is_empty():
		take["effects"] = effects
	if "flat sides" in effects:
		take["sides"] = clampi(int(said.get("sides", 4)), 3, 8)
	var spoken := []
	var named: Variant = said.get("spoken_of", [])
	if named is Array:
		for each: Variant in named:
			if str(each) in OPEN_PARTS and take.has(str(each)) and not str(each) in spoken:
				spoken.append(str(each))
	if not spoken.is_empty():
		take["spoken_of"] = spoken  # (what the words themselves settle, beyond the opening, colour and effects: kept in every variation)
	var reading := str(said.get("reading", "")).replace("\n", " ").strip_edges().left(READING_LIMIT)
	if reading != "":
		take["reading"] = reading
	return take


## An answer kept with the ship, counted either way; at the last try with nothing of use, an empty take (every
## wormhole as it comes). Whether the ship's take is settled now.
static func apply(ship: Dictionary, answer: Variant) -> bool:
	ship["tunnel_asks"] = int(ship.get("tunnel_asks", 0)) + 1
	var take := read(ship, answer)
	if take.is_empty() and int(ship["tunnel_asks"]) >= ASKS:
		take = {"from": words(ship)}
	if not take.is_empty():
		ship["tunnel_take"] = take
	return settled(ship)


## A ship with nothing to ask (no words written, or no words model to ask): every wormhole as it comes.
static func leave_plain(ship: Dictionary) -> void:
	ship["tunnel_take"] = {"from": words(ship)}


## A wormhole's own look (jump.gd's tunnel_look) as this ship takes it: leaned to its colour, shaped by its
## choices, its effects always there; and how it opens and sounds. The wormhole's roll is still under it.
static func applied(its: Dictionary, ship: Dictionary) -> Dictionary:
	var take: Dictionary = ship.get("tunnel_take", {}) if ship.get("tunnel_take", {}) is Dictionary else {}
	var out := its.duplicate()
	if COLOURS.has(take.get("colour", "")):
		var lean: Color = COLOURS[take["colour"]]
		out["colour"] = (its["colour"] as Color).lerp(lean, TINT)
		out["throat"] = (its["throat"] as Color).lerp(lean.lerp(Color.WHITE, 0.35), TINT)
	match str(take.get("pace", "")):
		"slow":
			out["speed"] = float(its["speed"]) * 0.55
		"fast":
			out["speed"] = float(its["speed"]) * 1.6
	match str(take.get("twist", "")):
		"still":
			out["twist"] = float(its["twist"]) * 0.2
		"wild":
			out["twist"] = signf(float(its["twist"])) * maxf(absf(float(its["twist"])) * 1.8, 0.7)
	match str(take.get("path", "")):
		"straight":
			out["bend"] = float(its["bend"]) * 0.2
		"winding":
			out["bend"] = minf(float(its["bend"]) * 1.7, 0.24)
	match str(take.get("streaks", "")):
		"fine":
			out["fineness"] = maxf(float(its["fineness"]), 5.5)
		"broad":
			out["fineness"] = minf(float(its["fineness"]), 1.8)
	for effect: String in take.get("effects", []):
		match effect:
			"rings":
				out["rings"] = maxf(float(its["rings"]), 0.85)
			"sparks":
				out["sparks"] = maxf(float(its["sparks"]), 0.85)
			"coils":
				out["coils"] = float(its["coils"]) if absf(float(its["coils"])) >= 1.0 else 3.0
			"flat sides":
				out["sides"] = float(clampi(int(take.get("sides", 4)), 3, 8))
	out["opening"] = int(OPENINGS.get(str(take.get("opening", "fade")), 0))
	out["sound"] = str(take.get("sound", ""))
	return out


## What the game made of the words, said plainly for the Ship panel ("" nothing: as every wormhole comes).
static func told(ship: Dictionary) -> String:
	var take: Dictionary = ship.get("tunnel_take", {}) if ship.get("tunnel_take", {}) is Dictionary else {}
	var parts := []
	var openings := {"iris": "opens like an iris", "tear": "tears open", "fold": "unfolds as a square door", "pierce": "is stabbed open, a slit that widens",
		"spin": "spins open as a hoop", "swallow": "closes the dark in first"}
	if openings.has(take.get("opening", "")):
		parts.append(openings[take["opening"]])
	if take.has("colour"):
		parts.append("leans %s" % take["colour"])
	var ways := {"pace": {"slow": "slow", "fast": "fast"}, "twist": {"still": "hardly turning", "wild": "spinning hard"},
		"path": {"straight": "straight", "winding": "winding"}, "streaks": {"fine": "fine threads of light", "broad": "broad bands of light"}}
	for part: String in ways:
		if (ways[part] as Dictionary).has(take.get(part, "")):
			parts.append(ways[part][take[part]])
	for effect: String in take.get("effects", []):
		parts.append("%d flat sides" % int(take.get("sides", 4)) if effect == "flat sides" else "always %s" % effect)
	var sounds := {"rising": "the hum rising", "falling": "the hum falling", "wavering": "the hum wavering", "hushed": "the hum hushed"}
	if sounds.has(take.get("sound", "")):
		parts.append(sounds[take["sound"]])
	return ", ".join(parts)
