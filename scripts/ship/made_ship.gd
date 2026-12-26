extends Node3D
# gdlint: disable=max-line-length
## The player's ship as made in the yard (concept: "The yard", third stage): its model read from a GLB
## file (Shaper.load_model), fitted to the ship's length and centred, wearing a look drawn by code
## (ship_looks.gd: a finish, a wear and a glow; golden rule 3: the AI paints and shapes, code dresses),
## and moving as picked (ship_moves.gd): a hover, banking into turns or a swimming sway, its engines'
## glow at its back and its lights, at places measured on the mesh (rule 3: found, not guessed: its back
## the +Z end, as the shape server turns the nose to -Z; its widest points; its top).
## Offers the default ship's calls (set_thrust, thrust), so flying it is the same; it banks by itself
## from how fast it's turning, wherever it's flown (showing: a lean back and forth on a loop, for the
## yard, where it doesn't turn).
## Made with no file yet (launched before its whole shape's done), it shows the default ship as a pale
## outline (rule 2: something there, plainly not their ship yet); swap() puts the whole model in its place.

const Shaper = preload("res://scripts/ai/shaper.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const ShipLooks = preload("res://scripts/ship/ship_looks.gd")
const ShipMoves = preload("res://scripts/ship/ship_moves.gd")
const EXHAUST := preload("res://shaders/exhaust.gdshader")
const FLARE := preload("res://shaders/flare.gdshader")

## How long the ship is made, nose to tail, whatever size the model came.
const LENGTH := 3.4
## How deep a slice of the model counts as its back (a share of its length).
const BACK_SLICE := 0.08
## How near a placed engine looks for hull to sit on (a share of the ship's length).
const ENGINE_REACH := 0.12

## The model file shown, the look it wears and how it moves.
var path := ""
var look := ShipLooks.PLAIN
var moves := ShipMoves.PLAIN
## Leans back and forth on a loop, as if turning (the yard: it shows how it banks without flying).
var showing := false
## Where code found its back, its widest points, its top and its nose, in the ship's own space (after fitting).
var back := Vector3.ZERO
var back_size := 0.0
var left := Vector3.ZERO
var right := Vector3.ZERO
var top := Vector3.ZERO
var nose := Vector3.ZERO
## What moves: the model and everything on it, bobbed, banked and swayed together.
var pivot: Node3D
## Its engine (at its measured back), in its style: plumes, rings or sparks, a flare at the nozzle and a
## light on the hull; null with no engines.
var engine_glow: Node3D
var lamps: Array[MeshInstance3D] = []
## Its searchlight's beam (a spot and a faint cone, sweeping), null with none.
var searchlight: Node3D
var _model: Node3D
## The player's turn of it, degrees about its up (ShipMoves.placed), as fitted.
var _turn := 0
## Every corner of the model, in the ship's own space, and the box they fill (measured).
var _points := PackedVector3Array()
var _extent := AABB()
var _thrust := 0.0
var _clock := 0.0
var _roll := 0.0
var _last_forward := Vector3.ZERO
## The engine's style (ShipMoves.STYLES) and what it's drawn with: its plumes, the rings running back, the
## flare at the nozzle and the sparks (null with none).
var _style: Dictionary = ShipMoves.STYLES["plume"]
var _plumes: Array[MeshInstance3D] = []
var _rings: Array[MeshInstance3D] = []
var _core: MeshInstance3D
var _sparks: GPUParticles3D
var _engine_light: OmniLight3D
var _beacon_light: OmniLight3D
## Its lights' brightness (1 as it always was) and how fast they blink (1 as always; 0 steady).
var _lamp_bright := 1.0
var _lamp_rate := 1.0


func _init(model_path: String = "", wearing: String = ShipLooks.PLAIN, moving: String = ShipMoves.PLAIN) -> void:
	name = "Ship"
	look = wearing
	moves = moving
	_turn = int(ShipMoves.placed(moves)["turn"])
	pivot = Node3D.new()
	pivot.name = "Pivot"
	add_child(pivot)
	if model_path != "":
		swap(model_path)
	if _model == null:
		var waiting := GenericShip.new()
		waiting.outline(true)
		_model = waiting
		_model.name = "Waiting"
		pivot.add_child(_model)


## Shows the model in this file (in place of the outline, or of an older journey's rough shape). False if
## it can't be read: the ship keeps what it had.
func swap(model_path: String) -> bool:
	var model := Shaper.load_model(model_path)
	if model == null:
		return false
	if _model != null:
		pivot.remove_child(_model)
		_model.free()
	_model = model
	_model.name = "Model"
	pivot.add_child(_model)
	_fit()
	path = model_path
	_measure()
	wear(look)
	move(moves)
	return true


## Dresses the model in a look (ship_looks.gd).
func wear(wearing: String) -> void:
	look = wearing
	if _model == null or path == "":
		return  # (the outline waiting for the shape keeps its pale look)
	for mesh: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = ShipLooks.material(mesh.get_active_material(0), look, mesh.get_aabb(), ShipLooks.accent_of(mesh.mesh))


## Moves as picked (ship_moves.gd): its engine and its lights put on where they were measured.
func move(moving: String) -> void:
	moves = moving
	for lamp in lamps:
		lamp.free()
	lamps.clear()
	_beacon_light = null
	if searchlight != null:
		searchlight.free()
		searchlight = null
	if engine_glow != null:
		engine_glow.free()
		engine_glow = null
	if _model == null or path == "":
		return
	var chosen := ShipMoves.placed(moves)
	if int(chosen["turn"]) != _turn:  # (faced another way: fitted and measured afresh, its back the new +Z end)
		_turn = int(chosen["turn"])
		_fit()
		_measure()
	var picked := ShipMoves.read(moves)
	if picked["engines"] != "none":
		_engine(ShipMoves.engine_colour(picked["engines"]), ShipMoves.STYLES[picked["style"]])
	var lit := ShipMoves.lamps(picked["lights"])
	var on: Dictionary = lit["on"]
	_lamp_bright = float(lit["bright"]) * 2.0
	_lamp_rate = 0.0 if lit["blink"] < 0.05 else pow(4.0, float(lit["blink"]) - 0.5)  # (half as fast to twice; steady at the bottom)
	if on.has("running"):
		var own := str(on["running"])
		lamps.append(_lamp("LampLeft", left, ShipMoves.lamp_colour("running", own)))
		lamps.append(_lamp("LampRight", right, ShipMoves.GREEN if own == "" else ShipMoves.lamp_colour("running", own)))
	if on.has("beacon"):
		var colour := ShipMoves.lamp_colour("beacon", str(on["beacon"]))
		var beacon := _lamp("Beacon", top, colour)
		_beacon_light = OmniLight3D.new()
		_beacon_light.light_color = colour
		_beacon_light.omni_range = LENGTH * 0.7
		_beacon_light.position = Vector3.UP * LENGTH * 0.04
		beacon.add_child(_beacon_light)  # (lights the hull round it as it pulses)
		lamps.append(beacon)
	if on.has("search"):
		var colour := ShipMoves.lamp_colour("search", str(on["search"]))
		lamps.append(_lamp("Search", nose, colour))
		_searchlight(colour)
	_show_thrust()


func set_thrust(amount: float) -> void:
	_thrust = clampf(amount, 0.0, 1.0)
	_show_thrust()


func thrust() -> float:
	return _thrust


## How long the model is, nose to tail, as fitted (0 with none).
func length() -> float:
	if _model == null:
		return 0.0
	return _extent.size.z if not _points.is_empty() else _bounds().size.z * _model.scale.z


func _process(delta: float) -> void:
	_clock += delta
	var how: Dictionary = ShipMoves.flying(ShipMoves.read(moves)["flies"])
	var turning := 0.0  # (how fast it's turning, radians a second, left positive)
	var forward := -global_transform.basis.z
	if _last_forward != Vector3.ZERO and delta > 0.0:
		turning = _last_forward.signed_angle_to(forward, Vector3.UP) / delta
	_last_forward = forward
	if showing:
		turning = sin(_clock * 0.6) * 0.8
	var lean := clampf(turning * 0.6, -1.0, 1.0) * float(how["bank"])
	_roll = lerpf(_roll, lean, clampf(float(how["lean"]) * delta, 0.0, 1.0))
	var sway := sin(_clock * 1.6) * float(how["sway"])
	pivot.position = Vector3.UP * sin(_clock * TAU * float(how["bob_speed"]) * 0.5) * float(how["bob"]) * LENGTH * 0.3
	pivot.basis = Basis(Vector3.UP, sway) * Basis(Vector3.BACK, _roll)
	var beats := _clock * _lamp_rate
	for lamp in lamps:
		var on := 1.0  # (steady with the blink slider at the bottom, and the searchlight always)
		if lamp.name == "Beacon":
			if _lamp_rate > 0.0:
				on = pow(0.5 + 0.5 * sin(beats * 2.4), 3.0)  # (a slow pulse, dark between)
			if _beacon_light != null:
				_beacon_light.light_energy = 2.5 * on * _lamp_bright
		elif lamp.name == "Search":
			on = 0.6
		elif _lamp_rate > 0.0:
			var beat := fmod(beats + (0.4 if lamp.name == "LampRight" else 0.0), 1.6)
			on = 1.0 if beat < 0.07 or (beat > 0.2 and beat < 0.27) else 0.0  # (a double flash, the two out of step)
		var size := LENGTH * (0.05 + 0.13 * on) * lerpf(0.7, 1.0, minf(_lamp_bright, 1.0)) * maxf(1.0, sqrt(_lamp_bright))
		lamp.scale = Vector3.ONE * size
		(lamp.material_override as ShaderMaterial).set_shader_parameter("energy", (0.35 + 2.5 * on) * _lamp_bright)
	if searchlight != null:
		searchlight.rotation.y = sin(_clock * 0.5) * 0.35  # (sweeping slowly ahead)
	if engine_glow != null:
		_show_thrust()


## The engine brighter, longer and faster with thrust, with a flicker, each style in its own way.
func _show_thrust() -> void:
	if engine_glow == null:
		return
	var flicker := 1.0 + 0.1 * sin(_clock * 31.0) * sin(_clock * 17.0) * (0.3 + _thrust)
	var wide := maxf(back_size, 0.15) * 0.5
	var jet := wide * float(_style["wide"])
	var long := wide * (2.0 + 7.0 * _thrust) * flicker * float(_style["long"])
	for i in _plumes.size():
		var across := (float(i) - (_plumes.size() - 1) * 0.5) * wide * 1.3  # (side by side across its back)
		_plumes[i].transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0) * Basis.from_scale(Vector3(jet, long, jet)), Vector3(across, 0.0, long * 0.5))
		(_plumes[i].material_override as ShaderMaterial).set_shader_parameter("power", _thrust)
	var reach := wide * (5.0 + 6.0 * _thrust)  # (how far the rings run before they're gone)
	for i in _rings.size():
		var along := fposmod(float(i) / _rings.size() + _clock * (0.25 + 1.1 * _thrust), 1.0)
		_rings[i].transform = Transform3D(Basis(Vector3.RIGHT, PI / 2.0) * Basis.from_scale(Vector3.ONE * wide * (1.0 + 0.8 * along)), Vector3.BACK * reach * along)
		(_rings[i].material_override as StandardMaterial3D).albedo_color.a = (1.0 - along) * (0.35 + 0.65 * _thrust)
	var swell := float(_style["flare"])
	_core.scale = Vector3.ONE * wide * (2.6 + 1.5 * _thrust) * flicker * swell
	(_core.material_override as ShaderMaterial).set_shader_parameter("energy", (1.0 + 2.0 * _thrust) * flicker)
	_engine_light.light_energy = (0.6 + 2.4 * _thrust) * flicker
	if _sparks != null:
		_sparks.amount_ratio = 0.25 + 0.75 * _thrust
		(_sparks.process_material as ParticleProcessMaterial).initial_velocity_min = LENGTH * (0.4 + 1.2 * _thrust)
		(_sparks.process_material as ParticleProcessMaterial).initial_velocity_max = LENGTH * (0.6 + 1.6 * _thrust)


