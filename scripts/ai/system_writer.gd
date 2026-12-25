extends Node
## The system writer (Game's child: Game.system_writer): writes a system's words (system_words.gd), a
## layer at a time on the makers, each saved with its journey as it comes, so a quit loses at most the
## layer being written and the rest is written next time the system's open. Kept on Game, not the system
## view, so the words carry on through a map or a menu. One system at a time (golden rule 1): a new one
## stops the one before. The player flies meanwhile, its stand-in names showing (rule 2).

## A layer's words came: the system's places to be shown again (names, looks).
signal worded(system_id: String, layer: String)

const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const RunLog = preload("res://scripts/util/run_log.gd")

## The journey and the system being written ("" none).
var game_id := ""
var system_id := ""
var _run := 0
var _asking := false


func _init() -> void:
	name = "SystemWriter"


## Whether a system's words are being written now.
func busy() -> bool:
	return system_id != ""


## Starts writing the words a system still lacks, in game (a journey's dictionary, the one that's saved).
## The same system already being written is left as it is.
func write(game: Dictionary, sys: Dictionary) -> void:
	if SystemWords.written(sys) or (str(game.get("id", "")) == game_id and str(sys["id"]) == system_id):
		return
	stop()
	_run += 1
	game_id = str(game.get("id", ""))
	system_id = str(sys["id"])
	_write(_run, game, sys)


## Stops writing: the layer being asked is cut short and comes back unread.
func stop() -> void:
	if _asking:
		_asking = false
		Game.makers.words.stop()
	_run += 1
	game_id = ""
	system_id = ""


func _write(run: int, game: Dictionary, sys: Dictionary) -> void:
	RunLog.write("system_words", {"system": sys["id"], "left": SystemWords.left(sys)})
	for layer in SystemWords.left(sys):
		var q := SystemWords.question(sys, layer)
		_asking = true
		var reply: Dictionary = await Game.makers.ask("system " + layer, q["messages"], q["schema"])
		if run != _run:
			return
		_asking = false
		if not reply["ok"]:
			RunLog.write("system_words_failed", {"system": sys["id"], "layer": layer, "error": reply["error"]})
			break  # (written next time the system's open: each layer needs the ones before)
		SystemWords.apply(sys, layer, reply["data"])
		if str(Game.current.get("id", "")) == str(game.get("id", "")):
			Game.save()
		worded.emit(str(sys["id"]), layer)
	if run == _run:
		game_id = ""
		system_id = ""
