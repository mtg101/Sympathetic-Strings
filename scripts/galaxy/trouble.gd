extends RefCounted
## A system's trouble (concept: "Putting a system right"; Russell, 25 Dec 2026): the ship arrives hearing one
## part of the theme; the trouble sends it to two places, each holding another part, and each put right brings
## its part back; with all three, the system's put right (a new wormhole found, a resonance picked). Code
## rolls what's gone wrong, which part's heard from arriving and which two places hold the others, and keeps every fact
## (golden rule 3): each part's state (lost, back, or back but sour), how many tries at it, and what each try
## cost. The 9B words the trouble (system_words.gd's "trouble" layer), judges each try and tells it
## (situation.gd); it never decides a part's back, nor what a cost hits.

const SeededRng = preload("res://scripts/util/seeded_rng.gd")

## What's gone wrong in a system: [what, weight]. Code picks; the 9B makes sense of it here.
const KINDS := [
	["a signal drowning out the music", 3], ["a machine that swallows sound", 3], ["a creature in distress", 3],
	["a broken relay that once carried the music", 3], ["a quarrel between the people here", 2],
	["a sickness in the star", 2], ["something hiding that doesn't want to be found", 2],
	["a trap left by someone long gone", 2], ["a storm of debris", 2], ["the leftovers of an old war", 2],
	["a ship in trouble", 2], ["a lie someone here is telling", 1],
]
## What's at fault at a place holding a part: the thing there to be dealt with, so each place has a goal and
## isn't only a mood (Russell, 25 Dec 2026: "this just sounds like what's going on in the system"). [what, weight].
const FAULTS := [
	["a machine jammed and running wild", 3], ["a creature trapped and crying out", 3], ["a stranded crew who need getting out", 3],
	["a keeper who refuses to help", 2], ["a broken transmitter repeating one wrong note", 3], ["a wreck lodged where it shouldn't be", 2],
	["something stolen that must be brought back", 2], ["two sides who won't talk to each other", 2], ["a lock nobody remembers the key to", 2],
	["a swarm of something small, feeding on the sound", 2], ["a sleeper that must be woken, gently", 2], ["a fire, a leak or a failing reactor", 2],
	["a frightened mind in an old machine", 2], ["a blockage choking something that should flow", 2],
]
## The words code rolls for the 9B to invent a trouble from (Russell, 25 Dec 2026: troubles made up, not picked
## from the lists above; rule 3: never from nothing). Two a system, by its own dice.
const SPARKS := ["rust", "a debt", "tide", "a lullaby", "salt", "a wedding", "frost", "a map", "hunger", "a bell", "moss", "an oath",
	"glass", "a harvest", "smoke", "a twin", "silt", "a festival", "wire", "a grave", "pollen", "a ledger", "ash", "a lighthouse",
	"sleep", "a bridge", "static", "an heirloom", "drought", "a parade", "mirrors", "a toll", "roots", "a choir", "ice", "a quarantine",
	"seeds", "an echo", "ink", "a clock"]
## How long an invented kind or fault can be (a phrase, as the lists' are).
const INVENTED_LIMIT := 120
## The theme's three parts, low to high (the music model makes them in this order).
const PARTS := ["low", "middle", "high"]
const PART_NAMES := {"low": "the low part (the bass line)", "middle": "the middle part (the melody)", "high": "the high part (the shimmer)"}
## How many tries must help before a place is put right and its part comes back (Russell, 25 Dec 2026: one line
## and you'd won; it should take a few back and forths).
const STEPS := 3
## Tries at one place before its part comes back anyway, sour (never stuck).
const MOST_TRIES := 6
## The odds of each outcome by how well the try fits: [works, works at a cost] (the rest goes wrong).
const ODDS := {"good": [0.6, 0.3], "fair": [0.35, 0.4], "poor": [0.15, 0.35]}
## What a cost hits, rolled by code from these: [what, weight]. How long it lasts is code's too.
const COSTS := [
	["the hull, scored and dented", 3], ["power, drained low", 3], ["a crew member, shaken", 2], ["the engines, running rough", 2],
	["a passenger taken aboard, needing care", 1], ["the ship's sensors, half blind", 2], ["a strange new noise in the hull", 2],
]
const LASTS := [["for the rest of this system", 3], ["until the next port", 2]]


