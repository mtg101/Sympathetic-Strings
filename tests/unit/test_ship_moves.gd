extends GdUnitTestSuite
## How a made ship moves (ship_moves.gd): kept as one string beside its look and read back, anything
## unknown (or an older journey with none) as plain.

const ShipMoves = preload("res://scripts/ship/ship_moves.gd")


func test_how_it_moves_is_kept_as_one_string_and_read_back() -> void:
	assert_str(ShipMoves.written("swims", "none", "running")).is_equal("swims,none,running")
	assert_dict(ShipMoves.read("graceful,violet,beacon")).is_equal({"flies": "graceful", "engines": "violet", "style": "plume", "lights": "beacon"})


func test_nonsense_or_nothing_reads_as_plain() -> void:
	var plain := ShipMoves.read(ShipMoves.PLAIN)
	assert_dict(ShipMoves.read("")).is_equal(plain)
	assert_dict(ShipMoves.read("hops,tartan")).is_equal(plain)


func test_the_facing_and_engine_place_are_kept_on_the_end_only_when_chosen() -> void:
	assert_dict(ShipMoves.placed("swims,none,running")).is_equal({"turn": 0, "placed": false, "along": 1.0, "across": 0.0, "up": 0.0})
	var old := ShipMoves.placed("steady,blue,none")
	assert_str(ShipMoves.written("steady", "blue", "none", old)).is_equal("steady,blue,none")  # (older saves read and written as they were)
	var turned := ShipMoves.written("steady", "blue", "none", {"turn": 450, "placed": false})
	assert_str(turned).is_equal("steady,blue,none,90,,")
	assert_dict(ShipMoves.placed(turned)).is_equal({"turn": 90, "placed": false, "along": 1.0, "across": 0.0, "up": 0.0})
	assert_dict(ShipMoves.read(turned)).is_equal(ShipMoves.read("steady,blue,none"))
	var put := ShipMoves.written("heavy", "amber", "beacon", {"turn": 0, "placed": true, "across": -0.5, "up": 3.0})
	assert_str(put).is_equal("heavy,amber,beacon,0,-0.5,1.0")
	assert_dict(ShipMoves.placed(put)).is_equal({"turn": 0, "placed": true, "along": 1.0, "across": -0.5, "up": 1.0})
	var along := ShipMoves.written("heavy", "amber", "beacon", {"turn": 0, "placed": true, "across": 0.0, "up": 0.0, "along": -0.5})
	assert_str(along).is_equal("heavy,amber,beacon,0,0.0,0.0,-0.5")  # (along its length, kept only when it isn't at the back)
	assert_float(ShipMoves.placed(along)["along"]).is_equal(-0.5)
	assert_dict(ShipMoves.placed("steady,blue,none,sideways,a,b")).is_equal(ShipMoves.placed(""))  # (nonsense: nothing chosen)


func test_how_it_bobs_is_four_sliders_kept_in_the_strings_first_part() -> void:
	var kept := ShipMoves.bob_written([0.7, 0.2, 0.6, 0.0])
	assert_str(kept).is_equal("0.7:0.2:0.6:0.0")
	assert_array(ShipMoves.bobs(kept)).is_equal([0.7, 0.2, 0.6, 0.0])
	assert_dict(ShipMoves.read("%s,amber,beacon" % kept)).is_equal({"flies": kept, "engines": "amber", "style": "plume", "lights": "beacon"})
	assert_array(ShipMoves.bobs("swims")).is_empty()
	assert_array(ShipMoves.bobs("1:2:x:4")).is_empty()
	assert_str(ShipMoves.read("1:2:x:4,blue,none")["flies"]).is_equal("steady")  # (nonsense: plain)
	assert_array(ShipMoves.bobs("5:-1:0.5:0.25")).is_equal([1.0, 0.0, 0.5, 0.25])  # (held to 0..1)


func test_an_older_ships_ready_made_way_flies_exactly_as_it_did_and_shows_as_its_nearest_sliders() -> void:
	for way: String in ShipMoves.FLIES:
		var how: Dictionary = ShipMoves.FLIES[way]
		var flown := ShipMoves.flying(way)
		for part: String in ["bob", "bob_speed", "bank", "lean", "sway"]:
			assert_float(float(flown[part])).is_equal_approx(float(how[part]), 0.0001)
		var shown := ShipMoves.sliders(way)
		assert_int(shown.size()).is_equal(ShipMoves.BOBS.size())
		for value: float in shown:
			assert_float(value).is_between(0.0, 1.0)
	assert_float(float(ShipMoves.sliders("swims")[3])).is_greater(0.0)
	assert_float(float(ShipMoves.sliders("steady")[3])).is_equal(0.0)


func test_the_sliders_ends_are_still_and_the_most_it_moves() -> void:
	var still := ShipMoves.flying(ShipMoves.bob_written([0.0, 0.0, 0.0, 0.0]))
	assert_float(float(still["bob"])).is_equal(0.0)
	assert_float(float(still["bank"])).is_equal(0.0)
	assert_float(float(still["sway"])).is_equal(0.0)
	var most := ShipMoves.flying(ShipMoves.bob_written([1.0, 1.0, 1.0, 1.0]))
	assert_float(float(most["bob"])).is_equal_approx(ShipMoves.MOST_BOB, 0.0001)
	assert_float(float(most["bob_speed"])).is_equal_approx(ShipMoves.BOB_SPEEDS[1], 0.0001)
	assert_float(float(most["bank"])).is_equal_approx(ShipMoves.MOST_BANK, 0.0001)
	assert_float(float(most["sway"])).is_equal_approx(ShipMoves.MOST_SWAY, 0.0001)


