extends Node3D
## The ship in blocks (concept: "The yard", first stage): made by code from plain shapes, sized and
## coloured by a layout's numbers (blocks.gd). Its default layout is the generic ship, the stand-in
## until the yard makes one from a picture: a hull with a pointed nose, a glass cockpit, swept wings,
## a tail fin and engines (one to four) whose glow rises with thrust. Faces -Z (Godot's forward),
## about 3.4 units long at the default length.

const Blocks = preload("res://scripts/ship/blocks.gd")
const LENGTH := 3.4
## Where each count of engines sits across the tail, at the default bulk.
const ENGINE_XS := {1: [0.0], 2: [-0.62, 0.62], 3: [-0.72, 0.0, 0.72], 4: [-0.95, -0.42, 0.42, 0.95]}

## The layout it was built from (Blocks.kept).
var layout := {}
var _glows: Array[MeshInstance3D] = []
var _glow_material: StandardMaterial3D
var _thrust := 0.0


func _init(from: Dictionary = {}) -> void:
	name = "Ship"
	build(from)


## Builds (or rebuilds) the blocks from a layout ({} the default).
func build(from: Dictionary = {}) -> void:
	for child in get_children():
		remove_child(child)
		child.free()
	_glows.clear()
	layout = Blocks.kept(Blocks.DEFAULT.merged(from, true))
	var s := float(layout["length"]) / LENGTH  # (lengthwise)
	var w := float(layout["span"]) / float(Blocks.DEFAULT["span"])  # (the wings across)
	var b := float(layout["bulk"])  # (the hull round)
	var hull := _metal(Blocks.colour(layout, "hull_colour"))
	var trim := _metal(Blocks.colour(layout, "trim_colour"))
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.25, 0.55, 0.8)
	glass.emission_enabled = true
	glass.emission = Color(0.3, 0.6, 0.9)
	glass.emission_energy_multiplier = 0.6
	glass.metallic = 0.3
	glass.roughness = 0.1
	_glow_material = StandardMaterial3D.new()
	_glow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_glow_material.albedo_color = Color(0.55, 0.8, 1.0)
	_glow_material.emission_enabled = true
	_glow_material.emission = Color(0.55, 0.8, 1.0)

	var body := CapsuleMesh.new()
	body.radius = 0.38 * b
	body.height = maxf(2.6 * s, body.radius * 2.0 + 0.1)
	_part("Hull", body, hull, Vector3(0, 0, 0.1 * s), Vector3(-90, 0, 0))
	var nose := CylinderMesh.new()
	nose.top_radius = 0.0
	nose.bottom_radius = 0.37 * b
	nose.height = 0.9 * s
	_part("Nose", nose, hull, Vector3(0, 0, -1.55 * s), Vector3(-90, 0, 0))
	var cockpit := SphereMesh.new()
	cockpit.radius = 0.24
	cockpit.height = 0.34
	_part("Cockpit", cockpit, glass, Vector3(0, 0.3 * b, -0.75 * s), Vector3.ZERO, Vector3(1.0, 0.8, 1.9))
	var wing := PrismMesh.new()
	wing.size = Vector3(2.9 * w, 1.1 * s, 0.07)
	wing.left_to_right = 0.5
	_part("Wings", wing, trim, Vector3(0, -0.05, 0.55 * s), Vector3(-90, 0, 0))
	var fin := PrismMesh.new()
	fin.size = Vector3(0.75 * s, 0.7 * b, 0.06)
	fin.left_to_right = 1.0
	_part("Fin", fin, trim, Vector3(0, 0.6 * b, 1.05 * s), Vector3(0, 90, 0))
	var xs: Array = ENGINE_XS[int(layout["engines"])]
	for i in xs.size():
		var x := float(xs[i]) * maxf(b, 0.8)
		var engine := CylinderMesh.new()
		engine.top_radius = 0.17
		engine.bottom_radius = 0.21
		engine.height = 1.0 * s
		_part("Engine%d" % (i + 1), engine, trim, Vector3(x, -0.05, 1.05 * s), Vector3(90, 0, 0))
		var glow := SphereMesh.new()
		glow.radius = 0.16
		glow.height = 0.2
		_glows.append(_part("Glow%d" % (i + 1), glow, _glow_material, Vector3(x, -0.05, 1.05 * s + 0.53 * s), Vector3.ZERO, Vector3(1, 1, 0.6)))
	set_thrust(_thrust)


## How hard the engines are pushing, 0 to 1: the glow brightens and stretches.
func set_thrust(amount: float) -> void:
	_thrust = clampf(amount, 0.0, 1.0)
	_glow_material.emission_energy_multiplier = 1.2 + 5.0 * _thrust
	for glow in _glows:
		glow.scale = Vector3(1.0, 1.0, 0.6 + 2.2 * _thrust)


func thrust() -> float:
	return _thrust


func _part(part_name: String, mesh: Mesh, material: Material, at: Vector3, turn_degrees: Vector3, stretch := Vector3.ONE) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	part.mesh = mesh
	part.material_override = material
	part.position = at
	part.rotation_degrees = turn_degrees
	part.scale = stretch
	add_child(part)
	return part


static func _metal(colour: Color) -> StandardMaterial3D:
	var made := StandardMaterial3D.new()
	made.albedo_color = colour
	made.metallic = 0.65
	made.roughness = 0.38
	return made
