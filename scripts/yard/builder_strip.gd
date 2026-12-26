extends PanelContainer
# gdlint: disable=max-line-length
## The yard's ship builder (concept: "The yard"), the strip under the ship: its stages in a row
## (Pictures, Shape, Look, Wormhole, Moves, Hum, Crew) and the one at hand below. The player's name and words come first, in the panel on
## the left, and the ship is made from those words alone: "Craft my ship" has five pictures painted
## from them (pictures_stage.gd), Next: shape makes the picked one a 3D model (shape_stage.gd), and
## Next: its look dresses it, picked while the shape's still made (look_stage.gd), and Next: its wormholes
## has five takes on the Wormhole effect to choose between (tunnel_stage.gd), and Next: how it
## moves picks its flying, engines and lights (move_stage.gd), and Next: its hum has five made from the Hum
## words to choose between (hum_stage.gd), and Next: its crew finds its three heads of department (crew_stage.gd).
## Until a model's made the yard shows the default ship, as an outline once painting's begun (rule 2:
## never a blank; never the player's ship till it's theirs).

## Painting has begun (the default ship is shown as an outline till a model comes).
signal started
## A made model to show in place of the default ship (its file, look and how it moves); "" back to the default.
signal model_changed(path: String, look: String, moves: String)
## A picture to show large above the strip while choosing (pictures stage only); "" none.
signal preview(path: String)

const Style = preload("res://scripts/ui/style.gd")
const PicturesStage = preload("res://scripts/yard/pictures_stage.gd")
const ShapeStage = preload("res://scripts/yard/shape_stage.gd")
const LookStage = preload("res://scripts/yard/look_stage.gd")
const MoveStage = preload("res://scripts/yard/move_stage.gd")
const TunnelStage = preload("res://scripts/yard/tunnel_stage.gd")
const TunnelTake = preload("res://scripts/ship/tunnel_take.gd")
const HumStage = preload("res://scripts/yard/hum_stage.gd")
const CrewStage = preload("res://scripts/yard/crew_stage.gd")
const Crew = preload("res://scripts/crew/crew.gd")
const ShipLooks = preload("res://scripts/ship/ship_looks.gd")
const ShipMoves = preload("res://scripts/ship/ship_moves.gd")
const WorkingBar = preload("res://scripts/yard/working_bar.gd")

const STAGES := ["Pictures", "Shape", "Look", "Wormhole", "Moves", "Hum", "Crew"]
const START_NOTE := "Your ship is made from your own words: five pictures painted from them, then the one you pick made into its 3D shape, its look, its wormholes, how it moves, its hum and its crew. Write about it on the left, then craft it. Or launch as it is, in the yard's own ship."

