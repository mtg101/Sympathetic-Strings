extends VBoxContainer
# gdlint: disable=max-line-length
## The yard's Wormhole stage (Russell, 26 Dec 2026: choosing how its wormholes look is part of crafting the
## ship, five variations to choose between, as the pictures and hums are), after Look in the builder strip:
## TunnelTake.VARIANTS takes on the captain's Wormhole effect, chosen by the words model from code's lists
## (tunnel_take.gd: the words model reads the words once, code's dice vary what they leave open into five, and
## the words model writes a line for each on how it shows the words), each a small tunnel moving on its tile, with what it is said under it. Picking one plays
## how it opens again and lets its hum be heard for a few seconds. Asked for when the stage is opened, and
## afresh only if the ship's words have changed since; "Five others" asks again (one ask at a time: rule 1).
## The tiles are blank, marked as being made, till the five are ready (a second or two with the words model on the card, a change of model more behind the painter; Russell, 26 Dec: as the
## pictures and hums are, not stand-ins that then change); the stage's other buttons work meanwhile (rule 2).
## With no words written or no words model the five are code's own dice. Nothing picked, the journey's ship gets its take as it flies
## (system_writer.gd).

## A take's picked.
signal take_picked(take: Dictionary)

const Style = preload("res://scripts/ui/style.gd")
const TunnelTake = preload("res://scripts/ship/tunnel_take.gd")
const Tunnel = preload("res://scripts/space/tunnel.gd")
const TUNNEL := preload("res://shaders/tunnel.gdshader")

const TILE := Vector2(110, 96)  # the least a tile is: the five share the strip's width, whatever it is
const HEARD_SECONDS := 6.0  # how long a picked take's hum is heard

## Gives the ship as written so far: {name, description, sheet: {wormhole_effect}} (the yard's fields).
var ship_for: Callable = func() -> Dictionary: return {}
## The takes on offer, and which is picked (-1 none).
var takes: Array = []
var chosen := -1
var buttons: Array[Button] = []
var screens: Array[ColorRect] = []
var saids: Array[Label] = []
var others: Button
var note: Label
## The take pointed at or picked, shown large (Russell, 26 Dec: five small tiles are hard to tell apart): a
## screen of its own, put where the ship is by the yard, seen only while this stage is.
var large: ColorRect
var _made_of := "-"  # the words the takes were made from ("-" none asked for)
var _sets := 0  # how many sets have been asked for from these words
var _plain := {}  # the one plain reading of these words: its opening and colour are in every take ({} not read yet)
var _read := false
var _run := 0
var _asking := false
var _opens: Array[float] = []
var _looked := -1  # the tile the pointer's on (-1 none: the picked one is shown)
var _large_of := -2  # which take the large screen shows now
var _large_open := 1.0
var _heard := 0.0  # seconds of the picked take's hum still to hear


func _init() -> void:
	name = "TunnelStage"
	add_theme_constant_override("separation", 8)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	for i in TunnelTake.VARIANTS:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation", 4)
		row.add_child(column)
		var button := Style.button("", 13)
		button.name = "Tunnel_%d" % (i + 1)
		button.toggle_mode = true
		button.custom_minimum_size = TILE
		button.clip_contents = true
		button.pressed.connect(pick.bind(i))
		button.mouse_entered.connect(func() -> void: _looked = i)
		button.mouse_exited.connect(func() -> void:
			if _looked == i:
				_looked = -1)
		column.add_child(button)
		var screen := ColorRect.new()
		screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
		screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var look := ShaderMaterial.new()
		look.shader = TUNNEL
		screen.material = look
		button.add_child(screen)
		var said := Style.label("", 13, Style.MUTED)
		said.name = "TunnelSaid_%d" % (i + 1)
		said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(said)
		buttons.append(button)
		screens.append(screen)
		saids.append(said)
		_opens.append(1.0)
	var under := HBoxContainer.new()
	under.add_theme_constant_override("separation", 12)
	add_child(under)
	others = Style.button("Five others", 14)
	others.name = "TunnelOthers"
	Style.tip(others, "Five more takes on what you wrote about its wormholes.")
	others.pressed.connect(again)
	under.add_child(others)
	note = Style.label("", 14, Style.MUTED)
	note.name = "TunnelNote"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	under.add_child(note)
	large = ColorRect.new()
	large.name = "TunnelLarge"
	large.mouse_filter = Control.MOUSE_FILTER_IGNORE
	large.visible = false
	var large_look := ShaderMaterial.new()
	large_look.shader = TUNNEL
	large.material = large_look
	_show()


## Which take is shown large: the one pointed at, else the one picked (-1 none).
func shown() -> int:
	var i := _looked if _looked >= 0 else chosen
	return i if i >= 0 and i < takes.size() else -1


