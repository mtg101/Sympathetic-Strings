extends Node
## The system writer (Game's child: Game.system_writer): writes a system's words (system_words.gd), a
## layer at a time on the makers, then has its theme composed (theme.gd: its three parts, each its own sound,
## kept beside the journey in sys["theme"]["files"]), then paints each rocky world's map from the words (giants are drawn by shader in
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
## The system's theme was made: its music to be played.
signal composed(system_id: String)
## The journey's ship was given its own hum (hum_maker.gd).
signal hummed
## The journey's ship was given its own take on the wormhole tunnel (tunnel_take.gd).
signal taken
## A captain's log entry was worded (the jump it's for).
signal logged(jump: int)

const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const Jump = preload("res://scripts/galaxy/jump.gd")
const SystemTheme = preload("res://scripts/galaxy/theme.gd")
const Resonance = preload("res://scripts/galaxy/resonance.gd")
const CaptainsLog = preload("res://scripts/galaxy/captains_log.gd")
const HumMaker = preload("res://scripts/ship/hum_maker.gd")
const TunnelTake = preload("res://scripts/ship/tunnel_take.gd")
## A planet's map: twice as wide as it's high, as the globe unwrapped.
const MAP_SIZE := Vector2i(768, 384)
## A place's Here picture: square.
const PICTURE_SIZE := Vector2i(512, 512)

## The journey and the system being written ("" none).
var game_id := ""
var system_id := ""
var _run := 0
var _asking := ""  # which maker is working for it now ("words", "painter", "composer"; "" none), stopped with it
## The systems whose theme failed this run of the game (no music model, say): not asked again till the game's next started.
var _no_theme := {}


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


## Whether the system's theme is still to be made (and hasn't failed this run: no music model, say).
func uncomposed(game: Dictionary, sys: Dictionary) -> bool:
	return sys.has("theme") and not SystemTheme.made(sys) and not _no_theme.has("%s/%s" % [game.get("id", ""), sys["id"]])


## Whether a system's offers need no wording: worded, shown already (plain ones), or its resonance picked or left.
static func _offered(sys: Dictionary) -> bool:
	return sys.has("offers") or sys.has("resonance")


## Starts writing the words a system still lacks, then painting its maps, in game (a journey's dictionary, the one that's saved).
## The same system already being written is left as it is.
func write(game: Dictionary, sys: Dictionary) -> void:
	var made := SystemWords.written(sys) and _offered(sys) and not uncomposed(game, sys) and CaptainsLog.unworded(game).is_empty()
	made = made and not HumMaker.wanted(game.get("ship", {})) and TunnelTake.settled(game.get("ship", {}))
	made = made and unpainted(sys).is_empty() and unpictured(sys).is_empty() and sys.has("jump_lines")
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
	elif _asking == "composer":
		Game.makers.composer.stop()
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
	if run == _run and SystemWords.written(sys) and not TunnelTake.settled(game.get("ship", {})):
		await _take(run, game)  # (the ship's own take on the tunnel: a quick ask, first, so the first jump has it)
	if run == _run and SystemWords.written(sys):
		await _log(run, game)  # (the system just left, in the ship's words: behind this one's, so the jump never waits on it)
	if run == _run and SystemWords.written(sys) and not _offered(sys):
		await _offer(run, game, sys)  # (its three resonances, worded now: ready long before it's put right)
	if run == _run and SystemWords.written(sys) and HumMaker.wanted(game.get("ship", {})):
		await _hum(run, game)  # (the ship's own hum, if the yard gave it none: with the theme, the music model loaded once for both)
	if run == _run and SystemWords.written(sys) and uncomposed(game, sys):
		await _compose(run, game, sys)  # (before the pictures: the music's the heart of the place)
	if run == _run and SystemWords.written(sys):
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


## The ship's own take on the wormhole tunnel (tunnel_take.gd), chosen by the words model from code's lists,
## from the captain's Wormhole effect: asked once a ship, TunnelTake.ASKS tries at most; a stop for another job
## isn't counted. No words written, or no words model: every wormhole as it comes, with no asking.
func _take(run: int, game: Dictionary) -> void:
	var ship: Dictionary = game.get("ship", {})
	if TunnelTake.words(ship) == "":
		TunnelTake.leave_plain(ship)
	else:
		var q := TunnelTake.question(ship)
		_asking = "words"
		var reply: Dictionary = await Game.makers.ask("tunnel take", q["messages"], q["schema"])
		if run != _run:
			return
		_asking = ""
		if reply["ok"]:
			TunnelTake.apply(ship, reply["data"])
		elif str(reply.get("error", "")) in [Game.makers.FULL, Game.makers.Words.STOPPED]:
			return  # (tried again when a system's next written)
		else:
			TunnelTake.apply(ship, null)  # (an error counts as a try: plain after the last)
		var made := {"game": game.get("id", ""), "words": TunnelTake.words(ship), "take": ship.get("tunnel_take", {}), "asks": ship.get("tunnel_asks", 0)}
		RunLog.write("tunnel_take", made)
	if str(Game.current.get("id", "")) == str(game.get("id", "")):
		Game.save()
	if TunnelTake.settled(ship):
		taken.emit()