## Gives the player's words when they're read: {"description", "looks"}.
var words_for: Callable = func() -> Dictionary: return {"description": "", "looks": ""}
## The stage at hand: "" (not started), "pictures", "shape", "look", "wormhole", "moves", "hum" or "crew".
var stage := ""
var paint_button: Button
var paint_again: Button
var pictures: PicturesStage
var to_shape: Button
var shape: ShapeStage
var to_look: Button
var looks: LookStage
var to_wormhole: Button
var tunnelling: TunnelStage
var to_moves: Button
var moving: MoveStage
var to_hum: Button
var humming: HumStage
var to_crew: Button
var crewing: CrewStage
## The made model shown ("" the default ship): its file.
var model_path := ""
var status: Label
## Whether a model's at work now, on what, for how long.
var working: WorkingBar
## The stages the player has been to (what's left is done for them if they launch early).
var visited := {}
var _stage_labels: Array[Label] = []
var _start_box: VBoxContainer
var _pictures_box: VBoxContainer
var _shape_box: VBoxContainer
var _look_box: VBoxContainer
var _wormhole_box: VBoxContainer
var _moves_box: VBoxContainer
var _hum_box: VBoxContainer
var _crew_box: VBoxContainer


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
	paint_button = Style.button("Craft my ship", 20, 240)
	paint_button.name = "PaintShip"
	Style.tip(paint_button, "Start making your ship from your own words: five pictures of it first, then its shape, look, moves and hum.")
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
	paint_again = Style.button("Craft from my words again", 15)
	paint_again.name = "PaintAgain"
	Style.tip(paint_again, "Changed your words? Start again from them: five new pictures.")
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
		model_changed.emit(path, looks.look, moving.moves)
		if stage == "look":
			status.text = "Your ship, whole, in its look. Try others, then launch."
		if stage in ["shape", "look", "moves"]:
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
			model_changed.emit(model_path, look, moving.moves))
	_look_box.add_child(looks)
	var look_row := HBoxContainer.new()
	_look_box.add_child(look_row)
	var look_back := Style.button("‹ Shape", 15)
	look_back.name = "ToShapeBack"
	Style.tip(look_back, "Back to its shape.")
	look_back.pressed.connect(func() -> void:
		stage = "shape"
		status.text = "Your ship, whole. On to its look, or launch." if model_path != "" else ShapeStage.MAKING
		_show_stage())
	look_row.add_child(look_back)
	var push_wormhole := Control.new()
	push_wormhole.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	look_row.add_child(push_wormhole)
	to_wormhole = Style.button("Next: its wormholes ›", 16)
	to_wormhole.name = "ToWormhole"
	Style.tip(to_wormhole, "How wormholes open and run for this ship: five takes on what you wrote, each shown moving.")
	to_wormhole.pressed.connect(go_to_wormhole)
	look_row.add_child(to_wormhole)

	_wormhole_box = VBoxContainer.new()
	_wormhole_box.add_theme_constant_override("separation", 6)
	_wormhole_box.visible = false
	column.add_child(_wormhole_box)
	tunnelling = TunnelStage.new()
	_wormhole_box.add_child(tunnelling)
	var wormhole_row := HBoxContainer.new()
	_wormhole_box.add_child(wormhole_row)
	var wormhole_back := Style.button("‹ Look", 15)
	wormhole_back.name = "ToLookBackFromWormhole"
	Style.tip(wormhole_back, "Back to its look.")
	wormhole_back.pressed.connect(go_to_look)
	wormhole_row.add_child(wormhole_back)
	var push_moves := Control.new()
	push_moves.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wormhole_row.add_child(push_moves)
	to_moves = Style.button("Next: how it moves ›", 16)
	to_moves.name = "ToMoves"
	Style.tip(to_moves, "Pick how it flies, its engines' glow and its lights.")
	to_moves.pressed.connect(go_to_moves)
	wormhole_row.add_child(to_moves)

	_moves_box = VBoxContainer.new()
	_moves_box.add_theme_constant_override("separation", 6)
	_moves_box.visible = false
	column.add_child(_moves_box)
	moving = MoveStage.new()
	moving.moves_picked.connect(func(moves: String) -> void:
		if model_path != "":
			model_changed.emit(model_path, looks.look, moves))
	_moves_box.add_child(moving)
	var moves_row := HBoxContainer.new()
	_moves_box.add_child(moves_row)
	var moves_back := Style.button("‹ Its wormholes", 15)
	moves_back.name = "ToWormholeBack"
	Style.tip(moves_back, "Back to its wormholes.")
	moves_back.pressed.connect(go_to_wormhole)
	moves_row.add_child(moves_back)
	var push_hum := Control.new()
	push_hum.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	moves_row.add_child(push_hum)
	to_hum = Style.button("Next: its hum ›", 16)
	to_hum.name = "ToHum"
	Style.tip(to_hum, "The sound of its engines: five made from what you wrote, each heard as you pick it.")
	to_hum.pressed.connect(go_to_hum)
	moves_row.add_child(to_hum)

	_hum_box = VBoxContainer.new()
	_hum_box.add_theme_constant_override("separation", 6)
	_hum_box.visible = false
	column.add_child(_hum_box)
	humming = HumStage.new()
	_hum_box.add_child(humming)
	var hum_row := HBoxContainer.new()
	_hum_box.add_child(hum_row)
	var hum_back := Style.button("‹ How it moves", 15)
	hum_back.name = "ToMovesBack"
	Style.tip(hum_back, "Back to how it moves.")
	hum_back.pressed.connect(go_to_moves)
	hum_row.add_child(hum_back)
	var push_crew := Control.new()
	push_crew.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hum_row.add_child(push_crew)
	to_crew = Style.button("Next: its crew ›", 16)
	to_crew.name = "ToCrew"
	Style.tip(to_crew, "The three heads of department who'll talk on the ship's channel as you fly.")
	to_crew.pressed.connect(go_to_crew)
	hum_row.add_child(to_crew)

	_crew_box = VBoxContainer.new()
	_crew_box.add_theme_constant_override("separation", 6)
	_crew_box.visible = false
	column.add_child(_crew_box)
	crewing = CrewStage.new()
	_crew_box.add_child(crewing)
	var crew_back := Style.button("‹ Its hum", 15)
	crew_back.name = "ToHumBack"
	crew_back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	Style.tip(crew_back, "Back to its hum.")
	crew_back.pressed.connect(go_to_hum)
	_crew_box.add_child(crew_back)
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
		model_changed.emit("", "", "")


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
		model_changed.emit("", "", "")
	_show_stage()  # (the picture shown large till its shape comes)


## On to its look: picked meanwhile if the shape's still being made (the picture shown till it comes).
func go_to_look() -> void:
	stage = "look"
	status.text = "Your ship, whole. Pick its look, then launch." if model_path != "" else "Pick its look while its shape is made: it's worn the moment the shape comes. Or launch now."
	_show_stage()


