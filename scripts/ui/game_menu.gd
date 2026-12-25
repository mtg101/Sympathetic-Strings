extends Control
## The Esc menu, as WAISAD's and KTBT's: "Paused", then what fits where it's opened (on the title
## screen: Resume, Options, Quit; in the yard: Resume, Options, Back to title; in a system:
## Resume, Options, Save and quit to title, Save and quit to desktop), and the options on a page of their own, in
## groups, with Back. Keys, mouse or a pad (Godot's own ui_ actions: arrows or the d-pad move, Enter
## or A presses, Esc or B goes back). In a system it pauses the game while it's open.

signal back_to_games
signal quit_pressed
signal closed

const Style = preload("res://scripts/ui/style.gd")
const Settings = preload("res://scripts/settings.gd")

# gdlint: disable=max-line-length
const HELP := "Esc or B: back.   Drag, or the right stick: look round the ship.   Wheel, or the triggers: zoom.\nM, or View: the system map.   G, or Y: the galaxy map."

## The window sizes to jump to (options, THE WINDOW).
const WINDOW_SIZES := {"1080p": Vector2i(1920, 1080), "1440p": Vector2i(2560, 1440)}

var mode := "system"
var resume: Button
var options: Button
var pause_page: VBoxContainer
var options_page: VBoxContainer
var title: Label
var volume: HSlider
var hum: HSlider
var music: HSlider
var quiet_behind: CheckButton
var turn_speed: HSlider
var zoom_speed: HSlider
var invert: CheckButton
var calm_wormhole: CheckButton


## Builds the menu for where it's opened: "title", "yard" or "system".
func build(where: String) -> void:
	mode = where
	name = "GameMenu"
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.03, 0.6)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centre)
	var box := Style.panel(28)
	centre.add_child(box)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	box.add_child(column)
	title = Style.label("Paused", 30, Style.ACCENT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)

	pause_page = VBoxContainer.new()
	pause_page.add_theme_constant_override("separation", 10)
	column.add_child(pause_page)
	resume = _big("Resume", close)
	options = _big("Options", show_options.bind(true))
	if mode == "title":
		_big("Quit", func() -> void: quit_pressed.emit())
	else:
		var leave := "Save and quit to title" if mode == "system" else "Back to title"  # (the yard has no game yet to save)
		_big(leave, func() -> void: back_to_games.emit())
	if mode == "system":
		_big("Save and quit to desktop", func() -> void: quit_pressed.emit())

	options_page = VBoxContainer.new()
	options_page.add_theme_constant_override("separation", 10)
	options_page.visible = false
	column.add_child(options_page)
	_heading("SOUND")
	volume = _slider("Volume", 0.0, 1.0, 0.05, float(Settings.value("sound", "volume")), _set_volume)
	hum = _slider("Ship hum", 0.0, 1.0, 0.05, float(Settings.value("sound", "hum")), _set_hum)
	music = _slider("Music", 0.0, 1.0, 0.05, float(Settings.value("sound", "music")), _set_music)
	quiet_behind = CheckButton.new()
	quiet_behind.button_pressed = bool(Settings.value("sound", "quiet_in_background"))
	quiet_behind.toggled.connect(func(on: bool) -> void: Settings.change("sound", "quiet_in_background", on))
	_row("Quiet in the background").add_child(quiet_behind)
	_heading("THE VIEW")
	turn_speed = _slider("Turning speed", 0.3, 2.0, 0.1, float(Settings.value("view", "turn_speed")), _set_turn_speed)
	zoom_speed = _slider("Zoom speed", 0.3, 3.0, 0.1, float(Settings.value("view", "zoom_speed")), _set_zoom_speed)
	var row := _row("Up and down swapped")
	invert = CheckButton.new()
	invert.button_pressed = bool(Settings.value("view", "invert_y"))
	invert.toggled.connect(func(on: bool) -> void: Settings.change("view", "invert_y", on))
	row.add_child(invert)
	calm_wormhole = CheckButton.new()
	calm_wormhole.button_pressed = bool(Settings.value("view", "calm_wormhole"))
	calm_wormhole.toggled.connect(func(on: bool) -> void: Settings.change("view", "calm_wormhole", on))
	_row("A calmer wormhole (no bending)").add_child(calm_wormhole)
	_heading("THE WINDOW")
	var sizes := _row("Window size")
	for size_name: String in WINDOW_SIZES:
		var pick := Style.button(size_name, 16, 90)
		pick.name = "Window_" + size_name
		Style.tip(pick, "Make the window %d by %d, centred. Drag or maximise it as you like: however it's left is kept for next time." % [WINDOW_SIZES[size_name].x, WINDOW_SIZES[size_name].y])
		pick.pressed.connect(set_window_size.bind(WINDOW_SIZES[size_name]))
		sizes.add_child(pick)
	var back := Style.button("Back", 20, 360)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(show_options.bind(false))
	options_page.add_child(back)

	column.add_child(HSeparator.new())
	var help := Style.label(HELP, 13, Style.MUTED)
	help.custom_minimum_size = Vector2(640, 0)
	column.add_child(help)


