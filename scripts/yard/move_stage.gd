extends Node
## How the yard's ship moves, across three of the builder strip's stages (Russell, 26 Dec 2026: Moves did too
## much): one holder of what's kept as the ship's moves (ship_moves.gd: "flies,engines,lights" and the facing
## and engine place), and the three boxes of controls the strip puts where they belong:
##   engines_box: the Engines stage: the glow's colour (the common ones as swatches, any other from a colour
##     picker), the engines' style (ShipMoves.STYLES), which way the ship faces and where its engines sit
##     (the game's guess from the picture is where those start; a ship it got right needs no touching);
##   bob_box: the Movement stage: how it bobs along, four sliders (hover, quickness, lean, sway), set to start
##     with by the words model from the ship's words (one small ask when the stage opens: rule 1) and then the
##     player's to drag; dragged, they're the player's and nothing sets them again (rule 4). They're greyed
##     out and can't be dragged while the ask is out (Russell, 26 Dec: half a second; every other stage is
##     open meanwhile, rule 2), and free whatever the answer, or with none;
##   lights_box: its lights, shown in the Look stage: a switch and a colour for each of ShipMoves.LAMPS (running
##     lights, a beacon, a searchlight), and a brightness and a blink slider; which are on to start with is the
##     storyteller's choice, made with the look.
## All code's (rule 3: the model only gives numbers on code's sliders), worn by made_ship.gd. The yard's ship
## leans back and forth meanwhile, so how it banks shows without flying.

## How it moves, as kept in the save ("flies,engines,lights", and the facing and engine place if chosen).
signal moves_picked(moves: String)

const Style = preload("res://scripts/ui/style.gd")
const ShipMoves = preload("res://scripts/ship/ship_moves.gd")
const FirstPick = preload("res://scripts/yard/first_pick.gd")

## How it moves, as picked.
var moves := ShipMoves.PLAIN
var engine_buttons := {}
## The engines' colour of the player's own, and their style's buttons.
var own_colour: ColorPickerButton
var style_buttons := {}
## Its lights (shown in the Look stage): a switch and a colour for each, and the brightness and blink sliders.
var light_buttons := {}
var light_colours := {}
var light_sliders := {}
## The sliders that turn the ship and place its engines, by name (FacesSlider, EngineAcross, EngineHeight, EngineAlong).
var place_sliders := {}
var faces_note: Label
var engines_note: Label
## The four bob sliders, by id, and the note under them.
var bob_sliders := {}
var bob_note: Label
var engines_box: VBoxContainer
var bob_box: VBoxContainer
var lights_box: VBoxContainer
## Gives the ship as written so far: {name, description, sheet: {personality}} (the yard's fields).
var ship_for: Callable = func() -> Dictionary: return {}
## The storyteller chooses first, then the player tweaks (first_pick.gd): how it bobs, its engines, its lights
## (the lights chosen with the look, in the Look stage's ask).
var bob_first := FirstPick.new()
var engines_first := FirstPick.new()
var lights_first := FirstPick.new()
var engines_pick_note: Label
var _into: VBoxContainer
var _lights_held := false  # the look's ask is out, and holding the lights' controls with it  # the box the rows being built go into
var _picked := {"flies": "steady", "engines": "blue", "style": "plume", "lights": "none"}
## Its lights as they stand (ShipMoves.lamps).
var _lamps := {"on": {}, "bright": 0.5, "blink": 0.5}
## The player's facing and engine place (ShipMoves.placed).
var _chosen := {"turn": 0, "placed": false, "across": 0.0, "up": 0.0, "along": 1.0}


