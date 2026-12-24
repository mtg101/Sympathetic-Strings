extends Camera3D
## The view round the ship (concept: "The normal view is your ship, from outside"): drag with either
## mouse button to move round it, the wheel to zoom; on a pad, the right stick moves round and the
## triggers zoom. Eased, so it glides. How fast it turns and whether up is down are the player's
## options (settings.gd, "view"). The mouse over a panel (a field, a list) is the panel's, never
## the view's. Left alone a few seconds, the view can drift slowly round (drift: the title, the yard).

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

## What the view goes round.
var target: Node3D
var yaw := 0.6
var pitch := -0.25
var distance := 12.0
## Radians a second the view drifts round once it's been left alone (0: it stays put).
var drift := 0.0
var _shown_yaw := 0.6
var _shown_pitch := -0.25
var _shown_distance := 12.0
var _dragging := false
var _idle := 0.0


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
			zoom_steps(WHEEL_ZOOM, 1.0)
		elif press.pressed and press.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_steps(WHEEL_ZOOM, -1.0)
	elif event is InputEventMouseMotion and _dragging:
		_idle = 0.0
		var motion := event as InputEventMouseMotion
		turn(motion.relative.x, motion.relative.y)


## Whether the mouse is over a panel or anything else on screen that takes the mouse.
func _over_panel() -> bool:
	return is_inside_tree() and get_viewport().gui_get_hovered_control() != null


func _process(delta: float) -> void:
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if stick.length() > 0.2:
		_idle = 0.0
		turn(stick.x * PAD_TURN * delta / MOUSE_TURN, stick.y * PAD_TURN * delta / MOUSE_TURN)
	var pull := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
	if absf(pull) > 0.1:
		_idle = 0.0
		zoom_steps(PAD_ZOOM, -pull * delta)
	_idle += delta
	if drift != 0.0 and _idle > IDLE_SECONDS and not _dragging:
		yaw += drift * delta
	var t := 1.0 - exp(-EASE * delta)
	_shown_yaw = lerpf(_shown_yaw, yaw, t)
	_shown_pitch = lerpf(_shown_pitch, pitch, t)
	_shown_distance = lerpf(_shown_distance, distance, t)
	_place()


func _place() -> void:
	if target == null or not is_instance_valid(target) or not target.is_inside_tree() or not is_inside_tree():
		return
	var centre := target.global_position
	var offset := Vector3(sin(_shown_yaw) * cos(_shown_pitch), -sin(_shown_pitch), cos(_shown_yaw) * cos(_shown_pitch)) * _shown_distance
	global_position = centre + offset
	look_at(centre, Vector3.UP)
