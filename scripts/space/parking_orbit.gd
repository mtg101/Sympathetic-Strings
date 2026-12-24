extends RefCounted
## The ship's circle round the place it's at, when it isn't flying anywhere: in space nothing sits
## still (Russell, 24 Dec 2026). A flat circle, as far out as a trip stops short (flight.gd), at a
## gentle, steady speed, so a big place's circle takes longer.

const SPEED := 1.5  # units a second along the circle


## How far out the circle is round a place of this size (where a trip stops, flight.gd).
static func radius_for(place_radius: float) -> float:
	return place_radius * 2.5 + 4.0


## The angle round centre that point is at (where the ship joins the circle).
static func angle_of(centre: Vector3, at: Vector3) -> float:
	return atan2(at.z - centre.z, at.x - centre.x)


## How far round the circle (radians) a number of seconds takes the ship.
static func turned(radius: float, seconds: float) -> float:
	return SPEED * seconds / maxf(radius, 0.001)


static func point(centre: Vector3, radius: float, angle: float) -> Vector3:
	return centre + Vector3(cos(angle), 0.0, sin(angle)) * radius


## The way the ship faces at that angle: along the circle.
static func heading(angle: float) -> Vector3:
	return Vector3(-sin(angle), 0.0, cos(angle))
