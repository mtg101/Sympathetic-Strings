extends Node
# gdlint: disable=max-line-length
## Keeps the ship's channel going (Game's child: Game.chatter; chatter.gd has what a burst is). Only ever when
## the card's free (golden rule 2: nothing the player's waiting for is ever behind the chatter): no maker
## working or waiting, the system writer and the ship works idle; and never queued: an ask that can't have the
## card at once isn't made. In order, when it's free: the crew named (once a journey); a burst about what's
## just happened (the latest fact only, dropped if the card's not free within FACT_KEEPS); READY everyday
## bursts made ahead and kept, for when the card isn't free (arriving, the jump: fill()); and one of those
## shown every EVERY seconds. A burst's messages come one at a time, GAP apart, as if typed. With no words
## model a fact's said plainly, under the name of whoever the dice had speak first, and that's all. Rule 1: one ask at a time, READY kept, Chatter's
## budgets, and a rest after any ask that fails.
##
## The crew's portraits too (Russell, 26 Dec 2026; portrait.gd): any not painted in the yard are painted here, one
## at a time, once the everyday bursts are ready (the words model's on the card till then: one change of model
## for all three), each tried Crew.ASKS times at most (rule 1); a stand-in's shown meanwhile (rule 2).

## A message is on the channel: {who, says} (channel_panel.gd shows it).
signal said(message: Dictionary)
## One of the crew's portraits is painted (their id): whatever shows faces shows it.
signal portrait(who: String)

const Crew = preload("res://scripts/crew/crew.gd")
const Portrait = preload("res://scripts/crew/portrait.gd")
const Chatter = preload("res://scripts/crew/chatter.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")

const READY := 2
const EVERY := 120.0
const GAP := 2.5
const FACT_KEEPS := 60.0
const REST := 30.0
## Asks that were no use, in a row, before it stops asking till the next system (rule 1: no asking for ever).
const FAILS := 3
const LOOK_EVERY := 0.5

## Off in the tests but its own (they'd add asks to every other test's makers): set by Game.
var on := true
## The everyday bursts kept ready (each an array of messages).
var kept: Array = []
var _aboard := false
var _game_id := ""
var _showing: Array = []  # the messages still to come of the burst being shown
var _gap := 0.0
var _fact := ""  # the latest thing that's happened, not yet talked about
var _fact_left := 0.0
var _asking := false
var _rest := 0.0
var _quiet := 0.0  # seconds since a burst was last shown
var _look := 0.0
var _runs := 0
var _fails := 0  # asks no use, in a row


## A journey's on screen (the system view): its channel kept going from now.
func board(game: Dictionary) -> void:
	if str(game.get("id", "")) != _game_id:
		_drop()
		_game_id = str(game.get("id", ""))
	_aboard = true
	_fails = 0


## The journey's left (the title, the yard): quiet, and what was being asked or shown dropped.
func leave() -> void:
	_aboard = false
	_drop()
	_game_id = ""


## Something's happened (code's own sentence of it): talked about when the card's next free, if that's soon.
func happened(fact: String) -> void:
	_fact = fact
	_fact_left = FACT_KEEPS


## Shows a kept burst now, if there's one and nothing's being shown (arriving, the jump: the card's busy then).
func fill() -> bool:
	if not _aboard or kept.is_empty() or not _showing.is_empty() or not Chatter.room(Game.system()):
		return false
	_show(kept.pop_front())
	return true


## A message straight onto the channel (the ship's own lines in the tunnel; a fact said plainly).
func post(who: String, says: String) -> void:
	if Game.current.is_empty() or says.strip_edges() == "":
		return
	var message := {"who": who, "says": says.strip_edges()}
	Chatter.keep(Game.current, message)
	said.emit(message)


## Whether the card's free for the chatter: nothing working, waiting, or about to ask.
func card_free() -> bool:
	return not Game.makers.busy() and Game.makers.waiting() == 0 and not Game.system_writer.busy() and not Game.ship_works.busy()


func _process(delta: float) -> void:
	if not on or not _aboard or Game.current.is_empty():
		return
	_quiet += delta
	_rest = maxf(_rest - delta, 0.0)
	_fact_left -= delta
	if _fact != "" and _fact_left <= 0.0:
		_fact = ""  # (too long ago to talk about now)
	if not _showing.is_empty():
		_gap -= delta
		if _gap <= 0.0:
			post(str(_showing[0]["who"]), str(_showing[0]["says"]))
			_showing.pop_front()
			_gap = GAP
			if _showing.is_empty():
				Game.save()
	_look -= delta
	if _look > 0.0:
		return
	_look = LOOK_EVERY
	if _asking or not card_free():
		return
	var game: Dictionary = Game.current
	var sys: Dictionary = Game.system()
	var ship: Dictionary = game.get("ship", {})
	var can_ask := _rest <= 0.0 and _fails < FAILS
	if can_ask and not Crew.settled(ship):
		_name_crew(game)
	elif can_ask and _fact != "" and _showing.is_empty() and Chatter.room(sys):
		_talk(game, _fact)
	elif can_ask and kept.size() < READY and (Game.makers.card in ["words", ""] or (kept.is_empty() and _quiet >= EVERY)):
		_talk(game, "")  # (made ahead while the words model's on the card anyway; fetched back for it only once it's run dry)
	elif Crew.settled(ship) and str(game.get("id", "")) != "" and Portrait.next(ship["crew"]) >= 0:
		_paint_portrait(game)  # (after the talk that's ready: the painter takes the card from the words model)
	elif can_ask and _quiet >= EVERY and _showing.is_empty() and Chatter.room(sys):
		_show(kept.pop_front())


