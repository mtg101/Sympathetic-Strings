extends RefCounted
# gdlint: disable=max-line-length
## A made ship's looks (concept: "The yard", its look; Russell, 24 Dec: a look can make a spaceship shiny,
## or an organic one grimy): a finish, a wear and a glow, each drawn by code from the model's own colours
## (shaders/made_look.gdshader; golden rule 3: the AI paints and shapes, code dresses). Kept in the save as
## one string. Now the Look stage's sliders (DIALS, with what the wear is and the glow's colour:
## "sliders:0.8:1:0.5:0.5:0.5:0.4:0,rust,ffaa33"); before them a finish, a wear and a glow by name
## ("finish,wear" with ",<glow>" on the end), which older ships keep and wear exactly as they did; an older
## save's three looks read as their nearest (as painted, weathered, clean), and its one glow (",glow") as
## glowing from within.

const SHADER := preload("res://shaders/made_look.gdshader")

## The finishes, in the order shown: their words, their hint and what the shader's told.
const FINISHES := {
	"painted": {"words": "As painted", "hint": "The colours as they came, a soft sheen.", "metal": 0.05, "rough": 0.7},
	"gloss": {"words": "Gloss", "hint": "Fresh paint under a clear coat: bright, wet-looking highlights.", "metal": 0.0, "rough": 0.18, "coat": 1.0},
	"chrome": {"words": "Chrome", "hint": "Polished metal, mirror-bright, its colours a tint in the shine.", "metal": 1.0, "rough": 0.14, "silver": 0.65},
	"brushed": {"words": "Brushed metal", "hint": "Metal with a soft, satin shine.", "metal": 0.85, "rough": 0.42, "silver": 0.35},
	"matte": {"words": "Matte", "hint": "No shine at all: chalky, like stone, bone or hide.", "metal": 0.0, "rough": 1.0},
}
## The wears: how much, of what, and its colour (where each gathers is the shader's: grime underneath,
## rust in runs, soot towards the back, moss on top).
const WEARS := {
	"clean": {"words": "Clean", "hint": "Just off the slip.", "wear": 0.0},
	"worn": {"words": "Worn", "hint": "Years of use: scratched, dulled, grime gathering underneath.", "wear": 0.5},
	"grimy": {"words": "Grimy", "hint": "Caked in grime, as if it's never been cleaned.", "wear": 0.9, "grime": Color(0.16, 0.14, 0.1)},
	"rusted": {"words": "Rusted", "hint": "Rust in runs and blotches, breaking through the paint.", "wear": 0.75, "kind": 1, "grime": Color(0.5, 0.22, 0.08)},
	"scorched": {"words": "Scorched", "hint": "Soot from its own engines, heaviest towards the back.", "wear": 0.8, "kind": 2, "grime": Color(0.05, 0.045, 0.04)},
	"overgrown": {"words": "Overgrown", "hint": "Moss and growth across its top, like something long left alone.", "wear": 0.75, "kind": 3, "grime": Color(0.2, 0.32, 0.1)},
}
## The glows, the shader's kind for each.
const GLOWS := {
	"none": {"words": "None", "hint": "No glow of its own.", "kind": 0},
	"within": {"words": "From within", "hint": "Its brightest, most strongly coloured parts lit from inside: lights, engines, a glowing mouth.", "kind": 1},
	"pulsing": {"words": "Pulsing", "hint": "Its bright parts glowing and fading, slowly, like breathing.", "kind": 2},
	"aura": {"words": "Aura", "hint": "A glow round its edges in its own strongest colour, like a shield.", "kind": 3},
	"seams": {"words": "Seams", "hint": "Glowing lines across its hull, a pulse running along them nose to tail.", "kind": 4},
	"shimmer": {"words": "Shimmer", "hint": "A slow rainbow sheen sliding over the hull, like oil on water.", "kind": 5},
	"embers": {"words": "Embers", "hint": "Hot cracks glowing orange through a charred hull.", "kind": 6},
}
const LOOK_SYSTEM := "You set how a spaceship is finished, in a space game, from its captain's words about it: dials from 0 to 10, and a few picks from lists. The ship is already painted in its own colours. Go by what the words say or plainly suggest, and where they say nothing choose the plain end."
## The Look stage's sliders (Russell, 26 Dec 2026: sliders, each one thing the eye can follow, in place of the
## rows of ready-made effects, none of which looked good on a made ship): each 0 to 1, kept in the look's string
## in this order after "sliders". plain: where it stands as painted; ask: what the words model is told of it
## ("": not asked, and left as painted for the player: the ship's colours are the painter's already, and asked
## for them the model greyed and darkened ships whose words only named a dark colour, llm-tuning.md).
const DIALS := [
	{"id": "shine", "words": "Shine", "low": "Matte", "high": "Glossy", "plain": 0.3, "hint": "How shiny it is: chalk at one end, wet gloss at the other.",
		"ask": "0 chalk, stone, hide, bark or rough wood; 3 ordinary paint; 7 enamel, lacquer or polish; 10 glass or wet gloss."},
	{"id": "metal", "words": "Metal", "low": "Painted", "high": "Bare metal", "plain": 0.0, "hint": "How much it's metal: paint at one end, bare polished metal at the other.",
		"ask": "0 for anything painted, enamelled, glass, wood, stone or grown; 10 only for bare unpainted metal such as steel, iron, chrome or copper."},
	{"id": "brightness", "words": "Brightness", "low": "Darker", "high": "Brighter", "plain": 0.5, "hint": "Its colours darker or brighter. The middle is as painted.",
		"ask": ""},
	{"id": "colour", "words": "Colour", "low": "Grey", "high": "Vivid", "plain": 0.5, "hint": "Its colours greyer or stronger. The middle is as painted.",
		"ask": ""},
	{"id": "tint", "words": "Tint", "low": "Warm", "high": "Cool", "plain": 0.5, "hint": "A warm cast or a cool one over its colours. The middle is as painted.",
		"ask": ""},
	{"id": "wear", "words": "Wear", "low": "Clean", "high": "Caked", "plain": 0.0, "hint": "How worn it is: just off the slip, or caked in it. What it's worn with is picked beside.",
		"ask": "0 unless the words say it's old, patched, dirty, rusted, burnt, barnacled or grown over; then how far gone, 3 a little to 10 a wreck."},
	{"id": "glow", "words": "Glow", "low": "None", "high": "Bright", "plain": 0.0, "hint": "A glow of its own, in the colour picked beside: its bright parts lit from inside, and a soft edge.",
		"ask": "0 unless the words say it glows, shines or is lit from within; then how strongly."},
]
## What the wear is: its words, the shader's kind for it and its colour (where each gathers is the shader's).
const WEAR_KINDS := {
	"grime": {"words": "Grime", "worn": "grimy", "hint": "dirt, gathering underneath", "kind": 0, "colour": Color(0.16, 0.14, 0.1)},
	"rust": {"words": "Rust", "worn": "rusted", "hint": "rust in runs and blotches", "kind": 1, "colour": Color(0.5, 0.22, 0.08)},
	"soot": {"words": "Soot", "worn": "scorched", "hint": "soot from its engines, heaviest at the back", "kind": 2, "colour": Color(0.05, 0.045, 0.04)},
	"moss": {"words": "Moss", "worn": "overgrown", "hint": "moss and growth across its top", "kind": 3, "colour": Color(0.2, 0.32, 0.1)},
}
## The warm and the cool ends of the Tint slider (the middle leaves the colours alone).
const WARM := Color(1.18, 1.0, 0.8)
const COOL := Color(0.8, 1.0, 1.2)
## The look a ship starts in, and wears as painted: the model's own material, untouched.
const PLAIN := "painted,clean"
## An older save's looks.
const OLDER := {"painted": "painted,clean", "weathered": "painted,worn", "clean": "gloss,clean"}
## The glow colour when a model has no strong colour of its own.
const PALE := Color(0.5, 0.8, 1.0)


