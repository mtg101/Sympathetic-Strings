extends Node3D
## A ship's own way of travelling, drawn (travel_take.gd: the take's lists are code's, rule 3): what it leaves
## behind it, what's round it, and what's seen as it sets off and arrives, all in the take's colour. A child
## of the ship (either kind), so it goes where the ship goes: the trail's specks are left behind in space as it
## flies. The system view tells it how hard the ship's going (going) and when it sets off and arrives (end());
## in the yard's tiles (showing) nothing moves, so the trail streams back from the ship instead.
## Every amount is fixed by the take (rule 1): a trail's specks, one flare, one hoop, one burst.

const TravelTake = preload("res://scripts/ship/travel_take.gd")
const FLARE := preload("res://shaders/flare.gdshader")

## How long a setting-off or an arrival is seen.
const END_SECONDS := 0.9
## The specks of a burst.
const BURST := 48

## The take worn ({} none: nothing drawn).
var take := {}
## How hard the ship's going, 0 to 1: the trail and what's round it fade in and out with it.
var going := 0.0
## For the yard: the ship stands still, so the trail streams back from it.
var showing := false
var trail: GPUParticles3D
var around: MeshInstance3D
var flash: MeshInstance3D
var ripple: MeshInstance3D
var burst: GPUParticles3D
var _size := 3.4
var _clock := 0.0
var _end := 1.0  # how far through a setting-off or arrival, 0 to 1 (1: none)
var _shown := 0.0  # going, eased


func _init(wearing: Dictionary = {}, ship_length := 3.4, for_show := false) -> void:
	name = "TravelEffect"
	showing = for_show
	_size = ship_length
	wear(wearing)


## The effect for a ship, as its take has it, on it as a child (the one before, if any, taken off): null with
## no take that shows anything.
static func on(ship: Node3D, wearing: Dictionary, ship_length := 3.4, for_show := false) -> Node3D:
	var old := ship.get_node_or_null("TravelEffect")
	if old != null:
		ship.remove_child(old)
		old.queue_free()
	if not TravelTake.shows(wearing):
		return null
	var made: Node3D = new(wearing, ship_length, for_show)
	ship.add_child(made)
	return made


## Dresses it in a take.
func wear(wearing: Dictionary) -> void:
	take = wearing
	for child in get_children():
		remove_child(child)
		child.queue_free()
	trail = null
	around = null
	flash = null
	ripple = null
	burst = null
	var colour := TravelTake.colour(take)
	var kind := str(take.get("trail", ""))
	if TravelTake.TRAILS.has(kind):
		var how: Dictionary = (TravelTake.TRAILS[kind] as Dictionary).duplicate()
		var weight: Dictionary = TravelTake.WEIGHTS.get(str(take.get("weight", "")), {"amount": 1.0, "size": 1.0})
		how["amount"] = maxi(int(float(how["amount"]) * float(weight["amount"])), 4)
		how["size"] = float(how["size"]) * float(weight["size"])
		how["lasts"] = float(how["lasts"]) * float(TravelTake.LENGTHS.get(str(take.get("length", "")), {"lasts": 1.0})["lasts"])
		trail = _specks("Trail", how, colour, kind != "smoke")
		trail.position = Vector3.BACK * _size * 0.45
		add_child(trail)
	match str(take.get("around", "")):
		"glow":
			around = _quad("Around", colour, 0.0)
		"shell":
			around = MeshInstance3D.new()
			around.name = "Around"
			var ball := SphereMesh.new()
			ball.radius = 0.5
			ball.height = 1.0
			around.mesh = ball
			around.material_override = _film(colour)
		"hoop":
			around = MeshInstance3D.new()
			around.name = "Around"
			var hoop := TorusMesh.new()
			hoop.inner_radius = 0.47
			hoop.outer_radius = 0.5
			around.mesh = hoop
			around.material_override = _film(colour)
	if around != null:
		add_child(around)
	match str(take.get("ends", "")):
		"flash":
			flash = _quad("Flash", colour, 1.0)
			flash.visible = false
			add_child(flash)
		"ripple":
			ripple = MeshInstance3D.new()
			ripple.name = "Ripple"
			var ring := TorusMesh.new()
			ring.inner_radius = 0.46
			ring.outer_radius = 0.5
			ripple.mesh = ring
			ripple.material_override = _film(colour)
			ripple.visible = false
			add_child(ripple)
		"burst":
			burst = _specks("Burst", {"amount": BURST, "lasts": END_SECONDS, "size": 0.12, "spread": 180.0, "speed": 2.2, "fall": 0.0, "grows": 0.5}, colour, true)
			burst.one_shot = true
			burst.explosiveness = 1.0
			burst.emitting = false
			add_child(burst)
	_show()


## Setting off, or arriving: the take's flash, ripple or burst, once.
func end() -> void:
	_end = 0.0
	if burst != null:
		burst.restart()
		burst.emitting = true