func _init() -> void:
	name = "MoveStage"
	engines_box = _box("EnginesBox")
	bob_box = _box("BobBox")
	lights_box = _box("LightsBox")
	_into = lights_box
	_lights()
	_into = bob_box
	for dial: Dictionary in ShipMoves.BOBS:
		_slider(dial)
	bob_note = Style.label("", 14, Style.MUTED)
	bob_note.name = "BobNote"
	bob_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bob_box.add_child(bob_note)
	_into = engines_box
	_swatches()
	_row("Style", "style", ShipMoves.STYLES, style_buttons, "")
	engines_pick_note = Style.label("", 14, Style.MUTED)
	engines_pick_note.name = "EnginesPickNote"
	engines_box.add_child(engines_pick_note)
	for first: FirstPick in [bob_first, engines_first, lights_first]:
		first.changed.connect(_light)
	faces_note = _dial("Faces", "FacesSlider", ["Turned left", "Turned right"], [-180.0, 180.0, 5.0],
		"Turn your ship till its nose points along the arrow in the view above. It flies nose first.",
		func(value: float) -> void: _turn_to(value),
		["As the game faced it", "FacesAsMade", "Back to the way the game faced it from its picture.", func() -> void: _turn_to(0.0)])
	_dial("Engines", "EngineAcross", ["Left", "Right"], [-1.0, 1.0, 0.01], "Move the engines' glow across the ship (seen from behind, as the view is).",
		func(value: float) -> void: _place("across", value))
	_dial("", "EngineHeight", ["Down", "Up"], [-1.0, 1.0, 0.01], "Move the engines' glow down or up.", func(value: float) -> void: _place("up", value))
	engines_note = _dial("", "EngineAlong", ["Nose", "Tail"], [-1.0, 1.0, 0.01], "Move the engines' glow along the ship, from its nose to its tail.",
		func(value: float) -> void: _place("along", value),
		["Where the game put them", "EnginesAsMade", "Back to where the game found your ship's back.", func() -> void: _unplace()])
	show_moves(ShipMoves.PLAIN)


func _box(called: String) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = called
	box.add_theme_constant_override("separation", 8)
	return box


