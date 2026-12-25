extends Node
## The makers (Game's child: Game.makers): the words model, the painter, the shaper and the composer, and the
## graphics card they share. One heavy job at a time (concept: "Why it's shaped this way"): a job
## waits its turn. The painter is kept on the card between pictures once loaded; the words model and
## the whole shaper each need the card to itself, so each lets the others go, and they load again after it. Everything asked and answered goes in the run log.
## The fakes for now (fake_words.gd, fake_painter.gd, fake_shaper.gd); the real models come in after
## the jump timing, behind the same calls.
##
##   var reply := await Game.makers.ask("a question", messages, schema)   # {ok, text, data, error, ms}
##   var made := await Game.makers.paint("picture 2", ask, path)      # {ok, path, error, ms}
##   var shape := await Game.makers.shape(Shaper.WHOLE, picture, path)
##   var theme := await Game.makers.compose("s3's theme", SystemTheme.ask(sys, folder, "s3"))   # {ok, files, error, ms}

## A job has started on the card: which model ("words", "painter", "whole", "music") and what for.
signal started(card: String, what: String)
## A job is done (ok or not).
signal finished(card: String, what: String, ok: bool)
## The card is free again (a job waiting its turn hears this).
signal card_freed

const RunLog = preload("res://scripts/util/run_log.gd")
const Words = preload("res://scripts/ai/words.gd")
const Painter = preload("res://scripts/ai/painter.gd")
const Shaper = preload("res://scripts/ai/shaper.gd")
const FakeWords = preload("res://scripts/ai/fake_words.gd")
const FakePainter = preload("res://scripts/ai/fake_painter.gd")
const FakeShaper = preload("res://scripts/ai/fake_shaper.gd")
const Composer = preload("res://scripts/ai/composer.gd")
const FakeComposer = preload("res://scripts/ai/fake_composer.gd")
## The most jobs waiting their turn (golden rule 1: the queue always empties). The yard asks for at most
## five pictures and one shape at once; past this an ask is refused at once (FULL).
const MAX_WAITING := 6
const FULL := "too many jobs waiting"
## The most jobs one model does in a row while another model's job waits (a change of model costs 7 to 26 s of
## loading, measured 25 Dec: so the jobs waiting are taken model by model, not in the order asked; past this
## the longest-waiting job of another model has its turn, so nothing waits for ever: rule 1).
const RUN := 6
## The models kept on the card together; any other one has it to itself. Not the words model beside the
## painter: in the game (24 Dec), the 9B (6.3 GB with its context) and Klein didn't fit beside Godot and
## the desktop, and spilled into ordinary memory, a picture taking minutes. (TripoSR's rough shaper shared
## with the painter till it left the yard, 24 Dec.)
const KEPT := ["painter"]
## What each model's doing while it has the card, as the badge says it (any other: "Making").
const DOING := {"words": "Writing", "painter": "Painting", "music": "Composing", "whole": "Shaping", "rough": "Shaping"}

var words: Words
var painter: Painter
var shaper: Shaper
var composer: Composer
## Which model has the card ("" none yet).
var card := ""
var _busy := false
## How many jobs are waiting their turn now.
var _waiting := 0
## The jobs waiting their turn, longest first: each {which, nth}.
var _queue: Array[Dictionary] = []
## How many jobs in a row the model on the card has done.
var _run := 0
var _tickets := 0
## Bumped by stop(): a job waiting its turn from before is dropped.
var _stops := 0
## The job that has the card now ("" none) and when it took it (ticks, ms): what the badge shows.
var _what := ""
var _since := 0


func _init() -> void:
	name = "Makers"
	use(FakeWords.new(), FakePainter.new(), FakeShaper.new())


## Puts these makers in (tests, and the real models later), freeing the ones before. No composer given: the fake one.
func use(new_words: Words, new_painter: Painter, new_shaper: Shaper, new_composer: Composer = null) -> void:
	for old: Node in [words, painter, shaper, composer]:
		if old != null:
			old.queue_free()
	words = new_words
	painter = new_painter
	shaper = new_shaper
	composer = new_composer if new_composer != null else FakeComposer.new()
	for maker: Node in _all():
		add_child(maker)
	card = ""


## Whether a job is on the card now.
func busy() -> bool:
	return _busy


## How many jobs are waiting for the card behind it.
func waiting() -> int:
	return _waiting


## The real makers' servers started (ComfyUI, the shape server), if they have them: not jobs, nothing
## painted or loaded on the card. Called as the game starts. (A throwaway warm-up picture was painted
## here till Russell, 24 Dec: it seldom saved time, and cost it for anyone loading a ship from a save.)
func start_up() -> void:
	for maker: Node in [painter, shaper, composer]:
		if maker.has_method("get_ready"):
			maker.call("get_ready")


## What's loading or starting now, each maker's own word ("Starting the painter"), for the loading badge.
func loading() -> Array[String]:
	var now: Array[String] = []
	for maker: Node in _all():
		var said: String = maker.call("loading")
		if said != "":
			now.append(said)
	return now


## What's being made now, for the badge: {doing ("Composing"), what (the job's name as the run log has it,
## "s0's theme": the badge says it in plain words), seconds it's been at it, waiting: how many more jobs
## are queued}; {} when nothing is.
func working() -> Dictionary:
	if not _busy or _what == "":
		return {}
	return {"doing": DOING.get(card, "Making"), "what": _what, "seconds": (Time.get_ticks_msec() - _since) / 1000.0, "waiting": _waiting}