## A ship launched without its crew (the yard's Crew step skipped): named by the words model from code's roll;
## known by their departments once it's been no use ASKS times, or at once with nobody to ask. Nobody aboard if
## the captain wrote so.
func _name_crew(game: Dictionary) -> void:
	var ship: Dictionary = game.get("ship", {})
	if Crew.nobody(ship):
		ship["crew"] = []
		Game.save()
		return
	var cards := Crew.rolled(Crew.seed_of(ship))
	var reply := await _ask("crew", Crew.question(ship, cards))
	if reply.is_empty():
		return
	if reply["ok"]:
		Crew.apply(ship, cards, reply["data"])
	elif not _stopped(reply):
		ship["crew_asks"] = Crew.ASKS  # (no words model: no use asking again)
	if not Crew.settled(ship) and int(ship.get("crew_asks", 0)) >= Crew.ASKS:
		ship["crew"] = Crew.plain(cards)
	RunLog.write("crew", {"game": game.get("id", ""), "crew": ship.get("crew", []), "asks": ship.get("crew_asks", 0)})
	Game.save()


## The next of the crew's portraits still due, painted beside the journey's save and kept on their card.
func _paint_portrait(game: Dictionary) -> void:
	var ship: Dictionary = game["ship"]
	var card: Dictionary = ship["crew"][Portrait.next(ship["crew"])]
	var of := Portrait.words(card)
	_asking = true
	var run := _runs
	var out := SaveStore.made_folder(str(game["id"])).path_join(Portrait.file(card))
	var made: Dictionary = await Game.makers.paint("%s's portrait" % card["id"], Portrait.ask(ship, card), out)
	if run != _runs:
		return
	_asking = false
	if made["ok"]:
		Portrait.kept(card, str(made["path"]), of)
	elif not _stopped(made):
		Portrait.missed(card)
	RunLog.write("crew_portrait", {"game": game.get("id", ""), "who": card["id"], "ok": made["ok"], "path": made["path"], "error": made["error"]})
	if made["ok"]:
		Game.save()
		portrait.emit(str(card["id"]))


## A burst asked for: about a fact (shown as soon as it's written), or everyday talk (kept ready).
func _talk(game: Dictionary, fact: String) -> void:
	var rng := Chatter.dice(game)
	var order := Chatter.speakers(game, rng)
	var about := Chatter.topic(rng)
	if fact != "":
		_fact = ""
	var reply := await _ask("chatter", Chatter.question(game, order, fact, about))
	if reply.is_empty():
		return
	var messages := Chatter.burst(order, reply["data"]) if reply["ok"] else []
	RunLog.write("chatter", {"game": game.get("id", ""), "fact": fact, "topic": about if fact == "" else "", "order": order, "messages": messages})
	if messages.is_empty():
		_rest = REST
		if not _stopped(reply):
			_fails += 1
		if fact != "" and not _stopped(reply):
			post(str(order[0]), fact)  # (no storyteller, or no use: the fact, plainly, under the name of whoever'd have spoken first)
			Game.save()
	elif fact != "":
		_fails = 0
		_show(messages)
	else:
		_fails = 0
		kept.append(messages)


## One ask of the words model, if this journey's still the one aboard when it answers ({} if not).
func _ask(what: String, q: Dictionary) -> Dictionary:
	_asking = true
	var run := _runs
	var reply: Dictionary = await Game.makers.ask(what, q["messages"], q["schema"])
	if run != _runs:
		return {}
	_asking = false
	return reply


func _stopped(reply: Dictionary) -> bool:
	return str(reply.get("error", "")) in [Game.makers.FULL, Game.makers.Words.STOPPED]


func _show(messages: Array) -> void:
	_showing = messages.duplicate(true)
	_gap = 0.0
	_quiet = 0.0
	var sys: Dictionary = Game.system()
	sys["chatter"] = int(sys.get("chatter", 0)) + 1


func _drop() -> void:
	_runs += 1
	_asking = false
	kept = []
	_showing = []
	_fact = ""
	_rest = 0.0
	_quiet = 0.0
