extends Control
## Dealing with the trouble at the place the ship's at (T, or the Deal with it button; situation.gd), in three
## parts (Russell, 25 Dec 2026): on the left what the captain can use (the ship, its keynote and resonances); in
## the middle the talk: what's wrong here, each try and how it went, a box for the next; on the right how it's
## going (the music's parts, how near this place is to put right, the tries). The odds are a hover on each try. Each try: the
## words model judges it, code rolls the outcome and any cost (trouble.gd), the words model tells it; kept and
## saved as it comes. The ship's thinking shows while it's asked, never a blank (rule 2). Over the system like
## the maps; Back or Esc closes it, and a try under way carries on and is kept.

signal closed  ## Back pressed
signal part_changed(part: Dictionary)  ## a try's kept: the part's state may have changed (lost, back, sour)

const Style = preload("res://scripts/ui/style.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const Situation = preload("res://scripts/galaxy/situation.gd")
const RunLog = preload("res://scripts/util/run_log.gd")

const WIDTH := 620.0
const SIDE := 250.0  # each side panel's width
const TALK := 400.0  # the talk's height
const BUBBLE := 500.0  # the widest a speech bubble's words get
## How each mark's shown, and what code's roll is called.
const FIT_COLOURS := {"good": Color(0.55, 0.85, 0.55), "fair": Color(0.85, 0.8, 0.5), "poor": Color(0.85, 0.5, 0.45)}
const OUTCOME_COLOURS := {"works": Color(0.5, 0.88, 0.55), "works at a cost": Color(0.95, 0.78, 0.4), "goes wrong": Color(0.95, 0.5, 0.45)}
const ROLLED := {"works": "it helped", "works at a cost": "it helped, at a cost", "goes wrong": "it went wrong"}

var game := {}
var system := {}
var place_id := ""
var back: Button
## The header: a small line over the title (where, and what's held here), the trouble's own title, what's wrong.
var kicker: Label
var title: Label
## What must be done here to put it right, a line (the words model's, on what code rolled at fault).
var goal: Label
var wrong: Label
## What the captain can use: the ship's words, keynote and resonances (as they're told to the judge).
var ship_box: VBoxContainer
## How it's going: the music's parts, the tries here, the odds, the costs.
var dash: VBoxContainer
var tries: VBoxContainer
var thinking: Label
var box: LineEdit
var try_button: Button
var _scroll: ScrollContainer
var _busy := false


func _ready() -> void:
	name = "SituationPanel"
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.015, 0.04, 0.8)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var middle := CenterContainer.new()
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(middle)
	var whole := VBoxContainer.new()  # (the header across the top, the three parts under it)
	whole.name = "Whole"
	whole.add_theme_constant_override("separation", 12)
	middle.add_child(whole)

	var header := Style.panel(18)
	whole.add_child(header)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	header.add_child(top)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 2)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(names)
	kicker = _head("")
	kicker.name = "Kicker"
	names.add_child(kicker)
	title = Style.label("", 34, Style.ACCENT)
	title.name = "SituationTitle"
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	names.add_child(title)
	wrong = Style.label("", 17, Style.WORDS)
	wrong.name = "Wrong"
	wrong.custom_minimum_size = Vector2(WIDTH + SIDE, 0)
	goal = Style.label("", 19, Style.ACCENT)
	goal.name = "Goal"
	goal.custom_minimum_size = Vector2(WIDTH + SIDE, 0)
	names.add_child(goal)
	names.add_child(wrong)
	back = Style.button("Back  (Esc)", 18, 170)
	back.name = "Back"
	back.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	back.pressed.connect(closed.emit)
	top.add_child(back)

	var across := HBoxContainer.new()  # (what you can use | the talk | how it's going)
	across.add_theme_constant_override("separation", 12)
	whole.add_child(across)
	var left := Style.panel(16)
	across.add_child(left)
	ship_box = VBoxContainer.new()
	ship_box.name = "YourShip"
	ship_box.add_theme_constant_override("separation", 8)
	ship_box.custom_minimum_size = Vector2(SIDE, 0)
	left.add_child(ship_box)

	var panel := Style.panel(18)
	across.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	column.custom_minimum_size = Vector2(WIDTH, 0)
	panel.add_child(column)
	_scroll = ScrollContainer.new()
	_scroll.custom_minimum_size = Vector2(WIDTH, TALK)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	tries = VBoxContainer.new()
	tries.name = "Tries"
	tries.add_theme_constant_override("separation", 10)
	tries.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(tries)
	# (the talk's length is only known once its wrapped words are laid out, a frame or two after they're added:
	# whenever it changes, the newest is brought into view)
	_scroll.get_v_scroll_bar().changed.connect(_to_the_end)
	thinking = Style.label("", 16, Style.MUTED)
	thinking.name = "Thinking"
	column.add_child(thinking)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	column.add_child(row)
	box = LineEdit.new()
	box.name = "Box"
	box.placeholder_text = "What do you try?"
	box.max_length = Situation.TRY_LIMIT
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_font_size_override("font_size", 18)
	box.text_submitted.connect(func(_said: String) -> void: try_it(box.text))
	row.add_child(box)
	try_button = Style.button("Try it", 18, 120)
	try_button.name = "Try"
	try_button.pressed.connect(func() -> void: try_it(box.text))
	row.add_child(try_button)

	var right := Style.panel(16)
	across.add_child(right)
	dash = VBoxContainer.new()
	dash.name = "Dashboard"
	dash.add_theme_constant_override("separation", 8)
	dash.custom_minimum_size = Vector2(SIDE, 0)
	right.add_child(dash)