func test_the_question_holds_the_ships_words_and_the_answer_reads_as_four_sliders() -> void:
	var q := ShipMoves.bob_question({"name": "Old Mother", "description": "A ship grown in the shape of a whale.", "sheet": {"personality": "Slow and kind"}})
	var asked := str(q["messages"][1]["content"])
	assert_str(asked).contains("A ship grown in the shape of a whale.")
	assert_str(asked).contains("Slow and kind")
	assert_str(q["schema"]["title"]).is_equal("ship bob")
	assert_array(q["schema"]["required"]).contains_exactly_in_any_order(["hover", "quickness", "lean", "sway"])
	assert_array(ShipMoves.bob_read({"hover": 7, "quickness": 2, "lean": 6, "sway": 0})).is_equal([0.7, 0.2, 0.6, 0.0])
	assert_array(ShipMoves.bob_read({"hover": 70, "quickness": -3, "lean": 6, "sway": 0})).is_equal([1.0, 0.0, 0.6, 0.0])  # (held to the dial)
	assert_array(ShipMoves.bob_read({"hover": 7, "lean": 6})).is_empty()
	assert_array(ShipMoves.bob_read("seven")).is_empty()


## The engines' ask is given the sheet's How it travels as the captain wrote it, when there is one (the second
## tuning round, 27 Dec 2026: kept for the engines; the bob's ask was given it too, no better, and put back).
func test_the_engines_question_holds_how_it_travels_as_written_and_the_bobs_does_not() -> void:
	var sheet := {"personality": "Serene", "travel": "  Glides inside a bubble of blue light "}
	var ship := {"name": "Pearl", "description": "A perfect sphere of deep blue enamel.", "sheet": sheet}
	var asked := str(ShipMoves.engines_question(ship)["messages"][1]["content"])
	assert_str(asked).contains("A perfect sphere of deep blue enamel.")
	assert_str(asked).contains("How it travels, in the captain's words: Glides inside a bubble of blue light\n")
	assert_str(str(ShipMoves.bob_question(ship)["messages"][1]["content"])).not_contains("Glides inside")
	sheet.erase("travel")
	assert_str(str(ShipMoves.engines_question(ship)["messages"][1]["content"])).not_contains("How it travels")  # (none written: not said)


func test_the_engines_colour_is_a_name_or_the_players_own_and_their_style_follows_it() -> void:
	assert_str(ShipMoves.engine_written("amber", "plume")).is_equal("amber")  # (the plain plume isn't written: older strings as they were)
	assert_str(ShipMoves.engine_written("amber", "rings")).is_equal("amber:rings")
	assert_str(ShipMoves.engine_written("none", "rings")).is_equal("none")
	var read := ShipMoves.read("steady,ff8040:beam,none")
	assert_str(read["engines"]).is_equal("ff8040")
	assert_str(read["style"]).is_equal("beam")
	assert_bool(ShipMoves.engine_colour("ff8040").is_equal_approx(Color("ff8040"))).is_true()
	assert_str(ShipMoves.engine_words("ff8040")).is_equal("a colour of your own")
	assert_str(ShipMoves.engine_words("gold")).is_equal("gold")
	assert_str(ShipMoves.engine_words("none")).is_equal("no glow")
	assert_dict(ShipMoves.read("steady,tartan:wobble,none")).is_equal(ShipMoves.read(ShipMoves.PLAIN))  # (nonsense: plain)
	assert_str(ShipMoves.read("steady,blue:wobble,none")["style"]).is_equal("plume")
	for id: String in ShipMoves.STYLES:  # (every style says what made_ship.gd draws it from)
		for part: String in ["words", "hint", "jets", "wide", "long", "sparks", "lasts", "rings", "flare"]:
			assert_bool((ShipMoves.STYLES[id] as Dictionary).has(part)).is_true()


func test_its_lights_are_each_on_or_off_in_their_own_colour_with_a_brightness_and_a_blink() -> void:
	assert_str(ShipMoves.lamps_written({})).is_equal("none")
	assert_str(ShipMoves.lamps_written({"running": ""})).is_equal("running")  # (one alone, as it always was: an older ship's word)
	assert_str(ShipMoves.lamps_written({"beacon": ""})).is_equal("beacon")
	var kept := ShipMoves.lamps_written({"running": "", "search": "ffee00"}, 0.8, 0.0)
	assert_str(kept).is_equal("lamps:+:-:ffee00:0.8:0.0")
	assert_dict(ShipMoves.lamps(kept)).is_equal({"on": {"running": "", "search": "ffee00"}, "bright": 0.8, "blink": 0.0})
	assert_str(ShipMoves.read("steady,blue,%s" % kept)["lights"]).is_equal(kept)
	assert_dict(ShipMoves.lamps("beacon")).is_equal({"on": {"beacon": ""}, "bright": 0.5, "blink": 0.5})
	assert_dict(ShipMoves.lamps("none")["on"]).is_empty()
	assert_str(ShipMoves.read("steady,blue,lamps:+:x:-:0.5:0.5")["lights"]).is_equal("none")  # (nonsense: none)
	assert_str(ShipMoves.read("steady,blue,lamps:+:-:0.5")["lights"]).is_equal("none")
	assert_bool(ShipMoves.lamp_colour("search", "ffee00").is_equal_approx(Color("ffee00"))).is_true()
	assert_bool(ShipMoves.lamp_colour("beacon", "").is_equal_approx(ShipMoves.LAMPS["beacon"]["colour"])).is_true()
	assert_str(ShipMoves.lamps_words("none")).is_equal("no lights")
	assert_str(ShipMoves.lamps_words(kept)).is_equal("running lights and searchlight")
