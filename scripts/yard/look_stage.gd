extends VBoxContainer
## The yard's look stage (concept: "The yard", its look; Russell, 26 Dec 2026: sliders, each one thing the eye
## can follow, in place of the rows of ready-made effects), in the builder strip after the shape: seven
## sliders (ship_looks.gd's DIALS: shine, metal, brightness, colour, tint, wear, glow), what the wear is and
## the glow's colour, all drawn by code from the model's own colours. The storyteller chooses first
## (first_pick.gd): as the stage opens the words model sets them from the ship's words, and which lights it
## carries (the lights' own controls are move_stage.gd's, shown under these), everything greyed out till it
## has, three seconds at most; then they're the player's. Open while the shape's still being made, and worn the moment it comes
## (rule 2: something to do meanwhile).

## The look picked, as kept in the save (ship_looks.gd).
signal look_picked(look: String)
## The storyteller's choice of lights (ship_moves.gd's lamps' ids): the strip passes it to the lights' own controls.
signal lights_chosen(lamps: Array)

const Style = preload("res://scripts/ui/style.gd")
const ShipLooks = preload("res://scripts/ship/ship_looks.gd")
const ShipMoves = preload("res://scripts/ship/ship_moves.gd")
const FirstPick = preload("res://scripts/yard/first_pick.gd")

## The look picked.
var look := ShipLooks.PLAIN
## The sliders by id, what the wear is (its buttons) and the glow's colour.
var sliders := {}
var kind_buttons := {}
var glow_colour: ColorPickerButton
## The storyteller chooses the look first, from the ship's words, as the stage opens; then it's the player's.
var first := FirstPick.new()
var note: Label
## Gives the ship as written so far: {name, description}.
var ship_for: Callable = func() -> Dictionary: return {}
var _kind := "grime"
var _grid: GridContainer


func _init() -> void:
	name = "LookStage"
	add_theme_constant_override("separation", 6)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 24)
	_grid.add_theme_constant_override("v_separation", 4)
	add_child(_grid)
	for dial: Dictionary in ShipLooks.DIALS:
		var row := _slider(dial)
		if dial["id"] == "glow":
			glow_colour = ColorPickerButton.new()
			glow_colour.name = "GlowColour"
			glow_colour.edit_alpha = false
			glow_colour.color = ShipLooks.PALE
			glow_colour.custom_minimum_size = Vector2(40, 24)
			Style.tip(glow_colour, "The colour of its glow: click to pick it.", "Glow colour")
			glow_colour.color_changed.connect(func(_colour: Color) -> void:
				first.touched()
				_picked())
			row.add_child(glow_colour)
	var kinds := HBoxContainer.new()
	kinds.add_theme_constant_override("separation", 6)
	_grid.add_child(kinds)
	var said := Style.label("Worn with", 14)
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	said.custom_minimum_size = Vector2(84, 0)
	kinds.add_child(said)
	for id: String in ShipLooks.WEAR_KINDS:
		var button := Style.button(str(ShipLooks.WEAR_KINDS[id]["words"]), 14)
		button.name = "Wear_%s" % id
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Style.tip(button, "What it's worn with: %s. Shows as the Wear slider goes up." % ShipLooks.WEAR_KINDS[id]["hint"], str(ShipLooks.WEAR_KINDS[id]["words"]))
		button.pressed.connect(func() -> void:
			first.touched()
			_kind = id
			_picked())
		kind_buttons[id] = button
		kinds.add_child(button)
	note = Style.label("", 14, Style.MUTED)
	note.name = "LookNote"
	add_child(note)
	first.changed.connect(_light)
	show_look(ShipLooks.PLAIN)


## The stage opened: the look chosen from the ship's words by the words model (first_pick.gd).
func open() -> void:
	var ship: Dictionary = ship_for.call()
	var of := str(ship.get("description", "")).strip_edges()
	var words := of if of == "" else "%s\n%s" % [ship.get("name", ""), of]
	var colours := _colours()
	first.open(self, "ship look", words, ShipLooks.question(ship, colours, ShipMoves.LAMPS), func(data: Variant) -> bool:
		var read := ShipLooks.answer_read(data, colours, ShipMoves.LAMPS)
		if read.is_empty():
			return false
		var chosen: Color = colours[read["glow"]]["colour"]
		look = ShipLooks.dials_written(read["values"], read["kind"], chosen.to_html(false))
		show_look(look)
		look_picked.emit(look)
		lights_chosen.emit(read["lamps"])
		return true)


## Whether the look is being chosen from the ship's words now.
func busy() -> bool:
	return first.asking


## Shows a look on the sliders (as the yard reopens a ship, or at the start), without saying it's picked.
func show_look(wearing: String) -> void:
	look = wearing
	var at := ShipLooks.shown(wearing)
	for i in ShipLooks.DIALS.size():
		(sliders[ShipLooks.DIALS[i]["id"]] as HSlider).set_value_no_signal(float(at["values"][i]))
	_kind = at["kind"]
	glow_colour.color = Color.html(str(at["glow"]))
	_light()


## The colours the storyteller can name for the glow (the engines' common ones).
static func _colours() -> Dictionary:
	var out := {}
	for id: String in ShipMoves.ENGINES:
		if id != "none":
			out[id] = ShipMoves.ENGINES[id]
	return out


## A slider: its name and the slider (the words at its ends on hover), in the grid.
func _slider(dial: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_child(row)
	var said := Style.label(str(dial["words"]), 14)
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	said.custom_minimum_size = Vector2(84, 0)
	Style.tip(said, "%s to %s. %s" % [dial["low"], str(dial["high"]).to_lower(), dial["hint"]], str(dial["words"]))
	row.add_child(said)
	var slider := HSlider.new()
	slider.name = "Look_%s" % dial["id"]
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.custom_minimum_size = Vector2(120, 0)
	Style.tip(slider, "%s to %s. %s" % [dial["low"], str(dial["high"]).to_lower(), dial["hint"]], str(dial["words"]))
	slider.value_changed.connect(func(_value: float) -> void:
		first.touched()
		_picked())
	row.add_child(slider)
	sliders[dial["id"]] = slider
	return row


func _picked() -> void:
	var values := ShipLooks.DIALS.map(func(dial: Dictionary) -> float: return float((sliders[dial["id"]] as HSlider).value))
	look = ShipLooks.dials_written(values, _kind, glow_colour.color.to_html(false))
	_light()
	look_picked.emit(look)


func _light() -> void:
	for id in sliders:
		(sliders[id] as HSlider).editable = not first.holding()  # (greyed out till the storyteller's chosen)
		(sliders[id] as HSlider).modulate.a = 0.35 if first.holding() else 1.0
	for id in kind_buttons:
		(kind_buttons[id] as Button).set_pressed_no_signal(id == _kind)
		(kind_buttons[id] as Button).disabled = first.holding()
	glow_colour.disabled = first.holding()
	if first.asking:
		var then := "Then it's yours to change." if first.holding() else "Change anything meanwhile and it's yours."
		note.text = "Choosing its look from your ship's words… %s" % then
	elif first.chosen():
		note.text = "Chosen from your ship's words: %s. Change anything you like." % ShipLooks.words(look)
	else:
		note.text = "Its look: %s." % ShipLooks.words(look)
