extends RefCounted
## The storyteller chooses first, then the player tweaks (Russell, 26 Dec 2026: for every stage of the yard,
## even a colour): one small ask of the words model, to set a stage's controls from the ship's words, the
## controls greyed out till it answers (the asker greys them, on `changed`, while holding()), however long
## that takes (Russell, 26 Dec: let go after three seconds, they came free unset while the storyteller was
## still loading; crafting the ship may take its time, rule 2 as amended). Asked once for the same words, and
## again only if they've changed; never once the player's touched the stage (touched(): theirs, rule 4); one
## ask at a time (rule 1). With no answer the controls come free as they stood. The model only picks on
## code's own lists and dials (rule 3: the question's schema).

## The ask went out, or came back: time to grey the controls or free them.
signal changed

## The player's touched this stage's controls: theirs now.
var by_hand := false
## Being asked now.
var asking := false
## The words it was last set from ("-" never).
var set_of := "-"
var _runs := 0
var _used := false


## Whether the storyteller's choice stands (asked, answered with something of use, and not since changed by hand).
func chosen() -> bool:
	return _used and not by_hand and not asking


## Whether the controls are to be greyed out now: asked, and not yet answered.
func holding() -> bool:
	return asking


## The player's picked something here themselves.
func touched() -> void:
	by_hand = true


## Asks, unless there's nothing to go on (of ""), it's been asked for these words, or the player's touched
## it. question: {messages, schema}; use: called with the answer's data, true if it was any use. node: the
## asker (an answer after it's gone is dropped).
func open(node: Node, what: String, of: String, question: Dictionary, use: Callable) -> void:
	if asking or by_hand or of == set_of or of.strip_edges() == "":
		changed.emit()
		return
	set_of = of
	asking = true
	_used = false
	_runs += 1
	var run := _runs
	changed.emit()
	var reply: Dictionary = await Game.makers.ask(what, question["messages"], question["schema"])
	if run != _runs or not is_instance_valid(node) or not node.is_inside_tree():
		return
	asking = false
	if reply["ok"] and not by_hand:  # (not over what the player's picked meanwhile)
		_used = use.call(reply["data"])
	if not _used and str(reply["error"]) in [Game.makers.FULL, Game.makers.Words.STOPPED]:
		set_of = "-"  # (stopped for something else: asked when the stage is next opened)
	changed.emit()