## Fills the panel for the place the ship's at (place_id in sys) in the journey game.
func show_situation(in_game: Dictionary, sys: Dictionary, id: String) -> void:
	game = in_game
	system = sys
	place_id = id
	var p := Galaxy.place(sys, id)
	var part := Trouble.part_at(sys, id)
	var named := SystemWords.look(sys, "title:" + id)
	title.text = named if named != "" else "Trouble at %s" % p.get("name", id)
	kicker.text = ("%s  ·  %s  ·  holds %s" % [sys["name"], p.get("name", id), Trouble.PART_NAMES.get(str(part.get("part", "")), "a lost part")]).to_upper()
	var said := SystemWords.look(sys, "wrong:" + id)
	wrong.text = said if said != "" else "Something's wrong here. What it is is still being written."
	var aim := SystemWords.look(sys, "goal:" + id)
	goal.text = "Goal:  %s" % aim.trim_suffix(".") if aim != "" else ""
	goal.visible = aim != ""
	_show_ship(in_game.get("ship", {}))
	_refresh()
	if visible and not _busy:
		box.grab_focus.call_deferred()


## The left side: what the captain can use: the ship's own words, its keynote and resonances (as the judge is told).
func _show_ship(ship: Dictionary) -> void:
	for child in ship_box.get_children():
		child.queue_free()
	var called := str(ship.get("name", "")).strip_edges()
	ship_box.add_child(_head("What you can use"))
	ship_box.add_child(_side(called if called != "" else "Your ship", 18, Style.ACCENT))
	var own := str(ship.get("description", "")).strip_edges()
	if own != "":
		ship_box.add_child(_side(own, 14, Style.MUTED))
	var have := Situation.strengths(ship)
	if not have.any(func(each: Array) -> bool: return each[0] == "Resonance"):
		have.append(["Resonance", "none yet (each system put right leaves one)"])
	for each in have:
		ship_box.add_child(_head(str(each[0])))
		ship_box.add_child(_side(str(each[1]), 15, Style.MUTED if str(each[1]).begins_with("none") else Style.WORDS))
	var seen := SystemWords.look(system, place_id)
	if seen != "":
		ship_box.add_child(_head("This place"))
		ship_box.add_child(_side(seen, 14, Style.MUTED))


