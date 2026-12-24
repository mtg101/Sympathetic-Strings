extends GdUnitTestSuite
## A made ship's looks (ship_looks.gd): kept as one string, read back whatever comes (an older save's
## three looks as their nearest, its one glow as glowing from within, anything unknown as plain); as
## painted and clean the model's own material untouched; any other look code's shader, told the finish,
## the wear and the glow; a model's strongest colour measured from its corners for the glows.

const ShipLooks = preload("res://scripts/ship/ship_looks.gd")
const BOX := AABB(Vector3(-1, -0.5, -1), Vector3(2, 1, 2))


func test_a_look_is_kept_as_one_string_and_read_back() -> void:
	assert_str(ShipLooks.written("chrome", "rusted", "aura")).is_equal("chrome,rusted,aura")
	assert_str(ShipLooks.written("matte", "grimy", "none")).is_equal("matte,grimy")
	assert_dict(ShipLooks.read("chrome,rusted,aura")).is_equal({"finish": "chrome", "wear": "rusted", "glow": "aura"})
	assert_dict(ShipLooks.read("matte,grimy")).is_equal({"finish": "matte", "wear": "grimy", "glow": "none"})


func test_older_looks_read_as_their_nearest_and_nonsense_as_plain() -> void:
	assert_dict(ShipLooks.read("weathered")).is_equal({"finish": "painted", "wear": "worn", "glow": "none"})
	assert_dict(ShipLooks.read("clean")).is_equal({"finish": "gloss", "wear": "clean", "glow": "none"})
	assert_dict(ShipLooks.read("painted")).is_equal({"finish": "painted", "wear": "clean", "glow": "none"})
	assert_dict(ShipLooks.read("chrome,worn,glow")).is_equal({"finish": "chrome", "wear": "worn", "glow": "within"})  # (the first round's one glow)
	assert_dict(ShipLooks.read("tartan,sparkly,lasers")).is_equal({"finish": "painted", "wear": "clean", "glow": "none"})
	assert_dict(ShipLooks.read("")).is_equal({"finish": "painted", "wear": "clean", "glow": "none"})


func test_as_painted_keeps_the_models_own_and_the_rest_are_codes_shader() -> void:
	var own := StandardMaterial3D.new()
	own.vertex_color_use_as_albedo = true
	own.vertex_color_is_srgb = true
	assert_object(ShipLooks.material(own, "painted,clean", BOX)).is_null()
	assert_object(ShipLooks.material(own, "painted", BOX)).is_null()
	var made := ShipLooks.material(own, "brushed,scorched,embers", BOX, Color.RED) as ShaderMaterial
	assert_object(made).is_not_null()
	assert_bool(made.get_shader_parameter("use_corners")).is_true()  # (the model's own colours, on its corners)
	assert_float(float(made.get_shader_parameter("metal"))).is_equal(0.85)
	assert_int(int(made.get_shader_parameter("wear_kind"))).is_equal(2)  # (soot, towards the back)
	assert_int(int(made.get_shader_parameter("glow_kind"))).is_equal(6)
	assert_float(float(made.get_shader_parameter("half_length"))).is_equal(1.0)


func test_a_models_strongest_colour_is_measured_from_its_corners() -> void:
	var colours := PackedColorArray()
	var points := PackedVector3Array()
	for i in 30:
		points.append(Vector3(i, 0, 0))
		colours.append(Color(0.1, 0.1, 0.1) if i % 2 == 0 else Color(0.0, 0.4, 0.8))  # (grey, and a strong blue)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_COLOR] = colours
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arrays)
	var accent := ShipLooks.accent_of(mesh)
	assert_float(accent.b).is_equal_approx(1.0, 0.01)  # (the blue, at full brightness)
	assert_float(accent.g).is_equal_approx(0.5, 0.01)
	assert_object(ShipLooks.accent_of(null)).is_equal(ShipLooks.PALE)
