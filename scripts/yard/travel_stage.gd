extends VBoxContainer
# gdlint: disable=max-line-length
## The yard's Movement stage's second part (Russell, 26 Dec 2026: each ship's own way of travelling is another
## crafting step, five previews made from the ship's words), under the bob's sliders: TravelTake.VARIANTS
## takes on the captain's How it travels, by the Wormhole stage's pattern (tunnel_stage.gd): the words model
## reads the words once, code's dice vary what they leave open into five, and the words model writes a line
## for each on how it shows the words. Each tile is a small view of a stand-in ship flying that way, over
## and over: setting off, on its way, arriving. Picking one keeps it and lets its hum be heard for a few
## seconds. Asked for when the stage is opened, and afresh only if the words have changed since; "Five others"
## asks again (one ask at a time: rule 1). The tiles are blank, marked as being made, till the five are ready;
## the stage's other controls work meanwhile (rule 2). With no words written or no words model the five are
## code's own dice. Nothing picked, the ship flies as every ship does.

## A take's picked.
signal take_picked(take: Dictionary)

const Style = preload("res://scripts/ui/style.gd")
const TravelTake = preload("res://scripts/ship/travel_take.gd")
const TravelEffect = preload("res://scripts/ship/travel_effect.gd")

const TILE := Vector2(110, 60)  # the least a tile is: the five share the strip's width
const VIEW := Vector2i(320, 120)  # what each tile's small view is drawn at
const HEARD_SECONDS := 5.0  # how long a picked take's hum is heard
## A tile's loop: it sets off, flies this long, arrives, and waits the rest.
const LOOP_SECONDS := 5.0
const FLY_SECONDS := 3.4
const STAND_IN := 1.0  # the stand-in ship's length

## Gives the ship as written so far: {name, description, sheet: {travel}} (the yard's fields).
var ship_for: Callable = func() -> Dictionary: return {}
## The takes on offer, and which is picked (-1 none).
var takes: Array = []
var chosen := -1
var buttons: Array[Button] = []
var views: Array[SubViewport] = []
var effects: Array = []  # each tile's TravelEffect (null: none worn)
var saids: Array[Label] = []
var others: Button
var note: Label
var _stands: Array[Node3D] = []
var _made_of := "-"  # the words the takes were made from ("-" none asked for)
var _sets := 0
var _plain := {}
var _read := false
var _run := 0
var _asking := false
var _loop := 0.0
var _heard := 0.0
var _looked := -1  # the tile the pointer's on (-1 none: the picked one is shown)


func _init() -> void:
	name = "TravelStage"
	add_theme_constant_override("separation", 6)
	var heading := Style.label("How it travels: between places", 15)
	heading.name = "TravelHeading"
	add_child(heading)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	for i in TravelTake.VARIANTS:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation", 4)
		row.add_child(column)
		var button := Style.button("", 13)
		button.name = "Travel_%d" % (i + 1)
		button.toggle_mode = true
		button.custom_minimum_size = TILE
		button.clip_contents = true
		button.pressed.connect(pick.bind(i))
		button.mouse_entered.connect(func() -> void: _looked = i)
		button.mouse_exited.connect(func() -> void:
			if _looked == i:
				_looked = -1)
		column.add_child(button)
		var view := SubViewport.new()
		view.name = "View"
		view.size = VIEW
		view.own_world_3d = true
		view.transparent_bg = false
		view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
		button.add_child(view)
		var stand := _stand_in()
		view.add_child(stand)
		var camera := Camera3D.new()
		var from := Vector3(2.3, 0.9, 1.5)
		camera.transform = Transform3D(Basis.looking_at(Vector3(0.0, 0.0, 0.9) - from), from)
		var space := Environment.new()
		space.background_mode = Environment.BG_COLOR
		space.background_color = Color(0.02, 0.025, 0.05)
		camera.environment = space
		view.add_child(camera)
		var screen := TextureRect.new()
		screen.name = "Screen"
		screen.texture = view.get_texture()
		screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		screen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
		screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(screen)
		var said := Style.label("", 13, Style.MUTED)
		said.name = "TravelSaid_%d" % (i + 1)
		said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(said)
		buttons.append(button)
		views.append(view)
		_stands.append(stand)
		effects.append(null)
		saids.append(said)
	var under := HBoxContainer.new()
	under.add_theme_constant_override("separation", 12)
	add_child(under)
	others = Style.button("Five others", 14)
	others.name = "TravelOthers"
	Style.tip(others, "Five more takes on what you wrote about how it travels.")
	others.pressed.connect(again)
	under.add_child(others)
	note = Style.label("", 14, Style.MUTED)
	note.name = "TravelNote"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	under.add_child(note)
	_show()


