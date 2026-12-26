extends PanelContainer
# gdlint: disable=max-line-length
## The yard's ship builder (concept: "The yard"), the strip under the ship: its stages in a row
## (Pictures, Shape, Look, Engines, Hum, Movement, Wormhole, Crew) and the one at hand below. The player's name and words come first, in the panel on
## the left, and the ship is made from those words alone: "Craft my ship" has five pictures painted
## from them (pictures_stage.gd), Next: shape makes the picked one a 3D model (shape_stage.gd), and
## Next: its look dresses it, picked while the shape's still made (look_stage.gd), and Next: its engines sets
## their glow, style and place and the ship's facing, and Next: its hum has five made from the Hum words to
## choose between (hum_stage.gd), and Next: how it moves sets how it bobs along (the engines' and this both
## move_stage.gd's, which also gives Look its lights), and Next: its wormholes has five takes on the Wormhole
## effect to choose between (tunnel_stage.gd), and Next: its crew finds its three heads of department (crew_stage.gd).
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
const TravelStage = preload("res://scripts/yard/travel_stage.gd")
const TravelTake = preload("res://scripts/ship/travel_take.gd")
const HumStage = preload("res://scripts/yard/hum_stage.gd")
const CrewStage = preload("res://scripts/yard/crew_stage.gd")
const Crew = preload("res://scripts/crew/crew.gd")
const ShipLooks = preload("res://scripts/ship/ship_looks.gd")
const ShipMoves = preload("res://scripts/ship/ship_moves.gd")
const WorkingBar = preload("res://scripts/yard/working_bar.gd")

const STAGES := ["Pictures", "Shape", "Look", "Engines", "Hum", "Movement", "Wormhole", "Crew"]  # (the order: Russell, 26 Dec)
const START_NOTE := "Your ship is made from your own words: five pictures painted from them, then the one you pick made into its 3D shape, its look, its engines, its hum, how it moves, its wormholes and its crew. Write about it on the left, then craft it. Or launch as it is, in the yard's own ship."

## Gives the player's words when they're read: {"description", "looks"}.
var words_for: Callable = func() -> Dictionary: return {"description": "", "looks": ""}
## The stage at hand: "" (not started), "pictures", "shape", "look", "wormhole", "engines", "movement", "hum" or "crew".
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
var travelling: TravelStage
var to_engines: Button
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
var _engines_box: VBoxContainer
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
	row.add_theme_constant_override("separation", 10)  # (eight stages across the strip: Russell, 26 Dec, shortened to fit till the crafting review)
	column.add_child(row)
	for i in STAGES.size():
		var said := Style.label("%d %s" % [i + 1, STAGES[i]], 16, Style.MUTED)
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
		if stage in ["shape", "look", "engines", "movement"]:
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
	Style.tip(to_look, "Pick how it's finished: shiny or matte, clean or grimy, glowing or not, and its lights. Open while its shape is made.")
	to_look.pressed.connect(go_to_look)
	shape_row.add_child(to_look)

	moving = MoveStage.new()
	add_child(moving)  # (no look of its own: the holder of how the ship moves, its controls put in three stages)
	moving.moves_picked.connect(func(moves: String) -> void:
		if model_path != "":
			model_changed.emit(model_path, looks.look, moves))
	_look_box = VBoxContainer.new()
	_look_box.add_theme_constant_override("separation", 6)
	_look_box.visible = false
	column.add_child(_look_box)
	looks = LookStage.new()
	looks.look_picked.connect(func(look: String) -> void:
		if model_path != "":
			model_changed.emit(model_path, look, moving.moves))
	looks.ship_for = func() -> Dictionary: return moving.ship_for.call()
	looks.lights_chosen.connect(moving.lights_chosen)
	looks.first.changed.connect(func() -> void: moving.lights_waiting(looks.first.holding()))
	_look_box.add_child(looks)
	_look_box.add_child(moving.lights_box)  # (its lights: part of how it looks, Russell, 26 Dec)
	var look_back := Style.button("‹ Shape", 15)
	look_back.name = "ToShapeBack"
	Style.tip(look_back, "Back to its shape.")
	look_back.pressed.connect(func() -> void:
		stage = "shape"
		status.text = "Your ship, whole. On to its look, or launch." if model_path != "" else ShapeStage.MAKING
		_show_stage())
	to_engines = _next("Next: its engines ›", "ToEngines", "Its engines' glow and style, where they sit, and which way the ship faces.", go_to_engines)
	_nav(_look_box, look_back, to_engines)

	_engines_box = _stage_box()
	_engines_box.add_child(moving.engines_box)
	to_hum = _next("Next: its hum ›", "ToHum", "The sound of its engines: five made from what you wrote, each heard as you pick it.", go_to_hum)
	_nav(_engines_box, _back("‹ Look", "ToLookBack", "Back to its look.", go_to_look), to_hum)

	_hum_box = _stage_box()
	humming = HumStage.new()
	_hum_box.add_child(humming)
	to_moves = _next("Next: how it moves ›", "ToMoves", "How it holds itself as it flies: its hover, its lean into turns, its sway.", go_to_moves)
	_nav(_hum_box, _back("‹ Its engines", "ToEnginesBack", "Back to its engines.", go_to_engines), to_moves)

	_moves_box = _stage_box()
	_moves_box.add_child(moving.bob_box)
	travelling = TravelStage.new()
	_moves_box.add_child(travelling)
	to_wormhole = _next("Next: its wormholes ›", "ToWormhole", "How wormholes open and run for this ship: five takes on what you wrote, each shown moving.", go_to_wormhole)
	_nav(_moves_box, _back("‹ Its hum", "ToHumBack", "Back to its hum.", go_to_hum), to_wormhole)

	_wormhole_box = _stage_box()
	tunnelling = TunnelStage.new()
	_wormhole_box.add_child(tunnelling)
	to_crew = _next("Next: its crew ›", "ToCrew", "The three heads of department who'll talk on the ship's channel as you fly.", go_to_crew)
	_nav(_wormhole_box, _back("‹ How it moves", "ToMovesBack", "Back to how it moves.", go_to_moves), to_crew)

	_crew_box = _stage_box()
	crewing = CrewStage.new()
	_crew_box.add_child(crewing)
	_nav(_crew_box, _back("‹ Its wormholes", "ToWormholeBack", "Back to its wormholes.", go_to_wormhole), null)
	_show_stage()


