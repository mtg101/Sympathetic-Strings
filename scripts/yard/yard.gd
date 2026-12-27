extends Node3D
# gdlint: disable=max-line-length
## The yard, for now (concept: "The ship", "The yard"): the player's ship as plain text fields, all
## in view at once, each named on its left: the ship's name, the player's own words for it (kept as
## the original: golden rule 4), and the ship sheet's fields, filled in by hand until the AI reads
## them from the words. They start filled with a random ship (Russell, 26 Dec 2026: no ready-written ships to
## pick from, no Clear all): written by the words model from a roll of code's dice (random_ship.gd), the fields
## greyed out and marked meanwhile; code's own plain ship from the roll if no ship comes. All of it theirs to change
## (rule 4). Another ship writes a different one, asking first if it would replace words the player typed. The ship turns slowly beside them, the default one till the player's is
## made; drag to look round it, the wheel to zoom (the mouse over the fields is the fields'). Under it,
## the builder strip (builder_strip.gd) makes the ship from the words in stages. Launch starts the
## game: a new galaxy, saved, with the ship as it's shown.

const Style = preload("res://scripts/ui/style.gd")
const GameMenu = preload("res://scripts/ui/game_menu.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const ShipLights = preload("res://scripts/ship/ship_lights.gd")
const RandomShip = preload("res://scripts/ship/random_ship.gd")
const CraftPage = preload("res://scripts/yard/craft_page.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const OrbitCamera = preload("res://scripts/space/orbit_camera.gd")
const SpaceBackdrop = preload("res://scripts/space/space_backdrop.gd")

const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const WordsField = preload("res://scripts/ui/words_field.gd")
const BuilderStrip = preload("res://scripts/yard/builder_strip.gd")
const MadeShip = preload("res://scripts/ship/made_ship.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const TravelEffect = preload("res://scripts/ship/travel_effect.gd")
const TravelTake = preload("res://scripts/ship/travel_take.gd")
const LABEL_WIDTH := 190.0
## The keynote explained where it's first met (Russell: it needs explaining in the yard, not only on hover).
const KEYNOTE_NOTE := ("The one thing that makes your ship unlike any other, and what it costs. When you try something "
	+ "in a system, it can tip the odds your way, or its cost against you. Each system you put right adds a resonance "
	+ "to it: pick one of three, up to six.")
const PANEL_WIDTH := 760.0
## The panel's width while the ship's crafted: its page is narrower than its words, so the ship and the
## stages have the room (Russell, 26 Dec).
const PAGE_WIDTH := 470.0
## How big the picture looked at is shown while choosing (above the strip, over the ship).
const PREVIEW := 420.0
const FIELDS := ShipSheet.FIELDS
## What a field says while a ship's written into it.
const WRITING := "Writing…"

## The roll the yard opens on (-1: any; the tests set it).
static var opening_seed := -1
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
## Asks for a different random ship.
var another: Button
## "words": the ship's words being written, nothing else on screen but the ship. "crafting": the words folded
## into the ship's page, which fills in as each stage of the builder strip is done (Russell, 26 Dec).
var mode := "words"
## The ship's page while it's crafted.
var page: CraftPage
var craft_button: Button
var words_button: Button
## What the random ship's doing, over the buttons (hidden when there's nothing to say).
var random_note: Label
## Asks before a random ship replaces words the player typed.
var random_check: Node
## Whether a random ship's being written now (one at a time: another ask does nothing).
var writing := false
var strip: BuilderStrip
## An arrow in front of the ship, the way it flies, shown at the Engines stage (Russell, 26 Dec: turning the
## ship was guesswork with nothing to say which end the game takes as its nose).
var nose: Node3D
var _launching := false
var _panel: Control
var _words_column: Control
var _page_scroll: Control
var _page_due := 0.0
## The way of travelling shown on the yard's ship now (the Movement stage's take pointed at or picked), and its effect.
var _way_shown := {}
var _way: TravelEffect
var _stage_seen := ""
var _filled: Array = []  # the fields as they were last filled (fill): any difference is the player's typing


func _ready() -> void:
	Game.hum.use(Game.ShipHum.GENERIC)  # (the generic hum till one's picked in the Hum stage)
	SpaceBackdrop.add(self, Vector3(-0.3, 0.8, 0.5), 0.6, 41.0)
	ship = GenericShip.new()
	add_child(ship)
	lights = ShipLights.new(ship)  # (the ship's only light here: key, fill and rim, turned with the camera)
	add_child(lights)
	nose = _nose_arrow()
	nose.visible = false
	add_child(nose)
	camera = OrbitCamera.new()
	camera.target = ship
	camera.distance = 9.0
	camera.drift = 0.15
	camera.offset_share = Vector2(-0.4, -0.155)  # (the ship to the right of the fields and above the builder strip, at any zoom)
	add_child(camera)
	Game.ship_works.stop()  # (a new ship: nothing shaped yet)
	_build_ui()
	strip.pictures.clear_folder()  # (a new ship: nothing painted yet)
	open_on(opening_seed if opening_seed >= 0 else (randi() if Game.wants_real_makers() else 1))  # (with the stand-in makers, the same ship every time)
	if Game.makers.painter.has_method("get_ready"):
		Game.makers.painter.call("get_ready")  # (started from the title screen already; this catches one that failed or was stopped)


func _exit_tree() -> void:
	if _launching:
		return  # (launching: the journey's own makers start as its first system opens, and mustn't be stopped from here)
	Game.ship_works.stop()
	Game.makers.stop()  # (nothing still being made for a yard that's gone)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and random_check != null:
		get_viewport().set_input_as_handled()
		random_check.queue_free()  # (Esc keeps the player's words)
		random_check = null
	elif event.is_action_pressed("ui_cancel") and not menu.is_open():
		get_viewport().set_input_as_handled()
		menu.open()


## The words done, on to the crafting: the words fold into the ship's page and the builder strip takes over,
## painting from the words (or carrying on where it was, if the words it painted from haven't changed).
func craft() -> void:
	if writing or name_field.text.strip_edges() == "":
		return
	mode = "crafting"
	_lay_out()
	strip.resume()
	_show_page()


## Back to the words, to change any of them. What's been crafted stays as it is till Craft's pressed again.
func to_words() -> void:
	mode = "words"
	_lay_out()


## The screen as the mode has it: the words wide with only the ship beside them, or the ship's page narrow
## with the ship and the builder strip beside it.
func _lay_out() -> void:
	var crafting := mode == "crafting"
	var width := PAGE_WIDTH if crafting else PANEL_WIDTH
	_panel.offset_right = 36 + width
	_words_column.visible = not crafting
	_page_scroll.visible = crafting
	strip.visible = crafting
	another.visible = not crafting
	craft_button.visible = not crafting
	words_button.visible = crafting
	launch.visible = crafting
	var beside := 1600.0 - 36.0 - width - 60.0 - 36.0  # (what's left of the screen's width for the ship)
	preview.position = Vector2(36.0 + width + 60.0 + (beside - PREVIEW) * 0.5, 40.0)
	var wide := minf(beside, PREVIEW * 1.7)  # (the wormhole take shown large: wider than a picture, as a jump fills the screen)
	strip.tunnelling.large.position = Vector2(36.0 + width + 60.0 + (beside - wide) * 0.5, 40.0)
	strip.tunnelling.large.size = Vector2(wide, PREVIEW)
	camera.offset_share = Vector2(-(36.0 + width + 60.0 + beside * 0.5 - 800.0) / 1025.0, -0.155 if crafting else 0.0)  # (the ship in the middle of what's left, above the strip)
	if not crafting:
		show_preview("")


## An arrow pointing the way the ship flies (-Z), just ahead of it, with "Nose" over its tip.
static func _nose_arrow() -> Node3D:
	var arrow := Node3D.new()
	arrow.name = "NoseArrow"
	var brass := StandardMaterial3D.new()
	brass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	brass.albedo_color = Style.ACCENT
	var shaft := MeshInstance3D.new()
	var rod := CylinderMesh.new()
	rod.top_radius = 0.035
	rod.bottom_radius = 0.035
	rod.height = 1.0
	shaft.mesh = rod
	shaft.material_override = brass
	shaft.rotation = Vector3(-PI / 2.0, 0.0, 0.0)
	shaft.position = Vector3(0.0, 0.0, -MadeShip.LENGTH * 0.5 - 0.7)
	arrow.add_child(shaft)
	var tip := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.13
	cone.height = 0.35
	tip.mesh = cone
	tip.material_override = brass
	tip.rotation = Vector3(-PI / 2.0, 0.0, 0.0)
	tip.position = Vector3(0.0, 0.0, -MadeShip.LENGTH * 0.5 - 1.35)
	arrow.add_child(tip)
	var word := Label3D.new()
	word.text = "Nose"
	word.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	word.modulate = Style.ACCENT
	word.pixel_size = 0.008
	word.position = Vector3(0.0, 0.3, -MadeShip.LENGTH * 0.5 - 1.35)
	arrow.add_child(word)
	return arrow


## The way of travelling pointed at or picked in the Movement stage, shown on the yard's own ship (Russell,
## 26 Dec: large, where the ship is), flying and arriving in time with the five tiles.
func _show_way() -> void:
	var way: Dictionary = strip.travelling.shown() if mode == "crafting" and strip.stage == "movement" else {}
	var lost: bool = TravelTake.shows(way) and ship.get_node_or_null("TravelEffect") == null  # (a new model put in the ship's place)
	if way != _way_shown or lost:
		_way_shown = way
		_way = TravelEffect.on(ship, way, MadeShip.LENGTH, true) as TravelEffect
	if is_instance_valid(_way):
		var going: float = strip.travelling.going()
		if going != _way.going:
			_way.end()  # (setting off and arriving, in its own way)
		_way.going = going


## The ship's page filled from what's written and made so far (nothing rebuilt if nothing's changed).
func _show_page() -> void:
	if mode == "crafting":
		page.show_ship(ship_from_fields(), strip.made_so_far())


func _process(delta: float) -> void:
	_show_way()
	var at_engines := mode == "crafting" and strip.stage == "engines"
	nose.visible = at_engines and ship.visible
	if strip.stage != _stage_seen:
		_stage_seen = strip.stage
		if at_engines:  # (seen from behind and a little above, so left, right, up and down are as the sliders say)
			camera.yaw = 0.45
			camera.pitch = -0.4
	_page_due -= delta
	if _page_due <= 0.0:
		_page_due = 0.3
		_show_page()
		if not writing:
			_check_launch()  # (Launch comes on when the last stage is done)


## The yard opens on a random ship, written by the words model from code's roll: the fields greyed out and
## marked as being written till it comes (Russell, 26 Dec). No answer of use: code's own plain ship from the roll.
func open_on(roll_seed: int) -> void:
	fill({})
	write_random(roll_seed)


## The fields greyed out and marked while a ship's written into them (their words kept under the mark), and
## nothing crafted or launched from them meanwhile.
func _hold_fields(held: bool) -> void:
	var all: Array = [name_field, description, keynote, keynote_cost]
	all.append_array(fields.values())
	for field: WordsField in all:
		field.busy_text = WRITING if held else ""
	another.disabled = held
	craft_button.disabled = held
	if held:
		launch.disabled = true
	else:
		_check_launch()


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


## Code rolls a ship's makings, the words model makes one ship of them, and it fills the fields, greyed out
## and marked meanwhile. No ship came: the words before are back, or code's plain ship if there were none.
func write_random(roll_seed: int) -> void:
	if writing:
		return
	writing = true
	_hold_fields(true)
	var rolled := RandomShip.ingredients(roll_seed)
	var asked := RandomShip.question(rolled)
	_note("Writing you a ship from the dice: %s…" % RandomShip.said(rolled))
	RunLog.write("random_ship", {"seed": roll_seed, "rolled": rolled})
	var reply: Dictionary = await Game.makers.ask("random ship", asked["messages"], asked["schema"])
	if not is_inside_tree():
		return
	writing = false
	_hold_fields(false)
	var made := RandomShip.read(reply["data"]) if reply["ok"] else {}
	if made.is_empty():
		var why: String = reply["error"] if not reply["ok"] else "the answer wasn't a ship"
		if name_field.text == "" and description.text == "":  # (the yard's opening: never left blank)
			fill(RandomShip.read(RandomShip.plain(str(asked["messages"][1]["content"]))))
			_note("The storyteller couldn't write a ship just now (%s): this plain one is the dice's own. Change anything, or Another ship tries again." % why)
		else:
			_note("A ship couldn't be written just now (%s): your words are as they were. Another ship tries again." % why)
	else:
		fill(made)
		_note("Written from the dice (%s). It's yours now: change anything." % RandomShip.said(rolled))
	RunLog.write("random_ship_done", {"seed": roll_seed, "ok": not made.is_empty(), "name": made.get("name", ""), "ms": reply["ms"]})


func _note(words: String) -> void:
	random_note.text = words
	random_note.visible = words != ""


## Fills the fields from a ship laid out as RandomShip.read gives it ({} empties them all).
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
	if strip.crewing.made():  # (the crew found in the yard, as typed over; none made, it flies with nobody but the ship)
		ship_now["crew"] = strip.crewing.crew()
	if strip.tunnelling.made():  # (its take on the tunnel picked in the yard; none, every wormhole as it comes)
		ship_now["tunnel_take"] = strip.tunnelling.take()
	if strip.travelling.made():  # (its way of travelling picked in the yard; none picked, it flies as every ship does)
		ship_now["travel_take"] = strip.travelling.take()
	if strip.humming.file() != "":  # (the hum picked in the yard; none, the plain hum)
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
	Game.to_system()


## Launch pressed: off only once every stage of the crafting is done (Russell, 26 Dec: a ship that's whole
## when it flies); till then Launch is off and says what's left (_check_launch).
func ask_launch() -> void:
	if name_field.text.strip_edges() == "" or writing or not strip.left_to_do().is_empty():
		return
	launch_ship()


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
	var left: Array[String] = strip.left_to_do() if strip != null else (["Pictures"] as Array[String])
	launch.disabled = not named or writing or not left.is_empty()
	craft_button.disabled = not named or writing
	if not named:
		Style.tip(launch, "Give your ship a name first.")
	elif left.is_empty():
		Style.tip(launch, "Set off in a new galaxy.")
	else:
		Style.tip(launch, "Still to do before it can fly: %s." % ", ".join(left))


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
	_panel = panel
	var whole := VBoxContainer.new()
	whole.add_theme_constant_override("separation", 10)
	panel.add_child(whole)
	var column := VBoxContainer.new()
	column.name = "WordsColumn"
	column.add_theme_constant_override("separation", 10)
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	whole.add_child(column)
	_words_column = column
	var page_scroll := ScrollContainer.new()
	page_scroll.name = "PageScroll"
	page_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page_scroll.visible = false
	whole.add_child(page_scroll)
	page = CraftPage.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_scroll.add_child(page)
	_page_scroll = page_scroll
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
	whole.add_child(buttons)
	var back := Style.button("Back to title", 18)
	back.pressed.connect(func() -> void: Game.to_title())
	buttons.add_child(back)
	another = Style.button("Another ship", 18)
	another.name = "AnotherShip"
	Style.tip(another, "A different ship, written for you from a new roll of the dice: yours to change before you craft it.")
	another.pressed.connect(func() -> void: random_ship())
	buttons.add_child(another)
	words_button = Style.button("‹ Its words", 18)
	words_button.name = "ToWords"
	Style.tip(words_button, "Back to your ship's words, to change any of them: only what was made from the words you change is made again.")
	words_button.pressed.connect(to_words)
	buttons.add_child(words_button)
	var push := Control.new()
	push.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(push)
	launch = Style.button("Launch", 24, 220)
	launch.name = "Launch"
	launch.pressed.connect(ask_launch)
	buttons.add_child(launch)
	craft_button = Style.button("Craft my ship ›", 24, 260)
	craft_button.name = "CraftShip"
	Style.tip(craft_button, "Make your ship from these words, a stage at a time: five pictures of it first, then its shape, look, engines, hum, how it moves, its wormholes and its crew.")
	craft_button.pressed.connect(craft)
	buttons.add_child(craft_button)

	strip = BuilderStrip.new()
	strip.anchor_left = 1.0
	strip.anchor_right = 1.0
	strip.anchor_top = 1.0
	strip.anchor_bottom = 1.0
	strip.offset_left = -(1600.0 - 36.0 - PAGE_WIDTH - 60.0)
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
			"sheet": {"personality": (fields["personality"] as WordsField).text.strip_edges(), "travel": (fields["travel"] as WordsField).text.strip_edges()}}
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
	layer.add_child(strip.tunnelling.large)  # (the wormhole take pointed at or picked, large, over the ship)

	menu = GameMenu.new()
	menu.build("yard")
	menu.back_to_games.connect(func() -> void: Game.to_title())
	layer.add_child(menu)
	_lay_out()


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
