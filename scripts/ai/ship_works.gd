extends Node
## The ship works (Game's child: Game.ship_works): makes the player's ship's 3D model from its picked
## picture (concept: "The yard", third stage), a rough shape first, then the whole one behind it, on
## the makers. Kept on Game, not the yard, so the whole model carries on being made after launch: the
## journey flies the rough shape until the whole one takes its place (rule 2). One ship at a time: a
## new one stops the one before (rule 1). Once launched (for_game), a whole model finished in flight
## is kept beside that journey's save and saved into it, whether or not it's still open.

## A shape is ready: stage Shaper.ROUGH or WHOLE, and its file.
signal shaped(stage: String, path: String)
## A shape couldn't be made (the ship keeps what it has).
signal failed(stage: String, error: String)

const Shaper = preload("res://scripts/ai/shaper.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")

## The picture being shaped ("" none), which painting of it (key), and the files made so far for it.
var picture := ""
var key := ""
var rough := ""
var whole := ""
## The journey this ship was launched into ("" still in the yard): set at launch.
var for_game := ""
## Bumped by each new ship and by stop(), so the one before stops reporting.
var _run := 0
var _working := false


func _init() -> void:
	name = "ShipWorks"


## Starts a ship's shapes from its picture, into folder (rough.glb, then whole.glb). key says which
## painting of the picture it is: the same one already being shaped or done is left as it is.
func make(from_picture: String, folder: String, painting: String = "") -> void:
	var asked := painting if painting != "" else from_picture
	if asked == key and (_working or whole != ""):
		return
	stop()
	picture = from_picture
	key = asked
	_run += 1
	_make(_run, folder)


## Whether a shape's being made now.
func busy() -> bool:
	return _working


## Stops the shapes being made and forgets them (a new picture, or none wanted).
func stop() -> void:
	if _working:
		Game.makers.stop()
	_run += 1
	_working = false
	picture = ""
	key = ""
	for_game = ""
	rough = ""
	whole = ""


## A whole model done after launch: kept beside its journey's save and saved into it (the journey
## open or not). In the yard still, it stays where it was made (the yard keeps it at launch).
func _keep(path: String) -> String:
	if for_game == "":
		return path
	var kept := SaveStore.keep_made(for_game, path)
	var game: Dictionary = Game.current if str(Game.current.get("id", "")) == for_game else SaveStore.load_game(for_game)
	if game.has("ship") and game["ship"].get("model", {}) is Dictionary and not (game["ship"]["model"] as Dictionary).is_empty():
		game["ship"]["model"]["whole"] = kept
		if game == Game.current:
			Game.save()
		else:
			SaveStore.save_game(game)
	RunLog.write("whole_kept", {"game": for_game, "path": kept})
	return kept


func _make(run: int, folder: String) -> void:
	_working = true
	RunLog.write("ship_shape", {"picture": picture})
	for stage in [Shaper.ROUGH, Shaper.WHOLE]:
		var made: Dictionary = await Game.makers.shape(stage, picture, folder.path_join(stage + ".glb"))
		if run != _run:
			return
		if not made["ok"]:
			_working = false
			failed.emit(stage, str(made["error"]))
			return
		if stage == Shaper.ROUGH:
			rough = made["path"]
		else:
			whole = _keep(made["path"])
		shaped.emit(stage, rough if stage == Shaper.ROUGH else whole)
	_working = false