## The sliders in a look's string ("sliders:0.8:1:0.5:0.5:0.5:0.4:0,rust,ffaa33"): {values: one for each of
## DIALS, 0 to 1; kind: what the wear is; glow: the glow's colour, six hex letters}; {} for an older look.
static func dials(look: String) -> Dictionary:
	var parts := look.split(",")
	var numbers := parts[0].split(":")
	if numbers.size() != DIALS.size() + 1 or numbers[0] != "sliders":
		return {}
	var values := []
	for i in range(1, numbers.size()):
		if not numbers[i].is_valid_float():
			return {}
		values.append(clampf(float(numbers[i]), 0.0, 1.0))
	var kind := parts[1] if parts.size() > 1 and WEAR_KINDS.has(parts[1]) else "grime"
	var glow := parts[2] if parts.size() > 2 and parts[2].length() == 6 and parts[2].is_valid_hex_number() else PALE.to_html(false)
	return {"values": values, "kind": kind, "glow": glow}


## Sliders as kept in the save; all where they start (and so nothing worn or glowing), it's the plain look.
static func dials_written(values: Array, kind: String, glow: String) -> String:
	var rounded := values.map(func(v: float) -> float: return snappedf(clampf(v, 0.0, 1.0), 0.01))
	var plain := plain_dials()
	if range(plain.size()).all(func(i: int) -> bool: return is_equal_approx(float(rounded[i]), float(plain[i]))):
		return PLAIN
	return "sliders:%s,%s,%s" % [":".join(rounded.map(func(v: float) -> String: return str(v))), kind if WEAR_KINDS.has(kind) else "grime", glow]


