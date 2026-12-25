extends Control
## The captain's log, read in the game (concept: "The captain's log"; captains_log.gd): one entry a jump, the
## newest first, each with a picture of the system it's about, the ship's words on the stay (code's plain
## facts till they're written) and a button to hear that system's theme as it was left. Over the system like
## the maps. The newest SHOWN entries are listed (golden rule 1).

signal closed
signal theme_asked(system_id: String)  ## an entry's Hear its music pressed

const Style = preload("res://scripts/ui/style.gd")
const CaptainsLog = preload("res://scripts/galaxy/captains_log.gd")
const SystemTheme = preload("res://scripts/galaxy/theme.gd")

const WIDTH := 900.0
const HEIGHT := 560.0
const PICTURE := Vector2(150, 150)
const SHOWN := 40

## Each entry shown, newest first: its words' label and (its system's theme made) its music button, by jump.
var words: Array[Label] = []
var music := {}
var back: Button
var _list: VBoxContainer
var _empty: Label


func _ready() -> void:
	name = "LogPanel"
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
	var title := Style.label("The captain's log", 30, Style.ACCENT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	back = Style.button("Back  (Esc)", 18, 170)
	back.name = "Back"
	back.pressed.connect(closed.emit)
	top.add_child(back)
	_empty = Style.label("Nothing yet: your ship writes an entry each time you jump, about the system you've left.", 17, Style.MUTED)
	_empty.name = "NoEntries"
	_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty.custom_minimum_size = Vector2(WIDTH, 0)
	column.add_child(_empty)
	var scroll := ScrollContainer.new()
	scroll.name = "Entries"
	scroll.custom_minimum_size = Vector2(WIDTH, HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 18)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)


## Fills the page with the journey's entries, newest first.
func show_log(game: Dictionary) -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	words.clear()
	music.clear()
	var all := CaptainsLog.entries(game)
	_empty.visible = all.is_empty()
	for i in range(all.size() - 1, maxi(all.size() - SHOWN, 0) - 1, -1):
		var entry: Dictionary = all[i]
		_add(entry, game.get("galaxy", {}).get("systems", {}).get(str(entry.get("system", "")), {}))


## One entry's words, written since the page was opened: shown in place.
func reword(game: Dictionary) -> void:
	if visible:
		show_log(game)


func _add(entry: Dictionary, sys: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_list.add_child(row)
	var picture := TextureRect.new()
	picture.custom_minimum_size = PICTURE
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture = _picture(sys)
	row.add_child(picture)
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 6)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(side)
	side.add_child(Style.label(CaptainsLog.heading(entry, sys), 20, Style.ACCENT))
	var worded := str(entry.get("words", "")) != ""
	var said := Style.label(CaptainsLog.text(entry), 17, Style.WORDS if worded else Style.MUTED)
	said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	said.custom_minimum_size = Vector2(WIDTH - PICTURE.x - 40, 0)
	if not worded:
		Style.tip(said, "The plain facts of the stay. Your ship words its entry while you fly on.", "Not yet in the ship's words")
	side.add_child(said)
	words.append(said)
	if SystemTheme.made(sys):
		var hear := Style.button("Hear its music", 15, 170)
		hear.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		Style.tip(hear, "Its theme as you left it: the parts you brought back, a sour one out of tune.", "Hear its music")
		hear.pressed.connect(theme_asked.emit.bind(str(entry.get("system", ""))))
		side.add_child(hear)
		music[int(entry.get("jump", 0))] = hear


## A picture of the system an entry's about: the first of its places' pictures that's been painted (none: empty).
static func _picture(sys: Dictionary) -> Texture2D:
	var kept: Dictionary = sys.get("pictures", {})
	for id: String in kept:
		var file := str(kept[id])
		if FileAccess.file_exists(file):
			var image := Image.load_from_file(file)
			if image != null and not image.is_empty():
				return ImageTexture.create_from_image(image)
	return null