## Its engine at its back, in this colour and style (ShipMoves.STYLES): plumes side by side, rings running
## back, sparks, a flare at the nozzle and a light on the hull, as the style has them.
func _engine(colour: Color, style: Dictionary) -> void:
	_style = style
	_plumes.clear()
	_rings.clear()
	_sparks = null
	engine_glow = Node3D.new()
	engine_glow.name = "Engine"
	engine_glow.position = engine_at(ShipMoves.placed(moves))
	pivot.add_child(engine_glow)
	var wide := maxf(back_size, 0.15) * 0.5
	for i in int(style["jets"]):
		var plume := MeshInstance3D.new()
		plume.name = "Plume%d" % (i + 1)
		var cone := CylinderMesh.new()
		cone.top_radius = 1.0
		cone.bottom_radius = 0.25
		cone.height = 1.0
		cone.cap_top = false
		cone.cap_bottom = false
		plume.mesh = cone
		plume.material_override = _shaded(EXHAUST, {"tint": colour})
		engine_glow.add_child(plume)
		_plumes.append(plume)
	for i in int(style["rings"]):
		var ring := MeshInstance3D.new()
		ring.name = "Ring%d" % (i + 1)
		var hoop := TorusMesh.new()
		hoop.inner_radius = 0.82
		hoop.outer_radius = 1.0
		hoop.rings = 32
		hoop.ring_segments = 8
		ring.mesh = hoop
		var lit := StandardMaterial3D.new()
		lit.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lit.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		lit.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		lit.cull_mode = BaseMaterial3D.CULL_DISABLED
		lit.albedo_color = colour.lerp(Color.WHITE, 0.25)
		ring.material_override = lit
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		engine_glow.add_child(ring)
		_rings.append(ring)
	_core = _flare("Core", colour)
	engine_glow.add_child(_core)
	_engine_light = OmniLight3D.new()
	_engine_light.name = "EngineLight"
	_engine_light.light_color = colour
	_engine_light.omni_range = wide * 8.0
	_engine_light.position = Vector3.BACK * wide
	engine_glow.add_child(_engine_light)
	if int(style["sparks"]) == 0:
		return
	_sparks = GPUParticles3D.new()
	_sparks.name = "Sparks"
	_sparks.amount = int(style["sparks"])
	_sparks.lifetime = float(style["lasts"])
	_sparks.local_coords = false  # (left behind as it flies)
	var how := ParticleProcessMaterial.new()
	how.direction = Vector3.BACK
	how.spread = 7.0 if int(style["jets"]) > 0 else 14.0
	how.gravity = Vector3.ZERO
	how.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	how.emission_sphere_radius = wide * (0.6 if int(style["jets"]) < 2 else 1.1)
	how.scale_min = 0.5
	how.scale_max = 1.0
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	how.color_ramp = ramp
	_sparks.process_material = how
	var speck := QuadMesh.new()
	speck.size = Vector2.ONE * wide * 0.5
	speck.material = _shaded(FLARE, {"tint": colour, "energy": 1.5, "streaks": 0.0})
	_sparks.draw_pass_1 = speck
	engine_glow.add_child(_sparks)