## A stage's own box in the strip, hidden till it's the stage at hand.
func _stage_box() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.visible = false
	get_child(0).add_child(box)
	return box


func _back(words: String, called: String, hint: String, to: Callable) -> Button:
	var button := Style.button(words, 15)
	button.name = called
	Style.tip(button, hint)
	button.pressed.connect(to)
	return button


func _next(words: String, called: String, hint: String, to: Callable) -> Button:
	var button := Style.button(words, 16)
	button.name = called
	Style.tip(button, hint)
	button.pressed.connect(to)
	return button


## The row at a stage's foot: back on the left, on to the next on the right (null at the last).
func _nav(box: VBoxContainer, back: Button, next: Button) -> void:
	var row := HBoxContainer.new()
	box.add_child(row)
	row.add_child(back)
	var push := Control.new()
	push.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(push)
	if next != null:
		row.add_child(next)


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
	shape.start(pictures.paths[i], pictures.folder, pictures.paths[i])
	if Game.ship_works.whole == "" and model_path != "":
		model_path = ""  # (a different picture: the old model gives way while the new one's made)
		model_changed.emit("", "", "")
	_show_stage()  # (the picture shown large till its shape comes)


## On to its look: picked meanwhile if the shape's still being made (the picture shown till it comes).
func go_to_look() -> void:
	stage = "look"
	status.text = "Your ship, whole. Pick its look, then launch." if model_path != "" else "Pick its look while its shape is made: it's worn the moment the shape comes. Or launch now."
	_show_stage()
	looks.open()


## On to its wormholes: five takes on the captain's words, asked for now, each shown moving.
func go_to_wormhole() -> void:
	stage = "wormhole"
	status.text = "How wormholes open and run for your ship, every jump of the journey. Pick one, then on, or launch."
	_show_stage()
	tunnelling.open()


## On to its engines: their glow, their place and the ship's facing, picked meanwhile if the shape's still being made.
func go_to_engines() -> void:
	stage = "engines"
	status.text = "Its engines' glow and style. Facing the wrong way, or its engines in the wrong place? Turn it and move them here: it flies nose first, the glow at its back." if model_path != "" else "Pick its engines' glow while its shape is made, or launch now."
	_show_stage()
	moving.open_engines()


## On to how it moves: how it bobs along, the sliders set from the ship's words to start with.
func go_to_moves() -> void:
	stage = "movement"
	status.text = "How it holds itself as it flies (the yard's ship leans back and forth to show it), and how it travels between places: pick one of five." if model_path != "" else "Set how it moves while its shape is made, or launch now."
	_show_stage()
	moving.open_bob()
	travelling.open()


