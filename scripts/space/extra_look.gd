extends RefCounted
## How an extra looks (a station, wreck, beacon... galaxy.gd's EXTRA_KINDS), till it's made in 3D from its picture
## (plan: "The other places in a system"): each kind its own small model built by code from plain shapes, so a
## station's a turning ring, a lighthouse sweeps its beam and a wreck tumbles in pieces; and each its own mark on
## the system map. Code's alone (the kind is code's roll: golden rule 3), costing no card time and no wait
## (rule 2). The small differences between two of a kind (a tint, how many spokes) are rolled from the system's
## and the extra's ids, so a place always looks the same.
##
## Every model is built about one unit across from its middle, then sized by the extra's radius and its kind
## (SIZES); a kind code doesn't know is the plain glowing marker all of them used to be.

const Style = preload("res://scripts/ui/style.gd")

## How far each kind reaches from its middle, in the extra's own radius: a station dwarfs a satellite.
const SIZES := {
	"station": 2.6, "ship": 1.6, "wreck": 2.0, "obelisk": 2.2, "beacon": 1.1, "shipyard": 2.8, "mining rig": 2.0,
	"relay satellite": 1.3, "mirror array": 2.4, "research outpost": 2.2, "ship graveyard": 2.8, "alien artefact": 1.6,
	"seed vault": 1.7, "solar sail": 2.6, "lighthouse": 2.0, "monastery": 2.0,
}
const DEFAULT_SIZE := 1.0
## Kinds that face the star (a sail, mirrors), and that lie along their orbit (a ship under way).
const FACES_STAR := ["mirror array", "solar sail"]
const ALONG_ORBIT := ["ship"]
const HULLS := ["8d939c", "a59c8c", "7f8a94", "9a9488", "b0b4b8"]  # a made thing's hull, one rolled
const STRANGE := ["7ff0d8", "b48cff", "8cffa0", "ff8ce0"]  # what an alien thing glows, one rolled
const WARM := Color(1.0, 0.82, 0.55)  # lit windows
const BLUE := Color(0.55, 0.8, 1.0)  # engines, signal lamps
const RED := Color(1.0, 0.32, 0.2)
const GREEN := Color(0.5, 1.0, 0.6)
const ROCK := Color(0.4, 0.37, 0.35)
const SCORCHED := Color(0.15, 0.14, 0.14)
const VIOLET := Color(0.72, 0.6, 1.0)
## The map's marks, by what sort of thing it is: lived in (brass), passing or signalling (pale), dead (grey),
## strange (violet).
const MARK_COLOURS := {
	"station": Style.ACCENT, "shipyard": Style.ACCENT, "research outpost": Style.ACCENT, "mining rig": Style.ACCENT,
	"monastery": Style.ACCENT, "seed vault": Style.ACCENT,
	"ship": Style.WORDS, "solar sail": Style.WORDS, "beacon": Style.WORDS, "relay satellite": Style.WORDS,
	"lighthouse": Style.WORDS, "mirror array": Style.WORDS,
	"wreck": Style.MUTED, "ship graveyard": Style.MUTED,
	"obelisk": VIOLET, "alien artefact": VIOLET,
}
const MARK_SIZE := 7.0  # a mark's reach on the map, in pixels


## An extra's model: turning about its own axis, a lamp flashing (or slowly glowing and fading) if it has one.
class Model:
	extends Node3D
	var axis := Vector3.UP
	var speed := 0.0  # radians a second
	var lamp: StandardMaterial3D
	var lamp_energy := 2.0
	var flashes := true  # a sharp flash; else a slow swell
	var _time := 0.0

	func _process(delta: float) -> void:
		if speed != 0.0:
			rotate_object_local(axis, speed * delta)
		if lamp != null:
			_time += delta
			var wave := sin(_time * (2.2 if flashes else 0.9))
			var level := pow(maxf(wave, 0.0), 6.0) if flashes else 0.5 + 0.5 * wave
			lamp.emission_energy_multiplier = lamp_energy * (0.15 + level)


## How far an extra's model reaches from its middle, in the system's units.
static func reach(extra: Dictionary) -> float:
	return float(extra.get("radius", 1.0)) * float(SIZES.get(str(extra.get("type", "")), DEFAULT_SIZE))


