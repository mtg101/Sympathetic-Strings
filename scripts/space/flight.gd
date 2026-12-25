extends RefCounted
## A trip between two places in a system, worked out by code (concept: "Flying"): how long it takes,
## and the way, a curve that swings wide of the star rather than through it. Code setting the time
## is what lets the distance hide what's still being made (golden rule 2).

const Flight = preload("res://scripts/space/flight.gd")  # (itself: what plan() makes)

const SECONDS_MIN := 3.0
const SECONDS_MAX := 18.0
const UNITS_PER_SECOND := 45.0  # (plus the starting second: a short hop still takes a moment)
const EASE_IN := 0.25  # of the trip's time spent getting up to speed
const BRAKE := 0.12  # of its time spent slowing at the end
const ARRIVE_SPEED := 0.35  # of full speed, as it arrives (swung into its circling from there)

var from := Vector3.ZERO
var to := Vector3.ZERO
var bend := Vector3.ZERO  # the curve's middle point (a quadratic curve through from, bend, to)
var seconds := 1.0
var elapsed := 0.0
var destination := ""  # the place's id


## A trip from where the ship is to a place: stopping short of it by its size, and clear of a star
## of star_radius at the centre.
static func plan(start: Vector3, place_at: Vector3, place_radius: float, star_radius: float, place_id := "") -> Flight:
	var trip := Flight.new()
	var away := start - place_at
	if away.length() < 0.001:
		away = Vector3.BACK
	trip.from = start
	trip.to = place_at + away.normalized() * (place_radius * 2.5 + 4.0)
	trip.destination = place_id
	trip.seconds = clampf(1.0 + trip.from.distance_to(trip.to) / UNITS_PER_SECOND, SECONDS_MIN, SECONDS_MAX)
	trip.bend = (trip.from + trip.to) / 2.0
	var clearance := star_radius * 2.0 + 6.0
	var nearest := closest_to_centre(trip.from, trip.to)
	if nearest.length() < clearance:
		# Bent out sideways from the line, away from the star (a line straight through it: either side).
		var side := nearest if nearest.length() > 0.5 else (trip.to - trip.from).cross(Vector3.UP)
		side = side.normalized()
		var along := trip.bend - side * trip.bend.dot(side)
		trip.bend = along + side * clearance * 2.2  # (the curve passes about halfway to its middle point)
	return trip


## The point on the straight line between a and b nearest the star at the centre.
static func closest_to_centre(a: Vector3, b: Vector3) -> Vector3:
	var along := b - a
	var t := clampf(-a.dot(along) / maxf(along.length_squared(), 0.0001), 0.0, 1.0)
	return a + along * t


## Moves the trip on; true once it's arrived.
func advance(delta: float) -> bool:
	elapsed = minf(elapsed + delta, seconds)
	return done()


func done() -> bool:
	return elapsed >= seconds


## How far through, 0 to 1: speeding up over the first quarter, cruising, then braking only at the very end and
## still moving as it arrives (Russell, 25 Dec 2026: a long slow crawl up to a place, close but not yet there).
func progress() -> float:
	return eased(elapsed / seconds)


## The way's fraction covered at a fraction t of the time: speed rising to full over EASE_IN, full till BRAKE
## from the end, then falling to ARRIVE_SPEED of full.
static func eased(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	var whole := EASE_IN / 2.0 + (1.0 - EASE_IN - BRAKE) + BRAKE * (1.0 + ARRIVE_SPEED) / 2.0
	var gone := 0.0
	if t < EASE_IN:
		gone = t * t / (2.0 * EASE_IN)
	elif t < 1.0 - BRAKE:
		gone = EASE_IN / 2.0 + (t - EASE_IN)
	else:
		var into := t - (1.0 - BRAKE)
		gone = EASE_IN / 2.0 + (1.0 - EASE_IN - BRAKE) + into - (1.0 - ARRIVE_SPEED) * into * into / (2.0 * BRAKE)
	return gone / whole


## Where the ship is now.
func where() -> Vector3:
	return point(progress())


## A point on the way, 0 the start and 1 the end.
func point(t: float) -> Vector3:
	return from.lerp(bend, t).lerp(bend.lerp(to, t), t)


## Which way the ship's going now.
func heading() -> Vector3:
	var ahead := point(minf(progress() + 0.01, 1.0)) - point(maxf(progress() - 0.01, 0.0))
	return ahead.normalized() if ahead.length() > 0.0001 else (to - from).normalized()


## How hard the engines push: up as it sets off, down as it arrives.
func thrust() -> float:
	var t := elapsed / seconds
	return clampf(minf(t, 1.0 - t) * 5.0, 0.0, 1.0)


## The seconds left, rounded up.
func seconds_left() -> int:
	return ceili(seconds - elapsed)