## Opens it on the pause page, Resume chosen (and in a system, the game paused).
func open() -> void:
	visible = true
	show_options(false)
	if mode == "system":
		get_tree().paused = true


func close() -> void:
	visible = false
	if mode == "system":
		get_tree().paused = false
	closed.emit()


func is_open() -> bool:
	return visible


## The options page (true) or the pause page.
func show_options(on: bool) -> void:
	pause_page.visible = not on
	options_page.visible = on
	title.text = "Options" if on else "Paused"
	if on:
		volume.call_deferred("grab_focus")
	else:
		resume.call_deferred("grab_focus")


## The pause page's buttons, top to bottom, by their words (for tests).
func choices() -> Array:
	return pause_page.get_children().map(func(b: Button) -> String: return b.text)


func _set_volume(now: float) -> void:
	Settings.change("sound", "volume", now)


func _set_hum(now: float) -> void:
	Settings.change("sound", "hum", now)


func _set_music(now: float) -> void:
	Settings.change("sound", "music", now)


func _set_turn_speed(now: float) -> void:
	Settings.change("view", "turn_speed", now)


func _set_zoom_speed(now: float) -> void:
	Settings.change("view", "zoom_speed", now)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if options_page.visible:
			show_options(false)
		else:
			close()


## Resizes the window to this size, centred on its screen (Russell, 24 Dec 2026: a size to jump to; it
## can be dragged or maximised after, and however it's left is kept for next time: Game.remember_window). A size bigger
## than the screen's room (above the taskbar, with the title bar) is shrunk to fit, keeping its shape,
## so the title bar is never pushed off the top where it can't be grabbed.
static func set_window_size(window_size: Vector2i) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var usable := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var frame := DisplayServer.window_get_size_with_decorations() - DisplayServer.window_get_size()  # (title bar and borders)
	var fit := minf(1.0, minf(float(usable.size.x - frame.x) / window_size.x, float(usable.size.y - frame.y) / window_size.y))
	DisplayServer.window_set_size(Vector2i(Vector2(window_size) * fit))
	var whole := DisplayServer.window_get_size_with_decorations()
	var at := usable.position + Vector2i(Vector2(usable.size - whole) * 0.5)
	DisplayServer.window_set_position(Vector2i(maxi(at.x, usable.position.x), maxi(at.y, usable.position.y)) + Vector2i(0, frame.y))


func _big(words: String, on_press: Callable) -> Button:
	var made := Style.button(words, 20, 360)
	made.custom_minimum_size.y = 46
	made.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	made.pressed.connect(on_press)
	pause_page.add_child(made)
	return made


func _heading(words: String) -> void:
	options_page.add_child(Style.label(words, 16, Style.ACCENT))


func _row(words: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	var said := Style.label(words, 16)
	said.custom_minimum_size = Vector2(260, 0)
	said.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(said)
	options_page.add_child(row)
	return row


func _slider(words: String, low: float, high: float, step: float, now: float, on_change: Callable) -> HSlider:
	var row := _row(words)
	var slider := HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = step
	slider.value = now
	slider.custom_minimum_size = Vector2(300, 0)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(on_change)
	row.add_child(slider)
	return slider
