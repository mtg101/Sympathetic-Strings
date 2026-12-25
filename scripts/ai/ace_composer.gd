extends "res://scripts/ai/composer.gd"
## The real composer: ACE-Step 1.5's base model behind the music server (tools/made/music_server.py), in
## ACE-Step's own Python (its folder in tools/acestep_path.txt, this PC's own). The server's started with no
## window as the game starts, if it isn't answering already (it loads nothing till the first theme), and
## stopped when the game ends (only if this game started it). A theme is one ask: the server makes the
## parts in turn and writes each as its own sound, at code's level; unload takes the model off the card.

const RunLog = preload("res://scripts/util/run_log.gd")

const SERVER := "http://127.0.0.1:8198"
const SCRIPT := "res://tools/made/music_server.py"
const ACE_PATH := "res://tools/acestep_path.txt"
## How long the server may take to start, and a theme to make (its model's first load from the disk
## took 53 s, 25 Dec 2026; a theme about 21 s with its load).
const START_SECONDS := 60
const THEME_SECONDS := 300.0

## Why it can't compose ("" while it can): the server couldn't be found or started.
var broken := ""
var _pid := 0
var _starting := false
var _asking: HTTPRequest
var _stops := 0


func describe() -> String:
	return "ace-step 1.5 base (the music server)"


func loading() -> String:
	return "Starting the composer" if _starting else ""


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
	if broken != "":
		RunLog.write("composer_broken", {"why": broken})
	return broken


func compose(ask: Dictionary) -> Dictionary:
	var started := Time.get_ticks_msec()
	var was := _stops
	var why := await get_ready()
	if why != "" or _stops != was:
		return {"ok": false, "files": {}, "error": why if why != "" else STOPPED, "ms": Time.get_ticks_msec() - started}
	var folder := str(ask["out"])
	DirAccess.make_dir_recursive_absolute(folder)
	var sent := ask.duplicate(true)
	sent["out"] = ProjectSettings.globalize_path(folder)
	var got := await _ask(HTTPClient.METHOD_POST, SERVER + "/theme", JSON.stringify(sent), THEME_SECONDS, true)
	var ms := Time.get_ticks_msec() - started
	if _stops != was:
		return {"ok": false, "files": {}, "error": STOPPED, "ms": ms}
	var reply: Variant = JSON.parse_string(got["body"].get_string_from_utf8()) if got["ok"] else null
	if not (reply is Dictionary) or not reply.get("ok", false):
		return {"ok": false, "files": {}, "error": str(reply.get("error", "no answer")) if reply is Dictionary else str(got["error"]), "ms": ms}
	var files := {}
	for part: String in reply["files"]:
		files[part] = folder.path_join(str(reply["files"][part]).get_file())  # (kept as the game's own path, not this PC's)
	RunLog.write("composer_timed", {"load_s": reply.get("load_s", 0), "seconds": reply.get("seconds", {}), "quiet": reply.get("quiet", [])})
	var timed := {"quiet": reply.get("quiet", []), "load_s": reply.get("load_s", 0), "seconds": reply.get("seconds", {})}
	return {"ok": true, "files": files, "error": "", "ms": ms}.merged(timed)


## The wait for a theme ended at once; the server stops after the part it's on.
func stop() -> void:
	_stops += 1
	if _asking != null:
		_asking.cancel_request()
		_asking.request_completed.emit(HTTPRequest.RESULT_REQUEST_FAILED, 0, PackedStringArray(), PackedByteArray())
		_ask(HTTPClient.METHOD_POST, SERVER + "/stop", "{}", 5.0)


## The music model moves off the card for another model's turn; answers once it's gone (the makers wait for it).
func unload() -> void:
	if _pid > 0 or broken == "":
		await _ask(HTTPClient.METHOD_POST, SERVER + "/rest", "{}", 30.0)  # (waited for: it answers once the model's off the card)


func _exit_tree() -> void:
	if _pid > 0 and OS.is_process_running(_pid):
		OS.kill(_pid)
		RunLog.write("composer_stopped", {"pid": _pid})


func _up() -> bool:
	var got := await _ask(HTTPClient.METHOD_GET, SERVER + "/ready", "", 3.0)
	var reply: Variant = JSON.parse_string(got["body"].get_string_from_utf8()) if got["ok"] else null
	return reply is Dictionary and reply.get("ok", false)


## The server started with no window, waited for: "" when it answers.
func _start() -> String:
	if not FileAccess.file_exists(ACE_PATH):
		return "no ACE-Step for the music (tools/acestep_path.txt)"
	var ace := FileAccess.get_file_as_string(ACE_PATH).strip_edges()
	var python := ace.path_join(".venv/Scripts/python.exe")
	if not FileAccess.file_exists(python):
		return "%s isn't there" % python
	# (--offload: only the piece in use on the card, 1.4 GB less, so it fits beside the game: llm-tuning.md)
	_pid = OS.create_process(python, [ProjectSettings.globalize_path(SCRIPT), "--ace", ace, "--offload"], false)
	if _pid <= 0:
		return "couldn't start the music server"
	RunLog.write("composer_started", {"pid": _pid})
	for _i in START_SECONDS:
		await get_tree().create_timer(1.0).timeout
		if not OS.is_process_running(_pid):
			return "the music server stopped as it started"
		if await _up():
			return ""
	return "the music server didn't answer in %d s" % START_SECONDS


## An HTTP request to the server: {"ok", "error", "body"}. theme: the one stop() can cut short.
func _ask(method: int, url: String, body: String, timeout: float, theme := false) -> Dictionary:
	var req := HTTPRequest.new()
	req.timeout = timeout
	add_child(req)
	var err := req.request(url, ["Content-Type: application/json"], method, body)
	if err != OK:
		req.queue_free()
		return {"ok": false, "error": "request failed (%d)" % err, "body": PackedByteArray()}
	if theme:
		_asking = req
	var got: Array = await req.request_completed
	if theme:
		_asking = null
	req.queue_free()
	return {"ok": int(got[0]) == HTTPRequest.RESULT_SUCCESS and int(got[1]) == 200, "error": "result %d, code %d" % [got[0], got[1]], "body": got[3]}