## A question for the words model; what: a name for the log. The reply's JSON is read into data
## (a reply that isn't JSON is not ok).
func ask(what: String, messages: Array, schema: Dictionary) -> Dictionary:
	var refused: String = await _turn("words", what)
	if refused != "":
		return {"ok": false, "text": "", "data": null, "error": refused, "ms": 0}
	RunLog.write("ai_ask", {"card": "words", "maker": words.describe(), "what": what, "messages": messages, "schema": schema.get("title", "")})
	var reply := await words.ask_json(messages, schema)
	reply["data"] = null
	if reply["ok"]:
		var parsed: Variant = JSON.parse_string(str(reply["text"]))
		if parsed == null:
			reply["ok"] = false
			reply["error"] = "The reply wasn't JSON."
		reply["data"] = parsed
	RunLog.write("ai_answer", {"card": "words", "what": what, "ok": reply["ok"], "text": reply["text"], "error": reply["error"], "ms": reply["ms"]})
	_done("words", what, reply["ok"])
	return reply


## A picture painted to out_path; ask as painter.gd's.
func paint(what: String, ask_for: Dictionary, out_path: String) -> Dictionary:
	var refused: String = await _turn("painter", what)
	if refused != "":
		return {"ok": false, "path": "", "error": refused, "ms": 0}
	RunLog.write("ai_ask", {"card": "painter", "maker": painter.describe(), "what": what, "ask": ask_for, "out": out_path})
	var made := await painter.paint(ask_for, out_path)
	RunLog.write("ai_answer", {"card": "painter", "what": what, "ok": made["ok"], "path": made["path"], "error": made["error"], "ms": made["ms"]})
	_done("painter", what, made["ok"])
	return made


## A model made from a picture to out_path: stage Shaper.WHOLE (TRELLIS.2, the card to itself).
func shape(stage: String, picture_path: String, out_path: String) -> Dictionary:
	var refused: String = await _turn(stage, stage + " shape")
	if refused != "":
		return {"ok": false, "path": "", "error": refused, "ms": 0}
	RunLog.write("ai_ask", {"card": stage, "maker": shaper.describe(), "what": stage + " shape", "picture": picture_path, "out": out_path})
	var made := await shaper.shape(stage, picture_path, out_path)
	RunLog.write("ai_answer", {"card": stage, "what": stage + " shape", "ok": made["ok"], "path": made["path"], "error": made["error"], "ms": made["ms"]})
	_done(stage, stage + " shape", made["ok"])
	return made


## A system's theme, its three parts each their own sound (the music model, the card to itself); ask as theme.gd's.
func compose(what: String, ask_for: Dictionary) -> Dictionary:
	var refused: String = await _turn("music", what)
	if refused != "":
		return {"ok": false, "files": {}, "error": refused, "ms": 0}
	RunLog.write("ai_ask", {"card": "music", "maker": composer.describe(), "what": what, "ask": ask_for})
	var made := await composer.compose(ask_for)
	RunLog.write("ai_answer", {"card": "music", "what": what, "ok": made["ok"], "files": made["files"], "error": made["error"], "ms": made["ms"]})
	_done("music", what, made["ok"])
	return made


## Stops the job on the card and drops every one waiting (leaving the yard, say).
func stop() -> void:
	_stops += 1
	_queue.clear()  # (the jobs waiting are dropped now: one asked next never waits behind them)
	for maker: Node in _all():
		maker.call("stop")
	RunLog.write("ai_stop", {"card": card})


## Waits for the card to be free, then takes it for this model, letting the one before go. "" once it
## has the card; FULL if too many are waiting already, Words.STOPPED if stopped meanwhile.
func _turn(which: String, what: String) -> String:
	var was := _stops
	if _busy and _waiting >= MAX_WAITING:
		RunLog.write("ai_full", {"card": which, "what": what, "waiting": _waiting})
		return FULL
	_waiting += 1
	_tickets += 1
	var ticket := {"which": which, "nth": _tickets}  # (its own number: two jobs for one model are never taken for each other)
	_queue.append(ticket)
	while (_busy or not is_same(_next(), ticket)) and _stops == was:
		await card_freed
	_queue.erase(ticket)
	_waiting -= 1
	if _stops != was:
		return Words.STOPPED
	_busy = true
	if card != which:
		var before := card
		if not (which in KEPT and before in KEPT):  # (the kept ones share; anything else has the card alone)
			var leaving := Time.get_ticks_msec()
			for maker: Node in _all():
				@warning_ignore("redundant_await")
				await maker.call("unload")  # (each waited for: the next model never loads on top of the last, 25 Dec)
			RunLog.write("ai_unloaded", {"before": before, "for": which, "ms": Time.get_ticks_msec() - leaving})
			if _stops != was:
				_busy = false
				card = ""  # (stopped while the last was leaving: whatever's asked next clears the card again)
				card_freed.emit()
				return Words.STOPPED
		card = which
		_run = 0
		RunLog.write("ai_card", {"from": before, "to": which})
	_run += 1
	_what = what
	_since = Time.get_ticks_msec()
	started.emit(which, what)
	return ""


## Whose turn it is of the jobs waiting: the longest-waiting one for the model already on the card (no change
## of model), till that model's done RUN in a row; then, and when none's for it, the longest-waiting of all.
func _next() -> Dictionary:
	var others := _queue.filter(func(t: Dictionary) -> bool: return str(t["which"]) != card)
	if others.size() == _queue.size() or (_run >= RUN and not others.is_empty()):
		return others[0] if not others.is_empty() else {}
	return _queue.filter(func(t: Dictionary) -> bool: return str(t["which"]) == card)[0]


func _all() -> Array:
	return [words, painter, shaper, composer]


func _done(which: String, what: String, ok: bool) -> void:
	_busy = false
	_what = ""
	finished.emit(which, what, ok)
	card_freed.emit()