## The extra's model, named by its id, sized and turned (not yet placed).
static func build(sys: Dictionary, extra: Dictionary) -> Model:
	var kind := str(extra.get("type", ""))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s/%s/look" % [sys.get("id", ""), extra.get("id", "")])
	var star := Color.html(str(sys.get("star", {}).get("colour", "ffffff")))
	var model := Model.new()
	model.name = str(extra.get("id", "extra"))
	match kind:
		"station":
			_station(model, rng)
		"ship":
			_ship(model, rng)
		"wreck":
			_wreck(model, rng)
		"obelisk":
			_obelisk(model, rng)
		"beacon":
			_beacon(model, rng)
		"shipyard":
			_shipyard(model, rng)
		"mining rig":
			_mining_rig(model, rng)
		"relay satellite":
			_relay(model, rng)
		"mirror array":
			_mirrors(model, rng, star)
		"research outpost":
			_outpost(model, rng)
		"ship graveyard":
			_graveyard(model, rng)
		"alien artefact":
			_artefact(model, rng)
		"seed vault":
			_vault(model, rng)
		"solar sail":
			_sail(model, star)
		"lighthouse":
			_lighthouse(model, rng)
		"monastery":
			_monastery(model, rng)
		_:
			_marker(model)
	var angle := float(extra.get("angle", 0.0))
	if FACES_STAR.has(kind):
		model.basis = Basis.looking_at(Vector3(-cos(angle), 0.0, -sin(angle)), Vector3.UP)
	elif ALONG_ORBIT.has(kind):
		model.basis = Basis.looking_at(Vector3(-sin(angle), 0.0, cos(angle)), Vector3.UP)
	elif kind == "wreck" or kind == "ship graveyard":
		model.basis = Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU))
	else:
		model.basis = Basis.from_euler(Vector3(rng.randf_range(-0.45, 0.45), rng.randf() * TAU, rng.randf_range(-0.45, 0.45)))
	model.scale = Vector3.ONE * reach(extra)
	return model


