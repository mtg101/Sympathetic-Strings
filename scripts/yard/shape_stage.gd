extends VBoxContainer
## The yard's shape stage (concept: "The yard", third stage), in the builder strip: the picked picture
## made a rough 3D shape, then whole from every side behind it (Game.ship_works, so the whole one
## carries on after launch), and one of three looks drawn by code to pick. The rough shape is shown as
## soon as it's made; launching before the whole one's done flies the rough shape until it takes its
## place (rule 2).

## A model to show: its file (the rough, then the whole).
signal model_ready(path: String)
## The look picked.
signal look_picked(look: String)
## Something to say in the strip's status line.
signal says(words: String)

const Style = preload("res://scripts/ui/style.gd")
const MadeShip = preload("res://scripts/ship/made_ship.gd")
const Shaper = preload("res://scripts/ai/shaper.gd")

## The look picked.
var look := "painted"
var look_buttons := {}
var _watching := ""


func _init() -> void:
	name = "ShapeStage"
	add_theme_constant_override("separation", 8)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	var said := Style.label("Its look", 15)
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(said)
	for each: String in MadeShip.LOOKS:
		var button := Style.button(MadeShip.LOOK_WORDS[each], 15)
		button.name = "Look_" + each
		button.toggle_mode = true
		button.disabled = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(pick_look.bind(each))
		look_buttons[each] = button
		row.add_child(button)
	look_buttons["painted"].set_pressed_no_signal(true)


func _ready() -> void:
	Game.ship_works.shaped.connect(_on_shaped)
	Game.ship_works.failed.connect(_on_failed)


## Starts shaping this picture (key: which painting of it, so a repainted picture is shaped again).
func start(picture: String, folder: String, key: String) -> void:
	_watching = key
	Game.ship_works.make(picture, folder, key)
	if Game.ship_works.whole != "":
		_on_shaped(Shaper.WHOLE, Game.ship_works.whole)
	elif Game.ship_works.rough != "":
		_on_shaped(Shaper.ROUGH, Game.ship_works.rough)
	else:
		for button: Button in look_buttons.values():
			button.disabled = true
		says.emit("Making its rough shape from the picture…")


## Which painting it's shaping ("" none yet).
func watching() -> String:
	return _watching


func pick_look(wearing: String) -> void:
	look = wearing
	for each in look_buttons:
		(look_buttons[each] as Button).set_pressed_no_signal(each == wearing)
	look_picked.emit(wearing)


func _on_shaped(stage: String, path: String) -> void:
	if Game.ship_works.key != _watching or not is_visible_in_tree():
		return
	for button: Button in look_buttons.values():
		button.disabled = false
	model_ready.emit(path)
	if stage == Shaper.ROUGH:
		says.emit("Its rough shape. Now it's made whole from every side, about 45 s: pick its look meanwhile, or launch now and it'll be finished in flight.")
	else:
		says.emit("Your ship, whole. Pick its look, then launch.")


func _on_failed(stage: String, error: String) -> void:
	if Game.ship_works.key != _watching:
		return
	says.emit("Its %s shape couldn't be made (%s). Launch with what's there, or pick another picture." % [stage, error])
