extends VBoxContainer
## The yard's look stage (concept: "The yard", its look; Russell, 24 Dec: a step of its own, with more
## looks), in the builder strip after the shape: a finish, a wear and a glow from within, each drawn by
## code from the model's own colours (ship_looks.gd), picked while the shape's still being made and worn
## the moment it comes (rule 2: something to do meanwhile).

## The look picked, as kept in the save ("finish,wear" and ",glow" if it glows).
signal look_picked(look: String)

const Style = preload("res://scripts/ui/style.gd")
const ShipLooks = preload("res://scripts/ship/ship_looks.gd")

## The look picked.
var look := ShipLooks.PLAIN
var finish_buttons := {}
var wear_buttons := {}
var glow_button: Button
var _finish := "painted"
var _wear := "clean"


func _init() -> void:
	name = "LookStage"
	add_theme_constant_override("separation", 8)
	_row("Finish", ShipLooks.FINISHES, finish_buttons, "Finish_", func(id: String) -> void:
		_finish = id
		_picked())
	_row("Wear", ShipLooks.WEARS, wear_buttons, "Wear_", func(id: String) -> void:
		_wear = id
		_picked())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	var gap := Style.label("", 15)
	gap.custom_minimum_size = Vector2(70, 0)
	row.add_child(gap)
	glow_button = Style.button(ShipLooks.GLOW_WORDS, 15)
	glow_button.name = "Glow"
	glow_button.toggle_mode = true
	Style.tip(glow_button, ShipLooks.GLOW_HINT, ShipLooks.GLOW_WORDS)
	glow_button.toggled.connect(func(_on: bool) -> void: _picked())
	row.add_child(glow_button)
	show_look(ShipLooks.PLAIN)


## Shows a look on the buttons (as the yard reopens a ship, or at the start), without saying it's picked.
func show_look(wearing: String) -> void:
	var read := ShipLooks.read(wearing)
	_finish = read["finish"]
	_wear = read["wear"]
	glow_button.set_pressed_no_signal(read["glow"])
	look = ShipLooks.written(_finish, _wear, read["glow"])
	_light()


func _row(heading: String, choices: Dictionary, buttons: Dictionary, prefix: String, on_pick: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	var said := Style.label(heading, 15)
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	said.custom_minimum_size = Vector2(70, 0)
	row.add_child(said)
	for id: String in choices:
		var button := Style.button(str(choices[id]["words"]), 15)
		button.name = prefix + id
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Style.tip(button, str(choices[id]["hint"]), str(choices[id]["words"]))
		button.pressed.connect(on_pick.bind(id))
		buttons[id] = button
		row.add_child(button)


func _picked() -> void:
	look = ShipLooks.written(_finish, _wear, glow_button.button_pressed)
	_light()
	look_picked.emit(look)


func _light() -> void:
	for id in finish_buttons:
		(finish_buttons[id] as Button).set_pressed_no_signal(id == _finish)
	for id in wear_buttons:
		(wear_buttons[id] as Button).set_pressed_no_signal(id == _wear)