func _process(delta: float) -> void:
	_clock += delta
	_end = minf(_end + delta / END_SECONDS, 1.0)
	_shown = move_toward(_shown, going, delta * 2.0)
	_show()


func _show() -> void:
	if trail != null:
		trail.amount_ratio = _shown
		trail.emitting = _shown > 0.02
	if around != null:
		var wide := _size * (1.5 if str(take.get("around", "")) == "glow" else 1.25)
		match str(take.get("around", "")):
			"glow":
				around.scale = Vector3.ONE * wide * 2.0 * (1.0 + 0.06 * sin(_clock * 2.3))
				(around.material_override as ShaderMaterial).set_shader_parameter("energy", 0.5 * _shown)
			"shell":
				around.scale = Vector3.ONE * wide
				(around.material_override as StandardMaterial3D).albedo_color.a = 0.16 * _shown
			"hoop":
				around.scale = Vector3.ONE * wide
				around.rotation = Vector3(_clock * 1.3, _clock * 0.7, 0.0)
				(around.material_override as StandardMaterial3D).albedo_color.a = 0.8 * _shown
		around.visible = _shown > 0.01
	var fade := 1.0 - _end
	if flash != null:
		flash.visible = _end < 1.0
		flash.scale = Vector3.ONE * _size * (2.0 + 5.0 * _end)
		(flash.material_override as ShaderMaterial).set_shader_parameter("energy", 3.0 * fade * fade)
	if ripple != null:
		ripple.visible = _end < 1.0
		ripple.scale = Vector3.ONE * _size * (0.6 + 4.5 * _end)
		(ripple.material_override as StandardMaterial3D).albedo_color.a = fade


## Specks: a trail's or a burst's. how: a row of TravelTake.TRAILS. bright: added light (a soft cloud isn't).
func _specks(called: String, how: Dictionary, colour: Color, bright: bool) -> GPUParticles3D:
	var specks := GPUParticles3D.new()
	specks.name = called
	specks.amount = int(how["amount"])
	specks.lifetime = float(how["lasts"])
	specks.local_coords = showing  # (left behind in space as it flies; streaming back from it in the yard)
	var moves := ParticleProcessMaterial.new()
	moves.direction = Vector3.BACK
	moves.spread = float(how["spread"])
	var speed := float(how["speed"]) + (1.6 if showing and called == "Trail" else 0.0)
	moves.initial_velocity_min = _size * speed * 0.7
	moves.initial_velocity_max = _size * speed
	moves.gravity = Vector3.DOWN * _size * float(how["fall"])
	moves.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	moves.emission_sphere_radius = _size * 0.08
	moves.scale_min = 0.6
	moves.scale_max = 1.0
	var grows := Curve.new()
	grows.add_point(Vector2(0.0, minf(1.0, 1.0 / float(how["grows"]))))
	grows.add_point(Vector2(1.0, minf(1.0, float(how["grows"]))))
	var grown := CurveTexture.new()
	grown.curve = grows
	moves.scale_curve = grown
	var fades := Gradient.new()
	fades.set_color(0, Color(1, 1, 1, 1))
	fades.set_color(1, Color(1, 1, 1, 0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fades
	moves.color_ramp = ramp
	specks.process_material = moves
	var speck := QuadMesh.new()
	speck.size = Vector2.ONE * _size * float(how["size"]) * maxf(1.0, float(how["grows"]))
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if bright else BaseMaterial3D.BLEND_MODE_MIX
	look.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	look.vertex_color_use_as_albedo = true
	look.albedo_color = colour if bright else colour.lerp(Color(0.8, 0.8, 0.85), 0.5) * Color(1, 1, 1, 0.35)
	look.albedo_texture = _dot()
	look.disable_receive_shadows = true
	speck.material = look
	specks.draw_pass_1 = speck
	return specks


## A round soft dot, for a speck.
static func _dot() -> GradientTexture2D:
	var soft := Gradient.new()
	soft.set_color(0, Color(1, 1, 1, 1))
	soft.set_color(1, Color(1, 1, 1, 0))
	var dot := GradientTexture2D.new()
	dot.gradient = soft
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.width = 32
	dot.height = 32
	return dot


## A flare facing the camera (the lamps' shader).
static func _quad(called: String, colour: Color, streaks: float) -> MeshInstance3D:
	var quad := MeshInstance3D.new()
	quad.name = called
	quad.mesh = QuadMesh.new()
	var look := ShaderMaterial.new()
	look.shader = FLARE
	look.set_shader_parameter("tint", colour)
	look.set_shader_parameter("energy", 0.0)
	look.set_shader_parameter("streaks", streaks)
	quad.material_override = look
	return quad


## A thin film of light: a hoop's or a bubble's.
static func _film(colour: Color) -> StandardMaterial3D:
	var film := StandardMaterial3D.new()
	film.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	film.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	film.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	film.cull_mode = BaseMaterial3D.CULL_DISABLED
	film.albedo_color = Color(colour.r, colour.g, colour.b, 0.0)
	film.disable_receive_shadows = true
	return film
