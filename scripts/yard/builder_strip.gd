extends PanelContainer
# gdlint: disable=max-line-length
## The yard's ship builder (concept: "The yard"), the strip under the ship: its stages in a row
## (Blocks, Pictures, Shape) and the one at hand below. The player's name and words come first, in the
## panel on the left; "Build my ship" reads the words into three layouts of code's blocks (blocks.gd)
## on the words model (Game.makers). The default blocks are there and can be tweaked at once, so the
## reading never keeps the player waiting on a blank (rule 2); if they've tweaked meanwhile, the
## reading doesn't overwrite it. Picking a layout or moving a slider changes the ship (blocks_changed).
## Next: pictures moves to the pictures stage (pictures_stage.gd), painted from the words and blocks.

## The blocks changed (picked or tweaked): the ship is rebuilt from this layout.
signal blocks_changed(layout: Dictionary)

const Style = preload("res://scripts/ui/style.gd")
const Blocks = preload("res://scripts/ship/blocks.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const PicturesStage = preload("res://scripts/yard/pictures_stage.gd")

const STAGES := ["Blocks", "Pictures", "Shape"]
const START_NOTE := "Your ship is built from your own words, in stages: blocks, then pictures, then its shape. Write about it on the left, then build it. Or launch as it is, in the yard's own blocks."

## Gives the player's words when they're read: {"description", "looks"}.
var words_for: Callable = func() -> Dictionary: return {"description": "", "looks": ""}
## The stage at hand: "" (not started), "blocks" or "pictures".
var stage := ""
## The layouts read from the words ([] until read).
var layouts: Array = []
## The blocks as they stand (picked and tweaked).
var layout: Dictionary = Blocks.DEFAULT.duplicate()
var build_button: Button
var read_again: Button
var to_pictures: Button
var pictures: PicturesStage
var status: Label
var layout_buttons: Array[Button] = []
var sliders := {}
var colour_buttons := {}
var _stage_labels: Array[Label] = []
var _start_box: VBoxContainer
var _blocks_box: VBoxContainer
var _pictures_box: VBoxContainer
var _reading := false
## Whether the player has tweaked since the reading was asked for (then it doesn't overwrite their blocks).
var _tweaked := false


func _init() -> void:
	name = "BuilderStrip"
	add_theme_stylebox_override("panel", Style.panel_box(16))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	add_child(column)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	column.add_child(row)
	for i in STAGES.size():
		var said := Style.label("%d  %s" % [i + 1, STAGES[i]], 18, Style.MUTED)
		said.autowrap_mode = TextServer.AUTOWRAP_OFF
		_stage_labels.append(said)
		row.add_child(said)
	status = Style.label(START_NOTE, 14, Style.MUTED)
	status.name = "BuilderStatus"
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status)

	_start_box = VBoxContainer.new()
	column.add_child(_start_box)
	build_button = Style.button("Build my ship", 20, 240)
	build_button.name = "BuildShip"
	Style.tip(build_button, "Read your own words into three layouts of blocks to choose from.")
	build_button.pressed.connect(build)
	_start_box.add_child(build_button)

	_blocks_box = VBoxContainer.new()
	_blocks_box.add_theme_constant_override("separation", 6)
	_blocks_box.visible = false
	column.add_child(_blocks_box)
	var picks := HBoxContainer.new()
	picks.add_theme_constant_override("separation", 8)
	_blocks_box.add_child(picks)
	for i in Blocks.LAYOUTS:
		var pick := Style.button("…", 15)
		pick.name = "Layout%d" % (i + 1)
		pick.toggle_mode = true
		pick.disabled = true
		pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pick.clip_text = true
		pick.pressed.connect(pick_layout.bind(i))
		layout_buttons.append(pick)
		picks.add_child(pick)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	_blocks_box.add_child(grid)
	for key in Blocks.RANGES:
		var range_of: Dictionary = Blocks.RANGES[key]
		var said := Style.label(str(range_of["words"]), 15)
		said.custom_minimum_size = Vector2(90, 0)
		grid.add_child(said)
		var slider := HSlider.new()
		slider.name = "Slider_" + key
		slider.min_value = float(range_of["min"])
		slider.max_value = float(range_of["max"])
		slider.step = float(range_of["step"])
		slider.custom_minimum_size = Vector2(190, 24)
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.value_changed.connect(_tweak.bind(key))
		sliders[key] = slider
		grid.add_child(slider)
	var colours := HBoxContainer.new()
	colours.add_theme_constant_override("separation", 12)
	_blocks_box.add_child(colours)
	for key: String in ["hull_colour", "trim_colour"]:
		var said := Style.label("Hull" if key == "hull_colour" else "Trim", 15)
		said.autowrap_mode = TextServer.AUTOWRAP_OFF
		colours.add_child(said)
		var picker := ColorPickerButton.new()
		picker.name = "Colour_" + key
		picker.edit_alpha = false
		picker.custom_minimum_size = Vector2(70, 28)
		picker.color_changed.connect(_recolour.bind(key))
		colour_buttons[key] = picker
		colours.add_child(picker)
	var moves := HBoxContainer.new()
	moves.add_theme_constant_override("separation", 12)
	_blocks_box.add_child(moves)
	read_again = Style.button("Read my words again", 15)
	read_again.name = "ReadAgain"
	Style.tip(read_again, "Changed your words? Read them into three new layouts.")
	read_again.pressed.connect(build)
	moves.add_child(read_again)
	var push := Control.new()
	push.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	moves.add_child(push)
	to_pictures = Style.button("Next: pictures ›", 16)
	to_pictures.name = "ToPictures"
	Style.tip(to_pictures, "Have four pictures of your ship painted from your words and these blocks.")
	to_pictures.pressed.connect(go_to_pictures)
	moves.add_child(to_pictures)

	_pictures_box = VBoxContainer.new()
	_pictures_box.add_theme_constant_override("separation", 6)
	_pictures_box.visible = false
	column.add_child(_pictures_box)
	pictures = PicturesStage.new()
	pictures.says.connect(func(words: String) -> void: status.text = words)
	_pictures_box.add_child(pictures)
	var back_row := HBoxContainer.new()
	_pictures_box.add_child(back_row)
	var to_blocks := Style.button("‹ Blocks", 15)
	to_blocks.name = "ToBlocks"
	Style.tip(to_blocks, "Back to the blocks. Change them and the pictures are painted again.")
	to_blocks.pressed.connect(func() -> void:
		stage = "blocks"
		status.text = "Tweak the blocks, then on to the pictures again."
		_show_stage())
	back_row.add_child(to_blocks)
	_show_layout()
	_show_stage()


