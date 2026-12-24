extends VBoxContainer
# gdlint: disable=max-line-length
## The yard's pictures stage (concept: "The yard", second stage), in the builder strip: four pictures
## of the ship painted one at a time from the player's words and a sketch of the chosen blocks
## (Blocks.sketch), each shown in its tile as it comes. The player picks one, and can ask in words
## for a change to it: only that one is painted again, starting from itself. Repaints have no limit
## on how many (each is the player's own ask), so at most one waits per picture: a newer ask replaces
## the one waiting (golden rule 1). The words of every change are kept as written (rule 4).
## Meanwhile the sheet on the left is open to fill in (rule 2).

## A picture was picked (its file), or changed while picked.
signal picked(path: String)
## Something to say in the strip's status line.
signal says(words: String)

const Style = preload("res://scripts/ui/style.gd")
const Blocks = preload("res://scripts/ship/blocks.gd")
const WordsField = preload("res://scripts/ui/words_field.gd")
const RunLog = preload("res://scripts/util/run_log.gd")

## How many pictures (code's count: golden rule 1).
const PICTURES := 4
const TILE := 112.0
## The most letters a change can be asked in (as the sheet's fields: what the painter is fed stays small).
const CHANGE_LIMIT := 120

## Where the pictures go while the ship's being built (to be moved beside the save at launch: the saving job).
var folder := "user://yard/"
## The picture files, "" for one not painted yet.
var paths: Array = []
## Which one is picked (-1 none).
var chosen := -1
## Every change asked for each picture, in the player's own words, oldest first.
var changes: Array = []
var tiles: Array[Button] = []
var change_field: WordsField
var ask_button: Button
var _prompt := ""
var _sketch := ""
var _layout := {}
## Each picture's state: "" waiting to be painted, "painting", "done", "failed".
var _states: Array = []
## The repaint waiting for each picture ("" none): at most one each.
var _waiting: Array = []
## Bumped by each new set, so a set's painting stops when it's replaced.
var _set := 0


func _init() -> void:
	name = "PicturesStage"
	add_theme_constant_override("separation", 8)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	for i in PICTURES:
		var tile := Button.new()
		tile.name = "Picture%d" % (i + 1)
		tile.toggle_mode = true
		tile.custom_minimum_size = Vector2(TILE, TILE)
		tile.expand_icon = true
		tile.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tile.disabled = true
		tile.add_theme_font_size_override("font_size", 13)
		tile.pressed.connect(pick.bind(i))
		tiles.append(tile)
		row.add_child(tile)
	var asking := HBoxContainer.new()
	asking.add_theme_constant_override("separation", 10)
	add_child(asking)
	var said := Style.label("Change it", 15)
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	asking.add_child(said)
	change_field = WordsField.new()
	change_field.name = "ChangeWords"
	change_field.max_length = CHANGE_LIMIT
	change_field.placeholder_text = "Say what to change in the picked picture"
	change_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	asking.add_child(change_field)
	ask_button = Style.button("Ask", 16)
	ask_button.name = "AskChange"
	Style.tip(ask_button, "Paint the picked picture again with this change. Only that one changes.")
	ask_button.pressed.connect(func() -> void: ask_change(change_field.text))
	asking.add_child(ask_button)
	_reset()


## A new set of four from these words and blocks; the set before stops. The same words and blocks as
## the set already painted keep it (nothing's painted again unasked).
func paint_set(description: String, looks: String, layout: Dictionary) -> void:
	var prompt := prompt_for(description, looks, layout)
	if prompt == _prompt and _layout == layout and not paths.has(""):
		return
	_set += 1
	Game.makers.stop()  # (anything still painting for the set before)
	_reset()
	_prompt = prompt
	_layout = layout.duplicate()
	DirAccess.make_dir_recursive_absolute(folder)
	_sketch = folder.path_join("blocks.png")
	Blocks.sketch(layout).save_png(_sketch)
	_paint_all(_set)


## What the painter's asked for: the player's words and the blocks, in a picture that shows the whole ship.
static func prompt_for(description: String, looks: String, layout: Dictionary) -> String:
	var said := "A spaceship, the whole of it, side on, on a plain dark background. %s" % description.strip_edges()
	if looks.strip_edges() != "":
		said += " It looks like this: %s." % looks.strip_edges().trim_suffix(".")
	return said + " Its shape: %s." % Blocks.in_words(layout)


