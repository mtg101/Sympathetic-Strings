extends Control
## The galaxy map (concept: "The galaxy map"): the systems you know and the wormholes joining them.
## Each wormhole not yet taken is a line to a blank: nothing about what's beyond until you're near
## it. Pick a known system to go there (picked; autopilot through known systems comes with jumping).
## G or Esc closes it.

signal picked(id: String)

const Style = preload("res://scripts/ui/style.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")

const SPACING := 1.0  # pixels per unit of the galaxy map's own positions
const LINE := 120.0  # how long an untaken wormhole's line is drawn
const PICK_PIXELS := 24.0

var galaxy := {}
var here := ""
var _hover := ""
var _heading: Label


func _ready() -> void:
	name = "GalaxyMap"
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_heading = Style.label("Galaxy map", 26, Style.ACCENT)
	_heading.position = Vector2(48, 36)
	add_child(_heading)
	var hint := Style.label("The systems you know, and the wormholes out of them. One not yet taken leads to a blank.   G or Esc: close.", 15, Style.MUTED)
	hint.position = Vector2(48, 76)
	add_child(hint)


## The galaxy to show, centred on the system the ship's in.
func show_galaxy(whole: Dictionary, current: String) -> void:
	galaxy = whole
	here = current
	queue_redraw()


## Where a known system is drawn.
func to_screen(id: String) -> Vector2:
	var at: Array = galaxy["systems"][id]["at"]
	var centre_at: Array = galaxy["systems"][here]["at"]
	return size / 2.0 + Vector2(float(at[0]) - float(centre_at[0]), float(at[1]) - float(centre_at[1])) * SPACING


## The known system drawn nearest a point, if close enough to pick; "" if none.
func system_at(point: Vector2) -> String:
	for id in galaxy.get("known", []):
		if point.distance_to(to_screen(str(id))) < PICK_PIXELS:
			return str(id)
	return ""


## Where the blank at the end of an untaken wormhole's line is drawn.
func blank_for(id: String, hole: Dictionary) -> Vector2:
	return to_screen(id) + Vector2(cos(float(hole["angle"])), sin(float(hole["angle"]))) * LINE


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var now := system_at((event as InputEventMouseMotion).position)
		if now != _hover:
			_hover = now
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var id := system_at((event as InputEventMouseButton).position)
		if id != "":
			accept_event()
			picked.emit(id)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.015, 0.04, 0.9))
	if galaxy.is_empty():
		return
	var font := get_theme_default_font()
	for id in galaxy["known"]:
		var sys: Dictionary = galaxy["systems"][str(id)]
		for hole in sys["wormholes"]:
			var to := str(hole.get("to", ""))
			if to != "" and galaxy["known"].has(to):
				draw_line(to_screen(str(id)), to_screen(to), Color(Style.COOL, 0.8), 2.0, true)
			else:
				var blank := blank_for(str(id), hole)
				draw_dashed_line(to_screen(str(id)), blank, Color(Style.COOL, 0.6), 2.0, 8.0, true)
				draw_arc(blank, 11.0, 0, TAU, 32, Color(Style.COOL, 0.6), 1.5, true)
				draw_string(font, blank + Vector2(-4.5, 6.0), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(Style.COOL, 0.7))
	for id in galaxy["known"]:
		var sys: Dictionary = galaxy["systems"][str(id)]
		var at := to_screen(str(id))
		draw_circle(at, 10.0, Galaxy.colour(str(sys["star"]["colour"])))
		var bright: bool = str(id) == here or str(id) == _hover
		if str(id) == here:
			draw_arc(at, 17.0, 0, TAU, 32, Style.ACCENT, 2.0, true)
		var called := str(sys["name"]) + ("  (you are here)" if str(id) == here else "")
		draw_string(font, at + Vector2(22, 6), called, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Style.ACCENT if bright else Style.WORDS)