## A plain dart, standing in for the ship on a tile (five copies of the ship's own model would be five models).
static func _stand_in() -> Node3D:
	var stand := Node3D.new()
	stand.name = "StandIn"
	var hull := MeshInstance3D.new()
	var dart := PrismMesh.new()
	dart.size = Vector3(STAND_IN * 0.5, STAND_IN, STAND_IN * 0.16)
	hull.mesh = dart
	hull.rotation = Vector3(-PI / 2.0, 0.0, 0.0)  # (its point forward: -Z)
	var metal := StandardMaterial3D.new()
	metal.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	metal.albedo_color = Color(0.55, 0.6, 0.68)
	hull.material_override = metal
	stand.add_child(hull)
	return stand


## The take to show on the player's own ship in the yard (Russell, 26 Dec: five small tiles are hard to tell
## apart): the one pointed at, else the one picked; {} with none, or while the stage isn't seen.
func shown() -> Dictionary:
	if not is_visible_in_tree():
		return {}
	var i := _looked if _looked >= 0 else chosen
	return takes[i] if i >= 0 and i < takes.size() else {}


## Where the tiles' loop is: 1 while they fly, 0 while they wait (the yard's ship keeps time with them).
func going() -> float:
	return 1.0 if _loop < FLY_SECONDS else 0.0


## Whether a take picked here is this ship's: picked, from the words as they stand now.
func made() -> bool:
	return chosen >= 0 and chosen < takes.size() and _made_of == TravelTake.words(ship_for.call())


## The picked take, to go with the ship (made() first).
func take() -> Dictionary:
	return (takes[chosen] as Dictionary).duplicate(true) if made() else {}


func busy() -> bool:
	return _asking


## Whether the ship's words have changed since the takes were made (made again when the stage is next opened).
func stale() -> bool:
	return _made_of != "-" and _made_of != TravelTake.words(ship_for.call())


## The stage opened: five takes on the ship's words, the first time and whenever those words have changed since.
func open() -> void:
	var of := TravelTake.words(ship_for.call())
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
	if TravelTake.words(ship_for.call()) != _made_of:
		await open()
		return
	_sets += 1
	await _ask()


## Picks a take: kept, and its hum heard for a few seconds.
func pick(i: int) -> void:
	if i < 0 or i >= takes.size():
		_show()
		return
	chosen = i
	_heard = HEARD_SECONDS
	_show()
	take_picked.emit(takes[i])


func _ask() -> void:
	var ship: Dictionary = ship_for.call()
	_run += 1
	var run := _run
	chosen = -1
	_hush()
	if TravelTake.words(ship) == "":  # (nothing to read: the yard's own five, at once)
		takes = TravelTake.variants(ship, {}, _sets)
		_asking = false  # (an ask for words since emptied is dropped: nothing's being made)
		chosen = 0  # (the first is picked for the player, as the first picture and hum are: Russell, 26 Dec)
		_dress()
		_show()
		return
	takes = []  # (blank tiles while they're made, as the pictures and hums are)
	_asking = true
	_dress()
	_show()
	var trouble := ""
	if not _read:  # (first the one plain reading: what the words settle, kept in all five)
		var one := TravelTake.question(ship)
		var first: Dictionary = await Game.makers.ask("travel take", one["messages"], one["schema"])
		if run != _run or not is_inside_tree():
			return
		if first["ok"]:
			_plain = TravelTake.read(ship, first["data"])
			_read = true
		elif str(first["error"]) in [Game.makers.FULL, Game.makers.Words.STOPPED]:
			trouble = "The storyteller was busy with something else: these five are the yard's own. Five others asks it again."
		else:
			trouble = "No storyteller to read your words just now: these five are the yard's own."
	var five := TravelTake.variants(ship, _plain, _sets)
	if _read:  # (then a line each, in the storyteller's words, on how it shows what was written)
		var q := TravelTake.readings_question(ship, five)
		var reply: Dictionary = await Game.makers.ask("travel readings", q["messages"], q["schema"])
		if run != _run or not is_inside_tree():
			return
		if reply["ok"]:
			TravelTake.apply_readings(five, reply["data"])
	takes = five
	_asking = false
	chosen = 0  # (the first is picked for the player, unheard: theirs to change)
	_dress()
	_show(trouble)


