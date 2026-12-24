extends RefCounted
# gdlint: disable=max-line-length
## The default ship's numbers (generic_ship.gd builds it from them): what launching at once flies,
## and what the yard shows until a ship's made from the player's words. Once the yard's first stage
## (a kit of blocks the words were read into, 24 Dec 2026); taken out the same day, as it pulled every
## ship towards a space plane (concept: "The yard"). Journeys saved with blocks still fly them.
##
## A layout: {name, length, span, engines, bulk, hull_colour, trim_colour} (colours as "#rrggbb").

## Each number's range: a layout saved with numbers outside it is kept to it.
const RANGES := {
	"length": {"min": 2.4, "max": 6.0},
	"span": {"min": 1.2, "max": 5.0},
	"engines": {"min": 1, "max": 4},
	"bulk": {"min": 0.6, "max": 1.6},
}
const DEFAULT := {"name": "The yard's own ship", "length": 3.4, "span": 2.9, "engines": 2, "bulk": 1.0, "hull_colour": "#9ea3ad", "trim_colour": "#525766"}


## A layout kept to the kit: every number in range, engines whole, colours readable ("kept": what had to change).
static func kept(layout: Dictionary) -> Dictionary:
	var out := DEFAULT.duplicate()
	var changed := []
	out["name"] = str(layout.get("name", "")).strip_edges().left(40)
	if out["name"] == "":
		out["name"] = DEFAULT["name"]
	for key in RANGES:
		var range_of: Dictionary = RANGES[key]
		var said := float(layout.get(key, DEFAULT[key]))
		var held := clampf(said, float(range_of["min"]), float(range_of["max"]))
		if key == "engines":
			held = roundf(held)
		if not is_equal_approx(held, said):
			changed.append(key)
		if key == "engines":
			out[key] = int(held)
		else:
			out[key] = held
	for key in ["hull_colour", "trim_colour"]:
		var said_colour := str(layout.get(key, ""))
		if Color.html_is_valid(said_colour):
			out[key] = "#" + Color.html(said_colour).to_html(false)
		else:
			changed.append(key)
	if not changed.is_empty():
		out["kept"] = changed
	return out


static func colour(layout: Dictionary, key: String) -> Color:
	var said := str(layout.get(key, DEFAULT[key]))
	return Color.html(said) if Color.html_is_valid(said) else Color.html(str(DEFAULT[key]))
