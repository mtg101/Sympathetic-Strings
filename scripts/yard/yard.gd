extends Node3D
# gdlint: disable=max-line-length
## The yard, for now (concept: "The ship", "The yard"): the player's ship as plain text fields, all
## in view at once, each named on its left: the ship's name, the player's own words for it (kept as
## the original: golden rule 4), and the ship sheet's fields, filled in by hand until the AI reads
## them from the words. They start filled with the concept's example ship, ready to launch or change;
## Clear all empties them. The generic ship turns slowly beside them; drag to look round it, the
## wheel to zoom (the mouse over the fields is the fields'). Launch starts the game: a new galaxy, saved.

const Style = preload("res://scripts/ui/style.gd")
const GameMenu = preload("res://scripts/ui/game_menu.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const OrbitCamera = preload("res://scripts/space/orbit_camera.gd")
const SpaceBackdrop = preload("res://scripts/space/space_backdrop.gd")

const FEATURES := 4  # up to four features, each with a drawback (concept: the ship sheet)
const LABEL_WIDTH := 190.0
const PANEL_WIDTH := 760.0
const EXAMPLE := {
	"name": "The Patient Whaler",
	"description": "An old whaling ship, refitted for the stars. It grumbles about everything, but it would never leave you behind.",
	"looks": "A converted whaler, patched copper and green glass",
	"personality": "Gloomy, fond of you, hums when nervous",
	"wormhole_effect": "Tears space like wet paper",
	"hum": "Low, with a groan in it",
	"features": [["A greenhouse", "it needs sunlight"], ["A harpoon winch", "it jams in the cold"]],
}
const FIELDS := [
	["looks", "Looks"],
	["personality", "Personality and voice"],
	["wormhole_effect", "Wormhole effect"],
	["hum", "Hum"],
]

var ship: Node3D
var camera: OrbitCamera
var menu: GameMenu
var name_field: LineEdit
var description: TextEdit
var fields := {}
var features: Array[LineEdit] = []
var drawbacks: Array[LineEdit] = []
var launch: Button


func _ready() -> void:
	Game.hum.use(Game.ShipHum.GENERIC)  # (the ship's own hum is made after the yard, from its words)
	SpaceBackdrop.add(self, Vector3(-0.3, 0.8, 0.5), 0.6, 41.0)
	ship = GenericShip.new()
	add_child(ship)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.92, 0.8)
	sun.light_energy = 1.3
	sun.rotation_degrees = Vector3(-40, -35, 0)
	add_child(sun)
	camera = OrbitCamera.new()
	camera.target = ship
	camera.distance = 9.0
	camera.drift = 0.15
	camera.h_offset = -3.6  # (the ship to the right of the fields)
	add_child(camera)
	_build_ui()
	fill(EXAMPLE)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not menu.is_open():
		get_viewport().set_input_as_handled()
		menu.open()


## Fills the fields from a ship laid out as EXAMPLE is ({} empties them all).
func fill(from: Dictionary) -> void:
	name_field.text = str(from.get("name", ""))
	description.text = str(from.get("description", ""))
	for field in FIELDS:
		(fields[field[0]] as LineEdit).text = str(from.get(field[0], ""))
	var listed: Array = from.get("features", [])
	for i in FEATURES:
		features[i].text = str(listed[i][0]) if i < listed.size() else ""
		drawbacks[i].text = str(listed[i][1]) if i < listed.size() else ""
	_check_launch()


## The ship as the fields have it: {name, description (the player's own words), sheet}.
func ship_from_fields() -> Dictionary:
	var sheet := {}
	for field in FIELDS:
		sheet[field[0]] = (fields[field[0]] as LineEdit).text.strip_edges()
	var listed := []
	for i in FEATURES:
		var feature := features[i].text.strip_edges()
		if feature != "":
			listed.append({"feature": feature, "drawback": drawbacks[i].text.strip_edges()})
	sheet["features"] = listed
	return {"name": name_field.text.strip_edges(), "description": description.text.strip_edges(), "sheet": sheet}


## Launch: a new game with this ship, into its first system.
func launch_ship() -> void:
	if name_field.text.strip_edges() == "":
		return
	Game.new_game(ship_from_fields())
	Game.to_system()


