extends PanelContainer
## The game's one field for the player's own words (Russell, 24 Dec 2026: what players type will run
## past one line). At rest it looks like a one-line box (or rest_lines lines), showing the start of
## what's written and "…" if there's more; clicked (or tabbed to) it opens over the screen to edit the
## whole, growing as it's typed, without moving anything under it, with a count against its limit.
## Enter, Esc or clicking elsewhere closes it. Words only, one paragraph: a line break becomes a
## space. The limits keep what the AI is later fed small and bounded (golden rule 1).

signal text_changed(now: String)

const Style = preload("res://scripts/ui/style.gd")

const LINE := 24.0  # a line of the field's words, in pixels
const PAD := 12.0
const NEAR_LIMIT := 0.9  # the count turns to a warning past this much of the limit

## The words.
var text := "":
	set(value):
		text = tidy(value, max_length)
		_refresh()
## The most letters it takes.
var max_length := 120:
	set(value):
		max_length = maxi(value, 1)
		text = text
## Lines shown at rest (the rest of the words are seen when it's opened).
var rest_lines := 1:
	set(value):
		rest_lines = maxi(value, 1)
		custom_minimum_size.y = rest_lines * LINE + PAD
		_refresh()
var placeholder_text := "":
	set(value):
		placeholder_text = value
		_refresh()
## Said in its place, greyed out, while its words are being written for the player ("" not: theirs to type).
## It can't be opened meanwhile; its words are kept under it.
var busy_text := "":
	set(value):
		busy_text = value
		if busy_text != "" and editor != null and is_open():
			close()
		focus_mode = Control.FOCUS_NONE if busy_text != "" else Control.FOCUS_ALL
		_refresh()
var editor: TextEdit  # the open field (in the screen's top layer while it's open)
var _shown: Label
var _counter: Label


func _init() -> void:
	add_theme_stylebox_override("panel", Style.field_box(false))
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_IBEAM
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(0, LINE + PAD)
	_shown = Label.new()
	_shown.name = "Shown"
	_shown.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shown.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_shown.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_shown.size_flags_vertical = Control.SIZE_FILL  # (the box's whole height, so a tall one's words start at its top: Russell, 24 Dec)
	_shown.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shown.add_theme_font_size_override("font_size", 16)
	add_child(_shown)
	editor = TextEdit.new()
	editor.name = "Editor"
	editor.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	editor.scroll_fit_content_height = true
	Style.field_look(editor)
	editor.add_theme_stylebox_override("normal", Style.field_box(true, 26.0))
	editor.add_theme_stylebox_override("focus", Style.field_box(true, 26.0))
	editor.text_changed.connect(_edited)
	editor.focus_exited.connect(close)
	editor.gui_input.connect(_editor_input)
	_counter = Label.new()
	_counter.name = "Counter"
	_counter.add_theme_font_size_override("font_size", 12)
	_counter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_counter.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_counter.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_counter.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_counter.offset_right = -10
	_counter.offset_bottom = -5
	editor.add_child(_counter)
	_refresh()


## Words made fit for the field: one paragraph, at most limit letters.
static func tidy(words: String, limit: int) -> String:
	return words.replace("\r", "").replace("\n", " ").left(limit)


## Whether it's open for editing.
func is_open() -> bool:
	return editor.is_inside_tree()


## Opens it over the screen, the whole of its words to edit.
func open() -> void:
	if is_open() or not is_inside_tree() or busy_text != "":
		return
	_top_layer().add_child(editor)
	editor.text = text
	editor.placeholder_text = placeholder_text
	editor.custom_minimum_size = Vector2(size.x, size.y)
	editor.size = Vector2(size.x, 0)
	editor.global_position = global_position
	editor.grab_focus()
	editor.set_caret_line(editor.get_line_count() - 1)
	editor.set_caret_column(editor.get_line(editor.get_line_count() - 1).length())
	_count()


## Closes it, keeping what was written.
func close() -> void:
	if is_open():
		editor.get_parent().remove_child(editor)
	_refresh()


## A click anywhere outside the open field closes it (Russell, 24 Dec: clicking empty space took no focus,
## so it stayed open till another field was clicked).
func _input(event: InputEvent) -> void:
	if not is_open() or not (event is InputEventMouseButton and event.pressed):
		return
	if not editor.get_global_rect().has_point((event as InputEventMouseButton).position):
		editor.release_focus()  # (closes it: focus_exited)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		open()


func _notification(what: int) -> void:
	if what == NOTIFICATION_FOCUS_ENTER:
		open.call_deferred()
	elif what == NOTIFICATION_EXIT_TREE:
		close()
	elif what == NOTIFICATION_PREDELETE and is_instance_valid(editor):
		editor.free()


func _editor_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and (event as InputEventKey).keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
		editor.accept_event()
		close()


func _edited() -> void:
	var tidied := tidy(editor.text, max_length)
	if tidied != editor.text:  # (a line break typed or pasted, or past the limit)
		var column := editor.get_caret_column()
		editor.text = tidied
		editor.set_caret_column(mini(column, tidied.length()))
	text = tidied
	_count()
	text_changed.emit(text)


func _count() -> void:
	_counter.text = "%d / %d" % [text.length(), max_length]
	_counter.add_theme_color_override("font_color", Style.WARN if text.length() >= max_length * NEAR_LIMIT else Style.MUTED)


func _refresh() -> void:
	if _shown == null:
		return
	_shown.max_lines_visible = rest_lines
	_shown.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if rest_lines == 1 else VERTICAL_ALIGNMENT_TOP
	_shown.text = busy_text if busy_text != "" else (text if text != "" else placeholder_text)
	_shown.add_theme_color_override("font_color", Style.WORDS if text != "" and busy_text == "" else Color(Style.MUTED, 0.45))
	modulate.a = 0.55 if busy_text != "" else 1.0


## The layer the open field goes in: the screen's own CanvasLayer (so it's over the rows under it),
## or the window.
func _top_layer() -> Node:
	var at := get_parent()
	while at != null and not at is CanvasLayer:
		at = at.get_parent()
	return at if at != null else get_tree().root
