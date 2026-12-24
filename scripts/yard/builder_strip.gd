extends PanelContainer
# gdlint: disable=max-line-length
## The yard's ship builder (concept: "The yard"), the strip under the ship: its stages in a row
## (Pictures, Shape, Look) and the one at hand below. The player's name and words come first, in the panel on
## the left, and the ship is made from those words alone: "Paint my ship" has five pictures painted
## from them (pictures_stage.gd), Next: shape makes the picked one a 3D model (shape_stage.gd), and
## Next: its look dresses it, picked while the shape's still made (look_stage.gd).
## Until a model's made the yard shows the default ship, as an outline once painting's begun (rule 2:
## never a blank; never the player's ship till it's theirs).

## Painting has begun (the default ship is shown as an outline till a model comes).
signal started
## A made model to show in place of the default ship (its file and look); "" back to the default.
signal model_changed(path: String, look: String)
## A picture to show large above the strip while choosing (pictures stage only); "" none.
signal preview(path: String)

const Style = preload("res://scripts/ui/style.gd")
const PicturesStage = preload("res://scripts/yard/pictures_stage.gd")
const ShapeStage = preload("res://scripts/yard/shape_stage.gd")
const LookStage = preload("res://scripts/yard/look_stage.gd")
const WorkingBar = preload("res://scripts/yard/working_bar.gd")

const STAGES := ["Pictures", "Shape", "Look"]
const START_NOTE := "Your ship is made from your own words: five pictures painted from them, then the one you pick made into its 3D shape, then its look. Write about it on the left, then paint it. Or launch as it is, in the yard's own ship."

## Gives the player's words when they're read: {"description", "looks"}.
var words_for: Callable = func() -> Dictionary: return {"description": "", "looks": ""}
## The stage at hand: "" (not started), "pictures", "shape" or "look".
var stage := ""
var paint_button: Button
var paint_again: Button
var pictures: PicturesStage
var to_shape: Button
var shape: ShapeStage
var to_look: Button
var looks: LookStage
## The made model shown ("" the default ship): its file.
var model_path := ""
var status: Label
## Whether a model's at work now, on what, for how long.
var working: WorkingBar
var _stage_labels: Array[Label] = []
var _start_box: VBoxContainer
var _pictures_box: VBoxContainer
var _shape_box: VBoxContainer
var _look_box: VBoxContainer


func _init() -> void:
	name = "BuilderStrip"
	add_theme_stylebox_override("panel", Style.panel_box(16))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	add_child(column)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	column.add_child(row)
	for i in STAGES.size():
		var said := Style.label("%d  %s" % [i + 1, STAGES[i]], 18, Style.MUTED)
		said.autowrap_mode = TextServer.AUTOWRAP_OFF
		_stage_labels.append(said)
		row.add_child(said)
	status = Style.label(START_NOTE, 14, Style.MUTED)
	status.name = "BuilderStatus"
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status)
	working = WorkingBar.new()
	column.add_child(working)

	_start_box = VBoxContainer.new()
	column.add_child(_start_box)
	paint_button = Style.button("Paint my ship", 20, 240)
	paint_button.name = "PaintShip"
	Style.tip(paint_button, "Have five pictures of your ship painted from your own words.")
	paint_button.pressed.connect(go_to_pictures)
	_start_box.add_child(paint_button)

	_pictures_box = VBoxContainer.new()
	_pictures_box.add_theme_constant_override("separation", 6)
	_pictures_box.visible = false
	column.add_child(_pictures_box)
	pictures = PicturesStage.new()
	pictures.says.connect(func(words: String) -> void: status.text = words)
	pictures.shown.connect(func(path: String) -> void:
		if stage == "pictures":
			preview.emit(path))
	_pictures_box.add_child(pictures)
	var back_row := HBoxContainer.new()
	_pictures_box.add_child(back_row)
	paint_again = Style.button("Paint from my words again", 15)
	paint_again.name = "PaintAgain"
	Style.tip(paint_again, "Changed your words? Paint five new pictures from them.")
	paint_again.pressed.connect(go_to_pictures)
	back_row.add_child(paint_again)
	var push_shape := Control.new()
	push_shape.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_row.add_child(push_shape)
	to_shape = Style.button("Next: shape ›", 16)
	to_shape.name = "ToShape"
	to_shape.disabled = true
	Style.tip(to_shape, "Make the picked picture your ship's 3D shape, whole from every side: about a minute.")
	to_shape.pressed.connect(go_to_shape)
	back_row.add_child(to_shape)
	pictures.picked.connect(func(_path: String) -> void: to_shape.disabled = false)

	_shape_box = VBoxContainer.new()
	_shape_box.add_theme_constant_override("separation", 6)
	_shape_box.visible = false
	column.add_child(_shape_box)
	shape = ShapeStage.new()
	shape.says.connect(func(words: String) -> void: status.text = words)
	shape.model_ready.connect(func(path: String) -> void:
		model_path = path
		model_changed.emit(path, looks.look)
		if stage == "look":
			status.text = "Your ship, whole, in its look. Try others, then launch."
		if stage == "shape" or stage == "look":
			preview.emit(""))  # (the picture gives way to the ship it made)
	_shape_box.add_child(shape)
	var shape_row := HBoxContainer.new()
	_shape_box.add_child(shape_row)
	var shape_back := Style.button("‹ Pictures", 15)
	shape_back.name = "ToPicturesBack"
	Style.tip(shape_back, "Back to the pictures. Pick or change one and it's shaped again.")
	shape_back.pressed.connect(func() -> void:
		stage = "pictures"
		status.text = "Pick a picture, or ask for a change, then on to its shape again."
		_show_stage())
	shape_row.add_child(shape_back)
	var push_look := Control.new()
	push_look.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shape_row.add_child(push_look)
	to_look = Style.button("Next: its look ›", 16)
	to_look.name = "ToLook"
	Style.tip(to_look, "Pick how it's finished: shiny or matte, clean or grimy, glowing or not. Open while its shape is made.")
	to_look.pressed.connect(go_to_look)
	shape_row.add_child(to_look)

	_look_box = VBoxContainer.new()
	_look_box.add_theme_constant_override("separation", 6)
	_look_box.visible = false
	column.add_child(_look_box)
	looks = LookStage.new()
	looks.look_picked.connect(func(look: String) -> void:
		if model_path != "":
			model_changed.emit(model_path, look))
	_look_box.add_child(looks)
	var look_back := Style.button("‹ Shape", 15)
	look_back.name = "ToShapeBack"
	Style.tip(look_back, "Back to its shape.")
	look_back.pressed.connect(func() -> void:
		stage = "shape"
		status.text = "Your ship, whole. On to its look, or launch." if model_path != "" else ShapeStage.MAKING
		_show_stage())
	_look_box.add_child(look_back)
	_show_stage()