## A kind's mark on the system map, drawn on a control at a point: its own shape, coloured by its sort.
static func mark(on: CanvasItem, kind: String, at: Vector2, bright: bool) -> void:
	var r := MARK_SIZE
	var colour: Color = MARK_COLOURS.get(kind, Style.ACCENT)
	if not bright:
		colour = Color(colour, 0.85)
	match kind:
		"station":  # a ring and its hub
			on.draw_arc(at, r, 0, TAU, 24, colour, 1.8, true)
			on.draw_circle(at, 2.0, colour)
		"ship":  # a long dart
			_outline(on, [at + Vector2(r, 0), at + Vector2(-r, -r * 0.5), at + Vector2(-r * 0.5, 0), at + Vector2(-r, r * 0.5)], colour)
		"wreck":  # a broken cross
			on.draw_line(at + Vector2(-r, -r), at + Vector2(-1, -1), colour, 2.0, true)
			on.draw_line(at + Vector2(2, 2), at + Vector2(r, r), colour, 2.0, true)
			on.draw_line(at + Vector2(-r, r), at + Vector2(r, -r), colour, 2.0, true)
		"obelisk":  # a tall spike
			on.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r * 1.3), at + Vector2(r * 0.4, r), at + Vector2(-r * 0.4, r)]), colour)
		"beacon":  # a point with rays
			on.draw_circle(at, 2.5, colour)
			for i in 4:
				var way := Vector2.from_angle(TAU * i / 4.0 + PI / 4.0)
				on.draw_line(at + way * (r * 0.6), at + way * (r * 1.1), colour, 1.6, true)
		"shipyard":  # a frame with a hull in it
			on.draw_rect(Rect2(at - Vector2(r, r * 0.7), Vector2(r * 2.0, r * 1.4)), colour, false, 1.6)
			on.draw_line(at + Vector2(-r * 0.5, 0), at + Vector2(r * 0.5, 0), colour, 2.4, true)
		"mining rig":  # a rock with a tower on it
			on.draw_circle(at + Vector2(0, r * 0.35), r * 0.65, colour)
			on.draw_line(at + Vector2(0, -r * 0.2), at + Vector2(0, -r * 1.2), colour, 2.0, true)
			on.draw_line(at + Vector2(-r * 0.5, -r * 1.2), at + Vector2(r * 0.5, -r * 1.2), colour, 1.6, true)
		"relay satellite":  # a body between two panels
			on.draw_rect(Rect2(at - Vector2(2.5, 2.5), Vector2(5, 5)), colour)
			on.draw_line(at + Vector2(-r * 1.1, 0), at + Vector2(-r * 0.5, 0), colour, 3.0)
			on.draw_line(at + Vector2(r * 0.5, 0), at + Vector2(r * 1.1, 0), colour, 3.0)
		"mirror array":  # a row of mirrors
			for i in 3:
				var x := (i - 1) * r * 0.75
				on.draw_line(at + Vector2(x - 2, r * 0.7), at + Vector2(x + 2, -r * 0.7), colour, 1.8, true)
		"research outpost":  # three pods, joined
			var pods: Array[Vector2] = []
			for i in 3:
				pods.append(at + Vector2.from_angle(TAU * i / 3.0 - PI / 2.0) * r * 0.85)
			_outline(on, pods, Color(colour, colour.a * 0.6))
			for pod in pods:
				on.draw_circle(pod, 2.2, colour)
		"ship graveyard":  # scattered hulks
			for spot: Vector2 in [Vector2(-0.7, -0.5), Vector2(0.5, -0.7), Vector2(0.8, 0.4), Vector2(-0.3, 0.6), Vector2(0.05, -0.05)]:
				on.draw_line(at + spot * r + Vector2(-2, -1), at + spot * r + Vector2(2, 1), colour, 1.8, true)
		"alien artefact":  # a diamond with a heart
			_outline(on, [at + Vector2(0, -r * 1.1), at + Vector2(r * 0.8, 0), at + Vector2(0, r * 1.1), at + Vector2(-r * 0.8, 0)], colour)
			on.draw_circle(at, 1.8, colour)
		"seed vault":  # a sealed hexagon
			var corners := PackedVector2Array()
			for i in 6:
				corners.append(at + Vector2.from_angle(TAU * i / 6.0) * r * 0.9)
			on.draw_colored_polygon(corners, colour)
		"solar sail":  # a square sail and its booms
			var tips: Array[Vector2] = [at + Vector2(0, -r), at + Vector2(r, 0), at + Vector2(0, r), at + Vector2(-r, 0)]
			_outline(on, tips, colour)
			on.draw_line(tips[0], tips[2], Color(colour, colour.a * 0.6), 1.0, true)
			on.draw_line(tips[1], tips[3], Color(colour, colour.a * 0.6), 1.0, true)
		"lighthouse":  # a lamp and its two beams
			on.draw_circle(at, 2.5, colour)
			for side: float in [-1.0, 1.0]:
				var beam := PackedVector2Array([at, at + Vector2(side * r * 1.2, -r * 0.45), at + Vector2(side * r * 1.2, r * 0.45)])
				on.draw_colored_polygon(beam, Color(colour, colour.a * 0.55))
		"monastery":  # a hall and its spire
			on.draw_rect(Rect2(at + Vector2(-r * 0.8, 0), Vector2(r * 1.6, r * 0.7)), colour)
			on.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r * 1.3), at + Vector2(r * 0.35, 0), at + Vector2(-r * 0.35, 0)]), colour)
		_:
			on.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r), at + Vector2(r, 0), at + Vector2(0, r), at + Vector2(-r, 0)]), colour)


static func _outline(on: CanvasItem, corners: Array, colour: Color) -> void:
	var line := PackedVector2Array(corners)
	line.append(corners[0])
	on.draw_polyline(line, colour, 1.6, true)


# The models, each about one unit from its middle to its furthest part.

## A wheel turning round its hub, its rim lit.
static func _station(model: Model, rng: RandomNumberGenerator) -> void:
	var hull := _metal(_hull(rng))
	var windows := _lit(WARM, 1.6)
	_part(model, _ring(0.74, 0.92), hull)
	_part(model, _ring(0.9, 0.95), windows).scale = Vector3(1.0, 0.35, 1.0)
	_part(model, _tube(0.15, 0.8), hull)
	var spokes := rng.randi_range(2, 3)
	for i in spokes:
		var out := Vector3(cos(PI * i / spokes), 0.0, sin(PI * i / spokes)) * 0.8
		_strut(model, -out, out, 0.07, hull)
	for end: float in [-0.43, 0.43]:
		_part(model, _ball(0.07), windows, Vector3(0, end, 0))
	if rng.randf() < 0.5:  # (a second, smaller wheel up the hub)
		_part(model, _ring(0.38, 0.48), hull, Vector3(0, 0.28, 0))
	model.speed = rng.randf_range(0.15, 0.3)


