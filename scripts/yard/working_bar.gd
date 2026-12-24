extends HBoxContainer
# gdlint: disable=max-line-length
## The yard's working bar, in the builder strip: whether a model is at work right now, on what, and
## for how long, from the makers' own signals (Game.makers.started and finished), so it's never a
## guess. A moving bar and the seconds counting while something's being made; "Nothing being made"
## when the card's idle. The row keeps its place either way, so nothing jumps.

const Style = preload("res://scripts/ui/style.gd")
const Shaper = preload("res://scripts/ai/shaper.gd")
const PicturePrompt = preload("res://scripts/ship/picture_prompt.gd")
const PicturesStage = preload("res://scripts/yard/pictures_stage.gd")

var bar: ProgressBar
var said: Label
## What's being made now ("" nothing), and since when (msec).
var doing := ""
var _since := 0


func _init() -> void:
	name = "WorkingBar"
	add_theme_constant_override("separation", 12)
	bar = ProgressBar.new()
	bar.name = "Working"
	bar.indeterminate = true
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(160, 14)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.modulate.a = 0.0
	add_child(bar)
	said = Style.label("Nothing being made", 15, Style.MUTED)
	said.name = "WorkingWords"
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	said.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	said.clip_text = true
	add_child(said)


func _ready() -> void:
	set_process(false)  # (here, not in _init: Godot turns _process on as a node with one enters the tree)
	Game.makers.started.connect(_on_started)
	Game.makers.finished.connect(_on_finished)


func _exit_tree() -> void:
	if Game.makers.started.is_connected(_on_started):
		Game.makers.started.disconnect(_on_started)
		Game.makers.finished.disconnect(_on_finished)


## A job's name in the player's words.
static func words_for(what: String) -> String:
	if what == "warm-up":
		return "Warming up the painter"
	if what == PicturePrompt.TITLE:
		return "Reading your words"
	if what == Shaper.ROUGH + " shape":
		return "Making its rough 3D shape"
	if what == Shaper.WHOLE + " shape":
		return "Making it whole from every side"
	if what.begins_with("picture "):
		var n := what.get_slice(" ", 1)
		return "Painting your change to picture %s" % n if what.ends_with("changed") else "Painting picture %s of %d" % [n, PicturesStage.PICTURES]
	return "Working: " + what


func _on_started(_card: String, what: String) -> void:
	doing = what
	_since = Time.get_ticks_msec()
	bar.modulate.a = 1.0
	said.add_theme_color_override("font_color", Style.ACCENT)
	set_process(true)
	_process(0.0)


func _on_finished(_card: String, _what: String, _ok: bool) -> void:
	doing = ""
	bar.modulate.a = 0.0
	said.add_theme_color_override("font_color", Style.MUTED)
	said.text = "Nothing being made"
	set_process(false)


func _process(_delta: float) -> void:
	if doing == "":
		return  # (never a count with nothing behind it)
	var doing_now := words_for(doing)
	if doing.begins_with("picture ") and Game.makers.painter.has_method("is_starting") and Game.makers.painter.call("is_starting"):
		doing_now = "Starting the painter (the first time only), then " + doing_now.to_lower()
	said.text = "%s…  %d s" % [doing_now, int((Time.get_ticks_msec() - _since) / 1000.0)]
