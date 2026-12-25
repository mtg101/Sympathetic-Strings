extends "res://scripts/ai/shaper.gd"
# gdlint: disable=max-line-length
## The real shaper: TRELLIS.2's whole shape (trellis_whole.gd, in the painter's ComfyUI), finished by the
## shape server brought over from WAISAD's (tools/made/shape_server.py, its colours as the game draws them and
## turned nose first from the picture), in the Python named in tools/shape_python.txt (this PC's own: WAISAD's
## .venv-3d). The server's started with no window as the game starts, --whole-only (TripoSR not loaded: a
## second or two), if it isn't answering already, and stopped when the game ends (only if this game started it).
## TripoSR's rough shape was taken out of the yard (Russell, 24 Dec: a stand-in that then changes is just
## distracting when you're crafting your ship); the yard shows the picked picture while TRELLIS.2 works.

const RunLog = preload("res://scripts/util/run_log.gd")
const TrellisWhole = preload("res://scripts/ai/trellis_whole.gd")

const SERVER := "http://127.0.0.1:8199"
const SCRIPT := "res://tools/made/shape_server.py"
const PYTHON_PATH := "res://tools/shape_python.txt"
## How long the server may take to start.
const START_SECONDS := 120

## Why it can't shape ("" while it can): the server couldn't be found or started.
var broken := ""
## The whole shape's maker: TRELLIS.2.
var whole_maker: Node
var _pid := 0
var _starting := false


func _init() -> void:
	whole_maker = TrellisWhole.new()
	add_child(whole_maker)


func describe() -> String:
	return "trellis.2 (comfyui), finished by the shape server"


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


## The whole shape (TRELLIS.2 makes only that; the server finishes it).
func shape(stage: String, picture_path: String, out_path: String) -> Dictionary:
	var started := Time.get_ticks_msec()
	if stage != WHOLE:
		return {"ok": false, "path": "", "error": "only whole shapes are made (no rough shape: TripoSR left the yard)", "ms": 0}
	var why := await get_ready()
	if why != "":
		return {"ok": false, "path": "", "error": why, "ms": Time.get_ticks_msec() - started}
	return await whole_maker.call("shape", stage, picture_path, out_path)


## The wait for a shape ended at once.
func stop() -> void:
	whole_maker.call("stop")


## TRELLIS.2's models move off the card for another model's turn; the makers wait for its answer.
func unload() -> void:
	await whole_maker.call("unload")


func _exit_tree() -> void:
	if _pid > 0 and OS.is_process_running(_pid):
		OS.kill(_pid)
		RunLog.write("shaper_stopped", {"pid": _pid})


func _up() -> bool:
	var got := await _ask(HTTPClient.METHOD_GET, SERVER + "/ready", "", 3.0)
	var reply: Variant = JSON.parse_string(got["body"].get_string_from_utf8()) if got["ok"] else null
	return reply is Dictionary and reply.get("ok", false)


## The server started with no window, waited for: "" when it answers.
func _start() -> String:
	if not FileAccess.file_exists(PYTHON_PATH):
		return "no Python for the shape server (tools/shape_python.txt)"
	var python := FileAccess.get_file_as_string(PYTHON_PATH).strip_edges()
	if not FileAccess.file_exists(python):
		return "%s isn't there" % python
	_pid = OS.create_process(python, [ProjectSettings.globalize_path(SCRIPT), "--whole-only"], false)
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
