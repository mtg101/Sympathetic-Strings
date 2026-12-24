extends RefCounted
## The galaxy, made as it's discovered (concept: "The galaxy is made as it's discovered"). Code rolls
## the dice (golden rule 3): each system's star, how many planets (a fixed budget: golden rule 1),
## their sizes and orbits, an asteroid belt, the wormholes out, and how the sky looks. The AI's
## layers will put names, looks and music on these; until then a system's planets are plain grey
## spheres with stand-in names ("Home II"), and only the home system exists.
##
## Every roll comes from the game's seed and a name saying what it's for (seeded_rng.gd), so the
## same game always makes the same galaxy. Held as plain dictionaries, so a game saves as JSON
## (numbers come back from JSON as floats: read them through the helpers here).

const SeededRng = preload("res://scripts/util/seeded_rng.gd")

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
const WORMHOLES := Vector2i(1, 3)  # how many wormholes lead out
const BINARY_CHANCE := 0.2
const BELT_CHANCE := 0.45
const ROMAN := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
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
	var count := hole_rng.randi_range(WORMHOLES.x, WORMHOLES.y)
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
	return {
		"id": "s%d" % index,
		"index": index,
		"name": system_name,
		"at": [at.x, at.y],
		"star": star,
		"companion": companion,
		"planets": planets,
		"belt": belt,
		"wormholes": wormholes,
		"sky": {"stars": sky_rng.randf_range(0.35, 0.9), "seed": sky_rng.randf() * 1000.0, "tilt": sky_rng.randf_range(-0.12, 0.12)},
	}


## Everything in a system the ship can fly to, as {id, name, kind, position, radius}: the star, the
## planets, the wormholes.
static func places(sys: Dictionary) -> Array:
	var out := [{"id": "star", "name": str(sys["name"]), "kind": "star", "position": Vector3.ZERO, "radius": float(sys["star"]["radius"])}]
	for body in sys["planets"] + sys["wormholes"]:
		out.append({"id": str(body["id"]), "name": str(body["name"]), "kind": str(body["kind"]), "position": position(body), "radius": float(body["radius"])})
	return out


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