## Where its engines sit: at its measured back, or where the player's put them (ShipMoves.placed): across its
## width and up its height, on the hull's rearmost point near there (the ship's middle if there's no hull near:
## the hole of a ring).
func engine_at(chosen: Dictionary) -> Vector3:
	if not chosen.get("placed", false) or _points.is_empty():
		return back
	var middle := _extent.get_center()
	var at := Vector2(middle.x + float(chosen["across"]) * _extent.size.x * 0.5, middle.y + float(chosen["up"]) * _extent.size.y * 0.5)
	var reach := LENGTH * ENGINE_REACH
	var far := -INF
	for p in _points:
		if p.z > far and Vector2(p.x, p.y).distance_to(at) < reach:
			far = p.z
	return Vector3(at.x, at.y, far if far > -INF else middle.z)


## Where its back, widest points and top are, from its corners (rule 3: measured on the mesh).
func _measure() -> void:
	var points := PackedVector3Array()
	for mesh: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		var into := _model.transform * _local(mesh)
		for face_point in mesh.mesh.get_faces():
			points.append(into * face_point)
	_points = points
	if points.is_empty():
		return
	_extent = AABB(points[0], Vector3.ZERO)
	for p in points:
		_extent = _extent.expand(p)
	var far := -INF
	var near := INF
	var low_x := INF
	var high_x := -INF
	var high_y := -INF
	for p in points:
		far = maxf(far, p.z)
		near = minf(near, p.z)
	var depth := LENGTH * BACK_SLICE
	var sum := Vector3.ZERO
	var count := 0
	var front := Vector3.ZERO
	var front_count := 0
	var reach := AABB()
	for p in points:
		if p.z > far - depth:
			sum += p
			reach = AABB(p, Vector3.ZERO) if count == 0 else reach.expand(p)
			count += 1
		if p.z < near + depth:
			front += p
			front_count += 1
		if p.x < low_x:
			low_x = p.x
			left = p
		if p.x > high_x:
			high_x = p.x
			right = p
		if p.y > high_y:
			high_y = p.y
			top = p
	back = Vector3(sum.x / count, sum.y / count, far)
	nose = Vector3(front.x / front_count, front.y / front_count, near)
	back_size = minf(reach.size.x, reach.size.y) * 0.6


