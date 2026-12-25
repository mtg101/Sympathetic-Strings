extends GdUnitTestSuite
## How the extras look (extra_look.gd): every kind code can roll has a model of its own, the same each time,
## that keeps inside its size and clear of the ship circling it; a kind code doesn't know still shows.

const ExtraLook = preload("res://scripts/space/extra_look.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const ParkingOrbit = preload("res://scripts/space/parking_orbit.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")

const SYS := {"id": "s3", "star": {"colour": "ffcf9c"}}


func _extra(kind: String, id := "x1") -> Dictionary:
	return {"id": id, "type": kind, "kind": "extra", "name": kind, "orbit": 80.0, "angle": 1.2, "radius": 1.2}


## Every mesh under a node, with where it sits in the node's own space.
func _meshes(node: Node3D, within := Transform3D.IDENTITY) -> Array:
	var out := []
	for child in node.get_children():
		var part := child as Node3D
		if part is MeshInstance3D:
			out.append([part, within * part.transform])
		out.append_array(_meshes(part, within * part.transform))
	return out


## How far a model's solid parts reach from its middle, before it's sized (a lighthouse's beams are light: not counted).
func _reach(model: Node3D) -> float:
	var furthest := 0.0
	for found: Array in _meshes(model):
		var part: MeshInstance3D = found[0]
		if str(part.name).begins_with("Beam"):
			continue
		for corner in part.mesh.get_faces():
			furthest = maxf(furthest, ((found[1] as Transform3D) * corner).length())
	return furthest


func test_every_kind_code_rolls_has_its_own_model_and_size() -> void:
	var counts := {}
	for row: Array in Galaxy.EXTRA_KINDS:
		var kind := str(row[0])
		assert_bool(ExtraLook.SIZES.has(kind)).override_failure_message("no size for %s" % kind).is_true()
		assert_bool(ExtraLook.MARK_COLOURS.has(kind)).override_failure_message("no map colour for %s" % kind).is_true()
		var model: Node3D = auto_free(ExtraLook.build(SYS, _extra(kind)))
		assert_str(str(model.name)).is_equal("x1")
		var parts := _meshes(model).size()
		assert_int(parts).override_failure_message("%s is only %d shapes" % [kind, parts]).is_greater(3)
		counts[kind] = parts
		var reach := _reach(model)
		assert_float(reach).override_failure_message("%s reaches %.2f" % [kind, reach]).is_between(0.6, 1.1)
		# (sized, it stays well inside the circle the ship flies round it)
		assert_float(reach * ExtraLook.reach(_extra(kind))).is_less(ParkingOrbit.radius_for(1.2) - 2.5)
	assert_int(ExtraLook.SIZES.size()).is_equal(Galaxy.EXTRA_KINDS.size())  # (no model for a kind that's gone)


func test_a_place_always_looks_the_same_and_two_of_a_kind_can_differ() -> void:
	var differs := false
	for row: Array in Galaxy.EXTRA_KINDS:
		var kind := str(row[0])
		var first: Node3D = auto_free(ExtraLook.build(SYS, _extra(kind)))
		var again: Node3D = auto_free(ExtraLook.build(SYS, _extra(kind)))
		assert_int(_meshes(again).size()).is_equal(_meshes(first).size())
		assert_bool(again.basis.is_equal_approx(first.basis)).is_true()
		var other: Node3D = auto_free(ExtraLook.build(SYS, _extra(kind, "x2")))
		differs = differs or _meshes(other).size() != _meshes(first).size() or not other.basis.is_equal_approx(first.basis)
	assert_bool(differs).is_true()


func test_a_sail_and_mirrors_face_the_star_and_a_ship_lies_along_its_orbit() -> void:
	var extra := _extra("solar sail")
	var to_star := -Galaxy.position(extra).normalized()
	for kind: String in ExtraLook.FACES_STAR:
		var model: Node3D = auto_free(ExtraLook.build(SYS, _extra(kind)))
		assert_float((-model.basis.z.normalized()).dot(to_star)).is_greater(0.99)
	var ship: Node3D = auto_free(ExtraLook.build(SYS, _extra("ship")))
	assert_float(absf(ship.basis.z.normalized().dot(to_star))).is_less(0.01)


func test_a_station_turns_and_a_beacon_flashes() -> void:
	var station: ExtraLook.Model = auto_free(ExtraLook.build(SYS, _extra("station")))
	var was := station.basis
	station._process(1.0)
	assert_bool(station.basis.is_equal_approx(was)).is_false()
	assert_float(station.basis.get_scale().x).is_equal_approx(ExtraLook.reach(_extra("station")), 0.001)  # (turning keeps its size)
	var beacon: ExtraLook.Model = auto_free(ExtraLook.build(SYS, _extra("beacon")))
	var levels := {}
	for i in 40:
		beacon._process(0.1)
		levels[snappedf(beacon.lamp.emission_energy_multiplier, 0.1)] = true
	assert_int(levels.size()).is_greater(3)


func test_a_kind_code_has_no_model_for_still_shows() -> void:
	var model: Node3D = auto_free(ExtraLook.build(SYS, _extra("singing reef")))
	assert_int(_meshes(model).size()).is_equal(1)
	assert_float(ExtraLook.reach(_extra("singing reef"))).is_equal(1.2)


func test_the_system_view_and_its_map_show_each_extra_as_its_kind() -> void:
	for galaxy_seed in range(1, 40):  # (a home system with two extras)
		Game.new_game({"name": "Moth"}, galaxy_seed)
		if Game.system()["extras"].size() == 2:
			break
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	var sys: Dictionary = view.system
	assert_int(sys["extras"].size()).is_equal(2)
	for extra: Dictionary in sys["extras"]:
		var model := view.find_child(str(extra["id"]), false, false) as ExtraLook.Model
		assert_object(model).is_not_null()
		assert_vector(model.position).is_equal(Galaxy.position(extra))
		assert_float(view.labels[str(extra["id"])].position.y).is_greater(ExtraLook.reach(extra))  # (its name clear of it)
	view._show_map(view.system_map, true)
	await get_tree().process_frame
	await get_tree().process_frame  # (drawn, every mark, without an error)
	assert_str(view.system_map.place_at(view.system_map.to_screen(Galaxy.position(sys["extras"][0])))).is_equal("x1")
