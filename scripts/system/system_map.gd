extends Control
## The system map (concept: "The system map"): the system from above, drawn from what code knows:
## the orbits, the star (two in a binary), the planets, the asteroid belt, the extras (each kind its own mark), the wormholes and the
## ship. Pick a place and the ship flies there (picked). M or Esc closes it.

signal picked(id: String)
signal closed  ## Back pressed

const Style = preload("res://scripts/ui/style.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const WRONG := Color(0.78, 0.48, 0.32)  # where something's wrong (the system view's sour colour)
const MapView = preload("res://scripts/system/map_view.gd")
const ExtraLook = preload("res://scripts/space/extra_look.gd")

const PICK_PIXELS := 22.0
const MARGIN := 0.43  # of the shorter side: the furthest wormhole's distance from the centre

var system := {}
## The galaxy the system's in (for where its wormholes go).
var galaxy := {}
## Where the ship is now (a Callable giving a Vector3), and where it's going ("" if nowhere).
var ship_at: Callable
var destination := ""
var back: Button
## Where the trouble sends the ship, under the heading (its places ringed on the map).
var trouble: Label
var view := MapView.new()  # zoomed, turned and moved by the player
var _places := []
var _hover := ""
var _heading: Label


func _ready() -> void:
	name = "SystemMap"
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_heading = Style.label("", 26, Style.ACCENT)
	_heading.position = Vector2(48, 36)
	add_child(_heading)
	var hint := Style.label("Click a place to fly there.   Wheel: zoom   Drag: move   Right-drag: turn   M or Esc: close.", 15, Style.MUTED)
	hint.position = Vector2(48, 76)
	for line: Label in [_heading, hint]:  # (one line each, with no width of their own: wrapping squeezed them to a letter a line)
		line.autowrap_mode = TextServer.AUTOWRAP_OFF
	back = Style.button("Back  (Esc)", 18, 170)
	back.name = "Back"
	back.set_anchors_preset(Control.PRESET_TOP_RIGHT)  # (the top right corner, whatever the window's size)
	back.offset_left = -218
	back.offset_right = -48
	back.offset_top = 36
	back.offset_bottom = 80
	back.pressed.connect(closed.emit)
	add_child(back)
	add_child(hint)
	trouble = Style.label("", 17, WRONG)
	trouble.name = "Trouble"
	trouble.position = Vector2(48, 104)
	trouble.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(trouble)


## The system to show.
func show_system(sys: Dictionary, in_galaxy := {}) -> void:
	system = sys
	galaxy = in_galaxy
	_places = Galaxy.places(sys)
	view.reset()
	_heading.text = "System map: %s" % str(sys.get("name", ""))
	var still: Array = Trouble.places(sys).filter(func(id: String) -> bool: return Trouble.open_at(sys, id)).map(
		func(id: String) -> String: return str(Galaxy.place(sys, id).get("name", id)))
	trouble.text = "Put right: all its music is back." if Trouble.solved(sys) else "Something's wrong at %s: fly there and deal with it (T)." % " and ".join(still)
	queue_redraw()


func _process(delta: float) -> void:
	if visible:
		view.handle_pad(delta, size / 2.0)
		queue_redraw()


## Where a point in the system is drawn.
func to_screen(at: Vector3) -> Vector2:
	return view.apply(size / 2.0, Vector2(at.x, at.z) * _scale())


## The place drawn nearest a point on the map, if it's close enough to pick; "" if none.
func place_at(point: Vector2) -> String:
	var best := ""
	var nearest := PICK_PIXELS
	for p in _places:
		var d := point.distance_to(to_screen(p["position"]))
		if d < nearest + _dot(p):
			best = p["id"]
			nearest = d - _dot(p)
	return best


func _gui_input(event: InputEvent) -> void:
	if view.handle(event, size / 2.0):
		accept_event()
		queue_redraw()
	elif event is InputEventMouseMotion:
		var now := place_at((event as InputEventMouseMotion).position)
		if now != _hover:
			_hover = now
			queue_redraw()
	elif event is InputEventMouseButton and not event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var id := place_at((event as InputEventMouseButton).position)
		if id != "":
			accept_event()
			picked.emit(id)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.015, 0.04, 0.88))
	if system.is_empty():
		return
	var centre := to_screen(Vector3.ZERO)
	var font := get_theme_default_font()
	for body in system["planets"]:
		draw_arc(centre, float(body["orbit"]) * _scale() * view.zoom, 0, TAU, 96, Color(Style.EDGE, 0.45), 1.0, true)
	var belt: Dictionary = system.get("belt", {})
	if not belt.is_empty():
		var across := _scale() * view.zoom
		draw_arc(centre, float(belt["orbit"]) * across, 0, TAU, 128, Color(0.6, 0.55, 0.5, 0.25), maxf(float(belt["width"]) * across, 3.0), true)
	var companion: Dictionary = system.get("companion", {})
	if not companion.is_empty():
		var off := Vector3(cos(float(companion["angle"])), 0, sin(float(companion["angle"]))) * float(companion["distance"])
		draw_circle(to_screen(off), 7.0, Galaxy.colour(str(companion["colour"])))
	for p in _places:
		var at := to_screen(p["position"])
		var bright: bool = p["id"] == _hover or p["id"] == destination
		match str(p["kind"]):
			"star":
				draw_circle(at, _dot(p), Galaxy.colour(str(system["star"]["colour"])))
			"wormhole":
				var ring := Style.RESONANT if str(system.get("found", "")) == str(p["id"]) else Style.COOL  # (rung open: its own colour)
				draw_arc(at, _dot(p), 0, TAU, 32, ring if bright else Color(ring, 0.7), 2.5, true)
			"extra":  # (its kind's own mark: extra_look.gd)
				var kind := str(system.get("extras", []).filter(func(x: Dictionary) -> bool: return x["id"] == p["id"])[0].get("type", ""))
				ExtraLook.mark(self, kind, at, bright)
			_:
				var grey := float(system["planets"].filter(func(b: Dictionary) -> bool: return b["id"] == p["id"])[0]["grey"])
				draw_circle(at, _dot(p), Color(grey, grey, grey * 1.05))
		if Trouble.open_at(system, str(p["id"])):
			draw_arc(at, _dot(p) + 11.0, 0, TAU, 32, WRONG, 2.5, true)  # (where something's wrong: go here)
		if bright:
			draw_arc(at, _dot(p) + 6.0, 0, TAU, 32, Style.ACCENT, 1.5, true)
		var shown := Galaxy.shown_name(galaxy, system, p)  # (a wormhole's with where it goes, once known)
		if Trouble.open_at(system, str(p["id"])):
			shown += " · something's wrong"  # (where the trouble sends the ship)
		draw_string(font, at + Vector2(_dot(p) + 8.0, 5.0), shown, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Style.ACCENT if bright else Style.MUTED)
	if ship_at.is_valid():
		var s := to_screen(ship_at.call())
		draw_colored_polygon(PackedVector2Array([s + Vector2(0, -9), s + Vector2(7, 7), s + Vector2(-7, 7)]), Style.ACCENT)


## The size a place is drawn: the star biggest, planets by their size, wormholes as rings.
func _dot(p: Dictionary) -> float:
	match str(p["kind"]):
		"star":
			return 16.0
		"wormhole":
			return 9.0
		"extra":
			return ExtraLook.MARK_SIZE
	return 4.0 + float(p["radius"]) * 1.1


func _scale() -> float:
	var furthest := 1.0
	for p in _places:
		furthest = maxf(furthest, (p["position"] as Vector3).length())
	return minf(size.x, size.y) * MARGIN / furthest