## Whether a take picked here is this ship's: picked, from the words as they stand now.
func made() -> bool:
	return chosen >= 0 and chosen < takes.size() and _made_of == TunnelTake.words(ship_for.call())


## The picked take, to go with the ship (made() first).
func take() -> Dictionary:
	return (takes[chosen] as Dictionary).duplicate(true) if made() else {}


func busy() -> bool:
	return _asking


## Whether the ship's words have changed since the takes were made (made again when the stage is next opened).
func stale() -> bool:
	return _made_of != "-" and _made_of != TunnelTake.words(ship_for.call())


## The stage opened: five takes on the ship's words, the first time and whenever those words have changed since.
func open() -> void:
	var of := TunnelTake.words(ship_for.call())
	if of == _made_of:
		return
	_made_of = of
	_sets = 0
	_plain = {}
	_read = false
	await _ask()


## Five others, from the same words (or, if the words have been changed meanwhile, the first five from the new ones).
func again() -> void:
	if _asking or _made_of == "-":
		return
	if TunnelTake.words(ship_for.call()) != _made_of:
		await open()
		return
	_sets += 1
	await _ask()


## Picks a take: its opening played again on its tile, its hum heard for a few seconds, and kept.
func pick(i: int) -> void:
	if i < 0 or i >= takes.size():
		_show()
		return
	chosen = i
	_opens[i] = 0.0
	_large_of = -2  # (and large)
	_heard = HEARD_SECONDS
	_show()
	take_picked.emit(takes[i])


func _ask() -> void:
	var ship: Dictionary = ship_for.call()
	_run += 1
	var run := _run
	chosen = -1
	if _heard > 0.0:  # (the take whose hum was being heard is gone)
		_heard = 0.0
		Game.hum.strain = 0.0
	if TunnelTake.words(ship) == "":  # (nothing to read: the yard's own five, at once)
		takes = TunnelTake.variants(ship, {}, _sets)
		_asking = false  # (an ask for words since emptied is dropped: nothing's being made)
		chosen = 0  # (the first is picked for the player, as the first picture and hum are: Russell, 26 Dec)
		_dress()
		_show()
		return
	takes = []  # (blank tiles while they're made, as the pictures and hums are: Russell, 26 Dec)
	_asking = true
	_show()
	var trouble := ""
	if not _read:  # (first the one plain reading: what the words settle, kept in all five)
		var one := TunnelTake.question(ship)
		var first: Dictionary = await Game.makers.ask("tunnel take", one["messages"], one["schema"])
		if run != _run or not is_inside_tree():
			return
		if first["ok"]:
			_plain = TunnelTake.read(ship, first["data"])
			_read = true
		elif str(first["error"]) in [Game.makers.FULL, Game.makers.Words.STOPPED]:
			trouble = "The storyteller was busy with something else: these five are the yard's own. Five others asks it again."
		else:
			trouble = "No storyteller to read your words just now: these five are the yard's own."
	var five := TunnelTake.variants(ship, _plain, _sets)
	if _read:  # (then a line each, in the storyteller's words, on how it shows what was written)
		var q := TunnelTake.readings_question(ship, five)
		var reply: Dictionary = await Game.makers.ask("tunnel readings", q["messages"], q["schema"])
		if run != _run or not is_inside_tree():
			return
		if reply["ok"]:
			TunnelTake.apply_readings(five, reply["data"])
	takes = five
	_asking = false
	chosen = 0  # (the first is picked for the player, unheard: theirs to change)
	_dress()
	_show(trouble)


## A screen's tunnel set to a take, on a plain wormhole.
static func _wear(look: ShaderMaterial, its_take: Dictionary) -> void:
	var its := TunnelTake.applied(TunnelTake.sample(), {"tunnel_take": its_take} if not its_take.is_empty() else {})
	look.set_shader_parameter("colour", its["colour"])
	look.set_shader_parameter("throat_colour", its["throat"])
	look.set_shader_parameter("shift_colour", its["shift_colour"])
	look.set_shader_parameter("twist_rate", float(its["twist"]))
	for part: String in ["speed", "fineness", "rings", "bend", "bend_rate", "bend_seed", "shift", "sparks", "coils", "sides"]:
		look.set_shader_parameter(part, float(its[part]))
	look.set_shader_parameter("opening", int(its["opening"]))
	look.set_shader_parameter("fade", 1.0)


