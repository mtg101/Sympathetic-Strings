extends Control
## The ship's own page, in space (S, X on a pad, or the Ship button): its name, the player's own words (kept as
## written), its sheet, its keynote and the resonances it's earned (concept: Resonances), none until
## situations come. Over the system like the maps, the status panel and buttons hidden under it;
## Back, S or Esc closes it.

signal closed  ## Back pressed

const Style = preload("res://scripts/ui/style.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")

const WIDTH := 860.0

var back: Button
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
	panel.custom_minimum_size = Vector2(WIDTH, 0)
	middle.add_child(panel)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 8)
	panel.add_child(_column)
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
		var line := ShipSheet.double_edged(str(each.get("what", "")), str(each.get("cost", "")))
		var from := str(each.get("from", "")).strip_edges()
		_column.add_child(Style.label(line + ("   (from %s)" % from if from != "" else ""), 16))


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