## Somebody else's ship, under way: a long hull, cargo pods down its sides, its engines lit.
static func _ship(model: Model, rng: RandomNumberGenerator) -> void:
	var hull := _metal(_hull(rng))
	var dark := _metal(Color(0.2, 0.21, 0.24))
	var long := rng.randf_range(1.1, 1.4)
	_part(model, _box(Vector3(0.26, 0.24, long)), hull)
	_part(model, _tube(0.17, 0.3, 0.0, 4), hull, Vector3(0, 0, -long / 2.0 - 0.15), Vector3(-90, 45, 0))
	_part(model, _box(Vector3(0.16, 0.05, 0.1)), _lit(WARM, 1.4), Vector3(0, 0.13, -long / 2.0 + 0.12))
	var pods := rng.randi_range(1, 3)
	for i in pods:
		for side: float in [-1.0, 1.0]:
			_part(model, _box(Vector3(0.2, 0.2, 0.24)), dark, Vector3(side * 0.23, 0, -0.15 + (i - (pods - 1) / 2.0) * 0.3))
	_part(model, _box(Vector3(0.44, 0.3, 0.22)), dark, Vector3(0, 0, long / 2.0 - 0.06))
	for side: float in [-1.0, 1.0]:
		_part(model, _tube(0.07, 0.03), _lit(BLUE, 2.5), Vector3(side * 0.12, 0, long / 2.0 + 0.06), Vector3(90, 0, 0))


## A hull broken in two, its ribs bare, pieces drifting; one ember still lit.
static func _wreck(model: Model, rng: RandomNumberGenerator) -> void:
	var hull := _metal(SCORCHED.lerp(_hull(rng), 0.25), 0.9, 0.2)
	_part(model, _box(Vector3(0.34, 0.3, 0.7)), hull, Vector3(-0.05, 0, -0.5), Vector3(10, 15, 0))
	_part(model, _box(Vector3(0.34, 0.3, 0.5)), hull, Vector3(0.14, 0.1, 0.45), Vector3(-20, -30, 25))
	for i in 3:
		_part(model, _ring(0.16, 0.2), hull, Vector3(0.0, 0.0, -0.1 + i * 0.12), Vector3(90 + i * 6, i * 9, 0))
	for i in rng.randi_range(5, 8):
		var at := Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.5, 0.5), rng.randf_range(-0.6, 0.6))
		var size := Vector3(rng.randf_range(0.04, 0.14), rng.randf_range(0.02, 0.08), rng.randf_range(0.04, 0.16))
		_part(model, _box(size), hull, at, Vector3(rng.randf() * 360.0, rng.randf() * 360.0, 0))
	model.lamp = _lit(RED, 1.0)
	model.lamp_energy = 1.2
	model.flashes = false
	_part(model, _ball(0.04), model.lamp, Vector3(0.0, 0.05, -0.16))
	model.axis = Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(0.2, 1)).normalized()
	model.speed = 0.08


## A tall dark stone, bands of light round it.
static func _obelisk(model: Model, rng: RandomNumberGenerator) -> void:
	var stone := _metal(Color(0.1, 0.1, 0.13), 0.3, 0.4)
	var glow := _lit(Color.html(STRANGE[rng.randi_range(0, STRANGE.size() - 1)]), 2.0)
	_part(model, _tube(0.2, 1.5, 0.11, 4), stone)
	_part(model, _tube(0.11, 0.22, 0.0, 4), stone, Vector3(0, 0.86, 0))
	for i in rng.randi_range(2, 4):
		var up := -0.5 + i * 0.32
		var wide := lerpf(0.2, 0.11, (up + 0.75) / 1.5) + 0.006
		_part(model, _tube(wide, 0.025, wide, 4), glow, Vector3(0, up, 0))
	model.lamp = glow
	model.flashes = false
	model.speed = 0.1


## A small caged lamp on a mast, flashing.
static func _beacon(model: Model, rng: RandomNumberGenerator) -> void:
	var hull := _metal(_hull(rng))
	_part(model, _ball(0.2), hull)
	for turned: Vector3 in [Vector3.ZERO, Vector3(90, 0, 0), Vector3(0, 0, 90)]:
		_part(model, _ring(0.3, 0.33), hull, Vector3.ZERO, turned)
	_part(model, _tube(0.025, 1.6), hull)
	model.lamp = _lit(BLUE if rng.randf() < 0.5 else RED, 3.0)
	model.lamp_energy = 4.0
	for end: float in [-0.86, 0.86]:
		_part(model, _ball(0.11), model.lamp, Vector3(0, end, 0))
	model.speed = 0.3