## The ship's own hum when none was picked in the yard (hum_maker.gd): one made by the music model from the
## captain's words, kept beside the journey. Stopped or refused for another job: tried when a system's next
## written, not counted; a failure counts (HumMaker.ASKS at most).
func _hum(run: int, game: Dictionary) -> void:
	var ship: Dictionary = game.get("ship", {})
	_asking = "composer"
	var folder := SaveStore.made_folder(str(game.get("id", "demo")))
	var made: Dictionary = await Game.makers.compose("ship hum", HumMaker.ask(ship, folder, "ship", HumMaker.own_seed(ship)))
	if run != _run:
		return
	_asking = ""
	if not made["ok"] and str(made["error"]) in [Game.makers.FULL, Game.makers.Words.STOPPED]:
		return
	ship["hum_asks"] = int(ship.get("hum_asks", 0)) + 1
	if made["ok"]:
		ship["hum_file"] = str(made["files"]["hum"])
	RunLog.write("ship_hum", {"game": game.get("id", ""), "made": made["ok"], "file": ship.get("hum_file", ""), "error": made["error"]})
	if str(Game.current.get("id", "")) == str(game.get("id", "")):
		Game.save()
		if made["ok"]:
			hummed.emit()


## The captain's log entries still plain (captains_log.gd: the newest couple), each worded in the ship's voice from
## code's facts of the stay. Not worded (the words model away): it reads as code's plain facts.
func _log(run: int, game: Dictionary) -> void:
	for entry: Dictionary in CaptainsLog.unworded(game):
		var from: Dictionary = game.get("galaxy", {}).get("systems", {}).get(str(entry.get("system", "")), {})
		var q := CaptainsLog.question(game.get("ship", {}), from, entry)
		_asking = "words"
		var reply: Dictionary = await Game.makers.ask("log entry", q["messages"], q["schema"])
		if run != _run:
			return
		_asking = ""
		if not reply["ok"]:
			RunLog.write("log_entry_failed", {"jump": entry.get("jump", 0), "error": reply["error"]})
			return  # (asked again next time a system's written: not counted against the entry)
		CaptainsLog.keep(entry, reply["data"])
		if str(Game.current.get("id", "")) == str(game.get("id", "")):
			Game.save()
		logged.emit(int(entry.get("jump", 0)))


## The three resonances the system will offer once it's put right (resonance.gd): code's ingredients, worded in one
## ask, told the ship's own words. Not worded (the words model away): code's plain ones are offered instead.
func _offer(run: int, game: Dictionary, sys: Dictionary) -> void:
	var sets := Resonance.ingredients(sys, int(game.get("galaxy", {}).get("seed", 0)))
	var q := Resonance.question(game.get("ship", {}), sys, sets)
	_asking = "words"
	var reply: Dictionary = await Game.makers.ask("resonances", q["messages"], q["schema"])
	if run != _run:
		return
	_asking = ""
	if not reply["ok"]:
		RunLog.write("resonances_failed", {"system": sys["id"], "error": reply["error"]})
		return
	if not _offered(sys):  # (not once they've been shown or picked from: the page keeps what it showed)
		sys["offers"] = Resonance.read(reply["data"], sets)
		if str(Game.current.get("id", "")) == str(game.get("id", "")):
			Game.save()


## The system's theme, its three parts kept beside the journey. A failure's logged and not tried again this run.
func _compose(run: int, game: Dictionary, sys: Dictionary) -> void:
	var folder := SaveStore.made_folder(str(game.get("id", "demo")))
	_asking = "composer"
	var made: Dictionary = await Game.makers.compose("%s's theme" % sys["id"], SystemTheme.ask(sys, folder, "%s_theme" % sys["id"]))
	if run != _run:
		return
	_asking = ""
	if not made["ok"]:
		RunLog.write("system_theme_failed", {"system": sys["id"], "error": made["error"]})
		if not str(made["error"]) in [Game.makers.FULL, Game.makers.Words.STOPPED]:  # (stopped or refused for another job: made next time, not given up on)
			_no_theme["%s/%s" % [game.get("id", ""), sys["id"]]] = true
		return
	sys["theme"]["files"] = made["files"]
	if str(Game.current.get("id", "")) == str(game.get("id", "")):
		Game.save()
	composed.emit(str(sys["id"]))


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