## A slider of how it bobs along: its name, the words at its ends, and the slider between them.
func _slider(dial: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_into.add_child(row)
	var said := Style.label(str(dial["words"]), 15)
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	said.custom_minimum_size = Vector2(90, 0)
	row.add_child(said)
	var low := Style.label(str(dial["low"]), 13, Style.MUTED)
	low.autowrap_mode = TextServer.AUTOWRAP_OFF
	low.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	low.custom_minimum_size = Vector2(150, 0)
	row.add_child(low)
	var slider := HSlider.new()
	slider.name = "Bob_%s" % dial["id"]
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.custom_minimum_size = Vector2(160, 0)
	Style.tip(slider, str(dial["hint"]), str(dial["words"]))
	slider.value_changed.connect(func(_value: float) -> void: _dragged())
	row.add_child(slider)
	var high := Style.label(str(dial["high"]), 13, Style.MUTED)
	high.autowrap_mode = TextServer.AUTOWRAP_OFF
	high.custom_minimum_size = Vector2(120, 0)
	row.add_child(high)
	bob_sliders[dial["id"]] = slider


## Its lights: a switch for each with its colour beside it, then how bright they are and how fast they blink.
func _lights() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_into.add_child(row)
	var said := Style.label("Lights", 14)
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	said.custom_minimum_size = Vector2(84, 0)
	row.add_child(said)
	for id: String in ShipMoves.LAMPS:
		var words := str(ShipMoves.LAMPS[id]["words"])
		var button := Style.button(words, 14)
		button.name = "Lights_%s" % id
		button.toggle_mode = true
		Style.tip(button, str(ShipMoves.LAMPS[id]["hint"]), words)
		button.pressed.connect(func() -> void:
			lights_first.touched()
			if _lamps["on"].has(id):
				_lamps["on"].erase(id)
			else:
				_lamps["on"][id] = _own_light(id)
			_lit())
		light_buttons[id] = button
		row.add_child(button)
		var colour := ColorPickerButton.new()
		colour.name = "LightColour_%s" % id
		colour.edit_alpha = false
		colour.color = ShipMoves.LAMPS[id]["colour"]
		colour.custom_minimum_size = Vector2(34, 24)
		Style.tip(colour, "This light's colour: click to pick it.", words)
		colour.color_changed.connect(func(_picked_colour: Color) -> void: light_coloured(id))
		light_colours[id] = colour
		row.add_child(colour)
	for dial: Array in [["bright", "Bright", "How bright its lights are."], ["blink", "Blink", "How fast its lights flash: steady at the bottom."]]:
		var named := Style.label(str(dial[1]), 14)
		named.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(named)
		var slider := HSlider.new()
		slider.name = "Lights_%s_slider" % dial[0]
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.01
		slider.value = 0.5
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.custom_minimum_size = Vector2(70, 0)
		Style.tip(slider, str(dial[2]), str(dial[1]))
		slider.value_changed.connect(func(value: float) -> void:
			lights_first.touched()
			_lamps[dial[0]] = value
			_lit())
		light_sliders[dial[0]] = slider
		row.add_child(slider)


## A light's colour picked: it's the player's own from here (and the light's on).
func light_coloured(id: String) -> void:
	lights_first.touched()
	_lamps["on"][id] = (light_colours[id] as ColorPickerButton).color.to_html(false)
	_lit()


## A light's colour as its picker stands: "" while it's still its usual one.
func _own_light(id: String) -> String:
	var picked: Color = (light_colours[id] as ColorPickerButton).color
	return "" if picked.is_equal_approx(ShipMoves.LAMPS[id]["colour"]) else picked.to_html(false)


func _lit() -> void:
	_picked["lights"] = ShipMoves.lamps_written(_lamps["on"], float(_lamps["bright"]), float(_lamps["blink"]))
	_pick()


## The engines' colours: a swatch for each common one, None, and a colour picker for any other.
func _swatches() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_into.add_child(row)
	var said := Style.label("Engines", 15)
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	said.custom_minimum_size = Vector2(70, 0)
	row.add_child(said)
	for id: String in ShipMoves.ENGINES:
		var words := str(ShipMoves.ENGINES[id]["words"])
		var button := Style.button(words if id == "none" else "", 15)
		button.name = "Engines_%s" % id
		button.toggle_mode = true
		Style.tip(button, ShipMoves.ENGINES_HINT, words)
		if id != "none":
			button.custom_minimum_size = Vector2(34, 30)
			_swatch(button, ShipMoves.ENGINES[id]["colour"])
		button.pressed.connect(func() -> void:
			engines_first.touched()
			_picked["engines"] = id
			_pick())
		engine_buttons[id] = button
		row.add_child(button)
	var custom := Style.label("Custom", 15)  # (so it's plain the last swatch is one to pick yourself: Russell, 26 Dec)
	custom.name = "EnginesCustomLabel"
	custom.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(custom)
	own_colour = ColorPickerButton.new()
	own_colour.name = "EnginesOwn"
	own_colour.edit_alpha = false
	own_colour.custom_minimum_size = Vector2(46, 30)
	Style.tip(own_colour, "Any other colour for the glow: click to pick it.", "Custom")
	own_colour.color_changed.connect(own_picked)
	row.add_child(own_colour)


## A colour of the player's own for the engines' glow.
func own_picked(colour: Color) -> void:
	engines_first.touched()
	_picked["engines"] = colour.to_html(false)
	_pick()


## A button as a swatch of this colour, ringed in brass when it's the one picked.
static func _swatch(button: Button, colour: Color) -> void:
	var rings := {"normal": [Style.EDGE, 1], "hover": [Style.WORDS, 2], "pressed": [Style.ACCENT, 3], "hover_pressed": [Style.ACCENT, 3],
		"focus": [Color(0, 0, 0, 0), 0]}
	for state: String in rings:
		var box := StyleBoxFlat.new()
		box.bg_color = colour.darkened(0.15)
		box.border_color = rings[state][0]
		box.set_border_width_all(rings[state][1])
		box.set_corner_radius_all(4)
		button.add_theme_stylebox_override(state, box)


## A slider dragged by the player: the four are theirs now, and kept.
func _dragged() -> void:
	bob_first.touched()
	_picked["flies"] = ShipMoves.bob_written(ShipMoves.BOBS.map(func(dial: Dictionary) -> float: return float((bob_sliders[dial["id"]] as HSlider).value)))
	_pick()


## The Movement stage opened (or the Look, which asks for this early: builder_strip.gd):
## the sliders set from the ship's words by the words model, the first time and
## whenever those words have changed since, unless the player's dragged one (theirs: rule 4). One ask at a time.
func open_bob() -> void:
	var ship: Dictionary = ship_for.call()
	bob_first.open(self, "ship bob", _of(ship), ShipMoves.bob_question(ship), func(data: Variant) -> bool:
		var read := ShipMoves.bob_read(data)
		if read.is_empty():
			return false
		_picked["flies"] = ShipMoves.bob_written(read)
		_pick()
		return true)


## The Engines stage opened (or the Look, which asks for this early): their colour and style chosen from the ship's words, the same way.
func open_engines() -> void:
	var ship: Dictionary = ship_for.call()
	engines_first.open(self, "ship engines", _engines_of(ship), ShipMoves.engines_question(ship), func(data: Variant) -> bool:
		var read := ShipMoves.engines_read(data)
		if read.is_empty():
			return false
		_picked["engines"] = read["engines"]
		_picked["style"] = read["style"]
		_pick()
		return true)


## The lights the storyteller chose with the look (the Look stage's ask: their ids), unless the player's picked
## their own.
func lights_chosen(lit: Array) -> void:
	if lights_first.by_hand:
		return
	_lamps["on"] = {}
	for id: String in lit:
		if ShipMoves.LAMPS.has(id):
			_lamps["on"][id] = _own_light(id)
	_lit()


## The lights' row greyed out, or freed, with the look's ask.
func lights_waiting(waiting: bool) -> void:
	_lights_held = waiting
	_light()


## The words a choice is made from ("" with no description: nothing to go on).
static func _of(ship: Dictionary) -> String:
	if str(ship.get("description", "")).strip_edges() == "":
		return ""
	return "%s\n%s\n%s" % [ship.get("name", ""), ship.get("description", ""), ship.get("sheet", {}).get("personality", "")]


## The words the engines are chosen from: those, and the How it travels line (engines_question's), so a
## changed line asks again (first_pick.gd).
static func _engines_of(ship: Dictionary) -> String:
	var of := _of(ship)
	return of if of == "" else "%s\n%s" % [of, str(ship.get("sheet", {}).get("travel", "")).strip_edges()]


## Whether anything here is being set from the ship's words now.
func busy() -> bool:
	return bob_first.asking or engines_first.asking


## Shows how it moves on the buttons, without saying it's picked.
func show_moves(moving: String) -> void:
	_picked = ShipMoves.read(moving)
	_lamps = ShipMoves.lamps(str(_picked["lights"]))
	_chosen = ShipMoves.placed(moving)
	moves = _written()
	_light()


func _row(heading: String, part: String, choices: Dictionary, buttons: Dictionary, hint: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_into.add_child(row)
	var said := Style.label(heading, 15)
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	said.custom_minimum_size = Vector2(70, 0)
	row.add_child(said)
	for id: String in choices:
		var words := str(choices[id]["words"])
		var button := Style.button(words, 15)
		button.name = "%s_%s" % [heading, id]
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Style.tip(button, str(choices[id].get("hint", hint)), words)
		button.pressed.connect(func() -> void:
			(engines_first if part == "style" else lights_first).touched()
			_picked[part] = id
			_pick())
		buttons[id] = button
		row.add_child(button)


## A slider that turns the ship or moves its engines: the words at its ends, an optional button after it that
## puts it back as the game had it ([words, name, hint, pressed]), and a note of how it stands.
func _dial(heading: String, called: String, ends: Array, span: Array, hint: String, dragged: Callable, back: Array = []) -> Label:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_into.add_child(row)
	var said := Style.label(heading, 15)
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	said.custom_minimum_size = Vector2(70, 0)
	row.add_child(said)
	var low := Style.label(str(ends[0]), 13, Style.MUTED)
	low.autowrap_mode = TextServer.AUTOWRAP_OFF
	low.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	low.custom_minimum_size = Vector2(80, 0)
	row.add_child(low)
	var slider := HSlider.new()
	slider.name = called
	slider.min_value = float(span[0])
	slider.max_value = float(span[1])
	slider.step = float(span[2])
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.custom_minimum_size = Vector2(160, 0)
	Style.tip(slider, hint, heading if heading != "" else "Engines")
	slider.value_changed.connect(dragged)
	place_sliders[called] = slider
	row.add_child(slider)
	var high := Style.label(str(ends[1]), 13, Style.MUTED)
	high.autowrap_mode = TextServer.AUTOWRAP_OFF
	high.custom_minimum_size = Vector2(80, 0)
	row.add_child(high)
	if not back.is_empty():
		var button := Style.button(str(back[0]), 14)
		button.name = str(back[1])
		Style.tip(button, str(back[2]), heading if heading != "" else "Engines")
		button.pressed.connect(back[3])
		row.add_child(button)
	var note := Style.label("", 14, Style.MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_OFF
	note.custom_minimum_size = Vector2(170, 0)
	row.add_child(note)
	return note


## The ship turned to face this way: degrees on the slider, left of how the game faced it below nought, right above.
func _turn_to(degrees: float) -> void:
	_chosen["turn"] = posmod(int(round(-degrees)), 360)
	_pick()


## The engines put somewhere on one of the three sliders (across, up, along), from the middle of its back the first time.
func _place(part: String, value: float) -> void:
	_chosen["placed"] = true
	_chosen[part] = clampf(value, -1.0, 1.0)
	_pick()


func _unplace() -> void:
	_chosen["placed"] = false
	_chosen["across"] = 0.0
	_chosen["up"] = 0.0
	_chosen["along"] = 1.0
	_pick()


func _written() -> String:
	return ShipMoves.written(_picked["flies"], ShipMoves.engine_written(_picked["engines"], _picked["style"]), _picked["lights"], _chosen)


func _pick() -> void:
	moves = _written()
	_light()
	moves_picked.emit(moves)


func _light() -> void:
	var turn := int(_chosen["turn"])
	faces_note.text = "As the game faced it" if turn == 0 else "Turned %d° %s" % [turn if turn <= 180 else 360 - turn, "left" if turn <= 180 else "right"]
	engines_note.text = "Yours" if _chosen["placed"] else "Where the game put them"
	var facing := -float(turn if turn <= 180 else turn - 360)
	(place_sliders["FacesSlider"] as HSlider).set_value_no_signal(facing)
	(place_sliders["EngineAcross"] as HSlider).set_value_no_signal(float(_chosen["across"]))
	(place_sliders["EngineHeight"] as HSlider).set_value_no_signal(float(_chosen["up"]))
	(place_sliders["EngineAlong"] as HSlider).set_value_no_signal(float(_chosen.get("along", 1.0)))
	var at := ShipMoves.sliders(str(_picked["flies"]))
	for i in ShipMoves.BOBS.size():
		var slider := bob_sliders[ShipMoves.BOBS[i]["id"]] as HSlider
		slider.set_value_no_signal(float(at[i]))
		slider.editable = not bob_first.holding()  # (greyed out till the storyteller's set them: Russell, 26 Dec)
		slider.modulate.a = 0.35 if bob_first.holding() else 1.0
	for id in engine_buttons:
		(engine_buttons[id] as Button).disabled = engines_first.holding()
		(engine_buttons[id] as Button).modulate.a = 0.35 if engines_first.holding() else 1.0
	for id in style_buttons:
		(style_buttons[id] as Button).disabled = engines_first.holding()
	if own_colour != null:
		own_colour.disabled = engines_first.holding()
	if engines_pick_note != null:
		engines_pick_note.text = "Choosing its engines from your ship's words… Then they're yours to change." if engines_first.asking else (
			"Its glow and style were chosen from your ship's words. Change anything you like." if engines_first.chosen() else "")
	for id in light_buttons:
		(light_buttons[id] as Button).disabled = _lights_held
		(light_buttons[id] as Button).set_pressed_no_signal(_lamps["on"].has(id))
		(light_colours[id] as ColorPickerButton).disabled = _lights_held
		if str(_lamps["on"].get(id, "")) != "":
			(light_colours[id] as ColorPickerButton).color = Color.html(str(_lamps["on"][id]))
	for id in light_sliders:
		(light_sliders[id] as HSlider).set_value_no_signal(float(_lamps[id]))
		(light_sliders[id] as HSlider).editable = not _lights_held
	if own_colour != null and ShipMoves.own_colour(str(_picked["engines"])):
		own_colour.color = ShipMoves.engine_colour(str(_picked["engines"]))
	if bob_first.asking:
		bob_note.text = "Setting these from your ship's words… Then they're yours to drag."
	elif bob_first.by_hand:
		bob_note.text = "Yours: %s." % ShipMoves.bob_words(str(_picked["flies"]))
	elif bob_first.chosen():
		bob_note.text = "Set from your ship's words: %s. Drag any of them to change it." % ShipMoves.bob_words(str(_picked["flies"]))
	else:
		bob_note.text = "How it holds itself as it flies: %s. Drag any of them." % ShipMoves.bob_words(str(_picked["flies"]))
	for pair: Array in [[engine_buttons, "engines"], [style_buttons, "style"]]:
		var buttons: Dictionary = pair[0]
		for id in buttons:
			(buttons[id] as Button).set_pressed_no_signal(id == _picked[pair[1]])
