extends VBoxContainer
## The yard's movement stage (concept: "The yard", how it moves; Russell, 24 Dec: a step of its own), in
## the builder strip after the look: how it flies, its engines' glow and its lights, all code's
## (ship_moves.gd, worn by made_ship.gd), picked while the shape's still made if it is. The yard's ship
## leans back and forth meanwhile, so how it banks shows without flying.

## How it moves, as kept in the save ("flies,engines,lights").
signal moves_picked(moves: String)

const Style = preload("res://scripts/ui/style.gd")
const ShipMoves = preload("res://scripts/ship/ship_moves.gd")

## How it moves, as picked.
var moves := ShipMoves.PLAIN
var flies_buttons := {}
var engine_buttons := {}
var light_buttons := {}
var _picked := {"flies": "steady", "engines": "blue", "lights": "none"}


func _init() -> void:
	name = "MoveStage"
	add_theme_constant_override("separation", 8)
	_row("Flies", "flies", ShipMoves.FLIES, flies_buttons, "")
	_row("Engines", "engines", ShipMoves.ENGINES, engine_buttons, ShipMoves.ENGINES_HINT)
	_row("Lights", "lights", ShipMoves.LIGHTS, light_buttons, "")
	show_moves(ShipMoves.PLAIN)


## Shows how it moves on the buttons, without saying it's picked.
func show_moves(moving: String) -> void:
	_picked = ShipMoves.read(moving)
	moves = ShipMoves.written(_picked["flies"], _picked["engines"], _picked["lights"])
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
			moves = ShipMoves.written(_picked["flies"], _picked["engines"], _picked["lights"])
			_light()
			moves_picked.emit(moves))
		buttons[id] = button
		row.add_child(button)


func _light() -> void:
	for pair: Array in [[flies_buttons, "flies"], [engine_buttons, "engines"], [light_buttons, "lights"]]:
		var buttons: Dictionary = pair[0]
		for id in buttons:
			(buttons[id] as Button).set_pressed_no_signal(id == _picked[pair[1]])
