extends RefCounted
# gdlint: disable=max-line-length
## The yard's block kit (concept: "The yard", first stage): the numbers a ship's blocks are built
## from, code's own (golden rule 3): their ranges, the default (the generic ship, what skipping at
## once launches), reading the player's words into three layouts (the words model reads; code keeps
## the kit's limits and how many layouts there are), and a flat side-on sketch of a layout for the
## painter to start from (drawn in code, so it's there headless too). generic_ship.gd builds the 3D
## blocks from the same numbers.
##
## A layout: {name, length, span, engines, bulk, hull_colour, trim_colour} (colours as "#rrggbb").

## How many layouts the words are read into (code's count, not the AI's: golden rule 1).
const LAYOUTS := 3
## Each number's range and what it means, for the reading and the yard's sliders.
const RANGES := {
	"length": {"min": 2.4, "max": 6.0, "step": 0.1, "words": "Length"},
	"span": {"min": 1.2, "max": 5.0, "step": 0.1, "words": "Wingspan"},
	"engines": {"min": 1, "max": 4, "step": 1, "words": "Engines"},
	"bulk": {"min": 0.6, "max": 1.6, "step": 0.05, "words": "Bulk"},
}
const DEFAULT := {"name": "The yard's own blocks", "length": 3.4, "span": 2.9, "engines": 2, "bulk": 1.0, "hull_colour": "#9ea3ad", "trim_colour": "#525766"}
## The question's title (makers.gd and the fake's answers know it by this).
const TITLE := "blocks"
const SYSTEM_PROMPT := ("You read a player's description of their spaceship into the numbers of a kit of blocks: a hull, swept wings and engines. "
	+ "Give exactly three layouts that all fit the description, each a different reading of it (say, one as described, one leaner, one heavier). "
	+ "Length runs from 2.4 (a small runabout) to 6.0 (a long hauler); wingspan from 1.2 (stubby) to 5.0 (very wide); engines from 1 to 4; "
	+ "bulk from 0.6 (slim) to 1.6 (fat). Colours are the hull's main colour and its trim, as #rrggbb, from what the player says it looks like. "
	+ "Name each layout in a few words.")
const SKETCH_SIZE := 256


## The question for the words model: the system prompt and the player's own words (and looks, if written).
static func question(description: String, looks: String) -> Array:
	var said := "The player's own words: %s" % description.strip_edges()
	if looks.strip_edges() != "":
		said += "\nWhat it looks like: %s" % looks.strip_edges()
	return [{"role": "system", "content": SYSTEM_PROMPT}, {"role": "user", "content": said}]


## The reply's shape: exactly three layouts, each number in its range.
static func schema() -> Dictionary:
	var layout := {"type": "object", "required": ["name", "length", "span", "engines", "bulk", "hull_colour", "trim_colour"], "properties": {
		"name": {"type": "string"},
		"hull_colour": {"type": "string", "pattern": "^#[0-9a-fA-F]{6}$"},
		"trim_colour": {"type": "string", "pattern": "^#[0-9a-fA-F]{6}$"}}}
	for key in RANGES:
		var range_of: Dictionary = RANGES[key]
		layout["properties"][key] = {"type": "integer" if key == "engines" else "number", "minimum": range_of["min"], "maximum": range_of["max"]}
	return {"title": TITLE, "type": "object", "required": ["layouts"], "properties": {
		"layouts": {"type": "array", "minItems": LAYOUTS, "maxItems": LAYOUTS, "items": layout}}}


## The layouts read from a reply's data: always LAYOUTS of them, each kept to the kit (a missing one is
## the default blocks; a number outside its range set to the nearest end, and said in "kept": the kit's
## limits are code's, and the log shows how often the reading strays).
static func layouts_from(data: Variant) -> Array:
	var given: Array = data.get("layouts", []) if data is Dictionary and data.get("layouts", []) is Array else []
	var out := []
	for i in LAYOUTS:
		out.append(kept(given[i]) if i < given.size() and given[i] is Dictionary else DEFAULT.duplicate())
	return out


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


## The layout in a line ("4.2 long, 3.1 wide, 2 engines, bulk 1.0"), for hovers and the log.
static func in_words(layout: Dictionary) -> String:
	var engines := int(layout.get("engines", 2))
	return "%.1f long, %.1f wide, %d engine%s, bulk %.2f" % [float(layout["length"]), float(layout["span"]), engines, "" if engines == 1 else "s", float(layout["bulk"])]


## The layout drawn flat and side on (nose to the left), in its colours on a plain dark ground: what the
## painter starts from. In proportion: a longer, fatter or wider-winged layout looks it.
static func sketch(layout: Dictionary) -> Image:
	var hull := colour(layout, "hull_colour")
	var trim := colour(layout, "trim_colour")
	var length := float(layout["length"]) / float(RANGES["length"]["max"]) * SKETCH_SIZE * 0.85
	var depth := 0.12 * SKETCH_SIZE * float(layout["bulk"])
	var span := float(layout["span"]) / float(RANGES["span"]["max"]) * SKETCH_SIZE * 0.32
	var engines := int(layout["engines"])
	var centre := Vector2(SKETCH_SIZE * 0.5, SKETCH_SIZE * 0.5)
	var image := Image.create(SKETCH_SIZE, SKETCH_SIZE, false, Image.FORMAT_RGB8)
	image.fill(Color(0.05, 0.06, 0.1))
	for y in SKETCH_SIZE:
		for x in SKETCH_SIZE:
			var p := Vector2(x, y)
			var along := (p.x - (centre.x - length * 0.5)) / length  # 0 at the nose, 1 at the tail
			if along < 0.0 or along > 1.0:
				continue
			var wing_at := along - 0.45
			if wing_at > 0.0 and wing_at < 0.4 and p.y > centre.y and p.y < centre.y + span * (1.0 - wing_at / 0.4):
				image.set_pixel(x, y, trim)
			var half := depth * 0.5 * minf(1.0, along * 4.0)  # (the nose tapers)
			if absf(p.y - centre.y) < half:
				image.set_pixel(x, y, hull.darkened(0.2 * (p.y - centre.y) / maxf(half, 1.0)))
			if along > 0.92 and absf(p.y - centre.y) < depth * 0.2 * engines:
				image.set_pixel(x, y, trim.lightened(0.2))
	return image
