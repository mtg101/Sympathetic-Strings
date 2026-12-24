extends Node
## What every shaper offers: a 3D model made from a picture, written to a GLB file: the whole model
## (TRELLIS.2, a minute or more, the card to itself). ROUGH names the stage TripoSR made before it left the
## yard (24 Dec): older saves still hold one, and the fake still makes it for the tests that try it.
## FakeShaper makes stand-ins in code. Asked through Makers (makers.gd).
##
##   var made := await shaper.shape(Shaper.WHOLE, "user://yard/picture_2.png", "user://yard/whole.glb")
##   # {ok, path, error, ms}

const STOPPED := "stopped"
const ROUGH := "rough"
const WHOLE := "whole"


func stop() -> void:
	pass


## What this maker is loading or starting right now, for the loading badge ("" nothing).
func loading() -> String:
	return ""


## Lets the card go, for another model (Makers calls it when the card changes hands).
func unload() -> void:
	pass


func describe() -> String:
	return "none"


## A made model read from its GLB file, ready to add to a scene; null if it can't be read.
static func load_model(path: String) -> Node3D:
	if not FileAccess.file_exists(path):
		return null
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(ProjectSettings.globalize_path(path), state) != OK:
		return null
	var model := document.generate_scene(state) as Node3D
	if model != null and state.get_materials().is_empty():
		_colour_corners(model)
	return model


## A model whose file brings no materials of its own (the finished whole shapes, coloured on their corners) wears
## its corners' colours: Godot gives it a plain white material that ignores them (found live, 24 Dec).
static func _colour_corners(model: Node3D) -> void:
	for found: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := found as MeshInstance3D
		var mesh := mesh_instance.mesh as ArrayMesh
		if mesh == null:
			continue
		for surface in mesh.get_surface_count():
			if not (mesh.surface_get_format(surface) & Mesh.ARRAY_FORMAT_COLOR):
				continue
			var wears := mesh.surface_get_material(surface) as BaseMaterial3D
			if wears == null:
				wears = StandardMaterial3D.new()
				mesh.surface_set_material(surface, wears)
			wears.vertex_color_use_as_albedo = true
			wears.vertex_color_is_srgb = true  # (stored as painted, sRGB, as WAISAD's; read as light they showed pale: the black Hive grey, Russell, 24 Dec)
			wears.roughness = 0.8
			wears.metallic_specular = 0.25  # (its colours have no shine of their own: Godot's 0.5 put a grey sheen on black)


## stage: ROUGH or WHOLE; the model is made from the picture alone, as the real ones make it.
func shape(_stage: String, _picture_path: String, _out_path: String) -> Dictionary:
	await get_tree().process_frame
	return {"ok": false, "path": "", "error": "no shaper", "ms": 0}
