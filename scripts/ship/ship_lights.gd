extends Node3D
## The lights on the player's ship, carried with the camera so the side you see is always lit (golden rule 3:
## the AI shapes and colours the ship, code lights it). TRELLIS.2 colours a ship unlit, its surface's own colour
## with no highlights or shine (llm-tuning.md, the baked textures round), so lit by one sun, or in flight only
## by its star (a class M star's red), it read dull and dark (Russell, 24 Dec). Three lights, a photographer's:
## a key from above and to one side of the camera, a soft fill from the camera so nothing goes black, and a rim
## from behind for its outline. They light only the ship (its meshes marked on LAYER), never the planets, so a
## star's colour still falls on everything as before.
##
##   var lights := ShipLights.new(ship)  # added to the scene; in flight ShipLights.new(ship, ShipLights.FLIGHT)

## The render layer only the ship's meshes are on beside their own: these lights light nothing else.
const LAYER := 1 << 9
## Each light's strength, in the yard (its only light) and in flight (beside the star's).
const YARD := {"key": 1.3, "fill": 0.45, "rim": 1.0}
const FLIGHT := {"key": 0.9, "fill": 0.35, "rim": 0.8}
## How often the ship's meshes are marked again (the yard puts a made model in the default ship's place).
const MARK_SECONDS := 0.5

var ship: Node3D
var key: DirectionalLight3D
var fill: DirectionalLight3D
var rim: DirectionalLight3D
var _since := 0.0


func _init(lit: Node3D = null, strengths: Dictionary = YARD) -> void:
	name = "ShipLights"
	ship = lit
	key = _light("Key", Color(1.0, 0.95, 0.88), strengths["key"], Vector3(-35, 30, 0))  # (from above, to the camera's right)
	fill = _light("Fill", Color(0.85, 0.9, 1.0), strengths["fill"], Vector3(-8, 0, 0))  # (from the camera)
	rim = _light("Rim", Color(0.9, 0.95, 1.0), strengths["rim"], Vector3(-25, 180, 0))  # (from behind the ship, towards the camera)


func _ready() -> void:
	mark(ship)
	_follow()


func _process(delta: float) -> void:
	_follow()
	_since += delta
	if _since >= MARK_SECONDS:
		_since = 0.0
		mark(ship)


## Puts every mesh of the ship on LAYER too, so these lights reach it.
static func mark(lit: Node) -> void:
	if lit == null:
		return
	for found: Node in lit.find_children("*", "VisualInstance3D", true, false):
		(found as VisualInstance3D).layers |= LAYER


## Turned with the camera in use, wherever it is: the key, fill and rim keep their places in the view.
func _follow() -> void:
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	if camera != null:
		global_basis = camera.global_basis


func _light(called: String, colour: Color, energy: float, turned: Vector3) -> DirectionalLight3D:
	var light := DirectionalLight3D.new()
	light.name = called
	light.light_color = colour
	light.light_energy = energy
	light.light_cull_mask = LAYER
	light.shadow_enabled = false
	light.rotation_degrees = turned
	add_child(light)
	return light
