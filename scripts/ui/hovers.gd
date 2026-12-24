extends CanvasLayer
## Every hover in the game, drawn as a card (Russell, 24 Dec 2026: Godot's own tooltip didn't look
## like KTBT's): Godot's plain tooltip is never shown (project.godot's tooltip delay is an hour), and
## this, Game's child, shows a card instead for whatever's under the mouse with a tooltip_text, after
## DELAY: a heading (the control's "hover_heading", or its own words if short) in Orbitron beside a
## brass bar, the hover's words in a column under it, on a solid deep blue card with a brass edge.
## From KTBT's ui/hovers.gd, cut down. A click or a key hides it till the mouse moves on.

const Style = preload("res://scripts/ui/style.gd")

const DELAY := 0.45
const WIDTH := 400.0
const OFFSET := Vector2(16, 24)  # below and right of the mouse, so it's never under it
const MARGIN := 12.0  # kept this far inside the window's edges

var card: PanelContainer = null  # the card that's up, if one is
var _owner_id := 0
var _waited := 0.0
var _held := false


func _ready() -> void:
	layer = 120  # (over everything, the menus included)
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	var found := hovered_owner(get_viewport().gui_get_hovered_control())
	var id := found.get_instance_id() if found != null else 0
	if id != _owner_id:
		hide_card()
		_owner_id = id
		_waited = 0.0
		_held = false
	if found == null or _held:
		return
	if card == null:
		_waited += delta
		if _waited >= DELAY:
			show_card(found)
	if card != null:
		_place(get_viewport().get_mouse_position())


func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventKey) and event.is_pressed():
		hide_card()
		_held = true


## The control whose hover it is: the one under the mouse, or the nearest above it with a tooltip_text.
static func hovered_owner(under: Control) -> Control:
	var at: Node = under
	while at is Control:
		if (at as Control).tooltip_text.strip_edges() != "":
			return at
		at = at.get_parent()
	return null


## A hover's heading: the one set on it ("hover_heading"), or its own words if they're short.
static func heading_for(control: Control) -> String:
	if control.has_meta("hover_heading"):
		return str(control.get_meta("hover_heading"))
	var own := ""
	if control is Label:
		own = (control as Label).text
	elif control is Button:
		own = (control as Button).text
	own = own.strip_edges()
	return own if own != "" and own.length() <= 36 and not "\n" in own else ""


## The card for a heading and words.
static func make_card(heading: String, words: String) -> PanelContainer:
	var made := PanelContainer.new()
	made.name = "HoverCard"
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ground := StyleBoxFlat.new()
	ground.bg_color = Color(0.035, 0.045, 0.11)
	ground.border_color = Color(Style.ACCENT, 0.55)
	ground.set_border_width_all(1)
	ground.set_corner_radius_all(8)
	ground.set_content_margin_all(14)
	ground.shadow_color = Color(0, 0, 0, 0.55)
	ground.shadow_size = 10
	made.add_theme_stylebox_override("panel", ground)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	column.custom_minimum_size = Vector2(WIDTH, 0)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	made.add_child(column)
	if heading != "":
		var top := PanelContainer.new()
		var stripe := StyleBoxFlat.new()
		stripe.bg_color = Color(0.07, 0.08, 0.17)
		stripe.border_color = Style.ACCENT
		stripe.border_width_left = 4
		stripe.content_margin_left = 10
		stripe.content_margin_top = 4
		stripe.content_margin_bottom = 5
		top.add_theme_stylebox_override("panel", stripe)
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var said := Label.new()
		said.name = "HoverHeading"
		said.text = heading
		said.add_theme_font_override("font", Style.HEADING_FONT)
		said.add_theme_font_size_override("font_size", 16)
		said.add_theme_color_override("font_color", Style.ACCENT)
		top.add_child(said)
		column.add_child(top)
	var body := Label.new()
	body.name = "HoverWords"
	body.text = words
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(WIDTH, 0)
	body.add_theme_font_size_override("font_size", 15)
	body.add_theme_color_override("font_color", Style.WORDS)
	body.add_theme_constant_override("line_spacing", 3)
	column.add_child(body)
	return made


func show_card(control: Control) -> void:
	hide_card()
	card = make_card(heading_for(control), control.tooltip_text)
	add_child(card)
	card.reset_size()
	_place(get_viewport().get_mouse_position())


func hide_card() -> void:
	if card != null:
		card.queue_free()
		card = null


## Beside the mouse, kept inside the window (to the left of it or above it if there's no room).
func _place(mouse: Vector2) -> void:
	var screen := get_viewport().get_visible_rect().size
	var box := card.get_combined_minimum_size()
	var at := mouse + OFFSET
	if at.x + box.x > screen.x - MARGIN:
		at.x = mouse.x - OFFSET.x - box.x
	if at.y + box.y > screen.y - MARGIN:
		at.y = mouse.y - 8.0 - box.y
	card.position = at.clamp(Vector2(MARGIN, MARGIN), (screen - box - Vector2(MARGIN, MARGIN)).max(Vector2(MARGIN, MARGIN)))
