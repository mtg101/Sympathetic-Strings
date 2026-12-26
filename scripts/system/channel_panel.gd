extends PanelContainer
## The ship's channel on screen (concept: "The ship's channel"; chatterer.gd keeps it going): a narrow window of
## a fixed height (whoever owns it sets its size: between the status box and the view buttons in a system), each
## message under its speaker's name, the ship's own in its colour; a new one fades in at the foot and the older
## ones go off the top, cut where the window ends: no scroll bar, you see what you see (Russell, 25 Dec 2026).
## Beside each message its speaker's face (face.gd): a crew member's portrait, the ship's own picture for its
## AI, a stand-in till one's painted (Russell, 26 Dec 2026). Hover a message for who's speaking, in full.
## Always there, saying so while nothing's been said. One in the system view, one in the wormhole tunnel: both
## show the same journey's channel (Game.current["channel"]).

const Style = preload("res://scripts/ui/style.gd")
const Crew = preload("res://scripts/crew/crew.gd")
const Portrait = preload("res://scripts/crew/portrait.gd")
const Face = preload("res://scripts/crew/face.gd")
const ShipPanel = preload("res://scripts/system/ship_panel.gd")

const FACE := 36.0
const SHOWN := 12  # the most rows held (more than any window's height shows)
const WIDTH := 380.0
const FADE := 0.6

var rows: VBoxContainer
var window: Control  # what's seen of the rows: they're cut at its top
var quiet: Label  # shown while nothing's been said


func _init() -> void:
	name = "Channel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.x = WIDTH
	add_theme_stylebox_override("panel", Style.panel_box(10.0))
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 8)
	add_child(column)
	var heading := Style.label("Ship's channel", 13, Style.ACCENT)
	heading.autowrap_mode = TextServer.AUTOWRAP_OFF
	column.add_child(heading)
	quiet = Style.label("Quiet for now.", 14, Style.MUTED)
	quiet.name = "Quiet"
	column.add_child(quiet)
	window = Control.new()
	window.name = "Window"
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window.clip_contents = true
	window.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(window)
	rows = VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_theme_constant_override("separation", 8)
	window.add_child(rows)
	rows.minimum_size_changed.connect(_settle)
	window.resized.connect(_settle)


func _ready() -> void:
	Game.chatter.said.connect(_on_said)
	Game.chatter.portrait.connect(_on_portrait)  # (a method, not a lambda: the chatterer outlives this panel)
	refill()


## Shown afresh from the journey's channel: its last messages.
func refill() -> void:
	for old in rows.get_children():
		rows.remove_child(old)
		old.queue_free()
	for message: Dictionary in Game.current.get("channel", []).slice(-SHOWN):
		_add(message, false)
	quiet.visible = rows.get_child_count() == 0
	_settle()


## A portrait's come: shown on every row of theirs.
func _on_portrait(_who: String) -> void:
	refill()


func _on_said(message: Dictionary) -> void:
	_add(message, true)
	while rows.get_child_count() > SHOWN:
		var oldest := rows.get_child(0)
		rows.remove_child(oldest)
		oldest.queue_free()
	quiet.visible = false


## The rows from the window's top while they fit; past that the newest at its foot, the oldest off its top.
func _settle() -> void:
	rows.size = Vector2(window.size.x, 0.0)  # (as wide as the window, as tall as its messages)
	rows.position = Vector2(0.0, minf(0.0, window.size.y - rows.size.y))


func _add(message: Dictionary, fresh: bool) -> void:
	var who := str(message.get("who", ""))
	var across := HBoxContainer.new()
	across.mouse_filter = Control.MOUSE_FILTER_IGNORE
	across.add_theme_constant_override("separation", 8)
	var face := Face.new(FACE)
	_face(face, who)
	across.add_child(face)
	var row := VBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 0)
	across.add_child(row)
	var called := Style.label(Crew.called(Game.current, who), 12, Style.COOL if who == Crew.SHIP else Style.MUTED)
	called.name = "Who"
	called.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(called)
	var says := Style.label(str(message.get("says", "")), 15, Style.WORDS)
	says.name = "Says"
	says.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	says.custom_minimum_size.x = WIDTH - 24.0 - FACE - 8.0
	row.add_child(says)
	var about := Crew.hover(Game.current, who)
	if not about.is_empty():  # (who they are, in full, on hover: Russell, 25 Dec)
		Style.tip(called, str(about["text"]), str(about["heading"]))
		Style.tip(says, str(about["text"]), str(about["heading"]))
	rows.add_child(across)
	if fresh:
		across.modulate.a = 0.0
		create_tween().tween_property(across, "modulate:a", 1.0, FADE)


## Whose face: the ship's own picture for its AI, a crew member's portrait; the stand-in till there's one.
func _face(face: Face, who: String) -> void:
	var ship: Dictionary = Game.current.get("ship", {})
	if who == Crew.SHIP:
		face.show_face(ShipPanel.picture_path(ship), Crew.called(Game.current, who).trim_prefix("The ").left(1).to_upper())
		return
	for each: Dictionary in ship.get("crew", []):
		if str(each["id"]) == who:
			face.show_face(Portrait.path(each), Portrait.initial(each), str(each.get("portrait_of", "")))
			return
	face.show_face("", "")
