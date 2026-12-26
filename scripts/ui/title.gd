extends Node3D
## The title screen, laid out as KTBT's: the name top left; what the game is, lower left; lower right,
## New journey over Your journeys (the latest few, a ship and where it's got to each, the rest on hover),
## and All journeys ▸ growing that panel into every journey, two lines each (its whole sheet on hover),
## to open or delete (two clicks, so a stray one can't lose a journey). Behind it, the starfield and the generic ship
## turning slowly (drag to look round it, the wheel to zoom). Esc opens the menu (Resume, Options, Quit), or closes All journeys first.
## (Saved journeys are "games" in the code and the save files; the player only ever sees "journeys".)

const Style = preload("res://scripts/ui/style.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const GameCard = preload("res://scripts/ui/game_card.gd")
const GameMenu = preload("res://scripts/ui/game_menu.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const OrbitCamera = preload("res://scripts/space/orbit_camera.gd")
const SpaceBackdrop = preload("res://scripts/space/space_backdrop.gd")
const RunLog = preload("res://scripts/util/run_log.gd")

# gdlint: disable=max-line-length
const RECENT := 5  # games on the title screen itself (the rest: All games)
const CORNER := 48.0
const SMALL := Vector2(460, 0)
const BIG := Vector2(900, 520)  # (its top clear of the tagline under the name)
const DELETE_SECONDS := 4.0  # how long a first click on Delete waits for the second
const PITCH := "Describe a spaceship and it's built for you. Together you travel through wormholes into systems nobody has seen, each with its own music, and something there has broken it. Put it right and the way onward opens."
const HOW_IT_PLAYS := [
	"Write your ship: its looks, its voice, what it's good at and what's wrong with it",
	"Look round each system, find what's gone wrong, deal with it in your own words",
	"Bring the music back, and steer to the wormhole by ear",
]

var ship: Node3D
var menu: GameMenu
var games_panel: PanelContainer
var games_heading: Label
var recent: VBoxContainer
var all_list: VBoxContainer
var all_scroll: ScrollContainer
var all_button: Button
var new_button: Button


func _ready() -> void:
	Game.hum.use(Game.ShipHum.GENERIC)  # (the title always hums the generic hum)
	SpaceBackdrop.add(self, Vector3(0.25, 0.85, 0.45), 0.7, 17.0)
	ship = GenericShip.new()
	add_child(ship)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.9, 0.78)
	sun.light_energy = 1.3
	sun.rotation_degrees = Vector3(-35, -50, 0)
	add_child(sun)
	var camera := OrbitCamera.new()
	camera.target = ship
	camera.distance = 8.5
	camera.yaw = 2.6
	camera.pitch = -0.2
	camera.drift = 0.12
	camera.v_offset = -0.8  # (the ship a little above the middle, clear of the corner panels)
	add_child(camera)
	_build_ui()
	fill()
	RunLog.write("title", {"games": SaveStore.list_games().size()})


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not menu.is_open():
		get_viewport().set_input_as_handled()
		if all_scroll.visible:
			show_all(false)
		else:
			menu.open()


## The lists afresh from the saves: the latest few, and every game if All games is open.
func fill() -> void:
	var games := SaveStore.list_games()
	for child in recent.get_children() + all_list.get_children():
		child.get_parent().remove_child(child)
		child.queue_free()
	all_button.text = "All journeys (%d) ▸" % games.size() if not all_scroll.visible else "◂ Back"
	all_button.visible = not games.is_empty()
	if games.is_empty():
		var none := Style.label("No journeys yet. Start a new one: you'll describe your ship in the yard, then set off.", 17, Style.MUTED)
		none.name = "NoGames"
		none.custom_minimum_size = Vector2(SMALL.x - 32, 0)
		recent.add_child(none)
		return
	for i in mini(RECENT, games.size()):
		recent.add_child(_recent_button(games[i], i))
	for game in games:
		all_list.add_child(_all_row(game))


## Your games grown into All games (true), or back to the latest few.
func show_all(on: bool) -> void:
	all_scroll.visible = on
	recent.visible = not on
	games_heading.text = "All journeys" if on else "Your journeys"
	games_panel.custom_minimum_size = BIG if on else SMALL
	new_button.visible = not on
	fill()
	_to_corner.call_deferred()


## Opens a game and goes into its system; if it's gone or broken since the list was made, the lists afresh.
func open_game(id: String) -> void:
	if Game.open_game(id):
		Game.to_system()
	else:
		fill()


## A Delete button not pressed again in time goes back to plain "Delete" (if it's still there: a deleted
## game's button, or a title that's been left, is gone, and a lambda holding the button itself made Godot
## complain "Lambda capture at index 0 was freed").
func _disarm(button_id: int) -> void:
	var button := instance_from_id(button_id) as Button
	if is_instance_valid(button):
		button.set_meta("armed", false)
		button.text = "Delete"
		button.remove_theme_color_override("font_color")


## Delete pressed once arms it ("Delete for good?"); again within DELETE_SECONDS deletes the game.
func press_delete(button: Button, id: String) -> void:
	if not button.get_meta("armed", false):
		button.set_meta("armed", true)
		button.text = "Delete for good?"
		button.add_theme_color_override("font_color", Style.WARN)
		get_tree().create_timer(DELETE_SECONDS).timeout.connect(_disarm.bind(button.get_instance_id()))  # (by its id: the button may be gone by then)
		return
	Game.delete_game(id)
	fill()
	if SaveStore.list_games().is_empty():
		show_all(false)


func _recent_button(game: Dictionary, index: int) -> Button:
	var button := Style.button(GameCard.short(game), 17)
	button.name = "Recent%d" % index
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.clip_text = true
	button.custom_minimum_size = Vector2(0, 58)
	Style.tip(button, GameCard.details(game, false), GameCard.ship_name(game))
	button.pressed.connect(open_game.bind(str(game["id"])))
	var when := Style.label(GameCard.day(int(game.get("last_played", 0))), 13, Style.MUTED)
	when.mouse_filter = Control.MOUSE_FILTER_IGNORE
	when.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	when.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	when.offset_left = -140
	when.offset_right = -10
	when.offset_top = 6
	button.add_child(when)
	return button


func _all_row(game: Dictionary) -> PanelContainer:
	var row := Style.panel(12)
	row.name = "Game_" + str(game["id"])
	Style.tip(row, GameCard.details(game, false), GameCard.ship_name(game))  # (the whole ship sheet on hover; the row itself kept short)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	row.add_child(line)
	var words := Style.label(GameCard.summary(game), 16)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.mouse_filter = Control.MOUSE_FILTER_PASS
	line.add_child(words)
	var buttons := line  # (Open and Delete side by side, so a row is two lines tall)
	var open := Style.button("Open", 17, 120)
	open.name = "Open"
	open.pressed.connect(open_game.bind(str(game["id"])))
	buttons.add_child(open)
	var delete := Style.button("Delete", 15, 170)
	delete.name = "Delete"
	delete.pressed.connect(func() -> void: press_delete(delete, str(game["id"])))
	buttons.add_child(delete)
	return row


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.name = "TitleUI"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var logo := VBoxContainer.new()
	logo.position = Vector2(CORNER + 40, 110)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(logo)
	logo.add_child(Style.label("Sympathetic Strings", 76, Style.ACCENT))
	var line := Style.label("The universe is made of strings, and every star system is a chord.", 22, Style.WORDS)
	line.custom_minimum_size = Vector2(760, 0)
	logo.add_child(line)

	var about := Style.panel()
	about.name = "About"
	about.custom_minimum_size = SMALL
	about.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(about)
	var about_col := VBoxContainer.new()
	about_col.add_theme_constant_override("separation", 10)
	about.add_child(about_col)
	about_col.add_child(Style.label("The ship is yours. The galaxy is the AI's.", 21, Style.ACCENT))
	var pitch := Style.label(PITCH, 17)
	pitch.custom_minimum_size = Vector2(SMALL.x - 32, 0)
	about_col.add_child(pitch)
	for how in HOW_IT_PLAYS:
		var said := Style.label("·  " + how, 16, Style.MUTED)
		said.custom_minimum_size = Vector2(SMALL.x - 32, 0)
		about_col.add_child(said)
	var version := Style.label("Version %s · every AI runs on your own PC" % ProjectSettings.get_setting("application/config/version", "0.1"), 13, Style.MUTED)
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	about_col.add_child(version)

	var right := VBoxContainer.new()
	right.name = "Right"
	right.add_theme_constant_override("separation", 14)
	right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	right.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(right)
	new_button = Style.button("New journey", 28)
	new_button.name = "NewGame"
	new_button.custom_minimum_size = Vector2(SMALL.x, 70)
	Style.tip(new_button, "Describe a new ship in the yard, then set off into a new galaxy: every journey's is different.")
	new_button.pressed.connect(func() -> void: Game.to_yard())
	right.add_child(new_button)
	games_panel = Style.panel()
	games_panel.name = "YourGames"
	games_panel.custom_minimum_size = SMALL
	right.add_child(games_panel)
	var games_col := VBoxContainer.new()
	games_col.add_theme_constant_override("separation", 6)
	games_panel.add_child(games_col)
	games_heading = Style.label("Your journeys", 22, Style.ACCENT)
	games_col.add_child(games_heading)
	recent = VBoxContainer.new()
	recent.name = "Recent"
	recent.add_theme_constant_override("separation", 6)
	games_col.add_child(recent)
	all_scroll = ScrollContainer.new()
	all_scroll.name = "AllGames"
	all_scroll.visible = false
	all_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	all_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	games_col.add_child(all_scroll)
	all_list = VBoxContainer.new()
	all_list.add_theme_constant_override("separation", 8)
	all_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	all_scroll.add_child(all_list)
	all_button = Style.button("All journeys ▸", 17)
	all_button.name = "AllButton"
	all_button.flat = true
	all_button.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	all_button.add_theme_color_override("font_color", Style.COOL)
	all_button.pressed.connect(func() -> void: show_all(not all_scroll.visible))
	games_col.add_child(all_button)

	menu = GameMenu.new()
	menu.build("title")
	menu.quit_pressed.connect(func() -> void: Game.quit())
	layer.add_child(menu)
	_to_corner.call_deferred()


## The corner panels in their corners, their own size.
func _to_corner() -> void:
	var about := find_child("About", true, false) as Control
	var right := find_child("Right", true, false) as Control
	for panel in [about, right]:
		panel.reset_size()
	about.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, int(CORNER))
	right.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, int(CORNER))
