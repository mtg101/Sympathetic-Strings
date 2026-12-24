extends VBoxContainer
## The yard's shape stage (concept: "The yard", third stage), in the builder strip: the picked picture
## made whole from every side (TRELLIS.2, on Game.ship_works, so it carries on after launch); its look is
## the next stage (look_stage.gd), open meanwhile. The picked picture is shown while it's made (the strip's
## preview); launching before it's done flies a pale outline until the whole shape takes its place (rule 2).

## A model to show: its file (the whole shape; an older journey's rough one).
signal model_ready(path: String)
## Something to say in the strip's status line.
signal says(words: String)

const Shaper = preload("res://scripts/ai/shaper.gd")

## What the status line says while the shape's made.
const MAKING := "Making your ship whole from the picture, about a minute: go on to its look meanwhile, or launch now and it'll be finished in flight."

var _watching := ""


func _init() -> void:
	name = "ShapeStage"
	add_theme_constant_override("separation", 8)


func _ready() -> void:
	Game.ship_works.shaped.connect(_on_shaped)
	Game.ship_works.failed.connect(_on_failed)


## Starts shaping this picture (key: which painting of it, so a repainted picture is shaped again).
func start(picture: String, folder: String, key: String) -> void:
	_watching = key
	Game.ship_works.make(picture, folder, key)
	if Game.ship_works.whole != "":
		_on_shaped(Shaper.WHOLE, Game.ship_works.whole)
	else:
		says.emit(MAKING)


## Which painting it's shaping ("" none yet).
func watching() -> String:
	return _watching


func _on_shaped(stage: String, path: String) -> void:
	if Game.ship_works.key != _watching or not is_inside_tree():  # (shown from any stage: the look's picked meanwhile)
		return
	says.emit("Your ship, whole. On to its look, or launch." if stage == Shaper.WHOLE else MAKING)
	model_ready.emit(path)  # (after: the strip has its own words for it at the look stage)


func _on_failed(stage: String, error: String) -> void:
	if Game.ship_works.key != _watching:
		return
	says.emit("Its %s shape couldn't be made (%s). Back to the pictures and on to its shape again to try once more, or pick another picture." % [stage, error])
