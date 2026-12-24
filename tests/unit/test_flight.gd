extends GdUnitTestSuite
## A trip in a system: code sets how long it takes, it stops short of the place, it swings wide of
## the star, and it arrives.

const Flight = preload("res://scripts/space/flight.gd")


func test_the_time_grows_with_distance_within_its_limits() -> void:
	var near := Flight.plan(Vector3(100, 0, 0), Vector3(130, 0, 0), 2.0, 10.0)
	var far := Flight.plan(Vector3(100, 0, 0), Vector3(-400, 0, 300), 2.0, 10.0)
	assert_float(near.seconds).is_equal(Flight.SECONDS_MIN)
	assert_float(far.seconds).is_greater(near.seconds)
	assert_float(Flight.plan(Vector3(5000, 0, 0), Vector3(-5000, 0, 0), 2.0, 10.0).seconds).is_equal(Flight.SECONDS_MAX)


func test_it_stops_short_of_the_place_by_its_size() -> void:
	var trip := Flight.plan(Vector3(0, 0, 200), Vector3(0, 0, 100), 4.0, 10.0)
	assert_float(trip.to.distance_to(Vector3(0, 0, 100))).is_equal_approx(4.0 * 2.5 + 4.0, 0.001)


func test_a_trip_across_the_star_swings_wide_of_it() -> void:
	var trip := Flight.plan(Vector3(-150, 0, 0), Vector3(150, 0, 0), 2.0, 12.0)
	for i in 21:
		assert_float(trip.point(i / 20.0).length()).is_greater(12.0 * 1.5)


func test_it_arrives_and_says_so() -> void:
	var trip := Flight.plan(Vector3(100, 0, 0), Vector3(200, 0, 50), 2.0, 10.0, "p2")
	assert_str(trip.destination).is_equal("p2")
	assert_bool(trip.advance(trip.seconds / 2.0)).is_false()
	assert_float(trip.thrust()).is_greater(0.5)
	assert_bool(trip.advance(trip.seconds)).is_true()
	assert_vector(trip.where()).is_equal_approx(trip.to, Vector3.ONE * 0.001)
	assert_int(trip.seconds_left()).is_equal(0)
