extends Node3D
## The player's ship as made in the yard (concept: "The yard", third stage): its model read from a GLB
## file (Shaper.load_model), fitted to the ship's length and centred, wearing a look drawn by code
## (ship_looks.gd: a finish, a wear and a glow; golden rule 3: the AI paints and shapes, code dresses).
## Offers the default ship's calls (set_thrust, thrust), so flying it is the same.
## Made with no file yet (launched before its whole shape's done), it shows the default ship as a pale
## outline (rule 2: something there, plainly not their ship yet); swap() puts the whole model in its place.

const Shaper = preload("res://scripts/ai/shaper.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const ShipLooks = preload("res://scripts/ship/ship_looks.gd")

## How long the ship is made, nose to tail, whatever size the model came.
const LENGTH := 3.4

## The model file shown, and the look it wears.
var path := ""
var look := ShipLooks.PLAIN
var _model: Node3D
var _thrust := 0.0


func _init(model_path: String = "", wearing: String = ShipLooks.PLAIN) -> void:
	name = "Ship"
	look = wearing
	if model_path != "":
		swap(model_path)
	if _model == null:
		var waiting := GenericShip.new()
		waiting.outline(true)
		_model = waiting
		_model.name = "Waiting"
		add_child(_model)


## Shows the model in this file (in place of the outline, or of an older journey's rough shape). False if
## it can't be read: the ship keeps what it had.
func swap(model_path: String) -> bool:
	var model := Shaper.load_model(model_path)
	if model == null:
		return false
	if _model != null:
		remove_child(_model)
		_model.free()
	_model = model
	_model.name = "Model"
	add_child(_model)
	_fit()
	path = model_path
	wear(look)
	return true


## Dresses the model in a look (ship_looks.gd).
func wear(wearing: String) -> void:
	look = wearing
	if _model == null or path == "":
		return  # (the outline waiting for the shape keeps its pale look)
	for mesh: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		var size := (mesh.get_aabb().size).length()
		mesh.material_override = ShipLooks.material(mesh.get_active_material(0), look, size)


func set_thrust(amount: float) -> void:
	_thrust = clampf(amount, 0.0, 1.0)


func thrust() -> float:
	return _thrust


## How long the model is, nose to tail, as fitted (0 with none).
func length() -> float:
	return _bounds().size.z * _model.scale.z if _model != null else 0.0


## Scales the model so its longest side is the ship's length, and centres it.
func _fit() -> void:
	_model.scale = Vector3.ONE
	_model.position = Vector3.ZERO
	var box := _bounds()
	var longest := maxf(box.size.x, maxf(box.size.y, box.size.z))
	if longest <= 0.0:
		return
	var s := LENGTH / longest
	_model.scale = Vector3.ONE * s
	_model.position = -box.get_center() * s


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
