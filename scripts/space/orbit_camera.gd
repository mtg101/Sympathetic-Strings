extends Camera3D
## The view round the ship (concept: "The normal view is your ship, from outside"): drag with either
## mouse button to move round it, the wheel to zoom; on a pad, the right stick moves round and the
## triggers zoom. Eased, so it glides. How fast it turns and whether up is down are the player's
## options (settings.gd, "view"). The mouse over a panel (a field, a list) is the panel's, never
## the view's. Left alone a few seconds, the view can drift slowly round (drift: the title, the yard).
##
## Views (the system screen's buttons, C or the right stick's click to go through them; Russell picked
## them, 24 Dec 2026): Free (the player's, as above); Chase (behind the ship, following the way it
## faces); Cinematic (circling by itself, drifting nearer and further); Fly-by (waiting ahead of the
## ship as it sweeps past, then cutting ahead again); Wide (far out, the ship small against where it
## is); Shoulder (just behind the ship, looking the way it points: at first it looked at the
## place circled, which pulled the shot sideways). Dragging,
## zooming or a stick in any view hands it back to Free from where it is, without a jump.

signal view_changed(now: String)

const Settings = preload("res://scripts/settings.gd")

const NEAR := 4.0
const FAR := 90.0
const PITCH_LIMIT := 1.35  # (radians: nearly straight above or below)
const MOUSE_TURN := 0.006
const PAD_TURN := 2.4  # radians a second, the stick pushed all the way
const PAD_ZOOM := 3.0  # times a second, the trigger pulled all the way
const WHEEL_ZOOM := 0.75  # each notch in (sped up 24 Dec 2026: 0.88 was too slow); times the zoom speed option
const EASE := 10.0
const IDLE_SECONDS := 3.0
const VIEWS := ["free", "chase", "cinematic", "flyby", "wide", "shoulder"]
const VIEW_NAMES := {"free": "Free", "chase": "Chase", "cinematic": "Cinematic", "flyby": "Fly-by", "wide": "Wide", "shoulder": "Shoulder"}
const PLACED_VIEWS := ["flyby", "shoulder"]  # (placed by a point, not by going round the ship)
const CHASE_EASE := 3.0  # (slower than the player's own view: the ship's turns are swung through, not jerked)
const PLACED_EASE := 4.0

## What the view goes round.
var target: Node3D
var yaw := 0.6
var pitch := -0.25
var distance := 12.0
## The view's sideways and up shift as a share of its distance (h_offset, v_offset kept in step), so the
## target stays at the same place on the screen however far it's zoomed (the yard: beside its fields;
## a fixed shift slid the ship behind them when zoomed out, Russell, 24 Dec). Zero: no shift.
var offset_share := Vector2.ZERO
## Radians a second the view drifts round once it's been left alone (0: it stays put).
var drift := 0.0
## Which view (VIEWS); set_view() to change it.
var view := "free"
var _shown_yaw := 0.6
var _shown_pitch := -0.25
var _shown_distance := 12.0
var _dragging := false
var _idle := 0.0
var _clock := 0.0
var _shown_spot := Vector3.ZERO  # (the placed views: where the view is, and the point it looks at)
var _shown_look := Vector3.ZERO
var _flyby_spot := Vector3.ZERO
var _flyby_set := false
var _flyby_side := 1.0
var _last_target := Vector3.ZERO
var _speed := 0.0


func _ready() -> void:
	near = 0.1
	far = 20000.0
	fov = 60.0
	snap()


## Puts the view where it's aimed at once, without easing (a new scene, or a test).
func snap() -> void:
	_shown_yaw = yaw
	_shown_pitch = pitch
	_shown_distance = distance
	_place()


## Changes the view (one of VIEWS), from where the view is now.
func set_view(next: String) -> void:
	if next == view or not next in VIEWS:
		return
	if view in PLACED_VIEWS:
		_adopt()
	view = next
	if next in PLACED_VIEWS:
		_shown_spot = global_position
		_shown_look = target.global_position if _has_target() else Vector3.ZERO
		_flyby_set = false
	view_changed.emit(view)


## The next view along (C, or the right stick's click).
func next_view() -> void:
	set_view(VIEWS[(VIEWS.find(view) + 1) % VIEWS.size()])


## The player's hand on the view: back to Free, from where it is.
func take_over() -> void:
	if view != "free":
		set_view("free")


## Going round the ship from where the view is now (leaving a placed view without a jump).
func _adopt() -> void:
	if not _has_target():
		return
	var offset := global_position - target.global_position
	distance = clampf(offset.length(), NEAR, FAR)
	pitch = clampf(-asin(clampf(offset.y / maxf(offset.length(), 0.001), -1.0, 1.0)), -PITCH_LIMIT, PITCH_LIMIT)
	yaw = atan2(offset.x, offset.z)
	snap()


## Moves round by mouse-sized steps (also what the tests call).
func turn(dx: float, dy: float) -> void:
	var speed := float(Settings.value("view", "turn_speed"))
	var flip := -1.0 if bool(Settings.value("view", "invert_y")) else 1.0  # (dragging down lifts the view up over the ship)
	yaw -= dx * MOUSE_TURN * speed
	pitch = clampf(pitch - dy * MOUSE_TURN * speed * flip, -PITCH_LIMIT, PITCH_LIMIT)


## Zooms: below 1 comes closer, above 1 goes further out.
func zoom(by: float) -> void:
	distance = clampf(distance * by, NEAR, FAR)


