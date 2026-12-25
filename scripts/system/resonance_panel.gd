extends Control
## Picking a resonance (concept: "Resonances"): a system put right leaves something ringing in the ship, the
## captain's pick of three (resonance.gd: code's ingredients, the storyteller's words). Over the system like the
## maps. Each offer is a card: what it is, its cost, and what of this system it's made from. With the ship full
## (six), picking one asks which earned one to let go, or to leave the new one behind. Later (Esc) closes it
## with nothing picked: it's still owed, and the Resonance button opens it again.

signal closed  ## Later pressed: nothing picked yet
signal picked(resonance: Dictionary)  ## one's in the ship now
signal left_behind  ## the captain took none

const Style = preload("res://scripts/ui/style.gd")
const Resonance = preload("res://scripts/galaxy/resonance.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")

const WIDTH := 900.0

## The offers' buttons, in order, and (the ship full, one chosen) the earned ones' Let go buttons.
var cards: Array[Button] = []
var let_go: Array[Button] = []
var later: Button
var _column: VBoxContainer
var _game := {}
var _system := {}
var _chosen := -1


func _ready() -> void:
	name = "ResonancePanel"
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.015, 0.04, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var middle := CenterContainer.new()
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(middle)
	var panel := Style.panel(26)
	middle.add_child(panel)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 10)
	_column.custom_minimum_size = Vector2(WIDTH, 0)
	panel.add_child(_column)


## Fills the page with the system's three offers for the game's ship.
func show_offers(game: Dictionary, sys: Dictionary) -> void:
	_game = game
	_system = sys
	_chosen = -1
	if Resonance.owed(sys):  # (kept as shown, so the one taken is the one read, whatever's worded after)
		sys["offers"] = Resonance.offers(sys, int(game.get("galaxy", {}).get("seed", 0)))
	_fill()


func _fill() -> void:
	for child in _column.get_children():
		_column.remove_child(child)
		child.queue_free()
	cards.clear()
	let_go.clear()
	var ship: Dictionary = _game.get("ship", {})
	var offered := Resonance.offers(_system, int(_game.get("galaxy", {}).get("seed", 0)))
	Style.tip(_say("Something of %s stays with your ship" % _system.get("name", "this system"), 26, Style.ACCENT), ShipSheet.RESONANCE_HELP, "Resonances")
	if _chosen < 0:
		_say("Its music whole again, it leaves a resonance ringing in the hull. Pick one of three: each a gift, and what it costs.", 16, Style.MUTED)
		for i in offered.size():
			var card := _card(ShipSheet.double_edged(str(offered[i]["what"]), str(offered[i]["cost"])), "From %s." % " and ".join(offered[i].get("from", [])))
			card.name = "Offer%d" % (i + 1)
			card.pressed.connect(_choose.bind(i))
			cards.append(card)
	else:
		_say("Your ship carries six already. To take \"%s\", let one go (never your keynote):" % offered[_chosen]["what"], 16, Style.MUTED)
		var earned := ShipSheet.resonances(ship)
		for i in earned.size():
			var has := ShipSheet.double_edged(str(earned[i].get("what", "")), str(earned[i].get("cost", "")))
			var card := _card(has, "From %s. Let it go." % earned[i].get("from", "an earlier system"))
			card.name = "LetGo%d" % (i + 1)
			card.pressed.connect(_take.bind(_chosen, i))
			let_go.append(card)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	_column.add_child(foot)
	if _chosen >= 0:
		var back := Style.button("Back to the three", 17, 200)
		back.pressed.connect(func() -> void:
			_chosen = -1
			_fill())
		foot.add_child(back)
	var none := Style.button("Leave it behind", 17, 200)
	none.name = "LeaveBehind"
	Style.tip(none, "Take none of them. This system offers nothing more.", "Leave it behind")
	none.pressed.connect(func() -> void:
		Resonance.leave(_system)
		left_behind.emit())
	foot.add_child(none)
	later = Style.button("Later  (Esc)", 17, 170)
	later.name = "Later"
	later.pressed.connect(closed.emit)
	foot.add_child(later)


## An offer picked: taken at once, or, the ship full, the earned ones shown to let one go.
func _choose(index: int) -> void:
	if Resonance.full(_game.get("ship", {})):
		_chosen = index
		_fill()
	else:
		_take(index, -1)


func _take(index: int, gone: int) -> void:
	var ship: Dictionary = _game.get("ship", {})
	if Resonance.pick(ship, _system, int(_game.get("galaxy", {}).get("seed", 0)), index, gone):
		_game["ship"] = ship
		picked.emit(ShipSheet.resonances(ship)[-1])


func _say(words: String, font_size: int, colour: Color) -> Label:
	var said := Style.label(words, font_size, colour)
	said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	said.custom_minimum_size = Vector2(WIDTH, 0)
	_column.add_child(said)
	return said


## A card: a wide button with the resonance in words, what it's made from on hover and under it.
func _card(words: String, under: String) -> Button:
	var card := Style.button(words, 18, WIDTH)
	card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.custom_minimum_size = Vector2(WIDTH, 64)
	Style.tip(card, under, "Made from")
	_column.add_child(card)
	_say(under, 14, Style.MUTED)
	return card