func _check_launch() -> void:
	var named := name_field.text.strip_edges() != ""
	launch.disabled = not named
	launch.tooltip_text = "Set off in a new galaxy." if named else "Give your ship a name first."


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := Style.panel(24)
	panel.name = "YardPanel"
	panel.anchor_bottom = 1.0
	panel.offset_left = 36
	panel.offset_top = 30
	panel.offset_bottom = -30
	panel.offset_right = 36 + PANEL_WIDTH
	layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	column.add_child(Style.label("The yard", 34, Style.ACCENT))

	name_field = _line()
	name_field.name = "ShipName"
	name_field.placeholder_text = "Every ship needs a name"
	name_field.text_changed.connect(func(_now: String) -> void: _check_launch())
	column.add_child(_row("Name", name_field))

	description = TextEdit.new()
	description.name = "Description"
	description.placeholder_text = "Your ship in your own words: what it looks like, what it's like, what it's good at and what's wrong with it. Kept just as you write it."
	description.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	description.custom_minimum_size = Vector2(0, 110)
	description.tooltip_text = "Kept just as you write it: everything later stays true to it."
	_field_look(description)
	column.add_child(_row("In your own words", description))

	column.add_child(_gap(4))
	column.add_child(Style.label("The ship sheet", 22, Style.ACCENT))
	var note := Style.label("Later the AI reads your words into this sheet, and you correct it. For now, fill it in yourself: any of it, or none.", 14, Style.MUTED)
	column.add_child(note)
	for field in FIELDS:
		var line := _line()
		line.name = "Sheet_" + field[0]
		fields[field[0]] = line
		column.add_child(_row(field[1], line))
	for i in FEATURES:
		var pair := HBoxContainer.new()
		pair.add_theme_constant_override("separation", 8)
		var feature := _line()
		feature.placeholder_text = "A feature"
		feature.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var drawback := _line()
		drawback.placeholder_text = "its drawback"
		drawback.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pair.add_child(feature)
		var but := Style.label("but", 15, Style.MUTED)
		but.autowrap_mode = TextServer.AUTOWRAP_OFF  # (wrapping, with no width of its own, it stood one letter a line)
		pair.add_child(but)
		pair.add_child(drawback)
		features.append(feature)
		drawbacks.append(drawback)
		column.add_child(_row("Feature %d" % (i + 1), pair))

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	column.add_child(buttons)
	var back := Style.button("Back to title", 18)
	back.pressed.connect(func() -> void: Game.to_title())
	buttons.add_child(back)
	var clear := Style.button("Clear all", 18)
	clear.name = "ClearAll"
	clear.tooltip_text = "Empty every field, to write your own ship from nothing."
	clear.pressed.connect(fill.bind({}))
	buttons.add_child(clear)
	var push := Control.new()
	push.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(push)
	launch = Style.button("Launch", 24, 220)
	launch.name = "Launch"
	launch.pressed.connect(launch_ship)
	buttons.add_child(launch)

	menu = GameMenu.new()
	menu.build("yard")
	menu.back_to_games.connect(func() -> void: Game.to_title())
	layer.add_child(menu)


## A row: its name on the left, its field filling the rest.
static func _row(words: String, field: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var said := Style.label(words, 16)
	said.custom_minimum_size = Vector2(LABEL_WIDTH, 0)
	said.size_flags_vertical = Control.SIZE_SHRINK_BEGIN if field is TextEdit else Control.SIZE_SHRINK_CENTER
	row.add_child(said)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(field)
	return row


static func _gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, height)
	return gap


static func _line() -> LineEdit:
	var line := LineEdit.new()
	line.custom_minimum_size = Vector2(0, 36)
	_field_look(line)
	return line


## Every field the same: a dark box with a faint edge (brighter when it's being typed in), the words
## pale, and a hint (shown while it's empty) clearly dimmer than anything typed.
static func _field_look(field: Control) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.02, 0.025, 0.06, 0.85)
	box.border_color = Color(Style.EDGE, 0.5)
	box.set_border_width_all(1)
	box.set_corner_radius_all(5)
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 6
	box.content_margin_bottom = 6
	var focused := box.duplicate() as StyleBoxFlat
	focused.border_color = Style.ACCENT
	field.add_theme_stylebox_override("normal", box)
	field.add_theme_stylebox_override("focus", focused)
	field.add_theme_stylebox_override("read_only", box)
	field.add_theme_font_size_override("font_size", 16)
	field.add_theme_color_override("font_color", Style.WORDS)
	field.add_theme_color_override("font_placeholder_color", Color(Style.MUTED, 0.45))
	field.add_theme_color_override("caret_color", Style.ACCENT)
