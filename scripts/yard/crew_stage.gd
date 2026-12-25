extends VBoxContainer
# gdlint: disable=max-line-length
## The yard's crew step (concept: "The ship's channel"; Russell, 25 Dec 2026: a step of crafting the ship), last
## in the builder strip: the three heads of department who'll talk on the ship's channel, a card each: their
## department (code's), and their name and a line about them, which the words model writes and the player can
## type over, or ask for someone new, one at a time (golden rule 1: one ask at a time here). Made when the step
## is opened, and afresh only if the ship's words have changed since; placeholders while they're made, never a
## blank (rule 2); known by their departments with no words model. "None" on the Crew line: nobody, no ask.
## Nothing made here, a launched ship gets its crew as it flies (chatterer.gd).

const Style = preload("res://scripts/ui/style.gd")
const Crew = preload("res://scripts/crew/crew.gd")

## Gives the ship as written so far: {name, description, sheet: {crew}} (the yard's fields).
var ship_for: Callable = func() -> Dictionary: return {}
## The people, a card each ([] none made, or nobody aboard).
var people: Array = []
## Each card's parts, in order: {dept: Label, name: LineEdit, about: LineEdit, again: Button}.
var cards: Array = []
var note: Label
var _made_of := "-"  # the words the crew were made from ("-" none asked for)
var _by_hand := false  # the captain has typed over a name or a line: the crew are kept as they are
var _asking := false
var _agains := 0
var _set := 0


func _init() -> void:
	name = "CrewStage"
	add_theme_constant_override("separation", 8)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	for i in Crew.COUNT:
		var box := Style.panel(10)
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(box)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 4)
		box.add_child(column)
		var dept := Style.label("", 13, Style.ACCENT)
		dept.autowrap_mode = TextServer.AUTOWRAP_OFF
		column.add_child(dept)
		var named := LineEdit.new()
		named.name = "CrewName_%d" % (i + 1)
		named.max_length = Crew.NAME_LIMIT
		named.placeholder_text = "Their name"
		Style.field_look(named)
		named.text_changed.connect(func(text: String) -> void: _typed(i, "name", text))
		column.add_child(named)
		var about := LineEdit.new()
		about.name = "CrewAbout_%d" % (i + 1)
		about.max_length = Crew.ABOUT_LIMIT
		about.placeholder_text = "A line about them"
		Style.field_look(about)
		about.text_changed.connect(func(text: String) -> void: _typed(i, "about", text))
		column.add_child(about)
		var again := Style.button("Someone else", 13)
		again.name = "CrewAgain_%d" % (i + 1)
		again.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		Style.tip(again, "Ask for someone new to head this department. Or just type over the name and the line.")
		again.pressed.connect(ask_again.bind(i))
		column.add_child(again)
		cards.append({"dept": dept, "name": named, "about": about, "again": again})
	note = Style.label("", 14, Style.MUTED)
	note.name = "CrewNote"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(note)
	_show()


## What the crew are made from: the ship's name, description and Crew line.
static func words(ship: Dictionary) -> String:
	return "%s\n%s\n%s" % [ship.get("name", ""), ship.get("description", ""), Crew.line(ship)]


## Whether a crew made here is this ship's: made (or nobody, as written), for the words as they stand now.
func made() -> bool:
	if _asking:
		return false
	if _by_hand and not people.is_empty() and not Crew.nobody(ship_for.call()):
		return true  # (typed over by the captain: theirs whatever the ship's other words become, rule 4)
	return _made_of == words(ship_for.call()) and (not people.is_empty() or Crew.nobody(ship_for.call()))


## The crew to go with the ship (made() first): each as typed, a name left empty known by its department.
func crew() -> Array:
	return people.map(func(card: Dictionary) -> Dictionary:
		var kept: Dictionary = card.duplicate()
		if str(kept["name"]).strip_edges() == "":
			kept["name"] = Crew.plain_name(kept)
		return kept)


func busy() -> bool:
	return _asking