## An open frame with a half-built hull inside it, work lights at its corners.
static func _shipyard(model: Model, rng: RandomNumberGenerator) -> void:
	var frame := _metal(Color(0.62, 0.5, 0.24), 0.7, 0.4)
	var hull := _metal(_hull(rng))
	var half := Vector3(0.5, 0.35, 0.75)
	for a: float in [-1.0, 1.0]:
		for b: float in [-1.0, 1.0]:
			_strut(model, Vector3(a * half.x, b * half.y, -half.z), Vector3(a * half.x, b * half.y, half.z), 0.05, frame)
			_strut(model, Vector3(a * half.x, -half.y, b * half.z), Vector3(a * half.x, half.y, b * half.z), 0.05, frame)
			_strut(model, Vector3(-half.x, a * half.y, b * half.z), Vector3(half.x, a * half.y, b * half.z), 0.05, frame)
			_part(model, _ball(0.05), _lit(WARM, 2.5), Vector3(a * half.x, half.y, b * half.z))
	var done := rng.randf_range(0.4, 0.75)  # how much of the hull's plated
	var plated := CapsuleMesh.new()
	plated.radius = 0.17
	plated.height = 1.1 * done + 0.2
	_part(model, plated, hull, Vector3(0, 0, -0.55 + (1.1 * done) / 2.0), Vector3(90, 0, 0))
	var ribs := 4
	for i in ribs:
		var z := lerpf(-0.55 + 1.1 * done + 0.08, 0.55, float(i) / (ribs - 1))
		_part(model, _ring(0.14, 0.17), frame, Vector3(0, 0, z), Vector3(90, 0, 0))
	_strut(model, Vector3(half.x, half.y, 0.2), Vector3(0.1, 0.2, 0.2), 0.04, frame)  # (a crane's arm)
	model.speed = 0.03


## A rock with a rig bolted on: a platform, a tower, a drill, tanks.
static func _mining_rig(model: Model, rng: RandomNumberGenerator) -> void:
	var hull := _metal(_hull(rng))
	_rock(model, 0.6, Vector3(1.0, 0.75, 0.9), Vector3(0, -0.25, 0), rng)
	_part(model, _box(Vector3(0.5, 0.06, 0.5)), hull, Vector3(0, 0.22, 0))
	_part(model, _tube(0.12, 0.6, 0.04, 4), hull, Vector3(0, 0.55, 0))
	_part(model, _tube(0.035, 0.6), _metal(Color(0.2, 0.2, 0.22)), Vector3(0, 0.05, 0))
	for side: float in [-1.0, 1.0]:
		_part(model, _ball(0.1), _metal(Color(0.7, 0.45, 0.2)), Vector3(side * 0.17, 0.33, 0.14))
	_strut(model, Vector3(0, 0.5, 0), Vector3(0.45, 0.32, -0.1), 0.035, hull)
	model.lamp = _lit(RED, 2.0)
	model.lamp_energy = 3.0
	_part(model, _ball(0.045), model.lamp, Vector3(0, 0.88, 0))
	_part(model, _ball(0.04), _lit(WARM, 2.0), Vector3(0.45, 0.3, -0.1))
	model.speed = 0.05


## A dish, a body and two wide panels.
static func _relay(model: Model, rng: RandomNumberGenerator) -> void:
	var hull := _metal(_hull(rng))
	var panel := _metal(Color(0.1, 0.16, 0.38), 0.25, 0.7)
	_part(model, _box(Vector3(0.28, 0.28, 0.4)), hull)
	_part(model, _tube(0.05, 0.22, 0.45), hull, Vector3(0, 0, -0.31), Vector3(-90, 0, 0))
	_part(model, _tube(0.015, 0.3), hull, Vector3(0, 0, -0.5), Vector3(-90, 0, 0))
	_part(model, _ball(0.04), _lit(BLUE, 2.5), Vector3(0, 0, -0.66))
	for side: float in [-1.0, 1.0]:
		_strut(model, Vector3(side * 0.14, 0, 0), Vector3(side * 0.28, 0, 0), 0.03, hull)
		_part(model, _box(Vector3(0.66, 0.015, 0.3)), panel, Vector3(side * 0.6, 0, 0), Vector3(0, 0, rng.randf_range(-12, 12)))