## Where the sliders start: as painted.
static func plain_dials() -> Array:
	return DIALS.map(func(dial: Dictionary) -> float: return float(dial["plain"]))


## Where the sliders stand for any look: its own, or an older look's nearest (its glow, of whatever kind, half up).
static func shown(look: String) -> Dictionary:
	var own := dials(look)
	if not own.is_empty():
		return own
	var picked := read(look)
	var finish: Dictionary = FINISHES[picked["finish"]]
	var worn: Dictionary = WEARS[picked["wear"]]
	var kind: String = ["grime", "rust", "soot", "moss"][int(worn.get("kind", 0))]
	var values := plain_dials()
	if picked["finish"] != "painted":  # (as painted: where the sliders start)
		values[0] = snappedf(clampf((1.0 - float(finish["rough"])) / 0.9, 0.0, 1.0), 0.01)
		values[1] = float(finish["metal"])
	values[5] = float(worn["wear"])
	values[6] = 0.0 if picked["glow"] == "none" else 0.5
	return {"values": values, "kind": kind, "glow": PALE.to_html(false)}


## A look in a few plain words ("as painted, clean"; "shiny, bare metal, rusted, glowing").
static func words(look: String) -> String:
	var own := dials(look)
	if own.is_empty():
		var picked := read(look)
		var glow := "" if picked["glow"] == "none" else ", glowing %s" % str(GLOWS[picked["glow"]]["words"]).to_lower()
		return "%s, %s%s" % [str(FINISHES[picked["finish"]]["words"]).to_lower(), str(WEARS[picked["wear"]]["words"]).to_lower(), glow]
	var at: Array = own["values"]
	var said := ["glossy" if at[0] > 0.66 else ("matte" if at[0] < 0.15 else "a soft sheen")]
	if at[1] > 0.5:
		said.append("bare metal")
	said.append("clean" if at[5] < 0.15 else str(WEAR_KINDS[own["kind"]]["worn"]))
	if at[6] > 0.1:
		said.append("glowing")
	return ", ".join(said)


