extends RefCounted
## The galaxy, made as it's discovered (concept: "The galaxy is made as it's discovered"). Code rolls
## the dice (golden rule 3): each system's star, how many planets (a fixed budget: golden rule 1),
## their sizes, orbits, kinds and any life, which earn a name of their own, an asteroid belt, a station,
## wreck, beacon or other extra or two, the wormholes out, the system's mood, and how the sky looks. The AI's layers
## put names and looks on these (system_words.gd), music later; until then a system has stand-in names
## ("Home II"), its planets plain grey spheres, and only the home system exists.
##
## Every roll comes from the game's seed and a name saying what it's for (seeded_rng.gd), so the
## same game always makes the same galaxy. Held as plain dictionaries, so a game saves as JSON
## (numbers come back from JSON as floats: read them through the helpers here).

const SeededRng = preload("res://scripts/util/seeded_rng.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const SystemTheme = preload("res://scripts/galaxy/theme.gd")

## Star classes, coolest first, with how often each turns up, its colour and its size on screen.
const STARS := [
	{"class": "M", "weight": 35, "colour": "ffb27a", "radius": 9.0},
	{"class": "K", "weight": 20, "colour": "ffcf9c", "radius": 11.0},
	{"class": "G", "weight": 16, "colour": "fff1d8", "radius": 13.0},
	{"class": "F", "weight": 11, "colour": "fffaf2", "radius": 14.5},
	{"class": "A", "weight": 9, "colour": "e2eaff", "radius": 16.5},
	{"class": "B", "weight": 7, "colour": "bccfff", "radius": 19.0},
	{"class": "O", "weight": 2, "colour": "a3b8ff", "radius": 22.0},
]
## What each class means, in a line, for the player (a hover on the status panel). Real astronomy,
## kept by code: the facts of a star are never the AI's to make up.
const CLASS_NOTES := {
	"O": "Class O: blue, the hottest and rarest kind; many times Sol's size, burning out in a few million years.",
	"B": "Class B: blue-white, very hot and bright, several times Sol's size.",
	"A": "Class A: white, hotter and brighter than Sol and about twice its size, like Sirius or Vega.",
	"F": "Class F: yellow-white, a little hotter and bigger than Sol, like Procyon.",
	"G": "Class G: yellow, like Sol, Earth's own star; steady, with billions of years ahead of it.",
	"K": "Class K: orange, a little cooler and smaller than Sol, and longer-lived.",
	"M": "Class M: a red dwarf; small, cool and dim, the commonest star there is, living for trillions of years.",
}
const CLASS_ORDER := (
	"Stars are sorted by how hot they are, hottest first: O, B, A, F, G, K, M."
	+ " Sol, Earth's own star, is a G: yellow, about 5,500 °C at its surface."
)
const PLANETS := Vector2i(2, 7)  # how many planets a system can have: the budget
## How many wormholes lead on from a system as it's made, beside the way back (Russell, 25 Dec 2026: none is a dead end,
## till the system's put right and one more is found: find_way), and from the home system, which has no way back
## and always at least one way on (Russell, 25 Dec 2026).
const WAYS_ON := Vector2i(0, 2)
const HOME_WAYS_ON := Vector2i(1, 2)
## Which rolls a system was made with (2: its wormholes as WAYS_ON; an older save's systems have none, and keep theirs).
const ROLLS := 2
## What a wormhole rung open by a system put right is called, so it's told from the ones that were there
## (Russell, 25 Dec 2026); one a system.
const FOUND_NAME := "Resonance wormhole"
## What an uncharted system is called till its captain names it (a system reached through a Resonance wormhole:
## Russell, 26 Dec 2026), with its number among them, and how long a captain's name for a place can be.
const UNCHARTED_NAME := "Uncharted"
const OWN_NAME_LIMIT := 40
const BINARY_CHANCE := 0.2
const BELT_CHANCE := 0.45
const ROMAN := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
## The system's mood: what its words (and later its music) are written in. Code picks; the AI never does.
const MOODS := ["lonely", "serene", "mournful", "tense", "wondrous", "eerie", "hopeful", "ancient", "restless", "stately"]
## How hot each class of star leaves its nearest planet (1.0: temperate); further planets are colder.
const HEAT := {"O": 3.2, "B": 2.6, "A": 2.0, "F": 1.5, "G": 1.25, "K": 1.0, "M": 0.8}
## A planet's kind, by how warm its orbit is and whether it's a giant: [kind, weight].
const KINDS := {
	"hot": [["molten world", 3], ["scorched rock", 4], ["barren rock", 3]],
	"temperate": [["ocean world", 4], ["desert world", 3], ["jungle world", 2], ["barren rock", 2], ["toxic world", 2]],
	"cold": [["ice world", 4], ["barren rock", 3], ["frozen ocean world", 2]],
	"hot giant": [["scorching gas giant", 1]],
	"giant": [["gas giant", 4], ["ringed gas giant", 2]],
	"cold giant": [["ice giant", 3], ["ringed ice giant", 1], ["gas giant", 2]],
}
## Any life: [what, weight], on kinds that can hold it; everywhere else, none.
const LIFE := {
	"ocean world": [["none", 3], ["simple", 4], ["complex", 3]],
	"jungle world": [["simple", 3], ["complex", 5]],
	"frozen ocean world": [["none", 6], ["simple", 4]],
	"desert world": [["none", 7], ["simple", 3]],
	"toxic world": [["none", 7], ["simple", 3]],
	"ice world": [["none", 9], ["simple", 1]],
}
const SPECIAL_NAME_CHANCE := 0.35  # a planet with a name of its own, not "<star> III"
## The extras near the planets: how many (a budget: golden rule 1, weighted) and their kinds.
const EXTRAS := [[0, 3], [1, 4], [2, 3]]
## What an extra is, rolled by code (Russell, 25 Dec 2026: three kinds was too few to tell systems apart). Each a thing
## seen near a planet; the 9B names and describes it, Klein paints it.
const EXTRA_KINDS := [["station", 4], ["ship", 3], ["wreck", 3], ["obelisk", 2], ["beacon", 2], ["shipyard", 2],
	["mining rig", 2], ["relay satellite", 2], ["mirror array", 1], ["research outpost", 2], ["ship graveyard", 1],
	["alien artefact", 1], ["seed vault", 1], ["solar sail", 1], ["lighthouse", 1], ["monastery", 1]]
## The sound each name begins with, rolled by code (small models give the same few names: two stars called
## Cinder on five seeds, 25 Dec 2026, llm-tuning.md): the star's, each named planet's, each extra's.
const SOUNDS := ["Ka", "Ve", "Tor", "Mi", "Sha", "Or", "Le", "Bri", "Du", "Ys", "Qua", "Ne", "Zo", "Ar", "Il", "Fen", "Go", "Ru", "Thal",
	"Pe", "Sel", "Ux", "Hal", "Cor", "Ti", "Ba", "Wen", "Ja", "Lo", "Em", "Pra", "Os", "Ky", "Dra", "Su", "Mor"]
const HOME := "s0"


## A new galaxy for a new game: the home system, known, its wormholes leading to blanks.
static func make(galaxy_seed: int) -> Dictionary:
	var rng := SeededRng.make(galaxy_seed, "galaxy/band")
	# The galaxy's plane, the same from every system (concept: one galaxy, its band lying the same way).
	var band := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized()
	if band.length() < 0.5:
		band = Vector3.UP
	return {
		"seed": galaxy_seed,
		"band": [band.x, band.y, band.z],
		"systems": {HOME: system(galaxy_seed, 0, "Home", Vector2.ZERO)},
		"known": [HOME],
	}


## Where a new game starts: the home system, by its first planet.
static func start(galaxy: Dictionary) -> Dictionary:
	var home: Dictionary = galaxy["systems"][HOME]
	return {"system": HOME, "at": str(home["planets"][0]["id"])}


## One system, rolled from the game's seed and its number. at is where it sits on the galaxy map.
static func system(galaxy_seed: int, index: int, system_name: String, at: Vector2) -> Dictionary:
	var tag := "system:%d/" % index
	var star_rng := SeededRng.make(galaxy_seed, tag + "star")
	var star := _star(star_rng, STARS)
	var companion := {}
	var clear := float(star["radius"]) * 3.0 + 25.0  # the inner planets' room from the star
	if star_rng.randf() < BINARY_CHANCE:
		companion = _star(star_rng, STARS.slice(0, 3))  # a cooler second sun
		companion["distance"] = float(star["radius"]) * 2.4 + float(companion["radius"])
		companion["angle"] = star_rng.randf() * TAU
		clear += float(companion["distance"])

	var planet_rng := SeededRng.make(galaxy_seed, tag + "planets")
	var planets := []
	var orbit := clear
	for i in planet_rng.randi_range(PLANETS.x, PLANETS.y):
		var giant := i >= 2 and planet_rng.randf() < 0.35
		planets.append({
			"id": "p%d" % (i + 1),
			"name": "%s %s" % [system_name, ROMAN[i]],
			"kind": "planet",
			"orbit": orbit,
			"angle": planet_rng.randf() * TAU,
			"radius": planet_rng.randf_range(4.5, 8.0) if giant else planet_rng.randf_range(1.3, 2.8),
			"grey": planet_rng.randf_range(0.45, 0.75),  # a stand-in shade until the AI gives it a look
		})
		orbit = orbit * planet_rng.randf_range(1.35, 1.7) + 12.0

	var belt := {}
	var belt_rng := SeededRng.make(galaxy_seed, tag + "belt")
	if planets.size() >= 2 and belt_rng.randf() < BELT_CHANCE:
		var k := belt_rng.randi_range(0, planets.size() - 2)
		var inner := float(planets[k]["orbit"])
		var outer := float(planets[k + 1]["orbit"])
		belt = {"orbit": (inner + outer) / 2.0, "width": (outer - inner) * 0.22, "rocks": belt_rng.randi_range(90, 160)}

	var hole_rng := SeededRng.make(galaxy_seed, tag + "wormholes")
	var wormholes := []
	var count := hole_rng.randi_range(HOME_WAYS_ON.x, HOME_WAYS_ON.y)
	if index > 0:
		count = 1 + hole_rng.randi_range(WAYS_ON.x, WAYS_ON.y)  # (the first is the way back: jump.gd)
	var first := hole_rng.randf() * TAU
	for i in count:
		wormholes.append({
			"id": "w%d" % (i + 1),
			"name": "Wormhole %d" % (i + 1),
			"kind": "wormhole",
			"orbit": orbit * 1.15 + 30.0,
			"angle": first + TAU * i / count + hole_rng.randf_range(-0.4, 0.4),
			"radius": 6.0,
			"to": "",  # "" until it's taken: a line to a blank on the galaxy map
		})

	var sky_rng := SeededRng.make(galaxy_seed, tag + "sky")
	var sys := {
		"id": "s%d" % index,
		"index": index,
		"name": system_name,
		"at": [at.x, at.y],
		"star": star,
		"companion": companion,
		"planets": planets,
		"belt": belt,
		"wormholes": wormholes,
		"rolls": ROLLS,
		"sky": {"stars": sky_rng.randf_range(0.35, 0.9), "seed": sky_rng.randf() * 1000.0, "tilt": sky_rng.randf_range(-0.12, 0.12)},
	}
	fill(sys, galaxy_seed)
	return sys


## The rolls added after the first galaxies were saved (25 Dec 2026: the mood, each planet's kind, life
## and name of its own, the extras, the sound each name begins with, a second wormhole where there was one),
## each from its own roll's name so the older rolls come out the same:
## filled into a system that hasn't got them, so an older save's systems get them too (save_store.gd).
static func fill(sys: Dictionary, galaxy_seed: int) -> void:
	var tag := "system:%d/" % int(sys.get("index", 0))
	for hole in sys.get("wormholes", []):  # (one found before they had their own name)
		if bool(hole.get("found", false)):
			hole["name"] = FOUND_NAME
	if not sys.has("mood"):
		sys["mood"] = MOODS[SeededRng.make(galaxy_seed, tag + "mood").randi_range(0, MOODS.size() - 1)]
	var planets: Array = sys.get("planets", [])
	if not planets.is_empty() and not (planets[0] as Dictionary).has("type"):
		var rng := SeededRng.make(galaxy_seed, tag + "planet kinds")
		var heat := float(HEAT.get(str(sys["star"]["class"]), 1.0))
		var first := float(planets[0]["orbit"])
		for body in planets:
			var warmth := heat * pow(first / float(body["orbit"]), 0.9)
			var zone := "hot" if warmth > 1.35 else ("temperate" if warmth > 0.7 else "cold")
			if float(body["radius"]) > 4.0:
				zone = "giant" if zone == "temperate" else zone + " giant"
			body["type"] = _pick(rng, KINDS[zone])
			body["life"] = _pick(rng, LIFE[body["type"]]) if LIFE.has(body["type"]) else "none"
			body["special"] = rng.randf() < SPECIAL_NAME_CHANCE
	if not sys.has("extras"):
		var rng := SeededRng.make(galaxy_seed, tag + "extras")
		var extras := []
		for i in (int(_pick(rng, EXTRAS)) if not planets.is_empty() else 0):
			var near: Dictionary = planets[rng.randi_range(0, planets.size() - 1)]
			var orbit := float(near["orbit"])
			var side := 1.0 if rng.randf() < 0.5 else -1.0
			var what := str(_pick(rng, EXTRA_KINDS))
			extras.append({
				"id": "x%d" % (i + 1),
				"name": "%s %d" % [what.capitalize(), i + 1],
				"kind": "extra",
				"type": what,
				"near": str(near["id"]),
				"orbit": orbit,
				"angle": float(near["angle"]) + side * (float(near["radius"]) * 3.0 + 9.0 + 6.0 * i) / orbit,
				"radius": 1.2,
			})
		sys["extras"] = extras
	var holes: Array = sys.get("wormholes", [])
	if holes.size() == 1 and int(sys.get("rolls", 1)) < ROLLS:  # (a system rolled when one was all it got, before 25 Dec: a second added, opposite)
		var only: Dictionary = holes[0]
		var rng := SeededRng.make(galaxy_seed, tag + "second wormhole")
		holes.append({"id": "w2", "name": "Wormhole 2", "kind": "wormhole", "orbit": only["orbit"],
			"angle": float(only["angle"]) + PI + rng.randf_range(-0.5, 0.5), "radius": only["radius"], "to": ""})
	if not sys.has("sound"):
		var rng := SeededRng.make(galaxy_seed, tag + "name sounds")
		sys["sound"] = SOUNDS[rng.randi_range(0, SOUNDS.size() - 1)]
		for body in planets + sys["extras"]:
			body["sound"] = SOUNDS[rng.randi_range(0, SOUNDS.size() - 1)]
	Trouble.roll(sys, galaxy_seed)  # (its trouble and the two places holding its other parts: trouble.gd)
	SystemTheme.roll(sys, galaxy_seed)  # (its music's tempo, key and seed: theme.gd)
	find_way(sys, galaxy_seed)  # (an older save's system, already put right: its way on found now)


## A system marked uncharted (code's, as it's made through a Resonance wormhole: jump.gd): no names from the
## words model, its star and places labelled by code till the captain names them. nth: its number among them.
static func uncharted(sys: Dictionary, nth: int) -> void:
	sys["uncharted"] = true
	sys["name"] = "%s %d" % [UNCHARTED_NAME, nth]
	var planets: Array = sys.get("planets", [])
	for i in planets.size():
		planets[i]["special"] = false  # (no name of its own from the words model: the captain's to give)
		planets[i]["name"] = "%s %s" % [sys["name"], ROMAN[i]]


## Whether the captain can name this place: the star, a planet or an extra of an uncharted system (never a wormhole).
static func nameable(sys: Dictionary, id: String) -> bool:
	return bool(sys.get("uncharted", false)) and str(place(sys, id).get("kind", "")) in ["star", "planet", "extra"]


## The captain's name for a place in an uncharted system, kept as written (rule 4): trimmed, one line,
## OWN_NAME_LIMIT letters at most. The star's name is the system's, and the planets still numbered after it follow
## it; the system's written words that said the old name say the new one (_carry_names). False (and nothing
## changed) if the place can't be named or the name's empty.
static func name_place(sys: Dictionary, id: String, written: String) -> bool:
	var called := written.replace("\n", " ").strip_edges().left(OWN_NAME_LIMIT).strip_edges()
	if called == "" or not nameable(sys, id):
		return false
	var was := _names(sys)
	if id == "star":
		sys["name"] = called
		sys["named"] = true
		var planets: Array = sys["planets"]
		for i in planets.size():
			if not bool(planets[i].get("named", false)):
				planets[i]["name"] = "%s %s" % [called, ROMAN[i]]
	for body in sys["planets"] + sys.get("extras", []):
		if str(body["id"]) == id:
			body["name"] = called
			body["named"] = true
	_carry_names(sys, was)
	return true


## What the star and each planet and extra are called now, by id (a wormhole's never named).
static func _names(sys: Dictionary) -> Dictionary:
	var out := {"star": str(sys.get("name", ""))}
	for body in sys.get("planets", []) + sys.get("extras", []):
		out[str(body["id"])] = str(body["name"])
	return out


## The captain's new name carried into the system's written words: wherever they say what a place was called
## (was: _names before the naming), they now say what it's called. A place's name is a fact, code's to keep
## (golden rule 3), and the storyteller wrote the name it was given, rightly at the time: this is the game
## keeping a rename, not a correction of the model (rule 8), and nothing's asked of any model.
## Carried: the looks (star, sky, planets, extras), the trouble's words (what's wrong, each place's problem,
## goal and title, an invented kind and fault), the crew's ideas, what the storyteller told of each try (the
## telling, the judge's why, a crew member's word), the offers not picked, and the ship's lines for leaving.
## Left as written: the captain's own tries; the log's entries (records of the time: the log says what was
## named); a resonance picked, in the system's offers and on the ship (the ship's words: rule 4); what the
## painter and the music were made from (a map's surface, the theme's words: nothing's remade); code's own
## lists kept with the words (which layers are done, a giant's band colours, a listed trouble's kind and
## fault); the channel's last messages (said at the time).
## A carried text may run past the limit it was cut to when written: the captain's name is never cut.
static func _carry_names(sys: Dictionary, was: Dictionary) -> void:
	var now := _names(sys)
	var swaps := []
	var any := false
	for id: String in was:
		if str(was[id]) != "":
			swaps.append([str(was[id]), str(now.get(id, was[id]))])  # (the unchanged too: a longer name holds its own letters)
			any = any or swaps[-1][0] != swaps[-1][1]
	if not any:
		return
	swaps.sort_custom(func(a: Array, b: Array) -> bool: return str(a[0]).length() > str(b[0]).length())
	var words: Dictionary = sys.get("words", {})
	for key: String in words:
		if key != "done" and not key.begins_with("surface:") and not key.begins_with("bands:"):  # (not code's own lists)
			_swap_in(words, key, swaps)
	var trouble: Dictionary = sys.get("trouble", {})
	var invented := bool(trouble.get("invented", false))  # (a listed kind and fault are code's phrases, not the storyteller's)
	if invented:
		_swap_in(trouble, "kind", swaps)
	for part: Dictionary in trouble.get("parts", []):
		if invented:
			_swap_in(part, "fault", swaps)
		for idea: Dictionary in part.get("ideas", []):
			_swap_in(idea, "idea", swaps)
		for t: Dictionary in part.get("tries", []):
			_swap_in(t, "told", swaps)
			_swap_in(t, "why", swaps)
			if t.get("word") is Dictionary:
				_swap_in(t["word"], "says", swaps)
	var offers: Array = sys["offers"] if sys.get("offers") is Array else []
	var picked := int(sys.get("resonance", -1))
	for i in offers.size():
		if i != picked and offers[i] is Dictionary:
			for key: String in ["name", "what", "cost", "from"]:
				_swap_in(offers[i], key, swaps)
	_swap_in(sys, "jump_lines", swaps)


## One kept text (or list of texts) with the names swapped, in place; anything else is left alone.
static func _swap_in(holder: Dictionary, key: String, swaps: Array) -> void:
	var kept: Variant = holder.get(key)
	if kept is String:
		holder[key] = swap_names(kept, swaps)
	elif kept is Array:
		for i in (kept as Array).size():
			if kept[i] is String:
				kept[i] = swap_names(kept[i], swaps)


## A text with each old name swapped for its new one (swaps: [[was, now], ...], longest first). Whole names
## only, case as written, in one pass: "Uncharted 1 II" becomes that planet's new name before "Uncharted 1"
## is looked for, "Uncharted 10" is never touched, "Uncharted 1's" is, and a new name is never swapped again.
static func swap_names(text: String, swaps: Array) -> String:
	if not swaps.any(func(pair: Array) -> bool: return pair[0] != pair[1] and text.contains(str(pair[0]))):
		return text
	var out := ""
	var i := 0
	while i < text.length():
		var put := text[i]
		var step := 1
		if i == 0 or not _in_word(text[i - 1]):
			for pair: Array in swaps:
				var was := str(pair[0])
				var end := i + was.length()
				if text.substr(i, was.length()) == was and (end >= text.length() or not _in_word(text[end])):
					put = str(pair[1])
					step = was.length()
					break
		out += put
		i += step
	return out


## Whether a character's a letter or a digit: part of a word or a number, so a name beside it isn't whole.
static func _in_word(c: String) -> bool:
	return c.to_upper() != c.to_lower() or (c >= "0" and c <= "9")


## Whether the captain has named this place (the star: the system).
static func named(sys: Dictionary, id: String) -> bool:
	if id == "star":
		return bool(sys.get("named", false))
	return (sys["planets"] + sys.get("extras", [])).any(func(body: Dictionary) -> bool: return str(body["id"]) == id and bool(body.get("named", false)))


## The way on found when a system's put right (concept: "Wormholes are never locked"): once all its music is back,
## one more wormhole, once only, placed by the system's own dice in the widest gap between those it has, leading to a
## blank like any other. Code's, kept in the system (sys["found"]: its id). The new wormhole, or {} if there's none to find.
static func find_way(sys: Dictionary, galaxy_seed: int) -> Dictionary:
	if sys.has("found") or not Trouble.solved(sys):
		return {}
	var holes: Array = sys["wormholes"]
	var rng := SeededRng.make(galaxy_seed, "system:%d/way on" % int(sys.get("index", 0)))
	var angles: Array = holes.map(func(h: Dictionary) -> float: return fposmod(float(h["angle"]), TAU))
	angles.sort()
	var from := rng.randf() * TAU
	var gap := TAU
	for i in angles.size():  # (the widest gap between its wormholes: the new one in its middle)
		var wide := fposmod(float(angles[(i + 1) % angles.size()]) - float(angles[i]), TAU) if angles.size() > 1 else TAU
		if i == 0 or wide > gap:
			gap = wide
			from = float(angles[i])
	var outer: Array = sys.get("planets", [])
	var orbit := float(holes[0]["orbit"]) if not holes.is_empty() else (float(outer[-1]["orbit"]) if not outer.is_empty() else 60.0) * 1.15 + 30.0
	var number := holes.size() + 1
	var hole := {"id": "w%d" % number, "name": FOUND_NAME, "kind": "wormhole", "orbit": orbit,
		"angle": from + gap * 0.5 + rng.randf_range(-0.15, 0.15) * minf(gap, 1.0), "radius": 6.0, "to": "", "found": true}
	holes.append(hole)
	sys["found"] = hole["id"]
	return hole


## Every system in a galaxy given the later rolls (an older save, read).
static func fill_all(galaxy: Dictionary) -> void:
	for id in galaxy.get("systems", {}):
		fill(galaxy["systems"][id], int(galaxy.get("seed", 0)))


## Everything in a system the ship can fly to, as {id, name, kind, position, radius}: the star, the
## planets, the extras, the wormholes.
static func places(sys: Dictionary) -> Array:
	var out := [{"id": "star", "name": str(sys["name"]), "kind": "star", "position": Vector3.ZERO, "radius": float(sys["star"]["radius"])}]
	for body in sys["planets"] + sys.get("extras", []) + sys["wormholes"]:
		out.append({"id": str(body["id"]), "name": str(body["name"]), "kind": str(body["kind"]), "position": position(body), "radius": float(body["radius"])})
	return out


## The name of the system a wormhole leads to, once it's known (taken, or the way back); "" till then, or for
## anything that isn't a wormhole.
static func leads_to(galaxy: Dictionary, sys: Dictionary, id: String) -> String:
	for hole in sys["wormholes"]:
		if str(hole["id"]) == id and str(hole.get("to", "")) != "":
			return str(galaxy.get("systems", {}).get(str(hole["to"]), {}).get("name", ""))
	return ""


## A place's name as shown: a wormhole's with where it goes once that's known ("Wormhole 1 · to Velora").
static func shown_name(galaxy: Dictionary, sys: Dictionary, p: Dictionary) -> String:
	var to := leads_to(galaxy, sys, str(p["id"]))
	return str(p["name"]) if to == "" else "%s · to %s" % [p["name"], to]


## One place by its id, or {} if the system has none.
static func place(sys: Dictionary, id: String) -> Dictionary:
	for p in places(sys):
		if p["id"] == id:
			return p
	return {}


## Where a body sits in its system (orbits flat, round the star at the centre).
static func position(body: Dictionary) -> Vector3:
	var orbit := float(body.get("orbit", 0.0))
	var angle := float(body.get("angle", 0.0))
	return Vector3(cos(angle) * orbit, 0.0, sin(angle) * orbit)


## The galaxy's band for a system's sky: the galaxy's plane, tipped a little by the system's own tilt.
static func band_for(galaxy: Dictionary, sys: Dictionary) -> Vector3:
	var b: Array = galaxy.get("band", [0.0, 1.0, 0.0])
	var band := Vector3(float(b[0]), float(b[1]), float(b[2])).normalized()
	var tilt := float(sys.get("sky", {}).get("tilt", 0.0))
	var side := band.cross(Vector3.FORWARD if absf(band.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	return band.rotated(side, tilt).normalized()


## What a system's stars are, explained: each class's line, then how the classes go.
static func star_notes(sys: Dictionary) -> String:
	var lines := [str(CLASS_NOTES.get(str(sys["star"]["class"]), ""))]
	var companion: Dictionary = sys.get("companion", {})
	if not companion.is_empty() and str(companion["class"]) != str(sys["star"]["class"]):
		lines.append("Its companion: " + str(CLASS_NOTES.get(str(companion["class"]), "")))
	lines.append(CLASS_ORDER)
	return "\n".join(lines)


## A colour stored as hex ("ffb27a").
static func colour(hex: String) -> Color:
	return Color.html(hex)


## One of [[what, weight], ...], by weight.
static func _pick(rng: RandomNumberGenerator, table: Array) -> Variant:
	var total := 0
	for row in table:
		total += int(row[1])
	var roll := rng.randi_range(1, total)
	for row in table:
		roll -= int(row[1])
		if roll <= 0:
			return row[0]
	return table[0][0]


static func _star(rng: RandomNumberGenerator, classes: Array) -> Dictionary:
	var total := 0
	for c in classes:
		total += int(c["weight"])
	var roll := rng.randi_range(1, total)
	for c in classes:
		roll -= int(c["weight"])
		if roll <= 0:
			return (c as Dictionary).duplicate()
	return (classes[0] as Dictionary).duplicate()