## Seven six-sided mirrors on a truss, turned to the star and bright with it.
static func _mirrors(model: Model, rng: RandomNumberGenerator, star: Color) -> void:
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.85, 0.9, 1.0)
	glass.metallic = 0.85
	glass.roughness = 0.08
	glass.emission_enabled = true
	glass.emission = star
	glass.emission_energy_multiplier = 0.35
	var hull := _metal(_hull(rng))
	var spots := [Vector3.ZERO]
	for i in 6:
		spots.append(Vector3(cos(TAU * i / 6.0), sin(TAU * i / 6.0), 0.0) * 0.56)
	for spot: Vector3 in spots:
		var lean := Vector3(90 + spot.y * 14.0 + rng.randf_range(-3, 3), 0, -spot.x * 14.0 + rng.randf_range(-3, 3))  # (each tipped inwards a little)
		_part(model, _tube(0.3, 0.02, 0.3, 6), glass, spot, lean)
		_strut(model, spot + Vector3(0, 0, 0.02), Vector3(0, 0, 0.3), 0.025, hull)
	_part(model, _box(Vector3(0.16, 0.16, 0.2)), hull, Vector3(0, 0, 0.36))
	_part(model, _ball(0.035), _lit(WARM, 2.0), Vector3(0, 0.1, 0.4))


## Round pods on arms from a middle one, an aerial, lit windows.
static func _outpost(model: Model, rng: RandomNumberGenerator) -> void:
	var hull := _metal(_hull(rng).lerp(Color.WHITE, 0.3))
	var windows := _lit(WARM, 1.8)
	_part(model, _ball(0.3), hull)
	var arms := rng.randi_range(3, 5)
	for i in arms:
		var out := Vector3(cos(TAU * i / arms), 0.0, sin(TAU * i / arms))
		_strut(model, out * 0.25, out * 0.62, 0.1, hull)
		_part(model, _ball(rng.randf_range(0.17, 0.25)), hull, out * 0.72)
		_part(model, _ball(0.04), windows, out * 0.72 + Vector3(0, 0.2, 0))
	_part(model, _ring(0.28, 0.33), windows).scale = Vector3(1.0, 0.3, 1.0)
	_part(model, _tube(0.015, 0.6), hull, Vector3(0, 0.55, 0))
	_part(model, _tube(0.02, 0.08, 0.16), hull, Vector3(0.1, 0.5, 0), Vector3(0, 0, -40))
	model.speed = 0.1


## Many dead hulks, adrift at every angle, none lit.
static func _graveyard(model: Model, rng: RandomNumberGenerator) -> void:
	for i in rng.randi_range(5, 7):
		var hull := _metal(SCORCHED.lerp(_hull(rng), rng.randf_range(0.15, 0.55)), 0.9, 0.2)
		var hulk := Node3D.new()
		hulk.position = Vector3(rng.randf_range(-0.62, 0.62), rng.randf_range(-0.4, 0.4), rng.randf_range(-0.62, 0.62))
		hulk.rotation = Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU)
		model.add_child(hulk)
		var long := rng.randf_range(0.25, 0.5)
		_part(hulk, _box(Vector3(0.12, 0.1, long)), hull)
		_part(hulk, _tube(0.07, 0.12, 0.0, 4), hull, Vector3(0, 0, -long / 2.0 - 0.06), Vector3(-90, 45, 0))
		if rng.randf() < 0.6:
			_part(hulk, _box(Vector3(0.34, 0.02, 0.12)), hull, Vector3(0, 0, long * 0.2), Vector3(0, 0, rng.randf_range(-25, 25)))
	model.axis = Vector3(rng.randf_range(-1, 1), 1.0, rng.randf_range(-1, 1)).normalized()
	model.speed = 0.03


## Two points base to base, glowing from inside and swelling slowly, thin rings round it at odd angles.
static func _artefact(model: Model, rng: RandomNumberGenerator) -> void:
	var colour := Color.html(STRANGE[rng.randi_range(0, STRANGE.size() - 1)])
	var body := _lit(colour, 0.5)
	body.albedo_color = colour.darkened(0.5)  # (its glow kept low, so its faces still take the star's light)
	body.metallic = 0.4
	body.roughness = 0.2
	_part(model, _tube(0.38, 0.55, 0.0, 4), body, Vector3(0, 0.275, 0))
	_part(model, _tube(0.0, 0.55, 0.38, 4), body, Vector3(0, -0.275, 0))
	var dark := _lit(colour, 0.35)
	dark.albedo_color = Color(0.3, 0.3, 0.36)
	_part(model, _ring(0.68, 0.73), dark, Vector3.ZERO, Vector3(rng.randf_range(20, 70), 0, rng.randf_range(-30, 30)))
	_part(model, _ring(0.86, 0.91), dark, Vector3.ZERO, Vector3(rng.randf_range(-70, -20), 0, rng.randf_range(60, 120)))
	model.lamp = body
	model.lamp_energy = 0.55
	model.flashes = false
	model.axis = Vector3(rng.randf_range(-0.6, 0.6), 1.0, rng.randf_range(-0.6, 0.6)).normalized()
	model.speed = 0.35


