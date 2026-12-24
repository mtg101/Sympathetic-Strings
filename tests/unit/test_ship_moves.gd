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
