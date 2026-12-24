extends Node3D
## The generic spaceship: made by code from plain shapes, the stand-in for the player's own ship
## until the yard makes it from a picture (concept: "The yard"). A hull with a pointed nose, a glass
## cockpit, swept wings, a tail fin and two engines whose glow rises with thrust. Faces -Z (Godot's
## forward), about 3.4 units long.

const LENGTH := 3.4

var _glows: Array[MeshInstance3D] = []
var _glow_material: StandardMaterial3D
var _thrust := 0.0


func _init() -> void:
	name = "Ship"
	var hull := _metal(Color(0.62, 0.64, 0.68))
	var trim := _metal(Color(0.32, 0.34, 0.4))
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
	body.radius = 0.38
	body.height = 2.6
	_part("Hull", body, hull, Vector3(0, 0, 0.1), Vector3(-90, 0, 0))
	var nose := CylinderMesh.new()
	nose.top_radius = 0.0
	nose.bottom_radius = 0.37
	nose.height = 0.9
	_part("Nose", nose, hull, Vector3(0, 0, -1.55), Vector3(-90, 0, 0))
	var cockpit := SphereMesh.new()
	cockpit.radius = 0.24
	cockpit.height = 0.34
	_part("Cockpit", cockpit, glass, Vector3(0, 0.3, -0.75), Vector3.ZERO, Vector3(1.0, 0.8, 1.9))
	var wing := PrismMesh.new()
	wing.size = Vector3(2.9, 1.1, 0.07)
	wing.left_to_right = 0.5
	_part("Wings", wing, trim, Vector3(0, -0.05, 0.55), Vector3(-90, 0, 0))
	var fin := PrismMesh.new()
	fin.size = Vector3(0.75, 0.7, 0.06)
	fin.left_to_right = 1.0
	_part("Fin", fin, trim, Vector3(0, 0.6, 1.05), Vector3(0, 90, 0))
	for side in [-1.0, 1.0]:
		var engine := CylinderMesh.new()
		engine.top_radius = 0.17
		engine.bottom_radius = 0.21
		engine.height = 1.0
		var which := "Left" if side < 0.0 else "Right"
		_part("Engine" + which, engine, trim, Vector3(0.62 * side, -0.05, 1.05), Vector3(90, 0, 0))
		var glow := SphereMesh.new()
		glow.radius = 0.16
		glow.height = 0.2
		_glows.append(_part("Glow" + which, glow, _glow_material, Vector3(0.62 * side, -0.05, 1.58), Vector3.ZERO, Vector3(1, 1, 0.6)))
	set_thrust(0.0)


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
