extends RefCounted
# gdlint: disable=max-line-length
## A made ship's looks (concept: "The yard", its look; Russell, 24 Dec: a look can make a spaceship shiny,
## or an organic one grimy): a finish, a wear and a glow, each drawn by code from the model's own colours
## (shaders/made_look.gdshader; golden rule 3: the AI paints and shapes, code dresses). Kept in the save as
## one string, "finish,wear" with ",<glow>" on the end if it glows; an older save's three looks read as
## their nearest (as painted, weathered, clean), and its one glow (",glow") as glowing from within.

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
## The look a ship starts in, and wears as painted: the model's own material, untouched.
const PLAIN := "painted,clean"
## An older save's looks.
const OLDER := {"painted": "painted,clean", "weathered": "painted,worn", "clean": "gloss,clean"}
## The glow colour when a model has no strong colour of its own.
const PALE := Color(0.5, 0.8, 1.0)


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
	if written(picked["finish"], picked["wear"], picked["glow"]) == PLAIN:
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