## The step opened: the crew made, the first time and whenever the ship's words have changed since.
func open() -> void:
	var ship: Dictionary = ship_for.call()
	var of := words(ship)
	if _asking or of == _made_of:
		return
	if _by_hand and not people.is_empty() and not Crew.nobody(ship):
		_made_of = of  # (the captain's own crew are kept, not made afresh from the changed words: rule 4)
		return
	_set += 1
	var this_set := _set
	_made_of = of
	people = []
	_by_hand = false
	if Crew.nobody(ship):
		_show()
		return
	var rolled := Crew.rolled(Crew.seed_of(ship))
	_asking = true
	_show(rolled)
	var q := Crew.question(ship, rolled)
	var reply: Dictionary = await Game.makers.ask("crew", q["messages"], q["schema"])
	if this_set != _set or not is_inside_tree():
		return
	_asking = false
	people = Crew.read(ship, rolled, reply["data"]) if reply["ok"] else []
	if people.is_empty() and str(reply["error"]) in [Game.makers.FULL, Game.makers.Words.STOPPED]:
		_made_of = "-"  # (stopped for something else: made when the step's next opened)
	elif people.is_empty():
		people = Crew.plain(rolled)  # (no storyteller, or its answer no use: by their departments, yours to name)
	_show()


## Someone new asked for in card i's place: its manner and thing rolled afresh, named by the words model.
func ask_again(i: int) -> void:
	if _asking or i < 0 or i >= people.size():
		return
	var ship: Dictionary = ship_for.call()
	_agains += 1
	var next := Crew.rerolled(people[i], Crew.seed_of(ship), _agains)
	var this_set := _set
	_asking = true
	_show([], i)
	var q := Crew.again_question(ship, people, next)
	var reply: Dictionary = await Game.makers.ask("crew member", q["messages"], q["schema"])
	if this_set != _set or not is_inside_tree():
		return
	_asking = false
	var read := Crew.read_again(people, next, reply["data"]) if reply["ok"] else {}
	if not read.is_empty():
		people[i] = read
	_show([], -1, "" if not read.is_empty() else "Nobody new could be found just now. Type over the name and the line if you like.")


func _typed(i: int, what: String, text: String) -> void:
	if i < people.size():
		people[i][what] = text.strip_edges()
		_by_hand = true
		for part: String in ["dept", "name", "about"]:
			Style.tip(cards[i][part], Crew.details(people[i]), str(people[i]["name"]) if str(people[i]["name"]) != "" else Crew.plain_name(people[i]))


## The cards as they stand. finding: the rolled cards being named (placeholders); one: the card being asked again.
func _show(finding: Array = [], one := -1, trouble := "") -> void:
	var nobody := Crew.nobody(ship_for.call()) and people.is_empty() and finding.is_empty()
	for i in cards.size():
		var card: Dictionary = cards[i]
		var person: Dictionary = people[i] if i < people.size() else (finding[i] if i < finding.size() else {})
		var waiting := (not finding.is_empty()) or i == one
		(card["dept"] as Label).text = ("Head of %s" % person["dept"]).to_upper() if person.has("dept") and finding.is_empty() else "HEAD OF DEPARTMENT"
		for part: String in ["name", "about"]:
			var field: LineEdit = card[part]
			field.editable = not waiting and i < people.size()
			if not field.has_focus() or waiting:
				field.text = "Finding someone…" if waiting and part == "name" else ("" if waiting else str(person.get(part, "")))
		for part: String in ["dept", "name", "about"]:  # (who they are in full, on hover, while choosing: Russell, 25 Dec)
			if i < people.size() and not waiting:
				Style.tip(card[part], Crew.details(person), str(person["name"]) if str(person["name"]) != "" else Crew.plain_name(person))
			else:
				(card[part] as Control).tooltip_text = ""
		(card["again"] as Button).disabled = _asking or i >= people.size()
		((card["dept"] as Label).get_parent().get_parent() as Control).modulate.a = 0.35 if nobody else 1.0
	if trouble != "":
		note.text = trouble
	elif nobody:
		note.text = "Nobody aboard but the ship itself, as you wrote on the Crew line: only it will talk to you."
	elif not finding.is_empty():
		note.text = "Finding your three heads of department…"
	elif people.is_empty():
		note.text = "Your ship's three heads of department are found here: they talk on the ship's channel as you fly."
	else:
		note.text = "They'll talk on the ship's channel as you fly, with the ship itself. Type over a name or a line, or ask for someone else."
