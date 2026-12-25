extends RefCounted
## The game's look for words and panels: deep blue-black panels, a warm brass accent (the strings),
## pale words. One place, so every screen matches. Two fonts (SIL Open Font License, fonts/): Exo 2
## for everything (the project's default font, so it's everywhere unless told otherwise), Orbitron for
## headings, the gold words at HEADING_SIZE or more and the big buttons (BIG_BUTTON or more).

const INK := Color(0.02, 0.025, 0.06)
const PANEL := Color(0.05, 0.06, 0.13, 0.88)
const EDGE := Color(0.32, 0.36, 0.55, 0.7)
const ACCENT := Color(0.93, 0.74, 0.42)  # brass: the strings
const COOL := Color(0.55, 0.78, 0.95)  # the wormholes, what's not known yet
const RESONANT := Color(0.86, 0.58, 0.96)  # a wormhole rung open by a system put right: its own colour, in space and on the maps
const WORDS := Color(0.9, 0.91, 0.95)
const MUTED := Color(0.62, 0.65, 0.75)
const WARN := Color(0.95, 0.45, 0.4)
const BODY_FONT := preload("res://fonts/exo2/Exo2.ttf")
const HEADING_FONT := preload("res://fonts/orbitron/Orbitron.ttf")
const HEADING_SIZE := 22
const BIG_BUTTON := 24


## Gives a control a hover (drawn as a card by hovers.gd), with a heading if given (else its own
## words, if short); a label is made to take the mouse for it.
static func tip(control: Control, text: String, heading := "") -> void:
	control.tooltip_text = text
	if heading != "":
		control.set_meta("hover_heading", heading)
	if control is Label:
		control.mouse_filter = Control.MOUSE_FILTER_STOP
		control.mouse_default_cursor_shape = Control.CURSOR_HELP


## A field's box: dark, finely edged; brass-edged when it's being typed in (bottom: room under the words).
static func field_box(focused: bool, bottom := 6.0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.02, 0.025, 0.06, 0.85 if not focused else 0.98)
	box.border_color = ACCENT if focused else Color(EDGE, 0.5)
	box.set_border_width_all(1)
	box.set_corner_radius_all(5)
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 6
	box.content_margin_bottom = bottom
	return box


## A typed-in field in the game's look (LineEdit or TextEdit).
static func field_look(field: Control) -> void:
	field.add_theme_stylebox_override("normal", field_box(false))
	field.add_theme_stylebox_override("focus", field_box(true))
	field.add_theme_stylebox_override("read_only", field_box(false))
	field.add_theme_font_size_override("font_size", 16)
	field.add_theme_color_override("font_color", WORDS)
	field.add_theme_color_override("font_placeholder_color", Color(MUTED, 0.45))
	field.add_theme_color_override("caret_color", ACCENT)


## A panel's box: rounded, edged, with room inside.
static func panel_box(margin := 16.0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = PANEL
	box.border_color = EDGE
	box.set_border_width_all(1)
	box.set_corner_radius_all(10)
	box.set_content_margin_all(margin)
	return box


## A panel in the game's look.
static func panel(margin := 16.0) -> PanelContainer:
	var made := PanelContainer.new()
	made.add_theme_stylebox_override("panel", panel_box(margin))
	return made


## A label in the game's look, wrapping when it's given a width.
static func label(text: String, font_size := 16, colour := WORDS) -> Label:
	var made := Label.new()
	made.text = text
	made.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	made.add_theme_font_size_override("font_size", font_size)
	if colour == ACCENT and font_size >= HEADING_SIZE:
		made.add_theme_font_override("font", HEADING_FONT)
	made.add_theme_color_override("font_color", colour)
	made.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	made.add_theme_constant_override("shadow_offset_x", 1)
	made.add_theme_constant_override("shadow_offset_y", 1)
	return made


## A button in the game's look.
static func button(text: String, font_size := 18, wide := 0.0) -> Button:
	var made := Button.new()
	made.text = text
	made.add_theme_font_size_override("font_size", font_size)
	if font_size >= BIG_BUTTON:
		made.add_theme_font_override("font", HEADING_FONT)
	if wide > 0.0:
		made.custom_minimum_size = Vector2(wide, 0)
	return made