## Rolls a system's trouble, if it has none: its kind, which part's heard from arriving (at "", back), and which
## two places hold the other two (planets and extras first, the star if there are too few), lost.
static func roll(sys: Dictionary, galaxy_seed: int) -> void:
	if sys.has("trouble"):
		_faults(sys, galaxy_seed)
		if not sys["trouble"].has("sparks"):
			sys["trouble"]["sparks"] = sparks(sys, galaxy_seed)
		return
	var rng := SeededRng.make(galaxy_seed, "system:%d/trouble" % int(sys.get("index", 0)))
	var spots: Array = (sys.get("planets", []) + sys.get("extras", [])).map(func(b: Dictionary) -> String: return str(b["id"]))
	for i in range(spots.size() - 1, 0, -1):  # (shuffled by the system's own dice)
		var j := rng.randi_range(0, i)
		var held: String = spots[i]
		spots[i] = spots[j]
		spots[j] = held
	while spots.size() < PARTS.size() - 1:
		spots.append("star")
	var heard := rng.randi_range(0, PARTS.size() - 1)
	var parts := []
	for i in PARTS.size():
		if i == heard:
			parts.append({"part": PARTS[i], "at": "", "state": "back", "tries": []})
		else:
			parts.append({"part": PARTS[i], "at": spots.pop_front(), "state": "lost", "tries": []})
	sys["trouble"] = {"kind": _pick(rng, KINDS), "parts": parts, "sparks": sparks(sys, galaxy_seed)}
	_faults(sys, galaxy_seed)


## What's at fault at each place holding a part, rolled if it has none (its own dice, so an older trouble's
## other rolls stay as they were).
static func _faults(sys: Dictionary, galaxy_seed: int) -> void:
	var rng := SeededRng.make(galaxy_seed, "system:%d/trouble faults" % int(sys.get("index", 0)))
	for part in sys["trouble"]["parts"]:
		var fault := _pick(rng, FAULTS)  # (rolled for each, kept only where it's wanted: the same dice either way)
		if str(part["at"]) != "" and not part.has("fault"):
			part["fault"] = fault


## The two words rolled for a system's invented trouble: its own dice, the same every time.
static func sparks(sys: Dictionary, galaxy_seed: int) -> Array:
	var rng := SeededRng.make(galaxy_seed, "system:%d/trouble sparks" % int(sys.get("index", 0)))
	var first := rng.randi_range(0, SPARKS.size() - 1)
	var second := (first + rng.randi_range(1, SPARKS.size() - 1)) % SPARKS.size()  # (never the same word twice)
	return [SPARKS[first], SPARKS[second]]


## Whether the system's trouble is still to be invented: asked once a system (rule 1), before anything's been
## tried there. Invented or not, the answer's kept (trouble["invented"]), so it's never asked again.
static func to_invent(sys: Dictionary) -> bool:
	var trouble: Dictionary = sys.get("trouble", {})
	if trouble.is_empty() or trouble.has("invented"):
		return false
	return (trouble["parts"] as Array).all(func(p: Dictionary) -> bool: return (p["tries"] as Array).is_empty())


## The 9B's invented trouble put in the lists' place: what's gone wrong, and what's at fault at each place holding
## a part ({kind, faults: [{id, fault}]}). Only its form is checked (a phrase for the kind and for every place);
## an answer without one leaves the lists' rolls standing. Code still keeps every fact. True if it's used.
static func invent(sys: Dictionary, answer: Variant) -> bool:
	var trouble: Dictionary = sys["trouble"]
	var untried: bool = (trouble["parts"] as Array).all(func(p: Dictionary) -> bool: return (p["tries"] as Array).is_empty())
	trouble["invented"] = false
	if not (answer is Dictionary) or not untried:  # (never swapped under a trouble already being dealt with)
		return false
	var kind := _phrase((answer as Dictionary).get("kind", ""))
	var faults := {}
	for each: Variant in (answer as Dictionary).get("faults", []) if (answer as Dictionary).get("faults", []) is Array else []:
		if each is Dictionary:
			faults[str((each as Dictionary).get("id", ""))] = _phrase((each as Dictionary).get("fault", ""))
	var held: Array = trouble["parts"].filter(func(p: Dictionary) -> bool: return str(p["at"]) != "")
	if kind == "" or held.any(func(p: Dictionary) -> bool: return str(faults.get(str(p["at"]), "")) == ""):
		return false
	trouble["kind"] = kind
	for part: Dictionary in held:
		part["fault"] = faults[str(part["at"])]
	trouble["invented"] = true
	return true


