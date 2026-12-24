extends "res://scripts/ai/shaper.gd"
## The fake shaper: stand-in models made in code from the picture alone (as the real shapers see
## only the picture), written as GLB files so loading them is the same as loading real ones. A rough
## shape is blocky, in the picture's colour; a whole one smoother, wearing the picture. Faces -Z,
## about as long as the generic ship. Takes its time (fake_time.gd), each stage its own model.

const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakePainter = preload("res://scripts/ai/fake_painter.gd")
const LENGTH := 3.4

## Every ask, in order: {"stage", "picture"}.
var asked: Array = []
## Which stage's model is on the card ("" none): each stage is its own model.
var loaded := ""
var _stops := 0
var _loading := false


func describe() -> String:
	return "fake shaper"


func loading() -> String:
	return "Loading the shaper" if _loading else ""


func unload() -> void:
	loaded = ""


func stop() -> void:
	_stops += 1


func shape(stage: String, picture_path: String, out_path: String) -> Dictionary:
	var started := Time.get_ticks_msec()
	var was := _stops
	var stopped := func() -> bool: return _stops != was
	asked.append({"stage": stage, "picture": picture_path})
	if loaded != stage:
		_loading = true
		var got := await FakeTime.pause(self, "load_" + stage, stopped)
		_loading = false
		if not got:
			return {"ok": false, "path": "", "error": STOPPED, "ms": Time.get_ticks_msec() - started}
		loaded = stage
	if not await FakeTime.pause(self, stage, stopped):
		return {"ok": false, "path": "", "error": STOPPED, "ms": Time.get_ticks_msec() - started}
	var model := make(stage, picture_path)
	var written := write_glb(model, out_path)
	model.free()
	if written != OK:
		return {"ok": false, "path": "", "error": "couldn't write the model (error %d)" % written, "ms": Time.get_ticks_msec() - started}
	return {"ok": true, "path": out_path, "error": "", "ms": Time.get_ticks_msec() - started}


## The stand-in: a hull and a pair of wings, blocky (ROUGH) or smooth and wearing the picture (WHOLE).
static func make(stage: String, picture_path: String) -> Node3D:
	var whole := stage == WHOLE
	var material := StandardMaterial3D.new()
	var colour := FakePainter.average_colour(picture_path)
	material.albedo_color = colour if colour.a > 0.0 else Color(0.6, 0.6, 0.65)
	material.roughness = 0.5
	if whole and FileAccess.file_exists(picture_path):
		material.albedo_color = Color.WHITE
		material.albedo_texture = ImageTexture.create_from_image(Image.load_from_file(picture_path))
	var root := Node3D.new()
	root.name = "Ship"
	var hull := SphereMesh.new()
	hull.radius = 0.5
	hull.height = 1.0
	hull.radial_segments = 32 if whole else 6
	hull.rings = 16 if whole else 3
	_part(root, "Hull", hull, material, Vector3.ZERO, Vector3(0.9, 0.6, LENGTH))
	var wings := BoxMesh.new()
	wings.size = Vector3(1.0, 1.0, 1.0)
	_part(root, "Wings", wings, material, Vector3(0, -0.05, 0.5), Vector3(2.8, 0.06, 0.9 if whole else 1.1))
	return root


## Writes a model to a GLB file. OK or the error.
static func write_glb(model: Node3D, out_path: String) -> Error:
	DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	var appended := document.append_from_scene(model, state)
	if appended != OK:
		return appended
	return document.write_to_filesystem(state, ProjectSettings.globalize_path(out_path))


static func _part(root: Node3D, part_name: String, mesh: Mesh, material: Material, at: Vector3, stretch: Vector3) -> void:
	var part := MeshInstance3D.new()
	part.name = part_name
	part.mesh = mesh
	part.material_override = material
	part.position = at
	part.scale = stretch
	root.add_child(part)