## A step of the wheel or trigger, sped up or slowed by the player's zoom speed (inward if steps is
## above 0).
func zoom_steps(base: float, steps: float) -> void:
	zoom(pow(base, steps * float(Settings.value("view", "zoom_speed"))))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var press := event as InputEventMouseButton
		if press.pressed and _over_panel():
			return
		_idle = 0.0
		if press.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			_dragging = press.pressed
		elif press.pressed and press.button_index == MOUSE_BUTTON_WHEEL_UP:
			take_over()
			zoom_steps(WHEEL_ZOOM, 1.0)
		elif press.pressed and press.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			take_over()
			zoom_steps(WHEEL_ZOOM, -1.0)
	elif event is InputEventMouseMotion and _dragging:
		_idle = 0.0
		take_over()
		var motion := event as InputEventMouseMotion
		turn(motion.relative.x, motion.relative.y)


## Whether the mouse is over a panel or anything else on screen that takes the mouse.
func _over_panel() -> bool:
	return is_inside_tree() and get_viewport().gui_get_hovered_control() != null


func _process(delta: float) -> void:
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if stick.length() > 0.2:
		_idle = 0.0
		take_over()
		turn(stick.x * PAD_TURN * delta / MOUSE_TURN, stick.y * PAD_TURN * delta / MOUSE_TURN)
	var pull := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
	if absf(pull) > 0.1:
		_idle = 0.0
		take_over()
		zoom_steps(PAD_ZOOM, -pull * delta)
	_idle += delta
	_clock += delta
	if _has_target() and delta > 0.0:
		_speed = lerpf(_speed, target.global_position.distance_to(_last_target) / delta, 0.1)
		_last_target = target.global_position
	if view in PLACED_VIEWS:
		_place_by_point(delta)
		return
	_aim(delta)
	var t := 1.0 - exp((CHASE_EASE if view == "chase" else EASE) * -delta)
	_shown_yaw = lerpf(_shown_yaw, yaw, t)
	_shown_pitch = lerpf(_shown_pitch, pitch, t)
	_shown_distance = lerpf(_shown_distance, distance, t)
	if offset_share != Vector2.ZERO:
		h_offset = offset_share.x * _shown_distance
		v_offset = offset_share.y * _shown_distance
	_place()


## Where the views that go round the ship aim, this frame.
func _aim(delta: float) -> void:
	match view:
		"free":
			if drift != 0.0 and _idle > IDLE_SECONDS and not _dragging:
				yaw += drift * delta
		"chase":
			if _has_target():
				var back := target.global_basis.z  # (the ship faces -z)
				yaw = _shown_yaw + wrapf(atan2(back.x, back.z) - _shown_yaw, -PI, PI)
			pitch = -0.18
			distance = 11.0
		"cinematic":
			yaw += 0.12 * delta
			distance = 15.0 + 6.0 * sin(_clock * 0.07)
			pitch = -0.25 + 0.2 * sin(_clock * 0.05)
		"wide":
			yaw += 0.03 * delta
			distance = 70.0
			pitch = -0.45


## Fly-by and Shoulder: the view put at a point, looking at another.
func _place_by_point(delta: float) -> void:
	if not _has_target() or not is_inside_tree():
		return
	var ship_at := target.global_position
	var forward := -target.global_basis.z
	var side := forward.cross(Vector3.UP).normalized()
	if view == "shoulder":
		var aim := ship_at + forward * 60.0  # (the way it points; on a trip, that's where it's going)
		var t := 1.0 - exp(-PLACED_EASE * delta)
		_shown_spot = _shown_spot.lerp(ship_at - forward * 7.0 + Vector3.UP * 2.2 + side * 1.8, t)
		_shown_look = _shown_look.lerp(aim, t)
	else:
		if not _flyby_set or flyby_passed(_flyby_spot, ship_at, forward):
			_flyby_spot = flyby_spot(ship_at, forward, _speed, _flyby_side)
			_flyby_side = -_flyby_side  # (the next pass on the other side)
			_flyby_set = true
		_shown_spot = _flyby_spot
		_shown_look = ship_at
	global_position = _shown_spot
	if _shown_spot.distance_to(_shown_look) > 0.01:
		look_at(_shown_look, Vector3.UP)


## Where Fly-by waits: ahead of the ship by how fast it's going (a few seconds on), off to one side
## and a little above.
static func flyby_spot(ship_at: Vector3, forward: Vector3, speed: float, side_sign: float) -> Vector3:
	var ahead := clampf(speed * 2.5, 14.0, 160.0)
	var side := forward.cross(Vector3.UP).normalized()
	return ship_at + forward * ahead + side * side_sign * (4.0 + ahead * 0.08) + Vector3.UP * 1.5


## Whether the ship has gone well past where Fly-by waits (or it's been left far behind): time to cut ahead.
static func flyby_passed(spot: Vector3, ship_at: Vector3, forward: Vector3) -> bool:
	var to_spot := spot - ship_at
	return to_spot.dot(forward) < -10.0 or to_spot.length() > 220.0


func _has_target() -> bool:
	return target != null and is_instance_valid(target) and target.is_inside_tree()


func _place() -> void:
	if not _has_target() or not is_inside_tree():
		return
	var centre := target.global_position
	var offset := Vector3(sin(_shown_yaw) * cos(_shown_pitch), -sin(_shown_pitch), cos(_shown_yaw) * cos(_shown_pitch)) * _shown_distance
	global_position = centre + offset
	look_at(centre, Vector3.UP)
