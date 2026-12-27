extends VBoxContainer
# gdlint: disable=max-line-length
## The ship's page in the yard while it's crafted (Russell, 26 Dec 2026: the words first, then the stages, the
## ship's details filling in as each is done): its name and the player's own words as written (rule 4), then a
## line for each stage of the builder strip, in the strip's order, saying what's been made of it so far, or
## that it's still to do. Filled from the ship as the fields and the strip have it (yard.gd's ship_from_fields)
## and what the strip says of each stage (builder_strip.gd's made_so_far); the yard shows it again whenever
## either changes. Till a stage that's made from a line of the sheet has its choice, its row shows that line as
## the captain wrote it, marked as their words (Russell, 26 Dec: what a hum or a take is being made from was
## out of sight while it was made). Code only reports here: nothing's decided on this page.

const Style = preload("res://scripts/ui/style.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const Face = preload("res://scripts/crew/face.gd")
const Portrait = preload("res://scripts/crew/portrait.gd")

## The picked picture's side, and a crew member's face's.
const PICTURE := 120.0
const FACE := 44.0
## What a stage says before anything's made of it.
const TO_DO := "Still to do"
## The line of the sheet each stage is made from (ship_sheet.gd's FIELDS' keys); the others are made from the description, shown above.
const MADE_FROM := {"Hum": "hum", "Movement": "travel", "Wormhole": "wormhole_effect", "Crew": "crew"}

## What's shown now, as one string: nothing's rebuilt while it's the same.
var shown := ""


func _init() -> void:
	name = "CraftPage"
	add_theme_constant_override("separation", 8)


## Fills the page. ship: as the yard's fields and strip have it. stages: a row for each stage of the strip, in
## order: {name, made: what's been made of it ("" nothing yet), done: bool, at: whether it's the stage open now}.
func show_ship(ship: Dictionary, stages: Array) -> void:
	var now := str([ship, stages])
	if now == shown:
		return
	shown = now
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	add_child(top)
	var path := str(ship.get("picture", {}).get("path", ""))
	var image := Image.load_from_file(path) if path != "" and FileAccess.file_exists(path) else null
	if image != null and not image.is_empty():
		var picture := TextureRect.new()
		picture.name = "PagePicture"
		picture.custom_minimum_size = Vector2(PICTURE, PICTURE)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.texture = ImageTexture.create_from_image(image)
		top.add_child(picture)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(words)
	var called := Style.label(str(ship.get("name", "")).strip_edges() if str(ship.get("name", "")).strip_edges() != "" else "An unnamed ship", 28, Style.ACCENT)
	called.name = "PageName"
	called.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(called)
	var wrote := str(ship.get("description", "")).strip_edges()
	var described := Style.label("\"%s\"" % wrote if wrote != "" else "No description written.", 14, Style.MUTED)
	described.name = "PageWords"
	described.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	described.max_lines_visible = 6
	words.add_child(described)
	var note := ShipSheet.keynote(ship)
	if not note.is_empty():
		var keynote := Style.label("Keynote: " + ShipSheet.double_edged(str(note.get("what", "")), str(note.get("cost", ""))), 14)
		keynote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		Style.tip(keynote, ShipSheet.KEYNOTE_HELP, "Keynote")
		add_child(keynote)
	add_child(HSeparator.new())
	for stage: Dictionary in stages:
		var row := HBoxContainer.new()
		row.name = "Page_%s" % stage["name"]
		row.add_theme_constant_override("separation", 10)
		add_child(row)
		var done: bool = stage["done"]
		var title := Style.label(("✓ " if done else "· ") + str(stage["name"]), 16, Style.ACCENT if stage.get("at", false) else (Style.WORDS if done else Style.MUTED))
		title.custom_minimum_size = Vector2(120, 0)
		title.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(title)
		var made := str(stage["made"])
		var said := Style.label(made if made != "" else TO_DO, 14, Style.WORDS if made != "" else Color(Style.MUTED, 0.6))
		said.name = "Made"
		said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var told := VBoxContainer.new()
		told.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		told.add_theme_constant_override("separation", 0)
		row.add_child(told)
		told.add_child(said)
		var wrote_for := str(ship.get("sheet", {}).get(MADE_FROM.get(str(stage["name"]), ""), "")).strip_edges()
		if not done and wrote_for != "":
			var from := Style.label("From your words: \"%s\"" % wrote_for, 13, Style.MUTED)
			from.name = "From"
			from.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			Style.tip(from, "What you wrote on the words page. This stage's choices are made from it; go back to Its words to change it.", "Your words")
			told.add_child(from)
		if str(stage["name"]) == "Crew":
			for person: Dictionary in ship.get("crew", []):
				var face := Face.new(FACE)
				face.show_face(Portrait.path(person), Portrait.initial(person), str(person.get("portrait_of", "")))
				Style.tip(face, "\n".join([str(person.get("about", "")), str(person.get("looks", ""))].filter(func(line: String) -> bool: return line != "")), "%s, %s" % [person.get("name", ""), person.get("dept", "")])
				face.mouse_filter = Control.MOUSE_FILTER_STOP
				row.add_child(face)