## Its searchlight at its nose: a spot that lights what's ahead and a faint cone of beam, in this colour.
func _searchlight(colour: Color) -> void:
	searchlight = Node3D.new()
	searchlight.name = "Searchlight"
	searchlight.position = nose
	pivot.add_child(searchlight)
	var spot := SpotLight3D.new()
	spot.name = "Spot"
	spot.light_color = colour
	spot.light_energy = 4.0 * _lamp_bright
	spot.spot_range = LENGTH * 8.0
	spot.spot_angle = 16.0
	searchlight.add_child(spot)  # (a spot shines along its own -Z: ahead)
	var beam := MeshInstance3D.new()
	beam.name = "Beam"
	var cone := CylinderMesh.new()
	cone.top_radius = 0.03
	cone.bottom_radius = 1.0
	cone.height = 1.0
	cone.cap_top = false
	cone.cap_bottom = false
	beam.mesh = cone
	var long := LENGTH * 2.2
	beam.transform = Transform3D(Basis(Vector3.RIGHT, PI / 2.0) * Basis.from_scale(Vector3(long * 0.28, long, long * 0.28)), Vector3.FORWARD * long * 0.5)
	var faint := StandardMaterial3D.new()
	faint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	faint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	faint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	faint.cull_mode = BaseMaterial3D.CULL_DISABLED
	faint.albedo_color = Color(colour, 0.05 * minf(_lamp_bright, 2.0))
	beam.material_override = faint
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	searchlight.add_child(beam)