## The question for the words model: where the sliders start for this ship, what its wear is and its glow's
## colour, and which lights it has, from its captain's words (rule 3: numbers on code's dials and picks from
## code's lists). colours: {id: {words}} to name the glow's colour from; lamps: {id: {hint}}, the lights there
## are (both ship_moves.gd's). {messages, schema}
static func question(ship: Dictionary, colours: Dictionary, lamps: Dictionary) -> Dictionary:
	var called := str(ship.get("name", "")).strip_edges()
	var lines := ["The ship: %s. %s" % [called if called != "" else "unnamed", str(ship.get("description", "")).strip_edges()]]
	var props := {}
	var said := []
	for dial: Dictionary in DIALS:
		if dial["ask"] == "":
			continue
		said.append("- \"%s\": %s" % [dial["id"], dial["ask"]])
		props[dial["id"]] = {"type": "integer", "minimum": 0, "maximum": 10}
	lines.append("Set each dial, 0 to 10:\n%s" % "\n".join(said))
	var kinds := []
	for id: String in WEAR_KINDS:
		kinds.append("\"%s\" (%s)" % [id, WEAR_KINDS[id]["hint"]])
	lines.append("What its wear is, if it has any (\"wear_kind\"): %s." % ", ".join(kinds))
	lines.append("The colour of its glow, if it glows (\"glow_colour\"): %s." % ", ".join(colours.keys()))
	var lit := []
	for id: String in lamps:
		lit.append("- \"%s\": %s" % [id, lamps[id]["hint"]])
		props[id] = {"type": "boolean"}
	lines.append("Which lights it carries, true or false for each. False unless the words speak of that light, or of what it's for (a working ship's running lights, a ship that signals, a ship that searches):\n%s" % "\n".join(lit))
	props["wear_kind"] = {"type": "string", "enum": WEAR_KINDS.keys()}
	props["glow_colour"] = {"type": "string", "enum": colours.keys()}
	var schema := {"title": "ship look", "type": "object", "required": props.keys(), "properties": props}
	return {"messages": [{"role": "system", "content": LOOK_SYSTEM}, {"role": "user", "content": "\n\n".join(lines)}], "schema": schema}


## An answer read as {values: the sliders, 0 to 1 each; kind; glow: the colour's id; lamps: the lights on};
## {} if a dial's missing or a pick isn't on its list.
static func answer_read(answer: Variant, colours: Dictionary, lamps: Dictionary) -> Dictionary:
	if not (answer is Dictionary):
		return {}
	var given: Dictionary = answer
	var values := []
	for dial: Dictionary in DIALS:
		if dial["ask"] == "":
			values.append(float(dial["plain"]))  # (not asked: as painted)
			continue
		var number: Variant = given.get(dial["id"], null)
		if not (number is float or number is int):
			return {}
		values.append(clampf(float(number) / 10.0, 0.0, 1.0))
	if not WEAR_KINDS.has(str(given.get("wear_kind", ""))) or not colours.has(str(given.get("glow_colour", ""))):
		return {}
	var on := []
	for id: String in lamps:
		if given.get(id, false) is bool and given.get(id, false):
			on.append(id)
	return {"values": values, "kind": str(given["wear_kind"]), "glow": str(given["glow_colour"]), "lamps": on}


## A look read from its string: {finish, wear, glow}, anything unknown as plain.
static func read(look: String) -> Dictionary:
	var said: String = OLDER.get(look, look)
	var parts := said.split(",")
	var finish := parts[0] if parts.size() > 0 and FINISHES.has(parts[0]) else "painted"
	var worn := parts[1] if parts.size() > 1 and WEARS.has(parts[1]) else "clean"
	var glow := "none"
	if parts.size() > 2:
		glow = "within" if parts[2] == "glow" else (parts[2] if GLOWS.has(parts[2]) else "none")
	return {"finish": finish, "wear": worn, "glow": glow}


## A look as kept in the save.
static func written(finish: String, worn: String, glow: String) -> String:
	return "%s,%s%s" % [finish, worn, "" if glow == "none" else "," + glow]