## On to its wormholes: five takes on the captain's words, asked for now, each shown moving.
func go_to_wormhole() -> void:
	stage = "wormhole"
	status.text = "How wormholes open and run for your ship, every jump of the journey. Pick one, then on, or launch."
	_show_stage()
	tunnelling.open()


## On to how it moves: picked meanwhile if the shape's still being made.
func go_to_moves() -> void:
	stage = "moves"
	status.text = "How it flies, its engines and its lights. Facing the wrong way, or its engines in the wrong place? Turn it and move them here: it flies nose first, its engines' glow at its back." if model_path != "" else "Pick how it moves while its shape is made, or launch now."
	_show_stage()


## On to its hum: variants made from the captain's words, asked for now, each heard on the spot.
func go_to_hum() -> void:
	stage = "hum"
	status.text = "The sound of its engines, all the journey long. Pick one to hear it, then launch."
	_show_stage()
	humming.folder = pictures.folder
	humming.open()


## On to its crew: three heads of department, named from the captain's words, asked for now.
func go_to_crew() -> void:
	stage = "crew"
	status.text = "Who's aboard with you: they talk on the ship's channel as you fly. Then launch."
	_show_stage()
	crewing.open()


## The model for the ship: {picture, whole ("" while it's made), look}, or {} if no picture's been shaped
## (or the shape being made is for a different picture than the one shown). Launched before it's whole,
## the journey flies an outline till it is.
func model() -> Dictionary:
	if Game.ship_works.key == "" or Game.ship_works.key != shape.watching():
		return {}
	return {"picture": Game.ship_works.picture, "whole": Game.ship_works.whole, "look": looks.look, "moves": moving.moves}


## What launching now leaves undone, in the player's words: {painted: whether there's a picture picked,
## left: what would be done for them}. Nothing left once they've been to the last stage.
func unfinished() -> Dictionary:
	var left: Array[String] = []
	var painted: bool = pictures.chosen >= 0 and str(pictures.paths[pictures.chosen]) != ""
	if painted and model().is_empty():
		left.append("The picture you've picked made into its 3D shape while you fly (about a minute: an outline till then).")
	if painted and not visited.has("look"):
		var look := ShipLooks.read(looks.look)
		var glow := "" if look["glow"] == "none" else ", glowing %s" % str(ShipLooks.GLOWS[look["glow"]]["words"]).to_lower()
		left.append("Its look: %s, %s%s." % [str(ShipLooks.FINISHES[look["finish"]]["words"]).to_lower(), str(ShipLooks.WEARS[look["wear"]]["words"]).to_lower(), glow])
	if painted and not visited.has("moves"):
		var how := ShipMoves.read(moving.moves)
		var engines := "no engine glow" if how["engines"] == "none" else "%s engines" % str(ShipMoves.ENGINES[how["engines"]]["words"]).to_lower()
		var lights := "no lights" if how["lights"] == "none" else str(ShipMoves.LIGHTS[how["lights"]]["words"]).to_lower()
		left.append("How it moves: %s, with %s and %s." % [str(ShipMoves.FLIES[how["flies"]]["words"]).to_lower(), engines, lights])
	if painted and not tunnelling.made() and TunnelTake.words(tunnelling.ship_for.call()) != "":
		left.append("Its wormholes: read from what you wrote, as you fly.")
	if painted and humming.file() == "":
		left.append("Its hum: made for it from your words as you fly (the plain hum till then).")
	if painted and not crewing.made():
		left.append("Its crew: found for it from your words as you fly.")
	return {"painted": painted, "left": left}


## Done for the player as they launch early: the picked picture's shape started (made in flight), the
## look and how it moves left as they stand.
func finish_for_player() -> void:
	if pictures.chosen >= 0 and model().is_empty():
		go_to_shape()


func _show_stage() -> void:
	if stage != "":
		visited[stage] = true
	_start_box.visible = stage == ""
	_pictures_box.visible = stage == "pictures"
	_shape_box.visible = stage == "shape"
	_look_box.visible = stage == "look"
	_wormhole_box.visible = stage == "wormhole"
	_moves_box.visible = stage == "moves"
	_hum_box.visible = stage == "hum"
	_crew_box.visible = stage == "crew"
	var large := ""
	if stage == "pictures":
		large = pictures.looked_at()
	elif stage in ["shape", "look", "wormhole", "moves", "hum", "crew"] and model_path == "" and pictures.chosen >= 0:
		large = pictures.paths[pictures.chosen]
	preview.emit(large)
	for i in _stage_labels.size():
		var at: bool = stage == str(STAGES[i]).to_lower()
		_stage_labels[i].add_theme_color_override("font_color", Style.ACCENT if at else Style.MUTED)
