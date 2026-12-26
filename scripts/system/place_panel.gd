extends Control
## The page of the place the ship's at (P, or the Here button), like the Ship panel: its name, what it is (its
## kind, as code rolled it), how it looks in the system's words, and its picture: a rocky world's painted map,
## anything else's painted picture (system_writer.gd), the words alone till it comes. Over the system
## like the maps, the status panel and buttons hidden under it; Back, P or Esc closes it.

signal closed  ## Back pressed
## The captain's name for the place shown (an uncharted system's star, planet or extra): its id, the name as typed.
signal named(id: String, written: String)

const Style = preload("res://scripts/ui/style.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")

const WIDTH := 640.0
## The painted map's size on the page (the globe unwrapped: twice as wide as it's high).
const MAP := Vector2(640, 320)
## Room for a picture (square, centred).
const PICTURE := Vector2(640, 400)
const SCAN_HELP := ("Every place gets a picture, painted from its words; a rocky or icy world gets its whole surface as a map. "
	+ "The badge at the top says what's being made now.")

var back: Button
var title: Label
var kind: Label
var words: Label
## Its painted map or picture (hidden when it has none yet).
var map: TextureRect
## Shown where the map or picture will go, till it's painted ("Scan in progress").
var scanning: PanelContainer
## The captain's own name for a place in an uncharted system (Russell, 26 Dec 2026): a box and a button, shown
## only where a place can be named.
var naming: HBoxContainer
var name_box: LineEdit
var _id := ""


func _ready() -> void:
	name = "PlacePanel"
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
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	column.custom_minimum_size = Vector2(WIDTH, 0)
	panel.add_child(column)
	var top := HBoxContainer.new()
	column.add_child(top)
	title = Style.label("", 30, Style.ACCENT)
	title.name = "PlaceName"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	back = Style.button("Back  (Esc)", 18, 170)
	back.name = "Back"
	back.pressed.connect(closed.emit)
	top.add_child(back)
	kind = Style.label("", 17, Style.MUTED)
	kind.name = "PlaceKind"
	kind.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(kind)
	naming = HBoxContainer.new()
	naming.name = "Naming"
	naming.add_theme_constant_override("separation", 10)
	column.add_child(naming)
	name_box = LineEdit.new()
	name_box.name = "NameBox"
	name_box.max_length = Galaxy.OWN_NAME_LIMIT
	name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_box.add_theme_font_size_override("font_size", 18)
	Style.field_look(name_box)
	name_box.text_submitted.connect(func(written: String) -> void: named.emit(_id, written))
	naming.add_child(name_box)
	var name_it := Style.button("Name it", 17, 130)
	name_it.name = "NameIt"
	Style.tip(name_it, "No chart has this place: the name you give it is its name from now on, on the maps, in the log and on the ship's channel.", "Uncharted")
	name_it.pressed.connect(func() -> void: named.emit(_id, name_box.text))
	naming.add_child(name_it)
	map = TextureRect.new()
	map.name = "PlaceMap"
	map.custom_minimum_size = MAP
	map.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	Style.tip(map, "Its whole surface, painted as a map: the globe unwrapped.", "Its map")
	column.add_child(map)
	scanning = Style.panel(12)
	scanning.name = "Scanning"
	scanning.self_modulate = Color(1, 1, 1, 0.45)
	var note := Style.label("Scan in progress\nIts picture or map is still being made.", 18, Style.MUTED)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scanning.add_child(note)
	Style.tip(scanning, SCAN_HELP, "Scan in progress")
	column.add_child(scanning)
	words = Style.label("", 18, Style.WORDS)
	words.name = "PlaceWords"
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.custom_minimum_size = Vector2(WIDTH, 0)
	column.add_child(words)