## The material for a mesh in this look, from its own (null: as painted, its own untouched). box: the
## mesh's extent (the grime's size and where its back is); accent: its own strongest colour (the glows').
static func material(own: Material, look: String, box: AABB, accent: Color = PALE) -> Material:
	var picked := read(look)
	var own_dials := dials(look)
	if own_dials.is_empty() and written(picked["finish"], picked["wear"], picked["glow"]) == PLAIN:
		return null
	var finish: Dictionary = FINISHES[picked["finish"]]
	var worn: Dictionary = WEARS[picked["wear"]]
	var made := ShaderMaterial.new()
	made.shader = SHADER
	if own is BaseMaterial3D:
		var base := own as BaseMaterial3D
		made.set_shader_parameter("colour", base.albedo_color)
		made.set_shader_parameter("picture", base.albedo_texture)
		made.set_shader_parameter("use_corners", base.vertex_color_use_as_albedo)
		made.set_shader_parameter("corners_srgb", base.vertex_color_is_srgb)
	made.set_shader_parameter("metal", float(finish.get("metal", 0.0)))
	made.set_shader_parameter("rough", float(finish.get("rough", 0.7)))
	made.set_shader_parameter("coat", float(finish.get("coat", 0.0)))
	made.set_shader_parameter("silver", float(finish.get("silver", 0.0)))
	made.set_shader_parameter("wear", float(worn.get("wear", 0.0)))
	made.set_shader_parameter("wear_kind", int(worn.get("kind", 0)))
	made.set_shader_parameter("grime", worn.get("grime", Color(0.24, 0.19, 0.13)))
	made.set_shader_parameter("glow_kind", int(GLOWS[picked["glow"]]["kind"]))
	made.set_shader_parameter("accent", accent)
	made.set_shader_parameter("scale", 6.0 / maxf(box.size.length(), 0.001))  # (about six blotches across, whatever size it came)
	made.set_shader_parameter("centre", box.get_center())
	made.set_shader_parameter("half_length", maxf(box.size.z * 0.5, 0.001))
	if not own_dials.is_empty():  # (the sliders': the same numbers, set along each one)
		var at: Array = own_dials["values"]
		var kind: Dictionary = WEAR_KINDS[own_dials["kind"]]
		made.set_shader_parameter("rough", lerpf(1.0, 0.1, float(at[0])))
		made.set_shader_parameter("coat", smoothstep(0.7, 1.0, float(at[0])) * (1.0 - float(at[1])))
		made.set_shader_parameter("metal", float(at[1]))
		made.set_shader_parameter("silver", 0.5 * float(at[1]))
		made.set_shader_parameter("bright", pow(2.0, (float(at[2]) - 0.5) * 2.0))  # (half as bright to twice)
		made.set_shader_parameter("vivid", float(at[3]) * 2.0)
		var cast: Color = Color.WHITE.lerp(WARM, 1.0 - float(at[4]) * 2.0) if at[4] < 0.5 else Color.WHITE.lerp(COOL, float(at[4]) * 2.0 - 1.0)
		made.set_shader_parameter("tint", Vector3(cast.r, cast.g, cast.b))
		made.set_shader_parameter("wear", float(at[5]))
		made.set_shader_parameter("wear_kind", int(kind["kind"]))
		made.set_shader_parameter("grime", kind["colour"])
		made.set_shader_parameter("glow_kind", 7 if at[6] > 0.0 else 0)
		made.set_shader_parameter("glow_amount", float(at[6]))
		made.set_shader_parameter("glow_tint", Color.html(str(own_dials["glow"])))
	return made


## A mesh's strongest colour: the average of its bright, strongly coloured corners, at full brightness
## (PALE if it has none: a grey ship, or one coloured by a picture).
static func accent_of(mesh: Mesh) -> Color:
	if mesh == null or mesh.get_surface_count() == 0:
		return PALE
	var arrays := mesh.surface_get_arrays(0)
	var colours: Variant = arrays[Mesh.ARRAY_COLOR]
	if not colours is PackedColorArray or (colours as PackedColorArray).is_empty():
		return PALE
	var sum := Color(0, 0, 0)
	var count := 0
	var all: PackedColorArray = colours
	for i in range(0, all.size(), maxi(1, int(all.size() / 4000.0))):
		var c := all[i]
		if c.s > 0.45 and c.v > 0.35:
			sum += c
			count += 1
	if count < 5:
		return PALE
	var mean := Color(sum.r / count, sum.g / count, sum.b / count)
	var top := maxf(mean.r, maxf(mean.g, mean.b))
	return Color(mean.r / top, mean.g / top, mean.b / top)
