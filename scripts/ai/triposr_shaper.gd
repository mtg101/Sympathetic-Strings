extends "res://scripts/ai/shaper.gd"
# gdlint: disable=max-line-length
## The real rough shaper: TripoSR through the shape server brought over from WAISAD's
## (tools/made/shape_server.py), in the Python named in tools/shape_python.txt (this PC's own: WAISAD's
## .venv-3d). The server's started with no window as the game starts (about 19 s to load TripoSR), if
## it isn't answering already, and stopped when the game ends (only if this game started it). A rough
## shape takes about a second on the card, at half precision (about 1.1 GB); between shapes it rests
## off the card when another model has its turn (unload). The whole shape is TRELLIS.2's (trellis_whole.gd,
## in ComfyUI); if it fails, the picture's rough shape is kept as the whole one (never a stand-in's own
## ship, which would throw the player's away).

const RunLog = preload("res://scripts/util/run_log.gd")
const TrellisWhole = preload("res://scripts/ai/trellis_whole.gd")

const SERVER := "http://127.0.0.1:8199"
const SCRIPT := "res://tools/made/shape_server.py"
const PYTHON_PATH := "res://tools/shape_python.txt"
## How long the server may take to start (TripoSR loading), and a shape to come.
const START_SECONDS := 180
const SHAPE_SECONDS := 120

## Why it can't shape ("" while it can): the server couldn't be found or started.
var broken := ""
## The whole shape's maker: TRELLIS.2.
var whole_maker: Node
## Each picture's rough shape, by the picture's path: kept as its whole shape if TRELLIS.2 fails.
var _rough_of := {}
var _pid := 0
var _starting := false
var _stops := 0


func _init() -> void:
	whole_maker = TrellisWhole.new()
	add_child(whole_maker)


func describe() -> String:
	return "triposr (shape server), whole: trellis.2 (comfyui)"


func loading() -> String:
	return "Starting the shaper" if _starting else ""


## The server answering, started if need be: "" when it is, else why not. Called as the game starts.
func get_ready() -> String:
	if _starting:
		while _starting:
			await get_tree().create_timer(0.25).timeout
		return broken
	if await _up():
		return ""
	_starting = true
	broken = await _start()
	_starting = false
	return broken


func shape(stage: String, picture_path: String, out_path: String) -> Dictionary:
	if stage != ROUGH:
		return await _whole(stage, picture_path, out_path)
	var started := Time.get_ticks_msec()
	var was := _stops
	var why := await get_ready()
	if why != "":
		return {"ok": false, "path": "", "error": why, "ms": Time.get_ticks_msec() - started}
	if _stops != was:
		return {"ok": false, "path": "", "error": STOPPED, "ms": Time.get_ticks_msec() - started}
	var ask := {"picture": ProjectSettings.globalize_path(picture_path), "out": ProjectSettings.globalize_path(out_path)}
	DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
	var got := await _ask(HTTPClient.METHOD_POST, SERVER + "/shape", JSON.stringify(ask), SHAPE_SECONDS)
	if _stops != was:
		return {"ok": false, "path": "", "error": STOPPED, "ms": Time.get_ticks_msec() - started}
	var reply: Variant = JSON.parse_string(got["body"].get_string_from_utf8()) if got["ok"] else null
	if not (reply is Dictionary and reply.get("ok", false)):
		var said: String = str(reply.get("error", "")) if reply is Dictionary else str(got["error"])
		return {"ok": false, "path": "", "error": "the rough shape wasn't made (%s)" % said, "ms": Time.get_ticks_msec() - started}
	_rough_of[picture_path] = out_path
	RunLog.write("rough_made", {"seconds": reply.get("seconds", 0), "faces": reply.get("faces", 0), "cut": reply.get("cut", ""), "levelled": reply.get("levelled", 0)})
	return {"ok": true, "path": out_path, "error": "", "ms": Time.get_ticks_msec() - started}