## Fills the page from a place in the system (an id from galaxy.gd's places).
func show_place(sys: Dictionary, id: String, galaxy := {}) -> void:
	var p := Galaxy.place(sys, id)
	if p.is_empty():
		p = Galaxy.place(sys, "star")
	title.text = str(p["name"])
	kind.text = what(sys, p, Galaxy.leads_to(galaxy, sys, str(p["id"])))
	naming.visible = Galaxy.nameable(sys, str(p["id"]))
	if naming.visible:
		var yours := Galaxy.named(sys, str(p["id"]))
		kind.text += " You named it." if yours else " Uncharted: yours to name."
		if _id != str(p["id"]) or not name_box.has_focus():
			name_box.text = str(p["name"]) if yours else ""
		name_box.placeholder_text = "A name for %s" % ("this star, and its system" if p["kind"] == "star" else "this place")
	_id = str(p["id"])
	var said := SystemWords.look(sys, str(p["id"]))
	if p["kind"] == "star" and SystemWords.look(sys, "sky") != "":
		said += "\n\nAll round: " + SystemWords.look(sys, "sky")
	words.text = said if said != "" or p["kind"] == "wormhole" else "Its words are still being written."  # (a wormhole has none: code's line says it all)
	var file := str(sys.get("maps", {}).get(str(p["id"]), ""))
	var is_map := file != ""
	if not is_map:
		file = str(sys.get("pictures", {}).get(str(p["id"]), ""))
	var image := Image.load_from_file(file) if file != "" and FileAccess.file_exists(file) else null
	map.texture = ImageTexture.create_from_image(image) if image != null and not image.is_empty() else null
	map.visible = map.texture != null
	var rocky: bool = p["kind"] == "planet" and not sys["planets"].any(func(b: Dictionary) -> bool: return b["id"] == p["id"] and SystemWords.giant(b))
	scanning.visible = not map.visible  # (every place gets one: the room it'll take kept, and said)
	scanning.custom_minimum_size = MAP if rocky else PICTURE
	map.custom_minimum_size = MAP if is_map else PICTURE
	Style.tip(map, "Its whole surface, painted as a map: the globe unwrapped." if is_map else "Painted from its words.", "Its map" if is_map else "Its picture")


## What a place is, in a line, from code's facts ("A small desert world, with simple life").
static func what(sys: Dictionary, p: Dictionary, leads_to := "") -> String:
	match str(p["kind"]):
		"star":
			var line := "A class %s star" % sys["star"]["class"]
			if not sys.get("companion", {}).is_empty():
				line += ", with a class %s companion" % sys["companion"]["class"]
			return line + ". " + str(Galaxy.CLASS_NOTES.get(str(sys["star"]["class"]), "")).get_slice(": ", 1)
		"wormhole":
			var goes := "to %s" % leads_to if leads_to != "" else "to somewhere not yet seen"
			var how := ", rung open when this system's music came back whole" if str(sys.get("found", "")) == str(p["id"]) else ""
			return "A wormhole %s%s: Jump (J) to go through it." % [goes, how]
		"extra":
			var extra: Dictionary = sys["extras"].filter(func(e: Dictionary) -> bool: return e["id"] == p["id"])[0]
			var sort := str(extra["type"])
			return "%s %s, near %s." % ["An" if "aeiou".contains(sort[0]) else "A", sort, Galaxy.place(sys, str(extra["near"])).get("name", "a planet")]
	var body: Dictionary = sys["planets"].filter(func(b: Dictionary) -> bool: return b["id"] == p["id"])[0]
	var how_big := ""
	if not SystemWords.giant(body):
		how_big = "small " if float(body["radius"]) < 1.8 else ("large " if float(body["radius"]) > 2.4 else "")
	var life: String = {"none": "with no life", "simple": "with simple life", "complex": "with complex life"}.get(str(body.get("life", "none")), "")
	var thing := "%s%s" % [how_big, body.get("type", "planet")]
	return "%s %s, %s." % ["An" if "aeiou".contains(thing.left(1)) else "A", thing, life]