func _lamp(called: String, at: Vector3, colour: Color) -> MeshInstance3D:
	var lamp := _flare(called, colour)
	lamp.position = at
	pivot.add_child(lamp)
	return lamp


## A flare in this colour (flare.gdshader: always facing the camera).
static func _flare(called: String, colour: Color) -> MeshInstance3D:
	var flare := MeshInstance3D.new()
	flare.name = called
	flare.mesh = QuadMesh.new()
	flare.material_override = _shaded(FLARE, {"tint": colour})
	return flare


static func _shaded(shader: Shader, told: Dictionary) -> ShaderMaterial:
	var made := ShaderMaterial.new()
	made.shader = shader
	for key: String in told:
		made.set_shader_parameter(key, told[key])
	return made


## Scales the model so its longest side is the ship's length, and centres it.
func _fit() -> void:
	_model.transform = Transform3D.IDENTITY
	var box := _bounds()
	var longest := maxf(box.size.x, maxf(box.size.y, box.size.z))
	if longest <= 0.0:
		return
	var s := LENGTH / longest
	var turned := Basis(Vector3.UP, deg_to_rad(float(_turn)))  # (the player's facing, about its up)
	_model.basis = turned.scaled(Vector3.ONE * s)
	_model.position = -(_model.basis * box.get_center())


## The model's extent, in its own space.
func _bounds() -> AABB:
	var box := AABB()
	var first := true
	for mesh: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		var part: AABB = _local(mesh) * mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


## A mesh's transform relative to the model (worked out from the nodes, so it's right in or out of the tree).
func _local(mesh: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var node: Node = mesh
	while node != null and node != _model:
		if node is Node3D:
			t = (node as Node3D).transform * t
		node = node.get_parent()
	return t