## The right side: how it's going: the music's three parts, how near this place is to put right, the tries here.
func _show_dash() -> void:
	for child in dash.get_children():
		child.queue_free()
	dash.add_child(_head("The music"))
	for each in system.get("trouble", {}).get("parts", []):
		var state := str(each["state"])
		var where := str(Galaxy.place(system, str(each["at"])).get("name", "")) if str(each["at"]) != "" else ""
		var said := "heard" if where == "" else ("back" if state == "back" else ("back, sour" if state == "sour" else "lost"))
		var here := "  (here)" if str(each["at"]) == place_id else ("" if where == "" else "  (%s)" % where)
		var colour := Style.ACCENT if state == "back" else (FIT_COLOURS["poor"] if state == "sour" else Style.MUTED)
		dash.add_child(_side("%s  %s: %s%s" % ["━━" if state != "lost" else "┄┄", str(each["part"]).capitalize(), said, here], 15, colour))
	var part := Trouble.part_at(system, place_id)
	var made: Array = part.get("tries", [])
	var helped := Trouble.steps(part)
	dash.add_child(_head("Putting it right here"))
	dash.add_child(_bar("Progress", Trouble.STEPS, func(i: int) -> Color: return OUTCOME_COLOURS["works"] if i < helped else Color(Style.MUTED, 0.25), 74))
	var done := str(part.get("state", "")) != "lost"
	dash.add_child(_side("Its part is back." if done else "%d of %d: each try that helps brings it nearer." % [helped, Trouble.STEPS], 14, Style.MUTED))
	dash.add_child(_head("Tries here"))
	dash.add_child(_bar("Pips", Trouble.MOST_TRIES, func(i: int) -> Color:
		return OUTCOME_COLOURS.get(str(made[i]["outcome"]), Style.MUTED) if i < made.size() else Color(Style.MUTED, 0.25), 34))
	var left: int = Trouble.MOST_TRIES - made.size()
	if not done:
		dash.add_child(_side("%d of %d left; after the last, its part comes back sour." % [left, Trouble.MOST_TRIES], 14, Style.MUTED))
	for key: String in ["works", "works at a cost", "goes wrong"]:
		dash.add_child(_side("■ " + str(ROLLED[key]), 13, OUTCOME_COLOURS[key]))


## A row of n blocks, each coloured by colour_of(i).
func _bar(called: String, n: int, colour_of: Callable, width: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = called
	row.add_theme_constant_override("separation", 6)
	for i in n:
		var block := ColorRect.new()
		block.custom_minimum_size = Vector2(width, 10)
		block.color = colour_of.call(i)
		row.add_child(block)
	return row


func _head(text: String) -> Label:
	var made := Style.label(text.to_upper(), 12, Style.COOL)
	made.autowrap_mode = TextServer.AUTOWRAP_OFF
	return made


func _side(text: String, font_size: int, colour: Color) -> Label:
	var made := Style.label(text, font_size, colour)
	made.custom_minimum_size = Vector2(SIDE, 0)
	return made


## Tries what the captain typed: judged, rolled, told, kept. Does nothing while one's under way or nothing's typed.
func try_it(attempt: String) -> void:
	attempt = attempt.strip_edges().left(Situation.TRY_LIMIT)
	var part := Trouble.part_at(system, place_id)
	if attempt == "" or _busy or str(part.get("state", "")) != "lost":
		return
	_busy = true
	box.text = ""
	var sys := system
	var id := place_id
	var ship: Dictionary = game.get("ship", {})
	_refresh(attempt)
	thinking.text = "The ship weighs it up…"
	var q := Situation.judge(ship, sys, id, attempt)
	var judged: Dictionary = await Game.makers.ask("situation judge", q["messages"], q["schema"])
	var fit: Array = Situation.fit_of(judged.get("data", null))
	var rolled := Trouble.outcome(int(game["galaxy"]["seed"]), sys, part, str(fit[0]))
	var kept := rolled  # (code's roll, as it's kept; the telling's "sour" on a last try that leaves it not right)
	var put_right := rolled != "goes wrong" and Trouble.steps(part) + 1 >= Trouble.STEPS
	if not put_right and part["tries"].size() + 1 >= Trouble.MOST_TRIES:
		rolled = "sour"
	if rolled == "sour" and kept == "works":
		kept = "works at a cost"  # (a sour end always costs)
	var paid := {} if rolled == "works" else Trouble.cost(int(game["galaxy"]["seed"]), sys, part)
	thinking.text = "…and it happens."
	var after := Trouble.steps(part) + (0 if kept == "goes wrong" else 1)
	q = Situation.tell(ship, sys, id, attempt, rolled, paid, put_right, fit, Trouble.STEPS - after)
	var told: Dictionary = await Game.makers.ask("situation tell", q["messages"], q["schema"])
	var telling := Situation.telling_of(told.get("data", null))
	if telling == "":
		telling = Situation.said_plainly(rolled, paid, put_right)
	var state := Trouble.keep(part, attempt, str(fit[0]), kept, paid, telling, str(fit[1]))
	RunLog.write("situation_try", {"system": sys["id"], "at": id, "attempt": attempt, "fit": fit[0], "why": fit[1], "outcome": rolled,
		"cost": paid, "state": state})
	Game.save()
	_busy = false
	thinking.text = ""
	part_changed.emit(part)
	if sys == system and id == place_id:
		_refresh()
		if visible and state == "lost":
			box.grab_focus.call_deferred()


## Whether a try's being judged or told now.
func busy() -> bool:
	return _busy


## The talk scrolled to its newest words.
func _to_the_end() -> void:
	_scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)


