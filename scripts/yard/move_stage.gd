extends VBoxContainer
## The yard's movement stage (concept: "The yard", how it moves; Russell, 24 Dec: a step of its own), in
## the builder strip after the look: how it flies, its engines' glow and its lights, all code's
## (ship_moves.gd, worn by made_ship.gd), picked while the shape's still made if it is. The yard's ship
## leans back and forth meanwhile, so how it banks shows without flying. And which way it faces and where
## its engines sit, the player's to choose (Russell, 25 Dec 2026): the game's guess from the picture is where
## they start, and a ship it got right needs no touching.

## How it moves, as kept in the save ("flies,engines,lights", and the facing and engine place if chosen).
signal moves_picked(moves: String)

const Style = preload("res://scripts/ui/style.gd")
const ShipMoves = preload("res://scripts/ship/ship_moves.gd")

## How it moves, as picked.
var moves := ShipMoves.PLAIN
var flies_buttons := {}
var engine_buttons := {}
var light_buttons := {}
var faces_note: Label
var engines_note: Label
var _picked := {"flies": "steady", "engines": "blue", "lights": "none"}
## The player's facing and engine place (ShipMoves.placed).
var _chosen := {"turn": 0, "placed": false, "across": 0.0, "up": 0.0}


func _init() -> void:
	name = "MoveStage"
	add_theme_constant_override("separation", 8)
	_row("Flies", "flies", ShipMoves.FLIES, flies_buttons, "")
	_row("Engines", "engines", ShipMoves.ENGINES, engine_buttons, ShipMoves.ENGINES_HINT)
	_row("Lights", "lights", ShipMoves.LIGHTS, light_buttons, "")
	faces_note = _presses("Faces", [
		["↶ Turn left", "TurnLeft", "Turn your ship to its left, an eighth of a turn. It flies nose first: the engines' glow marks its back.",
			func() -> void: _turn(ShipMoves.TURN_STEP)],
		["Turn right ↷", "TurnRight", "Turn your ship to its right, an eighth of a turn.", func() -> void: _turn(-ShipMoves.TURN_STEP)],
		["As the game faced it", "FacesAsMade", "Back to the way the game faced it from its picture.", func() -> void: _turn(0)]])
	engines_note = _presses("Engines at", [
		["◀", "EngineLeft", "Move the engines' glow to the ship's left (seen from behind).", func() -> void: _nudge(-1.0, 0.0)],
		["▶", "EngineRight", "Move the engines' glow to the ship's right (seen from behind).", func() -> void: _nudge(1.0, 0.0)],
		["▲", "EngineUp", "Move the engines' glow up.", func() -> void: _nudge(0.0, 1.0)],
		["▼", "EngineDown", "Move the engines' glow down.", func() -> void: _nudge(0.0, -1.0)],
		["Where the game put them", "EnginesAsMade", "Back to where the game found your ship's back.", func() -> void: _unplace()]])
	show_moves(ShipMoves.PLAIN)


## Shows how it moves on the buttons, without saying it's picked.
func show_moves(moving: String) -> void:
	_picked = ShipMoves.read(moving)
	_chosen = ShipMoves.placed(moving)
	moves = _written()
	_light()


func _row(heading: String, part: String, choices: Dictionary, buttons: Dictionary, hint: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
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
			_picked[part] = id
			_pick())
		buttons[id] = button
		row.add_child(button)


## A row of buttons that each do something to the ship (turn it, move its engines), and a note of how it stands.
func _presses(heading: String, buttons: Array) -> Label:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	var said := Style.label(heading, 15)
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	said.custom_minimum_size = Vector2(70, 0)
	row.add_child(said)
	for b: Array in buttons:
		var button := Style.button(str(b[0]), 15)
		button.name = str(b[1])
		Style.tip(button, str(b[2]), heading)
		button.pressed.connect(b[3])
		row.add_child(button)
	var note := Style.label("", 14, Style.MUTED)
	note.name = heading.replace(" ", "") + "Note"
	note.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(note)
	return note


## Turned by this much more (degrees, left positive); 0: back to how the game faced it.
func _turn(by: int) -> void:
	_chosen["turn"] = posmod(int(_chosen["turn"]) + by, 360) if by != 0 else 0
	_pick()


## The engines moved a step across or up, from the middle of its back the first time.
func _nudge(across: float, up: float) -> void:
	_chosen["placed"] = true
	_chosen["across"] = clampf(float(_chosen["across"]) + across * ShipMoves.NUDGE, -1.0, 1.0)
	_chosen["up"] = clampf(float(_chosen["up"]) + up * ShipMoves.NUDGE, -1.0, 1.0)
	_pick()


func _unplace() -> void:
	_chosen["placed"] = false
	_chosen["across"] = 0.0
	_chosen["up"] = 0.0
	_pick()


func _written() -> String:
	return ShipMoves.written(_picked["flies"], _picked["engines"], _picked["lights"], _chosen)


func _pick() -> void:
	moves = _written()
	_light()
	moves_picked.emit(moves)


func _light() -> void:
	var turn := int(_chosen["turn"])
	faces_note.text = "As the game faced it" if turn == 0 else "Turned %d° %s" % [turn if turn <= 180 else 360 - turn, "left" if turn <= 180 else "right"]
	engines_note.text = "Yours" if _chosen["placed"] else "Where the game put them"
	for pair: Array in [[flies_buttons, "flies"], [engine_buttons, "engines"], [light_buttons, "lights"]]:
		var buttons: Dictionary = pair[0]
		for id in buttons:
			(buttons[id] as Button).set_pressed_no_signal(id == _picked[pair[1]])