## Each tile's tunnel (or only tile one's) set to its take, on a plain wormhole, opening as it opens.
func _dress(one := -1) -> void:
	_large_of = -2  # (the large screen dressed afresh too)
	for i in screens.size():
		if one >= 0 and i != one:
			continue
		var look := screens[i].material as ShaderMaterial
		var its := TunnelTake.applied(TunnelTake.sample(), {"tunnel_take": takes[i]} if i < takes.size() else {})
		look.set_shader_parameter("colour", its["colour"])
		look.set_shader_parameter("throat_colour", its["throat"])
		look.set_shader_parameter("shift_colour", its["shift_colour"])
		look.set_shader_parameter("twist_rate", float(its["twist"]))
		for part: String in ["speed", "fineness", "rings", "bend", "bend_rate", "bend_seed", "shift", "sparks", "coils", "sides"]:
			look.set_shader_parameter(part, float(its[part]))
		look.set_shader_parameter("opening", int(its["opening"]))
		look.set_shader_parameter("fade", 1.0)
		look.set_shader_parameter("aspect", Vector2(TILE.x / TILE.y, 1.0))
		_opens[i] = 0.0


## Leaving the yard (a launch) while a picked take's hum is still being heard: the hum's let go.
func _exit_tree() -> void:
	if _heard > 0.0:
		_heard = 0.0
		Game.hum.strain = 0.0


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		if _heard > 0.0:
			_heard = 0.0
			Game.hum.strain = 0.0
		large.visible = false
		_looked = -1
		return
	var now := shown()
	large.visible = now >= 0
	if now != _large_of:
		_large_of = now
		_large_open = 0.0  # (it opens again, large, as it's pointed at or picked)
		if now >= 0:
			_wear(large.material as ShaderMaterial, takes[now])
	_large_open = move_toward(_large_open, 1.0, delta / Tunnel.OPEN_SECONDS)
	(large.material as ShaderMaterial).set_shader_parameter("open", _large_open)
	(large.material as ShaderMaterial).set_shader_parameter("aspect", Vector2(large.size.x / maxf(large.size.y, 1.0), 1.0))
	for i in screens.size():
		_opens[i] = move_toward(_opens[i], 1.0, delta / Tunnel.OPEN_SECONDS)
		(screens[i].material as ShaderMaterial).set_shader_parameter("open", _opens[i])
		var size_now := screens[i].size
		(screens[i].material as ShaderMaterial).set_shader_parameter("aspect", Vector2(size_now.x / maxf(size_now.y, 1.0), 1.0))
	if _heard > 0.0:
		_heard = maxf(_heard - delta, 0.0)
		var sound := str((takes[chosen] as Dictionary).get("sound", "")) if chosen >= 0 and chosen < takes.size() else ""
		Game.hum.strain = Tunnel.strain_at(sound, HEARD_SECONDS - _heard) if _heard > 0.0 else 0.0


func _show(trouble := "") -> void:
	var of := "" if _made_of == "-" else _made_of
	for i in buttons.size():
		var told := TunnelTake.told({"tunnel_take": takes[i]}) if i < takes.size() else ""
		buttons[i].disabled = i >= takes.size()
		screens[i].visible = i < takes.size()  # (a blank tile till its take's made)
		buttons[i].text = "" if i < takes.size() else ("Making…" if _asking else "")
		buttons[i].set_pressed_no_signal(i == chosen)
		buttons[i].modulate = Color.WHITE if chosen < 0 or i == chosen else Color(0.6, 0.6, 0.6)
		var reading := str((takes[i] as Dictionary).get("reading", "")) if i < takes.size() else ""
		var settings := told.left(1).to_upper() + told.substr(1)
		saids[i].text = (reading if reading != "" else settings) if i < takes.size() else ""  # (how it shows the captain's words, in the storyteller's line; its settings on hover)
		saids[i].add_theme_color_override("font_color", Style.ACCENT if i == chosen else Style.MUTED)
		for part: Control in [buttons[i], saids[i]]:
			if i >= takes.size():
				part.tooltip_text = ""
				continue
			Style.tip(part, "%s.\nShown on a plain wormhole: each one you fly through has its own colours and ways under this." % settings, "Take %d" % (i + 1))
	others.disabled = _asking or _made_of == "-"
	if trouble != "":
		note.text = trouble
	elif _asking:
		note.text = "Making five takes on \"%s\"…" % of
	elif takes.is_empty():
		note.text = "Five takes on what you wrote about its wormholes are made here."
	elif chosen >= 0:
		var its := TunnelTake.told({"tunnel_take": takes[chosen]})
		var whose := "from \"%s\"" % of if of != "" else "one of the yard's own five, as you wrote nothing about its wormholes"
		note.text = "Take %d is your ship's, %s: %s. Every wormhole opens and runs this way for it, over its own colours. Pick another to change it." % [chosen + 1, whose, its]
	elif of == "":
		note.text = "You wrote nothing about its wormholes, so these five are the yard's own. Pick one, or write a Wormhole effect and come back."
	else:
		note.text = "Five takes on \"%s\": each says how it shows your words; hover for its settings. Pick one to see it open again and hear its hum." % of