func _refresh(pending := "") -> void:
	_show_dash()
	for child in tries.get_children():
		tries.remove_child(child)  # (out at once: left in till freed, the old talk's height was measured with the new)
		child.queue_free()
	var part := Trouble.part_at(system, place_id)
	for t in part.get("tries", []):
		_add_try(t)
	if pending != "":
		_add_try({"attempt": pending})
	elif part.get("tries", []).is_empty():
		tries.add_child(Style.label("Nothing tried yet. Say what you do: your ship's own nature counts for a lot.", 16, Style.MUTED))
	var state := str(part.get("state", ""))
	var done := state != "lost"
	box.editable = not done and not _busy
	try_button.disabled = done or _busy
	box.visible = not done
	try_button.visible = not done
	var left: int = Trouble.MOST_TRIES - (part.get("tries", []) as Array).size()
	box.placeholder_text = "What do you try?  (%d %s left here)" % [left, "try" if left == 1 else "tries"]
	if done:
		var which := str(Trouble.PART_NAMES.get(str(part.get("part", "")), "its part"))
		var line := Style.label("%s is back%s." % [which.left(1).to_upper() + which.substr(1), ", but sour" if state == "sour" else ""], 18, Style.ACCENT)
		tries.add_child(line)
	_to_the_end()


## One try, as two bubbles: the captain's words on the right; on the left how it went, in its outcome's colour (its
## heading, the telling, the judge's mark and why under it, any cost), the mark's odds on hover.
func _add_try(t: Dictionary) -> void:
	tries.add_child(_bubble([Style.label(str(t["attempt"]), 17, Style.ACCENT)], Style.ACCENT, true))
	if str(t.get("told", "")) == "":
		return
	var outcome := str(t.get("outcome", ""))
	var colour: Color = OUTCOME_COLOURS.get(outcome, Style.WORDS)
	var went := Style.label(str(ROLLED.get(outcome, "")).to_upper(), 12, colour)
	went.name = "Went"
	var lines: Array = [went, Style.label(str(t["told"]), 17, Style.WORDS.lerp(colour, 0.35))]
	var fit := str(t.get("fit", "fair"))
	var why := str(t.get("why", ""))
	var judged := Style.label("Judged %s%s" % [fit, ": " + why if why != "" else ""], 13, FIT_COLOURS.get(fit, Style.MUTED))
	judged.name = "Judged"
	lines.append(judged)
	var paid: Dictionary = t.get("cost", {})
	if not paid.is_empty():
		lines.append(Style.label("Cost: %s, %s." % [paid["what"], paid["lasts"]], 13, Style.MUTED))
	var odds: Array = Trouble.ODDS.get(fit, Trouble.ODDS["fair"])
	var works := roundi(float(odds[0]) * 10)
	var costs := roundi(float(odds[1]) * 10)
	var bubble := _bubble(lines, colour, false)
	var odds_said := "A %s fit helps %d times in 10, helps at a cost %d in 10, goes wrong %d in 10." % [fit, works, costs, 10 - works - costs]
	odds_said += " The ship judges how well a try fits it and this place; the dice do the rest. Three tries that help put a place right."
	Style.tip(bubble, odds_said, "How it went")
	tries.add_child(bubble)


## A speech bubble holding lines, edged in colour: the captain's (mine) to the right, the reply to the left.
func _bubble(lines: Array, colour: Color, mine: bool) -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END if mine else BoxContainer.ALIGNMENT_BEGIN
	var bubble := PanelContainer.new()
	var look := StyleBoxFlat.new()
	look.bg_color = Color(colour, 0.1)
	look.border_color = Color(colour, 0.75)
	look.set_corner_radius_all(10)
	look.set_content_margin_all(10)
	if mine:
		look.border_width_right = 3
	else:
		look.border_width_left = 3
	bubble.add_theme_stylebox_override("panel", look)
	bubble.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(bubble)
	var inside := VBoxContainer.new()
	inside.add_theme_constant_override("separation", 4)
	bubble.add_child(inside)
	var longest := 0
	for line: Label in lines:
		longest = maxi(longest, line.text.length())
	for line: Label in lines:
		line.custom_minimum_size = Vector2(minf(BUBBLE, 60.0 + longest * 9.0), 0)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_child(line)
	return row
