extends Node
## The ship works (Game's child: Game.ship_works): makes the player's ship's 3D model from its picked
## picture (concept: "The yard", third stage): its whole shape (TRELLIS.2), on the makers. Only ever for
## the yard: every stage is done before launch (Russell, 26 Dec), so nothing's shaped for a ship in flight.
## One ship at a time: a new one stops the one before (rule 1).

## A shape is ready: its stage (Shaper.WHOLE) and its file.
signal shaped(stage: String, path: String)
## A shape couldn't be made (the ship keeps what it has).
signal failed(stage: String, error: String)

const Shaper = preload("res://scripts/ai/shaper.gd")
const RunLog = preload("res://scripts/util/run_log.gd")

## The picture being shaped ("" none), which painting of it (key), and the file made for it ("" none yet).
var picture := ""
var key := ""
var whole := ""
## Bumped by each new ship and by stop(), so the one before stops reporting.
var _run := 0
var _working := false


func _init() -> void:
	name = "ShipWorks"


## Starts a ship's shape from its picture, into folder (whole.glb). key says which
## painting of the picture it is: the same one already being shaped or done is left as it is.
func make(from_picture: String, folder: String, painting: String = "") -> void:
	var asked := painting if painting != "" else from_picture
	if asked == key and (_working or whole != ""):
		return
	stop()
	picture = from_picture
	key = asked
	_run += 1
	_make(_run, folder, [Shaper.WHOLE])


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
	whole = ""


func _make(run: int, folder: String, stages: Array) -> void:
	_working = true
	RunLog.write("ship_shape", {"picture": picture, "stages": stages})
	for stage: String in stages:
		var made: Dictionary = await Game.makers.shape(stage, picture, folder.path_join(stage + ".glb"))
		if run != _run:
			return
		if not made["ok"]:
			_working = false
			failed.emit(stage, str(made["error"]))
			return
		whole = made["path"]
		shaped.emit(stage, whole)
	_working = false