## A sealed, banded drum, green lights round its middle, a hatch on top.
static func _vault(model: Model, rng: RandomNumberGenerator) -> void:
	var shell := _metal(_hull(rng).lerp(Color(0.8, 0.84, 0.76), 0.6), 0.7, 0.3)
	var band := _metal(Color(0.25, 0.27, 0.26))
	var drum := CapsuleMesh.new()
	drum.radius = 0.42
	drum.height = 1.5
	_part(model, drum, shell)
	for up: float in [-0.33, 0.0, 0.33]:
		_part(model, _ring(0.4, 0.47), band, Vector3(0, up, 0)).scale = Vector3(1.0, 0.6, 1.0)
	var lights := _lit(GREEN, 2.2)
	for i in 8:
		_part(model, _ball(0.03), lights, Vector3(cos(TAU * i / 8.0) * 0.425, 0.16, sin(TAU * i / 8.0) * 0.425))
	_part(model, _tube(0.14, 0.16), band, Vector3(0, 0.78, 0))
	model.speed = 0.12


## A wide square of foil on crossed booms, turned to the star, its small cargo hung behind.
static func _sail(model: Model, star: Color) -> void:
	var foil := StandardMaterial3D.new()
	foil.albedo_color = Color(0.95, 0.8, 0.45)
	foil.metallic = 0.85
	foil.roughness = 0.25
	foil.emission_enabled = true
	foil.emission = star.lerp(foil.albedo_color, 0.5)
	foil.emission_energy_multiplier = 0.3
	foil.cull_mode = BaseMaterial3D.CULL_DISABLED
	var hull := _metal(Color(0.3, 0.3, 0.33))
	_part(model, _box(Vector3(1.3, 1.3, 0.006)), foil)
	_strut(model, Vector3(-0.65, -0.65, 0.012), Vector3(0.65, 0.65, 0.012), 0.022, hull)
	_strut(model, Vector3(-0.65, 0.65, 0.012), Vector3(0.65, -0.65, 0.012), 0.022, hull)
	_strut(model, Vector3.ZERO, Vector3(0, 0, 0.3), 0.02, hull)
	_part(model, _box(Vector3(0.1, 0.1, 0.16)), hull, Vector3(0, 0, 0.34))
	_part(model, _ball(0.025), _lit(BLUE, 2.0), Vector3(0, 0.07, 0.38))


## A banded tower with a lamp room at its top, two beams sweeping round.
static func _lighthouse(model: Model, rng: RandomNumberGenerator) -> void:
	var white := _metal(Color(0.85, 0.84, 0.8), 0.8, 0.1)
	var stripe := _metal(Color(0.65, 0.16, 0.12) if rng.randf() < 0.6 else Color(0.14, 0.2, 0.42), 0.8, 0.1)
	var lamp := _lit(Color(1.0, 0.95, 0.8), 4.0)
	_part(model, _tube(0.2, 1.2, 0.14), white, Vector3(0, -0.15, 0))
	for up: float in [-0.5, -0.1, 0.25]:
		var wide := lerpf(0.2, 0.14, (up + 0.75) / 1.2) + 0.004
		_part(model, _tube(wide, 0.16, wide - 0.008), stripe, Vector3(0, up, 0))
	_part(model, _tube(0.28, 0.1), _metal(ROCK, 1.0, 0.0), Vector3(0, -0.8, 0))
	_part(model, _tube(0.22, 0.04), stripe, Vector3(0, 0.46, 0))
	_part(model, _tube(0.11, 0.16), lamp, Vector3(0, 0.56, 0))
	_part(model, _tube(0.15, 0.14, 0.0), stripe, Vector3(0, 0.71, 0))
	var light := StandardMaterial3D.new()
	light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	light.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	light.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	light.cull_mode = BaseMaterial3D.CULL_DISABLED
	light.albedo_color = Color(1.0, 0.95, 0.8, 0.16)
	for side: float in [-1.0, 1.0]:
		var beam := _part(model, _tube(0.03, 1.5, 0.2), light, Vector3(side * 0.85, 0.56, 0), Vector3(0, 0, -90.0 * side))
		beam.name = "Beam" if side < 0.0 else "Beam2"
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.speed = 0.5


