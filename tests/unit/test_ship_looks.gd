extends GdUnitTestSuite
## A made ship's looks (ship_looks.gd): kept as one string, read back whatever comes (an older save's
## three looks as their nearest, anything unknown as plain); as painted and clean the model's own
## material untouched; any other look code's shader, told the finish, the wear and the glow.

const ShipLooks = preload("res://scripts/ship/ship_looks.gd")


func test_a_look_is_kept_as_one_string_and_read_back() -> void:
	assert_str(ShipLooks.written("chrome", "worn", true)).is_equal("chrome,worn,glow")
	assert_dict(ShipLooks.read("chrome,worn,glow")).is_equal({"finish": "chrome", "wear": "worn", "glow": true})
	assert_dict(ShipLooks.read("matte,grimy")).is_equal({"finish": "matte", "wear": "grimy", "glow": false})


func test_an_older_saves_looks_read_as_their_nearest_and_nonsense_as_plain() -> void:
	assert_dict(ShipLooks.read("weathered")).is_equal({"finish": "painted", "wear": "worn", "glow": false})
	assert_dict(ShipLooks.read("clean")).is_equal({"finish": "gloss", "wear": "clean", "glow": false})
	assert_dict(ShipLooks.read("painted")).is_equal({"finish": "painted", "wear": "clean", "glow": false})
	assert_dict(ShipLooks.read("tartan,sparkly")).is_equal({"finish": "painted", "wear": "clean", "glow": false})
	assert_dict(ShipLooks.read("")).is_equal({"finish": "painted", "wear": "clean", "glow": false})


func test_as_painted_keeps_the_models_own_and_the_rest_are_codes_shader() -> void:
	var own := StandardMaterial3D.new()
	own.vertex_color_use_as_albedo = true
	own.vertex_color_is_srgb = true
	assert_object(ShipLooks.material(own, "painted,clean", 1.0)).is_null()
	assert_object(ShipLooks.material(own, "painted", 1.0)).is_null()
	var made := ShipLooks.material(own, "brushed,worn,glow", 2.0) as ShaderMaterial
	assert_object(made).is_not_null()
	assert_bool(made.get_shader_parameter("use_corners")).is_true()  # (the model's own colours, on its corners)
	assert_float(float(made.get_shader_parameter("metal"))).is_equal(0.85)
	assert_float(float(made.get_shader_parameter("wear"))).is_equal(0.45)
	assert_float(float(made.get_shader_parameter("glow"))).is_equal(1.0)
	assert_float(float(made.get_shader_parameter("scale"))).is_equal(3.0)  # (six blotches across a model 2 long)
