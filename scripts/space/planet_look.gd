extends RefCounted
## How a planet looks in space (concept: "Its places painted"): a rocky world wears its painted map (the globe
## unwrapped, wrapped once round it by planet.gdshader), lit by the star, with an atmosphere's glow, clouds or a
## molten glow by its kind; grey till it's painted. A giant is drawn by giant.gdshader alone, in the three
## colours its words picked, with rings where code rolled them. What each kind has (air, clouds, a glow) is
## code's, by kind: the painting gives only how it looks.

const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const PLANET := preload("res://shaders/planet.gdshader")
const GIANT := preload("res://shaders/giant.gdshader")
const RING := preload("res://shaders/ring.gdshader")

## What each rocky kind has: its air's colour and strength, how cloudy, how much its hot parts glow.
const KINDS := {
	"ocean world": {"air": "6fa8ff", "air_strength": 0.9, "clouds": 1.0},
	"jungle world": {"air": "7fc0ff", "air_strength": 0.9, "clouds": 0.9},
	"desert world": {"air": "e8b888", "air_strength": 0.45, "clouds": 0.15},
	"toxic world": {"air": "c8d860", "air_strength": 1.0, "clouds": 0.6},
	"frozen ocean world": {"air": "a8d0ff", "air_strength": 0.3, "clouds": 0.2},
	"ice world": {"air": "c8e0ff", "air_strength": 0.15},
	"molten world": {"air": "ff7040", "air_strength": 0.3, "glow": 1.2},
	"scorched rock": {"glow": 0.4},
}
## Giants' colours till their words pick them: pale, mid and dark, by kind.
const GIANT_COLOURS := {"ice": ["cfe4ee", "8fb8d0", "5a7fa0"], "gas": ["efe3c4", "c48a3f", "8a3b2a"]}
## A planet's map, its edges blended so the wrap shows no seam: this many pixels each side.
const SEAM := 40


## The planet's material: map is its painting's file ("" none yet).
static func material(sys: Dictionary, body: Dictionary, map: String = "") -> ShaderMaterial:
	var look := ShaderMaterial.new()
	var place_seed := float(absi(hash(str(sys.get("id", "")) + str(body["id"]))) % 1000)
	if SystemWords.giant(body):
		look.shader = GIANT
		var colours := SystemWords.bands(sys, body)
		if colours.size() < 3:
			for hex in GIANT_COLOURS["ice" if str(body["type"]).contains("ice") else "gas"]:
				colours.append(Color.html(hex))
		look.set_shader_parameter("pale", colours[0])
		look.set_shader_parameter("mid", colours[1])
		look.set_shader_parameter("dark", colours[2])
		look.set_shader_parameter("seed", place_seed)
		return look
	look.shader = PLANET
	var grey := float(body.get("grey", 0.6))
	look.set_shader_parameter("base", Color(grey, grey, grey * 1.05))
	var kind: Dictionary = KINDS.get(str(body.get("type", "")), {})
	look.set_shader_parameter("air", Color.html(str(kind.get("air", "8fb0ff"))))
	look.set_shader_parameter("air_strength", float(kind.get("air_strength", 0.0)))
	var painted := texture(map)
	look.set_shader_parameter("has_map", painted != null)
	look.set_shader_parameter("map", painted)
	look.set_shader_parameter("clouds", float(kind.get("clouds", 0.0)) if painted != null else 0.0)  # (no clouds on a grey stand-in)
	look.set_shader_parameter("glow", float(kind.get("glow", 0.0)) if painted != null else 0.0)
	return look


## A ringed giant's rings (null for any other planet): a flat square round it, tipped a little.
static func rings(sys: Dictionary, body: Dictionary) -> MeshInstance3D:
	if not str(body.get("type", "")).contains("ringed"):
		return null
	var square := QuadMesh.new()
	square.size = Vector2.ONE * float(body["radius"]) * 4.6
	var look := ShaderMaterial.new()
	look.shader = RING
	var colours := SystemWords.bands(sys, body)
	look.set_shader_parameter("colour", colours[0] if not colours.is_empty() else Color(0.85, 0.8, 0.7))
	look.set_shader_parameter("seed", float(absi(hash(str(body["id"]))) % 100))
	var ring := MeshInstance3D.new()
	ring.name = "Rings"
	ring.mesh = square
	ring.material_override = look
	ring.rotation = Vector3(-PI / 2.0 + 0.35, 0.0, 0.2)  # (lying nearly flat, tipped)
	return ring


## A painted map ready to wrap: loaded, its left and right edges blended into each other. null if there's none.
static func texture(map: String) -> ImageTexture:
	if map == "" or not FileAccess.file_exists(map):
		return null
	var image := Image.load_from_file(map)
	if image == null or image.is_empty():
		return null
	image.convert(Image.FORMAT_RGB8)
	var w := image.get_width()
	var band := mini(SEAM, int(w / 4.0))
	var left := image.duplicate() as Image
	for i in band:
		var t := 0.5 + 0.5 * float(i) / band
		for y in image.get_height():
			var a := left.get_pixel(i, y)
			var b := left.get_pixel(w - 1 - i, y)
			image.set_pixel(i, y, a.lerp(b, 1.0 - t))
			image.set_pixel(w - 1 - i, y, b.lerp(a, 1.0 - t))
	return ImageTexture.create_from_image(image)
