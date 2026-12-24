extends CanvasLayer
## A small badge at the top in the middle, over every screen (the title too), while a model is
## loading or its server starting ("Starting the painter…", "Loading the words model…"), so a wait
## that isn't the player's own doing is never a blank (golden rule 2). Each maker says itself what
## it's loading (Makers.loading()), so the badge is never a guess; it's hidden the rest of the time.

const Style = preload("res://scripts/ui/style.gd")
## How often it asks the makers (seconds): often enough to look immediate, cheap either way.
const EVERY := 0.2

var box: PanelContainer
var said: Label
var spinner: Control
var _wait := 0.0


func _init() -> void:
	name = "LoadingBadge"
	layer = 90
	var corner := MarginContainer.new()
	corner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE)
	corner.grow_horizontal = Control.GROW_DIRECTION_BOTH  # (centred at the top: the one place free on every screen)
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "top", "right", "bottom"]:
		corner.add_theme_constant_override("margin_" + side, 10)
	add_child(corner)
	box = Style.panel(10.0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.visible = false
	corner.add_child(box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	spinner = Spinner.new()
	row.add_child(spinner)
	said = Style.label("", 15, Style.MUTED)
	said.name = "LoadingWords"
	said.autowrap_mode = TextServer.AUTOWRAP_OFF  # (one line across: wrapping in a corner that fits its contents stacked a word a line)
	row.add_child(said)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = EVERY
	refresh()


## Shown, with what's loading, if anything is; hidden if not.
func refresh() -> void:
	var now := Game.makers.loading()
	if Game.ship_works.busy() and Game.ship_works.for_game != "":  # (launched: the whole model's finished in flight)
		now.append("Making your ship whole")
	box.visible = not now.is_empty()
	said.text = "%s…" % ", ".join(now) if box.visible else ""


## A brass arc going round: drawn, no picture needed.
class Spinner:
	extends Control

	func _init() -> void:
		custom_minimum_size = Vector2(18, 18)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		if is_visible_in_tree():
			queue_redraw()

	func _draw() -> void:
		var turn := fmod(Time.get_ticks_msec() / 1000.0, 1.0) * TAU
		draw_arc(size * 0.5, 7.0, turn, turn + TAU * 0.7, 24, Style.ACCENT, 2.5, true)