## Picks a picture (one that's painted).
func pick(i: int) -> void:
	if i < 0 or i >= PICTURES or _states[i] != "done":
		return
	chosen = i
	for n in tiles.size():
		tiles[n].set_pressed_no_signal(n == i)
	_check_ask()
	picked.emit(paths[i])


## The picked picture painted again with this change, starting from itself. If it's being painted,
## the change waits, replacing any change already waiting for it.
func ask_change(words: String) -> void:
	words = words.strip_edges()
	if words == "" or chosen < 0:
		return
	var i := chosen
	(changes[i] as Array).append(words)
	change_field.text = ""
	RunLog.write("picture_change", {"picture": i + 1, "words": words})
	if _states[i] == "painting":
		_waiting[i] = words
		says.emit("Picture %d is being painted; your change is next for it." % (i + 1))
		return
	_repaint(i, words, _set)


## Empties the folder of what an earlier ship had painted there (its own files only: pictures, the sketch).
func clear_folder() -> void:
	if not DirAccess.dir_exists_absolute(folder):
		return
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".png"):
			DirAccess.remove_absolute(folder.path_join(file))


## Whether any picture's being painted or waiting.
func busy() -> bool:
	return _states.has("painting") or _states.has("") or _waiting.any(func(w: String) -> bool: return w != "")


func _paint_all(this_set: int) -> void:
	for i in PICTURES:
		if this_set != _set:
			return
		_states[i] = "painting"
		tiles[i].text = "Painting…"
		says.emit("Painting picture %d of %d… Fill in the sheet on the left meanwhile." % [i + 1, PICTURES])
		var made: Dictionary = await Game.makers.paint("picture %d" % (i + 1), {"prompt": _prompt, "seed": i + 1, "reference": _sketch}, folder.path_join("picture_%d.png" % (i + 1)))
		if this_set != _set or not is_inside_tree():
			return
		_painted(i, made, this_set)
	if chosen < 0:
		says.emit("Pick the picture closest to your ship. You can ask for a change to it.")


func _repaint(i: int, words: String, this_set: int) -> void:
	_states[i] = "painting"
	tiles[i].text = "Painting…"
	_check_ask()
	var ask := {"prompt": "%s Change: %s" % [_prompt, words], "seed": i + 1 + 100 * (changes[i] as Array).size(), "reference": paths[i]}
	var made: Dictionary = await Game.makers.paint("picture %d changed" % (i + 1), ask, folder.path_join("picture_%d.png" % (i + 1)))
	if this_set != _set or not is_inside_tree():
		return
	_painted(i, made, this_set)
	if _waiting[i] != "":
		var next: String = _waiting[i]
		_waiting[i] = ""
		_repaint(i, next, this_set)


func _painted(i: int, made: Dictionary, _this_set: int) -> void:
	var tile := tiles[i]
	if not made["ok"]:
		_states[i] = "failed" if paths[i] == "" else "done"  # (a failed change keeps the picture it had)
		tile.text = "Not painted" if paths[i] == "" else ""
		says.emit("Picture %d couldn't be painted (%s)." % [i + 1, made["error"]])
		_check_ask()
		return
	paths[i] = made["path"]
	_states[i] = "done"
	tile.text = ""
	tile.icon = ImageTexture.create_from_image(Image.load_from_file(made["path"]))
	tile.disabled = false
	if chosen < 0:
		pick(i)  # (the first to come is picked, till the player picks)
	elif chosen == i:
		picked.emit(paths[i])
	_check_ask()


func _check_ask() -> void:
	ask_button.disabled = chosen < 0


func _reset() -> void:
	paths = []
	_states = []
	_waiting = []
	changes = []
	for i in PICTURES:
		paths.append("")
		_states.append("")
		_waiting.append("")
		changes.append([])
	chosen = -1
	_prompt = ""
	for tile in tiles:
		tile.icon = null
		tile.text = "…"
		tile.disabled = true
		tile.set_pressed_no_signal(false)
	if ask_button != null:
		_check_ask()
