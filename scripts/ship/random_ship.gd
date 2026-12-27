extends RefCounted
# gdlint: disable=max-line-length
## A random ship to start from in the yard (Russell, 25 Dec 2026; what every new game opens on, 26 Dec),
## filling every field, all the player's to change, and theirs once kept
## (golden rule 4). Code rolls what it's made of (rule 3: the AI never invents a ship from nothing): a shape, what
## it's built of in two colours, a temperament, an oddity, who's aboard, what's seen on its way, the way it moves, that sight's colour, and the letter its name begins
## with (small models give the same few names: llm-tuning.md). The words model makes one ship of them, in one ask (rule 1: one ship a
## press). None of the shapes is one of the tests' six ships' own (a whale, a cube, a sphere, a needle, a ring).
##
##   var rolled := RandomShip.ingredients(roll_seed)
##   var q := RandomShip.question(rolled)                  # {messages, schema}
##   var ship := RandomShip.read(reply["data"])            # laid out as the yard's fill takes it; {} if it's no ship

const SeededRng = preload("res://scripts/util/seeded_rng.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const TravelTake = preload("res://scripts/ship/travel_take.gd")

const TITLE := "random ship"
## The whole shape: one plain thing a painter can draw and a shaper can shape.
const SHAPES := ["a great brass bell", "a corkscrew", "a paper lantern", "a seed pod", "a cathedral with a tall spire", "a jellyfish",
	"a tuning fork", "a spinning top", "a diamond-shaped kite", "an anvil", "a cluster of bubbles", "a teapot",
	"a tall-masted sailing ship", "a moth with wide wings", "an old iron key", "an hourglass", "a snail shell", "an arrowhead",
	"a harp", "a pine cone", "two discs joined by a thin neck", "a mushroom", "a crab", "a tower of stacked drums"]
## What it's built of, in two colours (the ready-written ships' own pairs left out).
const MATERIALS := ["polished brass and midnight blue enamel", "white bone and red lacquer", "green bottle glass and rust-brown iron",
	"pale driftwood and tarnished silver", "black iron and glowing amber glass", "sky-blue ceramic and white porcelain",
	"mossy stone and bright copper", "pink coral and pearl white", "dark walnut wood and brass", "yellow canvas and black rope",
	"frosted glass and pale gold", "turquoise tiles and terracotta", "matte charcoal and electric blue lights",
	"ivory and jade green", "burnt orange steel and cream", "silver foil and deep violet"]
const TEMPERAMENTS := ["proud and easily offended", "sleepy and slow to answer", "anxious, always apologising", "boastful but brave",
	"dry and sarcastic", "motherly and fussy", "dreamy and distracted", "stern, with a hidden soft side", "giddy and talkative",
	"solemn and ceremonious", "nosy and full of gossip", "blunt and practical", "wistful, always remembering", "playful, fond of riddles",
	"courteous and old-fashioned", "stubborn and loyal"]
## The one odd thing about it, which its keynote grows from.
const ODDITIES := ["bells hung all along its hull", "a garden growing wild inside it", "a clock at its heart that runs backwards",
	"a lamp at its prow that never goes out", "strings stretched taut between its masts", "one enormous round window like an eye",
	"roots growing through its decks", "a choir loft with no choir", "a music box where its engine should be",
	"a tall chimney that puffs coloured smoke", "hundreds of tiny mirrors on its skin", "a weathervane that points at trouble",
	"organ pipes along its back", "a nest of singing birds in its rigging", "a drum that beats when danger is near",
	"wind chimes trailing behind it"]
## Who's aboard: the sheet's Crew line grows from this (the 9B alone gave "three musicians" or "three gardeners"
## to seven ships in ten: llm-tuning.md, 26 Dec).
const CREWS := ["retired opera singers", "a family of clockmakers", "runaway apprentices", "old lighthouse keepers", "a travelling circus act",
	"three generations of one family", "monks who have taken a vow of quiet", "former pirates gone honest", "beekeepers", "schoolteachers on a long holiday",
	"a grandmother and her two grandchildren", "shipwreck survivors who stayed together", "bakers who rise before the stars", "map-makers who never agree",
	"twins and their patient friend", "night-shift dock workers", "storytellers who each tell it differently", "a doctor, a poet and a mechanic",
	"cousins who inherited the ship", "mountain shepherds new to space"]
## What's seen as it flies from place to place: How it travels grows from this. Every one is something the
## Movement stage can show (travel_take.gd's trails, what's round a ship, how it sets off and arrives): left to
## itself the 9B began ten phrases in ten "It leaves" and named things no list has (llm-tuning.md, 26 Dec).
const TRAVELS := ["one thin bright line of light drawn out behind it", "slow glowing motes left hanging behind it", "round bubbles rising behind it",
	"a soft cloud of smoke trailing behind it", "a soft cloud of steam trailing behind it", "a drift of mist trailing behind it",
	"petals shed behind it, drifting down", "leaves shed behind it, drifting down", "snow drifting down behind it", "feathers drifting down behind it",
	"quick hot sparks thrown out behind it", "a soft glow all round it", "a thin clear bubble round it", "a hoop of light turning round it",
	"a flash of light as it sets off and as it arrives", "a ring spreading out from it, as on water, as it sets off and as it arrives",
	"a burst of specks thrown out all round as it sets off and as it arrives"]
## The way it moves from place to place: How it travels begins with this (given "how it moves" to word for
## itself, the 9B began seven phrases in ten "It glides": llm-tuning.md, 27 Dec, the second round).
const MOVES := ["glides", "darts", "lumbers", "drifts", "sails", "rolls", "swims", "tumbles", "skips", "ploughs", "creeps", "soars",
	"wanders", "spins", "bobs", "races", "sways", "hops", "strides", "floats"]
## The colour of what's seen on its way is code's roll too, from the colours the Movement stage can show
## (TravelTake.COLOURS): chosen by the 9B from the list, six in ten were red, the list's first.
const LETTERS := "ABCDEFGHJKLMNOPRSTVW"
const SYSTEM := "You write spaceships for a gentle game about exploring a galaxy and putting its lost music right. Plain, concrete words a child could picture; no jargon, no numbers, nothing grim."
## What's asked for, each part's limit said (the fields' own limits are kept by code: read).
const ASK := """Make one ship out of these eight things, rolled by dice. Use all eight, and add nothing that goes against them:
%s

Write:
- name: its name, two or three words, like a real ship's; one of its words begins with the letter %s.
- description: two or three sentences, under 400 letters, beginning with its name and a colon. Only what a painter would see from outside: first its whole shape, then its two colours, then one or two details. No people, no feelings, no history.
- personality: a few words on how it talks to its captain.
- wormhole_effect: one short phrase on what it looks like when it opens a wormhole, fitting its shape.
- hum: one short phrase on the sound of its engines.
- travel: one short phrase on how it flies from place to place, beginning with its "How it moves" roll, then its "On its way" roll in its "The colour of that" roll. Nothing else is seen.
- crew: one short phrase on who's aboard, grown from the "Aboard" roll and what they're like on this ship, under 80 letters. No names.
- keynote: the one thing it can do that no other ship can, grown from its oddity, under 80 letters.
- keynote_cost: what that costs it or where it lets its captain down, under 60 letters, written to follow the word "but"."""
const PARTS := ["name", "description", "personality", "wormhole_effect", "hum", "travel", "crew", "keynote", "keynote_cost"]


## What code rolls for one ship: {shape, material, temperament, oddity, letter, crew, travel, moves, colour}. The same seed, the same rolls.
static func ingredients(roll_seed: int) -> Dictionary:
	var rng := SeededRng.make(roll_seed, "random ship")
	return {
		"shape": SHAPES[rng.randi_range(0, SHAPES.size() - 1)],
		"material": MATERIALS[rng.randi_range(0, MATERIALS.size() - 1)],
		"temperament": TEMPERAMENTS[rng.randi_range(0, TEMPERAMENTS.size() - 1)],
		"oddity": ODDITIES[rng.randi_range(0, ODDITIES.size() - 1)],
		"letter": LETTERS[rng.randi_range(0, LETTERS.length() - 1)],
		"crew": CREWS[rng.randi_range(0, CREWS.size() - 1)],  # (rolled after the first five, so a seed's other rolls are as they were)
		"travel": TRAVELS[rng.randi_range(0, TRAVELS.size() - 1)],  # (and this after the crew, for the same reason)
		"moves": MOVES[rng.randi_range(0, MOVES.size() - 1)],  # (and these two after that)
		"colour": TravelTake.COLOURS.keys()[rng.randi_range(0, TravelTake.COLOURS.size() - 1)],
	}


## The rolls in a line, for the player ("a teapot, of ivory and jade green, dreamy and distracted, with ...").
static func said(rolled: Dictionary) -> String:
	return "%s, of %s, %s, with %s" % [rolled["shape"], rolled["material"], rolled["temperament"], rolled["oddity"]]


## The question for the words model: code's rolls, and what to write of them.
static func question(rolled: Dictionary) -> Dictionary:
	var dice := "- Shaped like: %s\n- Made of: %s\n- Temperament: %s\n- Oddity: %s\n- Aboard: %s\n- How it moves: %s\n- On its way: %s\n- The colour of that: %s" % [
		rolled["shape"], rolled["material"], rolled["temperament"], rolled["oddity"], rolled["crew"], rolled["moves"], rolled["travel"], rolled["colour"]]
	var properties := {}
	for part: String in PARTS:
		properties[part] = {"type": "string"}
	var schema := {"title": TITLE, "type": "object", "required": PARTS, "properties": properties}
	return {"messages": [{"role": "system", "content": SYSTEM}, {"role": "user", "content": ASK % [dice, rolled["letter"]]}], "schema": schema}


## The answer as a ship to start from (name, description, the sheet's fields, keynote: [what, cost]), each part tidied and kept inside its
## field's limit; {} if it has no name or no description (no ship at all).
static func read(answer: Variant) -> Dictionary:
	if not (answer is Dictionary):
		return {}
	var got: Dictionary = answer
	var ship := {
		"name": _tidy(got.get("name", ""), ShipSheet.LIMITS["name"]),
		"description": _tidy(got.get("description", ""), ShipSheet.LIMITS["description"]),
		"keynote": [_tidy(got.get("keynote", ""), ShipSheet.LIMITS["keynote"]).trim_suffix("."), _cost(_tidy(got.get("keynote_cost", ""), ShipSheet.LIMITS["keynote"]))],
	}
	for field in ShipSheet.FIELDS:
		ship[field[0]] = _tidy(got.get(field[0], ""), ShipSheet.LIMITS["field"]).trim_suffix(".")
	return ship if ship["name"] != "" and ship["description"] != "" else {}


## The fake words model's ship (fake_readings.gd): plain, straight from the rolls in the question.
static func plain(asked: String) -> Dictionary:
	var rolled := {}
	for line in asked.split("\n"):
		var key := line.get_slice(": ", 0).trim_prefix("- ")
		if line.begins_with("- ") and line.contains(": ") and not rolled.has(key):
			rolled[key] = line.get_slice(": ", 1).strip_edges()
	var shape := str(rolled.get("Shaped like", "a ship"))
	var called := "The %s" % shape.trim_prefix("a ").trim_prefix("an ").get_slice(" with ", 0).capitalize()
	return {
		"name": called.left(ShipSheet.LIMITS["name"]),
		"description": "%s: a ship shaped like %s, built of %s, with %s." % [called, shape, rolled.get("Made of", "steel"), rolled.get("Oddity", "nothing odd")],
		"personality": str(rolled.get("Temperament", "quiet")).capitalize(),
		"wormhole_effect": "Opens a plain round door in space",
		"hum": "A steady, even hum",
		"travel": "%s, with %s, in %s" % [str(rolled.get("How it moves", "flies")).capitalize(), rolled.get("On its way", "a plain line of light behind it"), rolled.get("The colour of that", "white")],
		"crew": str(rolled.get("Aboard", "three steady hands")).capitalize(),
		"keynote": "Makes use of %s" % rolled.get("Oddity", "its oddity"),
		"keynote_cost": "it can't be hurried",
	}


## A part's words on one line, without quote marks round them, cut at a word's end inside the limit.
static func _tidy(words: Variant, limit: int) -> String:
	var out := " ".join(str(words).split("\n", false)).strip_edges()
	while out.contains("  "):
		out = out.replace("  ", " ")
	if out.length() >= 2 and out.begins_with("\"") and out.ends_with("\""):
		out = out.substr(1, out.length() - 2).strip_edges()
	if out.length() <= limit:
		return out
	var cut := out.left(limit)
	var stop := cut.rfind(". ")
	if stop > limit / 2.0:
		return cut.left(stop + 1)  # (whole sentences, if that keeps most of it)
	var gap := cut.rfind(" ")
	return (cut.left(gap) if gap > 0 else cut).rstrip(",;:")


## The cost as it reads after "but": no "but" of its own, no capital, no full stop.
static func _cost(words: String) -> String:
	var out := words.trim_suffix(".")
	if out.to_lower().begins_with("but "):
		out = out.substr(4).strip_edges()
	return out.left(1).to_lower() + out.substr(1) if out.length() > 1 and out.substr(1, 1) == out.substr(1, 1).to_lower() else out
