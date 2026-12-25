extends Node
## The system writer (Game's child: Game.system_writer): writes a system's words (system_words.gd), a
## layer at a time on the makers, then paints each rocky world's map from them (giants are drawn by shader in
## space), then each other place's picture for its Here page (the ship's place first). Each is saved with its
## journey as it comes (maps and pictures kept beside it, in sys["maps"] and sys["pictures"] by id), so a quit
## loses at most the one being made and the rest is made next time the system's open; last, the line or two
## the ship says on jumping out of it (jump.gd), so they're ready before the jump. Kept on Game, not the
## system view, so the words carry on through a map or a menu. One system at a time (golden rule 1): a new one
## stops the one before. The player flies meanwhile, its stand-in names showing (rule 2).

## A layer's words came: the system's places to be shown again (names, looks).
signal worded(system_id: String, layer: String)
## A planet's map or a place's Here picture was painted: its look to be put on again.
signal painted(system_id: String, place_id: String)

const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const Jump = preload("res://scripts/galaxy/jump.gd")
## A planet's map: twice as wide as it's high, as the globe unwrapped.
const MAP_SIZE := Vector2i(768, 384)
## A place's Here picture: square.
const PICTURE_SIZE := Vector2i(512, 512)

## The journey and the system being written ("" none).
var game_id := ""
var system_id := ""
var _run := 0
var _asking := ""  # which maker is working for it now ("words", "painter"; "" none), stopped with it


func _init() -> void:
	name = "SystemWriter"


## Whether a system's words are being written now.
func busy() -> bool:
	return system_id != ""


## The planets still to be painted: rocky worlds with their surface written and no map kept.
static func unpainted(sys: Dictionary) -> Array:
	return sys["planets"].filter(func(b: Dictionary) -> bool:
		return SystemWords.map_prompt(sys, b) != "" and not FileAccess.file_exists(str(sys.get("maps", {}).get(str(b["id"]), ""))))


## The places still to get a Here picture, the one the ship's at (at) first: words written, no picture kept.
static func unpictured(sys: Dictionary, at := "") -> Array:
	var out := SystemWords.pictured(sys).filter(func(id: String) -> bool:
		return SystemWords.picture_prompt(sys, id) != "" and not FileAccess.file_exists(str(sys.get("pictures", {}).get(id, ""))))
	if out.has(at):
		out.erase(at)
		out.push_front(at)
	return out


## Starts writing the words a system still lacks, then painting its maps, in game (a journey's dictionary, the one that's saved).
## The same system already being written is left as it is.
func write(game: Dictionary, sys: Dictionary) -> void:
	var made := SystemWords.written(sys) and unpainted(sys).is_empty() and unpictured(sys).is_empty() and sys.has("jump_lines")
	if made or (str(game.get("id", "")) == game_id and str(sys["id"]) == system_id):
		return
	stop()
	_run += 1
	game_id = str(game.get("id", ""))
	system_id = str(sys["id"])
	_write(_run, game, sys)


## Stops writing: the layer being asked is cut short and comes back unread.
func stop() -> void:
	if _asking == "words":
		Game.makers.words.stop()
	elif _asking == "painter":
		Game.makers.painter.stop()
	_asking = ""
	_run += 1
	game_id = ""
	system_id = ""


func _write(run: int, game: Dictionary, sys: Dictionary) -> void:
	RunLog.write("system_words", {"system": sys["id"], "left": SystemWords.left(sys)})
	for layer in SystemWords.left(sys):
		var q := SystemWords.question(sys, layer)
		_asking = "words"
		var reply: Dictionary = await Game.makers.ask("system " + layer, q["messages"], q["schema"])
		if run != _run:
			return
		_asking = ""
		if not reply["ok"]:
			RunLog.write("system_words_failed", {"system": sys["id"], "layer": layer, "error": reply["error"]})
			break  # (written next time the system's open: each layer needs the ones before)
		SystemWords.apply(sys, layer, reply["data"])
		if str(Game.current.get("id", "")) == str(game.get("id", "")):
			Game.save()
		worded.emit(str(sys["id"]), layer)
	if SystemWords.written(sys):
		await _paint(run, game, sys)
	if run == _run and SystemWords.written(sys):
		await _picture(run, game, sys)
	if run == _run and SystemWords.written(sys) and not sys.has("jump_lines"):
		var q := Jump.question(game.get("ship", {}), sys)
		_asking = "words"
		var reply: Dictionary = await Game.makers.ask("jump lines", q["messages"], q["schema"])
		if run != _run:
			return
		_asking = ""
		if reply["ok"]:
			Jump.keep_lines(sys, reply["data"])
			if str(Game.current.get("id", "")) == str(game.get("id", "")):
				Game.save()
	if run == _run:
		game_id = ""
		system_id = ""


func _paint(run: int, game: Dictionary, sys: Dictionary) -> void:
	for body in unpainted(sys):
		var out := SaveStore.made_folder(str(game.get("id", "demo"))).path_join("%s_%s_map.png" % [sys["id"], body["id"]])
		var ask := {"prompt": SystemWords.map_prompt(sys, body), "seed": absi(hash(str(sys["id"]) + str(body["id"]))) % 100000, "reference": "",
			"width": MAP_SIZE.x, "height": MAP_SIZE.y, "cut": false}
		_asking = "painter"
		var made: Dictionary = await Game.makers.paint("planet map", ask, out)
		if run != _run:
			return
		_asking = ""
		if not made["ok"]:
			RunLog.write("system_map_failed", {"system": sys["id"], "planet": body["id"], "error": made["error"]})
			return
		if not sys.has("maps"):
			sys["maps"] = {}
		sys["maps"][str(body["id"])] = made["path"]
		if str(Game.current.get("id", "")) == str(game.get("id", "")):
			Game.save()
		painted.emit(str(sys["id"]), str(body["id"]))


## Each place's Here picture (the star, giants, extras, wormholes), the place the ship's at first, kept in sys["pictures"].
func _picture(run: int, game: Dictionary, sys: Dictionary) -> void:
	var where: Dictionary = game.get("where", {})
	var at := str(where.get("at", "")) if str(where.get("system", "")) == str(sys["id"]) else ""
	for id in unpictured(sys, at):
		var out := SaveStore.made_folder(str(game.get("id", "demo"))).path_join("%s_%s_picture.png" % [sys["id"], id])
		var ask := {"prompt": SystemWords.picture_prompt(sys, id), "seed": absi(hash(str(sys["id"]) + id + "picture")) % 100000, "reference": "",
			"width": PICTURE_SIZE.x, "height": PICTURE_SIZE.y, "cut": false}
		_asking = "painter"
		var made: Dictionary = await Game.makers.paint("place picture", ask, out)
		if run != _run:
			return
		_asking = ""
		if not made["ok"]:
			RunLog.write("system_picture_failed", {"system": sys["id"], "place": id, "error": made["error"]})
			return
		if not sys.has("pictures"):
			sys["pictures"] = {}
		sys["pictures"][id] = made["path"]
		if str(Game.current.get("id", "")) == str(game.get("id", "")):
			Game.save()
		painted.emit(str(sys["id"]), id)
