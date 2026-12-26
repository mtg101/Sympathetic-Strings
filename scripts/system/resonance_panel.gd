extends Control
## Picking a resonance (concept: "Resonances"): a system put right leaves something ringing in the ship, the
## captain's pick of three (resonance.gd: code's ingredients, the storyteller's words). Over the system like the
## maps. The three offers are cards side by side, as a roguelike deals them (Russell, 25 Dec 2026): on each, the
## gift, "but", its cost, and at the foot what of this system it's made from. With the ship full
## (six), picking one asks which earned one to let go, or to leave the new one behind. Later (Esc) closes it
## with nothing picked: it's still owed, and the Resonance button opens it again.

signal closed  ## Later pressed: nothing picked yet
signal picked(resonance: Dictionary)  ## one's in the ship now
signal left_behind  ## the captain took none

const Style = preload("res://scripts/ui/style.gd")
const Resonance = preload("res://scripts/galaxy/resonance.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")

const WIDTH := 900.0
## An offer's card, and the gap between cards (three across the page).
const CARD := Vector2(288, 400)
## A card's width when a found system offers five.
const FOUND_CARD := 236.0
const GAP := 18
const COST_COLOUR := Color(0.93, 0.62, 0.45)

## The offers' buttons, in order, and (the ship full, one chosen) the earned ones' Let go buttons.
var cards: Array[Button] = []
var let_go: Array[Button] = []
var later: Button
var _card_width := CARD.x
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
		var found := offered.size() > Resonance.OFFERS  # (a found system: five to pick from, narrower cards on a wider page)
		_card_width = FOUND_CARD if found else CARD.x
		_column.custom_minimum_size.x = offered.size() * _card_width + (offered.size() - 1) * GAP if found else WIDTH
		var pick_of := "Found through a Resonance wormhole, it offers more: pick one of five" if found else "Pick one of three"
		_say("Its music whole again, it leaves a resonance ringing in the hull. %s: each a gift, and what it costs." % pick_of, 16, Style.MUTED)
		var row := HBoxContainer.new()
		row.name = "Offers"
		row.add_theme_constant_override("separation", GAP)
		_column.add_child(row)
		for i in offered.size():
			var card := _offer_card(offered[i])
			card.name = "Offer%d" % (i + 1)
			card.pressed.connect(_choose.bind(i))
			row.add_child(card)
			cards.append(card)
	else:
		var wanted := ShipSheet.resonance_words(offered[_chosen]).get_slice(", but ", 0)
		_say("Your ship carries six already. To take \"%s\", let one go (never your keynote):" % wanted, 16, Style.MUTED)
		var earned := ShipSheet.resonances(ship)
		for i in earned.size():
			var has := ShipSheet.resonance_words(earned[i])
			var card := _card(has, "From %s. Let it go." % earned[i].get("from", "an earlier system"))
			card.name = "LetGo%d" % (i + 1)
			card.pressed.connect(_take.bind(_chosen, i))
			let_go.append(card)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	_column.add_child(foot)
	if _chosen >= 0:
		var back := Style.button("Back to the offers", 17, 200)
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


## An offer as a card to pick: the gift at the top, "but", its cost, and at the foot what it's made from. The whole
## card's the button; its words sit on it and let clicks through.
func _offer_card(offer: Dictionary) -> Button:
	var card := Button.new()
	card.custom_minimum_size = Vector2(_card_width, CARD.y)
	card.clip_contents = true
	var edge := MarginContainer.new()
	edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "top", "right", "bottom"]:
		edge.add_theme_constant_override("margin_" + side, 18)
	card.add_child(edge)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.add_child(column)
	var what := str(offer.get("what", ""))
	var cost := str(offer.get("cost", ""))
	var called := str(offer.get("name", ""))
	var parts := [["Name", called, 22, Style.ACCENT], ["Gift", what, 18, Style.WORDS],
		["But", "but" if cost != "" else "", 14, Style.MUTED], ["Cost", cost, 18, COST_COLOUR],
		["From", "From %s." % " and ".join(offer.get("from", [])), 13, Style.MUTED]]
	for each: Array in parts:
		var said := Style.label(str(each[1]), int(each[2]), each[3])
		said.name = str(each[0])
		said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		said.custom_minimum_size = Vector2(_card_width - 36, 0)
		said.mouse_filter = Control.MOUSE_FILTER_IGNORE
		said.visible = str(each[1]) != ""
		if each[0] == "From":  # (at the foot, whatever the words above take)
			said.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
		column.add_child(said)
	# (as tall as its words need: a long gift, cost and "From" together never run off its foot)
	edge.minimum_size_changed.connect(func() -> void: card.custom_minimum_size.y = maxf(CARD.y, edge.get_combined_minimum_size().y))
	Style.tip(card, "Pick this one: it goes into your ship, with its cost, for the rest of the journey.", "A resonance")
	return card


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