## No answer to invent from (no storyteller, or it failed): the lists' rolls stand, and it isn't asked again.
static func leave_listed(sys: Dictionary) -> void:
	if sys.has("trouble"):
		sys["trouble"]["invented"] = false


static func _phrase(said: Variant) -> String:
	var words := str(said).replace("\n", " ").strip_edges().trim_suffix(".")
	return words if words.length() <= INVENTED_LIMIT else ""


## The part held at a place ({} if none there).
static func part_at(sys: Dictionary, place_id: String) -> Dictionary:
	for part in sys.get("trouble", {}).get("parts", []):
		if place_id != "" and str(part["at"]) == place_id:
			return part
	return {}


## Whether a place still holds a lost part, to be dealt with.
static func open_at(sys: Dictionary, place_id: String) -> bool:
	return str(part_at(sys, place_id).get("state", "")) == "lost"


## The places the trouble sends the ship to, in order (each holding a lost part, or one won back).
static func places(sys: Dictionary) -> Array:
	var held: Array = sys.get("trouble", {}).get("parts", []).filter(func(p: Dictionary) -> bool: return str(p["at"]) != "")
	return held.map(func(p: Dictionary) -> String: return str(p["at"]))


## How many of the system's parts are back (sour ones too, and the one heard from arriving).
static func back(sys: Dictionary) -> int:
	return sys.get("trouble", {}).get("parts", []).filter(func(p: Dictionary) -> bool: return str(p["state"]) != "lost").size()


## Whether all three parts are back: the system put right (its new wormhole found, a resonance picked).
static func solved(sys: Dictionary) -> bool:
	return sys.has("trouble") and back(sys) == PARTS.size()


## Code's roll for one try, by how well it fits: "works", "works at a cost" or "goes wrong". Seeded by the
## system, the part and which try it is, so the same game rolls the same.
static func outcome(galaxy_seed: int, sys: Dictionary, part: Dictionary, fit: String) -> String:
	var rng := SeededRng.make(galaxy_seed, "system:%d/trouble/%s/try %d" % [int(sys.get("index", 0)), part["part"], part["tries"].size()])
	var odds: Array = ODDS.get(fit, ODDS["fair"])
	var x := rng.randf()
	return "works" if x < float(odds[0]) else ("works at a cost" if x < float(odds[0]) + float(odds[1]) else "goes wrong")


## A cost, rolled by code for a try that works at a cost or goes wrong: {what, lasts}.
static func cost(galaxy_seed: int, sys: Dictionary, part: Dictionary) -> Dictionary:
	var rng := SeededRng.make(galaxy_seed, "system:%d/trouble/%s/cost %d" % [int(sys.get("index", 0)), part["part"], part["tries"].size()])
	return {"what": _pick(rng, COSTS), "lasts": _pick(rng, LASTS)}


## How many tries at a part have helped so far (worked, at a cost or not).
static func steps(part: Dictionary) -> int:
	return part.get("tries", []).filter(func(t: Dictionary) -> bool: return str(t["outcome"]) != "goes wrong").size()


## One try kept: what was tried, how it fitted, what code rolled, what it cost, how it was told. The part comes
## back once STEPS tries have helped, or sour after MOST_TRIES. Returns the part's state after.
static func keep(part: Dictionary, attempt: String, fit: String, rolled: String, paid: Dictionary, told: String, why := "") -> String:
	part["tries"].append({"attempt": attempt, "fit": fit, "why": why, "outcome": rolled, "cost": paid, "told": told})
	if steps(part) >= STEPS:
		part["state"] = "back"
	elif part["tries"].size() >= MOST_TRIES:
		part["state"] = "sour"
	return str(part["state"])


## What the ship's carrying from its tries here, a line each ("the hull, scored and dented, for the rest of this system").
static func costs(sys: Dictionary) -> Array:
	var out := []
	for part in sys.get("trouble", {}).get("parts", []):
		for t in part["tries"]:
			if not (t["cost"] as Dictionary).is_empty():
				out.append("%s, %s" % [t["cost"]["what"], t["cost"]["lasts"]])
	return out


static func _pick(rng: RandomNumberGenerator, table: Array) -> String:
	var total := 0
	for row in table:
		total += int(row[1])
	var at := rng.randi_range(1, total)
	for row in table:
		at -= int(row[1])
		if at <= 0:
			return str(row[0])
	return str(table[0][0])
