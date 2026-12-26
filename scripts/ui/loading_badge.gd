extends CanvasLayer
# gdlint: disable=max-returns
## A small badge at the top in the middle, over every screen (the title too), while a model is
## loading or its server starting ("Starting the painter…", "Loading the words model…"), so a wait
## that isn't the player's own doing is never a blank (golden rule 2). Each maker says itself what
## it's loading (Makers.loading()), so the badge is never a guess. With nothing loading it says what's
## being made right now and for how long ("Composing: this system's music · 0:42, 2 more waiting": Makers.working()),
## so what's building is plain to see, and a job that's taking too long shows (Russell, 25 Dec 2026).
## Hidden when nothing's loading or being made.

const Style = preload("res://scripts/ui/style.gd")
## How often it asks the makers (seconds): often enough to look immediate, cheap either way.
const EVERY := 0.2
## The makers' job names, as the badge says them.
const PLAIN := {"system star": "the star", "system sky": "the sky", "system theme": "what plays the music", "system planets": "the planets",
	"system maps": "the planets' surfaces", "system trouble": "what's wrong here", "resonances": "what this system could leave you",
	"jump lines": "the ship's parting words", "log entry": "the ship's log", "place picture": "a place's picture", "planet map": "a planet's map",
	"situation judge": "your idea, weighed", "situation tell": "what happens", "random ship": "a ship",
	"whole shape": "your ship, whole"}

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
	var job: Dictionary = Game.makers.working()
	if now.is_empty() and not job.is_empty():  # (made now: what, and for how long, so a slow one shows)
		var seconds := int(job["seconds"])
		var more := ", %d more waiting" % int(job["waiting"]) if int(job["waiting"]) > 0 else ""
		said.text = "%s: %s · %d:%02d%s" % [job["doing"], plain(str(job["what"])), int(seconds / 60.0), seconds % 60, more]
		box.visible = true
		return
	box.visible = not now.is_empty()
	said.text = "%s…" % ", ".join(now) if box.visible else ""


## A job's name in plain words: the makers' names for jobs are the run log's ("system star", "s0's theme").
static func plain(what: String) -> String:
	if PLAIN.has(what):
		return str(PLAIN[what])
	if what.begins_with("system extra"):
		return "a place here"
	if what.ends_with("'s theme"):
		return "this system's music"
	if what.begins_with("ship hum"):
		return "your ship's hum"
	if what.ends_with("'s portrait"):
		return "one of your crew"
	if what.begins_with("picture "):
		return "your ship, %s" % what
	return what.trim_prefix("system ")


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
