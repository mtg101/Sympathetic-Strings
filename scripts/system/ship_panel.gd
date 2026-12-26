extends Control
## The ship's own page, in space (S, X on a pad, or the Ship button): the picture picked in the yard, cut out
## (Russell, 24 Dec: the picture's always better than a model a five-year-old card can make), its name, the
## player's own words (kept as written), its sheet, its keynote and the resonances it's earned (concept: Resonances), none until
## situations come. Over the system like the maps, the status panel and buttons hidden under it;
## Back, S or Esc closes it.

signal closed  ## Back pressed

const Crew = preload("res://scripts/crew/crew.gd")
const Portrait = preload("res://scripts/crew/portrait.gd")
const Face = preload("res://scripts/crew/face.gd")
const Style = preload("res://scripts/ui/style.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const TunnelTake = preload("res://scripts/ship/tunnel_take.gd")
const TravelTake = preload("res://scripts/ship/travel_take.gd")

const WIDTH := 860.0
## The picture's side (the page grows by it when there's a picture).
const PICTURE := 300.0
## A crew member's portrait's side, under Aboard.
const FACE := 56.0

var back: Button
## The yard's picture of the ship (hidden when it has none).
var picture: TextureRect
var _column: VBoxContainer


func _ready() -> void:
	name = "ShipPanel"
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.015, 0.04, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var middle := CenterContainer.new()
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(middle)
	var panel := Style.panel(26)
	middle.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	panel.add_child(row)
	picture = TextureRect.new()
	picture.name = "ShipPicture"
	picture.custom_minimum_size = Vector2(PICTURE, PICTURE)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	picture.visible = false
	Style.tip(picture, "Your ship as it was crafted in the yard.", "Your ship")
	row.add_child(picture)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 8)
	_column.custom_minimum_size = Vector2(WIDTH, 0)
	row.add_child(_column)
	back = Style.button("Back  (Esc)", 18, 170)
	back.name = "Back"
	back.pressed.connect(closed.emit)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(back) and back.get_parent() == null:
		back.free()  # (made before the page is first filled: never placed if it never opened)


