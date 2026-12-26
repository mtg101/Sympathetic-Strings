extends VBoxContainer
# gdlint: disable=max-line-length
## The yard's pictures stage (concept: "The yard", second stage), in the builder strip: five pictures
## of the ship painted one at a time from the player's words alone (picture_prompt.gd: code's frame
## round the words as written, on plain black, cut out in the painter's own job), each shown in its
## tile as it comes, on its own. The player picks one; a set not liked is painted again from the
## words (the strip's Craft again). There's no asking for a change to one picture (Russell, 26 Dec:
## never used, and it painted a different ship, not the same one changed).
## Meanwhile the sheet on the left is open to fill in (rule 2).

## A picture was picked (its file), or changed while picked.
signal picked(path: String)
## Something to say in the strip's status line.
signal says(words: String)
## The picture to show large (the one hovered, else the one picked; "" none yet).
signal shown(path: String)

const Style = preload("res://scripts/ui/style.gd")
const PicturePrompt = preload("res://scripts/ship/picture_prompt.gd")

## How many pictures (code's count: golden rule 1).
const PICTURES := 5  # (five fill the strip: Russell, 24 Dec)
const TILE := 112.0

## Where the pictures go while the ship's being built (to be moved beside the save at launch: the saving job).
## The yard's own folder (a test run moves it: Game.use_test_folders), and this stage's.
static var home := "user://yard/"
var folder := home
## The picture files, "" for one not painted yet.
var paths: Array = []
## Which one is picked (-1 none).
var chosen := -1
var tiles: Array[Button] = []
var _prompt := ""
## The words the set is painted from (description and looks), to tell whether they've changed.
var _words := ""
## Each picture's state: "" waiting to be painted, "painting", "done", "failed".
var _states: Array = []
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
		_frame(tile)
		tile.pressed.connect(pick.bind(i))
		tile.mouse_entered.connect(func() -> void:
			if paths[i] != "":
				shown.emit(paths[i]))
		tile.mouse_exited.connect(func() -> void: shown.emit(looked_at()))
		tiles.append(tile)
		row.add_child(tile)
	_reset()


## A new set of five from these words; the set before stops, and any model being made from it. The
## same words as the set painted, or being painted, keep it (nothing's painted again unasked); with a
## picture that failed, only that one's painted again (the others kept). True if
## a new set was started.
func paint_set(description: String, looks: String) -> bool:
	var words := description.strip_edges() + "\n" + looks.strip_edges()
	if words == _words and (busy() or not paths.has("")):
		return false
	if words == _words and _prompt != "":
		_paint_all(_set)  # (only the ones not painted)
		return false
	_set += 1
	var this_set := _set
	Game.ship_works.stop()  # (a model being made from the set before: its picture's gone)
	Game.makers.stop()  # (anything still asking or painting for the set before)
	_reset()
	_words = words
	DirAccess.make_dir_recursive_absolute(folder)
	_prompt = PicturePrompt.prompt(description, looks)
	_paint_all(this_set)
	return true


## The picture to show large when none's hovered: the one picked ("" none).
func looked_at() -> String:
	return str(paths[chosen]) if chosen >= 0 else ""


## A tile's frames: the picked one ringed thick in brass, so which is picked reads at a glance (Russell,
## 24 Dec: the pressed look alone didn't show); the others a faint edge, lit when the pointer's over them.
static func _frame(tile: Button) -> void:
	var looks := {"normal": [Style.EDGE, 1], "hover": [Style.WORDS, 2], "pressed": [Style.ACCENT, 4], "hover_pressed": [Style.ACCENT, 4],
		"disabled": [Style.EDGE, 1], "focus": [Color(0, 0, 0, 0), 0]}
	for look: String in looks:
		var box := StyleBoxFlat.new()
		box.bg_color = Style.INK
		box.border_color = looks[look][0]
		box.set_border_width_all(looks[look][1])
		box.set_corner_radius_all(4)
		box.set_content_margin_all(5)  # (the picture inside the ring, not under it)
		tile.add_theme_stylebox_override(look, box)


## Picks a picture (one that's painted).
func pick(i: int) -> void:
	if i < 0 or i >= PICTURES or _states[i] != "done":
		return
	chosen = i
	for n in tiles.size():
		tiles[n].set_pressed_no_signal(n == i)
	picked.emit(paths[i])
	shown.emit(paths[i])


## Empties the folder of what an earlier ship had painted there (its own files only: the pictures).
func clear_folder() -> void:
	if not DirAccess.dir_exists_absolute(folder):
		return
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".png"):
			DirAccess.remove_absolute(folder.path_join(file))


## Whether any picture's being painted or waiting.
## Whether the pictures on show (or being painted) are from these words.
func painted_from(description: String, looks: String) -> bool:
	return _words != "" and _words == description.strip_edges() + "\n" + looks.strip_edges()


func busy() -> bool:
	return _states.has("painting") or _states.has("")


## No picture could be painted, and none's picked: the ship flies as the yard's own, so the stage counts as
## done (launch never waits on a maker that can't answer); crafting again tries once more.
func gave_up() -> bool:
	return chosen < 0 and not busy() and _states.has("failed")


func _paint_all(this_set: int) -> void:
	for i in PICTURES:
		if this_set != _set:
			return
		if paths[i] != "":
			continue  # (painted already: kept)
		_states[i] = "painting"
		tiles[i].text = "Painting…"
		says.emit("Painting picture %d of %d… Fill in the sheet on the left meanwhile." % [i + 1, PICTURES])
		var made: Dictionary = await Game.makers.paint("picture %d" % (i + 1), {"prompt": _prompt, "seed": i + 1, "reference": ""}, folder.path_join("picture_%d.png" % (i + 1)))
		if this_set != _set or not is_inside_tree():
			return
		if made["error"] == Game.makers.Painter.STOPPED:
			_stopped()
			return
		_painted(i, made, this_set)
	if _states.all(func(state: String) -> bool: return state == "done"):  # (a failure keeps its own message)
		says.emit("Click the picture closest to your ship (the first is picked for you), then Next: shape to make it 3D. None right? Change your words and Craft again.")


func _painted(i: int, made: Dictionary, _this_set: int) -> void:
	var tile := tiles[i]
	if not made["ok"]:
		_states[i] = "failed"
		tile.text = "Not painted"
		says.emit("Picture %d couldn't be painted (%s)." % [i + 1, made["error"]])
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
		shown.emit(paths[i])


## Painting was stopped mid-set: the ones not painted marked so, and the player
## can paint again.
func _stopped() -> void:
	for i in PICTURES:
		if _states[i] != "done":
			_states[i] = "failed"
			tiles[i].text = "Not painted"
	_words = ""
	says.emit("Painting was stopped. Craft it again whenever you like.")


func _reset() -> void:
	paths = []
	_states = []
	for i in PICTURES:
		paths.append("")
		_states.append("")
	chosen = -1
	_prompt = ""
	_words = ""
	for tile in tiles:
		tile.icon = null
		tile.text = "…"
		tile.disabled = true
		tile.set_pressed_no_signal(false)
