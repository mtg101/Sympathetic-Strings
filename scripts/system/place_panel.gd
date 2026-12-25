extends Control
## The page of the place the ship's at (P, or the Here button), like the Ship panel: its name, what it is (its
## kind, as code rolled it), how it looks in the system's words, and a planet's painted map. Over the system
## like the maps, the status panel and buttons hidden under it; Back, P or Esc closes it.

signal closed  ## Back pressed

const Style = preload("res://scripts/ui/style.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")

const WIDTH := 640.0
## The painted map's size on the page (the globe unwrapped: twice as wide as it's high).
const MAP := Vector2(640, 320)

var back: Button
var title: Label
var kind: Label
var words: Label
## A planet's painted map (hidden when it has none).
var map: TextureRect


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
	map = TextureRect.new()
	map.name = "PlaceMap"
	map.custom_minimum_size = MAP
	map.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	Style.tip(map, "Its whole surface, painted as a map: the globe unwrapped.", "Its map")
	column.add_child(map)
	words = Style.label("", 18, Style.WORDS)
	words.name = "PlaceWords"
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.custom_minimum_size = Vector2(WIDTH, 0)
	column.add_child(words)


## Fills the page from a place in the system (an id from galaxy.gd's places).
func show_place(sys: Dictionary, id: String) -> void:
	var p := Galaxy.place(sys, id)
	if p.is_empty():
		p = Galaxy.place(sys, "star")
	title.text = str(p["name"])
	kind.text = what(sys, p)
	var said := SystemWords.look(sys, str(p["id"]))
	if p["kind"] == "star" and SystemWords.look(sys, "sky") != "":
		said += "\n\nAll round: " + SystemWords.look(sys, "sky")
	words.text = said if said != "" else "Its words are still being written."
	var file := str(sys.get("maps", {}).get(str(p["id"]), ""))
	var image := Image.load_from_file(file) if file != "" and FileAccess.file_exists(file) else null
	map.texture = ImageTexture.create_from_image(image) if image != null and not image.is_empty() else null
	map.visible = map.texture != null


## What a place is, in a line, from code's facts ("A small desert world, with simple life").
static func what(sys: Dictionary, p: Dictionary) -> String:
	match str(p["kind"]):
		"star":
			var line := "A class %s star" % sys["star"]["class"]
			if not sys.get("companion", {}).is_empty():
				line += ", with a class %s companion" % sys["companion"]["class"]
			return line + ". " + str(Galaxy.CLASS_NOTES.get(str(sys["star"]["class"]), "")).get_slice(": ", 1)
		"wormhole":
			return "A wormhole, shut till this system's music is whole."
		"extra":
			var extra: Dictionary = sys["extras"].filter(func(e: Dictionary) -> bool: return e["id"] == p["id"])[0]
			return "A %s, near %s." % [extra["type"], Galaxy.place(sys, str(extra["near"])).get("name", "a planet")]
	var body: Dictionary = sys["planets"].filter(func(b: Dictionary) -> bool: return b["id"] == p["id"])[0]
	var how_big := ""
	if not SystemWords.giant(body):
		how_big = "small " if float(body["radius"]) < 1.8 else ("large " if float(body["radius"]) > 2.4 else "")
	var life: String = {"none": "with no life", "simple": "with simple life", "complex": "with complex life"}.get(str(body.get("life", "none")), "")
	var thing := "%s%s" % [how_big, body.get("type", "planet")]
	return "%s %s, %s." % ["An" if "aeiou".contains(thing.left(1)) else "A", thing, life]