## TRELLIS.2's whole shape (it needs the shape server up, for its finish); if it fails, the picture's rough
## shape kept as the whole one.
func _whole(stage: String, picture_path: String, out_path: String) -> Dictionary:
	var started := Time.get_ticks_msec()
	var why := await get_ready()
	var beside := out_path.get_base_dir().path_join("rough.glb")  # (a journey reloaded: its rough shape kept beside it)
	whole_maker.set("rough", _rough_of.get(picture_path, beside if FileAccess.file_exists(beside) else ""))
	var made: Dictionary = await whole_maker.call("shape", stage, picture_path, out_path) if why == "" else {"ok": false, "error": why}
	if made["ok"] or made["error"] == STOPPED:
		return made
	RunLog.write("whole_failed", {"error": made["error"]})
	var rough: String = _rough_of.get(picture_path, "")
	if rough == "" or not FileAccess.file_exists(rough):
		return {"ok": false, "path": "", "error": made["error"], "ms": Time.get_ticks_msec() - started}
	DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
	var copied := DirAccess.copy_absolute(ProjectSettings.globalize_path(rough), ProjectSettings.globalize_path(out_path))
	if copied != OK:
		return {"ok": false, "path": "", "error": "the rough shape couldn't be kept (%d)" % copied, "ms": Time.get_ticks_msec() - started}
	RunLog.write("whole_kept_rough", {"rough": rough, "out": out_path})
	return {"ok": true, "path": out_path, "error": "", "ms": Time.get_ticks_msec() - started}


## The wait for a shape ended at once (the server finishes the shape it's on: about a second).
func stop() -> void:
	_stops += 1
	whole_maker.call("stop")


## TripoSR rests off the card (in ordinary memory) for another model's turn, and TRELLIS.2's models move
## off it; not waited for.
func unload() -> void:
	whole_maker.call("unload")
	if not _starting:
		_ask(HTTPClient.METHOD_POST, SERVER + "/rest", "{}", 10.0)


func _exit_tree() -> void:
	if _pid > 0 and OS.is_process_running(_pid):
		OS.kill(_pid)
		RunLog.write("shaper_stopped", {"pid": _pid})


func _up() -> bool:
	var got := await _ask(HTTPClient.METHOD_GET, SERVER + "/ready", "", 3.0)
	var reply: Variant = JSON.parse_string(got["body"].get_string_from_utf8()) if got["ok"] else null
	return reply is Dictionary and reply.get("ok", false)


## The server started with no window, waited for: "" when TripoSR's loaded and it answers.
func _start() -> String:
	if not FileAccess.file_exists(PYTHON_PATH):
		return "no Python for TripoSR (tools/shape_python.txt)"
	var python := FileAccess.get_file_as_string(PYTHON_PATH).strip_edges()
	if not FileAccess.file_exists(python):
		return "%s isn't there" % python
	_pid = OS.create_process(python, [ProjectSettings.globalize_path(SCRIPT), "--card", "--half"], false)
	if _pid <= 0:
		return "couldn't start the shape server"
	RunLog.write("shaper_started", {"pid": _pid})
	for _i in START_SECONDS:
		await get_tree().create_timer(1.0).timeout
		if not OS.is_process_running(_pid):
			return "the shape server stopped as it started"
		if await _up():
			return ""
	return "the shape server didn't answer in %d s" % START_SECONDS


## An HTTP request to the server: {"ok", "error", "body"}.
func _ask(method: int, url: String, body: String, timeout: float) -> Dictionary:
	var req := HTTPRequest.new()
	req.timeout = timeout
	add_child(req)
	var err := req.request(url, ["Content-Type: application/json"], method, body)
	if err != OK:
		req.queue_free()
		return {"ok": false, "error": "request failed (%d)" % err, "body": PackedByteArray()}
	var got: Array = await req.request_completed
	req.queue_free()
	return {"ok": int(got[0]) == HTTPRequest.RESULT_SUCCESS and int(got[1]) == 200, "error": "result %d, code %d" % [got[0], got[1]], "body": got[3]}
