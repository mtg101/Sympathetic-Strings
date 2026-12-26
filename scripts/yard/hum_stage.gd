extends VBoxContainer
## The yard's hum stage (concept: "The hum"; Russell, 25 Dec 2026: choosing the hum is part of making the ship;
## it comes from the Hum the captain wrote, in variants to try and choose between, as the pictures are), last
## in the builder strip: HumMaker.TAKES hums made by the music model from the captain's own words, a seed each,
## one at a time (golden rule 1), each ready to hear the moment it's made while the rest are still coming
## (rule 2), the first picked till the player picks. Made when the stage is opened, and afresh only if the
## ship's Hum words have changed since; ones stopped or failed are made when it's next opened. Nothing picked,
## the journey's ship is given one from its words as it flies (system_writer.gd).

## A hum's picked: its sound file.
signal hum_picked(file: String)

const Style = preload("res://scripts/ui/style.gd")
const HumMaker = preload("res://scripts/ship/hum_maker.gd")

## Gives the ship as written so far: {name, description, sheet: {hum}} (the yard's fields).
var ship_for: Callable = func() -> Dictionary: return {}
## Where the hums' files go (the yard's own folder).
var folder := "user://yard"
## Each hum's file ("" not made yet), and which is picked (-1 none): file() is the picked one's.
var files: Array[String] = []
var chosen := -1
## No hum could be made, and none's picked: the plain hum goes with the ship, so the stage counts as done
## (launch never waits on a maker that can't answer); opening the stage again tries once more.
var gave_up := false
## The hums' buttons, in order (disabled till each is made).
var buttons: Array[Button] = []
var note: Label
var hint: Label
var _made_of := ""  # the words the hums were made from ("" none asked for)
var _set := 0
var _making := -1  # which one's being made now (-1 none)


func _init() -> void:
	name = "HumStage"
	add_theme_constant_override("separation", 8)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	for i in HumMaker.TAKES:
		var button := Style.button("Hum %d" % (i + 1), 15)
		button.name = "Hum_%d" % (i + 1)
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(pick.bind(i))
		buttons.append(button)
		row.add_child(button)
		files.append("")
	note = Style.label("", 14, Style.MUTED)
	note.name = "HumNote"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(note)
	hint = Style.label("Pick another to hear it. The one picked is your ship's.", 14, Style.MUTED)
	hint.name = "HumHint"
	hint.visible = false
	add_child(hint)
	_show()


## The picked hum's file: "" with none picked, or once the ship's Hum words are no longer the ones it was made
## from (rule 4: a hum made for other words isn't this ship's; the generic hum again till the stage is opened and one's made).
func file() -> String:
	if chosen < 0:
		return ""
	if HumMaker.words(ship_for.call()) != _made_of:
		if Game.hum.file == files[chosen]:
			Game.hum.use(Game.ShipHum.GENERIC)
		return ""
	return files[chosen]


## Whether one's being made now.
func busy() -> bool:
	return _making >= 0


## Whether the ship's Hum words have changed since the hums were made (made again when the stage is next opened).
func stale() -> bool:
	return _made_of != HumMaker.words(ship_for.call())


## The stage opened: the hums not yet made are made, one at a time; all afresh if the ship's Hum words have
## changed since they were.
func open() -> void:
	var ship: Dictionary = ship_for.call()
	var of := HumMaker.words(ship)
	if of != _made_of:
		_set += 1
		_made_of = of
		chosen = -1
		for i in files.size():
			files[i] = ""
		Game.hum.use(Game.ShipHum.GENERIC)
	elif busy():
		return
	var this_set := _set
	gave_up = false
	for i in HumMaker.TAKES:
		if files[i] != "":
			continue
		_making = i
		_show()
		var made: Dictionary = await Game.makers.compose("ship hum %d" % (i + 1), HumMaker.ask(ship, folder, "hum_%d_%d" % [this_set, i + 1], i + 1))
		if this_set != _set or not is_inside_tree():
			return
		_making = -1
		if not made["ok"]:
			gave_up = chosen < 0
			var plain := " Your ship keeps the plain hum unless you do." if gave_up else ""
			_show("Hum %d couldn't be made (%s). Come back to this stage to try again.%s" % [i + 1, made["error"], plain])
			return
		files[i] = str(made["files"]["hum"])
		_show()
		if chosen < 0:
			pick(i)


## Picks a hum: heard at once, and kept.
func pick(i: int) -> void:
	if i < 0 or i >= files.size() or files[i] == "":
		_show()
		return
	if not Game.hum.use_file(files[i]):
		files[i] = ""  # (its file can't be read: not a hum to pick; made again when the stage is next opened)
		_show("Hum %d couldn't be played. Come back to this stage to have it made again." % (i + 1))
		return
	chosen = i
	_show()
	hum_picked.emit(files[i])


func _show(trouble := "") -> void:
	for i in buttons.size():
		var button := buttons[i]
		button.disabled = files[i] == ""
		button.text = "Hum %d" % (i + 1) if files[i] != "" else ("Making…" if i == _making else "Hum %d" % (i + 1))
		button.set_pressed_no_signal(i == chosen)
		if files[i] != "":
			Style.tip(button, "Made from what you wrote: \"%s\"" % _made_of, "Hum %d" % (i + 1))
		elif i == _making:
			Style.tip(button, "Being made from what you wrote. It waits its turn behind whatever else is being made.", "Being made")
		else:
			Style.tip(button, "A hum made from what you wrote about your ship's hum.", "Not made yet")
	hint.visible = chosen >= 0
	var made := files.filter(func(f: String) -> bool: return f != "").size()
	if trouble != "":
		note.text = trouble
	elif chosen >= 0:
		var more := " Making hum %d of %d…" % [_making + 1, HumMaker.TAKES] if busy() else ""
		note.text = "Hum %d, playing now, made from \"%s\".%s" % [chosen + 1, _made_of, more]
	elif busy():
		note.text = "Making hum %d of %d from \"%s\"…" % [made + 1, HumMaker.TAKES, _made_of]
	else:
		note.text = "Five hums are made here from what you wrote about your ship's hum."
