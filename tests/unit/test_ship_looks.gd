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


func test_the_sliders_are_kept_in_the_looks_string_and_as_painted_is_still_the_plain_look() -> void:
	var kept := ShipLooks.dials_written([0.8, 1.0, 0.5, 0.5, 0.5, 0.4, 0.0], "rust", "ffaa33")
	assert_str(kept).is_equal("sliders:0.8:1.0:0.5:0.5:0.5:0.4:0.0,rust,ffaa33")
	assert_dict(ShipLooks.dials(kept)).is_equal({"values": [0.8, 1.0, 0.5, 0.5, 0.5, 0.4, 0.0], "kind": "rust", "glow": "ffaa33"})
	assert_str(ShipLooks.dials_written(ShipLooks.plain_dials(), "moss", "ffaa33")).is_equal(ShipLooks.PLAIN)  # (nothing worn or glowing: as painted)
	assert_dict(ShipLooks.dials("chrome,rusted,aura")).is_empty()  # (an older look isn't sliders)
	assert_dict(ShipLooks.dials("sliders:1:2:x,rust,ffaa33")).is_empty()
	assert_array(ShipLooks.dials("sliders:5:-1:0.5:0.5:0.5:0:0,tartan,zz")["values"]).is_equal([1.0, 0.0, 0.5, 0.5, 0.5, 0.0, 0.0])  # (held to 0..1)
	assert_str(ShipLooks.dials("sliders:5:-1:0.5:0.5:0.5:0:0,tartan,zz")["kind"]).is_equal("grime")
	assert_str(ShipLooks.words(kept)).is_equal("glossy, bare metal, rusted")
	assert_str(ShipLooks.words("painted,clean")).is_equal("as painted, clean")


func test_an_older_look_shows_as_its_nearest_sliders_and_is_worn_as_it_was() -> void:
	var shown := ShipLooks.shown("chrome,rusted,aura")
	assert_float(float(shown["values"][1])).is_equal(1.0)  # (metal)
	assert_float(float(shown["values"][0])).is_greater(0.8)  # (shiny)
	assert_str(shown["kind"]).is_equal("rust")
	assert_float(float(shown["values"][6])).is_greater(0.0)
	assert_array(ShipLooks.shown(ShipLooks.PLAIN)["values"]).is_equal(ShipLooks.plain_dials())
	var own := StandardMaterial3D.new()
	var made := ShipLooks.material(own, "chrome,rusted,aura", BOX) as ShaderMaterial
	assert_int(int(made.get_shader_parameter("glow_kind"))).is_equal(3)  # (its aura still an aura)


func test_the_sliders_drive_codes_shader() -> void:
	var own := StandardMaterial3D.new()
	var made := ShipLooks.material(own, "sliders:1.0:0.0:1.0:0.0:0.0:0.5:0.7,soot,ff0000", BOX) as ShaderMaterial
	assert_float(float(made.get_shader_parameter("rough"))).is_equal_approx(0.1, 0.001)
	assert_float(float(made.get_shader_parameter("coat"))).is_equal_approx(1.0, 0.001)
	assert_float(float(made.get_shader_parameter("bright"))).is_equal_approx(2.0, 0.001)  # (twice as bright at the top)
	assert_float(float(made.get_shader_parameter("vivid"))).is_equal(0.0)  # (grey at the bottom)
	assert_float((made.get_shader_parameter("tint") as Vector3).x).is_greater(1.0)  # (warm: more red)
	assert_int(int(made.get_shader_parameter("wear_kind"))).is_equal(2)
	assert_int(int(made.get_shader_parameter("glow_kind"))).is_equal(7)
	assert_bool((made.get_shader_parameter("glow_tint") as Color).is_equal_approx(Color.RED)).is_true()
	var middling := ShipLooks.material(own, "sliders:0.3:0.0:0.5:0.5:0.5:0.2:0.0,grime,ff0000", BOX) as ShaderMaterial
	assert_float(float(middling.get_shader_parameter("bright"))).is_equal_approx(1.0, 0.001)  # (the middle: as painted)
	assert_float(float(middling.get_shader_parameter("vivid"))).is_equal_approx(1.0, 0.001)
	assert_bool((middling.get_shader_parameter("tint") as Vector3).is_equal_approx(Vector3.ONE)).is_true()
	assert_int(int(middling.get_shader_parameter("glow_kind"))).is_equal(0)


func test_the_question_holds_the_ships_words_and_the_answer_reads_on_codes_lists() -> void:
	var colours := {"blue": {"colour": Color.BLUE}, "gold": {"colour": Color.GOLD}}
	var lamps := {"running": {"hint": "side lights"}, "beacon": {"hint": "a pulse on top"}}
	var q := ShipLooks.question({"name": "Mossback", "description": "A squat green freighter furred with lichen."}, colours, lamps)
	assert_str(str(q["messages"][1]["content"])).contains("A squat green freighter furred with lichen.")
	assert_str(q["schema"]["title"]).is_equal("ship look")
	assert_array(q["schema"]["properties"]["glow_colour"]["enum"]).is_equal(["blue", "gold"])
	assert_bool((q["schema"]["properties"] as Dictionary).has("colour")).is_false()  # (its colours are the painter's: not asked, left as painted)
	var answer := {"shine": 1, "metal": 0, "brightness": 9, "colour": 0, "tint": 5, "wear": 7, "glow": 0, "wear_kind": "moss", "glow_colour": "gold",
		"running": false, "beacon": true}
	var read := ShipLooks.answer_read(answer, colours, lamps)
	assert_dict(read).is_equal({"values": [0.1, 0.0, 0.5, 0.5, 0.5, 0.7, 0.0], "kind": "moss", "glow": "gold", "lamps": ["beacon"]})
	answer["wear_kind"] = "barnacles"
	assert_dict(ShipLooks.answer_read(answer, colours, lamps)).is_empty()  # (not on code's list)
	assert_dict(ShipLooks.answer_read({"shine": 1}, colours, lamps)).is_empty()
