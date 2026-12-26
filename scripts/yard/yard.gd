extends Node3D
# gdlint: disable=max-line-length
## The yard, for now (concept: "The ship", "The yard"): the player's ship as plain text fields, all
## in view at once, each named on its left: the ship's name, the player's own words for it (kept as
## the original: golden rule 4), and the ship sheet's fields, filled in by hand until the AI reads
## them from the words. They start filled with the concept's example ship, ready to launch or change;
## Start from fills them with one of six ready-written ships (starting_ships.gd), or with a random one the words model
## writes from code's dice (random_ship.gd: asked first if it would replace words the player typed); Clear all empties them. The ship turns slowly beside them, the default one till the player's is
## made; drag to look round it, the wheel to zoom (the mouse over the fields is the fields'). Under it,
## the builder strip (builder_strip.gd) makes the ship from the words in stages. Launch starts the
## game: a new galaxy, saved, with the ship as it's shown.

const Style = preload("res://scripts/ui/style.gd")
const GameMenu = preload("res://scripts/ui/game_menu.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const ShipLights = preload("res://scripts/ship/ship_lights.gd")
const StartingShips = preload("res://scripts/ship/starting_ships.gd")
const RandomShip = preload("res://scripts/ship/random_ship.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const OrbitCamera = preload("res://scripts/space/orbit_camera.gd")
const SpaceBackdrop = preload("res://scripts/space/space_backdrop.gd")

const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const WordsField = preload("res://scripts/ui/words_field.gd")
const BuilderStrip = preload("res://scripts/yard/builder_strip.gd")
const MadeShip = preload("res://scripts/ship/made_ship.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const LABEL_WIDTH := 190.0
## The keynote explained where it's first met (Russell: it needs explaining in the yard, not only on hover).
const KEYNOTE_NOTE := ("The one thing that makes your ship unlike any other, and what it costs. When you try something "
	+ "in a system, it can tip the odds your way, or its cost against you. Each system you put right adds a resonance "
	+ "to it: pick one of three, up to six.")
const PANEL_WIDTH := 760.0
## How big the picture looked at is shown while choosing (above the strip, over the ship).
const PREVIEW := 420.0
## The yard starts with the first ship to start from (the concept's example).
const EXAMPLE: Dictionary = StartingShips.SHIPS[0]
const FIELDS := ShipSheet.FIELDS

## The picture looked at while choosing, shown large above the strip.
var preview: TextureRect
## The ship shown: the default (GenericShip, an outline once painting's begun), or as made (MadeShip).
var ship: Node3D
var camera: OrbitCamera
var lights: ShipLights
var menu: GameMenu
var name_field: WordsField
var description: WordsField
var fields := {}
var keynote: WordsField  # the one thing that makes this ship (concept: Resonances)
var keynote_cost: WordsField
var launch: Button
## Asks before launching early (ask_launch): what's done for the player, or that they'd fly the yard's ship.
var launch_check: Node
var start_from: OptionButton
## What the random ship's doing, over the buttons (hidden when there's nothing to say).
var random_note: Label
## Asks before a random ship replaces words the player typed.
var random_check: Node
## Whether a random ship's being written now (one at a time: another ask does nothing).
var writing := false
var strip: BuilderStrip
var _launching := false
var _filled: Array = []  # the fields as they were last filled (fill): any difference is the player's typing


func _ready() -> void:
	Game.hum.use(Game.ShipHum.GENERIC)  # (the generic hum till one's picked in the Hum stage)
	SpaceBackdrop.add(self, Vector3(-0.3, 0.8, 0.5), 0.6, 41.0)
	ship = GenericShip.new()
	add_child(ship)
	lights = ShipLights.new(ship)  # (the ship's only light here: key, fill and rim, turned with the camera)
	add_child(lights)
	camera = OrbitCamera.new()
	camera.target = ship
	camera.distance = 9.0
	camera.drift = 0.15
	camera.offset_share = Vector2(-0.4, -0.155)  # (the ship to the right of the fields and above the builder strip, at any zoom)
	add_child(camera)
	Game.ship_works.stop()  # (a new ship: nothing shaped yet)
	_build_ui()
	strip.pictures.clear_folder()  # (a new ship: nothing painted yet)
	fill(EXAMPLE)
	if Game.makers.painter.has_method("get_ready"):
		Game.makers.painter.call("get_ready")  # (started from the title screen already; this catches one that failed or was stopped)


func _exit_tree() -> void:
	if _launching:
		return  # (the whole model carries on being made: the journey flies an outline till then)
	Game.ship_works.stop()
	Game.makers.stop()  # (nothing still being made for a yard that's gone)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and random_check != null:
		get_viewport().set_input_as_handled()
		random_check.queue_free()  # (Esc keeps the player's words)
		random_check = null
	elif event.is_action_pressed("ui_cancel") and launch_check != null:
		get_viewport().set_input_as_handled()
		launch_check.queue_free()  # (Esc keeps building)
		launch_check = null
	elif event.is_action_pressed("ui_cancel") and not menu.is_open():
		get_viewport().set_input_as_handled()
		menu.open()


## One of the ships to start from, chosen from the list (its first entry, the list's name, isn't one).
func _start_from(index: int) -> void:
	if index >= 1 and index <= StartingShips.SHIPS.size():
		fill(StartingShips.SHIPS[index - 1])
		RunLog.write("start_from", {"ship": StartingShips.SHIPS[index - 1]["name"]})
	elif index == StartingShips.SHIPS.size() + 1:
		random_ship()
	start_from.select(0)


## A random ship asked for: written straight away, unless it would replace words the player has typed, when
## it's asked first. One at a time: while one's being written, nothing (golden rule 1).
func random_ship(roll_seed: int = randi()) -> void:
	if writing:
		return
	if typed():
		if random_check != null:
			random_check.queue_free()
		random_check = _question("RandomCheck", "Replace what you've written?",
			"A random ship fills every field. The words you've typed here would be gone.", [],
			"Keep my words", "Write a random ship", func() -> void: write_random(roll_seed))
	else:
		write_random(roll_seed)


## Whether the fields hold anything the player typed since they were last filled.
func typed() -> bool:
	return _words() != _filled


## Every field's words, in order.
func _words() -> Array:
	var now := [name_field.text, description.text, keynote.text, keynote_cost.text]
	for field in FIELDS:
		now.append((fields[field[0]] as WordsField).text)
	return now


## Code rolls a ship's makings, the words model makes one ship of them, and it fills the fields: unless the
## player's typed in them meanwhile, when theirs are kept. The old words stay till it comes (never a blank: rule 2).
func write_random(roll_seed: int) -> void:
	if writing:
		return
	writing = true
	start_from.set_item_disabled(StartingShips.SHIPS.size() + 1, true)
	var before := _words()
	var rolled := RandomShip.ingredients(roll_seed)
	var asked := RandomShip.question(rolled)
	_note("Writing you a ship from the dice: %s…" % RandomShip.said(rolled))
	RunLog.write("random_ship", {"seed": roll_seed, "rolled": rolled})
	var reply: Dictionary = await Game.makers.ask("random ship", asked["messages"], asked["schema"])
	if not is_inside_tree():
		return
	writing = false
	start_from.set_item_disabled(StartingShips.SHIPS.size() + 1, false)
	var made := RandomShip.read(reply["data"]) if reply["ok"] else {}
	if made.is_empty():
		_note("A ship couldn't be written just now (%s). Try again, or start from one in the list." % (reply["error"] if not reply["ok"] else "the answer wasn't a ship"))
	elif _words() != before:
		_note("A ship was written, but you'd changed your words meanwhile: yours are kept.")
	else:
		fill(made)
		_note("Written from the dice (%s). It's yours now: change anything." % RandomShip.said(rolled))
	RunLog.write("random_ship_done", {"seed": roll_seed, "ok": not made.is_empty(), "name": made.get("name", ""), "ms": reply["ms"]})


func _note(words: String) -> void:
	random_note.text = words
	random_note.visible = words != ""


## Fills the fields from a ship laid out as EXAMPLE is ({} empties them all).
func fill(from: Dictionary) -> void:
	name_field.text = str(from.get("name", ""))
	description.text = str(from.get("description", ""))
	for field in FIELDS:
		(fields[field[0]] as WordsField).text = str(from.get(field[0], ""))
	var note: Array = from.get("keynote", ["", ""])
	keynote.text = str(note[0])
	keynote_cost.text = str(note[1])
	_filled = _words()
	_check_launch()


## The ship as the fields have it: {name, description (the player's own words), sheet (with its
## keynote), resonances (none yet), model (its 3D
## model's files and look, once a picture's being shaped: {picture, whole ("" till done), look}), and picture
## (the one picked and the player's words for its changes, if one was: {path, changes})}.
func ship_from_fields() -> Dictionary:
	var sheet := {}
	for field in FIELDS:
		sheet[field[0]] = (fields[field[0]] as WordsField).text.strip_edges()
	var what := keynote.text.strip_edges()
	sheet["keynote"] = {"what": what, "cost": keynote_cost.text.strip_edges()} if what != "" else {}
	var ship_now := {"name": name_field.text.strip_edges(), "description": description.text.strip_edges(), "sheet": sheet, "resonances": []}
	var made := strip.model()
	if not made.is_empty():
		ship_now["model"] = made
	if strip.crewing.made():  # (the crew found in the yard, as typed over; none made, they're found in flight)
		ship_now["crew"] = strip.crewing.crew()
	if strip.tunnelling.made():  # (its take on the tunnel picked in the yard; none picked, it's read from the words in flight)
		ship_now["tunnel_take"] = strip.tunnelling.take()
	if strip.travelling.made():  # (its way of travelling picked in the yard; none picked, it flies as every ship does)
		ship_now["travel_take"] = strip.travelling.take()
	if strip.humming.file() != "":  # (the hum picked in the yard; none picked, one's made from the words in flight)
		ship_now["hum_file"] = strip.humming.file()
	var chosen := strip.pictures.chosen
	if chosen >= 0 and strip.pictures.paths[chosen] != "":  # (the picture picked)
		ship_now["picture"] = {"path": strip.pictures.paths[chosen]}
	return ship_now


## The yard's made files (picture, models) copied beside the game's save, so building another ship
## never touches this one's (a whole model still being made is kept when it's done: system_view.gd).
static func keep_made(game: Dictionary) -> void:
	var id := str(game["id"])
	var made: Dictionary = game["ship"].get("model", {})
	for key in ["picture", "rough", "whole"]:
		if made.has(key):
			made[key] = SaveStore.keep_made(id, str(made[key]))
	if game["ship"].has("hum_file"):
		game["ship"]["hum_file"] = SaveStore.keep_made(id, str(game["ship"]["hum_file"]))
	for person: Dictionary in game["ship"].get("crew", []):  # (the crew's portraits painted in the yard)
		if person.has("portrait"):
			person["portrait"] = SaveStore.keep_made(id, str(person["portrait"]))
	var picked: Dictionary = game["ship"].get("picture", {})
	if picked.has("path"):
		picked["path"] = SaveStore.keep_made(id, str(picked["path"]))
	Game.save()


## Shows the made model from this file in this look, moving so ("" the default ship again, as an outline
## once painting's begun). In the yard it leans back and forth, so how it banks shows without flying.
func show_ship(path: String, look: String, moves: String = MadeShip.ShipMoves.PLAIN) -> void:
	if path == "":
		var default := GenericShip.new()
		default.outline(strip.stage != "")
		_put_ship(default)
	elif ship is MadeShip and (ship as MadeShip).path == path:
		(ship as MadeShip).wear(look)
		(ship as MadeShip).move(moves)
	else:
		var made := MadeShip.new(path, look, moves)
		made.showing = true
		if made.path == path:
			_put_ship(made)
		else:
			made.free()


## Shows this picture large while choosing ("" hides it, and the ship's seen again).
func show_preview(path: String) -> void:
	preview.visible = path != "" and FileAccess.file_exists(path)
	if preview.visible:
		preview.texture = ImageTexture.create_from_image(Image.load_from_file(path))
	ship.visible = not preview.visible


func _put_ship(new_ship: Node3D) -> void:
	ship.queue_free()
	ship = new_ship
	ship.visible = preview == null or not preview.visible  # (hidden behind a picture being chosen)
	add_child(ship)
	camera.target = ship
	lights.ship = ship


## Launch: a new game with this ship, into its first system.
func launch_ship() -> void:
	if name_field.text.strip_edges() == "":
		return
	_launching = true
	var game := Game.new_game(ship_from_fields())
	keep_made(game)
	Game.ship_works.for_game = str(game["id"])  # (a whole model still being made is kept for this journey)
	Game.to_system()


## Launch pressed: straight off if the ship's finished (the last stage seen), else asked first (Russell,
## 24 Dec): what will be done for them (the picked picture shaped in flight, its look and how it moves as
## they stand), or with nothing painted, that they'd fly the yard's own ship. Finish it for me, or keep building.
func ask_launch() -> void:
	if name_field.text.strip_edges() == "":
		return
	var undone := strip.unfinished()
	if undone["painted"] and (undone["left"] as Array).is_empty():
		launch_ship()
		return
	if launch_check != null:
		launch_check.queue_free()
	var painted: bool = undone["painted"]
	launch_check = _question("LaunchCheck", "Launch before it's finished?" if painted else "Launch in the yard's own ship?",
		"Your ship isn't finished yet. Launch now and the rest is done for you:" if painted else "You haven't crafted your ship yet, so you'd set off in the yard's own plain ship, not one made from your words.",
		undone["left"], "Keep building", "Finish it for me and launch" if painted else "Launch in the yard's ship", func() -> void:
			strip.finish_for_player()
			launch_ship())


## A question over the yard, which waits behind it: a heading, what's said, any lines under it, and two
## buttons: stay (the safe one, focused: Enter and Esc choose it) and go, which does what's asked.
func _question(called: String, heading: String, said: String, lines: Array, stay: String, go_on: String, then: Callable) -> Node:
	var layer := CanvasLayer.new()
	layer.layer = 5
	layer.name = called
	add_child(layer)
	var cover := Control.new()
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = Control.MOUSE_FILTER_STOP  # (the yard waits behind it)
	layer.add_child(cover)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.015, 0.04, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.add_child(dim)
	var middle := CenterContainer.new()
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.add_child(middle)
	var panel := Style.panel(26)
	panel.custom_minimum_size = Vector2(640, 0)
	middle.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	column.add_child(Style.label(heading, 26, Style.ACCENT))
	var told := Style.label(said, 16)
	told.name = called + "Words"
	told.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(told)
	for each: String in lines:
		var line := Style.label("•  " + each, 15, Style.MUTED)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(line)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.alignment = BoxContainer.ALIGNMENT_END
	column.add_child(row)
	var close := func() -> void:
		layer.queue_free()
		if launch_check == layer:
			launch_check = null
		if random_check == layer:
			random_check = null
	var keep := Style.button(stay, 18)
	keep.name = "Stay"
	keep.pressed.connect(close)
	row.add_child(keep)
	var go := Style.button(go_on, 18)
	go.name = "GoOn"
	go.pressed.connect(func() -> void:
		close.call()
		then.call())
	row.add_child(go)
	keep.grab_focus.call_deferred()  # (Enter stays: going on is the bigger step)
	return layer


func _check_launch() -> void:
	var named := name_field.text.strip_edges() != ""
	launch.disabled = not named
	Style.tip(launch, "Set off in a new galaxy." if named else "Give your ship a name first.")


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
	column.add_child(Style.label("Your ship", 34, Style.ACCENT))
	column.add_child(Style.label("Name it and describe it: the pictures and its 3D shape are made from what you write here.", 14, Style.MUTED))

	name_field = _line(ShipSheet.LIMITS["name"])
	name_field.name = "ShipName"
	name_field.placeholder_text = "Every ship needs a name"
	name_field.text_changed.connect(func(_now: String) -> void: _check_launch())
	column.add_child(_row("Its name", name_field))

	description = _line(ShipSheet.LIMITS["description"])
	description.rest_lines = 4
	description.name = "Description"
	description.placeholder_text = "What it looks like, what it's like, what it's good at and what's wrong with it. The pictures are painted from this, word for word."
	Style.tip(description, "The pictures and your ship's 3D shape are made from this, word for word, and everything later stays true to it (one paragraph, up to 600 letters).", "Describe it")
	column.add_child(_row("Describe it", description))

	column.add_child(_gap(4))
	for field in FIELDS:  # (no heading of their own: Russell, 25 Dec; each one's hover says what it sets)
		var line := _line(ShipSheet.LIMITS["field"])
		line.name = "Sheet_" + field[0]
		line.placeholder_text = field[2]
		Style.tip(line, field[2], field[1])
		fields[field[0]] = line
		column.add_child(_row(field[1], line))
	column.add_child(_gap(4))
	var keynote_heading := Style.label("Your keynote", 22, Style.ACCENT)
	column.add_child(keynote_heading)
	Style.tip(keynote_heading, ShipSheet.KEYNOTE_HELP, "Keynote")
	column.add_child(Style.label(KEYNOTE_NOTE, 14, Style.MUTED))
	keynote = _line(ShipSheet.LIMITS["keynote"])
	keynote.name = "Keynote"
	keynote.placeholder_text = "The one thing that makes it this ship"
	keynote_cost = _line(ShipSheet.LIMITS["keynote"])
	keynote_cost.name = "KeynoteCost"
	keynote_cost.placeholder_text = "What it costs, or where it lets you down"
	column.add_child(_row("What makes it", keynote))
	column.add_child(_row("But it costs", keynote_cost))
	for part: Control in [keynote, keynote_cost]:
		Style.tip(part, ShipSheet.KEYNOTE_HELP, "Keynote")

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)
	random_note = Style.label("", 14, Style.MUTED)
	random_note.name = "RandomNote"
	random_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	random_note.visible = false
	column.add_child(random_note)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	column.add_child(buttons)
	var back := Style.button("Back to title", 18)
	back.pressed.connect(func() -> void: Game.to_title())
	buttons.add_child(back)
	var clear := Style.button("Clear all", 18)
	clear.name = "ClearAll"
	Style.tip(clear, "Empty every field, to write your own ship from nothing.")
	clear.pressed.connect(fill.bind({}))
	buttons.add_child(clear)
	start_from = OptionButton.new()
	start_from.name = "StartFrom"
	start_from.add_theme_font_size_override("font_size", 18)
	start_from.add_item("Start from…")
	start_from.set_item_disabled(0, true)
	for offered: Dictionary in StartingShips.SHIPS:
		start_from.add_item(str(offered["name"]))
	start_from.add_item("A random ship")  # (written on the spot from code's dice: random_ship.gd)
	Style.tip(start_from, "Fill every field with a ready-written ship, or a random one written for you from a roll of the dice: yours to change before you craft it.")
	start_from.item_selected.connect(_start_from)
	buttons.add_child(start_from)
	var push := Control.new()
	push.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(push)
	launch = Style.button("Launch", 24, 220)
	launch.name = "Launch"
	launch.pressed.connect(ask_launch)
	buttons.add_child(launch)

	strip = BuilderStrip.new()
	strip.anchor_left = 1.0
	strip.anchor_right = 1.0
	strip.anchor_top = 1.0
	strip.anchor_bottom = 1.0
	strip.offset_left = -(1600.0 - 36.0 - PANEL_WIDTH - 60.0)
	strip.offset_right = -36
	strip.offset_bottom = -30
	strip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	strip.words_for = func() -> Dictionary: return {"description": description.text, "looks": ""}
	strip.humming.ship_for = func() -> Dictionary:
		return {"name": name_field.text.strip_edges(), "description": description.text.strip_edges(), "sheet": {"hum": (fields["hum"] as WordsField).text.strip_edges()}}
	strip.tunnelling.ship_for = func() -> Dictionary:
		return {"name": name_field.text.strip_edges(), "description": description.text.strip_edges(),
			"sheet": {"wormhole_effect": (fields["wormhole_effect"] as WordsField).text.strip_edges()}}
	strip.travelling.ship_for = func() -> Dictionary:
		return {"name": name_field.text.strip_edges(), "description": description.text.strip_edges(),
			"sheet": {"travel": (fields["travel"] as WordsField).text.strip_edges()}}
	strip.moving.ship_for = func() -> Dictionary:
		return {"name": name_field.text.strip_edges(), "description": description.text.strip_edges(),
			"sheet": {"personality": (fields["personality"] as WordsField).text.strip_edges()}}
	strip.crewing.ship_for = func() -> Dictionary:
		return {"name": name_field.text.strip_edges(), "description": description.text.strip_edges(), "sheet": {"crew": (fields["crew"] as WordsField).text.strip_edges()}}
	strip.started.connect(func() -> void:
		if ship is GenericShip:
			(ship as GenericShip).outline(true))
	strip.model_changed.connect(show_ship)
	layer.add_child(strip)
	preview = TextureRect.new()  # (the picture looked at, large, over the ship while choosing)
	preview.name = "PicturePreview"
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.visible = false
	preview.position = Vector2(36.0 + PANEL_WIDTH + 60.0 + (1600.0 - 36.0 - PANEL_WIDTH - 60.0 - 36.0 - PREVIEW) * 0.5, 40.0)
	preview.size = Vector2(PREVIEW, PREVIEW)
	layer.add_child(preview)
	strip.preview.connect(show_preview)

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
	var tall := field is WordsField and (field as WordsField).rest_lines > 1
	said.size_flags_vertical = Control.SIZE_SHRINK_BEGIN if tall else Control.SIZE_SHRINK_CENTER
	row.add_child(said)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(field)
	return row


static func _gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, height)
	return gap


## A field for the player's words, at most limit letters (words_field.gd: one line at rest, the
## whole opened to edit).
static func _line(limit: int) -> WordsField:
	var field := WordsField.new()
	field.max_length = limit
	return field
