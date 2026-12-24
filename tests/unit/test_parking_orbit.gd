extends GdUnitTestSuite

const ParkingOrbit = preload("res://scripts/space/parking_orbit.gd")


func test_the_circle_keeps_its_distance_and_moves_on() -> void:
	var centre := Vector3(30, 0, -12)
	var radius := ParkingOrbit.radius_for(3.0)
	var start := ParkingOrbit.point(centre, radius, 0.4)
	var later := ParkingOrbit.point(centre, radius, 0.4 + ParkingOrbit.turned(radius, 2.0))
	assert_float(start.distance_to(centre)).is_equal_approx(radius, 0.001)
	assert_float(later.distance_to(centre)).is_equal_approx(radius, 0.001)
	assert_float(start.distance_to(later)).is_equal_approx(ParkingOrbit.SPEED * 2.0, 0.05)


func test_joining_the_circle_where_the_ship_is() -> void:
	var centre := Vector3(-5, 0, 8)
	var at := centre + Vector3(3, 0, 4) * 2.0
	var angle := ParkingOrbit.angle_of(centre, at)
	assert_vector(ParkingOrbit.point(centre, 10.0, angle)).is_equal_approx(at, Vector3.ONE * 0.001)


func test_the_ship_faces_along_the_circle() -> void:
	var angle := 1.1
	var outward := ParkingOrbit.point(Vector3.ZERO, 1.0, angle)
	assert_float(ParkingOrbit.heading(angle).dot(outward)).is_equal_approx(0.0, 0.001)
	var ahead := ParkingOrbit.point(Vector3.ZERO, 1.0, angle + 0.01) - outward
	assert_float(ParkingOrbit.heading(angle).dot(ahead.normalized())).is_greater(0.99)
