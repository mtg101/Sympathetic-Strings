extends RefCounted
## The game's look for words and panels: deep blue-black panels, a warm brass accent (the strings),
## pale words. One place, so every screen matches.

const INK := Color(0.02, 0.025, 0.06)
const PANEL := Color(0.05, 0.06, 0.13, 0.88)
const EDGE := Color(0.32, 0.36, 0.55, 0.7)
const ACCENT := Color(0.93, 0.74, 0.42)  # brass: the strings
const COOL := Color(0.55, 0.78, 0.95)  # the wormholes, what's not known yet
const WORDS := Color(0.9, 0.91, 0.95)
const MUTED := Color(0.62, 0.65, 0.75)
const WARN := Color(0.95, 0.45, 0.4)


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
	if wide > 0.0:
		made.custom_minimum_size = Vector2(wide, 0)
	return made