## Reads the player's words into three layouts (the blocks stage). The blocks stay the player's to
## tweak while it's read; one reading at a time.
func build() -> void:
	if _reading:
		return
	stage = "blocks"
	_reading = true
	_tweaked = false
	read_again.disabled = true
	_show_stage()
	status.text = "Reading your words into blocks… These are the yard's own meanwhile: tweak them if you like."
	var words: Dictionary = words_for.call()
	var reply: Dictionary = await Game.makers.ask(Blocks.TITLE, Blocks.question(str(words["description"]), str(words["looks"])), Blocks.schema())
	if not is_inside_tree():
		return
	_reading = false
	read_again.disabled = false
	if reply["error"] == Game.makers.Words.STOPPED:
		if stage == "blocks":
			status.text = "The reading was stopped. Read my words again whenever you like."
		return
	if not reply["ok"]:
		status.text = "Your words couldn't be read just now (%s). The blocks are yours to set." % reply["error"]
		return
	layouts = Blocks.layouts_from(reply["data"])
	RunLog.write("blocks_read", {"layouts": layouts})
	for i in layout_buttons.size():
		var button := layout_buttons[i]
		button.text = str(layouts[i]["name"])
		button.disabled = false
		Style.tip(button, "%s: %s." % [layouts[i]["name"], Blocks.in_words(layouts[i])])
	status.text = "Three readings of your words: pick one, then tweak it."
	if not _tweaked:
		pick_layout(0)


## On to the pictures: four painted from the words and the blocks as they stand (the same as last
## time keeps the ones painted).
func go_to_pictures() -> void:
	stage = "pictures"
	_show_stage()
	var words: Dictionary = words_for.call()
	pictures.paint_set(str(words["description"]), str(words["looks"]), layout)


## Whether the words are being read now.
func busy_reading() -> bool:
	return _reading


## Picks one of the layouts read; the sliders and colours follow it.
func pick_layout(i: int) -> void:
	if i >= layouts.size():
		return
	layout = (layouts[i] as Dictionary).duplicate()
	layout.erase("kept")
	for n in layout_buttons.size():
		layout_buttons[n].set_pressed_no_signal(n == i)
	_show_layout()
	blocks_changed.emit(layout)


func _tweak(value: float, key: String) -> void:
	if key == "engines":
		layout[key] = int(value)
	else:
		layout[key] = value
	_tweaked = true
	blocks_changed.emit(layout)


func _recolour(colour: Color, key: String) -> void:
	layout[key] = "#" + colour.to_html(false)
	_tweaked = true
	blocks_changed.emit(layout)


func _show_layout() -> void:
	for key in sliders:
		(sliders[key] as HSlider).set_value_no_signal(float(layout[key]))
	for key in colour_buttons:
		(colour_buttons[key] as ColorPickerButton).color = Blocks.colour(layout, key)


func _show_stage() -> void:
	_start_box.visible = stage == ""
	_blocks_box.visible = stage == "blocks"
	_pictures_box.visible = stage == "pictures"
	for i in _stage_labels.size():
		var at: bool = stage == str(STAGES[i]).to_lower()
		_stage_labels[i].add_theme_color_override("font_color", Style.ACCENT if at else Style.MUTED)