## A hall and spires built onto a rock, a few windows warm.
static func _monastery(model: Model, rng: RandomNumberGenerator) -> void:
	var stone := _metal(Color(0.7, 0.66, 0.58), 0.95, 0.0)
	var roof := _metal(Color(0.34, 0.24, 0.2), 0.9, 0.0)
	var windows := _lit(WARM, 2.0)
	_rock(model, 0.55, Vector3(1.25, 0.5, 1.0), Vector3(0, -0.4, 0), rng)
	_part(model, _box(Vector3(0.6, 0.22, 0.4)), stone, Vector3(0, -0.08, 0))
	_part(model, _tube(0.3, 0.16, 0.0, 4), roof, Vector3(0, 0.11, 0)).scale = Vector3(1.4, 1.0, 0.95)
	for i in 4:
		_part(model, _box(Vector3(0.04, 0.07, 0.01)), windows, Vector3(-0.21 + i * 0.14, -0.07, 0.203))
	var spires := [[Vector3(0.36, 0, -0.05), 0.85]]
	for i in rng.randi_range(1, 3):
		spires.append([Vector3(rng.randf_range(-0.45, 0.2), 0, rng.randf_range(-0.3, 0.3)), rng.randf_range(0.35, 0.6)])
	for spire: Array in spires:
		var foot: Vector3 = spire[0]
		var tall: float = spire[1]
		_part(model, _tube(0.065, tall, 0.055, 6), stone, foot + Vector3(0, -0.2 + tall / 2.0, 0))
		_part(model, _tube(0.085, 0.2, 0.0, 6), roof, foot + Vector3(0, -0.2 + tall + 0.1, 0))
		_part(model, _ball(0.025), windows, foot + Vector3(0, -0.2 + tall * 0.8, 0.065))
	_part(model, _ball(0.15), stone, Vector3(-0.12, 0.05, -0.1))
	model.speed = 0.04


## A kind code has no model for: the plain glowing marker, on its point.
static func _marker(model: Model) -> void:
	_part(model, _box(Vector3.ONE * 1.2), _lit(Style.ACCENT, 0.8), Vector3.ZERO, Vector3(45, 0, 45))


# The shapes and what they're made of.

static func _part(into: Node3D, mesh: PrimitiveMesh, look: Material, at := Vector3.ZERO, turned := Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = look
	part.position = at
	part.rotation_degrees = turned
	into.add_child(part)
	return part


## A square bar from one point to another.
static func _strut(into: Node3D, from: Vector3, to: Vector3, thick: float, look: Material) -> void:
	var along := to - from
	var part := _part(into, _box(Vector3(thick, thick, along.length())), look, (from + to) / 2.0)
	part.basis = Basis.looking_at(along, Vector3.UP if absf(along.normalized().dot(Vector3.UP)) < 0.95 else Vector3.RIGHT)


## A lump of rock: a rough ball, squashed.
static func _rock(into: Node3D, radius: float, squash: Vector3, at: Vector3, rng: RandomNumberGenerator) -> void:
	var ball := _ball(radius, 7)
	var part := _part(into, ball, _metal(ROCK.lerp(Color(0.5, 0.42, 0.36), rng.randf()), 1.0, 0.0), at, Vector3(rng.randf() * 40.0, rng.randf() * 360.0, 0))
	part.scale = squash


static func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh


## A tube standing on its end; top narrower (or 0, a point) for a taper; sides 4 for a square one.
static func _tube(radius: float, height: float, top := -1.0, sides := 16) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top < 0.0 else top
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return mesh


static func _ball(radius: float, sides := 16) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = sides
	mesh.rings = maxi(int(sides / 2.0), 3)
	return mesh


## A ring lying flat (round the up axis).
static func _ring(inner: float, outer: float) -> TorusMesh:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 32
	mesh.ring_segments = 8
	return mesh


## Metal (or stone: shine 0), with a trace of its own light so its dark side still shows against the sky.
static func _metal(colour: Color, rough := 0.55, shine := 0.5) -> StandardMaterial3D:
	var look := StandardMaterial3D.new()
	look.albedo_color = colour
	look.roughness = rough
	look.metallic = shine
	look.emission_enabled = true
	look.emission = colour
	look.emission_energy_multiplier = 0.06
	return look


## Something giving its own light: a window, a lamp, an engine.
static func _lit(colour: Color, energy: float) -> StandardMaterial3D:
	var look := StandardMaterial3D.new()
	look.albedo_color = colour
	look.emission_enabled = true
	look.emission = colour
	look.emission_energy_multiplier = energy
	return look


static func _hull(rng: RandomNumberGenerator) -> Color:
	return Color.html(HULLS[rng.randi_range(0, HULLS.size() - 1)])
