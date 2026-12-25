extends GdUnitTestSuite
## How a made ship moves (ship_moves.gd): kept as one string beside its look and read back, anything
## unknown (or an older journey with none) as plain.

const ShipMoves = preload("res://scripts/ship/ship_moves.gd")


func test_how_it_moves_is_kept_as_one_string_and_read_back() -> void:
	assert_str(ShipMoves.written("swims", "none", "running")).is_equal("swims,none,running")
	assert_dict(ShipMoves.read("graceful,violet,beacon")).is_equal({"flies": "graceful", "engines": "violet", "lights": "beacon"})


func test_nonsense_or_nothing_reads_as_plain() -> void:
	var plain := ShipMoves.read(ShipMoves.PLAIN)
	assert_dict(ShipMoves.read("")).is_equal(plain)
	assert_dict(ShipMoves.read("hops,tartan")).is_equal(plain)


func test_the_facing_and_engine_place_are_kept_on_the_end_only_when_chosen() -> void:
	assert_dict(ShipMoves.placed("swims,none,running")).is_equal({"turn": 0, "placed": false, "across": 0.0, "up": 0.0})
	var old := ShipMoves.placed("steady,blue,none")
	assert_str(ShipMoves.written("steady", "blue", "none", old)).is_equal("steady,blue,none")  # (older saves read and written as they were)
	var turned := ShipMoves.written("steady", "blue", "none", {"turn": 450, "placed": false})
	assert_str(turned).is_equal("steady,blue,none,90,,")
	assert_dict(ShipMoves.placed(turned)).is_equal({"turn": 90, "placed": false, "across": 0.0, "up": 0.0})
	assert_dict(ShipMoves.read(turned)).is_equal(ShipMoves.read("steady,blue,none"))
	var put := ShipMoves.written("heavy", "amber", "beacon", {"turn": 0, "placed": true, "across": -0.5, "up": 3.0})
	assert_str(put).is_equal("heavy,amber,beacon,0,-0.5,1.0")
	assert_dict(ShipMoves.placed(put)).is_equal({"turn": 0, "placed": true, "across": -0.5, "up": 1.0})
	assert_dict(ShipMoves.placed("steady,blue,none,sideways,a,b")).is_equal(ShipMoves.placed(""))  # (nonsense: nothing chosen)