## Each tile's stand-in flying as its take has it (nothing on a tile with no take).
func _dress() -> void:
	for i in _stands.size():
		effects[i] = TravelEffect.on(_stands[i], takes[i] if i < takes.size() else {}, STAND_IN, true)
	_loop = 0.0


func _hush() -> void:
	if _heard > 0.0:
		_heard = 0.0
		Game.hum.strain = 0.0


## Leaving the yard (a launch) while a picked take's hum is still being heard: the hum's let go.
func _exit_tree() -> void:
	_hush()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		_hush()
		_looked = -1
		return
	var before := _loop
	_loop = fmod(_loop + delta, LOOP_SECONDS)
	var set_off := _loop < before or (before == 0.0 and delta > 0.0)
	var arrived := before < FLY_SECONDS and _loop >= FLY_SECONDS
	for each: Variant in effects:
		if each == null:
			continue
		var effect := each as TravelEffect
		effect.going = 1.0 if _loop < FLY_SECONDS else 0.0
		if set_off or arrived:
			effect.end()
	if _heard > 0.0:
		_heard = maxf(_heard - delta, 0.0)
		var its: Dictionary = takes[chosen] if chosen >= 0 and chosen < takes.size() else {}
		Game.hum.strain = TravelTake.strain(its, HEARD_SECONDS - _heard) if _heard > 0.0 else 0.0


func _show(trouble := "") -> void:
	var of := "" if _made_of == "-" else _made_of
	for i in buttons.size():
		var has := i < takes.size()
		var told := TravelTake.told({"travel_take": takes[i]}) if has else ""
		buttons[i].disabled = not has
		(buttons[i].get_node("Screen") as TextureRect).visible = has  # (a blank tile till its take's made)
		buttons[i].text = "" if has else ("Making…" if _asking else "")
		buttons[i].set_pressed_no_signal(i == chosen)
		buttons[i].modulate = Color.WHITE if chosen < 0 or i == chosen else Color(0.6, 0.6, 0.6)
		var reading := str((takes[i] as Dictionary).get("reading", "")) if has else ""
		var settings := told.left(1).to_upper() + told.substr(1)
		saids[i].text = (reading if reading != "" else settings) if has else ""
		saids[i].add_theme_color_override("font_color", Style.ACCENT if i == chosen else Style.MUTED)
		for part: Control in [buttons[i], saids[i]]:
			if not has:
				part.tooltip_text = ""
				continue
			Style.tip(part, "%s.\nPoint at it or pick it to see it on your own ship: it flies this way between a system's places." % settings, "Take %d" % (i + 1))
	others.disabled = _asking or _made_of == "-"
	if trouble != "":
		note.text = trouble
	elif _asking:
		note.text = "Making five takes on \"%s\"…" % of
	elif takes.is_empty():
		note.text = "Five takes on what you wrote about how it travels are made here."
	elif chosen >= 0:
		var whose := "from \"%s\"" % of if of != "" else "one of the yard's own five, as you wrote nothing about how it travels"
		note.text = "Take %d is your ship's, %s: %s. Pick another to change it." % [chosen + 1, whose, TravelTake.told({"travel_take": takes[chosen]})]
	elif of == "":
		note.text = "You wrote nothing about how it travels, so these five are the yard's own. Pick one, or write How it travels and come back."
	else:
		note.text = "Five takes on \"%s\": each says how it shows your words; hover for what's in it. Pick one to keep it and hear its hum." % of