## Fills the page from the ship.
func show_ship(ship: Dictionary) -> void:
	if back.get_parent() != null:
		back.get_parent().remove_child(back)
	for child in _column.get_children():
		child.queue_free()
	var path := picture_path(ship)
	var image := Image.load_from_file(path) if path != "" and FileAccess.file_exists(path) else null
	picture.texture = ImageTexture.create_from_image(image) if image != null and not image.is_empty() else null
	picture.visible = picture.texture != null
	var top := HBoxContainer.new()
	var called := Style.label(str(ship.get("name", "")).strip_edges() if str(ship.get("name", "")).strip_edges() != "" else "An unnamed ship", 30, Style.ACCENT)
	called.name = "ShipName"
	called.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(called)
	top.add_child(back)
	_column.add_child(top)
	var words := str(ship.get("description", "")).strip_edges()
	if words != "":
		_column.add_child(Style.label("\"%s\"" % words, 16, Style.MUTED))

	var sheet: Dictionary = ship.get("sheet", {})
	_heading(ShipSheet.HEADING)
	for field in ShipSheet.FIELDS:
		var said := str(sheet.get(field[0], "")).strip_edges()
		_pair(field[1], said if said != "" else "-")
		if field[0] == "wormhole_effect" and TunnelTake.told(ship) != "":
			var take := TunnelTake.told(ship)  # (what the game made of those words, theirs kept above)
			var reading := str(ship.get("tunnel_take", {}).get("reading", ""))
			_pair("In the tunnel", (reading + " (" + take + ")") if reading != "" else take.left(1).to_upper() + take.substr(1))
		if field[0] == "travel" and TravelTake.told(ship) != "":
			var way := TravelTake.told(ship)  # (what the game made of those words, theirs kept above)
			var line := str(TravelTake.of(ship).get("reading", ""))
			_pair("Between places", (line + " (" + way + ")") if line != "" else way.left(1).to_upper() + way.substr(1))
	var old := ShipSheet.OLD_FIELDS.filter(func(field: Array) -> bool: return str(sheet.get(field[0], "")).strip_edges() != "")
	if not old.is_empty():
		_heading("From your earlier sheet")  # (kept as written: the game no longer takes anything from it)
		for field: Array in old:
			_pair(field[1], str(sheet[field[0]]).strip_edges())

	Style.tip(_heading("Keynote"), ShipSheet.KEYNOTE_HELP, "Keynote")
	var note := ShipSheet.keynote(ship)
	var told := ShipSheet.double_edged(str(note.get("what", "")), str(note.get("cost", ""))) if not note.is_empty() else "None written in the yard."
	var keynote := Style.label(told, 17)
	keynote.name = "KeynoteLine"
	Style.tip(keynote, ShipSheet.KEYNOTE_HELP, "Keynote")
	_column.add_child(keynote)
	for feature in ShipSheet.earlier_features(ship):
		_column.add_child(Style.label("Also: " + ShipSheet.double_edged(str(feature.get("feature", "")), str(feature.get("drawback", ""))), 16, Style.MUTED))

	var earned := ShipSheet.resonances(ship)
	Style.tip(_heading("Resonances  (%d of %d)" % [earned.size(), ShipSheet.MAX_RESONANCES]), ShipSheet.RESONANCE_HELP, "Resonances")
	if earned.is_empty():
		var none := Style.label("None yet. Each system you put right leaves something resonating in your ship: you'll pick one of three.", 15, Style.MUTED)
		none.name = "NoResonances"
		_column.add_child(none)
	for each in earned:
		var line := ShipSheet.resonance_words(each)
		var from := str(each.get("from", "")).strip_edges()
		_column.add_child(Style.label(line + ("   (from %s)" % from if from != "" else ""), 16))

	if ship.has("crew"):  # (none till they're made: in the yard's Crew step, or as the journey starts)
		var crew: Array = ship["crew"]
		Style.tip(_heading("Aboard"), "Who's on the ship's channel with you, beside the ship itself: its three heads of department.", "Aboard")
		if crew.is_empty():
			_column.add_child(Style.label("Nobody but the ship itself, as you wrote.", 15, Style.MUTED))
		for each: Dictionary in crew:
			var about := str(each.get("about", "")).strip_edges()
			var who := "%s, head of %s" % [each["name"], each["dept"]] if str(each["name"]) != Crew.plain_name(each) else str(each["name"])
			var member := Style.label(who + (": " + about if about != "" else ""), 16)
			member.name = "Crew_" + str(each["id"])
			member.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			member.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			Style.tip(member, Crew.details(each), str(each["name"]))
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 12)
			var face := Face.new(FACE)  # (their portrait, a stand-in till it's painted)
			face.name = "Face_" + str(each["id"])
			face.show_face(Portrait.path(each), Portrait.initial(each), str(each.get("portrait_of", "")))
			row.add_child(face)
			row.add_child(member)
			_column.add_child(row)


## The ship's picture from the yard: the one its model was made from, else the one picked ("" none:
## the default ship, or launched before a picture was painted).
static func picture_path(ship: Dictionary) -> String:
	var made: Dictionary = ship.get("model", {})
	if str(made.get("picture", "")) != "":
		return str(made["picture"])
	var picked: Dictionary = ship.get("picture", {})
	return str(picked.get("path", ""))


func _heading(words: String) -> Label:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 6)
	_column.add_child(gap)
	var said := Style.label(words, 22, Style.ACCENT)
	_column.add_child(said)
	return said


func _pair(what: String, said: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var key := Style.label(what, 16, Style.MUTED)
	key.custom_minimum_size = Vector2(210, 0)
	row.add_child(key)
	var value := Style.label(said, 16)
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(value)
	_column.add_child(row)
