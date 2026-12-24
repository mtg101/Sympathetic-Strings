extends RefCounted
# gdlint: disable=max-line-length
## A made ship's looks (concept: "The yard", its look; Russell, 24 Dec: a look can make a spaceship shiny,
## or an organic one grimy): a finish, a wear and a glow, each drawn by code from the model's own colours
## (shaders/made_look.gdshader; golden rule 3: the AI paints and shapes, code dresses). Kept in the save as
## one string, "finish,wear" with ",glow" on the end if it glows; an older save's three looks read as
## their nearest (as painted, weathered, clean).

const SHADER := preload("res://shaders/made_look.gdshader")

## The finishes, in the order shown: their words, their hint and what the shader's told.
const FINISHES := {
	"painted": {"words": "As painted", "hint": "The colours as they came, a soft sheen.", "metal": 0.05, "rough": 0.7},
	"gloss": {"words": "Gloss", "hint": "Fresh paint under a clear coat: bright, wet-looking highlights.", "metal": 0.0, "rough": 0.18, "coat": 1.0},
	"chrome": {"words": "Chrome", "hint": "Polished metal, mirror-bright, its colours a tint in the shine.", "metal": 1.0, "rough": 0.14, "silver": 0.65},
	"brushed": {"words": "Brushed metal", "hint": "Metal with a soft, satin shine.", "metal": 0.85, "rough": 0.42, "silver": 0.35},
	"matte": {"words": "Matte", "hint": "No shine at all: chalky, like stone, bone or hide.", "metal": 0.0, "rough": 1.0},
}
## The wears: how much grime, and its colour.
const WEARS := {
	"clean": {"words": "Clean", "hint": "Just off the slip.", "wear": 0.0},
	"worn": {"words": "Worn", "hint": "Years of use: scuffed, streaked, darker underneath.", "wear": 0.45},
	"grimy": {"words": "Grimy", "hint": "Caked in grime and growth, as if it's never been cleaned.", "wear": 0.85, "grime": Color(0.2, 0.2, 0.1)},
}
const GLOW_WORDS := "Glow from within"
const GLOW_HINT := "Its brightest, most strongly coloured parts lit from inside: lights, engines, a glowing mouth."
## The look a ship starts in, and wears as painted: the model's own material, untouched.
const PLAIN := "painted,clean"
## An older save's looks.
const OLDER := {"painted": "painted,clean", "weathered": "painted,worn", "clean": "gloss,clean"}


## A look read from its string: {finish, wear, glow}, anything unknown as plain.
static func read(look: String) -> Dictionary:
	var said: String = OLDER.get(look, look)
	var parts := said.split(",")
	var finish := parts[0] if parts.size() > 0 and FINISHES.has(parts[0]) else "painted"
	var worn := parts[1] if parts.size() > 1 and WEARS.has(parts[1]) else "clean"
	return {"finish": finish, "wear": worn, "glow": parts.size() > 2 and parts[2] == "glow"}


## A look as kept in the save.
static func written(finish: String, worn: String, glows: bool) -> String:
	return "%s,%s%s" % [finish, worn, ",glow" if glows else ""]


## The material for a mesh in this look, from its own (null: as painted, its own untouched).
static func material(own: Material, look: String, size: float) -> Material:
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
	made.set_shader_parameter("grime", worn.get("grime", Color(0.24, 0.19, 0.13)))
	made.set_shader_parameter("glow", 1.0 if picked["glow"] else 0.0)
	made.set_shader_parameter("scale", 6.0 / maxf(size, 0.001))  # (about six blotches across, whatever size it came)
	return made
