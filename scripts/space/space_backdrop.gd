extends RefCounted
## The space round every scene: a WorldEnvironment with the starfield sky (shaders/starfield.gdshader),
## a little glow for the stars, and a faint fill light so a planet's night side isn't black.

const STARFIELD := preload("res://shaders/starfield.gdshader")


## Adds the space to a scene, its sky set from a system's dice (galaxy.gd's sky and band).
static func add(to: Node, band := Vector3(0.3, 0.9, 0.2), density := 0.6, sky_seed := 0.0) -> WorldEnvironment:
	var material := ShaderMaterial.new()
	material.shader = STARFIELD
	material.set_shader_parameter("band_normal", band.normalized())
	material.set_shader_parameter("star_density", density)
	material.set_shader_parameter("seed", sky_seed)
	var sky := Sky.new()
	sky.sky_material = material
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.32, 0.36, 0.5)
	env.ambient_light_energy = 0.18
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.05
	var world := WorldEnvironment.new()
	world.name = "Space"
	world.environment = env
	to.add_child(world)
	return world