## On to the pictures: five painted from the player's words (the same words as last time keep the
## ones painted). A new set lets go of a model made from the set before.
func go_to_pictures() -> void:
	stage = "pictures"
	_show_stage()
	started.emit()
	var words: Dictionary = words_for.call()
	var fresh: bool = pictures.paint_set(str(words["description"]), str(words["looks"]))
	if fresh:
		to_shape.disabled = true  # (till a picture of the new set is picked)
	if fresh and model_path != "":
		model_path = ""
		model_changed.emit("", "")


## On to the shape: the picked picture made whole (shown large till it is).
func go_to_shape() -> void:
	if pictures.chosen < 0:
		return
	stage = "shape"
	_show_stage()
	var i := pictures.chosen
	shape.start(pictures.paths[i], pictures.folder, "%s#%d" % [pictures.paths[i], (pictures.changes[i] as Array).size()])
	if Game.ship_works.whole == "" and model_path != "":
		model_path = ""  # (a different picture: the old model gives way while the new one's made)
		model_changed.emit("", "")
	_show_stage()  # (the picture shown large till its shape comes)


## On to its look: picked meanwhile if the shape's still being made (the picture shown till it comes).
func go_to_look() -> void:
	stage = "look"
	status.text = "Your ship, whole. Pick its look, then launch." if model_path != "" else "Pick its look while its shape is made: it's worn the moment the shape comes. Or launch now."
	_show_stage()


## The model for the ship: {picture, whole ("" while it's made), look}, or {} if no picture's been shaped
## (or the shape being made is for a different picture than the one shown). Launched before it's whole,
## the journey flies an outline till it is.
func model() -> Dictionary:
	if Game.ship_works.key == "" or Game.ship_works.key != shape.watching():
		return {}
	return {"picture": Game.ship_works.picture, "whole": Game.ship_works.whole, "look": looks.look}


func _show_stage() -> void:
	_start_box.visible = stage == ""
	_pictures_box.visible = stage == "pictures"
	_shape_box.visible = stage == "shape"
	_look_box.visible = stage == "look"
	var large := ""
	if stage == "pictures":
		large = pictures.looked_at()
	elif (stage == "shape" or stage == "look") and model_path == "" and pictures.chosen >= 0:
		large = pictures.paths[pictures.chosen]
	preview.emit(large)
	for i in _stage_labels.size():
		var at: bool = stage == str(STAGES[i]).to_lower()
		_stage_labels[i].add_theme_color_override("font_color", Style.ACCENT if at else Style.MUTED)
