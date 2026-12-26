extends VBoxContainer
## The yard's shape stage (concept: "The yard", third stage), in the builder strip: the picked picture
## made whole from every side (TRELLIS.2, on Game.ship_works). The picked picture is shown while it's made
## (the strip's preview), and the stage says about how long is left: the stages after wait for the finished
## shape (Russell, 26 Dec: rule 2 is about the game once it starts).

## A model to show: its file (the whole shape; an older journey's rough one).
signal model_ready(path: String)
## Something to say in the strip's status line.
signal says(words: String)

const Shaper = preload("res://scripts/ai/shaper.gd")
const Style = preload("res://scripts/ui/style.gd")

## What the status line says while the shape's made.
const MAKING := "Making your ship whole from the picture: its look, engines and the rest are fitted to the finished shape, so they wait for it."
## About how long a shape takes (TRELLIS.2 with its load, measured: llm-tuning.md), for the time left.
const ABOUT_SECONDS := 60.0

## The shape couldn't be made: the ship flies as the yard's own, so the stage counts as done (launch never
## waits on a maker that can't answer); shaping again tries once more.
var failed := false
## How long is left, said under the stage (Russell, 26 Dec: this wait's allowed, and says how long it is).
var left: Label
var _watching := ""
var _spent := 0.0


func _init() -> void:
	name = "ShapeStage"
	add_theme_constant_override("separation", 8)
	left = Style.label("", 15, Style.ACCENT)
	left.name = "ShapeLeft"
	add_child(left)


func _ready() -> void:
	Game.ship_works.shaped.connect(_on_shaped)
	Game.ship_works.failed.connect(_on_failed)


## Starts shaping this picture (key: which painting of it, so a repainted picture is shaped again).
func start(picture: String, folder: String, key: String) -> void:
	if key != _watching or failed:
		_spent = 0.0
	_watching = key
	failed = false
	Game.ship_works.make(picture, folder, key)
	if Game.ship_works.whole != "":
		_on_shaped(Shaper.WHOLE, Game.ship_works.whole)
	else:
		says.emit(MAKING)


## Which painting it's shaping ("" none yet).
func watching() -> String:
	return _watching


func _process(delta: float) -> void:
	if failed:
		left.text = "No shape this time."
	elif _watching == "" or Game.ship_works.key != _watching:
		left.text = ""
	elif Game.ship_works.whole != "":
		left.text = "Made."
	elif Game.ship_works.busy():
		_spent += delta
		var to_go := ABOUT_SECONDS - _spent
		left.text = "About %d seconds left." % (int(ceilf(to_go / 5.0)) * 5) if to_go > 5.0 else "Nearly there…"


func _on_shaped(stage: String, path: String) -> void:
	if Game.ship_works.key != _watching or not is_inside_tree():  # (shown from any stage: the look's picked meanwhile)
		return
	says.emit("Your ship, whole. On to its look." if stage == Shaper.WHOLE else MAKING)
	model_ready.emit(path)  # (after: the strip has its own words for it at the look stage)


func _on_failed(stage: String, error: String) -> void:
	if Game.ship_works.key != _watching:
		return
	failed = true
	var then := "Back to the pictures and on to its shape again to try once more, or pick another picture; or go on, and it flies as the yard's own ship."
	says.emit("Its %s shape couldn't be made (%s). %s" % [stage, error, then])