## On to its hum: variants made from the captain's words, asked for now, each heard on the spot.
func go_to_hum() -> void:
	stage = "hum"
	status.text = "The sound of its engines, all the journey long. Pick one to hear it, then on, or launch."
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
	var how := ShipMoves.read(moving.moves)
	if painted and not visited.has("look"):
		left.append("Its look: %s, with %s." % [ShipLooks.words(looks.look), ShipMoves.lamps_words(str(how["lights"]))])
	if painted and not visited.has("engines"):
		left.append("Its engines: %s, where the game finds its back." % ShipMoves.engine_words(str(how["engines"])))
	if painted and humming.file() == "":
		left.append("Its hum: made for it from your words as you fly (the plain hum till then).")
	if painted and not visited.has("movement"):
		left.append("How it moves: %s." % ShipMoves.bob_words(str(how["flies"])))
	if painted and not travelling.made() and TravelTake.words(travelling.ship_for.call()) != "":
		left.append("How it travels: as every ship does, its engines and nothing more (pick one of the five in Movement to change that).")
	if painted and not tunnelling.made() and TunnelTake.words(tunnelling.ship_for.call()) != "":
		left.append("Its wormholes: read from what you wrote, as you fly.")
	if painted and not crewing.made():
		left.append("Its crew: found for it from your words as you fly.")
	return {"painted": painted, "left": left}


## Back from the words to the crafting: the pictures painted again if the words they were painted from have
## changed (or none are painted yet), else the stage that was open, opened again (each stage re-makes its own
## part only if its own words changed: Russell, 26 Dec).
func resume() -> void:
	var words: Dictionary = words_for.call()
	if stage == "" or not pictures.painted_from(str(words["description"]), str(words["looks"])):
		go_to_pictures()
		return
	match stage:
		"look":
			go_to_look()
		"engines":
			go_to_engines()
		"hum":
			go_to_hum()
		"movement":
			go_to_moves()
		"wormhole":
			go_to_wormhole()
		"crew":
			go_to_crew()
		_:
			_show_stage()


## What's been made at each stage so far, for the ship's page (craft_page.gd), in the strip's order:
## {name, made ("" nothing yet), done, at: the stage open now}.
func made_so_far() -> Array:
	var how := ShipMoves.read(moving.moves)
	var picked: bool = pictures.chosen >= 0 and str(pictures.paths[pictures.chosen]) != ""
	var told := {}
	told["Pictures"] = ["Picture %d of five, picked" % (pictures.chosen + 1) if picked else ("Five being painted from your words…" if pictures.busy() else ""), picked]
	var shaping := picked and model_path == "" and Game.ship_works.busy()
	told["Shape"] = ["Whole, from every side" if model_path != "" else ("Being made from your picture: about a minute…" if shaping else ""), model_path != ""]
	told["Look"] = ["%s, with %s" % [ShipLooks.words(looks.look), ShipMoves.lamps_words(str(how["lights"]))] if visited.has("look") else "", visited.has("look")]
	told["Engines"] = [ShipMoves.engine_words(str(how["engines"])) if visited.has("engines") else "", visited.has("engines")]
	told["Hum"] = ["Hum %d of five" % (humming.chosen + 1) if humming.file() != "" else ("Being made from your words…" if humming.busy() else ""), humming.file() != ""]
	var way := ""
	if travelling.made():
		var take := travelling.take()
		way = str(take.get("reading", "")) if str(take.get("reading", "")) != "" else TravelTake.told({"travel_take": take})
	var moves := ShipMoves.bob_words(str(how["flies"])) if visited.has("movement") else ""
	told["Movement"] = ["%s%s" % [moves, ". Between places: " + way if way != "" else ""] if moves != "" else "", visited.has("movement") and travelling.made()]
	var hole := ""
	if tunnelling.made():
		var its := tunnelling.take()
		hole = str(its.get("reading", "")) if str(its.get("reading", "")) != "" else TunnelTake.told({"tunnel_take": its})
	told["Wormhole"] = [hole, tunnelling.made()]
	var aboard := ", ".join(crewing.crew().map(func(person: Dictionary) -> String: return str(person["name"]))) if crewing.made() else ""
	told["Crew"] = [aboard if aboard != "" else ("Nobody but the ship itself" if crewing.made() else ("Being found from your words…" if crewing.busy() else "")), crewing.made()]
	var rows := []
	for each: String in STAGES:
		rows.append({"name": each, "made": told[each][0], "done": told[each][1], "at": stage == each.to_lower()})
	return rows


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
	_engines_box.visible = stage == "engines"
	_moves_box.visible = stage == "movement"
	_hum_box.visible = stage == "hum"
	_crew_box.visible = stage == "crew"
	var large := ""
	if stage == "pictures":
		large = pictures.looked_at()
	elif stage in ["shape", "look", "wormhole", "engines", "movement", "hum", "crew"] and model_path == "" and pictures.chosen >= 0:
		large = pictures.paths[pictures.chosen]
	preview.emit(large)
	for i in _stage_labels.size():
		var at: bool = stage == str(STAGES[i]).to_lower()
		_stage_labels[i].add_theme_color_override("font_color", Style.ACCENT if at else Style.MUTED)
