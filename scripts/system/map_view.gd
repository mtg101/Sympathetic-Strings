extends RefCounted
## How a map is looked at: zoomed, turned and moved about, shared by the system and galaxy maps. The
## wheel (or a pad's triggers) zooms on the point under the mouse, at the player's zoom speed;
## dragging with the right button (or the right stick) turns the map about the screen's middle;
## dragging with the left button moves it. A left click that didn't drag is still a pick: handle()
## says when an event was the view's, so the map leaves it alone.

const Settings = preload("res://scripts/settings.gd")

const ZOOM_MIN := 0.4
const ZOOM_MAX := 8.0
const WHEEL := 0.8  # each notch in (times the zoom speed option)
const PAD_ZOOM := 3.0  # times a second, the trigger pulled all the way
const PAD_TURN := 2.0  # radians a second, the stick pushed all the way
const MOUSE_TURN := 0.006  # radians a pixel
const DRAG_PIXELS := 6.0  # moved further than this between press and release: a drag, not a click

var zoom := 1.0
var turn := 0.0
var pan := Vector2.ZERO  # where the map's own middle is drawn, from the screen's middle
var _button := MOUSE_BUTTON_NONE
var _dragged := 0.0


## Back to the map as it opens: unzoomed, unturned, centred.
func reset() -> void:
	zoom = 1.0
	turn = 0.0
	pan = Vector2.ZERO


## Where a point on the map (pixels from its middle, unzoomed) is drawn on a screen whose middle is centre.
func apply(centre: Vector2, offset: Vector2) -> Vector2:
	return centre + pan + offset.rotated(turn) * zoom


## Zooms by a factor, keeping what's under point where it is.
func zoom_at(by: float, point: Vector2, centre: Vector2) -> void:
	var now := clampf(zoom * by, ZOOM_MIN, ZOOM_MAX)
	var from_middle := point - centre - pan
	pan = point - centre - from_middle * (now / zoom)
	zoom = now


## Turns the map about the screen's middle.
func turn_by(angle: float) -> void:
	turn += angle
	pan = pan.rotated(angle)


## Takes the mouse's part in the view; true if the event was the view's (a wheel notch, a drag or the
## end of one), so the map shouldn't pick with it.
func handle(event: InputEvent, centre: Vector2) -> bool:
	if event is InputEventMouseButton:
		var press := event as InputEventMouseButton
		if press.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if press.pressed:
				var steps := 1.0 if press.button_index == MOUSE_BUTTON_WHEEL_UP else -1.0
				zoom_at(pow(WHEEL, -steps * _speed()), press.position, centre)
			return true
		if press.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			if press.pressed:
				_button = press.button_index
				_dragged = 0.0
				return press.button_index == MOUSE_BUTTON_RIGHT
			var was_drag := _dragged > DRAG_PIXELS or press.button_index == MOUSE_BUTTON_RIGHT
			_button = MOUSE_BUTTON_NONE
			return was_drag
	elif event is InputEventMouseMotion and _button != MOUSE_BUTTON_NONE:
		var motion := event as InputEventMouseMotion
		_dragged += motion.relative.length()
		if _dragged <= DRAG_PIXELS:
			return false
		if _button == MOUSE_BUTTON_LEFT:
			pan += motion.relative
		else:
			turn_by(motion.relative.x * MOUSE_TURN)
		return true
	return false


## A pad's part, every frame: the triggers zoom on the middle, the right stick turns. True if it moved.
func handle_pad(delta: float, centre: Vector2) -> bool:
	var moved := false
	var pull := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
	if absf(pull) > 0.1:
		zoom_at(pow(PAD_ZOOM, pull * delta * _speed()), centre, centre)
		moved = true
	var stick := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	if absf(stick) > 0.2:
		turn_by(stick * PAD_TURN * delta)
		moved = true
	return moved


func _speed() -> float:
	return float(Settings.value("view", "zoom_speed"))
